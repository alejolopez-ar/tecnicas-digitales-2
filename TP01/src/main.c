#include <stdint.h>

// register address
#define RCC_BASE      0x40021000
#define GPIOC_BASE    0x40011000
#define GPIOB_BASE    0x40010C00

#define RCC_APB2ENR   *(volatile uint32_t *) (RCC_BASE + 0x18)
#define GPIOC_CRH     *(volatile uint32_t *) (GPIOC_BASE + 0x04)
#define GPIOC_ODR     *(volatile uint32_t *) (GPIOC_BASE + 0x0C)
#define GPIOB_CRL     *(volatile uint32_t *) (GPIOB_BASE + 0x00)
#define GPIOB_ODR     *(volatile uint32_t *) (GPIOB_BASE + 0x0C)

// bit fields
#define RCC_IOPCEN    (1<<4)
#define RCC_IOPBEN    (1<<3)
#define GPIOC13       (1UL << 13)
#define GPIOB1       (1UL << 1)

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

volatile uint32_t tick;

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
// función delay 
void delay_ms_bloqueante(uint32_t ms)
{
    uint32_t tiempo_inicio = tick;
    // Espera activa, manejando el posible desbordamiento (overflow) de 'tick'
    while ((tick - tiempo_inicio) < ms) ;
}

void main(void)
{
    systick_init_ms();

    RCC_APB2ENR |= RCC_IOPCEN;
    GPIOC_CRH &= 0xFF0FFFFF;
    GPIOC_CRH |= 0x00200000;

    RCC_APB2ENR |= RCC_IOPBEN;
    GPIOB_CRL &= 0xFFFFFF0F;
    GPIOB_CRL |= 0x00000020;

    // Variables para guardar el momento del último cambio de cada LED
    uint32_t ultimo_tick_pc13 = tick;
    uint32_t ultimo_tick_pb1 = tick;

    while (1)
    {
        // Control asíncrono para el LED en PC13 (ej. parpadeo cada 500 ms)
        if ((tick - ultimo_tick_pc13) >= 500) {
            GPIOC_ODR ^= GPIOC13; // Alterna el estado del pin mediante XOR
            ultimo_tick_pc13 = tick;
        }

        // Control asíncrono para el LED en PB1 (ej. parpadeo cada 1500 ms)
        if ((tick - ultimo_tick_pb1) >= 1500) {
            GPIOB_ODR ^= GPIOB1; // Alterna el estado del pin mediante XOR
            ultimo_tick_pb1 = tick;
        }
    }
}
