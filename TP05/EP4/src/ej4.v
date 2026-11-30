//TP5 Ejercicio 4
//ALU parte 1: circuito aritmetico de N bits
//
// F[2:0] = {S1, S0, Cin}
// S1 S0 | Y    | Cin=0      | Cin=1
//  0  0 | 0000 | A          | A+1
//  0  1 | B    | A+B        | A+B+1
//  1  0 | ~B   | A+~B       | A+~B+1 = A-B
//  1  1 | 1111 | A-1        | A
//
// Etapa tipica de un bit: Y_i = B_i.S0 + ~B_i.S1 y un sumador completo

module etapa_arit (
    input  logic a, b,
    input  logic s1, s0,
    input  logic cin,
    output logic sum, cout
);
    logic y;
    assign y    = (b & s0) | (~b & s1);
    assign sum  = a ^ y ^ cin;
    assign cout = (a & y) | (cin & (a ^ y));
endmodule

module ej4 #(parameter N = 4) (
    input  logic [N-1:0] A,B,
    input  logic [2:0] F,       // {S1, S0, Cin}
    output logic [N-1:0] sum,
    output logic cout,
    output logic c_msb          // acarreo hacia la ultima etapa (lo usa la ALU para V)
);
    logic [N:0] c;
    assign c[0] = F[0];

    genvar i;
    generate
        for (i = 0; i < N; i++) begin : etapa
            etapa_arit E (.a(A[i]), .b(B[i]), .s1(F[2]), .s0(F[1]),
                          .cin(c[i]), .sum(sum[i]), .cout(c[i+1]));
        end
    endgenerate

    assign cout  = c[N];
    assign c_msb = c[N-1];
endmodule
