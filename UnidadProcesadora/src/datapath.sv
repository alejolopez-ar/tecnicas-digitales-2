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

// Control Word DA | AA | BA | MB | FS | MD | RW

assign bus_a = a_data;
assign address_out = bus_a;
assign data_out = bus_b;

unidadfuncional #(.N(N)) UF  (
                              .FS(control_word[5:2]),
                              .A(bus_a),
                              .B(bus_b),
                              .V(status[3]),
                              .C(status[2]),
                              .S(status[1]),
                              .Z(status[0]),
                              .F(F)
                              );


ram3port #(.N(N), .M(M)) RF(
                           .clk(clk), 
                           .rst_n(rst_n),
                           .we3(control_word[0]),
                           .a1(control_word[12:10]),
                           .a2(control_word[9:7]),
                           .a3(control_word[15:13]),
                           .d1(a_data),
                           .d2(b_data),
                           .d3(bus_d)
                           );

mux_2_1 #(.N(N)) MUXB(.A(b_data), .B(constant_in), .sel(control_word[6]), .Y(bus_b));
mux_2_1 #(.N(N)) MUXD(.A(F), .B(data_in), .sel(control_word[1]), .Y(bus_d));



endmodule
