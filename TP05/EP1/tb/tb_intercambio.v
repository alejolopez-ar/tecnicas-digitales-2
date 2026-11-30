`timescale 1ns/1ps

module tb_intercambio;

  parameter N = 8;
  logic clk;
  logic reset_n;
  logic T3;
  logic [N-1:0] R1;
  logic [N-1:0] R2;
  integer errores = 0;

  intercambio #(.N(N), .R1_INI(8'd12), .R2_INI(8'd67)) dut (
    .clk(clk),
    .reset_n(reset_n),
    .T3(T3),
    .R1(R1),
    .R2(R2)
  );

  always #5 clk = ~clk; // Clock generation

  task automatic check(input [N-1:0] r1, r2, input string que);
    if (R1 !== r1 || R2 !== r2) begin
      errores++;
      $display("  FALLA %-28s R1=%0d R2=%0d (esperado R1=%0d R2=%0d)", que, R1, R2, r1, r2);
    end else
      $display("  ok    %-28s R1=%0d R2=%0d", que, R1, R2);
  endtask

  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_intercambio);
    clk = 0;
    reset_n = 0;
    T3 = 0;
    @(posedge clk) #1 check(12, 67, "reset");
    @(negedge clk) reset_n = 1;

    // T3 = 0: no cambia nada
    @(posedge clk) #1 check(12, 67, "T3=0, mantiene");

    // T3 = 1 durante un ciclo (t1 a t2 de la Figura 2): intercambio
    @(negedge clk) T3 = 1;
    @(posedge clk) #1 check(67, 12, "T3=1, intercambia");
    @(negedge clk) T3 = 0;
    @(posedge clk) #1 check(67, 12, "T3=0, mantiene");

    // T3 = 1 dos ciclos seguidos: intercambia dos veces
    @(negedge clk) T3 = 1;
    @(posedge clk) #1 check(12, 67, "T3=1, 1er flanco");
    @(posedge clk) #1 check(67, 12, "T3=1, 2do flanco");
    @(negedge clk) T3 = 0;
    #20

    $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
    $finish;
  end

endmodule
