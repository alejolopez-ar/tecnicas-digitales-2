// tb_arm.sv - TP08
// Testbench del procesador ARM de ciclo unico, basado en el del libro.
// Sirve para el procesador original (original/arm_single.sv) y el modificado (src/).
//
// Plusargs:
//   +MEMFILE=prog.dat   programa (solo el procesador modificado; el original lee memfile.dat)
//   +VCD=archivo.vcd    archivo de formas de onda
//   +ADDR=h +DATA=h     escritura que indica exito (hex)
//   +ALLOW=h            direccion de una escritura intermedia permitida (hex, opcional)
//   +ALLOW2=h           otra mas (opcional)
//   +NCYC=n             cantidad de ciclos de la tabla (por defecto todos)
//
// Imprime una fila por ciclo (formato de la Tabla 1 del Lab 9) y al final
// "RESULTADO: PASA" o "RESULTADO: FALLA".
`timescale 1ns/1ps

module tb_arm();

  logic        clk;
  logic        reset;
  logic [31:0] WriteData, DataAdr;
  logic        MemWrite;

  logic [31:0] exp_addr, exp_data, allow1, allow2;
  int          ncyc, cycle;
  string       vcd;

  localparam int MAXCYC = 400;

  // instantiate device to be tested
  top dut(clk, reset, WriteData, DataAdr, MemWrite);

  initial begin
    if (!$value$plusargs("VCD=%s", vcd)) vcd = "dump.vcd";
    if (!$value$plusargs("ADDR=%h", exp_addr)) exp_addr = 32'h64;
    if (!$value$plusargs("DATA=%h", exp_data)) exp_data = 32'h7;
    if (!$value$plusargs("ALLOW=%h", allow1))  allow1 = 32'hFFFF_FFFF;
    if (!$value$plusargs("ALLOW2=%h", allow2)) allow2 = 32'hFFFF_FFFF;
    if (!$value$plusargs("NCYC=%d", ncyc))     ncyc = MAXCYC;
    $dumpfile(vcd);
    $dumpvars(0, tb_arm);

    $display("Ciclo reset PC       Instr    SrcA     SrcB     Br ALUResult NZCV CondEx WriteData MemW ReadData");
    cycle = 0;
    reset <= 1; #22; reset <= 0;
  end

  // generate clock to sequence tests
  always begin
    clk <= 1; #5; clk <= 0; #5;
  end

  // tabla por ciclo: se muestrea en el flanco de bajada, con la logica combinacional estable.
  // NZCV son las banderas guardadas (las que evalua la condicion de esta instruccion).
  // Los ciclos con reset = 1 no se cuentan: el ciclo 1 es el de la primera instruccion,
  // que se ejecuta en el primer flanco de subida con reset = 0 (igual que la Tabla 1 del Lab).
  always @(negedge clk) if (!reset) begin
    cycle++;
    if (cycle <= ncyc)
      $display("%5d %5b %8h %8h %8h %8h %2b %8h  %4b %6b %8h %4b %8h",
               cycle, reset, dut.PC, dut.Instr,
               dut.arm.dp.SrcA, dut.arm.dp.SrcB, dut.arm.c.dec.Branch,
               dut.arm.dp.ALUResult, dut.arm.c.cl.Flags, dut.arm.c.cl.CondEx,
               WriteData, MemWrite, dut.ReadData);

    if (MemWrite) begin
      if (DataAdr === exp_addr && WriteData === exp_data) begin
        $display("Escritura final: mem[0x%0h] = 0x%0h en el ciclo %0d", DataAdr, WriteData, cycle);
        $display("RESULTADO: PASA");
        // termina en el flanco de subida siguiente: la ultima instruccion
        // queda completa (un ciclo entero) en las formas de onda
        #5 $finish;
      end else if (DataAdr !== allow1 && DataAdr !== allow2) begin
        $display("Escritura inesperada: mem[0x%0h] = 0x%0h en el ciclo %0d", DataAdr, WriteData, cycle);
        $display("RESULTADO: FALLA");
        $finish;
      end else
        $display("      escritura intermedia: mem[0x%0h] = 0x%0h", DataAdr, WriteData);
    end

    if (cycle >= MAXCYC) begin
      $display("Timeout: %0d ciclos sin la escritura esperada", MAXCYC);
      $display("RESULTADO: FALLA");
      $finish;
    end
  end
endmodule
