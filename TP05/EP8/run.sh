#!/bin/bash
# Script bash para compilar y simular verilog
set -e
cd "$(dirname "$0")"

# Fuentes del ejercicio (los que reusan modulos de ejercicios anteriores los agregan aca)
SRCS="src/*.v ../EP3/src/ram3port.v ../EP4/src/ej4.v ../EP6/src/alu.v ../EP7/src/shifter.v"

mkdir -p sim

echo ">>> Compilando con iverilog..."
iverilog -g2012 -o sim/out $SRCS tb/*.v

echo ">>> Simulando..."
vvp -n sim/out

echo ""
echo "VCD generado: sim/dump.vcd"

# Solo pregunta si hay terminal (run_all.sh lo corre sin)
if [ -t 0 ]; then
    read -p "Abrir gtkwave? (y/n) " resp
    if [[ "$resp" == "y" || "$resp" == "Y" ]]; then
        gtkwave sim/dump.vcd
    fi
fi
