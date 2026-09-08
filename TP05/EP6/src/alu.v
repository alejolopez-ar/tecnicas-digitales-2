//TP5 Ejercicio 5
//alu + flags

module alu #(parameter N = 4) (
    input logic clk, rst,
    input logic [N-1:0] A,B,
    input logic [3:0] F, //select
    output logic Cout,
    output logic [3:0] flags, // V S Z C
    output logic [N-1:0] result //salida
);
    logic [N-1:0] Y, sum;
    wire C, V, Z, S;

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

    assign C = Cout;
    assign S = result[N-1];
    assign Z = F[3] ? 1'b0 : (result == 'b0);
    assign V =  F[3] ? 1'b0 : (A[N-1] & Y[N-1] & !sum[N-1]) | 
                              (!A[N-1] & !Y[N-1] & sum[N-1]);

    always_ff @( posedge clk ) begin
        if(rst) begin
            flags = 'b0;
        end
        else begin
            flags <= {V, S, Z, C};
        end
    end

endmodule