`timescale 1ns/1ps

module cpu_tb;

    reg clk;
    reg rst;

    wire halted;

    // ==========================================
    // CPU DEBUG SIGNALS
    // ==========================================

    wire [7:0]  pc;
    wire [15:0] instruction;

    wire [7:0] r0;
    wire [7:0] r1;
    wire [7:0] r2;
    wire [7:0] r3;

    wire [7:0] mem_128;
    wire [7:0] memory_data_debug;

    wire [7:0] debug_reg_data_a;
    wire [7:0] debug_reg_data_b;
    wire [7:0] debug_write_data;
    wire [1:0] debug_write_addr;
    wire       debug_reg_write;


    // ==========================================
    // CPU INSTANCE
    // ==========================================

    cpu_core uut (
        .clk(clk),
        .rst(rst),

        .halted(halted),

        .debug_pc(pc),
        .debug_instruction(instruction),

        .debug_r0(r0),
        .debug_r1(r1),
        .debug_r2(r2),
        .debug_r3(r3),

        .debug_mem_128(mem_128),
        .debug_memory_data(memory_data_debug),

        .debug_reg_data_a(debug_reg_data_a),
        .debug_reg_data_b(debug_reg_data_b),
        .debug_write_data(debug_write_data),
        .debug_write_addr(debug_write_addr),
        .debug_reg_write(debug_reg_write)
    );


    // ==========================================
    // CLOCK
    // ==========================================

    always #5 clk = ~clk;


    // ==========================================
    // MAIN TEST
    // ==========================================

    initial begin

        // Create waveform
        $dumpfile("cpu.vcd");
        $dumpvars(0, cpu_tb);

        // Initial values
        clk = 0;
        rst = 1;

        // Hold reset
        #12;

        // Release reset
        rst = 0;

        // Run processor until HALT
        wait(halted);

        // Allow final register values to settle
        #10;


        // ==========================================
        // FINAL CPU STATE
        // ==========================================

        $display("--------------------------------");
        $display("CPU HALTED");
        $display("--------------------------------");

        $display("R0 = %d", r0);
        $display("R1 = %d", r1);
        $display("R2 = %d", r2);
        $display("R3 = %d", r3);

        $display("--------------------------------");


        // ==========================================
        // MOV TEST
        // ==========================================

        if ((r0 == 8'd42) &&
            (r1 == 8'd42) &&
            (r2 == 8'd99) &&
            (r3 == 8'd99))

            $display("MOV TEST PASSED");

        else

            $display("MOV TEST FAILED");


        $finish;

    end


    // ==========================================
    // REGISTER WRITE DEBUG
    // ==========================================

    always @(posedge clk) begin

        if (uut.reg_write) begin

            $display(
                "WRITE DEBUG: time=%0t | INSTR=%h | opcode=%h | reg_a=%d | reg_b=%d | A=%d | B=%d | WD=%d | WA=%d | WE=%b",
                
                $time,

                uut.instruction,

                uut.opcode,

                uut.reg_a,

                uut.reg_b,

                uut.reg_data_a,

                uut.reg_data_b,

                uut.write_data,

                uut.reg_a,

                uut.reg_write
            );

        end

    end


    // ==========================================
    // GENERAL CPU MONITOR
    // ==========================================

    initial begin

        $monitor(
            "TIME=%0t | PC=%d | INSTR=%h | R0=%d | R1=%d | R2=%d | R3=%d | MEM[128]=%d | MEM_DATA=%d | HALT=%b",
            
            $time,

            pc,
            instruction,

            r0,
            r1,
            r2,
            r3,

            mem_128,
            memory_data_debug,

            halted
        );

    end

endmodule