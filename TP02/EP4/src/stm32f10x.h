#ifndef __STM32F10X_H
#define __STM32F10X_H

#include <stdint.h>

/* GPIO Registers */
typedef struct {
    volatile uint32_t CRL;
    volatile uint32_t CRH;
    volatile uint32_t IDR;
    volatile uint32_t ODR;
    volatile uint32_t BSRR;
    volatile uint32_t BRR;
    volatile uint32_t LCKR;
} GPIO_TypeDef;

/* RCC Registers */
typedef struct {
    volatile uint32_t CR;
    volatile uint32_t CFGR;
    volatile uint32_t CIR;
    volatile uint32_t APB2RSTR;
    volatile uint32_t APB1RSTR;
    volatile uint32_t AHBENR;
    volatile uint32_t APB2ENR;
    volatile uint32_t APB1ENR;
    volatile uint32_t BDCR;
    volatile uint32_t CSR;
} RCC_TypeDef;

/* AFIO Registers */
typedef struct {
    volatile uint32_t EVCR;
    volatile uint32_t MAPR;
    volatile uint32_t EXTICR[4];
    uint32_t RESERVED0;
    volatile uint32_t MAPR2;
} AFIO_TypeDef;

/* EXTI Registers */
typedef struct {
    volatile uint32_t IMR;
    volatile uint32_t EMR;
    volatile uint32_t RTSR;
    volatile uint32_t FTSR;
    volatile uint32_t SWIER;
    volatile uint32_t PR;
} EXTI_TypeDef;

/* ADC Registers */
typedef struct {
    volatile uint32_t SR;
    volatile uint32_t CR1;
    volatile uint32_t CR2;
    volatile uint32_t SMPR1;
    volatile uint32_t SMPR2;
    volatile uint32_t JOFR[4];
    volatile uint32_t HTR;
    volatile uint32_t LTR;
    volatile uint32_t SQR[3];
    volatile uint32_t JSQR;
    volatile uint32_t JDR[4];
    volatile uint32_t DR;
} ADC_TypeDef;

/* USART Registers */
typedef struct {
    volatile uint32_t SR;
    volatile uint32_t DR;
    volatile uint32_t BRR;
    volatile uint32_t CR1;
    volatile uint32_t CR2;
    volatile uint32_t CR3;
    volatile uint32_t GTPR;
} USART_TypeDef;

/* SysTick Registers */
typedef struct {
    volatile uint32_t CTRL;
    volatile uint32_t LOAD;
    volatile uint32_t VAL;
    volatile uint32_t CALIB;
} SysTick_TypeDef;

/* NVIC Registers (Partial) */
typedef struct {
    volatile uint32_t ISER[8];
    uint32_t RESERVED0[24];
    volatile uint32_t ICER[8];
    uint32_t RESERVED1[24];
    volatile uint32_t ISPR[8];
    uint32_t RESERVED2[24];
    volatile uint32_t ICPR[8];
    uint32_t RESERVED3[24];
    volatile uint32_t IABR[8];
    uint32_t RESERVED4[56];
    volatile uint8_t  IP[240];
    uint32_t RESERVED5[644];
    volatile uint32_t STIR;
} NVIC_TypeDef;

/* Peripheral Base Addresses */
#define FLASH_BASE    0x40022000
#define RCC_BASE      0x40021000
#define ADC1_BASE     0x40012400
#define GPIOA_BASE    0x40010800
#define GPIOB_BASE    0x40010C00
#define GPIOC_BASE    0x40011000
#define EXTI_BASE     0x40010400
#define AFIO_BASE     0x40010000
#define USART1_BASE   0x40013800
#define NVIC_BASE     0xE000E100
#define SysTick_BASE  0xE000E010

/* Peripheral Instances */
#define RCC     ((RCC_TypeDef *)RCC_BASE)
#define GPIOA   ((GPIO_TypeDef *)GPIOA_BASE)
#define GPIOB   ((GPIO_TypeDef *)GPIOB_BASE)
#define GPIOC   ((GPIO_TypeDef *)GPIOC_BASE)
#define AFIO    ((AFIO_TypeDef *)AFIO_BASE)
#define EXTI    ((EXTI_TypeDef *)EXTI_BASE)
#define ADC1    ((ADC_TypeDef *)ADC1_BASE)
#define USART1  ((USART_TypeDef *)USART1_BASE)
#define NVIC    ((NVIC_TypeDef *)NVIC_BASE)
#define SysTick ((SysTick_TypeDef *)SysTick_BASE)

/* Bit Definitions */
#define RCC_APB2ENR_AFIOEN    (1 << 0)
#define RCC_APB2ENR_IOPAEN    (1 << 2)
#define RCC_APB2ENR_IOPBEN    (1 << 3)
#define RCC_APB2ENR_IOPCEN    (1 << 4)
#define RCC_APB2ENR_ADC1EN    (1 << 9)
#define RCC_APB2ENR_USART1EN  (1 << 14)

#define ADC_CR2_ADON          (1 << 0)
#define ADC_CR2_SWSTART       (1 << 22)
#define ADC_CR2_EXTTRIG       (1 << 20)
#define ADC_CR2_EXTSEL        (0x7 << 17)
#define ADC_CR2_TSVREFE       (1 << 23)
#define ADC_SR_EOC            (1 << 1)

#define SysTick_CTRL_ENABLE    (1 << 0)
#define SysTick_CTRL_TICKINT   (1 << 1)
#define SysTick_CTRL_CLKSOURCE (1 << 2)

#define USART_SR_TXE          (1 << 7)
#define USART_SR_RXNE         (1 << 5)
#define USART_CR1_UE          (1 << 13)
#define USART_CR1_TE          (1 << 3)
#define USART_CR1_RE          (1 << 2)
#define USART_CR1_RXNEIE      (1 << 5)

#endif /* __STM32F10X_H */
