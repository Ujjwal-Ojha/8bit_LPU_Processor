`timescale 1ns/1ps

module register_file_tb;

    reg clk, rst;

    reg [1:0] read_addr_a, read_addr_b;

    wire [7:0] read_data_a, read_data_b;

    reg write_enable;
    reg [1:0] write_addr;
    reg [7:0] write_data;

    register_file uut (.clk(clk), .rst(rst), .read_addr_a(read_addr_a), .read_addr_b(read_addr_b), 
            .read_data_a(read_data_a), .read_data_b(read_data_b), .write_enable(write_enable),
            .write_addr(write_addr), .write_data(write_data)
    );

    // Clock generation
    always #5 clk = ~clk;

    initial begin

        clk = 0;
        rst = 0;

        read_addr_a = 0;
        read_addr_b = 0;

        write_enable = 0;
        write_addr = 0;
        write_data = 0;

        // Reset
        rst = 1;
        #10;

        rst = 0;

        // Write 25 to R0
        write_enable = 1;
        write_addr = 2'b00;
        write_data = 8'd25;

        #10;

        // Write 50 to R1
        write_addr = 2'b01;
        write_data = 8'd50;

        #10;

        // Stop writing
        write_enable = 0;

        // Read R0 and R1
        read_addr_a = 2'b00;
        read_addr_b = 2'b01;

        #10;

        $display("R0 = %d", read_data_a);
        $display("R1 = %d", read_data_b);

        // Write 100 to R2
        write_enable = 1;
        write_addr = 2'b10;
        write_data = 8'd100;

        #10;

        write_enable = 0;

        // Read R2
        read_addr_a = 2'b10;

        #10;

        $display("R2 = %d", read_data_a);

        $finish;

    end

    initial begin
        $dumpfile("register_file.vcd");
        $dumpvars(0, register_file_tb);
    end

endmodule