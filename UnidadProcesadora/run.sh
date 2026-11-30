#!/bin/bash
# Script bash para compilar y simular verilog
# Corre los tres testbench: tb_datapath (Tabla 8-7 del Mano), tb_unidadfuncional
# (barrido exhaustivo) y tb_datapath_m2 (M = 2, cuatro registros como la figura)
set -e
cd "$(dirname "$0")"

mkdir -p sim

fallas=0
for tb in tb_datapath tb_unidadfuncional tb_datapath_m2; do
    echo ">>> $tb: compilando con iverilog..."
    iverilog -g2012 -o sim/$tb -s $tb src/*.sv tb/$tb.sv
    echo ">>> $tb: simulando..."
    salida=$(vvp -n sim/$tb)
    echo "$salida"
    echo "$salida" | grep -Eq "RESULTADO: +PASA" || fallas=$((fallas + 1))
    echo ""
done

echo "Testbench con fallas: $fallas"
echo "VCD generado: sim/dump.vcd"

# Solo pregunta si hay terminal
if [ -t 0 ]; then
    read -p "Abrir gtkwave? (y/n) " resp
    if [[ "$resp" == "y" || "$resp" == "Y" ]]; then
        gtkwave sim/dump.vcd tb/datapath.gtkw
    fi
fi

exit $fallas
