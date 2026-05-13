#include <stdint.h>

// register address
#define RCC_BASE      0x40021000
#define GPIOC_BASE    0x40011000
#define GPIOB_BASE    0x40010C00

#define RCC_APB2ENR   *(volatile uint32_t *) (RCC_BASE + 0x18)
#define GPIOC_CRH     *(volatile uint32_t *) (GPIOC_BASE + 0x04)
#define GPIOC_ODR     *(volatile uint32_t *) (GPIOC_BASE + 0x0C)
#define GPIOB_CRL     *(volatile uint32_t *) (GPIOB_BASE + 0x00)
#define GPIOB_CRH     *(volatile uint32_t *) (GPIOB_BASE + 0x04)
#define GPIOB_ODR     *(volatile uint32_t *) (GPIOB_BASE + 0x0C)

// bit fields
#define RCC_IOPCEN    (1<<4)
#define RCC_IOPBEN    (1<<3)
#define RCC_AFIOEN    (1 << 0)
#define GPIOC13       (1UL << 13)
#define GPIOB1       (1UL << 1)
#define GPIOB10       (1UL << 10)
#define GPIOB11       (1UL << 11)

// --- Registros del SysTick (Cortex-M Core) ---
#define SysTick_BASE 0xE000E010
#define SysTick_CTRL *(volatile uint32_t *)(SysTick_BASE + 0x00)
#define SysTick_LOAD *(volatile uint32_t *)(SysTick_BASE + 0x04)
#define SysTick_VAL  *(volatile uint32_t *)(SysTick_BASE + 0x08)

// Bits de control de SysTick
#define SysTick_CTRL_ENABLE    (1 << 0) // Habilita el contador
#define SysTick_CTRL_TICKINT   (1 << 1) // Habilita la interrupción de SysTick
#define SysTick_CTRL_CLKSOURCE (1 << 2) // Fuente de reloj HCLK/8 8MHz / 8 = 1MHz -> 1 tick = 1µs       
#define SysTick_CTRL_COUNTFLAG (1 << 16) // Bandera de desborde


// Interrupciones externas
#define AFIO_BASE    0x40010000
#define AFIO_EXTICR1 *(volatile uint32_t *)(AFIO_BASE + 0x08)

#define EXTI_BASE 0x40010400
#define EXTI_IMR  *(volatile uint32_t *)(EXTI_BASE + 0x00)
#define EXTI_RTSR *(volatile uint32_t *)(EXTI_BASE + 0x08)
#define EXTI_PR   *(volatile uint32_t *)(EXTI_BASE + 0x14)

// NVIC — EXTI0 es IRQ6, bit 6 de ISER0
#define NVIC_ISER0 *(volatile uint32_t *)(0xE000E100)


// Registros de prioridades de interrupciones
#define NVIC_IPR0  *(volatile uint32_t *)(0xE000E400    + 0x00) // Prioridades IRQ0 a IRQ3
#define NVIC_IPR1  *(volatile uint32_t *)(0xE000E400    + 0x04) // Prioridades IRQ4 a IRQ7

void extint_init(void)
{
    AFIO_EXTICR1 &= ~(0xF << 0);   // limpiar bits de EXTI0
    AFIO_EXTICR1 |=  (0x1 << 0);   // PB0 como fuente de EXTI0

    AFIO_EXTICR1 &= ~(0xF << 4);   // limpiar bits de EXTI1
    AFIO_EXTICR1 |=  (0x1 << 4);   // PB1 como fuente de EXTI1

    EXTI_RTSR &= ~(1 << 0);        // limpiar configuracion EXTI0
    EXTI_RTSR |=  (1 << 0);        // flanco de subida en EXTI0

    EXTI_RTSR &= ~(1 << 1);        // limpiar configuracion EXTI1
    EXTI_RTSR |=  (1 << 1);        // flanco de subida en EXTI1

    EXTI_IMR  |= (1 << 0);         // habilitar mascara de interrupcion EXTI0
    EXTI_IMR  |= (1 << 1);         // habilitar mascara de interrupcion EXTI1

    // Configurar prioridades de interrupción
    // IRQ6 (EXTI0) e IRQ7 (EXTI1) viven en NVIC_IPR1, bytes 2 y 3 respectivamente
    NVIC_IPR1 &= ~(0xFF << 16);   // Limpiar prioridad de IRQ6 (EXTI0)
    NVIC_IPR1 |=  (0x20 << 16);   // EXTI0 prioridad alta (numero bajo = mayor prioridad)
    NVIC_IPR1 &= ~(0xFF << 24);   // Limpiar prioridad de IRQ7 (EXTI1)
    NVIC_IPR1 |=  (0x40 << 24);   // EXTI1 prioridad baja

    NVIC_ISER0 |= (1 << 6);        // habilitar IRQ6 (EXTI0) en el NVIC
    NVIC_ISER0 |= (1 << 7);        // habilitar IRQ7 (EXTI1) en el NVIC
}

void EXTI0_handler(void)
{
    GPIOB_ODR ^= GPIOB10;           // alternar PB10
    EXTI_PR = (1 << 0);            // limpiar pending flag (W1C)
}

void EXTI1_handler(void)
{
    for(int j = 0; j < 10; j++){ // arbitrary delay
        GPIOB_ODR |= GPIOB11;
        for (int i = 0; i < 250000; i++); // arbitrary delay
        GPIOB_ODR &= ~GPIOB11;
        for (int i = 0; i < 250000; i++); // arbitrary delay
    }
    EXTI_PR = (1 << 1);            // limpiar pending flag (W1C)
}

volatile uint32_t tick;
// Variables para guardar el momento del último cambio de cada LED
uint32_t ultimo_tick_pc13;
// función que atiende la interrupción
void SysTick_Handler(void)
{
    tick++; // Incrementar el contador de ticks cada ms
    if ((tick - ultimo_tick_pc13) >= 500) {
        GPIOC_ODR ^= GPIOC13; // Alterna el estado del pin mediante XOR
        ultimo_tick_pc13 = tick;
    }
}

// inicialización del systick
void systick_init_ms(void)
{
    tick = 0;
    SysTick_CTRL &= ~SysTick_CTRL_CLKSOURCE; // Reloj de SysTick a HCLK/8 (8MHz / 8 = 1MHz -> 1 tick = 1µs)
    SysTick_LOAD = 999; // Poner valor de RECARGA para 1000 ticks (1ms) (1000 - 1) = 999
    SysTick_VAL = 0; // reset del contador
    SysTick_CTRL |= SysTick_CTRL_TICKINT | SysTick_CTRL_ENABLE; // Habilitar la interrupción de SysTick (TICKINT) Y el contador (ENABLE)
}

void main(void)
{
    // Habilitar clocks antes de tocar cualquier periferico
    RCC_APB2ENR |= RCC_AFIOEN | RCC_IOPCEN | RCC_IOPBEN;

    // PC13 output 2MHz push-pull
    GPIOC_CRH &= 0xFF0FFFFF;
    GPIOC_CRH |= 0x00200000;

    // PB0 input flotante, PB1 input flotante, PB10 output 2MHz push-pull, PB11 output 2MHz push-pull
    GPIOB_CRL &= 0xFFFFFF00;
    GPIOB_CRL |= 0x00000044;

    // PB10 y PB11 output 2MHz push-pull
    GPIOB_CRH &= 0xFFFF00FF;
    GPIOB_CRH |= 0x00002200;

    systick_init_ms();
    extint_init();


    ultimo_tick_pc13 = tick;

    while (1)
    {
        // Control asíncrono para el LED en PC13 (ej. parpadeo cada 500 ms)


    }
}
