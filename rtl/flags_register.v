module flags_register (
    
    input  clk, rst, enable,
    input  zero_in, 
    input  carry_in,
    input  negative_in,
    input  overflow_in,

    output reg  zero,
    output reg  carry,
    output reg  negative,
    output reg  overflow
);

    always @(posedge clk) begin

        if (rst) begin
            zero     <= 1'b0;
            carry    <= 1'b0;
            negative <= 1'b0;
            overflow <= 1'b0;
        end
        
        else if (enable) begin
            zero     <= zero_in;
            carry    <= carry_in;
            negative <= negative_in;
            overflow <= overflow_in;
        end

    end

endmodule