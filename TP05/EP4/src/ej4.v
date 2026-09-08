//TP5 Ejercicio 4
//ALU parte 1

module ej4 #(parameter N = 4) (
    input logic [N-1:0] A,B,
    input logic [2:0] F, //select
    output logic Cout,
    output logic [N-1:0] S //salida
);
    logic [N-1:0] Y;
    assign Y = B*F[1] + ~B*F[2];

    assign {Cout,S} = A + Y + F[0];
endmodule