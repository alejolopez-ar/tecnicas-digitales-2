`timescale 1ns/1ps
// Unidad de corrimiento (H select = FS[1:0])
// 00: B   01: sr B (entra IR por la izquierda)   10: sl B (entra IL por la derecha)   11: 0
module shifter #(parameter N = 8) 
              (input logic [N-1:0] B,
               input logic [1:0] H_select,
               input logic IL, IR,
               output logic [N-1:0] H);

  logic [N-1:0] sr, sl;
  assign sr = {IR, B[N-1:1]};
  assign sl = {B[N-2:0], IL};

  always_comb
    case (H_select)
      2'b00: H = B;
      2'b01: H = sr;
      2'b10: H = sl;
      2'b11: H = '0;
    endcase
endmodule
