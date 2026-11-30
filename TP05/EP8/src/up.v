//TP5 Ejercicio 8
//Unidad Procesadora de la Figura 1, armada con los modulos de los ejercicios anteriores:
//  ../EP3 ram3port (archivo de registros R1..R7)
//  ../EP6 alu      (con ../EP4 ej4 como seccion aritmetica)
//  ../EP7 shifter
//Sirve para verificar en simulacion las palabras de control del Ej. 8.
//
// Palabra de control: HHH FFFF DDD BBB AAA
//   H [15:13] unidad de corrimiento
//   F [12:9]  operacion de la ALU
//   D [8:6]   registro destino, 000 = no escribe
//   B [5:3]   segundo operando, 000 = entrada externa
//   A [2:0]   primer operando,  000 = entrada externa

module up #(parameter N = 4) (
    input  logic clk,
    input  logic reset,
    input  logic [15:0] cw,          // palabra de control
    input  logic [N-1:0] data_in,    // datos de entrada
    output logic [N-1:0] data_out,   // datos de salida
    output logic [3:0] flags         // V S Z C registradas
);
    logic [2:0] H, D, B, A;
    logic [3:0] F;
    logic [N-1:0] RD1, RD2, bus_a, bus_b, alu_out;
    logic [3:0] alu_flags;

    assign {H, F, D, B, A} = cw;

    // Archivo de registros: escribe la salida de la unidad de corrimiento en D
    ram3port #(.N(N)) RF (
        .clk(clk), .reset(reset),
        .WE3(D != 3'b000),
        .A1(A), .A2(B), .A3(D),
        .WD3(data_out),
        .RD1(RD1), .RD2(RD2)
    );

    // Seleccion de bus A y bus B: el codigo 000 toma la entrada externa
    assign bus_a = (A == 3'b000) ? data_in : RD1;
    assign bus_b = (B == 3'b000) ? data_in : RD2;

    alu #(.N(N)) ALU (.a(bus_a), .b(bus_b), .F(F), .flags(alu_flags), .result(alu_out));

    shifter #(.N(N)) SH (.D(alu_out), .H(H), .Y(data_out));

    // Registro de banderas
    always_ff @(posedge clk) begin
        if (reset)
            flags <= '0;
        else
            flags <= alu_flags;
    end
endmodule
