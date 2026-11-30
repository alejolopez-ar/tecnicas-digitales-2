//TP5 Ejercicio 2
//T0 : R5 <- R0
//T1 : R5 <- R1
//T2 : R5 <- R2
//T3 : R5 <- R3
//
// T3 T2 T1 T0 | S1 S0 | en
//  0  0  0  0 |  X  X |  0
//  0  0  0  1 |  0  0 |  1
//  0  0  1  0 |  0  1 |  1
//  0  1  0  0 |  1  0 |  1
//  1  0  0  0 |  1  1 |  1
// (T0..T3 mutuamente excluyentes: el resto de combinaciones no ocurre)


module ej2 #(parameter N = 8) (
    input  logic clk,
    input  logic reset,
    input  logic load,              // carga a, b, c, d en R0..R3
    input  logic T0, T1, T2, T3,
    input  wire  [N-1:0] a, b ,c , d,
    output logic [N-1:0] R5
);
    logic R5_en;
    logic [1:0] S;
    logic [N-1:0] R0, R1, R2, R3;
    logic [N-1:0] mux_out;

    // ---- Seleccion combinacional ----
    // Codificador T -> S y habilitacion de carga
    assign R5_en = T0 | T1 | T2 | T3;
    assign S[0] = T1 | T3;
    assign S[1] = T2 | T3;

    // Multiplexor 4 a 1
    always_comb begin
        case (S)
            2'b00: mux_out = R0;
            2'b01: mux_out = R1;
            2'b10: mux_out = R2;
            2'b11: mux_out = R3;
        endcase
    end

    // ---- Carga secuencial ----
    always_ff @(posedge clk) begin
        if (reset) begin
            R0 <= '0;
            R1 <= '0;
            R2 <= '0;
            R3 <= '0;
        end
        else if (load) begin
            R0 <= a;
            R1 <= b;
            R2 <= c;
            R3 <= d;
        end
    end

    always_ff @(posedge clk) begin
        if (reset)
            R5 <= '0;
        else if (R5_en)
            R5 <= mux_out;
    end
endmodule
