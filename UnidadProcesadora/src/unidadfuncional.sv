
module unidadfuncional #(parameter N = 8)(
    input logic [3:0] FS,
    input logic [N-1:0] A,B,
    output logic V,C,S,Z,
    output logic [N-1:0] F
);

    logic MF;
    logic [N-1:0] G, H;

    assign MF = FS[3] & FS[2];

    alu     #(.N(N)) ALU     (.A(A), .B(B), .G_select(FS), .C(C), .V(V), .G(G));
    shifter #(.N(N)) SHIFTER (.B(B), .H_select(FS[1:0]), .IL(1'b0), .IR(1'b0), .H(H));
    mux_2_1 #(.N(N)) MUX_F   (.A(G), .B(H), .sel(MF), .Y(F));

    assign S = G[N-1];
    assign Z = (G == 'b0);

endmodule