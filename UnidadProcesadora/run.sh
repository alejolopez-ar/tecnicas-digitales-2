#!/bin/bash
# Script bash para compilar y simular verilog
set -e
cd "$(dirname "$0")"

mkdir -p sim

echo ">>> Compilando con iverilog..."
iverilog -g2012 -o sim/out src/*.sv tb/*.sv

echo ">>> Simulando..."
vvp sim/out

echo ""
echo "VCD generado: sim/dump.vcd"

read -p "Abrir gtkwave? (y/n) " resp
if [[ "$resp" == "y" || "$resp" == "Y" ]]; then
    gtkwave sim/dump.vcd tb/datapath.gtkw
fi
