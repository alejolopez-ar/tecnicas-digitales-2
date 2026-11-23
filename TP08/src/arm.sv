// arm.sv - TP08 Tecnicas Digitales II
// Basado en arm_single.sv, David_Harris@hmc.edu y Sarah_Harris@hmc.edu, 25 June 2013
// Implementacion de ciclo unico de un subconjunto de ARMv4.
//
// Los cambios respecto del original estan marcados con "TP08:".
//   - CMP:     cmd = 1010, S = 1. Es un SUB que no escribe el registro destino
//              (senal NoWrite del ALU Decoder) y siempre actualiza NZCV.
//   - Shifter: el operando Rm de las instrucciones DP de registro pasa por un
//              desplazador: Instr[11:7] = shamt5, Instr[6:5] = sh (LSL/LSR/ASR/ROR).
//              El control no cambia. No hay shift por registro (Instr[4] = 1).
//   - EOR:     cmd = 0001. ALUControl pasa a 3 bits (100 = EOR).
//   - LDRB:    LDR con B = Funct[2] = 1. La senal ByteLoad elige el byte
//              ReadData[8*ALUResult[1:0] +: 8], extendido con ceros (little endian).
//
// Instrucciones soportadas: ADD, SUB, AND, ORR, EOR, CMP (con <cond> y S),
// operando 2 inmediato de 8 bits o registro desplazado por inmediato;
// LDR, LDRB, STR con offset inmediato positivo de 12 bits; B.
//
// Codificacion DP: Cond | 00 | I | cmd | S | Rn | Rd | shamt5 sh 0 Rm  (I = 0)
//                                                 | 0000 imm8         (I = 1)
// Memoria:         Cond | 01 | 0 P U B W L | Rn | Rd | imm12
// Branch:          Cond | 10 | 1 0 | imm24

module top(input  logic        clk, reset,
           output logic [31:0] WriteData, DataAdr,
           output logic        MemWrite);

  logic [31:0] PC, Instr, ReadData;

  // instantiate processor and memories
  arm arm(clk, reset, PC, Instr, MemWrite, DataAdr,
          WriteData, ReadData);
  imem imem(PC, Instr);
  dmem dmem(clk, MemWrite, DataAdr, WriteData, ReadData);
endmodule

module dmem(input  logic        clk, we,
            input  logic [31:0] a, wd,
            output logic [31:0] rd);

  logic [31:0] RAM[63:0];

  assign rd = RAM[a[31:2]]; // word aligned

  always_ff @(posedge clk)
    if (we) RAM[a[31:2]] <= wd;
endmodule

module imem(input  logic [31:0] a,
            output logic [31:0] rd);

  // TP08: 128 palabras (el original tiene 64); memfile3 ocupa 86
  logic [31:0] RAM[127:0];
  string memfile;

  // TP08: el programa se elige en simulacion con +MEMFILE=archivo.dat
  // (por defecto memfile.dat, como el original)
  initial begin
    if (!$value$plusargs("MEMFILE=%s", memfile)) memfile = "memfile.dat";
    $readmemh(memfile, RAM);
  end

  assign rd = RAM[a[31:2]]; // word aligned
endmodule

module arm(input  logic        clk, reset,
           output logic [31:0] PC,
           input  logic [31:0] Instr,
           output logic        MemWrite,
           output logic [31:0] ALUResult, WriteData,
           input  logic [31:0] ReadData);

  logic [3:0] ALUFlags;
  logic       RegWrite,
              ALUSrc, MemtoReg, PCSrc;
  logic       ByteLoad;                 // TP08: LDRB
  logic [1:0] RegSrc, ImmSrc;
  logic [2:0] ALUControl;               // TP08: era [1:0]

  controller c(clk, reset, Instr[31:12], ALUFlags,
               RegSrc, RegWrite, ImmSrc,
               ALUSrc, ALUControl,
               MemWrite, MemtoReg, PCSrc, ByteLoad);
  datapath dp(clk, reset,
              RegSrc, RegWrite, ImmSrc,
              ALUSrc, ALUControl,
              MemtoReg, PCSrc, ByteLoad,
              ALUFlags, PC, Instr,
              ALUResult, WriteData, ReadData);
