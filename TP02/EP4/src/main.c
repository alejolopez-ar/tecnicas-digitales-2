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


void usart_init(void)
{
    // Configuración del USART1 para transmisión a 9600 baudios
    RCC->APB2ENR |= RCC_APB2ENR_USART1EN; // Habilitar el reloj para USART1

    USART1->BRR = SystemCoreClock / 9600; // Configurar el baud rate
    USART1->CR1 = USART_CR1_TE | USART_CR1_UE |
                  USART_CR1_RE | USART_CR1_RXNEIE;

    NVIC_EnableIRQ(USART1_IRQn); // Habilitar interrupción de USART1
    NVIC_SetPriority(USART1_IRQn, 2); // Establecer prioridad de la interrupción de USART1
}

void usart_send_char(char c)
{
    while (!(USART1->SR & USART_SR_TXE));   // espera buffer TX libre
    USART1->DR = c;
}

void usart_send_string(const char *s)
{
    while (*s) usart_send_char(*s++);
}

#define BUFFER_SIZE 32


volatile char buffer[BUFFER_SIZE];
volatile uint32_t buffer_index = 0;
volatile uint32_t last_rx_tick = 0;
volatile uint32_t adc_value = 0;

void USART1_IRQHandler(void){
    if(USART1->SR & USART_SR_RXNE) {
        char received = USART1->DR;                  // leer DR limpia RXNE
        if (buffer_index < BUFFER_SIZE) {
            buffer[buffer_index++] = received;
        }
    }
}


int str_cmp(const char *a, const char *b){
    while (*a && (*a == *b)) {
        a++;
        b++;
    }
    return (unsigned char)*a - (unsigned char)*b;
}

void ADC_read(void)
{
        // Leer ADC externo PA1 (canal 1)
        ADC1->SQR3 = 1; // Canal 1 en la primera posición de la secuencia
        ADC1->CR2 |= ADC_CR2_SWSTART; // Iniciar conversión (SWSTART)
        while (!(ADC1->SR & ADC_SR_EOC)); // Esperar a que la conversión termine (EOC)
        adc_value = ADC1->DR; // Leer el valor del ADC externo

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

uint8_t u16_to_str(uint16_t val, char *buf)
{
    char tmp[5];
    uint8_t i = 0;

    do {
        tmp[i++] = '0' + (val % 10);
        val /= 10;
    } while (val);

    uint8_t len = i;
    for (uint8_t j = 0; j < len; j++) {
        buf[j] = tmp[len - 1 - j];  // se invierte: salió al revés
    }
    buf[len] = '\0';
    return len;
}

int main(void)
{
    // Habilitar clocks antes de tocar cualquier periferico
    RCC->APB2ENR |= RCC_APB2ENR_AFIOEN 
                    | RCC_APB2ENR_IOPCEN 
                    | RCC_APB2ENR_IOPAEN
                    | RCC_APB2ENR_ADC1EN
                    | RCC_APB2ENR_IOPBEN;

        // Baja el CLock del ADC a 12MHz 
    RCC->CFGR &= ~RCC_CFGR_ADCPRE;       // limpiar
    RCC->CFGR |= RCC_CFGR_ADCPRE_DIV6;   // PCLK2 /6 = 12 MHz


    // PC13 output 2MHz push-pull
    GPIOC->CRH &= ~(GPIO_CRH_MODE13 | GPIO_CRH_CNF13);   // limpiar MODE+CNF de pin 13
    GPIOC->CRH |= GPIO_CRH_MODE13_1;                     // MODE=10 (2 MHz), CNF=00 (push-pull)

    GPIOA->CRH &= ~(GPIO_CRH_MODE9 | GPIO_CRH_CNF9);   // limpiar MODE+CNF de pin A9
    GPIOA->CRH |= GPIO_CRH_MODE9 | GPIO_CRH_CNF9_1;     // MODE=11 (50 MHz), CNF=10 Alternate function push-pull   

    // PA1 como entrada analógica (MODE=00, CNF=00)
    GPIOA->CRL &= ~(GPIO_CRL_MODE1 | GPIO_CRL_CNF1);     // pin 1: analog inpu

    // PB8 al PB12 output 2MHz push-pull
    GPIOB->CRH &= 0xFFF00000;
    GPIOB->CRH |= 0x00022222;

    systick_init_ms();
    usart_init();
    ADC_init();
    // PA1 como entrada analógica (MODE=00, CNF=00)
    GPIOA->CRL &= ~(GPIO_CRL_MODE1 | GPIO_CRL_CNF1);     // pin 1: analog input

    

    // Variables para guardar el momento del último cambio de cada LED
    uint32_t ultimo_tick_pc13 = tick;
    usart_send_string("Comandos:\n");
    usart_send_string("LED1ON/LED1OFF controla el del en PB9\n");
    usart_send_string("ADC1 devuelve el valor (0-4096) del adc en PA1");
    while (1)
    {
        // Control asíncrono para el LED en PC13 (ej. parpadeo cada 500 ms)
        if ((tick - ultimo_tick_pc13) >= 500) {
            GPIOC->ODR ^= GPIO_ODR_ODR13; // Alterna el estado del pin mediante XOR
            ultimo_tick_pc13 = tick;
        }


        if (buffer_index > 0 && buffer[buffer_index-1] == '\n') {
            // snapshot atómico: capturar índice y resetearlo con IRQ desactivada
            // un instante, así no se pierde nada si llega un char en el medio
            __disable_irq();
            uint32_t n = buffer_index;
            buffer_index = 0;
            __enable_irq();

            //for (uint32_t i = 0; i < n; i++) {
            //   usart_send_char(buffer[i]);
            //}
            buffer[n-1]=0;
            if(str_cmp(buffer,"LED1ON\0") == 0){
                GPIOB->ODR |= GPIO_ODR_ODR8;
            }else if(str_cmp(buffer,"LED1OFF\0") == 0){
                GPIOB->ODR &= ~GPIO_ODR_ODR8;
            }else if(str_cmp(buffer,"ADC1\0") == 0){
                char adcstring[5];
                ADC_read();
                usart_send_string("Valor del ADC= ");
                u16_to_str(adc_value,adcstring);
                usart_send_string(adcstring);
                usart_send_char('\n');
            }
        }

    }
    return 0;
}
