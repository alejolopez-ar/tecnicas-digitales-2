module ram3port #(parameter M = 2, N = 8)
                 (input logic clk,
                  input logic rst_n,
                  input logic we3,
                  input logic [M-1:0] a1, a2, a3,
                  output logic [N-1:0] d1, d2,
                  input logic [N-1:0] d3);
  
  logic [N-1:0] mem[2**M-1:0];
  logic [M:0] i;

  always_ff @(posedge clk) begin
    if(!rst_n) begin
      for (i = 0; i < 2**M; i++ ) begin
          mem[i] <= 'b0;
      end
    end
    else if (we3) mem[a3] <= d3;
  end

  assign d1 = mem[a1];
  assign d2 = mem[a2];
endmodule