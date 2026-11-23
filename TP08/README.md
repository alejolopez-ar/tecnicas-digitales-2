# TP8 - Procesador ARM de ciclo único en SystemVerilog

Procesador ARM de ciclo único de Harris & Harris (*Digital Design and Computer Architecture, ARM Edition*, Lab 9), con las modificaciones que pide la cátedra:

1. Puntos 1 y 2 del Lab 9: el procesador original (`original/`) corre `memfile.dat`.
2. Se agregan **CMP** y un **shifter** sobre el operando 2 de las instrucciones de procesamiento de datos.
3. Se agregan dos instrucciones: **EOR** y **LDRB** (las que propone el ejercicio de referencia).
4. Testbench y programas de prueba que verifican CMP, shifter, EOR, LDRB y que lo anterior sigue andando.

## Cómo correr

```bash
./run.sh
```

Requiere `iverilog` (`-g2012`), `gtkwave` y `arm-none-eabi-as` (binutils, para ensamblar los programas). La consigna menciona Quartus; acá se simula con iverilog, como el resto de los TP. El código es el del libro, así que es sintetizable igual.

`run.sh` ensambla `prog/*.s`, compila y corre cinco simulaciones. Cada una se autoverifica y el script termina con `RESULTADO: PASA/FALLA`:

| Corrida | Procesador | Programa | Éxito |
|---|---|---|---|
| `libro` | `original/` + testbench del libro sin cambios | `memfile.dat` | imprime `Simulation succeeded` |
| `original` | `original/` + `tb/tb_arm.sv` | `memfile.dat` | mem[0x64] = 7 |
| `arm_memfile` | `src/` (modificado) | `memfile.dat` | mem[0x64] = 7 (regresión) |
| `arm_memfile2` | `src/` | `memfile2` (Lab 9: EOR, LDRB) | mem[0x80] = 0xFE |
| `arm_memfile3` | `src/` | `memfile3` (CMP, shifter, EOR, LDRB) | mem[0x64] = 0xAA |

Salidas:
- `resultados/<corrida>.md`: tabla ciclo a ciclo con el formato de la Tabla 1 del Lab (desensamblado, PC, Instr, SrcA, SrcB, Branch, ALUResult, Flags, CondEx, WriteData, MemWrite, ReadData).
- `sim/<corrida>.txt` (salida cruda) y `sim/<corrida>.vcd` (formas de onda; `sim/` no se versiona).
- `tb/arm.gtkw`: las 8 señales que pide el Lab, en ese orden y en hex (clk, reset, PC, Instr, ALUResult, WriteData, MemWrite, ReadData). `tb/arm_debug.gtkw` agrega SrcA, ShiftedB, SrcB, ALUControl, ALUFlags, Flags, CondEx, NoWrite, RegWrite, ByteLoad, LoadData y Result.

### Capturas

```bash
./capturas.sh      # despues de ./run.sh; necesita sesion grafica
```

Genera `capturas/*.pdf` (vectorial) y `capturas/*.png` (200 dpi) con las 8 señales del Lab en hex. gtkwave las imprime por script con un zoom fijo por tramo, partidas para que cada bus se lea completo:

| Archivo | Programa | Tramo |
|---|---|---|
| `1a_memfile_ciclos01-09`, `1b_memfile_ciclos09-19` | `memfile.dat` en `original/` | 0–110 y 100–210 ns |
| `2_memfile2_ciclos01-13` | `memfile2` | 0–150 ns |
| `3a`…`3d_memfile3_ciclos…` | `memfile3` | 4 tramos de ~21 ciclos, 0–850 ns |

Los tramos se superponen un ciclo. El valor que aparece junto al nombre de cada señal es el del inicio del tramo. Al terminar con éxito, el testbench espera medio ciclo antes del `$finish`, para que la última instrucción quede completa en la forma de onda.

Para mirarlas a mano:

