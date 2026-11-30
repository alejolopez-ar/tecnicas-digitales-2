// Testbench de la unidad procesadora (datapath de Mano/Kime/Martin, LCDF 5ta ed.)
// Ejecuta la secuencia de microoperaciones de la Tabla 8-7 y compara contra
// los resultados de la simulacion del libro (Fig. 8-12).
//
// Condiciones iniciales iguales al libro: N = 8, Ri = i, Data in = 18.
// Los bits X de la Tabla 8-7 se ponen en 0.
`timescale 1ns/1ps
`default_nettype none

module tb_datapath;

    localparam N = 8, M = 3;

    logic             clk = 0, rst_n;
    logic [3*M+6:0]   control_word;
    logic [N-1:0]     constant_in, data_in;
    logic [N-1:0]     address_out, data_out;
    logic [3:0]       status;               // {V, C, N, Z}

    // Nombre de la microoperacion en curso: en gtkwave se ve con formato ASCII
    logic [8*16-1:0]  microop;
    integer           errores = 0;

    datapath #(.N(N), .M(M)) dut (
        .clk(clk), .rst_n(rst_n),
        .control_word(control_word),
        .constant_in(constant_in),
        .data_in(data_in),
        .address_out(address_out),
        .data_out(data_out),
        .status(status)
    );

    // iverilog no vuelca arreglos al VCD: se copian los registros a senales sueltas
    logic [N-1:0] R0, R1, R2, R3, R4, R5, R6, R7;
    assign {R7, R6, R5, R4, R3, R2, R1, R0} = {dut.RF.mem[7], dut.RF.mem[6],
                                               dut.RF.mem[5], dut.RF.mem[4],
                                               dut.RF.mem[3], dut.RF.mem[2],
                                               dut.RF.mem[1], dut.RF.mem[0]};

    // Campos de la palabra de control, solo para verlos separados en gtkwave
    logic [M-1:0] DA, AA, BA;
    logic [3:0]   FS;
    logic         MB, MD, RW;
    assign {DA, AA, BA, MB, FS, MD, RW} = control_word;

    always #5 clk = ~clk;

    task automatic check(input [N-1:0] obtenido, esperado, input string que);
        if (obtenido !== esperado) begin
            errores++;
            $display("  FALLA %-22s obtenido=%0d esperado=%0d", que, obtenido, esperado);
        end else
            $display("  ok    %-22s = %0d", que, obtenido);
    endtask

    // Aplica una palabra de control durante un ciclo de reloj.
    // Lo combinacional (status, address_out, data_out) se chequea antes del flanco,
    // los registros despues.
    task automatic micro(input [3*M+6:0] cw, input [8*16-1:0] nombre);
        control_word = cw;
        microop      = nombre;
        #1 $display("%-16s cw=%b_%b_%b_%b_%b_%b_%b  VCNZ=%b", nombre,
                    DA, AA, BA, MB, FS, MD, RW, status);
    endtask

    initial begin
        $dumpfile("sim/dump.vcd");
        $dumpvars(0, tb_datapath);

        // Reset y precarga Ri = i (como el libro)
        rst_n = 0; control_word = '0; constant_in = '0; data_in = 8'd18; microop = "reset";
        @(posedge clk); #1 rst_n = 1;
        for (int i = 0; i < 8; i++) dut.RF.mem[i] = i;
        @(negedge clk);

        //      DA  AA  BA MB  FS  MD RW
        micro(16'b001_010_011_0_0101_0_1, "R1 <- R2 - R3");
        check(status, 4'b0010, "status (N=1)");
        @(posedge clk); #1 check(R1, 255, "R1");                  // -1 en complemento a 2
        @(negedge clk);

        micro(16'b100_000_110_0_1110_0_1, "R4 <- sl R6");
        @(posedge clk); #1 check(R4, 12, "R4");
        @(negedge clk);

        micro(16'b111_111_000_0_0001_0_1, "R7 <- R7 + 1");
        @(posedge clk); #1 check(R7, 8, "R7");
        @(negedge clk);

        constant_in = 8'd2;
        micro(16'b001_000_000_1_0010_0_1, "R1 <- R0 + 2");
        check(data_out, 2, "data_out (Constant)");
        @(posedge clk); #1 check(R1, 2, "R1");
        @(negedge clk);
        constant_in = '0;

        micro(16'b000_000_011_0_0000_0_0, "Data out <- R3");
        check(data_out, 3, "data_out");
        @(posedge clk); #1 check(R0, 0, "R0 (RW=0, no escribe)");
        @(negedge clk);

        micro(16'b100_000_000_0_0000_1_1, "R4 <- Data in");
        @(posedge clk); #1 check(R4, 18, "R4");
        @(negedge clk);

        micro(16'b101_000_000_0_1010_0_1, "R5 <- 0");
        check(status, 4'b0001, "status (Z=1)");
        @(posedge clk); #1 check(R5, 0, "R5");
        @(negedge clk);

        // Casos extra (no estan en la Tabla 8-7) para ejercitar V, C y sr
        constant_in = 8'd127;
        micro(16'b110_110_000_1_0010_0_1, "R6 <- R6 + 127");
        check(status, 4'b1010, "status (V=1, N=1)");     // 6 + 127 = 133 > 127
        @(posedge clk); #1 check(R6, 133, "R6");
        @(negedge clk);
        constant_in = '0;

        micro(16'b010_010_010_0_0101_0_1, "R2 <- R2 - R2");
        check(status, 4'b0101, "status (C=1, Z=1)");
        @(posedge clk); #1 check(R2, 0, "R2");
        @(negedge clk);

        micro(16'b111_111_000_0_0110_0_1, "R7 <- R7 - 1");
        check(status, 4'b0100, "status (C=1)");          // 8 + 0xFF = 0x107
        @(posedge clk); #1 check(R7, 7, "R7");
        @(negedge clk);

        micro(16'b011_000_011_0_1101_0_1, "R3 <- sr R3");
        @(posedge clk); #1 check(R3, 1, "R3");
        @(negedge clk);

        micro(16'b001_000_100_0_1100_0_1, "R1 <- R4 (F=B)");
        @(posedge clk); #1 check(R1, 18, "R1");
        @(negedge clk);

        microop = "fin";
        @(negedge clk);
        $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
        $finish;
    end

endmodule
