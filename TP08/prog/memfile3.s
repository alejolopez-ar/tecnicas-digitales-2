@ memfile3.s - TP08: prueba de CMP, shifter, EOR y LDRB
@ Programa autoverificado: cada prueba compara el resultado con CMP y salta a FAIL
@ si no coincide. R12 guarda el numero de prueba en curso.
@   Exito: mem[100] = 0xAA
@   Falla: mem[104] = numero de la prueba que fallo
@ Unica escritura intermedia: la palabra de prueba de LDRB en mem[200].
@ Restricciones del procesador: inmediatos de 8 bits sin rotacion (las
@ constantes grandes se arman con el shifter) y offsets positivos.
        .text
        .syntax unified
MAIN:   SUB   R0, R15, R15          @ R0 = 0
        ADD   R1, R0, #0x81         @ R1 = 0x00000081

@ 1: LSL y LSR
        ADD   R12, R0, #1
        ADD   R2, R0, R1, LSL #24   @ R2 = 0x81000000
        ADD   R3, R0, R2, LSR #24   @ R3 = 0x00000081
        CMP   R3, #0x81
        BNE   FAIL
@ 2: ASR (numero negativo, extiende el signo)
        ADD   R12, R0, #2
        ADD   R3, R0, R2, ASR #24   @ R3 = 0xFFFFFF81
        ADD   R3, R3, #0x7F         @ R3 = 0 (solo si era 0xFFFFFF81)
        CMP   R3, #0
        BNE   FAIL
@ 3: ROR
        ADD   R12, R0, #3
        ADD   R3, R0, R1, ROR #4    @ R3 = 0x10000008
        AND   R4, R3, #0xFF         @ R4 = 0x08
        CMP   R4, #0x08
        BNE   FAIL
        ADD   R4, R0, R3, LSR #28   @ R4 = 0x1
        CMP   R4, #1
        BNE   FAIL
@ 4: shifter con ORR y SUB
        ADD   R12, R0, #4
        ORR   R3, R1, R1, LSL #8    @ R3 = 0x8181
        SUB   R3, R3, R1, LSL #8    @ R3 = 0x81
        CMP   R3, #0x81
        BNE   FAIL
@ 5: EOR (inmediato y registro desplazado)
        ADD   R12, R0, #5
        EOR   R3, R1, #0xFF         @ R3 = 0x7E
        CMP   R3, #0x7E
        BNE   FAIL
        EOR   R3, R1, R1, LSL #4    @ R3 = 0x891
        EOR   R3, R3, R1, LSL #4    @ R3 = 0x81
        CMP   R3, #0x81
        BNE   FAIL
@ 6: EORS: actualiza N y Z, no toca C ni V
        ADD   R12, R0, #6
        CMP   R1, R1                @ NZCV = 0110
        EORS  R3, R2, #1            @ R3 = 0x81000001 -> N = 1, Z = 0, C = 1 se mantiene
        BPL   FAIL
        BEQ   FAIL
        BCC   FAIL
        EORS  R3, R1, R1            @ R3 = 0 -> Z = 1
        BNE   FAIL
@ 7: CMP: banderas
        ADD   R12, R0, #7
        CMP   R1, #0x81             @ iguales: Z = 1
        BNE   FAIL
        CMP   R1, #0x82             @ 0x81 - 0x82 < 0: N = 1, C = 0
        BGE   FAIL
        BCS   FAIL
        CMP   R1, #1                @ 0x81 > 1 sin signo: C = 1, Z = 0
        BLS   FAIL
        ADD   R3, R0, #0x7F
        CMP   R2, R3, LSL #24       @ 0x81000000 - 0x7F000000: desborda, V = 1
        BVC   FAIL
@ 8: CMP no escribe el registro destino (el campo Rd de CMP es 0 = R0)
        ADD   R12, R0, #8
        CMP   R1, #1                @ resultado 0x80: si se escribiera, R0 = 0x80
        CMP   R0, #0
        BNE   FAIL
@ 9: LDRB de los 4 bytes de 0xC4332211 (el 0xC4 prueba la extension con ceros)
        ADD   R12, R0, #9
        ADD   R3, R0, #0x11
        ADD   R4, R0, #0x22
        ORR   R3, R3, R4, LSL #8
        ADD   R4, R0, #0x33
        ORR   R3, R3, R4, LSL #16
        ADD   R4, R0, #0xC4
        ORR   R3, R3, R4, LSL #24   @ R3 = 0xC4332211
        STR   R3, [R0, #200]        @ mem[200] = 0xC4332211
        ADD   R7, R0, #200
        LDRB  R5, [R7]              @ byte 0
        CMP   R5, #0x11
        BNE   FAIL
        LDRB  R5, [R7, #1]          @ byte 1
        CMP   R5, #0x22
        BNE   FAIL
        LDRB  R5, [R0, #202]        @ byte 2
        CMP   R5, #0x33
        BNE   FAIL
        LDRB  R5, [R7, #3]          @ byte 3
        CMP   R5, #0xC4
        BNE   FAIL
        LDR   R6, [R7]              @ LDR de palabra sigue andando
        CMP   R6, R3
        BNE   FAIL
@ Todo bien
        ADD   R3, R0, #0xAA
        STR   R3, [R0, #100]        @ mem[100] = 0xAA
DONE:   B     DONE
FAIL:   STR   R12, [R0, #104]       @ mem[104] = numero de prueba
        B     FAIL
