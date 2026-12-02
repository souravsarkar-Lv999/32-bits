// ============================================================================
// Module: alu (Arithmetic Logic Unit)
// Description: The 32-bit calculator for our RISC-V processor.
//              Takes two 32-bit inputs (a, b) and an operation code (alu_op).
//              Produces a 32-bit result and a zero flag.
// ============================================================================

`timescale 1ns / 1ps

module alu (
    input  logic [31:0] a,          // First 32-bit number
    input  logic [31:0] b,          // Second 32-bit number
    input  logic [3:0]  alu_op,     // Which math operation to perform (0 to 9)
    output logic [31:0] result,     // The 32-bit calculation answer
    output logic        zero        // High (1) if result is exactly zero
);

    // ALU Operation Codes (RISC-V standard)
    localparam ALU_ADD  = 4'b0000;  // Addition: a + b
    localparam ALU_SUB  = 4'b0001;  // Subtraction: a - b
    localparam ALU_SLL  = 4'b0010;  // Shift Left: a << b
    localparam ALU_SLT  = 4'b0011;  // Compare Signed: (a < b) ? 1 : 0
    localparam ALU_SLTU = 4'b0100;  // Compare Unsigned: (a < b) ? 1 : 0
    localparam ALU_XOR  = 4'b0101;  // Bitwise XOR: a ^ b
    localparam ALU_SRL  = 4'b0110;  // Shift Right Logical: a >> b
    localparam ALU_SRA  = 4'b0111;  // Shift Right Arithmetic: a >>> b
    localparam ALU_OR   = 4'b1000;  // Bitwise OR: a | b
    localparam ALU_AND  = 4'b1001;  // Bitwise AND: a & b

    always_comb begin
        case (alu_op)
            ALU_ADD:  result = a + b;
            ALU_SUB:  result = a - b;
            ALU_SLL:  result = a << b[4:0];
            ALU_SLT:  result = ($signed(a) < $signed(b)) ? 32'd1 : 32'd0;
            ALU_SLTU: result = (a < b) ? 32'd1 : 32'd0;
            ALU_XOR:  result = a ^ b;
            ALU_SRL:  result = a >> b[4:0];
            ALU_SRA:  result = $signed(a) >>> b[4:0];
            ALU_OR:   result = a | b;
            ALU_AND:  result = a & b;
            default:  result = 32'd0;
        endcase
    end

    // The zero flag is 1 whenever the answer is 0
    assign zero = (result == 32'd0);

endmodule
