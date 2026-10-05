module alu #(parameter N = 8) (
    input logic [N-1:0] A,B,
    input logic [3:0] G_select,
    output logic C, V,
    output logic [N-1:0] G
);
    logic [N-1:0] Y, sum;
    logic Cout;
    assign Y = G_select[2] ? (G_select[1] ? '1 : ~B) : (G_select[1] ? B : '0);

    assign {Cout,sum} = A + Y + G_select[0];

    always_comb begin
        casex (G_select)
            'b0???: G = sum;
            'b1?00: G = A & B;
            'b1?01: G = A | B;
            'b1?10: G = A ^ B;
            'b1?11: G = ~A;
        endcase
    end

    assign C = Cout;
    assign V =  G_select[3] ? 1'b0 : (A[N-1] & Y[N-1] & !sum[N-1]) | 
                              (!A[N-1] & !Y[N-1] & sum[N-1]);

endmodule