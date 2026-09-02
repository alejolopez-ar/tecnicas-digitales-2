
`timescale 1ns/1ps

module tb_intercambio;

  parameter N = 8;
  logic clk;
  logic reset_n;
  logic T3;
  logic [N-1:0] R1;
  logic [N-1:0] R2;

  intercambio #(N) dut (
    .clk(clk),
    .reset_n(reset_n),
    .T3(T3),
    .R1(R1),
    .R2(R2)
  );

  always #5 clk = ~clk; // Clock generation


  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_intercambio);
    clk = 0;
    reset_n = 0;
    T3 = 0;
    #10
    @(negedge clk)reset_n = 1;

    @(negedge clk)T3 = 1;
    #10
    @(negedge clk)T3 = 0;
    #20
    $finish;
  end


endmodule