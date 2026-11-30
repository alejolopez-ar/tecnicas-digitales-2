#!/bin/bash
# Corre todos los testbench del TP5 y resume el resultado de cada ejercicio
cd "$(dirname "$0")"

fallas=0
for ep in EP*/; do
    ep=${ep%/}
    salida=$(./$ep/run.sh </dev/null 2>&1)
    if echo "$salida" | grep -Eq "RESULTADO: +PASA"; then
        echo "$ep: PASA"
    else
        echo "$ep: FALLA"
        echo "$salida" | sed 's/^/    /'
        fallas=$((fallas + 1))
    fi
done

exit $fallas
