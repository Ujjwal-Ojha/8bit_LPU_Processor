`timescale 1ns/1ps

module program_counter_tb;

    reg clk, rst;
    reg pc_enable;
    reg pc_load;
    reg [7:0] pc_load_value;
    wire [7:0] pc;

    program_counter uut (.clk(clk), .rst(rst), .pc_enable(pc_enable), .pc_load(pc_load), .pc_load_value(pc_load_value), .pc(pc));

    // Clock
    always #5 clk = ~clk;

    initial begin

        // Waveform
        $dumpfile("program_counter.vcd");
        $dumpvars(0, program_counter_tb);

        // Initial values
        clk = 0;
        rst = 0;

        pc_enable = 0;
        pc_load = 0;
        pc_load_value = 0;

        // RESET
        rst = 1;
        #10;
        rst = 0;

        // NORMAL COUNTING
        pc_enable = 1;
        pc_load = 0;
        #30; 

        // JUMP
        pc_load = 1;
        pc_load_value = 8'd50;
        #10;
        
        // CONTINUE COUNTING
        pc_load = 0;
        #20;

        // DISABLE PC
        pc_enable = 0;
        #10;
        $finish;

    end

    initial begin
        $monitor(
            "Time=%0t | rst=%b | enable=%b | load=%b | load_value=%d | PC=%d",
            $time, rst, pc_enable, pc_load, pc_load_value, pc
        );
    end

endmodule