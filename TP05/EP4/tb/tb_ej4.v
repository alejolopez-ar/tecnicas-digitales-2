
`timescale 1ns/1ps

module tb_ej4;


  parameter N = 5;
  logic signed [N-1:0] A,B;
  logic [2:0] F; //select
  logic Cout;
  logic signed [N-1:0] S; //salida

  ej4 #(N) DUT (
    .A(A),
    .B(B),
    .F(F),
    .Cout(Cout),
    .S(S)
  );



  initial begin
    $dumpfile("sim/dump.vcd");
    $dumpvars(0, tb_ej4);
    A = 'd5;
    B = 'd3;
    F = 'b000;
    //Transferencia 000
    #5
    F = 'b000;
    #1
    $display("Transferencia => A = %d | S = %d | Cout = %d",A,S,Cout);
    //Suma 010
    #5
    F = 'b010;
    #1
    $display("Suma => A + B = %d | S = %d | Cout = %d",A+B,S,Cout);
    //Resta 101
    #5
    F = 'b101;
    #1
    $display("Resta => A - B = %d | S = %d | Cout = %d",A-B,S,Cout);
    //Incremento 001
    #5
    F = 'b001;
    #1
    $display("Incremento => A + 1 = %d | S = %d | Cout = %d",A+1,S,Cout);
    //Decremento 110
    #5
    F = 'b110;
    #1
    $display("Decremento => A - 1 = %d | S = %d | Cout = %d",A-1,S,Cout);
    //Acarreo 010
    #5
    F = 'b010;
    A = 'd4;
    B = 'd15;
    #1
    $display("Suma (acarreo) => A + B = %d | S = %d | Cout = %d",A+B,S,Cout);
    //Desborde de signo 010


    $finish;
  end

endmodule