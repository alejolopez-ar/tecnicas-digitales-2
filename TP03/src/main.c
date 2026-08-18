#include <stdint.h>
#include "stm32f1xx.h"
#include "FreeRTOS.h"
#include "task.h"
#include <stdio.h>

// ---------------------------------------------------------
// VARIABLES GLOBALES COMPARTIDAS (ISR <-> Tareas)
// ---------------------------------------------------------
volatile uint32_t global_rpm = 0;
volatile TickType_t ultimo_tick_pulso = 0;

// ---------------------------------------------------------
// RUTINA DE INTERRUPCIÓN: Timer 2 (Captura de RPM)
// ---------------------------------------------------------
void TIM2_IRQHandler(void) {
    static uint16_t last_capture = 0;
    
    // Verificamos si la bandera de captura del canal 3 está levantada
    if (TIM2->SR & TIM_SR_CC3IF) {
        uint16_t current_capture = TIM2->CCR3;
        uint16_t delta = current_capture - last_capture;
        last_capture = current_capture;
        
        if (delta > 0) {
            global_rpm = 3000000 / delta;
        }
        
        // Guardamos el tick actual usando la función segura para interrupciones de FreeRTOS
        ultimo_tick_pulso = xTaskGetTickCountFromISR();
        
        // Limpiamos la bandera
        TIM2->SR &= ~TIM_SR_CC3IF;
    }
}

// ---------------------------------------------------------
// FUNCIONES DE INICIALIZACIÓN DE HARDWARE
// ---------------------------------------------------------
void pwm_init(void){
    TIM1->CCMR1 |=  TIM_CCMR1_OC1M_2 | TIM_CCMR1_OC1M_1 | TIM_CCMR1_OC1PE;
    TIM1->CCER |=  TIM_CCER_CC1E; 
    TIM1->PSC = 1;     
    TIM1->ARR = 1439;    
    TIM1->EGR |= TIM_EGR_UG;
    TIM1->BDTR |= TIM_BDTR_MOE;
    TIM1->CR1 |= TIM_CR1_CEN; 
}

void tach_init(void) {
    RCC->APB1ENR |= RCC_APB1ENR_TIM2EN;

    GPIOA->CRL &= ~(GPIO_CRL_MODE2 | GPIO_CRL_CNF2);
    GPIOA->CRL |= GPIO_CRL_CNF2_1;
    GPIOA->ODR |= GPIO_ODR_ODR2;

    TIM2->PSC = 719;       
    TIM2->ARR = 0xFFFF;    
    
    TIM2->CCMR2 |= TIM_CCMR2_CC3S_0; 
    TIM2->CCER |= TIM_CCER_CC3P | TIM_CCER_CC3E;
    
    // [NUEVO] Habilitar la interrupción por hardware
    TIM2->DIER |= TIM_DIER_CC3IE;
    NVIC_SetPriority(TIM2_IRQn, 5); // Prioridad numérica para que FreeRTOS no la bloquee
    NVIC_EnableIRQ(TIM2_IRQn);
    
    TIM2->CR1 |= TIM_CR1_CEN;
}

void pwm_set_duty(uint16_t duty){
    TIM1->CCR1 = duty;
}

void usart1_init(void) {
    RCC->APB2ENR |= RCC_APB2ENR_USART1EN;

    GPIOA->CRH &= ~(GPIO_CRH_MODE9 | GPIO_CRH_CNF9);
    GPIOA->CRH |= GPIO_CRH_MODE9 | GPIO_CRH_CNF9_1;

    USART1->BRR = 72000000 / 115200;
    USART1->CR1 = USART_CR1_UE | USART_CR1_TE;
}

void usart1_send_char(char c) {
    while (!(USART1->SR & USART_SR_TXE));
    USART1->DR = c;
}

void usart1_send_string(const char* str) {
    while (*str) {
        usart1_send_char(*str++);
    }
}

// ---------------------------------------------------------
// TAREAS DEL RTOS
// ---------------------------------------------------------

// Tarea 1: Control del barrido de velocidad
void vTaskFanControl(void *pvParameters) {
    uint16_t duty = 0;
    
    while(1) {
        duty++;
        if (duty > 1439) duty = 0;
        
        pwm_set_duty(duty);
        
        // Devuelve el control al SO por 3 ms
        vTaskDelay(pdMS_TO_TICKS(3)); 
    }
}

// Tarea 2: Seguridad, telemetría y Heartbeat
void vTaskTelemetry(void *pvParameters) {
    char buffer_uart[32];
    
    while(1) {
        // 1. Timeout de 0 RPM
        TickType_t current_tick = xTaskGetTickCount();
        if ((current_tick - ultimo_tick_pulso) >= pdMS_TO_TICKS(200)) {
            global_rpm = 0;
        }

        // 2. Enviar datos
        // Tomamos el Duty actual directamente del registro CCR1
        sprintf(buffer_uart, "Duty: %4u | RPM: %4lu\r\n", (unsigned int)TIM1->CCR1, global_rpm);
        usart1_send_string(buffer_uart);

        // 3. Heartbeat (LED Bluepill)
        GPIOC->ODR ^= GPIO_ODR_ODR13;

        // Devuelve el control al SO por 250 ms
        vTaskDelay(pdMS_TO_TICKS(250));
    }
}

// ---------------------------------------------------------
// FUNCIÓN PRINCIPAL
// ---------------------------------------------------------
int main(void)
{
    // Habilitar clocks antes de tocar cualquier periferico
    RCC->APB2ENR |= RCC_APB2ENR_AFIOEN 
                    | RCC_APB2ENR_IOPCEN 
                    | RCC_APB2ENR_IOPAEN
                    | RCC_APB2ENR_TIM1EN;

    // PC13 output 2MHz push-pull (LED)
    GPIOC->CRH &= ~(GPIO_CRH_MODE13 | GPIO_CRH_CNF13);   
    GPIOC->CRH |= GPIO_CRH_MODE13_1;                     

    // PA8 = TIM1_CH1 -> AF open drain (PWM)
    GPIOA->CRH &= ~(GPIO_CRH_MODE8 | GPIO_CRH_CNF8);   
    GPIOA->CRH |= GPIO_CRH_MODE8_1 | GPIO_CRH_CNF8;

    // Inicializaciones de hardware
    pwm_init();
    tach_init();   
    usart1_init(); 

    usart1_send_string("\r\n--- Carga Electronica RTOS Iniciada ---\r\n");

    // Creación de las tareas
    // Parametros: Función, Nombre, Tamaño Stack (Words), Parametros, Prioridad, Handle
    xTaskCreate(vTaskFanControl, "FanCtrl", 128, NULL, 2, NULL); 
    xTaskCreate(vTaskTelemetry,  "Telem",   256, NULL, 1, NULL); 

    // Iniciar el planificador del RTOS
    vTaskStartScheduler();

    // El código nunca debería superar esta línea a menos que falle la asignación de memoria
    while (1);
    return 0;
}