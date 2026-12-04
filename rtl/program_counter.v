module program_counter (
    input  clk, rst,
    input  pc_enable,
    input  pc_load,
    input  [7:0] pc_load_value,

    output reg [7:0] pc
);

    always @(posedge clk) begin

        if (rst) begin
            pc <= 8'd0;
        end

        else if (pc_enable) begin
            if (pc_load)
                pc <= pc_load_value;
            else
                pc <= pc + 8'd1;
        end

    end

endmodule