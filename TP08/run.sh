#!/bin/bash
# TP08 - Procesador ARM de ciclo unico
# Ensambla los programas, compila con iverilog y corre:
#   1. original/ con el testbench del libro         (memfile.dat -> "Simulation succeeded")
#   2. original/ con tb_arm (tabla de ciclos)        (memfile.dat -> mem[0x64] = 7)
#   3. src/ (modificado) con memfile.dat             (regresion   -> mem[0x64] = 7)
#   4. src/ con memfile2 (Lab 9: EOR, LDRB)          (            -> mem[0x80] = 0xFE)
#   5. src/ con memfile3 (CMP, shifter, EOR, LDRB)   (            -> mem[0x64] = 0xAA)
# La salida de cada corrida queda en sim/<nombre>.txt , la tabla en resultados/<nombre>.md y las formas de onda en sim/<nombre>.vcd
set -e
cd "$(dirname "$0")"
mkdir -p sim resultados
TOP=$PWD

echo ">>> Ensamblando programas"
for s in memfile2 memfile3; do prog/asm2dat.sh prog/$s.s; done
echo ""

# iverilog avisa "sorry: constant selects in always_*" en cada always_comb que usa
# un rango de un vector: solo significa que es sensible a todo el vector. Se filtra.
compila() {
    local out
    out=$(iverilog -g2012 "$@" 2>&1) || { echo "$out"; exit 1; }
    echo "$out" | grep -v "sorry: constant selects" || true
}

echo ">>> Compilando con iverilog"
compila -o sim/libro    -s testbench original/arm_single.sv original/alu.sv
compila -o sim/original -s tb_arm    original/arm_single.sv original/alu.sv tb/tb_arm.sv
compila -o sim/arm      -s tb_arm    src/*.sv tb/tb_arm.sv
echo ""

fallas=0

# 1. testbench del libro, sin tocar (vvp -n hace que $stop termine la simulacion)
echo ">>> libro: original/ + testbench del libro + memfile.dat"
salida=$(cd original && vvp -n "$TOP/sim/libro")
echo "$salida" | grep -v '^VCD' | tail -2
echo "$salida" | grep -q "Simulation succeeded" || fallas=$((fallas + 1))
echo ""

# corre <nombre> <binario> <dir de trabajo> <plusargs...>
corre() {
    local nombre=$1 bin=$2 dir=$3; shift 3
    echo ">>> $nombre"
    (cd "$dir" && vvp -n "$TOP/sim/$bin" +VCD="$TOP/sim/$nombre.vcd" "$@") > sim/$nombre.txt
    grep -E "Escritura|escritura|RESULTADO|Timeout" sim/$nombre.txt
    grep -Eq "RESULTADO: +PASA" sim/$nombre.txt || fallas=$((fallas + 1))
    python3 prog/tabla.py sim/$nombre.txt "$PROG" > resultados/$nombre.md
    echo ""
}

# el original lee memfile.dat del directorio de trabajo
# PROG: programa para el desensamblado de la tabla (sim/<nombre>.md)
PROG=original/memfile.dat
corre original      original original                          +ADDR=64 +DATA=7 +ALLOW=60
PROG=prog/memfile.dat
corre arm_memfile   arm      prog +MEMFILE=memfile.dat         +ADDR=64 +DATA=7 +ALLOW=60
PROG=prog/memfile2.dat
corre arm_memfile2  arm      prog +MEMFILE=memfile2.dat        +ADDR=80 +DATA=FE +ALLOW=C4
PROG=prog/memfile3.dat
corre arm_memfile3  arm      prog +MEMFILE=memfile3.dat        +ADDR=64 +DATA=AA +ALLOW=C8

if [ $fallas -eq 0 ]; then echo "RESULTADO: PASA"; else echo "RESULTADO: FALLA ($fallas)"; fi
echo "Tablas por ciclo: sim/*.txt y resultados/*.md   Formas de onda: sim/*.vcd (abrir con tb/arm.gtkw)"

# Solo pregunta si hay terminal
if [ -t 0 ]; then
    read -p "Abrir gtkwave con memfile3? (y/n) " resp
    if [[ "$resp" == "y" || "$resp" == "Y" ]]; then
        gtkwave sim/arm_memfile3.vcd tb/arm.gtkw
    fi
fi

exit $fallas
