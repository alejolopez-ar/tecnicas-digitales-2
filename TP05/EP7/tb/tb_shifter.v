
`timescale 1ns/1ps

module tb_shifter;

  parameter N = 4;
  logic [N-1:0] dato;
  logic [2:0] H; //select
  logic [N-1:0] Y; //salida
  integer errores = 0;

  shifter #(N) DUT (
    .D(dato),
    .H(H),
    .Y(Y)
  );

  // Modelo de referencia
  function automatic [N-1:0] modelo(input [N-1:0] d, input [2:0] h);
    case (h)
      3'b001: return d << 1;
      3'b010: return $unsigned($signed(d) >>> 1);
      3'b011: return '0;
      3'b101: return (d << 1) | (d >> (N-1));
      3'b110: return (d >> 1) | (d << (N-1));
      default: return d;
    endcase
  endfunction

  string nombre [8] = '{"Transferencia", "SHL", "ASR", "Cero",
                        "Transferencia", "ROL", "ROR", "Transferencia"};
  logic [N-1:0] patron [4] = '{4'b1101, 4'b0110, 4'b1000, 4'b0001};

  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_shifter);

    // Patrones elegidos para distinguir cada operacion:
    // 1101: SHL/ROL difieren en el bit 0, ASR copia un 1 de signo
    // 0110: ASR copia un 0 de signo, ROR/ASR difieren
    // 1000: el 1 sale por la izquierda (SHL da 0, ROL lo trae al bit 0)
    // 0001: el 1 sale por la derecha (ASR da 0, ROR lo lleva al bit 3)
    foreach (nombre[h]) begin
      H = h;
      $display("H=%b %-14s", H, nombre[h]);
      foreach (patron[p]) begin
        dato = patron[p];
        #2;
        if (Y !== modelo(dato, H)) begin
          errores++;
          $display("    FALLA D=%b -> Y=%b (esperado %b)", dato, Y, modelo(dato, H));
        end else
          $display("    ok    D=%b -> Y=%b", dato, Y);
      end
    end

    // Barrido exhaustivo
    for (int h = 0; h < 8; h++)
      for (int d = 0; d < 2**N; d++) begin
        H = h; dato = d;
        #1;
        if (Y !== modelo(dato, H)) begin
          errores++;
          $display("  FALLA H=%b D=%b -> Y=%b", H, dato, Y);
        end
      end
    $display("Barrido exhaustivo: %0d combinaciones", 8 * 2**N);

    $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
    $finish;
  end

endmodule