endmodule

module controller(input  logic         clk, reset,
                  input  logic [31:12] Instr,
                  input  logic [3:0]   ALUFlags,
                  output logic [1:0]   RegSrc,
                  output logic         RegWrite,
                  output logic [1:0]   ImmSrc,
                  output logic         ALUSrc,
                  output logic [2:0]   ALUControl,   // TP08: era [1:0]
                  output logic         MemWrite, MemtoReg,
                  output logic         PCSrc,
                  output logic         ByteLoad);    // TP08: LDRB

  logic [1:0] FlagW;
  logic       PCS, RegW, MemW;
  logic       NoWrite;                               // TP08: CMP

  decode dec(Instr[27:26], Instr[25:20], Instr[15:12],
             FlagW, PCS, RegW, MemW,
             MemtoReg, ALUSrc, ImmSrc, RegSrc, ALUControl,
             NoWrite, ByteLoad);
  condlogic cl(clk, reset, Instr[31:28], ALUFlags,
               FlagW, PCS, RegW, MemW, NoWrite,
               PCSrc, RegWrite, MemWrite);
endmodule

module decode(input  logic [1:0] Op,
              input  logic [5:0] Funct,
              input  logic [3:0] Rd,
              output logic [1:0] FlagW,
              output logic       PCS, RegW, MemW,
              output logic       MemtoReg, ALUSrc,
              output logic [1:0] ImmSrc, RegSrc,
              output logic [2:0] ALUControl,         // TP08: era [1:0]
              output logic       NoWrite,            // TP08: CMP
              output logic       ByteLoad);          // TP08: LDRB

  logic [9:0] controls;
  logic       Branch, ALUOp;

  // Main Decoder

  always_comb
    casex(Op)
                            // Data processing immediate
      2'b00: if (Funct[5])  controls = 10'b0000101001;
                            // Data processing register
             else           controls = 10'b0000001001;
                            // LDR / LDRB
      2'b01: if (Funct[0])  controls = 10'b0001111000;
                            // STR
             else           controls = 10'b1001110100;
                            // B
      2'b10:                controls = 10'b0110100010;
                            // Unimplemented
      default:              controls = 10'bx;
    endcase

  assign {RegSrc, ImmSrc, ALUSrc, MemtoReg,
          RegW, MemW, Branch, ALUOp} = controls;

  // TP08: LDRB = instruccion de memoria (Op = 01) de carga (L = Funct[0] = 1)
  // con el bit B (Funct[2]) en 1. Mismos controles que LDR + ByteLoad.
  assign ByteLoad = (Op == 2'b01) & Funct[0] & Funct[2];

  // ALU Decoder
  always_comb
    if (ALUOp) begin                 // which DP Instr?
      NoWrite = 1'b0;
      case(Funct[4:1])
        4'b0100: ALUControl = 3'b000; // ADD
        4'b0010: ALUControl = 3'b001; // SUB
        4'b0000: ALUControl = 3'b010; // AND
        4'b1100: ALUControl = 3'b011; // ORR
        4'b0001: ALUControl = 3'b100; // TP08: EOR
        4'b1010: begin                // TP08: CMP = SUB sin escribir Rd
                   ALUControl = 3'b001;
                   NoWrite    = 1'b1;
                 end
        default: ALUControl = 3'bx;   // unimplemented
      endcase
      // update flags if S bit is set
      // (C & V only updated for arith instructions)
      FlagW[1]      = Funct[0]; // FlagW[1] = S-bit
      // FlagW[0] = S-bit & (ADD | SUB)   (CMP usa ALUControl = SUB)
      FlagW[0]      = Funct[0] &
        (ALUControl == 3'b000 | ALUControl == 3'b001);
    end else begin
      ALUControl = 3'b000; // add for non-DP instructions
      FlagW      = 2'b00;  // don't update Flags
      NoWrite    = 1'b0;   // TP08
    end

  // PC Logic
  assign PCS  = ((Rd == 4'b1111) & RegW) | Branch;
endmodule

module condlogic(input  logic       clk, reset,
                 input  logic [3:0] Cond,
                 input  logic [3:0] ALUFlags,
                 input  logic [1:0] FlagW,
                 input  logic       PCS, RegW, MemW,
                 input  logic       NoWrite,         // TP08: CMP
                 output logic       PCSrc, RegWrite, MemWrite);

  logic [1:0] FlagWrite;
  logic [3:0] Flags;
  logic       CondEx;

  flopenr #(2)flagreg1(clk, reset, FlagWrite[1],
                       ALUFlags[3:2], Flags[3:2]);
  flopenr #(2)flagreg0(clk, reset, FlagWrite[0],
                       ALUFlags[1:0], Flags[1:0]);

  // write controls are conditional
  condcheck cc(Cond, Flags, CondEx);
  assign FlagWrite = FlagW & {2{CondEx}};
  assign RegWrite  = RegW  & CondEx & ~NoWrite;     // TP08: CMP no escribe Rd
  assign MemWrite  = MemW  & CondEx;
  assign PCSrc     = PCS   & CondEx;
endmodule

module condcheck(input  logic [3:0] Cond,
                 input  logic [3:0] Flags,
                 output logic       CondEx);

  logic neg, zero, carry, overflow, ge;

  assign {neg, zero, carry, overflow} = Flags;
  assign ge = (neg == overflow);

  always_comb
    case(Cond)
      4'b0000: CondEx = zero;             // EQ
      4'b0001: CondEx = ~zero;            // NE
      4'b0010: CondEx = carry;            // CS
      4'b0011: CondEx = ~carry;           // CC
      4'b0100: CondEx = neg;              // MI
      4'b0101: CondEx = ~neg;             // PL
      4'b0110: CondEx = overflow;         // VS
      4'b0111: CondEx = ~overflow;        // VC
      4'b1000: CondEx = carry & ~zero;    // HI
      4'b1001: CondEx = ~(carry & ~zero); // LS
      4'b1010: CondEx = ge;               // GE
      4'b1011: CondEx = ~ge;              // LT
      4'b1100: CondEx = ~zero & ge;       // GT
      4'b1101: CondEx = ~(~zero & ge);    // LE
      4'b1110: CondEx = 1'b1;             // Always
      default: CondEx = 1'bx;             // undefined
    endcase
endmodule

module datapath(input  logic        clk, reset,
                input  logic [1:0]  RegSrc,
                input  logic        RegWrite,
                input  logic [1:0]  ImmSrc,
                input  logic        ALUSrc,
                input  logic [2:0]  ALUControl,     // TP08: era [1:0]
                input  logic        MemtoReg,
                input  logic        PCSrc,
                input  logic        ByteLoad,       // TP08: LDRB
                output logic [3:0]  ALUFlags,
                output logic [31:0] PC,
                input  logic [31:0] Instr,
                output logic [31:0] ALUResult, WriteData,
                input  logic [31:0] ReadData);

  logic [31:0] PCNext, PCPlus4, PCPlus8;
  logic [31:0] ExtImm, SrcA, SrcB, Result;
  logic [31:0] ShiftedB;                    // TP08: Rm desplazado
  logic [31:0] ByteData, LoadData;          // TP08: LDRB
  logic [3:0]  RA1, RA2;

  // next PC logic
  mux2 #(32)  pcmux(PCPlus4, Result, PCSrc, PCNext);
  flopr #(32) pcreg(clk, reset, PCNext, PC);
  adder #(32) pcadd1(PC, 32'b100, PCPlus4);
  adder #(32) pcadd2(PCPlus4, 32'b100, PCPlus8);

  // register file logic
  mux2 #(4)   ra1mux(Instr[19:16], 4'b1111, RegSrc[0], RA1);
  mux2 #(4)   ra2mux(Instr[3:0], Instr[15:12], RegSrc[1], RA2);
  regfile     rf(clk, RegWrite, RA1, RA2,
                 Instr[15:12], Result, PCPlus8,
                 SrcA, WriteData);

  // TP08: LDRB. Elige el byte de la palabra leida segun ALUResult[1:0]
  // y lo extiende con ceros; ByteLoad elige entre palabra y byte.
  bytesel     bsel(ReadData, ALUResult[1:0], ByteData);
  mux2 #(32)  ldmux(ReadData, ByteData, ByteLoad, LoadData);
  mux2 #(32)  resmux(ALUResult, LoadData, MemtoReg, Result);  // TP08: era ReadData
  extend      ext(Instr[23:0], ImmSrc, ExtImm);

  // ALU logic
  // TP08: shifter entre RD2 y el mux de SrcB. WriteData (dato de STR) sigue
  // siendo RD2 sin desplazar.
  shifter     sh(WriteData, ShiftedB, Instr[11:7], Instr[6:5]);
  mux2 #(32)  srcbmux(ShiftedB, ExtImm, ALUSrc, SrcB);           // TP08: era WriteData
  alu         alu(SrcA, SrcB, ALUControl,
                  ALUResult, ALUFlags);
endmodule

// TP08: selector de byte para LDRB (little endian: el byte 0 es el menos significativo)
module bytesel(input  logic [31:0] word,
               input  logic [1:0]  offset,
               output logic [31:0] y);

  always_comb
    case (offset)
      2'b00: y = {24'b0, word[7:0]};
      2'b01: y = {24'b0, word[15:8]};
      2'b10: y = {24'b0, word[23:16]};
      2'b11: y = {24'b0, word[31:24]};
    endcase
