`timescale 1ns/1ps
// Unidad procesadora (punto 4): vista jerarquica superior
//
//   datapath
//   |-- RF     ram3port         archivo de registros 2^M x N
//   |-- MUXB   mux_2_1          B data / Constant in
//   |-- UF     unidadfuncional
//   |   |-- ALU      alu
//   |   |-- SHIFTER  shifter
//   |   `-- MUX_F    mux_2_1
//   `-- MUXD   mux_2_1          F / Data in
//
// Palabra de control (3M + 7 bits): DA | AA | BA | MB | FS | MD | RW

module datapath #(parameter N = 8, M = 3) (
    input  logic            clk, rst_n,
    input  logic [3*M+6:0]  control_word,
    input  logic [N-1:0]    constant_in,
    input  logic [N-1:0]    data_in,
    output logic [N-1:0]    address_out,
    output logic [N-1:0]    data_out,
    output logic [3:0]      status        // {V, C, N, Z}
);

logic [N-1:0] a_data, b_data, bus_a, bus_b, F, bus_d;

// Campos de la palabra de control
logic [M-1:0] DA, AA, BA;
logic         MB, MD, RW;
logic [3:0]   FS;
assign {DA, AA, BA, MB, FS, MD, RW} = control_word;

assign bus_a = a_data;
assign address_out = bus_a;
assign data_out = bus_b;

unidadfuncional #(.N(N)) UF  (
                              .FS(FS),
                              .A(bus_a),
                              .B(bus_b),
                              .V(status[3]),
                              .C(status[2]),
                              .Nf(status[1]),
                              .Z(status[0]),
                              .F(F)
                              );


ram3port #(.N(N), .M(M)) RF(
                           .clk(clk), 
                           .rst_n(rst_n),
                           .we3(RW),
                           .a1(AA),
                           .a2(BA),
                           .a3(DA),
                           .d1(a_data),
                           .d2(b_data),
                           .d3(bus_d)
                           );

mux_2_1 #(.N(N)) MUXB(.A(b_data), .B(constant_in), .sel(MB), .Y(bus_b));
mux_2_1 #(.N(N)) MUXD(.A(F), .B(data_in), .sel(MD), .Y(bus_d));

endmodule
