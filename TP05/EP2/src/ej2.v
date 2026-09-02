//TP5 Ejercicio 2
//T0 : R5 ← R0
//T1 : R5 ← R1
//T2 : R5 ← R2
//T3 : R5 ← R3


module ej2 #(parameter N = 8) (
    input  logic clk,
    input  logic reset,
    input  logic load,
    input  logic T0, T1, T2, T3,
    input  wire  [N-1:0] a, b ,c , d,
    output logic [N-1:0] R5
);
    wire R5_en;
    wire [1:0]S;
    reg [N-1:0] R0, R1, R2, R3;

    assign R5_en = T0 | T1 | T2 | T3;
    assign S[0] = T1 | T3;
    assign S[1] = T2 | T3;

    always_ff @(posedge clk) begin
        if (reset) begin
            R0 <= 'd0;
            R1 <= 'd0;
            R2 <= 'd0;
            R3 <= 'd0;

            R5 <= 'd0;
        end
        else begin
            if (load) begin
                R0 <= a;
                R1 <= b;
                R2 <= c;
                R3 <= d;
            end
            if (R5_en) begin
                case (S)
                'b00: R5 <= R0;
                'b01: R5 <= R1;
                'b10: R5 <= R2;
                'b11: R5 <= R3; 
                endcase
            end
        end
    end
endmodule