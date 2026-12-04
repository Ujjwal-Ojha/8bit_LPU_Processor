module instruction_memory (
    input  [7:0] address,
    output [15:0] instruction
);

    reg [15:0] memory [0:255];

    integer i;

    initial begin

        for (i = 0; i < 256; i = i + 1)
            memory[i] = 16'h0000;

        // // ==========================================
        // // ALU REGRESSION TEST
        // // ==========================================

        // // LDI R0, 12
        // memory[0] = 16'h200C;

        // // LDI R1, 10
        // memory[1] = 16'h240A;

        // // AND R0, R1
        // memory[2] = 16'h5100;

        // // LDI R2, 12
        // memory[3] = 16'h280C;

        // // OR R2, R1
        // memory[4] = 16'h6900;

        // // LDI R3, 12
        // memory[5] = 16'h2C0C;

        // // XOR R3, R1
        // memory[6] = 16'h7D00;

        // // INC R0
        // memory[7] = 16'h8000;

        // // DEC R2
        // memory[8] = 16'h9800;

        // // HALT
        // memory[9] = 16'hF000;

        // ==========================================
        // MOV TEST
        // ==========================================

        // Default instructions
        memory[0] = 16'h0000;

        // LDI R1, 42
        memory[1] = 16'h242A;

        // MOV R0, R1
        memory[2] = 16'h1100;

        // LDI R2, 99
        memory[3] = 16'h2863;

        // MOV R3, R2
        memory[4] = 16'h1E00;

        // HALT
        memory[5] = 16'hF000;
    end

    assign instruction = memory[address];

endmodule