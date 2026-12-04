module alu_control (
    input [3:0] opcode,
    output reg [3:0] alu_control
);

    always @(*) begin

        case (opcode)
            4'b0011: alu_control = 4'b0000; // ADD
            4'b0100: alu_control = 4'b0001; // SUB
            4'b0101: alu_control = 4'b0010; // AND
            4'b0110: alu_control = 4'b0011; // OR
            4'b0111: alu_control = 4'b0100; // XOR
            4'b1000: alu_control = 4'b0101; // INC
            4'b1001: alu_control = 4'b0110; // DEC
            4'b1110: alu_control = 4'b0001; // CMP uses subtraction
            default: alu_control = 4'b1111;
        endcase

    end

endmodule