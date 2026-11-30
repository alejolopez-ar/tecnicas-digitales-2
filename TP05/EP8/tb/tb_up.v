// Testbench de la Unidad Procesadora: ejecuta las microoperaciones de la Tabla 6
// con las palabras de control obtenidas en el Ej. 8 y verifica registros y banderas.
// Condiciones iniciales: Ri = i, cargados desde la entrada externa (A = 000).

`timescale 1ns/1ps

module tb_up;

  parameter N = 4;
  logic clk = 0, reset;
  logic [15:0] cw;
  logic [N-1:0] data_in, data_out;
  logic [3:0] flags;
  integer errores = 0;
  logic [8*16-1:0] microop;   // en gtkwave se ve con formato ASCII

  up #(N) DUT (
    .clk(clk), .reset(reset),
    .cw(cw),
    .data_in(data_in),
    .data_out(data_out),
    .flags(flags)
  );

  // iverilog no vuelca arreglos al VCD: se copian los registros a senales sueltas
  logic [N-1:0] R1, R2, R3, R4, R5, R6, R7;
  assign {R7, R6, R5, R4, R3, R2, R1} = {DUT.RF.R1_7[7], DUT.RF.R1_7[6], DUT.RF.R1_7[5],
                                         DUT.RF.R1_7[4], DUT.RF.R1_7[3], DUT.RF.R1_7[2],
                                         DUT.RF.R1_7[1]};

  always #5 clk = ~clk;

  // Codigos de cada campo
  localparam [2:0] EXT = 3'b000, NADA = 3'b000;               // A/B entrada externa, D no escribe
  localparam [3:0] F_A = 4'b0000, F_INC = 4'b0001, F_SUMA = 4'b0010, F_DEC = 4'b0110;
  localparam [2:0] H_NO = 3'b000, H_SHL = 3'b001, H_ROR = 3'b110;

  function automatic [15:0] palabra(input [2:0] h, input [3:0] f, input [2:0] d, b, a);
    return {h, f, d, b, a};
  endfunction

  // Aplica una palabra de control durante un ciclo y verifica el registro destino
  // y las banderas que quedan registradas despues del flanco
  task automatic micro(input [8*16-1:0] nombre, input [15:0] w, input [N-1:0] esperado,
                       input [3:0] vszc);
    logic [2:0] d;
    d = w[8:6];
    @(negedge clk) cw = w; microop = nombre;
    $display("%-16s H=%b F=%b D=%b B=%b A=%b = %b_%b_%b_%b_%b = 0x%h",
             nombre, w[15:13], w[12:9], w[8:6], w[5:3], w[2:0],
             w[15:13], w[12:9], w[8:6], w[5:3], w[2:0], w);
    @(posedge clk) #1;
    if (DUT.RF.R1_7[d] !== esperado || flags !== vszc) begin
      errores++;
      $display("  FALLA R%0d=%0d VSZC=%b (esperado R%0d=%0d VSZC=%b)",
               d, DUT.RF.R1_7[d], flags, d, esperado, vszc);
    end else
      $display("  ok    R%0d=%0d (%b) VSZC=%b", d, DUT.RF.R1_7[d], DUT.RF.R1_7[d], flags);
  endtask

  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_up);

    reset = 1; cw = '0; data_in = '0; microop = "reset";
    @(negedge clk) reset = 0;

    // Carga inicial Ri = i: Ri <- entrada externa
    $display("Carga inicial (Ri <- entrada):");
    for (int i = 1; i < 8; i++) begin
      data_in = i;
      micro({"R", 8'(8'h30 + i), " <- entrada"}, palabra(H_NO, F_A, i, EXT, EXT), i, 4'b0000);
    end
    data_in = '0;

    // La palabra con D = 000 no escribe ningun registro
    @(negedge clk) cw = palabra(H_NO, F_A, NADA, EXT, 3'd7); microop = "D=000";
    @(posedge clk) #1;
    if ({R7, R6, R5, R4, R3, R2, R1} !== {4'd7, 4'd6, 4'd5, 4'd4, 4'd3, 4'd2, 4'd1}) begin
      errores++;
      $display("  FALLA D=000 escribio un registro");
    end else
      $display("D=000: no escribe ningun registro, data_out=R7=%0d  ok\n", data_out);

    // Tabla 6. Los campos que no se usan (X) se ponen en 000
    $display("Microoperaciones de la Tabla 6:");
    //                                  H      F       D     B     A          esperado VSZC
    micro("(a) R2 <- R1+1",   palabra(H_NO,  F_INC,  3'd2, EXT,  3'd1), 4'd2,  4'b0000);
    micro("(b) R3 <- R4+R5",  palabra(H_NO,  F_SUMA, 3'd3, 3'd5, 3'd4), 4'd9,  4'b1100); // 4+5 desborda
    micro("(c) R6 <- R6",     palabra(H_NO,  F_A,    3'd6, EXT,  3'd6), 4'd6,  4'b0000);
    micro("(d) R7 <- R7-1",   palabra(H_NO,  F_DEC,  3'd7, EXT,  3'd7), 4'd6,  4'b0001);
    micro("(e) R1 <- shl R1", palabra(H_SHL, F_A,    3'd1, EXT,  3'd1), 4'd2,  4'b0000);
    micro("(f) R2 <- ror R2", palabra(H_ROR, F_A,    3'd2, EXT,  3'd2), 4'd1,  4'b0000);
    micro("(g) R5 <- R3+R1",  palabra(H_NO,  F_SUMA, 3'd5, 3'd1, 3'd3), 4'd11, 4'b0100); // -7+2 = -5
    micro("(h) R6 <- R7",     palabra(H_NO,  F_A,    3'd6, EXT,  3'd7), 4'd6,  4'b0000);

    $display("\nEstado final: R1=%0d R2=%0d R3=%0d R4=%0d R5=%0d R6=%0d R7=%0d",
             R1, R2, R3, R4, R5, R6, R7);
    if ({R7, R6, R5, R4, R3, R2, R1} !== {4'd6, 4'd6, 4'd11, 4'd4, 4'd9, 4'd1, 4'd2}) begin
      errores++;
      $display("  FALLA estado final");
    end

    $display("\nRESULTADO: %s (%0d errores)", errores ? "FALLA" : "PASA", errores);
    $finish;
  end

endmodule