```bash
gtkwave sim/original.vcd     tb/arm.gtkw      # puntos 1-2
gtkwave sim/arm_memfile2.vcd tb/arm.gtkw      # punto 4, programa del Lab
gtkwave sim/arm_memfile3.vcd tb/arm_debug.gtkw
```

## Estructura

```
original/      arm_single.sv, alu.sv (ALU original.sv) y memfile.dat de la cátedra, sin cambios
src/arm.sv     procesador modificado; cada cambio está marcado con "TP08:"
src/alu.sv     ALU con ALUControl de 3 bits (+EOR)
src/shifter.sv shifter de la presentación "Barrel shifter"
tb/tb_arm.sv   testbench parametrizado por plusargs (+MEMFILE, +ADDR, +DATA, +ALLOW, +VCD)
prog/          armtest.s (memfile.dat desensamblado), memfile2.s, memfile3.s, asm2dat.sh, tabla.py
Diagramas/     datapath.drawio y control.drawio (+ .png), cambios en color
resultados/    tablas ciclo a ciclo de cada corrida
capturas/      formas de onda por tramos (./capturas.sh)
```

`prog/asm2dat.sh programa.s` ensambla con `arm-none-eabi-as -march=armv4` y genera el `.dat` para `$readmemh`. Se validó reensamblando `armtest.s`: el resultado es idéntico byte a byte al `memfile.dat` de la cátedra. (Es lo mismo que hace armconverter.com, pero queda en el script.)

## Puntos 1 y 2: procesador original

El testbench del libro imprime `Simulation succeeded`: la última instrucción, `STR R2, [R0, #100]`, escribe **7 en la dirección 100 (0x64)**. Antes hay una escritura intermedia de 7 en 0x60 (`STR R7, [R3, #84]`).

Tabla 1 del Lab (19 primeros ciclos, `resultados/original.md`). Valores en hex, Flags en binario. Flags son las banderas guardadas, las que evalúa la condición de la instrucción de ese ciclo:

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

- La simulación mantiene `reset` en 1 durante 22 ns (dos flancos). Esos ciclos no se cuentan: el ciclo 1 es el de la primera instrucción, que en la Tabla 1 del Lab figura con reset = 1. Los ciclos 1 a 3 coinciden con el ejemplo del Lab.
- `xxxxxxxx` en ReadData: la memoria de datos no está inicializada; WriteData es x cuando `Instr[3:0]` apunta a un registro todavía sin escribir (en las instrucciones con inmediato RD2 lee lo que sea que haya en ese campo, no se usa).
- Ciclo 9 (`BEQ`): CondEx = 0, el salto no se toma. Ciclo 11 (`BGE`): se toma (PC pasa de 0x28 a 0x30). Ciclo 17: `ADD PC, PC, R0` escribe PC+8 en el PC y saltea una instrucción.

## Punto 2.5: CMP y shifter

**CMP** (clase 24). CMP es un SUB que no guarda el resultado y siempre actualiza las banderas, así que el datapath no cambia:
- ALU Decoder: `cmd = 1010`, `S = 1` → `ALUControl = SUB`, `FlagW = 11` y una señal nueva **`NoWrite = 1`**.
- Lógica condicional: `RegWrite = RegW · CondEx · NoWrite'`.

**Shifter** (clase 24 y presentación del barrel shifter). Entre RD2 y el mux de SrcB se agrega `shifter`, con `shamt5 = Instr[11:7]` y `sh = Instr[6:5]` (00 LSL, 01 LSR, 10 ASR, 11 ROR). La unidad de control no cambia.
- WriteData (el dato de `STR`) sigue siendo RD2 **sin desplazar**: el shifter solo alimenta a la ALU.
- En las DP con inmediato no interviene (ALUSrc = 1). En las DP de registro del programa original `Instr[11:4] = 0`, es decir LSL #0, que no cambia el valor: por eso `memfile.dat` sigue pasando.

## Punto 3: EOR y LDRB

