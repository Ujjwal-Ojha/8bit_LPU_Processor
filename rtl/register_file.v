module register_file (

    input clk, rst,

    // Read ports
    input  [1:0] read_addr_a,
    input  [1:0] read_addr_b,

    output [7:0] read_data_a,
    output [7:0] read_data_b,

    // Write port
    input  write_enable,
    input  [1:0] write_addr,
    input  [7:0] write_data
);

    reg [7:0] registers [0:3];

    integer i;

    // Reset and write operation
    always @(posedge clk) begin

        if (rst) begin

            for (i = 0; i < 4; i = i + 1) begin
                registers[i] <= 8'b0;
            end

        end

        else if (write_enable) begin

            registers[write_addr] <= write_data;

        end

    end

    // Combinational read ports
    assign read_data_a = registers[read_addr_a];
    assign read_data_b = registers[read_addr_b];

endmodule