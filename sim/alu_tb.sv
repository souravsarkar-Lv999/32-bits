// ============================================================================
// Testbench: alu_tb
// Description: Automated robot tester for our ALU calculator.
//              Tests addition, subtraction, comparisons, and logic operations.
// ============================================================================

`timescale 1ns / 1ps

module alu_tb;

    logic [31:0] a;
    logic [31:0] b;
    logic [3:0]  alu_op;
    logic [31:0] result;
    logic        zero;

    // Connect our ALU calculator
    alu uut (
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .result(result),
        .zero(zero)
    );

    int errors = 0;

    initial begin
        $display("=== STARTING ALU TESTBENCH ===");

        // Test 1: Addition (15 + 25 = 40)
        a = 32'd15; b = 32'd25; alu_op = 4'b0000; #10;
        if (result !== 32'd40 || zero !== 1'b0) begin
            $display("[FAIL] 15 + 25: Expected 40, got %0d", result);
            errors++;
        end else begin
            $display("[PASS] 15 + 25 = 40");
        end

        // Test 2: Subtraction (50 - 20 = 30)
        a = 32'd50; b = 32'd20; alu_op = 4'b0001; #10;
        if (result !== 32'd30 || zero !== 1'b0) begin
            $display("[FAIL] 50 - 20: Expected 30, got %0d", result);
            errors++;
        end else begin
            $display("[PASS] 50 - 20 = 30");
        end

        // Test 3: Subtraction resulting in zero (10 - 10 = 0)
        a = 32'd10; b = 32'd10; alu_op = 4'b0001; #10;
        if (result !== 32'd0 || zero !== 1'b1) begin
            $display("[FAIL] 10 - 10: Expected 0 with zero flag, got %0d", result);
            errors++;
        end else begin
            $display("[PASS] 10 - 10 = 0 (Zero flag active)");
        end

        // Test 4: Bitwise AND (12 & 10 = 8)
        a = 32'd12; b = 32'd10; alu_op = 4'b1001; #10;
        if (result !== 32'd8) begin
            $display("[FAIL] 12 & 10: Expected 8, got %0d", result);
            errors++;
        end else begin
            $display("[PASS] 12 & 10 = 8");
        end

        // Test 5: Bitwise OR (12 | 10 = 14)
        a = 32'd12; b = 32'd10; alu_op = 4'b1000; #10;
        if (result !== 32'd14) begin
            $display("[FAIL] 12 | 10: Expected 14, got %0d", result);
            errors++;
        end else begin
            $display("[PASS] 12 | 10 = 14");
        end

        // Test Summary
        if (errors == 0) begin
            $display("=== ALL ALU TESTS PASSED! ===");
        end else begin
            $display("=== COMPLETED WITH %0d ERRORS ===", errors);
        end

        $finish;
    end

endmodule
