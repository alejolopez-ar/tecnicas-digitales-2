# TP5 - CPU: RTL y Módulos

Unidad Procesadora de 4 bits: archivo de registros R1–R7, ALU con banderas, unidad de corrimiento y palabra de control `HHH FFFF DDD BBB AAA`.

## Cómo correr

```bash
./run_all.sh          # corre los 8 testbench y resume PASA/FALLA
./EP4/run.sh          # un ejercicio (pregunta si abrir gtkwave)
```

Requiere `iverilog` (`-g2012`) y `gtkwave`. Cada testbench se autoverifica contra un modelo de referencia y termina con `RESULTADO: PASA/FALLA`.

Los ejercicios reusan módulos de los anteriores, no copias (ver `SRCS` en cada `run.sh`):

| EP | Módulos | Usa |
|---|---|---|
| EP1 | `intercambio` | |
| EP2 | `ej2` | |
| EP3 | `ram3port` | |
| EP4 | `ej4`, `etapa_arit` | |
| EP5 | `alu`, `etapa_logica` | EP4 |
| EP6 | `alu` (+ flags), `etapa_logica` | EP4 |
| EP7 | `shifter`, `shifter_desp`, `shifter_rot` | |
| EP8 | `up` | EP3, EP4, EP6, EP7 |

## Diagramas (`Diagramas/`, drawio)

| Inciso | Archivo |
|---|---|
| Ej. 1 | `ej1.drawio` |
| Ej. 2b | `ej2.drawio` |
| Ej. 3a | `ej3.drawio` |
| Ej. 4b | `ej4_etapa.drawio` (etapa de un bit), `ej4.drawio` (bloque N bits) |
| Ej. 5a | `ej5_etapa.drawio` |
| Ej. 5b | `ej5.drawio` |
| Ej. 6a | `ej6.drawio` |
| Ej. 7a, 7b | `ej7.drawio` |

## Respuestas

### Ej. 1
Con asignaciones no bloqueantes, R1 y R2 se cargan en el mismo flanco con el valor anterior del otro, así que no hace falta un registro temporal. El TB arranca con R1 = 12 y R2 = 67 (parámetros `R1_INI`/`R2_INI`, que por defecto valen 0 como en la consigna) y verifica: sin T3 mantiene, T3 un ciclo intercambia, T3 dos ciclos intercambia dos veces.

### Ej. 2a
| T3 | T2 | T1 | T0 | S1 | S0 | Carga R5 |
|---|---|---|---|---|---|---|
| 0 | 0 | 0 | 0 | X | X | 0 |
| 0 | 0 | 0 | 1 | 0 | 0 | 1 |
| 0 | 0 | 1 | 0 | 0 | 1 | 1 |
| 0 | 1 | 0 | 0 | 1 | 0 | 1 |
| 1 | 0 | 0 | 0 | 1 | 1 | 1 |

S1 = T2 + T3, S0 = T1 + T3, carga = T0 + T1 + T2 + T3. Como los Ti son mutuamente excluyentes, el resto de las combinaciones no se da.

**Ej. 2c:** el codificador y el mux 4:1 son combinacionales (`assign` + `always_comb`); la carga de R0–R3 y de R5 es secuencial (`always_ff`).

### Ej. 3b
Para 7 registros hacen falta **3 líneas de selección** por puerto (2² = 4 < 7 ≤ 2³ = 8). Sobra un código, el 000, que se reserva: se lee como 0000 y escribir ahí no tiene efecto (el decodificador no genera habilitación para la salida 0).

**Ej. 3e:** el TB verifica lectura simultánea de dos registros, escritura y lectura posterior de los 7, mismo registro por ambos puertos, WE3 = 0 sin escritura, A3 = 000 sin escritura y que el dato nuevo aparece recién después del flanco.

### Ej. 4a
F[2:0] = {S1, S0, Cin}

| F[2:0] | Y | Cin | Resultado |
|---|---|---|---|
| 000 | 0000 | 0 | A (transferencia) |
| 001 | 0000 | 1 | A + 1 (incremento) |
| 010 | B | 0 | A + B (suma) |
| 011 | B | 1 | A + B + 1 |
| 100 | B̄ | 0 | A + B̄ |
| 101 | B̄ | 1 | A + B̄ + 1 = A − B (sustracción) |
| 110 | 1111 | 0 | A − 1 (decremento) |
| 111 | 1111 | 1 | A (transferencia) |

