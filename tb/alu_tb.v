`timescale 1ns/1ps

module alu_tb;

    reg [7:0] a;
    reg [7:0] b;
    reg [3:0] alu_control;

    wire [7:0] result;
    wire zero;
    wire carry;
    wire negative;
    wire overflow;

    alu uut (
        .a(a),
        .b(b),
        .alu_control(alu_control),

        .result(result),
        .zero(zero),
        .carry(carry),
        .negative(negative),
        .overflow(overflow)
    );

    initial begin
        
        $monitor("Time=%0t | A=%d | B=%d | CTRL=%b | RESULT=%d | Z=%b C=%b N=%b V=%b",
                    $time, a, b, alu_control, result, zero, carry, negative, overflow);

        // ADD
        a = 8'd10;
        b = 8'd5;
        alu_control = 4'b0000;
        #10;

        // SUB
        a = 8'd10;
        b = 8'd5;
        alu_control = 4'b0001;
        #10;

        // AND
        a = 8'b10101010;
        b = 8'b11001100;
        alu_control = 4'b0010;
        #10;

        // OR
        a = 8'b10101010;
        b = 8'b11001100;
        alu_control = 4'b0011;
        #10;

        // XOR
        a = 8'b10101010;
        b = 8'b11001100;
        alu_control = 4'b0100;
        #10;

        // INC
        a = 8'd20;
        b = 8'd0;
        alu_control = 4'b0101;
        #10;

        // DEC
        a = 8'd20;
        b = 8'd0;
        alu_control = 4'b0110;
        #10;

        $finish;

    end

endmodule
