#include <stdint.h>
#include "stm32f1xx.h" // Incluir el header de CMSIS para STM32F1xx

void extint_init(void)
{
    AFIO->EXTICR[0] &= ~(0xF << 0);   // limpiar bits de EXTI0
    AFIO->EXTICR[0] |=  AFIO_EXTICR1_EXTI0_PB;   // PB0 como fuente de EXTI0

    EXTI->RTSR &= ~EXTI_RTSR_TR0;        // limpiar configuracion EXTI0
    EXTI->RTSR |=  EXTI_RTSR_TR0;        // flanco de subida en EXTI0

    EXTI->IMR  |= EXTI_IMR_MR0 ;         // habilitar mascara de interrupcion EXTI0

    NVIC_EnableIRQ(EXTI0_IRQn);         // habilitar IRQ6 (EXTI0) en el NVIC
    NVIC_SetPriority(EXTI0_IRQn, 2);
}



volatile uint32_t tick;
volatile uint32_t adc_value = 0;
volatile uint8_t mode = 1; // muestra el adc interno o el externo (0 = externo, 1 = interno)

void EXTI0_IRQHandler(void)
{
    mode = !mode; // alternar modo de control del LED
    EXTI->PR = EXTI_PR_PR0;            // limpiar pending flag (W1C)
}

void ADC_init(void)
{
    ADC1->CR2 |= ADC_CR2_ADON;        // ADON: encender el ADC (primer pulso = power up)
    ADC1->CR2 |= ADC_CR2_EXTSEL;     // EXTSEL = 111: software trigger (SWSTART)
    ADC1->CR2 |= ADC_CR2_EXTTRIG;       // EXTTRIG: habilitar disparo por evento externo
    ADC1->CR2 |= ADC_CR2_TSVREFE;       // TSVREFE: habilitar sensor de temperatura (canal 16)
    ADC1->SQR3 = 1;               // canal 1 (PA1) por defecto
    ADC1->SMPR1 |= ADC_SMPR1_SMP16;   // 0b111 en el campo SMP16
    ADC1->SMPR2 &= ~ADC_SMPR2_SMP1;                       // limpiar campo SMP1
    ADC1->SMPR2 |= ADC_SMPR2_SMP1_0 | ADC_SMPR2_SMP1_1;   // 0b011 = 28.5 ciclos
}

void ADC_read(void)
{
    if (mode == 0) {
        // Leer ADC externo PA1 (canal 1)
        ADC1->SQR3 = 1; // Canal 1 en la primera posición de la secuencia
        ADC1->CR2 |= ADC_CR2_SWSTART; // Iniciar conversión (SWSTART)
        while (!(ADC1->SR & ADC_SR_EOC)); // Esperar a que la conversión termine (EOC)
        adc_value = ADC1->DR; // Leer el valor del ADC externo
    } else {
        // Leer ADC interno temperatura canal 16
        ADC1->SQR3 = 16; // Canal 16 en la primera posición de la secuencia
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
    SysTick_Config(SystemCoreClock / 1000);
}

int main(void)
{
    // Habilitar clocks antes de tocar cualquier periferico
    RCC->APB2ENR |= RCC_APB2ENR_AFIOEN 
                    | RCC_APB2ENR_IOPCEN 
                    | RCC_APB2ENR_IOPBEN 
                    | RCC_APB2ENR_IOPAEN 
                    | RCC_APB2ENR_ADC1EN;

    // Baja el CLock del ADC a 12MHz 
    RCC->CFGR &= ~RCC_CFGR_ADCPRE;       // limpiar
    RCC->CFGR |= RCC_CFGR_ADCPRE_DIV6;   // PCLK2 /6 = 12 MHz

    // PC13 output 2MHz push-pull
    GPIOC->CRH &= ~(GPIO_CRH_MODE13 | GPIO_CRH_CNF13);   // limpiar MODE+CNF de pin 13
    GPIOC->CRH |= GPIO_CRH_MODE13_1;                     // MODE=10 (2 MHz), CNF=00 (push-pull)

    // PB0 input flotante, PB8 al PB12 output 2MHz push-pull
    GPIOB->CRH &= 0xFFF00000;
    GPIOB->CRH |= 0x00022222;

    GPIOB->CRL &= 0xFFFFFFF0;
    GPIOB->CRL |= 0x00000004;

    // PA1 como entrada analógica (MODE=00, CNF=00)
    GPIOA->CRL &= ~(GPIO_CRL_MODE1 | GPIO_CRL_CNF1);     // pin 1: analog input

    ADC_init();
    systick_init_ms();
    extint_init();

    // Variables para guardar el momento del último cambio de cada LED
    uint32_t ultimo_tick_pc13 = tick;
    uint32_t ultimo_tick_adc = tick;
    volatile float temperature_c = 0.0f;
    
    while (1)
    {
        // Control asíncrono para el LED en PC13 (ej. parpadeo cada 500 ms)
        if ((tick - ultimo_tick_pc13) >= 500) {
            GPIOC->ODR ^= GPIO_ODR_ODR13; // Alterna el estado del pin mediante XOR
            ultimo_tick_pc13 = tick;
        }
        
        if ((tick - ultimo_tick_adc) >= 1000) { // Leer el ADC cada 1000 ms
            ADC_read();
            

            //enciende los leds de acuerdo al valor del ADC 5 leds
            if (adc_value < 820) {
                GPIOB->ODR = 0x0100; // Enciende LED1
            }
            if (adc_value >= 820 && adc_value < 1640) {
                GPIOB->ODR = 0x0300; // Enciende LED1 al 2
            } 
            if (adc_value >= 1640 && adc_value < 2460) {
                GPIOB->ODR = 0x0700; // Enciende LED1 al 3
            } 
            if (adc_value >= 2460 && adc_value < 3280) {
                GPIOB->ODR = 0x0F00; // Enciende LED1 al 4
            } 
            if (adc_value >= 3280 && adc_value < 4096) {
                GPIOB->ODR = 0x1F00; // Enciende LED1 al 5
            }
                ultimo_tick_adc = tick;
        }
    }
    return 0;
}
