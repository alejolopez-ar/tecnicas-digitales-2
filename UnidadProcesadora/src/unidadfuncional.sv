`timescale 1ns/1ps
// Unidad funcional: ALU + unidad de corrimiento + MUX F
//
// FS     | MF | F
// 0xxx   | 0  | G (ALU, ver alu.sv)
// 10xx   | 0  | G (logicas)
// 1100   | 1  | B
// 1101   | 1  | sr B
// 1110   | 1  | sl B
//
// G select = FS[3:0], H select = FS[1:0], MF = FS[3] & FS[2]
// N y Z salen de la salida de la ALU (G), antes del MUX F, como en la figura

module unidadfuncional #(parameter N = 8)(
    input logic [3:0] FS,
    input logic [N-1:0] A,B,
    output logic V,C,Nf,Z,
    output logic [N-1:0] F
);

    logic MF;
    logic [N-1:0] G, H;

    assign MF = FS[3] & FS[2];

    alu     #(.N(N)) ALU     (.A(A), .B(B), .G_select(FS), .C(C), .V(V), .G(G));
    shifter #(.N(N)) SHIFTER (.B(B), .H_select(FS[1:0]), .IL(1'b0), .IR(1'b0), .H(H));
    mux_2_1 #(.N(N)) MUX_F   (.A(G), .B(H), .sel(MF), .Y(F));

    assign Nf = G[N-1];
    assign Z  = (G == '0);

endmodule
