# Unidad Procesadora - Punto 4

Implementación en SystemVerilog de la unidad procesadora de la figura del punto 4 (datapath del Mano, *Logic and Computer Design Fundamentals*): arquitectura Harvard, con el bus A como salida de direcciones y el bus B como salida de datos. Los puntos 1 a 3 de esta consigna están resueltos en `../TP05`.

## Cómo correr

```bash
./run.sh
```

Corre tres testbench, cada uno autoverificado (`RESULTADO: PASA/FALLA`):

| Testbench | Qué verifica |
|---|---|
| `tb_datapath` | Microoperaciones de la Tabla 8-7 del libro (N = 8, M = 3, Ri = i, Data in = 18), comparadas con la Fig. 8-12. Agrega casos de V, C, sr y F = B |
| `tb_unidadfuncional` | Barrido exhaustivo de la unidad funcional: los 15 FS × todas las A y B de 4 bits, comparando F y V, C, N, Z con un modelo de referencia |
| `tb_datapath_m2` | M = 2 (R0–R3, como la figura detallada), N = 4: la palabra de control se ajusta a M |

`tb/datapath.gtkw` abre `sim/dump.vcd` con los campos de la palabra de control separados y el nombre de cada microoperación en ASCII.

## 4.a - Vista jerárquica superior

```
datapath #(N, M)                    src/datapath.sv
├── RF      ram3port #(M, N)        archivo de registros 2^M x N
│                                   (decodificador de D address + Load, 2 mux de lectura)
├── MUXB    mux_2_1                 B data (0) / Constant in (1)  -> Bus B
├── UF      unidadfuncional         src/unidadfuncional.sv
│   ├── ALU      alu                G select = FS[3:0] -> G, V, C
│   ├── SHIFTER  shifter            H select = FS[1:0], IR = IL = 0 -> H
│   └── MUX_F    mux_2_1            MF = FS3·FS2: G (0) / H (1) -> F
│                                   N = G[N-1], Z = (G == 0)
└── MUXD    mux_2_1                 F (0) / Data in (1) -> D data
```

Salidas: `address_out` = Bus A, `data_out` = Bus B, `status` = {V, C, N, Z}.

## Palabra de control

`DA | AA | BA | MB | FS | MD | RW`, de 3M + 7 bits (16 con M = 3).

| Campo | Ancho | Función |
|---|---|---|
| DA | M | Registro destino (D address) |
| AA | M | Registro hacia Bus A (A address) |
| BA | M | Registro hacia B data (B address) |
| MB | 1 | 0 = registro, 1 = Constant in, hacia Bus B |
| FS | 4 | Función de la unidad funcional |
| MD | 1 | 0 = F, 1 = Data in, hacia el archivo de registros |
| RW | 1 | 1 = escribe en DA (Load Enable) |

## FS

| FS | MF | G select | H select | F |
|---|---|---|---|---|
| 0000 | 0 | 0000 | – | A |
| 0001 | 0 | 0001 | – | A + 1 |
| 0010 | 0 | 0010 | – | A + B |
| 0011 | 0 | 0011 | – | A + B + 1 |
| 0100 | 0 | 0100 | – | A + B̄ |
| 0101 | 0 | 0101 | – | A + B̄ + 1 (A − B) |
| 0110 | 0 | 0110 | – | A − 1 |
| 0111 | 0 | 0111 | – | A |
| 1000 | 0 | 1000 | – | A ∧ B |
| 1001 | 0 | 1001 | – | A ∨ B |
| 1010 | 0 | 1010 | – | A ⊕ B |
| 1011 | 0 | 1011 | – | Ā |
| 1100 | 1 | – | 00 | B |
| 1101 | 1 | – | 01 | sr B |
| 1110 | 1 | – | 10 | sl B |

La ALU usa G select = S2 S1 S0 ‖ Cin con la codificación del libro (la de la figura del punto 4): en las operaciones lógicas, **S0 y Cin** eligen AND/OR/XOR/NOT. La tabla del punto 1 de esta consigna elige con S1 S0; esa versión es la de `../TP05/EP5`.

## Notas de diseño

- **N y Z salen de G**, la salida de la ALU, antes del MUX F, como en la figura detallada (`Zero Detect` está conectado a la salida de la ALU). En una operación de corrimiento (MF = 1) las banderas reflejan lo que calcula la ALU en ese momento y no el resultado del shifter, igual que en el libro.
- **En operaciones lógicas V = C = 0.** El libro no las define para esas operaciones.
- **FS es de 4 bits.** La figura de bloques del punto 4 marca 5 en el bus FS, pero la figura detallada (G select de 4 bits + H select de 2 bits + MF, todos derivados de FS) y la Tabla 8-7 usan 4.
- Las direcciones de la palabra de control están **parametrizadas con M**. La figura detallada tiene 4 registros (m = 2); la Tabla 8-7 usa 8 (m = 3). Las dos configuraciones se simulan.
- El archivo de registros sigue la organización de la figura: decodificador de D address, compuertas de Load con RW y dos multiplexores de lectura. Se agrega un reset sincrónico activo en bajo, que no está en la figura.
