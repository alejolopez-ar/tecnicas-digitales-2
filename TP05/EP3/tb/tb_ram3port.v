
`timescale 1ns/1ps

module tb_ram3port;

  parameter N = 4;
  logic clk;
  logic reset;
  logic WE3;
  logic [2:0]A1,A2,A3;
  logic [N-1:0] WD3;
  logic [N-1:0] RD1,RD2;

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
    #5


    //Lee A1 = R7 y A2 = 000
    @(negedge clk)
      A1 = 'd7;
      #1
      $display("RD1 = b%b | RD2 = b%b",RD1,RD2);;
      A1 = 'd0;


    //Carga datos en R1 y R5
    @(negedge clk)
      A3 = 'd1;
      WD3 = 'b0110;
      WE3 = 1;
    @(negedge clk)
      WE3 = 0;

    @(negedge clk)
      A3 = 'd5;
      WD3 = 'b0101;
      WE3 = 1;
    @(negedge clk)
      WE3 = 0;

    //Lee R1 por A1 y R5 por A2
    @(negedge clk)
      A1 = 'd1;
      A2 = 'd5;
      #1
      $display("RD1 = b%b | RD2 = b%b",RD1,RD2);
    #10
    $finish;
  end


endmodule