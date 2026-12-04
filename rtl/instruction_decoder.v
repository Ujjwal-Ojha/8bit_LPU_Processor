module instruction_decoder (
    input [15:0] instruction,
    output [3:0] opcode,
    output [1:0] reg_a, reg_b,
    output [7:0] operand
);

    assign opcode  = instruction[15:12];
    assign reg_a   = instruction[11:10];
    assign reg_b   = instruction[9:8];
    assign operand = instruction[7:0];

endmodule