**EOR** (`cmd = 0001`). La ALU necesita una quinta operación, así que **ALUControl pasa a 3 bits** (en decode, controller, arm, datapath y alu): 000 ADD, 001 SUB, 010 AND, 011 ORR, 100 EOR. C y V se calculan solo con `ALUControl[2:1] = 00` (antes `ALUControl[1] = 0`, que con 3 bits incluiría a EOR) y `FlagW[0]` sigue siendo solo ADD/SUB, así que `EORS` actualiza N y Z y deja C y V.

**LDRB** (LDR con el bit B = `Funct[2]` = 1). Tiene los mismos controles que LDR más una salida nueva del Main Decoder, **`ByteLoad = (Op == 01) · L · B`**. En el datapath, un **selector de byte** toma `ReadData[8·ALUResult[1:0] +: 8]` (little endian) y lo extiende con ceros; un mux controlado por ByteLoad elige entre la palabra y el byte antes de `resmux`. La memoria de datos sigue siendo de palabras: se lee la palabra entera y se elige el byte afuera.

### Main Decoder (Tabla 2 del Lab, extendida)

| Op | Funct5 | Funct2 (B) | Funct0 | Tipo | Branch | MemtoReg | MemW | ALUSrc | ImmSrc | RegW | RegSrc | ALUOp | **ByteLoad** |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| 00 | 0 | X | X | DP Reg | 0 | 0 | 0 | 0 | XX | 1 | 00 | 1 | 0 |
| 00 | 1 | X | X | DP Imm | 0 | 0 | 0 | 1 | 00 | 1 | X0 | 1 | 0 |
| 01 | X | X | 0 | STR | 0 | X | 1 | 1 | 01 | 0 | 10 | 0 | 0 |
| 01 | X | 0 | 1 | LDR | 0 | 1 | 0 | 1 | 01 | 1 | X0 | 0 | 0 |
| 01 | X | 1 | 1 | **LDRB** | 0 | 1 | 0 | 1 | 01 | 1 | X0 | 0 | **1** |
| 10 | X | X | X | B | 1 | 0 | 0 | 1 | 10 | 0 | X1 | 0 | 0 |

### ALU Decoder (Tabla 3 del Lab, extendida)

| ALUOp | Funct4:1 (cmd) | Funct0 (S) | Tipo | ALUControl2:0 | FlagW1:0 | **NoWrite** |
|---|---|---|---|---|---|---|
| 0 | X | X | No DP | 000 | 00 | 0 |
| 1 | 0100 | 0 / 1 | ADD | 000 | 00 / 11 | 0 |
| 1 | 0010 | 0 / 1 | SUB | 001 | 00 / 11 | 0 |
| 1 | 0000 | 0 / 1 | AND | 010 | 00 / 10 | 0 |
| 1 | 1100 | 0 / 1 | ORR | 011 | 00 / 10 | 0 |
| 1 | **0001** | 0 / 1 | **EOR** | **100** | 00 / 10 | 0 |
| 1 | **1010** | 1 | **CMP** | 001 | 11 | **1** |

### Diagramas

`Diagramas/datapath.drawio` (Fig. 7.13 del libro) y `Diagramas/control.drawio` (Fig. 7.14, con las dos tablas), exportados a `.png`. Gris: original; naranja: bloque modificado; rojo: agregado.

- Datapath: shifter entre RD2 y el mux de SrcB, ALU con ALUControl de 3 bits y EOR, selector de byte + mux ByteLoad antes de `resmux`.
- Control: entrada Funct2 y salida ByteLoad del Main Decoder; ALUControl de 3 bits y NoWrite en el ALU Decoder; compuerta de RegWrite con NoWrite negado.

## Punto 4: programas de prueba

### memfile2 (Lab 9, sin cambios)

`prog/memfile2.s`, el programa del ejercicio de referencia. R1 = 0xFF, R2 = 0x1FE se guarda en 0xC4; `EOR R3, R1, #77` = 0xB2, R4 = 0x12, R5 = 0xC4; `LDRB` lee 0xFE (byte 0) y 0x01 (byte 1); `SUBS` da 0xFD > 0 y `BGT` salta a HERE.

