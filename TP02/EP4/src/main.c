#include "stm32f10x.h"

// Bit fields para LEDs
#define GPIOC13       (1UL << 13)

// Handlers faltantes para crt.s
void SysTick_Handler(void) {}
void EXTI0_handler(void) {}

// Implementación mínima de strcmp para evitar libc
int my_strcmp(const char *s1, const char *s2) {
    while (*s1 && (*s1 == *s2)) {
        s1++;
        s2++;
    }
    return *(unsigned char *)s1 - *(unsigned char *)s2;
}

void uart1_init(uint32_t baudrate) {
    // 1. Habilitar clocks: GPIOA, USART1
    RCC->APB2ENR |= RCC_APB2ENR_IOPAEN | RCC_APB2ENR_USART1EN;

    // 2. Configurar pines PA9 (TX) como Alternate Function Push-Pull (1011 = 0xB)
    // y PA10 (RX) como Input Floating (0100 = 0x4)
    GPIOA->CRH &= ~((0xF << 4) | (0xF << 8));
    GPIOA->CRH |= (0xB << 4) | (0x4 << 8);

    // 3. Configurar baudrate (asumiendo PCLK2 = 8MHz)
    // USARTDIV = 8,000,000 / (16 * baudrate)
    // Para 9600: BRR = 0x341
    if (baudrate == 9600) {
        USART1->BRR = 0x341;
    } else if (baudrate == 115200) {
        USART1->BRR = (4 << 4) | 5;
    }

    // 4. Habilitar USART, TX y RX
    USART1->CR1 |= USART_CR1_UE | USART_CR1_TE | USART_CR1_RE;
}

void uart1_send_char(char c) {
    while (!(USART1->SR & USART_SR_TXE));
    USART1->DR = (uint8_t)c;
}

void uart1_send_string(const char *s) {
    while (*s) {
        uart1_send_char(*s++);
    }
}

char uart1_receive_char(void) {
    while (!(USART1->SR & USART_SR_RXNE));
    return (char)(USART1->DR & 0xFF);
}

void process_command(const char *cmd) {
    if (my_strcmp(cmd, "led on") == 0) {
        GPIOC->ODR &= ~GPIOC13; // Lógica inversa en BluePill
        uart1_send_string("LED is ON\r\n");
    } else if (my_strcmp(cmd, "led off") == 0) {
        GPIOC->ODR |= GPIOC13;
        uart1_send_string("LED is OFF\r\n");
    } else if (my_strcmp(cmd, "help") == 0) {
        uart1_send_string("Available commands:\r\n");
        uart1_send_string("  led on  - Turn on PC13 LED\r\n");
        uart1_send_string("  led off - Turn off PC13 LED\r\n");
        uart1_send_string("  help    - Show this message\r\n");
    } else {
        uart1_send_string("Unknown command. Type 'help' for options.\r\n");
    }
}

int main(void) {
    // Habilitar clock GPIOC para el LED
    RCC->APB2ENR |= RCC_APB2ENR_IOPCEN;

    // Configurar PC13 como salida push-pull 2MHz
    GPIOC->CRH &= 0xFF0FFFFF;
    GPIOC->CRH |= 0x00200000;
    GPIOC->ODR |= GPIOC13; // Apagar LED inicial

    uart1_init(9600);

    uart1_send_string("\r\n--- STM32F103 CLI Started ---\r\n");
    uart1_send_string("Type 'help' for commands.\r\n> ");

    char buffer[64];
    int idx = 0;

    while (1) {
        char c = uart1_receive_char();

        if (c == '\r' || c == '\n') {
            buffer[idx] = '\0';
            uart1_send_string("\r\n");
            if (idx > 0) {
                process_command(buffer);
            }
            uart1_send_string("> ");
            idx = 0;
        } else if (c == 127 || c == '\b') { // Backspace
            if (idx > 0) {
                idx--;
                uart1_send_string("\b \b");
            }
        } else if (idx < 63) {
            buffer[idx++] = c;
            uart1_send_char(c); // Echo
        }
    }
}
