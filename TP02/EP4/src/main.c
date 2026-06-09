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

    USART1->BRR = SystemCoreClock / 9600; // Configurar el baud rate (magia)
    USART1->CR1 = USART_CR1_TE | USART_CR1_UE |
                  USART_CR1_RE | USART_CR1_RXNEIE;

    NVIC_EnableIRQ(USART1_IRQn); // Habilitar interrupción de USART1
    NVIC_SetPriority(USART1_IRQn, 2); // Establecer prioridad de la interrupción de USART1
}

#define RX_BUFFER_SIZE  32
#define TX_BUFFER_SIZE  128
#define IDLE_MS         50   // ms sin recibir = mensaje terminado

// --- RX ---
volatile char rx_buffer[RX_BUFFER_SIZE];
volatile uint32_t buffer_index = 0;
volatile uint32_t last_rx_tick = 0;

// --- TX ring buffer ---
// main escribe en HEAD, ISR lee de TAIL.
// Empty: head == tail.  Full: (head+1) % SIZE == tail.
volatile char tx_buffer[TX_BUFFER_SIZE];
volatile uint32_t tx_head = 0;
volatile uint32_t tx_tail = 0;

// BACKEND: encola un byte en el ring y arranca el envío si estaba dormido.
// Solo bloquea si el buffer está lleno.
void usart_send_char(char c)
{
    uint32_t next = (tx_head + 1) % TX_BUFFER_SIZE;
    while (next == tx_tail);                  // espera si el buffer está lleno
    tx_buffer[tx_head] = c;
    tx_head = next;
    USART1->CR1 |= USART_CR1_TXEIE;           // kick-off (idempotente)
}

// FRONTEND: lo que usa el usuario.
void print_char(char c)
{
    usart_send_char(c);
}

void print_string(const char *s)
{
    while (*s) usart_send_char(*s++);
}

void USART1_IRQHandler(void)
{
    uint32_t sr = USART1->SR;

    // --- RX ---
    if (sr & USART_SR_RXNE) {
        char received = USART1->DR;           // leer DR limpia RXNE
        if (buffer_index < RX_BUFFER_SIZE) {
            rx_buffer[buffer_index++] = received;
        }
        last_rx_tick = tick;
    }

    // --- TX --- (solo si lo pedimos con TXEIE)
    if ((sr & USART_SR_TXE) && (USART1->CR1 & USART_CR1_TXEIE)) {
        if (tx_head == tx_tail) {
            USART1->CR1 &= ~USART_CR1_TXEIE;  // buffer vacío -> apagar IRQ
        } else {
            USART1->DR = tx_buffer[tx_tail];  // escribir DR limpia TXE
            tx_tail = (tx_tail + 1) % TX_BUFFER_SIZE;
        }
    }
}

int main(void)
{
    // Habilitar clocks antes de tocar cualquier periferico
    RCC->APB2ENR |= RCC_APB2ENR_AFIOEN 
                    | RCC_APB2ENR_IOPCEN 
                    | RCC_APB2ENR_IOPAEN;

    // PC13 output 2MHz push-pull
    GPIOC->CRH &= ~(GPIO_CRH_MODE13 | GPIO_CRH_CNF13);   // limpiar MODE+CNF de pin 13
    GPIOC->CRH |= GPIO_CRH_MODE13_1;                     // MODE=10 (2 MHz), CNF=00 (push-pull)

    GPIOA->CRH &= ~(GPIO_CRH_MODE9 | GPIO_CRH_CNF9);   // limpiar MODE+CNF de pin A9
    GPIOA->CRH |= GPIO_CRH_MODE9 | GPIO_CRH_CNF9_1;     // MODE=11 (50 MHz), CNF=10 Alternate function push-pull   

    GPIOA->CRH &= ~(GPIO_CRH_MODE10 | GPIO_CRH_CNF10);   // limpiar MODE+CNF de pin A10
    GPIOA->CRH |= GPIO_CRH_CNF10_1;                     // MODE=00 input, CNF=01 floating input
    systick_init_ms();
    usart_init();


    // Variables para guardar el momento del último cambio de cada LED
    uint32_t ultimo_tick_pc13 = tick;
    uint32_t last_tx = tick;

    while (1)
    {
        // Control asíncrono para el LED en PC13 (ej. parpadeo cada 500 ms)
        if ((tick - ultimo_tick_pc13) >= 500) {
            GPIOC->ODR ^= GPIO_ODR_ODR13; // Alterna el estado del pin mediante XOR
            ultimo_tick_pc13 = tick;
        }

        if ((tick - last_tx) >= 1000) {
            //print_string("Hola desde USART1!\r\n");
            last_tx = tick;
        }

        if (buffer_index > 0 && (tick - last_rx_tick) >= IDLE_MS) {
            // snapshot atómico: capturar índice y resetearlo con IRQ desactivada
            // un instante, así no se pierde nada si llega un char en el medio
            __disable_irq();
            uint32_t n = buffer_index;
            buffer_index = 0;
            __enable_irq();

            for (uint32_t i = 0; i < n; i++) {
                print_char(rx_buffer[i]);
            }
            print_string("\r\n");
        }
    }

    return 0;
}
