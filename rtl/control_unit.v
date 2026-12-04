module control_unit (
    input        clk,
    input        rst,

    input  [3:0] opcode,
    input        zero_flag,

    output reg ir_load,

    output reg pc_enable,
    output reg pc_load,

    output reg reg_write,

    output reg mem_read,
    output reg mem_write,

    output reg flags_write,

    output reg alu_src_immediate,

    output reg halted
);

    localparam FETCH     = 3'd0;
    localparam DECODE    = 3'd1;
    localparam EXECUTE   = 3'd2;
    localparam MEMORY    = 3'd3;
    localparam WRITEBACK = 3'd4;
    localparam HALT      = 3'd5;

    reg [2:0] state;
    reg [2:0] next_state;


    // State register
    always @(posedge clk) begin

        if (rst)
            state <= FETCH;
        else
            state <= next_state;

    end


    // Next-state logic
    always @(*) begin

        case (state)

            FETCH:
                next_state = DECODE;

            DECODE:
                next_state = EXECUTE;

            EXECUTE: begin

                case (opcode)

                    // Memory instructions
                    4'b1010,  // LD
                    4'b1011:  // ST
                        next_state = MEMORY;

                    // Register write instructions
                    4'b0001,  // MOV
                    4'b0010,  // LDI
                    4'b0011,  // ADD
                    4'b0100,  // SUB
                    4'b0101,  // AND
                    4'b0110,  // OR
                    4'b0111,  // XOR
                    4'b1000,  // INC
                    4'b1001:  // DEC
                        next_state = WRITEBACK;

                    // CMP
                    4'b1110:
                        next_state = FETCH;

                    // JMP / JZ
                    4'b1100,
                    4'b1101:
                        next_state = FETCH;

                    // HALT
                    4'b1111:
                        next_state = HALT;

                    // NOP
                    default:
                        next_state = FETCH;

                endcase

            end


            MEMORY: begin

                if (opcode == 4'b1010)
                    next_state = WRITEBACK;
                else
                    next_state = FETCH;

            end


            WRITEBACK:
                next_state = FETCH;


            HALT:
                next_state = HALT;


            default:
                next_state = FETCH;

        endcase

    end


    // Output logic
    always @(*) begin

        // Defaults
        ir_load           = 1'b0;
        pc_enable         = 1'b0;
        pc_load           = 1'b0;
        reg_write         = 1'b0;
        mem_read          = 1'b0;
        mem_write         = 1'b0;
        flags_write       = 1'b0;
        alu_src_immediate = 1'b0;
        halted            = 1'b0;


        case (state)

            // -----------------------------
            // FETCH
            // -----------------------------
            FETCH: begin

                ir_load   = 1'b1;
                pc_enable = 1'b1;

            end


            // -----------------------------
            // EXECUTE
            // -----------------------------
            EXECUTE: begin

                case (opcode)

                    // LDI
                    4'b0010:
                        alu_src_immediate = 1'b1;


                    // ALU instructions
                    4'b0011,
                    4'b0100,
                    4'b0101,
                    4'b0110,
                    4'b0111,
                    4'b1000,
                    4'b1001: begin

                        alu_src_immediate = 1'b0;
                        flags_write = 1'b1;

                    end


                    // CMP
                    4'b1110: begin

                        flags_write = 1'b1;

                    end


                    // JMP
                    4'b1100: begin

                        pc_enable = 1'b1;
                        pc_load   = 1'b1;

                    end


                    // JZ
                    4'b1101: begin

                        if (zero_flag) begin
                            pc_enable = 1'b1;
                            pc_load   = 1'b1;
                        end

                    end


                    // HALT
                    4'b1111:
                        halted = 1'b1;

                endcase

            end


            // -----------------------------
            // MEMORY
            // -----------------------------
            MEMORY: begin

                if (opcode == 4'b1010)
                    mem_read = 1'b1;

                else if (opcode == 4'b1011)
                    mem_write = 1'b1;

            end


            // -----------------------------
            // WRITEBACK
            // -----------------------------
            WRITEBACK: begin

                case (opcode)

                    4'b0001,  // MOV
                    4'b0010,  // LDI
                    4'b0011,  // ADD
                    4'b0100,  // SUB
                    4'b0101,  // AND
                    4'b0110,  // OR
                    4'b0111,  // XOR
                    4'b1000,  // INC
                    4'b1001,  // DEC
                    4'b1010:  // LD
                        reg_write = 1'b1;

                endcase

            end


            // -----------------------------
            // HALT
            // -----------------------------
            HALT:
                halted = 1'b1;

        endcase

    end

endmodule