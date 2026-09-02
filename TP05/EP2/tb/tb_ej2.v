
`timescale 1ns/1ps

module tb_ej2;

  parameter N = 8;
  logic clk;
  logic reset;
  logic load;
  logic T0,T1,T2,T3;
  logic [N-1:0] out;

  ej2 #(N) DUT (
    .clk(clk),
    .reset(reset),
    .load(load),
    .T0(T0),
    .T1(T1),
    .T2(T2),
    .T3(T3),
    .a('d1),
    .b('d64),
    .c('d127),
    .d('d255),
    .R5(out)
  );

  always #5 clk = ~clk; // Clock 100 MHz


  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_ej2);
    clk = 0;
    T0 = 0;
    T1 = 0;
    T2 = 0;
    T3 = 0;
    reset = 1;

    #5
    @(negedge clk) reset = 0;

    @(negedge clk) load = 1;
    #2
    @(negedge clk) load = 0;

    #12

    @(negedge clk) T0 = 1;
    #1
    $display("T0 = 1");
    @(negedge clk) $display("R5 = %d",out);
    T0 = 0;

    @(negedge clk) T1 = 1;
    #1
    $display("T1 = 1");
    @(negedge clk) $display("R5 = %d",out);
    T1 = 0;
    
    @(negedge clk) T2 = 1;
    #1
    $display("T2 = 1");
    @(negedge clk) $display("R5 = %d",out);
    T2 = 0;

    @(negedge clk) T3 = 1;
    #1
    $display("T3 = 1");
    @(negedge clk) $display("R5 = %d",out);
    T3 = 0;


    $finish;
  end


endmodule