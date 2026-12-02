// ============================================================================
// Module: riscv_core
// Description: The complete 32-bit RISC-V Processor Core (RV32I).
//              Connects the Program Counter (Bookmark), Calculator (ALU),
//              Storage Shelves (Regfile), and Recipe Reader (Control Unit).
// ============================================================================

`timescale 1ns / 1ps

module riscv_core (
    input  logic        clk,         // Heartbeat clock tick
    input  logic        rst_n,       // Reset button (0 = reset, 1 = normal)

    // Instruction Memory Bus (Fetching the recipe)
    output logic [31:0] instr_addr,  // Address of current instruction (PC)
    input  logic [31:0] instr,       // Current 32-bit instruction code

    // Data Memory Bus (Reading & Writing RAM)
    output logic [31:0] mem_addr,    // Memory address for Load/Store
    output logic [31:0] mem_wdata,   // Data to write to memory
    output logic        mem_write,   // 1 = write to memory
    output logic        mem_read,    // 1 = read from memory
    input  logic [31:0] mem_rdata    // Data read from memory
);

    // ------------------------------------------------------------------------
    // Control and Internal Signals
    // ------------------------------------------------------------------------
    logic [4:0]  rs1_addr;
    logic [4:0]  rs2_addr;
    logic [4:0]  rd_addr;
    logic [31:0] imm;
    logic [3:0]  alu_op;
    logic        alu_src;
    logic [31:0] alu_result;
    logic        reg_write;
    logic        mem_to_reg;
    logic        branch;
    logic        jump;
    logic        jalr;

    // ------------------------------------------------------------------------
    // 1. Program Counter (The Bookmark)
    // ------------------------------------------------------------------------
    logic [31:0] pc;
    logic [31:0] next_pc;
    logic [31:0] pc_plus_4;
    logic [31:0] pc_branch_target;
    logic [31:0] pc_jalr_target;
    logic        take_branch;

    assign pc_plus_4        = pc + 32'd4;
    assign pc_branch_target = pc + imm;
    assign pc_jalr_target   = {alu_result[31:1], 1'b0};
    assign instr_addr       = pc;

    always_comb begin
        if (jalr) begin
            next_pc = pc_jalr_target;
        end else if (jump || (branch && take_branch)) begin
            next_pc = pc_branch_target;
        end else begin
            next_pc = pc_plus_4;
        end
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= 32'd0;
        end else begin
            pc <= next_pc;
        end
    end

    // ------------------------------------------------------------------------
    // 2. Control Unit (Recipe Reader)
    // ------------------------------------------------------------------------
    control_unit ctrl (
        .instr(instr),
        .rs1_addr(rs1_addr),
        .rs2_addr(rs2_addr),
        .rd_addr(rd_addr),
        .imm(imm),
        .alu_op(alu_op),
        .alu_src(alu_src),
        .reg_write(reg_write),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .jump(jump),
        .jalr(jalr)
    );

    // ------------------------------------------------------------------------
    // 3. Register File (Storage Shelves)
    // ------------------------------------------------------------------------
    logic [31:0] rs1_data;
    logic [31:0] rs2_data;
    logic [31:0] wb_data;

    regfile rf (
        .clk(clk),
        .rst_n(rst_n),
        .rs1_addr(rs1_addr),
        .rs1_data(rs1_data),
        .rs2_addr(rs2_addr),
        .rs2_data(rs2_data),
        .rd_addr(rd_addr),
        .rd_data(wb_data),
        .wr_en(reg_write)
    );

    // ------------------------------------------------------------------------
    // 4. Calculator (ALU)
    // ------------------------------------------------------------------------
    logic [31:0] alu_in_a;
    logic [31:0] alu_in_b;
    logic        alu_zero;

    // For LUI, ALU input A is 0 so (0 + imm = imm)
    assign alu_in_a = (instr[6:0] == 7'b0110111) ? 32'd0 : rs1_data;
    assign alu_in_b = alu_src ? imm : rs2_data;

    alu core_alu (
        .a(alu_in_a),
        .b(alu_in_b),
        .alu_op(alu_op),
        .result(alu_result),
        .zero(alu_zero)
    );

    // ------------------------------------------------------------------------
    // 5. Branch Logic (Decision Making)
    // ------------------------------------------------------------------------
    logic [2:0] funct3;
    assign funct3 = instr[14:12];

    always_comb begin
        case (funct3)
            3'b000:  take_branch = alu_zero;                                 // BEQ (equal)
            3'b001:  take_branch = ~alu_zero;                                // BNE (not equal)
            3'b100:  take_branch = ($signed(rs1_data) < $signed(rs2_data));  // BLT (less than, signed)
            3'b101:  take_branch = ($signed(rs1_data) >= $signed(rs2_data)); // BGE (greater or equal)
            3'b110:  take_branch = (rs1_data < rs2_data);                    // BLTU (less than, unsigned)
            3'b111:  take_branch = (rs1_data >= rs2_data);                   // BGEU (greater or equal)
            default: take_branch = 1'b0;
        endcase
    end

    // ------------------------------------------------------------------------
    // 6. Data Memory and Write-Back Connections
    // ------------------------------------------------------------------------
    assign mem_addr  = alu_result;
    assign mem_wdata = rs2_data;

    // What value goes back into the register shelf:
    // If JUMP: return address (PC + 4)
    // If LOAD from RAM: mem_rdata
    // Otherwise: alu_result
    assign wb_data = jump ? pc_plus_4 : (mem_to_reg ? mem_rdata : alu_result);

endmodule