**Ej. 4b:** cada bit hace Yᵢ = Bᵢ·S0 + B̄ᵢ·S1 y entra a un sumador completo con Aᵢ y Cᵢ. Las etapas se encadenan por el acarreo, con C₀ = Cin = F[0]. En el código, `etapa_arit` se instancia N veces con `generate`.

**Ej. 4d:** casos con acarreo (−4 + 6), desborde con signo (7 + 1 y −8 − 1), decremento de 0, incremento de 1111 y barrido exhaustivo de las 2048 combinaciones.

### Ej. 6
- C = cout · F̄[3]
- V = (Cₙ ⊕ Cₙ₋₁) · F̄[3]
- Z = NOR(result)
- S = result[N−1]

C y V se anulan en las operaciones lógicas (6c). Z y S siguen siempre al resultado, así que un AND que da 0 levanta Z. Las flags de la ALU son combinacionales y el registro de banderas con reloj de la Figura 1 está en la UP (EP8).

### Ej. 7
`shifter_desp` (a) y `shifter_rot` (b) son dos módulos separados; `shifter` (c) elige entre los dos con H2. Los patrones del TB (1101, 0110, 1000, 0001) distinguen SHL de ROL y ASR de ROR, y el signo copiado del ASR.

### Ej. 8
Los campos que no se usan (X) se completan con 000. Para B, 000 selecciona la entrada externa, que la ALU ignora en esas operaciones. Las operaciones de corrimiento pasan R por la ALU con F = 0000 (transferencia) y la unidad de corrimiento hace el resto.

| | Microoperación | H | F | D | B | A | Palabra `HHH FFFF DDD BBB AAA` | Hex |
|---|---|---|---|---|---|---|---|---|
| a | R2 ← R1 + 1 | 000 (–) | 0001 (A+1) | 010 (R2) | 000 (X) | 001 (R1) | `000 0001 010 000 001` | 0x0281 |
| b | R3 ← R4 + R5 | 000 (–) | 0010 (A+B) | 011 (R3) | 101 (R5) | 100 (R4) | `000 0010 011 101 100` | 0x04EC |
| c | R6 ← R6 | 000 (–) | 0000 (A) | 110 (R6) | 000 (X) | 110 (R6) | `000 0000 110 000 110` | 0x0186 |
| d | R7 ← R7 − 1 | 000 (–) | 0110 (A−1) | 111 (R7) | 000 (X) | 111 (R7) | `000 0110 111 000 111` | 0x0DC7 |
| e | R1 ← shl R1 | 001 (SHL) | 0000 (A) | 001 (R1) | 000 (X) | 001 (R1) | `001 0000 001 000 001` | 0x2041 |
| f | R2 ← ror R2 | 110 (ROR) | 0000 (A) | 010 (R2) | 000 (X) | 010 (R2) | `110 0000 010 000 010` | 0xC082 |
| g | R5 ← R3 + R1 | 000 (–) | 0010 (A+B) | 101 (R5) | 001 (R1) | 011 (R3) | `000 0010 101 001 011` | 0x054B |
| h | R6 ← R7 | 000 (–) | 0000 (A) | 110 (R6) | 000 (X) | 111 (R7) | `000 0000 110 000 111` | 0x0187 |

Para verificar las palabras, `EP8/src/up.v` arma la UP de la Figura 1 con los módulos de los ejercicios 3, 6 y 7, y `EP8/tb/tb_up.v` ejecuta la tabla. Arranca con Ri = i, cargado desde la entrada externa con A = 000, y verifica el registro destino y las banderas registradas en cada paso:

| | Resultado | VSZC |
|---|---|---|
| a | R2 = 2 | 0000 |
| b | R3 = 9 (1001) | 1100 (4 + 5 desborda en 4 bits) |
| c | R6 = 6 | 0000 |
| d | R7 = 6 | 0001 |
| e | R1 = 2 | 0000 |
| f | R2 = 1 | 0000 |
| g | R5 = 11 (1011) | 0100 |
| h | R6 = 6 | 0000 |
