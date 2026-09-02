//TP5 Ejercicio 3
//ram con dos puertos de lectura y un puerto de escritura
//7 registros de N bits

module ram3port #(parameter N = 4) (
    input  logic clk,
    input  logic reset,
    input  logic WE3,
    input  logic [2:0]A1,A2,A3,
    input  logic [N-1:0] WD3,
    output logic [N-1:0] RD1,RD2
);
    logic [3:0] i;
    reg [N-1:0] R1_7 [7:1]; // 7 registros de N bits


    //Dos puertos de lectura paralelos combinacionales
    assign RD1 = (A1 == 'd0)? 'd0 : R1_7[A1];
    assign RD2 = (A2 == 'd0)? 'd0 : R1_7[A2];

    always_ff @(posedge clk) begin
        if (reset) begin
            for (i = 1; i < 8; i++ ) begin
                R1_7[i] <= 'b0;
            end
        end
        else begin
            if(WE3) begin
                R1_7[A3] <= WD3;
            end
        end
    end
endmodule