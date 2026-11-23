#!/bin/bash
# Ensambla un .s de ARM y genera el .dat para $readmemh (una palabra hex por linea)
# Uso: ./asm2dat.sh programa.s [salida.dat]   (por defecto programa.dat)
set -e
src="$1"
dat="${2:-${src%.s}.dat}"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

arm-none-eabi-as -march=armv4 -mlittle-endian -o "$tmp/p.o" "$src"
arm-none-eabi-objcopy -O binary -j .text "$tmp/p.o" "$tmp/p.bin"
# od lee palabras de 32 bits en el orden del host (little endian, x86) = palabra ARM
od -An -v -tx4 -w4 "$tmp/p.bin" | tr -d ' ' | tr 'a-f' 'A-F' > "$dat"
echo "$dat: $(wc -l < "$dat") instrucciones"
