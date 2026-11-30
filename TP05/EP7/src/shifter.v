//TP5 Ejercicio 7
//unidad de corrimiento
//
// H2 H1 H0 | Y
//  0  0  0 | D        transferencia
//  0  0  1 | SHL D    corrimiento a la izquierda (entra 0)
//  0  1  0 | ASR D    corrimiento aritmetico a la derecha (copia el signo)
//  0  1  1 | 0        bus cero
//  1  0  0 | D        transferencia
//  1  0  1 | ROL D    rotacion a la izquierda
//  1  1  0 | ROR D    rotacion a la derecha
//  1  1  1 | D        transferencia

// a) Version de desplazamiento (H2 = 0)
module shifter_desp #(parameter N = 4) (
    input  logic [N-1:0] D,
    input  logic [1:0] H, // H1 H0
    output logic [N-1:0] Y
);
    logic [N-1:0] shl, asr;
    assign shl = {D[N-2:0], 1'b0};   //SHL
    assign asr = {D[N-1], D[N-1:1]}; //ASR aritmetico copia el bit de signo

    always_comb
        case (H)
            2'b00: Y = D;
            2'b01: Y = shl;
            2'b10: Y = asr;
            2'b11: Y = '0;
        endcase
endmodule

// b) Version de rotacion (H2 = 1)
module shifter_rot #(parameter N = 4) (
    input  logic [N-1:0] D,
    input  logic [1:0] H, // H1 H0
    output logic [N-1:0] Y
);
    logic [N-1:0] rol, ror;
    assign rol = {D[N-2:0], D[N-1]}; //ROL
    assign ror = {D[0], D[N-1:1]};   //ROR

    always_comb
        case (H)
            2'b00: Y = D;
            2'b01: Y = rol;
            2'b10: Y = ror;
            2'b11: Y = D;
        endcase
endmodule

// c) Modulo completo: H2 elige entre las dos versiones
module shifter #(parameter N = 4) (
    input  logic [N-1:0] D,
    input  logic [2:0] H, //select
    output logic [N-1:0] Y //salida
);
    logic [N-1:0] Y_desp, Y_rot;

    shifter_desp #(.N(N)) DESP (.D(D), .H(H[1:0]), .Y(Y_desp));
    shifter_rot  #(.N(N)) ROT  (.D(D), .H(H[1:0]), .Y(Y_rot));

    assign Y = H[2] ? Y_rot : Y_desp;
endmodule
