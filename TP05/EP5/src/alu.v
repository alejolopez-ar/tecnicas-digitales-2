//TP5 Ejercicio 5
//ALU parte 2 (undad logica)

module alu #(parameter N = 4) (
    input logic [N-1:0] A,B,
    input logic [3:0] F, //select
    output logic Cout,
    output logic [N-1:0] result //salida
);
    logic [N-1:0] Y, sum;
    assign Y = B*F[1] + ~B*F[2];

    assign {Cout,sum} = A + Y + F[0];

    //F[3] = 1 -> modo logic
    always_comb begin
        casex (F[3:1])
            'b0??: result = sum;
            'b100: result = A & B;
            'b101: result = A | B;
            'b110: result = A ^ B;
            'b111: result = ~A;
        endcase
    end

endmodule