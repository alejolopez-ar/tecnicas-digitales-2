| Ciclo | reset | PC | Instrucción | Instr | SrcA | SrcB | Branch | ALUResult | Flags [NZCV] | CondEx | WriteData | MemWrite | ReadData |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | `SUB R0, R15, R15` | E04F000F | 8 | 8 | 0 | 0 | 0000 | 1 | 8 | 0 | xxxxxxxx |
| 2 | 0 | 4 | `ADD R2, R0, #5` | E2802005 | 0 | 5 | 0 | 5 | 0000 | 1 | xxxxxxxx | 0 | xxxxxxxx |
| 3 | 0 | 8 | `ADD R3, R0, #12` | E280300C | 0 | C | 0 | C | 0000 | 1 | xxxxxxxx | 0 | xxxxxxxx |
| 4 | 0 | C | `SUB R7, R3, #9` | E2437009 | C | 9 | 0 | 3 | 0000 | 1 | xxxxxxxx | 0 | xxxxxxxx |
| 5 | 0 | 10 | `ORR R4, R7, R2` | E1874002 | 3 | 5 | 0 | 7 | 0000 | 1 | 5 | 0 | xxxxxxxx |
| 6 | 0 | 14 | `AND R5, R3, R4` | E0035004 | C | 7 | 0 | 4 | 0000 | 1 | 7 | 0 | xxxxxxxx |
| 7 | 0 | 18 | `ADD R5, R5, R4` | E0855004 | 4 | 7 | 0 | B | 0000 | 1 | 7 | 0 | xxxxxxxx |
| 8 | 0 | 1C | `SUBS R8, R5, R7` | E0558007 | B | 3 | 0 | 8 | 0000 | 1 | 3 | 0 | xxxxxxxx |
| 9 | 0 | 20 | `BEQ 0x58` | 0A00000C | 28 | 30 | 1 | 58 | 0010 | 0 | xxxxxxxx | 0 | xxxxxxxx |
| 10 | 0 | 24 | `SUBS R8, R3, R4` | E0538004 | C | 7 | 0 | 5 | 0010 | 1 | 7 | 0 | xxxxxxxx |
| 11 | 0 | 28 | `BGE 0x30` | AA000000 | 30 | 0 | 1 | 30 | 0010 | 1 | 0 | 0 | xxxxxxxx |
| 12 | 0 | 30 | `SUBS R8, R7, R2` | E0578002 | 3 | 5 | 0 | FFFFFFFE | 0010 | 1 | 5 | 0 | xxxxxxxx |
| 13 | 0 | 34 | `ADDLT R7, R5, #1` | B2857001 | B | 1 | 0 | C | 1000 | 1 | xxxxxxxx | 0 | xxxxxxxx |
| 14 | 0 | 38 | `SUB R7, R7, R2` | E0477002 | C | 5 | 0 | 7 | 1000 | 1 | 5 | 0 | xxxxxxxx |
| 15 | 0 | 3C | `STR R7, [R3, #84]` | E5837054 | C | 54 | 0 | 60 | 1000 | 1 | 7 | 1 | xxxxxxxx |
| 16 | 0 | 40 | `LDR R2, [R0, #96]` | E5902060 | 0 | 60 | 0 | 60 | 1000 | 1 | 0 | 0 | 7 |
| 17 | 0 | 44 | `ADD R15, R15, R0` | E08FF000 | 4C | 0 | 0 | 4C | 1000 | 1 | 0 | 0 | xxxxxxxx |
| 18 | 0 | 4C | `B 0x58` | EA000001 | 54 | 4 | 1 | 58 | 1000 | 1 | xxxxxxxx | 0 | xxxxxxxx |
| 19 | 0 | 58 | `STR R2, [R0, #100]` | E5802064 | 0 | 64 | 0 | 64 | 1000 | 1 | 7 | 1 | xxxxxxxx |
