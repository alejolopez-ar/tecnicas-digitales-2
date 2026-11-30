//TP5 Ejercicio 5
//ALU parte 2 (unidad logica)
//Reusa el circuito aritmetico del Ej. 4 (../EP4/src/ej4.v)
//
// F[3] = 0 -> seccion aritmetica, F[2:0] = {S1, S0, Cin} (ver ej4.v)
// F[3] = 1 -> seccion logica, F[2:1] = {S1, S0}, F[0] no importa
//   S1 S0 | result
//    0  0 | a AND b
//    0  1 | a OR  b
//    1  0 | a XOR b
//    1  1 | NOT a

// Etapa logica de un bit: las cuatro compuertas y un mux 4 a 1
module etapa_logica (
    input  logic a, b,
    input  logic s1, s0,
    output logic r
);
    always_comb
        case ({s1, s0})
            2'b00: r = a & b;
            2'b01: r = a | b;
            2'b10: r = a ^ b;
            2'b11: r = ~a;
        endcase
endmodule

module alu #(parameter N = 4) (
    input  logic [N-1:0] a, b,
    input  logic [3:0] F, //select
    output logic cout,
    output logic [N-1:0] result //salida
);
    logic [N-1:0] sum, logica;
    logic c_msb;

    // Seccion aritmetica
    ej4 #(.N(N)) ARIT (.A(a), .B(b), .F(F[2:0]), .sum(sum), .cout(cout), .c_msb(c_msb));

    // Seccion logica
    genvar i;
    generate
        for (i = 0; i < N; i++) begin : etapa
            etapa_logica L (.a(a[i]), .b(b[i]), .s1(F[2]), .s0(F[1]), .r(logica[i]));
        end
    endgenerate

    // Seleccion del resultado
    assign result = F[3] ? logica : sum;

endmodule
