#!/usr/bin/env python3
"""Convierte la salida de tb_arm (sim/<nombre>.txt) en una tabla Markdown con el
desensamblado de cada instruccion (formato de la Tabla 1 del Lab 9).
Uso: python3 prog/tabla.py sim/original.txt prog/memfile.dat [ncyc] > sim/original.md"""
import re
import struct
import subprocess
import sys
import tempfile

txt, dat = sys.argv[1], sys.argv[2]
ncyc = int(sys.argv[3]) if len(sys.argv) > 3 else 10**9

# desensamblado del .dat con objdump
words = [int(l, 16) for l in open(dat) if l.strip()]
with tempfile.NamedTemporaryFile(suffix=".bin") as f:
    f.write(struct.pack("<%dI" % len(words), *words))
    f.flush()
    dis = subprocess.run(["arm-none-eabi-objdump", "-D", "-b", "binary", "-m", "arm", "-M", "reg-names-raw",
                          "-EL", f.name], capture_output=True, text=True, check=True).stdout
asm = {}
for line in dis.splitlines():
    m = re.match(r"\s+([0-9a-f]+):\s+[0-9a-f]{8}\s+(.*)", line)
    if m:
        asm[int(m.group(1), 16)] = re.sub(r"\s*@.*", "", m.group(2)).replace("\t", " ").upper().replace("0X", "0x")

cols = ["Ciclo", "reset", "PC", "Instr", "SrcA", "SrcB", "Branch", "ALUResult",
        "Flags [NZCV]", "CondEx", "WriteData", "MemWrite", "ReadData"]
print("| " + " | ".join(cols[:3] + ["Instrucción"] + cols[3:]) + " |")
print("|" + "---|" * (len(cols) + 1))
for line in open(txt):
    f = line.split()
    if len(f) != 13 or not f[0].isdigit():
        continue
    if int(f[0]) > ncyc:
        break
    pc = int(f[2], 16)
    # quita ceros a la izquierda en los buses, deja x como en el Lab
    h = lambda v: v if "x" in v else format(int(v, 16), "X")
    row = [f[0], f[1], h(f[2]), "`" + asm.get(pc, "?") + "`", f[3].upper(), h(f[4]), h(f[5]),
           f[6], h(f[7]), f[8], f[9], h(f[10]), f[11], h(f[12])]
    print("| " + " | ".join(row) + " |")
