`timescale 1ns/1ps
//Mux 2 a 1 con ancho de palabra parametrizable

module mux_2_1 #(parameter N = 8) (
    input logic [N-1:0] A, B,
    input logic sel,
    output logic [N-1:0] Y
);
    assign Y = sel ? B : A;
endmodule