**La última instrucción, `STR R6, [R4, #110]`, escribe 0xFE en la dirección 0x80 (128)**, en el ciclo 13:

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

### memfile3 (propio)

`prog/memfile3.s` (86 instrucciones) prueba lo que memfile2 no toca: CMP, los cuatro desplazamientos y EORS. Es autoverificado: cada prueba compara con `CMP` y salta a `FAIL` si no da. R12 tiene el número de prueba, así que una falla escribe ese número en mem[0x68] y el testbench la informa. Si todo da, escribe **0xAA en 0x64** (ciclo 83).

| # | Prueba | Cómo |
|---|---|---|
| 1 | LSL, LSR | `ADD R2, R0, R1, LSL #24` = 0x81000000 y de vuelta con `LSR #24` |
| 2 | ASR | `ASR #24` de 0x81000000 = 0xFFFFFF81 (extiende el signo) |
| 3 | ROR | 0x81 `ROR #4` = 0x10000008 |
| 4 | shifter con ORR y SUB | `ORR R3, R1, R1, LSL #8` = 0x8181, `SUB ... LSL #8` vuelve a 0x81 |
| 5 | EOR | con inmediato y con registro desplazado |
| 6 | EORS | pone N y Z, **no toca C** (C = 1 de un CMP anterior se mantiene) |
| 7 | Banderas de CMP | Z (iguales), N y C = 0 (menor), C = 1 (HI), V = 1 (`CMP R2, R3, LSL #24`: 0x81000000 − 0x7F000000 desborda) |
| 8 | CMP no escribe | el campo Rd de CMP es 0: después de `CMP R1, #1` (resultado 0x80) R0 tiene que seguir en 0 |
| 9 | LDRB | guarda 0xC4332211 y lee los 4 bytes (0xC4 prueba la extensión con ceros) y la palabra con LDR |

Los inmediatos son de 8 bits sin rotación (la extensión del libro no implementa el campo `rot`), así que las constantes grandes se arman con el shifter. Tabla completa: `resultados/arm_memfile3.md`.

**Pruebas de mutación.** Para confirmar que memfile3 detecta errores, se introdujo un bug por vez en una copia del procesador. Todos hacen fallar la simulación:

| Bug introducido | Falla en la prueba |
|---|---|
| Sin `~NoWrite` en RegWrite (CMP escribe R0) | 7: `CMP R1, #1` deja R0 = 0x80, la constante 0x7F sale mal y no hay overflow. La escritura de falla va a 0x82000068 porque R0 también quedó corrompido |
| ASR como LSR | 2 |
| ROR como LSR | 3 |
| Sin shifter (SrcB = RD2) | 2 |
| EOR actualiza C y V (FlagW0 = 1) | 6 |
| CMP sin actualizar C y V (FlagW = 10) | 6 |
| EOR calcula OR | 5 |
| Selector de byte: byte 1 = byte 0 | 9 |
| ByteLoad también en LDR | 9 |

## Notas y limitaciones

- **imem pasa de 64 a 128 palabras** (memfile3 ocupa 86) y el programa se elige con `+MEMFILE=`; si no se pasa, lee `memfile.dat` como el original. `dmem` sigue de 64 palabras.
- Igual que el libro, no hay desplazamiento por registro (`Instr[4] = 1`), ni carry de salida del shifter (LSL/LSR/ASR/ROR con S no actualizan C con el bit desplazado), ni rotación de inmediatos, ni offsets negativos o write-back en LDR/STR. STRB no está implementado.
- iverilog avisa `sorry: constant selects in always_* processes are not fully supported` en los `always_comb` que usan un rango de un vector: solo significa que el proceso es sensible a todo el vector, no cambia el resultado. `run.sh` filtra el aviso.
