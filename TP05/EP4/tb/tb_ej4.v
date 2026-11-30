
`timescale 1ns/1ps

module tb_ej4;

  parameter N = 4;
  logic [N-1:0] A,B;
  logic [2:0] F; //select
  logic cout, c_msb;
  logic [N-1:0] sum; //salida
  integer errores = 0;

  ej4 #(N) DUT (
    .A(A),
    .B(B),
    .F(F),
    .sum(sum),
    .cout(cout),
    .c_msb(c_msb)
  );

  // Modelo de referencia: Y y Cin segun la tabla
  function automatic [N:0] modelo(input [N-1:0] a, b, input [2:0] f);
    logic [N-1:0] y;
    case (f[2:1])
      2'b00: y = '0;
      2'b01: y = b;
      2'b10: y = ~b;
      2'b11: y = '1;
    endcase
    return a + y + f[0];
  endfunction

  // Caso puntual con impresion, incluyendo desborde con signo
  task automatic caso(input [2:0] f, input [N-1:0] a, b, input string que);
    logic v;
    F = f; A = a; B = b;
    #1;
    // desborde: operandos A e Y del mismo signo y resultado de otro signo
    v = c_msb ^ cout;
    $display("  %-24s F=%b A=%b(%3d) B=%b(%3d) -> sum=%b(%3d) cout=%b desborde=%b",
             que, F, A, $signed(A), B, $signed(B), sum, $signed(sum), cout, v);
    if ({cout, sum} !== modelo(a, b, f)) begin
      errores++;
      $display("  FALLA esperado %b", modelo(a, b, f));
    end
  endtask

  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_ej4);

    $display("Casos pedidos (d):");
    caso(3'b000, 4'd4, 4'd2,  "Transferencia A");
    caso(3'b001, 4'd4, 4'd2,  "Incremento A+1");
    caso(3'b010, 4'd4, 4'd2,  "Suma A+B");
    caso(3'b011, 4'd4, 4'd2,  "Suma A+B+1");
    caso(3'b100, 4'd4, 4'd2,  "A + ~B");
    caso(3'b101, 4'd4, 4'd2,  "Resta A-B");
    caso(3'b110, 4'd4, 4'd2,  "Decremento A-1");
    caso(3'b111, 4'd4, 4'd2,  "Transferencia A");
    caso(3'b010, 4'b1100, 4'b0110, "Suma con acarreo");       // -4 + 6 = 2, cout=1
    caso(3'b010, 4'b0111, 4'b0001, "Suma con desborde");      //  7 + 1 = -8
    caso(3'b101, 4'b1000, 4'b0001, "Resta con desborde");     // -8 - 1 = 7
    caso(3'b110, 4'b0000, 4'b0000, "Decremento de 0");        //  0 - 1 = -1, cout=0
    caso(3'b001, 4'b1111, 4'b0000, "Incremento de 1111");     // vuelve a 0, cout=1

    // Barrido exhaustivo: todas las combinaciones de F, A y B
    for (int f = 0; f < 8; f++)
      for (int a = 0; a < 2**N; a++)
        for (int b = 0; b < 2**N; b++) begin
          F = f; A = a; B = b;
          #1;
          if ({cout, sum} !== modelo(a, b, f)) begin
            errores++;
            $display("  FALLA F=%b A=%b B=%b -> %b%b", F, A, B, cout, sum);
          end
        end
    $display("Barrido exhaustivo: %0d combinaciones", 8 * 2**(2*N));

    $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
    $finish;
  end

endmodule
