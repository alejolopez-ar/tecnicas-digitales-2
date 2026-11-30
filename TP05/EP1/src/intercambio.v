//TP5 Ejercicio 1
// T3: R1<-R2, R2<-R1
// Mismo modulo que la consigna. R1_INI y R2_INI (por defecto 0, como la consigna)
// solo sirven para arrancar el TB con valores distintos y que se vea el intercambio.

module intercambio #(parameter N = 8,
                     parameter [N-1:0] R1_INI = '0,
                     parameter [N-1:0] R2_INI = '0) (
    input logic clk,
    input logic reset_n,
    input logic T3,
    output logic [N-1:0] R1,
    output logic [N-1:0] R2
);
 
    always_ff @(posedge clk) begin
        if (!reset_n) begin
            R1 <= R1_INI;
            R2 <= R2_INI;
        end
        else if (T3) begin
            // No bloqueantes: ambos toman el valor anterior del otro
            R1 <= R2;
            R2 <= R1;
        end
    end
endmodule
