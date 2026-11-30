`timescale 1ns/1ps
// ALU de la unidad funcional (G select = S2 S1 S0 || Cin, codificacion del Mano LCDF)
//
// S2 S1 S0 Cin | G
//  0  0  0  0  | A
//  0  0  0  1  | A + 1
//  0  0  1  0  | A + B
//  0  0  1  1  | A + B + 1
//  0  1  0  0  | A + ~B
//  0  1  0  1  | A + ~B + 1  (A - B)
//  0  1  1  0  | A - 1
//  0  1  1  1  | A
//  1  X  0  0  | A AND B
//  1  X  0  1  | A OR  B
//  1  X  1  0  | A XOR B
//  1  X  1  1  | NOT A
module alu #(parameter N = 8) (
    input logic [N-1:0] A,B,
    input logic [3:0] G_select,
    output logic C, V,
    output logic [N-1:0] G
);
    logic [N-1:0] Y, sum;
    logic Cout;
    logic [1:0] sel_y, sel_log;
    logic logica;

    assign sel_y   = G_select[2:1];   // S1 S0
    assign sel_log = G_select[1:0];   // S0 Cin
    assign logica  = G_select[3];     // S2

    // Parte aritmetica: Y segun S1 S0 (= G_select[2:1]), Cin = G_select[0]
    always_comb
        case (sel_y)
            2'b00: Y = '0;
            2'b01: Y = B;
            2'b10: Y = ~B;
            2'b11: Y = '1;
        endcase

    assign {Cout,sum} = A + Y + G_select[0];

    // Parte logica: S0 Cin (= G_select[1:0]) eligen la operacion
    always_comb begin
        if (!logica)
            G = sum;
        else
            case (sel_log)
                2'b00: G = A & B;
                2'b01: G = A | B;
                2'b10: G = A ^ B;
                2'b11: G = ~A;
            endcase
    end

    assign C = logica ? 1'b0 : Cout;   // en logicas C y V no tienen sentido: se fuerzan a 0
    assign V =  logica ? 1'b0 : (A[N-1] & Y[N-1] & !sum[N-1]) | 
                                     (!A[N-1] & !Y[N-1] & sum[N-1]);

endmodule
