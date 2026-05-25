#include <stdint.h>
#include "stm32f1xx.h" // Incluir el header de CMSIS para STM32F1xx

// register address
#define RCC_BASE      0x40021000
#define GPIOC_BASE    0x40011000
#define GPIOB_BASE    0x40010C00
#define GPIOA_BASE    0x40010800

#define RCC_APB2ENR   *(volatile uint32_t *) (RCC_BASE + 0x18)
#define GPIOA_CRL     *(volatile uint32_t *) (GPIOA_BASE + 0x00)
#define GPIOC_CRH     *(volatile uint32_t *) (GPIOC_BASE + 0x04)
#define GPIOC_ODR     *(volatile uint32_t *) (GPIOC_BASE + 0x0C)
#define GPIOB_CRL     *(volatile uint32_t *) (GPIOB_BASE + 0x00)
#define GPIOB_CRH     *(volatile uint32_t *) (GPIOB_BASE + 0x04)
#define GPIOB_ODR     *(volatile uint32_t *) (GPIOB_BASE + 0x0C)

// bit fields
#define RCC_IOPCEN    (1<<4)
#define RCC_IOPBEN    (1<<3)
#define RCC_IOPAEN    (1<<2)
#define RCC_AFIOEN    (1 << 0)
#define RCC_ADC1EN    (1 << 9)
#define GPIOC13       (1UL << 13)
#define GPIOB1       (1UL << 1)
#define GPIOB3       (1UL << 3)
#define GPIOB4       (1UL << 4)
#define GPIOB5       (1UL << 5)
#define GPIOB6       (1UL << 6)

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


//REGISTROS DEL ADC
#define ADC1_BASE 0x40012400
#define ADC1_SR   *(volatile uint32_t *)(ADC1_BASE + 0x00)
#define ADC1_CR1  *(volatile uint32_t *)(ADC1_BASE + 0x04)
#define ADC1_CR2  *(volatile uint32_t *)(ADC1_BASE + 0x08)
#define ADC1_SQR3 *(volatile uint32_t *)(ADC1_BASE + 0x34)
#define ADC1_DR   *(volatile uint32_t *)(ADC1_BASE + 0x4C)

void extint_init(void)
{
    AFIO_EXTICR1 &= ~(0xF << 0);   // limpiar bits de EXTI0
    AFIO_EXTICR1 |=  (0x1 << 0);   // PB0 como fuente de EXTI0

    EXTI_RTSR &= ~(1 << 0);        // limpiar configuracion EXTI0
    EXTI_RTSR |=  (1 << 0);        // flanco de subida en EXTI0

    EXTI_IMR  |= (1 << 0);         // habilitar mascara de interrupcion EXTI0

    NVIC_ISER0 |= (1 << 6);        // habilitar IRQ6 (EXTI0) en el NVIC
}



volatile uint32_t tick;
volatile uint32_t adc_value = 0;
volatile uint8_t mode = 1; // muestra el adc interno o el externo (0 = externo, 1 = interno)

void EXTI0_handler(void)
{
    mode = !mode; // alternar modo de control del LED
    EXTI_PR = (1 << 0);            // limpiar pending flag (W1C)
}

void ADC_init(void)
{
    ADC1_CR2 |= (1 << 0);        // ADON: encender el ADC (primer pulso = power up)
    ADC1_CR2 |= (0x7 << 17);     // EXTSEL = 111: software trigger (SWSTART)
    ADC1_CR2 |= (1 << 20);       // EXTTRIG: habilitar disparo por evento externo
    ADC1_CR2 |= (1 << 23);       // TSVREFE: habilitar sensor de temperatura (canal 16)
    ADC1_SQR3 = 1;               // canal 1 (PA1) por defecto
}

void ADC_read(void)
{
    if (mode == 0) {
        // Leer ADC externo PA1 (canal 1)
        ADC1_SQR3 = 1; // Canal 1 en la primera posición de la secuencia
        ADC1_CR2 |= (1 << 22); // Iniciar conversión (SWSTART)
        while (!(ADC1_SR & (1 << 1))); // Esperar a que la conversión termine (EOC)
        adc_value = ADC1_DR; // Leer el valor del ADC externo
    } else {
        // Leer ADC interno temperatura canal 16
        ADC1_SQR3 = 16; // Canal 16 en la primera posición de la secuencia
        ADC1_CR2 |= (1 << 22); // Iniciar conversión (SWSTART)
        while (!(ADC1_SR & (1 << 1))); // Esperar a que la conversión termine (EOC)
        adc_value = ADC1_DR; // Leer el valor del ADC interno de temperatura
    }
}

// función que atiende la interrupción
void SysTick_Handler(void)
{
    tick++;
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

int main(void)
{
    // Habilitar clocks antes de tocar cualquier periferico
    RCC_APB2ENR |= RCC_AFIOEN | RCC_IOPCEN | RCC_IOPBEN | RCC_IOPAEN | RCC_ADC1EN;

    // PC13 output 2MHz push-pull
    GPIOC_CRH &= 0xFF0FFFFF;
    GPIOC_CRH |= 0x00200000;

    // PB0 input flotante, PB8 al PB12 output 2MHz push-pull
    GPIOB_CRH &= 0xFFF00000;
    GPIOB_CRH |= 0x00022222;

    GPIOB_CRL &= 0xFFFFFFF0;
    GPIOB_CRL |= 0x00000004;

    // PA1 como entrada analógica (MODE=00, CNF=00)
    GPIOA_CRL &= ~(0xF << 4); // bits 7:4 a 0000

    ADC_init();
    systick_init_ms();
    extint_init();

    // Variables para guardar el momento del último cambio de cada LED
    uint32_t ultimo_tick_pc13 = tick;
    uint32_t ultimo_tick_adc = tick;

    GPIOB_ODR |= 0x0000; // Asegurarse de que los LEDs estén apagados al inicio
    while (1)
    {
        // Control asíncrono para el LED en PC13 (ej. parpadeo cada 500 ms)
        if ((tick - ultimo_tick_pc13) >= 500) {
            GPIOC_ODR ^= GPIOC13; // Alterna el estado del pin mediante XOR
            ultimo_tick_pc13 = tick;
        }
        
        if ((tick - ultimo_tick_adc) >= 1000) { // Leer el ADC cada 1000 ms
                ADC_read();
            //enciende los leds de acuerdo al valor del ADC 5 leds
            if (adc_value < 820) {
                GPIOB_ODR = 0x0100; // Enciende LED1
            }
            if (adc_value >= 820 && adc_value < 1640) {
                GPIOB_ODR = 0x0300; // Enciende LED1 al 2
            } 
            if (adc_value >= 1640 && adc_value < 2460) {
                GPIOB_ODR = 0x0700; // Enciende LED1 al 3
            } 
            if (adc_value >= 2460 && adc_value < 3280) {
                GPIOB_ODR = 0x0F00; // Enciende LED1 al 4
            } 
            if (adc_value >= 3280 && adc_value < 4096) {
                GPIOB_ODR = 0x1F00; // Enciende LED1 al 5
            }
                ultimo_tick_adc = tick;
        }
    }
    return 0;
}
