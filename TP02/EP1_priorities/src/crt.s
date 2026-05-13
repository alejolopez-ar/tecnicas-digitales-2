.syntax unified
.cpu cortex-m3
.thumb
.global _esstack
.word _esstack
.word reset
.word default_handler  /* 2: NMI */
.word default_handler  /* 3: HardFault */
.word default_handler  /* 4: MemManage */
.word default_handler  /* 5: BusFault */
.word default_handler  /* 6: UsageFault */
.word 0                /* 7: Reserved */
.word 0                /* 8: Reserved */
.word 0                /* 9: Reserved */
.word 0                /* 10: Reserved */
.word default_handler  /* 11: SVCall */
.word default_handler  /* 12: Debug Monitor */
.word 0                /* 13: Reserved */
.word default_handler  /* 14: PendSV */
.word SysTick_Handler  /* 15: SysTick */
.word default_handler /* 16: WWDG*/
.word default_handler /* 17: PVD*/
.word default_handler /* 18: TAMPER*/
.word default_handler /* 19: RTC*/
.word default_handler /* 20: FLASH*/
.word default_handler /* 21: RCC*/
.word EXTI0_handler /* 22: EXTI0*/
.word EXTI1_handler /* 23: EXTI1*/

.thumb_func
default_handler:
b .

.thumb_func
reset:
bl main
b .
