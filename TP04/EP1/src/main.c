# include "stm32f1xx.h"
# include "FreeRTOS.h"
# include "task.h"
# include <stdio.h>

volatile uint32_t ulIdleCycleCount = 0UL;

void usart_send_char(char c){
    while(!(USART1-> SR & USART_SR_TXE));
    USART1->DR = c;
}

void usart_send_string(char* string){
    while(*string)
        usart_send_char(*string++);
}


void vBlinkTask ( void * pvParameters ) {
    ( void ) pvParameters ;
    while (1)
    {
        GPIOC -> BSRR = GPIO_BSRR_BR13 ; // LED ON
        vTaskDelay ( pdMS_TO_TICKS (100) ) ;
        GPIOC -> BSRR = GPIO_BSRR_BS13 ; // LED OFF
        vTaskDelay ( pdMS_TO_TICKS (100) ) ;
    }
}

void vTelemetryTask ( void * pvParameters ) {
    ( void ) pvParameters ;
    char buff[128] = {0};
    uint32_t lastcount = 0;
    uint32_t diferencia = 0;
    while (1)
    {
        diferencia = ulIdleCycleCount - lastcount;
        lastcount = ulIdleCycleCount;
        sprintf(buff,"Sistema Operativo Ejecutando idle: %ld\n",diferencia);
        usart_send_string(buff);
        vTaskDelay ( pdMS_TO_TICKS (2000) );
    }
}


void vApplicationIdleHook( void  )
{
/* incrementa la variable */
    ulIdleCycleCount++;
}

void usart1_init(void){
    RCC->APB2ENR |= RCC_APB2ENR_USART1EN | RCC_APB2ENR_IOPAEN | RCC_APB2ENR_AFIOEN ;
    GPIOA->CRH &= ~(GPIO_CRH_CNF10 | GPIO_CRH_MODE10);
    GPIOA->CRH &= ~(GPIO_CRH_CNF9 | GPIO_CRH_MODE9);
    GPIOA->CRH |= GPIO_CRH_CNF10_0;
    GPIOA->CRH |= GPIO_CRH_CNF9_1 | GPIO_CRH_MODE9;

    USART1->BRR = SystemCoreClock / 115200;
    USART1->CR1 |= USART_CR1_TE | USART_CR1_UE;

}



int main ( void ) {
    SystemCoreClockUpdate () ;
    // Habilitar reloj GPIOC
    RCC -> APB2ENR |= RCC_APB2ENR_IOPCEN ;
    // Configurar PC13 como salida push - pull a 10 MHz
    GPIOC -> CRH &= ~ GPIO_CRH_CNF13 ;
    GPIOC -> CRH |= GPIO_CRH_MODE13_0 ;
    usart1_init();
    // Crear tarea Blink
    // Stack : 256 palabras (1024 bytes ) , prioridad 2 (mayor que Telemetry)
    BaseType_t res = xTaskCreate ( vBlinkTask , " Blink " , 256 , NULL , 2 , NULL ) ;
    BaseType_t res2 = xTaskCreate ( vTelemetryTask , " Telemetry " , 256 , NULL , 1 , NULL ) ;

    if ( res == pdPASS && res2 == pdPASS)
    {
    // Arrancar scheduler
    vTaskStartScheduler () ;
    }
    // Nunca deberia llegar aqui
    for (;;) ;
}