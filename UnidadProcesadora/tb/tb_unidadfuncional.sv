// Testbench exhaustivo de la unidad funcional: todos los FS validos (0000 a 1110)
// contra todas las combinaciones de A y B de 4 bits, comparando F y las banderas
// V, C, N, Z con un modelo de referencia de la tabla de FS del Mano.
`timescale 1ns/1ps
`default_nettype none

module tb_unidadfuncional;

    localparam N = 4;

    logic [3:0]   FS;
    logic [N-1:0] A, B, F;
    logic         V, C, Nf, Z;
    integer       errores = 0;

    unidadfuncional #(.N(N)) dut (.FS(FS), .A(A), .B(B), .V(V), .C(C), .Nf(Nf), .Z(Z), .F(F));

    // Modelo: devuelve {V, C, N, Z, F}. N y Z salen de G (salida de la ALU)
    function automatic [N+3:0] modelo(input [3:0] fs, input [N-1:0] a, b);
        logic [N-1:0] y, g, f;
        logic c, v;
        case (fs[2:1])
            2'b00: y = '0;
            2'b01: y = b;
            2'b10: y = ~b;
            2'b11: y = '1;
        endcase
        {c, g} = a + y + fs[0];
        v = (a[N-1] == y[N-1]) && (g[N-1] != a[N-1]);
        if (fs[3]) begin
            case (fs[1:0])
                2'b00: g = a & b;
                2'b01: g = a | b;
                2'b10: g = a ^ b;
                2'b11: g = ~a;
            endcase
            v = 0;
            c = 0;
        end
        case (fs)
            4'b1100: f = b;
            4'b1101: f = b >> 1;
            4'b1110: f = b << 1;
            default: f = g;
        endcase
        return {v, c, g[N-1], g == '0, f};
    endfunction

    string nombre [15] = '{"A", "A+1", "A+B", "A+B+1", "A+~B", "A-B", "A-1", "A",
                           "A and B", "A or B", "A xor B", "not A", "B", "sr B", "sl B"};

    initial begin
        // Un caso de cada FS con valores a la vista
        A = 4'b0110; B = 4'b1011;
        $display("A=%b B=%b", A, B);
        for (int fs = 0; fs < 15; fs++) begin
            FS = fs;
            #1 $display("  FS=%b %-8s F=%b  VCNZ=%b%b%b%b", FS, nombre[fs], F, V, C, Nf, Z);
        end

        // Barrido exhaustivo
        for (int fs = 0; fs < 15; fs++)
            for (int a = 0; a < 2**N; a++)
                for (int b = 0; b < 2**N; b++) begin
                    FS = fs; A = a; B = b;
                    #1;
                    if ({V, C, Nf, Z, F} !== modelo(FS, A, B)) begin
                        errores++;
                        $display("  FALLA FS=%b A=%b B=%b -> F=%b VCNZ=%b%b%b%b (esperado %b)",
                                 FS, A, B, F, V, C, Nf, Z, modelo(FS, A, B));
                    end
                end
        $display("Barrido exhaustivo: %0d combinaciones", 15 * 2**(2*N));

        $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
        $finish;
    end

endmodule
