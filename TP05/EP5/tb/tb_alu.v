
`timescale 1ns/1ps

module tb_alu;

  parameter N = 4;
  logic [N-1:0] a,b;
  logic [3:0] F; //select
  logic cout;
  logic [N-1:0] result; //salida
  integer errores = 0;

  alu #(N) DUT (
    .a(a),
    .b(b),
    .F(F),
    .cout(cout),
    .result(result)
  );

  // Modelo de referencia de la ALU
  function automatic [N-1:0] modelo(input [N-1:0] a, b, input [3:0] f);
    if (!f[3]) begin
      case (f[2:1])
        2'b00: return a + f[0];
        2'b01: return a + b + f[0];
        2'b10: return a + ~b + f[0];
        2'b11: return a - 1 + f[0];
      endcase
    end else begin
      case (f[2:1])
        2'b00: return a & b;
        2'b01: return a | b;
        2'b10: return a ^ b;
        2'b11: return ~a;
      endcase
    end
  endfunction

  task automatic caso(input [3:0] f, input [N-1:0] x, y, input string que);
    F = f; a = x; b = y;
    #1;
    $display("  %-16s F=%b a=%b b=%b -> result=%b", que, F, a, b, result);
    if (result !== modelo(x, y, f)) begin
      errores++;
      $display("  FALLA esperado %b", modelo(x, y, f));
    end
  endtask

  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_alu);

    $display("Seccion aritmetica (a=4, b=2):");
    caso(4'b0000, 4'd4, 4'd2, "A");
    caso(4'b0001, 4'd4, 4'd2, "A+1");
    caso(4'b0010, 4'd4, 4'd2, "A+B");
    caso(4'b0011, 4'd4, 4'd2, "A+B+1");
    caso(4'b0100, 4'd4, 4'd2, "A+~B");
    caso(4'b0101, 4'd4, 4'd2, "A-B");
    caso(4'b0110, 4'd4, 4'd2, "A-1");
    caso(4'b0111, 4'd4, 4'd2, "A");

    $display("Seccion logica (a=1100, b=1010, cubre las 4 combinaciones de bits):");
    caso(4'b1000, 4'b1100, 4'b1010, "AND");
    caso(4'b1010, 4'b1100, 4'b1010, "OR");
    caso(4'b1100, 4'b1100, 4'b1010, "XOR");
    caso(4'b1110, 4'b1100, 4'b1010, "NOT A");
    // F[0] no influye en la seccion logica
    caso(4'b1001, 4'b1100, 4'b1010, "AND (F0=1)");
    caso(4'b1011, 4'b1100, 4'b1010, "OR  (F0=1)");
    caso(4'b1101, 4'b1100, 4'b1010, "XOR (F0=1)");
    caso(4'b1111, 4'b1100, 4'b1010, "NOT (F0=1)");

    // Barrido exhaustivo de todas las operaciones
    for (int f = 0; f < 16; f++)
      for (int x = 0; x < 2**N; x++)
        for (int y = 0; y < 2**N; y++) begin
          F = f; a = x; b = y;
          #1;
          if (result !== modelo(x, y, f)) begin
            errores++;
            $display("  FALLA F=%b a=%b b=%b -> %b", F, a, b, result);
          end
        end
    $display("Barrido exhaustivo: %0d combinaciones", 16 * 2**(2*N));

    $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
    $finish;
  end

endmodule
