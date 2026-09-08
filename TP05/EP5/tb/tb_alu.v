
`timescale 1ns/1ps

module tb_alu;


  parameter N = 5;
  logic signed [N-1:0] A,B;
  logic [3:0] F; //select
  logic Cout;
  logic signed [N-1:0] S; //salida

  alu #(N) DUT (
    .A(A),
    .B(B),
    .F(F),
    .Cout(Cout),
    .result(S)
  );



  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_alu);
    A = 'd5;
    B = 'd3;
    F = 'b000;
    //Transferencia 0000
    #5
    F = 'b0000;
    #1
    $display("Transferencia => A = %d | Result = %d | Cout = %d",A,S,Cout);
    //Suma 0010
    #5
    F = 'b0010;
    #1
    $display("Suma => A + B = %d | Result = %d | Cout = %d",A+B,S,Cout);
    //Resta 0101
    #5
    F = 'b0101;
    #1
    $display("Resta => A - B = %d | Result = %d | Cout = %d",A-B,S,Cout);
    //Incremento 0001
    #5
    F = 'b0001;
    #1
    $display("Incremento => A + 1 = %d | Result = %d | Cout = %d",A+1,S,Cout);
    //Decremento 0110
    #5
    F = 'b0110;
    #1
    $display("Decremento => A - 1 = %d | Result = %d | Cout = %d",A-1,S,Cout);
    //Acarreo 0010
    #5
    F = 'b0010;
    A = 'd4;
    B = 'd15;
    #1
    $display("Suma (acarreo) => A + B = %d | Result = %d | Cout = %d",A+B,S,Cout);
    //Desborde de signo 0010



    //Parte Logica 
    $display("UNIDAD LOGICA");
    A = 'b01011;
    B = 'b11010;
    //AND 100X
    #5
    F = 'b1000;
    #1
    $display("AND LOGICA => A & B = %b | Result = %b ",A&B,S);
    //OR 101X
    #5
    F = 'b1010;
    #1
    $display("OR LOGICA => A | B = %b | Result = %b ",A|B,S);
    //XOR 110X
    #5
    F = 'b1100;
    #1
    $display("XOR LOGICA => A ^ B = %b | Result = %b ",A^B,S);
    //NEGADO 111X
    #5
    F = 'b1110;
    #1
    $display("NOT LOGICA => ~A = %b | Result = %b ",~A,S);
    $finish;
  end

endmodule