#!/bin/bash
# Genera las capturas de formas de onda (8 senales del Lab, en hex) desde sim/*.vcd.
# gtkwave las imprime a PDF (vectorial, fondo blanco) y se convierten a PNG.
# Cada programa se parte en tramos para que los buses se lean completos.
# Necesita ./run.sh corrido antes y una sesion grafica (gtkwave abre una ventana
# un instante por tramo).
# Salida: capturas/<nombre>.pdf y capturas/<nombre>.png
set -e
cd "$(dirname "$0")"
mkdir -p capturas
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
# misma vista que tb/arm.gtkw pero con la ventana mas ancha: en la impresion la
# letra queda proporcionalmente mas chica y entran los 8 digitos de cada bus
sed 's/^\[size\].*/[size] 2400 330/' tb/arm.gtkw > "$tmp/c.gtkw"

# captura <nombre> <vcd> <desde ns> <hasta ns>
captura() {
    local nombre=$1 vcd=$2 t0=$3 t1=$4
    cat > "$tmp/c.tcl" <<TCL
gtkwave::setZoomRangeTimes ${t0}000 ${t1}000
gtkwave::setMarker ${t0}000
gtkwave::/File/Print_To_File PDF {A4} Full $PWD/capturas/$nombre.pdf
gtkwave::/File/Quit
TCL
    gtkwave -S "$tmp/c.tcl" "sim/$vcd.vcd" "$tmp/c.gtkw" >/dev/null 2>&1
    # El PDF tiene la hoja entera: se rasteriza a 200 dpi, se recorta el margen y
    # despues todo lo que queda debajo de la ultima senal (ultima fila con el
    # fondo gris de la columna de nombres, ignorando el marco de abajo)
    pdftoppm -png -r 200 -singlefile "capturas/$nombre.pdf" "$tmp/p"
    magick "$tmp/p.png" -trim +repage "$tmp/p.png"
    local h w y
    w=$(magick identify -format %w "$tmp/p.png")
    h=$(magick identify -format %h "$tmp/p.png")
    y=$(magick "$tmp/p.png" -crop 1x+60+0 +repage txt:- |
        awk -F'[,:]' -v lim=$((h * 9 / 10)) 'NR > 1 && $2 < lim && !/#FFFFFF|#000000/ {y = $2} END {print y}')
    magick "$tmp/p.png" -crop ${w}x$((y + 6))+0+0 +repage \
        -bordercolor white -border 20 "capturas/$nombre.png"
    echo "capturas/$nombre.png  ($t0-$t1 ns)"
}

# memfile.dat en el procesador original: 19 ciclos (20-210 ns) en 2 tramos
captura 1a_memfile_ciclos01-09   original       0 110
captura 1b_memfile_ciclos09-19   original     100 210
# memfile2 (Lab 9, EOR y LDRB): 13 ciclos (20-150 ns)
captura 2_memfile2_ciclos01-13   arm_memfile2   0 150
# memfile3 (CMP, shifter, EOR, LDRB): 83 ciclos (20-850 ns) en 4 tramos
captura 3a_memfile3_ciclos01-21  arm_memfile3   0 230
captura 3b_memfile3_ciclos21-42  arm_memfile3 220 440
captura 3c_memfile3_ciclos42-63  arm_memfile3 430 650
captura 3d_memfile3_ciclos63-83  arm_memfile3 640 850
