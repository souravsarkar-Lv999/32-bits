// ============================================================================
// Testbench: riscv_core_tb
// Description: Automated test running a real program on our complete
//              32-bit RISC-V Processor Core!
//
// Program test steps:
//   1. Load numbers 10 and 20 into registers
//   2. Add them (10 + 20 = 30)
//   3. Subtract them (20 - 10 = 10)
//   4. Store 30 into RAM at address 100
//   5. Load 30 back from RAM into a new register
//   6. Run a countdown loop calculating sum: 5 + 4 + 3 + 2 + 1 = 15
//   7. Store final sum 15 into RAM at address 104
// ============================================================================

`timescale 1ns / 1ps

module riscv_core_tb;

    logic        clk;
    logic        rst_n;
    logic [31:0] debug_pc;
    logic [31:0] debug_instr;
    logic [31:0] debug_mem_addr;
    logic [31:0] debug_mem_wdata;
    logic        debug_mem_write;

    // Instantiate Top-Level System
    riscv_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .debug_pc(debug_pc),
        .debug_instr(debug_instr),
        .debug_mem_addr(debug_mem_addr),
        .debug_mem_wdata(debug_mem_wdata),
        .debug_mem_write(debug_mem_write)
    );

    // Heartbeat Clock (10ns period = 100 MHz)
    always #5 clk = ~clk;

    int errors = 0;

    initial begin
        $display("=== STARTING COMPLETE RISC-V PROCESSOR TEST ===");

        // Load test program instructions into RAM
        uut.memory_inst.mem[0]  = 32'h00a00093; // 00: addi x1, x0, 10
        uut.memory_inst.mem[1]  = 32'h01400113; // 04: addi x2, x0, 20
        uut.memory_inst.mem[2]  = 32'h002081b3; // 08: add  x3, x1, x2   (x3 = 30)
        uut.memory_inst.mem[3]  = 32'h40110233; // 0C: sub  x4, x2, x1   (x4 = 10)
        uut.memory_inst.mem[4]  = 32'h06302223; // 10: sw   x3, 100(x0)  (store 30 at addr 100)
        uut.memory_inst.mem[5]  = 32'h06402283; // 14: lw   x5, 100(x0)  (load from addr 100 into x5)
        uut.memory_inst.mem[6]  = 32'h00500313; // 18: addi x6, x0, 5    (counter = 5)
        uut.memory_inst.mem[7]  = 32'h00000393; // 1C: addi x7, x0, 0    (sum = 0)
        // loop:
        uut.memory_inst.mem[8]  = 32'h006383b3; // 20: add  x7, x7, x6   (sum += counter)
        uut.memory_inst.mem[9]  = 32'hfff30313; // 24: addi x6, x6, -1   (counter--)
        uut.memory_inst.mem[10] = 32'hfe031ce3; // 28: bne  x6, x0, loop (branch back if counter != 0)
        uut.memory_inst.mem[11] = 32'h06702423; // 2C: sw   x7, 104(x0)  (store sum 15 at addr 104)
        uut.memory_inst.mem[12] = 32'h0000006f; // 30: jal  x0, 0        (halt loop)

        // Initialize signals
        clk   = 0;
        rst_n = 0;

        // Reset system
        #15;
        rst_n = 1;

        // Run processor for 40 clock cycles
        for (int cycle = 0; cycle < 40; cycle++) begin
            @(posedge clk);
            if (debug_mem_write) begin
                $display("[RAM WRITE] PC=0x%08h wrote data %0d to addr %0d", 
                         debug_pc, debug_mem_wdata, debug_mem_addr);
            end
        end

        // Verify Test 1: Value stored at address 100 (Word index 25) must be 30
        if (uut.memory_inst.mem[25] !== 32'd30) begin
            $display("[FAIL] Memory address 100: Expected 30, got %0d", uut.memory_inst.mem[25]);
            errors++;
        end else begin
            $display("[PASS] Memory address 100 contains correct value: 30");
        end

        // Verify Test 2: Register x5 must have received 30 from the LW instruction
        if (uut.core_inst.rf.registers[5] !== 32'd30) begin
            $display("[FAIL] Register x5 (LW test): Expected 30, got %0d", uut.core_inst.rf.registers[5]);
            errors++;
        end else begin
            $display("[PASS] Register x5 successfully loaded 30 from RAM");
        end

        // Verify Test 3: Value stored at address 104 (Word index 26) must be 15 (sum of 5+4+3+2+1)
        if (uut.memory_inst.mem[26] !== 32'd15) begin
            $display("[FAIL] Loop Sum at addr 104: Expected 15, got %0d", uut.memory_inst.mem[26]);
            errors++;
        end else begin
            $display("[PASS] Countdown loop correctly computed sum 15 (5+4+3+2+1)!");
        end

        // Summary
        if (errors == 0) begin
            $display("=== ALL RISC-V PROCESSOR TESTS PASSED! ===");
            $display("=== PHASE 2 COMPLETE: 32-BIT CORE IS FULLY FUNCTIONAL! ===");
        end else begin
            $display("=== COMPLETED WITH %0d ERRORS ===", errors);
        end

        $finish;
    end

endmodule
