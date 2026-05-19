#include "stm32f10x.h"

// bit fields
#define GPIOC13       (1UL << 13)
#define GPIOB1       (1UL << 1)
#define GPIOB3       (1UL << 3)
#define GPIOB4       (1UL << 4)
#define GPIOB5       (1UL << 5)
#define GPIOB6       (1UL << 6)

void extint_init(void)
{
    AFIO->EXTICR[0] &= ~(0xF << 0);   // limpiar bits de EXTI0
    AFIO->EXTICR[0] |=  (0x1 << 0);   // PB0 como fuente de EXTI0

    EXTI->RTSR &= ~(1 << 0);        // limpiar configuracion EXTI0
    EXTI->RTSR |=  (1 << 0);        // flanco de subida en EXTI0

    EXTI->IMR  |= (1 << 0);         // habilitar mascara de interrupcion EXTI0

    NVIC->ISER[0] |= (1 << 6);      // habilitar IRQ6 (EXTI0) en el NVIC
}

volatile uint32_t tick;
volatile uint32_t adc_value = 0;
volatile uint8_t mode = 1; // muestra el adc interno o el externo (0 = externo, 1 = interno)

void EXTI0_handler(void)
{
    mode = !mode; // alternar modo de control del LED
    EXTI->PR = (1 << 0);            // limpiar pending flag (W1C)
}

void ADC_init(void)
{
    ADC1->CR2 |= ADC_CR2_ADON;       // ADON: encender el ADC (primer pulso = power up)
    ADC1->CR2 |= ADC_CR2_EXTSEL;     // EXTSEL = 111: software trigger (SWSTART)
    ADC1->CR2 |= ADC_CR2_EXTTRIG;    // EXTTRIG: habilitar disparo por evento externo
    ADC1->CR2 |= ADC_CR2_TSVREFE;    // TSVREFE: habilitar sensor de temperatura (canal 16)
    ADC1->SQR[2] = 1;               // canal 1 (PA1) por defecto
}

void ADC_read(void)
{
    if (mode == 0) {
        // Leer ADC externo PA1 (canal 1)
        ADC1->SQR[2] = 1; // Canal 1 en la primera posición de la secuencia
        ADC1->CR2 |= ADC_CR2_SWSTART; // Iniciar conversión (SWSTART)
        while (!(ADC1->SR & ADC_SR_EOC)); // Esperar a que la conversión termine (EOC)
        adc_value = ADC1->DR; // Leer el valor del ADC externo
    } else {
        // Leer ADC interno temperatura canal 16
        ADC1->SQR[2] = 16; // Canal 16 en la primera posición de la secuencia
        ADC1->CR2 |= ADC_CR2_SWSTART; // Iniciar conversión (SWSTART)
        while (!(ADC1->SR & ADC_SR_EOC)); // Esperar a que la conversión termine (EOC)
        adc_value = ADC1->DR; // Leer el valor del ADC interno de temperatura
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
    SysTick->CTRL &= ~SysTick_CTRL_CLKSOURCE; // Reloj de SysTick a HCLK/8 (8MHz / 8 = 1MHz -> 1 tick = 1µs)
    SysTick->LOAD = 999; // Poner valor de RECARGA para 1000 ticks (1ms) (1000 - 1) = 999
    SysTick->VAL = 0; // reset del contador
    SysTick->CTRL |= SysTick_CTRL_TICKINT | SysTick_CTRL_ENABLE; // Habilitar la interrupción de SysTick (TICKINT) Y el contador (ENABLE)
}

void main(void)
{
    // Habilitar clocks antes de tocar cualquier periferico
    RCC->APB2ENR |= RCC_APB2ENR_AFIOEN | RCC_APB2ENR_IOPCEN | RCC_APB2ENR_IOPBEN | RCC_APB2ENR_IOPAEN | RCC_APB2ENR_ADC1EN;

    // PC13 output 2MHz push-pull
    GPIOC->CRH &= 0xFF0FFFFF;
    GPIOC->CRH |= 0x00200000;

    // PB0 input flotante, PB8 al PB12 output 2MHz push-pull
    GPIOB->CRH &= 0xFFF00000;
    GPIOB->CRH |= 0x00022222;

    GPIOB->CRL &= 0xFFFFFFF0;
    GPIOB->CRL |= 0x00000004;

    // PA1 como entrada analógica (MODE=00, CNF=00)
    GPIOA->CRL &= ~(0xF << 4); // bits 7:4 a 0000

    ADC_init();
    systick_init_ms();
    extint_init();

    // Variables para guardar el momento del último cambio de cada LED
    uint32_t ultimo_tick_pc13 = tick;
    uint32_t ultimo_tick_adc = tick;

    GPIOB->ODR &= ~0x1F00; // Asegurarse de que los LEDs estén apagados al inicio
    while (1)
    {
        // Control asíncrono para el LED en PC13 (ej. parpadeo cada 500 ms)
        if ((tick - ultimo_tick_pc13) >= 500) {
            GPIOC->ODR ^= GPIOC13; // Alterna el estado del pin mediante XOR
            ultimo_tick_pc13 = tick;
        }
        
        if ((tick - ultimo_tick_adc) >= 1000) { // Leer el ADC cada 1000 ms
                ADC_read();
            //enciende los leds de acuerdo al valor del ADC 5 leds
            if (adc_value < 820) {
                GPIOB->ODR = (GPIOB->ODR & ~0x1F00) | 0x0100; // Enciende LED1
            }
            else if (adc_value < 1640) {
                GPIOB->ODR = (GPIOB->ODR & ~0x1F00) | 0x0300; // Enciende LED1 al 2
            } 
            else if (adc_value < 2460) {
                GPIOB->ODR = (GPIOB->ODR & ~0x1F00) | 0x0700; // Enciende LED1 al 3
            } 
            else if (adc_value < 3280) {
                GPIOB->ODR = (GPIOB->ODR & ~0x1F00) | 0x0F00; // Enciende LED1 al 4
            } 
            else {
                GPIOB->ODR = (GPIOB->ODR & ~0x1F00) | 0x1F00; // Enciende LED1 al 5
            }
                ultimo_tick_adc = tick;
        }
    }
}

