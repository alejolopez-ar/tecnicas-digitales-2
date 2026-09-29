# include "stm32f1xx.h"
# include "FreeRTOS.h"
# include "task.h"
# include "semphr.h"
# include "queue.h"
# include <stdio.h>

volatile uint32_t ulIdleCycleCount = 0UL;
QueueHandle_t xQueue;
SemaphoreHandle_t xSemaphoreADC;
uint16_t adc_value;

void ADC1_2_IRQHandler(void){
    BaseType_t xHigherPriorityTaskWoken = pdFALSE;
    if (ADC1->SR & ADC_SR_EOC) {
        adc_value = ADC1->DR & 0x0FFF;
        ADC1->SR &= ~ADC_SR_EOC;    // limpiar EOC a mano: leer DR no lo baja en este chip
        xSemaphoreGiveFromISR(xSemaphoreADC,&xHigherPriorityTaskWoken);
    }
        
    portYIELD_FROM_ISR(xHigherPriorityTaskWoken);

}

void usart_send_char(char c){
    while(!(USART1-> SR & USART_SR_TXE));
    USART1->DR = c;
}

void usart_send_string(char* string){
    while(*string)
        usart_send_char(*string++);
}

void ADC_init(void)
{
    RCC->APB2ENR |= RCC_APB2ENR_ADC1EN;
    RCC->CFGR |= RCC_CFGR_ADCPRE_DIV6;
    ADC1->CR2 |= ADC_CR2_EXTSEL;     // EXTSEL = 111: software trigger (SWSTART)
    ADC1->CR2 |= ADC_CR2_EXTTRIG;       // EXTTRIG: habilitar disparo por evento externo
    ADC1->CR2 |= ADC_CR2_TSVREFE;       // TSVREFE: habilitar sensor de temperatura (canal 16)
    ADC1->SQR3 = 16;              // Canal 16 temperatura interna
    ADC1->SMPR1 |= ADC_SMPR1_SMP16;   // 0b111 en el campo SMP16
    ADC1->CR2 |= ADC_CR2_ADON;        // ADON: encender el ADC (primer pulso = power up)
    for(volatile int i = 0; i < 250000;i++);
    ADC1->CR2 |= ADC_CR2_CAL;
    while(ADC1->CR2 & ADC_CR2_CAL);

    
    ADC1->SR &= ~ADC_SR_EOC;
    ADC1->CR1 |= ADC_CR1_EOCIE;
    NVIC_SetPriority(ADC1_2_IRQn, 6);
    NVIC_EnableIRQ(ADC1_2_IRQn);
}

void vADCTask ( void * pvParameters ) {
    ( void ) pvParameters ;
    TickType_t ticksStart = xTaskGetTickCount();
    BaseType_t xStatus;
    while (1)
    {
        ADC1->CR2 |= ADC_CR2_SWSTART;
        xStatus=xSemaphoreTake(xSemaphoreADC,portMAX_DELAY);
        if( xStatus == pdPASS ) {    
            xQueueSendToBack(xQueue, (void*)&adc_value, 0);
        }
        vTaskDelayUntil ( &ticksStart ,pdMS_TO_TICKS (100) ) ;
    }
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
    uint16_t rValue;
    float  Vsense;
    float Tnueva = 0, Tanterior = 0, Tmedida;
    const float alpha = 0.1;
    BaseType_t xStatus;
    while (1)
    {
        xStatus=xQueueReceive(xQueue,(void*)&rValue,portMAX_DELAY);
        if( xStatus == pdPASS ) {
            Vsense = (rValue*3.3) / 4096.0;
            Tmedida = ((1.43-Vsense)/0.0043)+25;

            //Filtro IIR 1er orden
            Tnueva = alpha * Tmedida + (1.0 - alpha) * Tanterior; 
            Tanterior = Tnueva;

            sprintf(buff,"Valor del adc crudo: %d\n",rValue);
            usart_send_string(buff);
            sprintf(buff,"Temperatura cruda: %d C\n ",(int)Tmedida);
            usart_send_string(buff);
            sprintf(buff,"Temperatura filtro: %d C\n ",(int)Tnueva);
            usart_send_string(buff);
        }
    }
}


void vApplicationIdleHook( void  )
{
/* incrementa la variable */
    ulIdleCycleCount++;
}

void usart1_init(void){
    RCC->APB2ENR |= RCC_APB2ENR_USART1EN | RCC_APB2ENR_IOPAEN | RCC_APB2ENR_AFIOEN;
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
    //Crea la cola del ADC
    xQueue = xQueueCreate( 5, sizeof( uint16_t ) );
    xSemaphoreADC = xSemaphoreCreateBinary();

    usart1_init();
    ADC_init();

    // Crear tarea Blink
    // Stack : 256 palabras (1024 bytes ) , prioridad 4
    BaseType_t res = xTaskCreate ( vBlinkTask , " Blink " , 256 , NULL , 4, NULL ) ;
    BaseType_t res2 = xTaskCreate ( vTelemetryTask , " Telemetry " , 512 , NULL , 1 , NULL ) ;
    BaseType_t res3 = xTaskCreate ( vADCTask, " ADC " , 256 , NULL , 3 , NULL ) ;

    if ( res == pdPASS && res2 == pdPASS && res3 == pdPASS)
    {
    // Arrancar scheduler
    vTaskStartScheduler () ;
    }
    // Nunca deberia llegar aqui
    for (;;) ;
}