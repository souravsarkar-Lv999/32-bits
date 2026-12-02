// ============================================================================
// Testbench: control_unit_tb
// Description: Automated tester for the Recipe Reader (control_unit).
//              Verifies decoding of ADD, SUB, ADDI, SW, and LW instructions.
// ============================================================================

`timescale 1ns / 1ps

module control_unit_tb;

    logic [31:0] instr;
    logic [4:0]  rs1_addr;
    logic [4:0]  rs2_addr;
    logic [4:0]  rd_addr;
    logic [31:0] imm;
    logic [3:0]  alu_op;
    logic        alu_src;
    logic        reg_write;
    logic        mem_read;
    logic        mem_write;
    logic        mem_to_reg;
    logic        branch;
    logic        jump;

    // Connect the Recipe Reader
    control_unit uut (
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
        .jump(jump)
    );

    int errors = 0;

    initial begin
        $display("=== STARTING CONTROL UNIT TESTBENCH ===");

        // Test 1: "add x1, x2, x3" (Hex: 0x003100B3)
        // Should read shelves 2 and 3, add them, and write to shelf 1
        instr = 32'h003100B3; #10;
        if (rs1_addr !== 5'd2 || rs2_addr !== 5'd3 || rd_addr !== 5'd1 ||
            reg_write !== 1'b1 || alu_src !== 1'b0 || alu_op !== 4'b0000) begin
            $display("[FAIL] ADD instruction decoding failed");
            errors++;
        end else begin
            $display("[PASS] 'add x1, x2, x3' correctly decoded");
        end

        // Test 2: "sub x1, x2, x3" (Hex: 0x403100B3)
        // Should read shelves 2 and 3, subtract, and write to shelf 1
        instr = 32'h403100B3; #10;
        if (alu_op !== 4'b0001 || reg_write !== 1'b1) begin
            $display("[FAIL] SUB instruction decoding failed");
            errors++;
        end else begin
            $display("[PASS] 'sub x1, x2, x3' correctly decoded");
        end

        // Test 3: "addi x1, x2, 42" (Hex: 0x02A10093)
        // Should add constant number 42 to shelf 2, and write to shelf 1
        instr = 32'h02A10093; #10;
        if (rs1_addr !== 5'd2 || rd_addr !== 5'd1 || imm !== 32'd42 ||
            alu_src !== 1'b1 || reg_write !== 1'b1) begin
            $display("[FAIL] ADDI instruction decoding failed");
            errors++;
        end else begin
            $display("[PASS] 'addi x1, x2, 42' correctly decoded");
        end

        // Test 4: "sw x3, 8(x2)" (Hex: 0x00312423)
        // Store number in shelf 3 into RAM memory
        instr = 32'h00312423; #10;
        if (mem_write !== 1'b1 || imm !== 32'd8 || rs1_addr !== 5'd2 || rs2_addr !== 5'd3) begin
            $display("[FAIL] SW (Store) instruction decoding failed");
            errors++;
        end else begin
            $display("[PASS] 'sw x3, 8(x2)' correctly decoded");
        end

        // Test 5: "lw x1, 16(x2)" (Hex: 0x01012083)
        // Load number from RAM memory into shelf 1
        instr = 32'h01012083; #10;
        if (mem_read !== 1'b1 || mem_to_reg !== 1'b1 || reg_write !== 1'b1 || imm !== 32'd16) begin
            $display("[FAIL] LW (Load) instruction decoding failed");
            errors++;
        end else begin
            $display("[PASS] 'lw x1, 16(x2)' correctly decoded");
        end

        // Summary
        if (errors == 0) begin
            $display("=== ALL CONTROL UNIT TESTS PASSED! ===");
        end else begin
            $display("=== COMPLETED WITH %0d ERRORS ===", errors);
        end

        $finish;
    end

endmodule