endmodule

module regfile(input  logic        clk,
               input  logic        we3,
               input  logic [3:0]  ra1, ra2, wa3,
               input  logic [31:0] wd3, r15,
               output logic [31:0] rd1, rd2);

  logic [31:0] rf[14:0];

  // three ported register file
  // read two ports combinationally
  // write third port on rising edge of clock
  // register 15 reads PC+8 instead

  always_ff @(posedge clk)
    if (we3) rf[wa3] <= wd3;

  assign rd1 = (ra1 == 4'b1111) ? r15 : rf[ra1];
  assign rd2 = (ra2 == 4'b1111) ? r15 : rf[ra2];
endmodule

module extend(input  logic [23:0] Instr,
              input  logic [1:0]  ImmSrc,
              output logic [31:0] ExtImm);

  always_comb
    case(ImmSrc)
               // 8-bit unsigned immediate
      2'b00:   ExtImm = {24'b0, Instr[7:0]};
               // 12-bit unsigned immediate
      2'b01:   ExtImm = {20'b0, Instr[11:0]};
               // 24-bit two's complement shifted branch
      2'b10:   ExtImm = {{6{Instr[23]}}, Instr[23:0], 2'b00};
      default: ExtImm = 32'bx; // undefined
    endcase
endmodule

module adder #(parameter WIDTH=8)
              (input  logic [WIDTH-1:0] a, b,
               output logic [WIDTH-1:0] y);

  assign y = a + b;
endmodule

module flopenr #(parameter WIDTH = 8)
                (input  logic             clk, reset, en,
                 input  logic [WIDTH-1:0] d,
                 output logic [WIDTH-1:0] q);

  always_ff @(posedge clk, posedge reset)
    if (reset)   q <= 0;
    else if (en) q <= d;
endmodule

module flopr #(parameter WIDTH = 8)
              (input  logic             clk, reset,
               input  logic [WIDTH-1:0] d,
               output logic [WIDTH-1:0] q);

  always_ff @(posedge clk, posedge reset)
    if (reset) q <= 0;
    else       q <= d;
endmodule

module mux2 #(parameter WIDTH = 8)
             (input  logic [WIDTH-1:0] d0, d1,
              input  logic             s,
              output logic [WIDTH-1:0] y);

  assign y = s ? d1 : d0;
endmodule
