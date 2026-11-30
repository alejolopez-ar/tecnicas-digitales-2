// Testbench con M = 2 (cuatro registros R0..R3, como la figura detallada del punto 4)
// y N = 4. Verifica que los campos de la palabra de control se ajustan a M
// (DA, AA, BA de 2 bits: palabra de 3M + 7 = 13 bits).
`timescale 1ns/1ps
`default_nettype none

module tb_datapath_m2;

    localparam N = 4, M = 2;

    logic             clk = 0, rst_n;
    logic [3*M+6:0]   control_word;
    logic [N-1:0]     constant_in, data_in;
    logic [N-1:0]     address_out, data_out;
    logic [3:0]       status;               // {V, C, N, Z}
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

    logic [N-1:0] R0, R1, R2, R3;
    assign {R3, R2, R1, R0} = {dut.RF.mem[3], dut.RF.mem[2], dut.RF.mem[1], dut.RF.mem[0]};

    always #5 clk = ~clk;

    // Palabra de control a partir de los campos
    function automatic [3*M+6:0] cw(input [M-1:0] da, aa, ba, input mb, input [3:0] fs,
                                    input md, rw);
        return {da, aa, ba, mb, fs, md, rw};
    endfunction

    task automatic paso(input [3*M+6:0] w, input [N-1:0] esperado, input [M-1:0] reg_d,
                        input string que);
        @(negedge clk) control_word = w;
        @(posedge clk) #1;
        if (dut.RF.mem[reg_d] !== esperado) begin
            errores++;
            $display("  FALLA %-18s R%0d=%0d (esperado %0d)", que, reg_d, dut.RF.mem[reg_d], esperado);
        end else
            $display("  ok    %-18s R%0d=%0d  address_out=%0d data_out=%0d", que, reg_d,
                     dut.RF.mem[reg_d], address_out, data_out);
    endtask

    initial begin
        $dumpfile("sim/dump_m2.vcd");
        $dumpvars(0, tb_datapath_m2);

        rst_n = 0; control_word = '0; constant_in = '0; data_in = '0;
        @(posedge clk); #1 rst_n = 1;

        // Carga desde Data in: R1 = 5, R2 = 3, R3 = 9
        data_in = 5; paso(cw(2'd1, 2'd0, 2'd0, 0, 4'b0000, 1, 1), 5, 1, "R1 <- Data in");
        data_in = 3; paso(cw(2'd2, 2'd0, 2'd0, 0, 4'b0000, 1, 1), 3, 2, "R2 <- Data in");
        data_in = 9; paso(cw(2'd3, 2'd0, 2'd0, 0, 4'b0000, 1, 1), 9, 3, "R3 <- Data in");

        paso(cw(2'd0, 2'd1, 2'd2, 0, 4'b0010, 0, 1), 8,  0, "R0 <- R1 + R2");
        paso(cw(2'd1, 2'd1, 2'd2, 0, 4'b0101, 0, 1), 2,  1, "R1 <- R1 - R2");
        paso(cw(2'd2, 2'd0, 2'd3, 0, 4'b1110, 0, 1), 2,  2, "R2 <- sl R3");
        constant_in = 4'd6;
        paso(cw(2'd3, 2'd3, 2'd0, 1, 4'b1000, 0, 1), 0,  3, "R3 <- R3 and 6");
        paso(cw(2'd3, 2'd3, 2'd0, 1, 4'b0010, 0, 0), 0,  3, "RW=0 no escribe");

        $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
        $finish;
    end

endmodule
