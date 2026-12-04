module cpu_core (
    input clk,
    input rst,

    output halted,

    output [7:0] debug_pc,
    output [15:0] debug_instruction,

    output [7:0] debug_r0,
    output [7:0] debug_r1,
    output [7:0] debug_r2,
    output [7:0] debug_r3,
    output [7:0] debug_mem_128,
    output [7:0] debug_memory_data,
    output [7:0] debug_reg_data_a,
    output [7:0] debug_reg_data_b,
    output [7:0] debug_write_data,
    output [1:0] debug_write_addr,
    output debug_reg_write
);

    // ==========================================
    // PC
    // ==========================================

    wire [7:0] pc;

    wire pc_enable;
    wire pc_load;

    wire [7:0] pc_load_value;


    // ==========================================
    // Instruction memory
    // ==========================================

    wire [15:0] instruction_from_memory;


    // ==========================================
    // Instruction register
    // ==========================================

    wire [15:0] instruction;
    wire ir_load;


    // ==========================================
    // Decoder
    // ==========================================

    wire [3:0] opcode;
    wire [1:0] reg_a;
    wire [1:0] reg_b;
    wire [7:0] operand;


    // ==========================================
    // Register file
    // ==========================================

    wire [7:0] reg_data_a;
    wire [7:0] reg_data_b;

    wire reg_write;

    wire [7:0] write_data;


    // ==========================================
    // ALU
    // ==========================================

    wire [3:0] alu_operation;

    wire [7:0] alu_input_a;
    wire [7:0] alu_input_b;

    wire [7:0] alu_result;

    wire alu_zero;
    wire alu_carry;
    wire alu_negative;
    wire alu_overflow;


    // ==========================================
    // FLAGS
    // ==========================================

    wire flags_write;

    wire zero_flag;
    wire carry_flag;
    wire negative_flag;
    wire overflow_flag;


    // ==========================================
    // MEMORY
    // ==========================================

    wire mem_read;
    wire mem_write;

    wire [7:0] memory_data;


    // ==========================================
    // CONTROL
    // ==========================================

    wire alu_src_immediate;


    // ==========================================
    // PC
    // ==========================================

    program_counter PC (
        .clk(clk),
        .rst(rst),

        .pc_enable(pc_enable),
        .pc_load(pc_load),

        .pc_load_value(pc_load_value),

        .pc(pc)
    );


    // ==========================================
    // INSTRUCTION MEMORY
    // ==========================================

    instruction_memory IMEM (
        .address(pc),
        .instruction(instruction_from_memory)
    );


    // ==========================================
    // INSTRUCTION REGISTER
    // ==========================================

    instruction_register IR (
        .clk(clk),
        .rst(rst),

        .load_enable(ir_load),

        .instruction_in(instruction_from_memory),
        .instruction(instruction)
    );


    // ==========================================
    // DECODER
    // ==========================================

    instruction_decoder DECODER (
        .instruction(instruction),

        .opcode(opcode),
        .reg_a(reg_a),
        .reg_b(reg_b),
        .operand(operand)
    );


    // ==========================================
    // REGISTER FILE
    // ==========================================

    register_file REGFILE (
        .clk(clk),
        .rst(rst),

        .read_addr_a(reg_a),
        .read_addr_b(reg_b),

        .read_data_a(reg_data_a),
        .read_data_b(reg_data_b),

        .write_enable(reg_write),
        .write_addr(reg_a),

        .write_data(write_data)
    );


    // ==========================================
    // ALU INPUTS
    // ==========================================

    assign alu_input_a = reg_data_a;

    assign alu_input_b =
        alu_src_immediate ?
        operand :
        reg_data_b;


    // ==========================================
    // ALU CONTROL
    // ==========================================

    alu_control ALU_CONTROL (
        .opcode(opcode),
        .alu_control(alu_operation)
    );


    // ==========================================
    // ALU
    // ==========================================

    alu ALU (
        .a(alu_input_a),
        .b(alu_input_b),

        .alu_control(alu_operation),

        .result(alu_result),

        .zero(alu_zero),
        .carry(alu_carry),
        .negative(alu_negative),
        .overflow(alu_overflow)
    );


    // ==========================================
    // FLAGS
    // ==========================================

    flags_register FLAGS (
        .clk(clk),
        .rst(rst),

        .enable(flags_write),

        .zero_in(alu_zero),
        .carry_in(alu_carry),
        .negative_in(alu_negative),
        .overflow_in(alu_overflow),

        .zero(zero_flag),
        .carry(carry_flag),
        .negative(negative_flag),
        .overflow(overflow_flag)
    );


    // ==========================================
    // DATA MEMORY
    // ==========================================

    data_memory DMEM (
        .clk(clk),
        .rst(rst),

        .mem_read(mem_read),
        .mem_write(mem_write),

        .address(operand),

        .write_data(reg_data_a),

        .read_data(memory_data)
    );

    reg [7:0] memory_data_reg;
    always @(posedge clk) begin
        if (rst)
            memory_data_reg <= 8'd0;
        else if (mem_read)
            memory_data_reg <= memory_data;
    end


    // ==========================================
    // CONTROL UNIT
    // ==========================================

    control_unit CONTROL (
        .clk(clk),
        .rst(rst),

        .opcode(opcode),
        .zero_flag(zero_flag),

        .ir_load(ir_load),

        .pc_enable(pc_enable),
        .pc_load(pc_load),

        .reg_write(reg_write),

        .mem_read(mem_read),
        .mem_write(mem_write),

        .flags_write(flags_write),

        .alu_src_immediate(alu_src_immediate),

        .halted(halted)
    );


    // ==========================================
    // WRITEBACK
    // ==========================================

    // assign write_data =
    //     (opcode == 4'b0001) ? reg_data_b :   // MOV
    //     (opcode == 4'b0010) ? operand    :   // LDI
    //     (opcode == 4'b1010) ? memory_data :  // LD
    //                            alu_result;    // ALU

    assign write_data =
    (opcode == 4'b0001) ? reg_data_b       : // MOV
    (opcode == 4'b0010) ? operand          : // LDI
    (opcode == 4'b1010) ? memory_data_reg  : // LD
                           alu_result;

    // ==========================================
    // JUMP TARGET
    // ==========================================

    assign pc_load_value = operand;


    // ==========================================
    // DEBUG
    // ==========================================

    assign debug_pc          = pc;
    assign debug_instruction = instruction;

    assign debug_r0 = REGFILE.registers[0];
    assign debug_r1 = REGFILE.registers[1];
    assign debug_r2 = REGFILE.registers[2];
    assign debug_r3 = REGFILE.registers[3];

    assign debug_mem_128 = DMEM.memory[8'h80];
    assign debug_memory_data = memory_data_reg;

    assign debug_reg_data_a = reg_data_a;
    assign debug_reg_data_b = reg_data_b;
    assign debug_write_data = write_data;
    assign debug_write_addr = reg_a;
    assign debug_reg_write  = reg_write;

endmodule