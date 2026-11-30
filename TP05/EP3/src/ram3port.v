//TP5 Ejercicio 3
//ram con dos puertos de lectura y un puerto de escritura
//7 registros de N bits (R1 a R7), direcciones de 3 bits (2^3 = 8 >= 7)
//La direccion 000 no es un registro: se lee como 0 y no se escribe

module ram3port #(parameter N = 4) (
    input  logic clk,
    input  logic reset,
    input  logic WE3,
    input  logic [2:0]A1,A2,A3,
    input  logic [N-1:0] WD3,
    output logic [N-1:0] RD1,RD2
);
    logic [N-1:0] R1_7 [7:1]; // 7 registros de N bits
    logic [7:1]   en;         // habilitaciones de carga (salida del decodificador)

    //Decodificador de escritura: la salida 0 no se usa
    always_comb
        for (int k = 1; k < 8; k++)
            en[k] = WE3 && (A3 == k);

    //Dos puertos de lectura paralelos combinacionales
    assign RD1 = (A1 == 'd0)? '0 : R1_7[A1];
    assign RD2 = (A2 == 'd0)? '0 : R1_7[A2];

    //Escritura sincronica
    always_ff @(posedge clk) begin
        for (int k = 1; k < 8; k++) begin
            if (reset)
                R1_7[k] <= '0;
            else if (en[k])
                R1_7[k] <= WD3;
        end
    end
endmodule
