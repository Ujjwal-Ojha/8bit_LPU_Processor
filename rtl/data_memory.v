module data_memory (
    input        clk,
    input        rst,

    input        mem_read,
    input        mem_write,

    input  [7:0] address,
    input  [7:0] write_data,

    output reg [7:0] read_data
);

    reg [7:0] memory [0:255];

    integer i;

    // ==========================================
    // WRITE / RESET
    // ==========================================

    always @(posedge clk) begin

        if (rst) begin

            for (i = 0; i < 256; i = i + 1)
                memory[i] <= 8'd0;

        end

        else if (mem_write) begin

            memory[address] <= write_data;

        end

    end


    // ==========================================
    // COMBINATIONAL READ
    // ==========================================

    always @(*) begin

        if (mem_read)
            read_data = memory[address];

        else
            read_data = 8'd0;

    end

endmodule