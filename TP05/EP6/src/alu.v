//TP5 Ejercicio 6
//alu + flags
//Igual a la ALU del Ej. 5 con las cuatro salidas de estado flags = {V, S, Z, C}.
//Las flags son combinacionales; el registro de banderas (con reloj) esta en la UP (Ej. 8).
//
// C: acarreo de salida de la seccion aritmetica (0 en operaciones logicas)
// V: desborde con signo (0 en operaciones logicas)
// Z: todos los bits de result en cero
// S: bit mas significativo de result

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
    output logic [3:0] flags, // V S Z C
    output logic [N-1:0] result //salida
);
    logic [N-1:0] sum, logica;
    logic cout, c_msb;
    logic V, S, Z, C;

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

    // Banderas
    assign C = F[3] ? 1'b0 : cout;
    assign V = F[3] ? 1'b0 : cout ^ c_msb;   // acarreo hacia y desde el bit de signo distintos
    assign Z = (result == '0);
    assign S = result[N-1];

    assign flags = {V, S, Z, C};

endmodule
