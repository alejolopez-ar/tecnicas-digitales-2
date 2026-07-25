#include <stdint.h>
#include "stm32f1xx.h" // Incluir el header de CMSIS para STM32F1xx

volatile uint32_t tick = 0; // Variable global para contar los ticks del systick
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

void pwm_init(){
    TIM4->CCMR1 |=  TIM_CCMR1_OC1M_2 | TIM_CCMR1_OC1M_1; //PWM modo 1
    TIM4->CCER |=  TIM_CCER_CC1E; //habilita salida en el ch1
    TIM4->PSC = 71;     // 72MHz / 72 = 1MHz
    TIM4->ARR = 999;    // 1MHz / 1000 = 1kHz
    TIM4->CR1 |= TIM_CR1_CEN; //habilita el timer
}

void pwm_set_duty(uint16_t duty){
    TIM4->CCR1 = duty;
}

int main(void)
{
    // Habilitar clocks antes de tocar cualquier periferico
    RCC->APB2ENR |= RCC_APB2ENR_AFIOEN 
                    | RCC_APB2ENR_IOPCEN 
                    | RCC_APB2ENR_IOPBEN;
    
    RCC->APB1ENR |= RCC_APB1ENR_TIM4EN;


    // PC13 output 2MHz push-pull
    GPIOC->CRH &= ~(GPIO_CRH_MODE13 | GPIO_CRH_CNF13);   // limpiar MODE+CNF de pin 13
    GPIOC->CRH |= GPIO_CRH_MODE13_1;                     // MODE=10 (2 MHz), CNF=00 (push-pull)


    // PB6 = TIM4_CH1 -> AF push-pull 2MHz
    GPIOB->CRL &= ~(GPIO_CRL_MODE6 | GPIO_CRL_CNF6);   // limpiar MODE+CNF
    GPIOB->CRL |= GPIO_CRL_MODE6_1 | GPIO_CRL_CNF6_1;  // MODE=10 (2 MHz), CNF=10 (AF push-pull)


    systick_init_ms();
    pwm_init();

    // Variables para guardar el momento del último cambio de cada LED
    uint32_t ultimo_tick_pc13 = tick;
    uint32_t ultimo_tick_pwm  = tick;
    uint16_t x = 0;            // contador lineal 0..999

    while (1)
    {
        if ((tick - ultimo_tick_pc13) >= 500) {
            GPIOC->ODR ^= GPIO_ODR_ODR13;
            ultimo_tick_pc13 = tick;
        }

        if ((tick - ultimo_tick_pwm) >= 5) {     // 5 ms por paso -> ~5s por sweep
            x++;
            if (x > 999) x = 0;
            uint32_t duty = (uint32_t)x;   // barrido lineal (diente de sierra)
            pwm_set_duty(duty);
            ultimo_tick_pwm = tick;
        }
    }
    return 0;
}
