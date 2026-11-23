| Ciclo | reset | PC | Instrucción | Instr | SrcA | SrcB | Branch | ALUResult | Flags [NZCV] | CondEx | WriteData | MemWrite | ReadData |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | 0 | 0 | `SUB R0, R15, R15` | E04F000F | 8 | 8 | 0 | 0 | 0000 | 1 | 8 | 0 | xxxxxxxx |
| 2 | 0 | 4 | `ADD R1, R0, #255` | E28010FF | 0 | FF | 0 | FF | 0000 | 1 | C | 0 | xxxxxxxx |
| 3 | 0 | 8 | `ADD R2, R1, R1` | E0812001 | FF | FF | 0 | 1FE | 0000 | 1 | FF | 0 | xxxxxxxx |
| 4 | 0 | C | `STR R2, [R0, #196]` | E58020C4 | 0 | C4 | 0 | C4 | 0000 | 1 | 1FE | 1 | xxxxxxxx |
| 5 | 0 | 10 | `EOR R3, R1, #77` | E221304D | FF | 4D | 0 | B2 | 0000 | 1 | xxxxxxxx | 0 | xxxxxxxx |
| 6 | 0 | 14 | `AND R4, R3, #31` | E203401F | B2 | 1F | 0 | 12 | 0000 | 1 | 1C | 0 | xxxxxxxx |
| 7 | 0 | 18 | `ADD R5, R3, R4` | E0835004 | B2 | 12 | 0 | C4 | 0000 | 1 | 12 | 0 | 1FE |
| 8 | 0 | 1C | `LDRB R6, [R5]` | E5D56000 | C4 | 0 | 0 | C4 | 0000 | 1 | 0 | 0 | 1FE |
| 9 | 0 | 20 | `LDRB R7, [R5, #1]` | E5D57001 | C4 | 1 | 0 | C5 | 0000 | 1 | FF | 0 | 1FE |
| 10 | 0 | 24 | `SUBS R0, R6, R7` | E0560007 | FE | 1 | 0 | FD | 0000 | 1 | 1 | 0 | xxxxxxxx |
| 11 | 0 | 28 | `BLT 0x0` | BAFFFFF4 | 30 | FFFFFFD0 | 1 | 0 | 0010 | 0 | 12 | 0 | xxxxxxxx |
| 12 | 0 | 2C | `BGT 0x38` | CA000001 | 34 | 4 | 1 | 38 | 0010 | 1 | FF | 0 | xxxxxxxx |
| 13 | 0 | 38 | `STR R6, [R4, #110]` | E584606E | 12 | 6E | 0 | 80 | 0010 | 1 | FE | 1 | xxxxxxxx |
