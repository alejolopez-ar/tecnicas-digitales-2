@ memfile2.s - programa de prueba del Lab 9 (Harris & Harris), sin cambios
@ david_harris@hmc.edu and sarah_harris@hmc.edu 3 April 2014
@ Prueba EOR y LDRB. Resultado esperado: mem[0x80] = 0xFE
        .text
        .syntax unified
MAIN:   SUB   R0, R15, R15      @ R0 = 0
        ADD   R1, R0, #255      @ R1 = 0xFF
        ADD   R2, R1, R1        @ R2 = 0x1FE
        STR   R2, [R0, #196]    @ mem[0xC4] = 0x000001FE
        EOR   R3, R1, #77       @ R3 = 0xFF ^ 0x4D = 0xB2
        AND   R4, R3, #0x1F     @ R4 = 0x12
        ADD   R5, R3, R4        @ R5 = 0xC4
        LDRB  R6, [R5]          @ R6 = byte 0 de mem[0xC4] = 0xFE
        LDRB  R7, [R5, #1]      @ R7 = byte 1 de mem[0xC4] = 0x01
        SUBS  R0, R6, R7        @ R0 = 0xFD > 0
        BLT   MAIN              @ no salta
        BGT   HERE              @ salta
        STR   R1, [R4, #110]    @ no se ejecuta
        B     MAIN
HERE:   STR   R6, [R4, #110]    @ mem[0x12 + 110 = 0x80] = 0xFE
