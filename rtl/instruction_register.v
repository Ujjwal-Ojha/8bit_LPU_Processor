module instruction_register (
    input clk, rst,
    input load_enable,

    input  [15:0] instruction_in,
    output reg [15:0] instruction
);

    always @(posedge clk) begin

        if (rst)
            instruction <= 16'h0000;

        else if (load_enable)
            instruction <= instruction_in;

    end

endmodule