module shifter #(parameter N = 8) 
              (input logic [N-1:0] B,
               input logic [1:0] H_select,
               input logic IL, IR,
               output logic [N-1:0] H);

  always_comb
    case (H_select)
      2'b00: H = B;
      2'b01: H = {IR, B[N-1:1]};
      2'b10: H = {B[N-2:0], IL};
      2'b11: H = 'b0;
    endcase
endmodule
