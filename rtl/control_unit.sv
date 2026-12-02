// ============================================================================
// Module: control_unit
// Description: The Recipe Reader for our RISC-V processor.
//              Reads each 32-bit instruction code, decodes what action to take,
//              and sets the control switches for the rest of the processor.
// ============================================================================

`timescale 1ns / 1ps

module control_unit (
    input  logic [31:0] instr,       // 32-bit instruction recipe
    
    // Decoded parts of instruction
    output logic [4:0]  rs1_addr,    // First register shelf to read
    output logic [4:0]  rs2_addr,    // Second register shelf to read
    output logic [4:0]  rd_addr,     // Destination register shelf to write
    output logic [31:0] imm,         // Immediate constant number
    
    // Control switches
    output logic [3:0]  alu_op,      // Which math operation for ALU
    output logic        alu_src,     // 0 = register rs2, 1 = immediate constant
    output logic        reg_write,   // 1 = save result to shelf rd
    output logic        mem_read,    // 1 = read from RAM memory
    output logic        mem_write,   // 1 = write to RAM memory
    output logic        mem_to_reg,  // 1 = write RAM data to shelf, 0 = write ALU result
    output logic        branch,      // 1 = conditional jump (if-then)
    output logic        jump,        // 1 = unconditional jump
    output logic        jalr         // 1 = indirect jump (jalr)
);

    // Extract basic fields
    logic [6:0] opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode   = instr[6:0];
    assign rd_addr  = instr[11:7];
    assign funct3   = instr[14:12];
    assign rs1_addr = instr[19:15];
    assign rs2_addr = instr[24:20];
    assign funct7   = instr[31:25];

    // Opcodes in RISC-V
    localparam OPC_R_TYPE = 7'b0110011; // math between 2 registers (add, sub, etc.)
    localparam OPC_I_TYPE = 7'b0010011; // math with a constant number (addi, etc.)
    localparam OPC_LOAD   = 7'b0000011; // load number from memory (lw)
    localparam OPC_STORE  = 7'b0100011; // save number to memory (sw)
    localparam OPC_BRANCH = 7'b1100011; // jump if equal/not equal (beq, bne)
    localparam OPC_JAL    = 7'b1101111; // jump and link
    localparam OPC_JALR   = 7'b1100111; // jump and link register
    localparam OPC_LUI    = 7'b0110111; // load upper immediate

    // ALU operation codes (matching alu.sv)
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_SLL  = 4'b0010;
    localparam ALU_SLT  = 4'b0011;
    localparam ALU_SLTU = 4'b0100;
    localparam ALU_XOR  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_OR   = 4'b1000;
    localparam ALU_AND  = 4'b1001;

    // Decode immediate constant number
    always_comb begin
        case (opcode)
            OPC_I_TYPE,
            OPC_LOAD,
            OPC_JALR:   imm = {{20{instr[31]}}, instr[31:20]};
            OPC_STORE:  imm = {{20{instr[31]}}, instr[31:25], instr[11:7]};
            OPC_BRANCH: imm = {{20{instr[31]}}, instr[7], instr[30:25], instr[11:8], 1'b0};
            OPC_LUI:    imm = {instr[31:12], 12'd0};
            OPC_JAL:    imm = {{12{instr[31]}}, instr[19:12], instr[20], instr[30:21], 1'b0};
            default:    imm = 32'd0;
        endcase
    end

    // Decode control switches and ALU operation
    always_comb begin
        // Default safe values
        reg_write  = 1'b0;
        alu_src    = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        mem_to_reg = 1'b0;
        branch     = 1'b0;
        jump       = 1'b0;
        jalr       = 1'b0;
        alu_op     = ALU_ADD;

        case (opcode)
            OPC_R_TYPE: begin
                reg_write = 1'b1;
                alu_src   = 1'b0; // Use register rs2
                case (funct3)
                    3'b000:  alu_op = (funct7[5]) ? ALU_SUB : ALU_ADD; // add or sub
                    3'b001:  alu_op = ALU_SLL;
                    3'b010:  alu_op = ALU_SLT;
                    3'b011:  alu_op = ALU_SLTU;
                    3'b100:  alu_op = ALU_XOR;
                    3'b101:  alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    3'b110:  alu_op = ALU_OR;
                    3'b111:  alu_op = ALU_AND;
                    default: alu_op = ALU_ADD;
                endcase
            end

            OPC_I_TYPE: begin
                reg_write = 1'b1;
                alu_src   = 1'b1; // Use constant number (imm)
                case (funct3)
                    3'b000:  alu_op = ALU_ADD; // addi
                    3'b001:  alu_op = ALU_SLL;
                    3'b010:  alu_op = ALU_SLT;
                    3'b011:  alu_op = ALU_SLTU;
                    3'b100:  alu_op = ALU_XOR;
                    3'b101:  alu_op = (funct7[5]) ? ALU_SRA : ALU_SRL;
                    3'b110:  alu_op = ALU_OR;
                    3'b111:  alu_op = ALU_AND;
                    default: alu_op = ALU_ADD;
                endcase
            end

            OPC_LOAD: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1; // Address = rs1 + offset
                mem_read   = 1'b1;
                mem_to_reg = 1'b1; // Write data from RAM into shelf
                alu_op     = ALU_ADD;
            end

            OPC_STORE: begin
                alu_src   = 1'b1; // Address = rs1 + offset
                mem_write = 1'b1; // Write rs2 into RAM
                alu_op    = ALU_ADD;
            end

            OPC_BRANCH: begin
                branch = 1'b1;
                alu_op = ALU_SUB; // Subtract to compare if equal
            end

            OPC_JAL: begin
                reg_write = 1'b1; // Save return address
                jump      = 1'b1;
            end

            OPC_JALR: begin
                reg_write = 1'b1; // Save return address
                jump      = 1'b1;
                jalr      = 1'b1;
                alu_src   = 1'b1; // Address = rs1 + offset
                alu_op    = ALU_ADD;
            end

            OPC_LUI: begin
                reg_write = 1'b1; // Write upper immediate to shelf
                alu_src   = 1'b1;
                alu_op    = ALU_ADD;
            end

            default: begin
                // No action for unsupported or unknown instructions
            end
        endcase
    end

endmodule
