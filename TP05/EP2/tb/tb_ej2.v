
`timescale 1ns/1ps

module tb_ej2;

  parameter N = 8;
  logic clk;
  logic reset;
  logic load;
  logic T0,T1,T2,T3;
  logic [N-1:0] out;
  integer errores = 0;

  ej2 #(N) DUT (
    .clk(clk),
    .reset(reset),
    .load(load),
    .T0(T0),
    .T1(T1),
    .T2(T2),
    .T3(T3),
    .a(8'd1),
    .b(8'd64),
    .c(8'd127),
    .d(8'd255),
    .R5(out)
  );

  always #5 clk = ~clk; // Clock 100 MHz

  // Activa un unico Ti durante un ciclo y verifica R5 despues del flanco
  task automatic transferir(input [3:0] T, input [N-1:0] esperado, input string que);
    @(negedge clk) {T3, T2, T1, T0} = T;
    #1 $display("%s  S=%b en=%b", que, DUT.S, DUT.R5_en);
    @(posedge clk) #1;
    if (out !== esperado) begin
      errores++;
      $display("  FALLA R5 = %0d (esperado %0d)", out, esperado);
    end else
      $display("  ok    R5 = %0d", out);
    @(negedge clk) {T3, T2, T1, T0} = 4'b0000;
  endtask

  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_ej2);
    clk = 0;
    {T3, T2, T1, T0} = 4'b0000;
    load = 0;
    reset = 1;

    @(negedge clk) reset = 0;

    // Carga R0..R3 = 1, 64, 127, 255
    @(negedge clk) load = 1;
    @(negedge clk) load = 0;

    transferir(4'b0001, 1,   "T0: R5 <- R0");
    transferir(4'b0010, 64,  "T1: R5 <- R1");
    transferir(4'b0100, 127, "T2: R5 <- R2");
    transferir(4'b1000, 255, "T3: R5 <- R3");
    transferir(4'b0000, 255, "Ninguno: R5 mantiene");
    transferir(4'b0100, 127, "T2: R5 <- R2");

    $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
    $finish;
  end

endmodule
