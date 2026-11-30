
`timescale 1ns/1ps

module tb_ram3port;

  parameter N = 4;
  logic clk;
  logic reset;
  logic WE3;
  logic [2:0]A1,A2,A3;
  logic [N-1:0] WD3;
  logic [N-1:0] RD1,RD2;
  integer errores = 0;

  ram3port #(N) DUT (
    .clk(clk),
    .reset(reset),
    .WE3(WE3),
    .A1(A1),
    .A2(A2),
    .A3(A3),
    .WD3(WD3),
    .RD1(RD1),
    .RD2(RD2)
  );

  always #5 clk = ~clk; // Clock 100 MHz

  // Escribe un dato con WE3 durante un flanco
  task automatic escribir(input [2:0] dir, input [N-1:0] dato, input we);
    @(negedge clk) A3 = dir; WD3 = dato; WE3 = we;
    @(negedge clk) WE3 = 0;
  endtask

  // Lee los dos puertos a la vez (combinacional, sin esperar flanco)
  task automatic leer(input [2:0] d1, d2, input [N-1:0] e1, e2, input string que);
    A1 = d1; A2 = d2;
    #1;
    if (RD1 !== e1 || RD2 !== e2) begin
      errores++;
      $display("  FALLA %-34s RD1(R%0d)=%b RD2(R%0d)=%b  esperado %b %b", que, d1, RD1, d2, RD2, e1, e2);
    end else
      $display("  ok    %-34s RD1(R%0d)=%b RD2(R%0d)=%b", que, d1, RD1, d2, RD2);
  endtask

  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_ram3port);
    clk = 0;
    WE3 = 0;
    WD3 = 'd0;
    A1 = 'd0;
    A2 = 'd0;
    A3 = 'd0;
    reset = 1;
    @(negedge clk)
    reset = 0;

    leer(7, 0, 4'b0000, 4'b0000, "despues de reset");

    //Escritura de R1 y R5, lectura posterior simultanea
    escribir(1, 4'b0110, 1);
    escribir(5, 4'b0101, 1);
    leer(1, 5, 4'b0110, 4'b0101, "lectura simultanea R1 y R5");

    //Se cargan todos los registros con valores distintos
    for (int k = 1; k < 8; k++) escribir(k, 4'(k + 8), 1);
    for (int k = 1; k < 8; k++) leer(k, 8 - k, 4'(k + 8), 4'(16 - k), "lectura de todos");
    leer(3, 3, 4'b1011, 4'b1011, "mismo registro por los dos puertos");

    //WE3 = 0: no escribe aunque A3 y WD3 esten puestos
    escribir(2, 4'b1111, 0);
    leer(2, 1, 4'b1010, 4'b1001, "WE3=0 no escribe R2");

    //Direccion 000: no es un registro, se lee 0 y no se escribe
    escribir(0, 4'b1111, 1);
    leer(0, 0, 4'b0000, 4'b0000, "direccion 000 lee 0000");
    for (int k = 1; k < 8; k++) leer(k, k, 4'(k + 8), 4'(k + 8), "A3=000 no modifica");

    //Lectura y escritura en el mismo ciclo: el dato nuevo aparece despues del flanco
    @(negedge clk) A3 = 4; WD3 = 4'b0001; WE3 = 1;
    leer(4, 4, 4'b1100, 4'b1100, "antes del flanco (valor viejo)");
    @(posedge clk) #1;
    leer(4, 4, 4'b0001, 4'b0001, "despues del flanco (valor nuevo)");
    @(negedge clk) WE3 = 0;

    $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
    $finish;
  end

endmodule
