//TP5 Ejercicio 7
//unidad de corrimiento

module shifter #(parameter N = 4) (
    input logic [N-1:0] D,
    input logic [2:0] H, //select
    output logic [N-1:0] out //salida
);
 
always_comb begin
    case(H)
        3'b000: out = D;
        3'b001: out = {D[N-2:0] , 1'b0}; //SHL
        3'b010: out = {D[N-1], D[N-1:1]}; //ASR aritmetico copia el bit de signo
        3'b011: out = 'b0;
        3'b100: out = D;
        3'b101: out = {D[N-2:0] , D[N-1]}; //ROL
        3'b110: out = {D[0] , D[N-1:1]}; //ROR
        3'b111: out = D;
        default: out = '0;
    endcase
end

endmodule