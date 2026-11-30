
`timescale 1ns/1ps

module tb_alu;

  parameter N = 4;
  logic [N-1:0] a,b;
  logic [3:0] F; //select
  logic [3:0] flags; // V S Z C
  logic [N-1:0] result; //salida
  integer errores = 0;

  alu #(N) DUT (
    .a(a),
    .b(b),
    .F(F),
    .flags(flags),
    .result(result)
  );

  // Modelo de referencia: {flags, result}
  function automatic [N+3:0] modelo(input [N-1:0] a, b, input [3:0] f);
    logic [N-1:0] y, r;
    logic c, v;
    if (!f[3]) begin
      case (f[2:1])
        2'b00: y = '0;
        2'b01: y = b;
        2'b10: y = ~b;
        2'b11: y = '1;
      endcase
      {c, r} = a + y + f[0];
      // desborde: A e Y del mismo signo y resultado con otro signo
      v = (a[N-1] == y[N-1]) && (r[N-1] != a[N-1]);
    end else begin
      case (f[2:1])
        2'b00: r = a & b;
        2'b01: r = a | b;
        2'b10: r = a ^ b;
        2'b11: r = ~a;
      endcase
      c = 0;
      v = 0;
    end
    return {v, r[N-1], r == '0, c, r};
  endfunction

  task automatic caso(input [3:0] f, input [N-1:0] x, y, input [3:0] esperado, input string que);
    F = f; a = x; b = y;
    #1;
    $display("  %-28s F=%b a=%b(%3d) b=%b(%3d) -> result=%b(%3d) VSZC=%b",
             que, F, a, $signed(a), b, $signed(b), result, $signed(result), flags);
    if (flags !== esperado || {flags, result} !== modelo(x, y, f)) begin
      errores++;
      $display("  FALLA esperado VSZC=%b", esperado);
    end
  endtask

  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_alu);

    $display("Casos pedidos (d):");
    //                                                      VSZC
    caso(4'b0101, 4'b0011, 4'b0011, 4'b0011, "Resultado cero (3-3)");
    caso(4'b0101, 4'b0010, 4'b0101, 4'b0100, "Resultado negativo (2-5)");
    caso(4'b0010, 4'b1100, 4'b0110, 4'b0001, "Acarreo sin desborde (-4+6)");
    caso(4'b0010, 4'b0111, 4'b0001, 4'b1100, "Desborde sin acarreo (7+1)");
    caso(4'b0010, 4'b1000, 4'b1000, 4'b1011, "Desborde con acarreo (-8-8)");
    caso(4'b1000, 4'b1100, 4'b1010, 4'b0100, "Logica AND (C=V=0)");
    caso(4'b1000, 4'b1100, 4'b0011, 4'b0010, "Logica AND cero (Z=1)");
    caso(4'b1110, 4'b1111, 4'b0000, 4'b0010, "Logica NOT cero (Z=1)");
    caso(4'b1010, 4'b0101, 4'b0010, 4'b0000, "Logica OR");

    // Barrido exhaustivo: resultado y las cuatro banderas
    for (int f = 0; f < 16; f++)
      for (int x = 0; x < 2**N; x++)
        for (int y = 0; y < 2**N; y++) begin
          F = f; a = x; b = y;
          #1;
          if ({flags, result} !== modelo(x, y, f)) begin
            errores++;
            $display("  FALLA F=%b a=%b b=%b -> VSZC=%b result=%b", F, a, b, flags, result);
          end
        end
    $display("Barrido exhaustivo: %0d combinaciones", 16 * 2**(2*N));

    $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
    $finish;
  end

endmodule
