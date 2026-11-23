// alu.sv - TP08
// ALU del libro (ALU original.sv) con ALUControl ampliado a 3 bits para agregar EOR.
//   000 ADD | 001 SUB | 010 AND | 011 ORR | 100 EOR
// TP08: ALUControl pasa de [1:0] a [2:0]; las codificaciones viejas solo agregan un 0 adelante.
module alu(input  logic [31:0] a, b,
           input  logic [2:0]  ALUControl,       // TP08: era [1:0]
           output logic [31:0] Result,
           output logic [3:0]  ALUFlags);

  logic neg, zero, carry, overflow;
  logic [31:0] condinvb;
  logic [32:0] sum;
  logic        arith;                             // TP08: 1 en ADD/SUB

  assign condinvb = ALUControl[0] ? ~b : b;
  assign sum      = a + condinvb + ALUControl[0];
  assign arith    = (ALUControl[2:1] == 2'b00);   // TP08

  always_comb
    casex (ALUControl)
      3'b00?:  Result = sum;
      3'b010:  Result = a & b;
      3'b011:  Result = a | b;
      3'b100:  Result = a ^ b;                    // TP08: EOR
      default: Result = 32'bx;
    endcase

  assign neg      = Result[31];
  assign zero     = (Result == 32'b0);
  // TP08: C y V solo en aritmeticas (antes se miraba ALUControl[1] == 0)
  assign carry    = arith & sum[32];
  assign overflow = arith &
                    ~(a[31] ^ b[31] ^ ALUControl[0]) &
                    (a[31] ^ sum[31]);
  assign ALUFlags = {neg, zero, carry, overflow};
endmodule
