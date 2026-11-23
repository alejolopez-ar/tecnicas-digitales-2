@ armtest.s - programa de prueba del libro (Harris & Harris, Fig. 7.60)
@ Obtenido desensamblando memfile.dat. Si todo anda, escribe 7 en la direccion 100 (0x64)
        .text
        .syntax unified
MAIN:   SUB   R0, R15, R15      @ R0 = 0
        ADD   R2, R0, #5        @ R2 = 5
        ADD   R3, R0, #12       @ R3 = 12
        SUB   R7, R3, #9        @ R7 = 3
        ORR   R4, R7, R2        @ R4 = 3 OR 5 = 7
        AND   R5, R3, R4        @ R5 = 12 AND 7 = 4
        ADD   R5, R5, R4        @ R5 = 4 + 7 = 11
        SUBS  R8, R5, R7        @ R8 = 11 - 3 = 8, flags = 0010
        BEQ   END               @ no salta
        SUBS  R8, R3, R4        @ R8 = 12 - 7 = 5
        BGE   AROUND            @ salta
        ADD   R5, R0, #0        @ no se ejecuta
AROUND: SUBS  R8, R7, R2        @ R8 = 3 - 5 = -2, flags = 1000
        ADDLT R7, R5, #1        @ R7 = 11 + 1 = 12
        SUB   R7, R7, R2        @ R7 = 12 - 5 = 7
        STR   R7, [R3, #84]     @ mem[12+84 = 96] = 7
        LDR   R2, [R0, #96]     @ R2 = mem[96] = 7
        ADD   R15, R15, R0      @ PC = PC + 8 (saltea la siguiente)
        ADD   R2, R0, #14       @ no se ejecuta
        B     END               @ siempre salta
        ADD   R2, R0, #13       @ no se ejecuta
        ADD   R2, R0, #10       @ no se ejecuta
END:    STR   R2, [R0, #100]    @ mem[100] = 7
