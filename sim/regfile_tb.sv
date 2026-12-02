// ============================================================================
// Testbench: regfile_tb
// Description: Automated tester for our 32 storage shelves (regfile).
//              Checks reading, writing, and the special x0 = 0 rule.
// ============================================================================

`timescale 1ns / 1ps

module regfile_tb;

    logic        clk;
    logic        rst_n;
    logic [4:0]  rs1_addr;
    logic [31:0] rs1_data;
    logic [4:0]  rs2_addr;
    logic [31:0] rs2_data;
    logic [4:0]  rd_addr;
    logic [31:0] rd_data;
    logic        wr_en;

    // Connect the storage unit
    regfile uut (
        .clk(clk),
        .rst_n(rst_n),
        .rs1_addr(rs1_addr),
        .rs1_data(rs1_data),
        .rs2_addr(rs2_addr),
        .rs2_data(rs2_data),
        .rd_addr(rd_addr),
        .rd_data(rd_data),
        .wr_en(wr_en)
    );

    // Heartbeat clock: toggles every 5ns
    always #5 clk = ~clk;

    int errors = 0;

    initial begin
        $display("=== STARTING REGFILE TESTBENCH ===");
        clk = 0;
        rst_n = 0;
        wr_en = 0;
        rs1_addr = 0;
        rs2_addr = 0;
        rd_addr = 0;
        rd_data = 0;

        // Reset the system
        #15;
        rst_n = 1;
        #10;

        // Test 1: Write 100 into shelf 1 (x1)
        @(posedge clk);
        wr_en   = 1;
        rd_addr = 5'd1;
        rd_data = 32'd100;
        @(posedge clk);

        // Test 2: Write 200 into shelf 2 (x2)
        rd_addr = 5'd2;
        rd_data = 32'd200;
        @(posedge clk);
        wr_en   = 0;

        // Test 3: Read shelf 1 and 2 at the same time
        rs1_addr = 5'd1;
        rs2_addr = 5'd2;
        #5;
        if (rs1_data !== 32'd100 || rs2_data !== 32'd200) begin
            $display("[FAIL] Read mismatch: x1=%0d (exp 100), x2=%0d (exp 200)", rs1_data, rs2_data);
            errors++;
        end else begin
            $display("[PASS] Read x1 = 100, x2 = 200 correctly");
        end

        // Test 4: Try to write 999 into shelf 0 (x0 must stay 0!)
        @(posedge clk);
        wr_en   = 1;
        rd_addr = 5'd0;
        rd_data = 32'd999;
        @(posedge clk);
        wr_en   = 0;

        rs1_addr = 5'd0;
        #5;
        if (rs1_data !== 32'd0) begin
            $display("[FAIL] Shelf x0 was modified! Got %0d", rs1_data);
            errors++;
        end else begin
            $display("[PASS] Shelf x0 is permanently locked to 0");
        end

        // Summary
        if (errors == 0) begin
            $display("=== ALL REGFILE TESTS PASSED! ===");
        end else begin
            $display("=== COMPLETED WITH %0d ERRORS ===", errors);
        end

        $finish;
    end

endmodule
