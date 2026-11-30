`timescale 1ns/1ps
// Archivo de registros de 2^M x N: una escritura sincronica y dos lecturas combinacionales
// Organizacion de la figura: decodificador de D address + compuertas de Load,
// registros R0..R(2^M-1) y dos multiplexores de lectura (A data y B data)
module ram3port #(parameter M = 2, N = 8)
                 (input logic clk,
                  input logic rst_n,
                  input logic we3,                 // Load Enable (RW)
                  input logic [M-1:0] a1, a2, a3,  // A address, B address, D address
                  output logic [N-1:0] d1, d2,     // A data, B data
                  input logic [N-1:0] d3);         // D data
  
  logic [N-1:0] mem[2**M-1:0];
  logic [2**M-1:0] load;

  // Decodificador de destino y habilitacion de carga de cada registro
  always_comb
    for (int k = 0; k < 2**M; k++)
      load[k] = we3 && (a3 == k);

  always_ff @(posedge clk) begin
    for (int k = 0; k < 2**M; k++) begin
      if (!rst_n)
        mem[k] <= '0;
      else if (load[k])
        mem[k] <= d3;
    end
  end

  // Multiplexores de lectura
  assign d1 = mem[a1];
  assign d2 = mem[a2];
endmodule
