
`timescale 1ns/1ps

module tb_shifter;


  parameter N = 4;
  logic [N-1:0] dato;
  logic [2:0] H; //select
  logic [N-1:0] out; //salida

  shifter #(N) DUT (
    .D(dato),
    .H(H),
    .out(out)
  );



  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_shifter);
    dato = 'b1101;

    //000 Transfer
    H = 'b0;
    #2
    $display("Transferencia => Salida = %b | Esperado = %b",out,dato);
    //001 SHL
    H = 'b001;
    #2
    $display("Shift Izq => Salida = %b | Esperado = %b",out,dato<<1);
    //010 ASR
    H = 'b010;
    #2
    $display("Shift Aritmetico Der => Salida = %b | Esperado = %b",out,$unsigned($signed(dato) >>> 1));
    //011 cero
    H = 'b011;
    #2
    $display("Cero => Salida = %b | Esperado = %b",out,4'b0);
    //100 Transfer
    H = 'b100;
    #2
    $display("Transferencia => Salida = %b | Esperado = %b",out,dato);
    //101 ROL
    H = 'b101;
    #2
    $display("Rotacion Izq => Salida = %b | Esperado = %b",out,(dato << 1) | (dato >> (N-1)));
    //110 ROR
    H = 'b110;
    #2
    $display("Rotacion Der => Salida = %b | Esperado = %b",out,(dato >> 1) | (dato << (N-1)));
    //111 Transfer
    H = 'b111;
    #2
    $display("Transferencia => Salida = %b | Esperado = %b",out,dato);


    $finish;
  end

endmodule