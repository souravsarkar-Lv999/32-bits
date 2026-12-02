// ============================================================================
// Testbench: phase3_tb
// Description: Automated test for Phase 3: Screen & Buttons!
//              Verifies:
//                1. Reading hardware buttons into CPU registers.
//                2. Writing pixels to the 64x32 monochrome Screen Framebuffer.
//                3. Reading pixel values on the video display bus.
// ============================================================================

`timescale 1ns / 1ps

module phase3_tb;

    logic        clk;
    logic        rst_n;
    logic        btn_up;
    logic        btn_down;
    logic        btn_left;
    logic        btn_right;
    logic [5:0]  video_x;
    logic [4:0]  video_y;
    logic [1:0]  pixel_color;

    logic [31:0] debug_pc;
    logic [31:0] debug_instr;
    logic [31:0] debug_mem_addr;
    logic [31:0] debug_mem_wdata;
    logic        debug_mem_write;

    // Instantiate Top-Level System
    riscv_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .btn_up(btn_up),
        .btn_down(btn_down),
        .btn_left(btn_left),
        .btn_right(btn_right),
        .video_x(video_x),
        .video_y(video_y),
        .pixel_color(pixel_color),
        .debug_pc(debug_pc),
        .debug_instr(debug_instr),
        .debug_mem_addr(debug_mem_addr),
        .debug_mem_wdata(debug_mem_wdata),
        .debug_mem_write(debug_mem_write)
    );

    // Clock generator (10ns = 100MHz)
    always #5 clk = ~clk;

    int errors = 0;

    initial begin
        $display("=== STARTING PHASE 3 TESTBENCH (SCREEN & BUTTONS) ===");

        // Load test program into RAM
        // 0x00: lui  x1, 0x90000    (Load IO controller base address)
        uut.memory_inst.mem[0] = 32'h900000b7;
        // 0x04: lw   x2, 0(x1)      (Read buttons status into register x2)
        uut.memory_inst.mem[1] = 32'h0000a103;
        // 0x08: lui  x3, 0x80000    (Load screen framebuffer base address)
        uut.memory_inst.mem[2] = 32'h800001b7;
        // 0x0C: addi x4, x0, 1      (Color 1 = White)
        uut.memory_inst.mem[3] = 32'h00100213;
        // 0x10: sw   x4, 0(x3)      (Draw White pixel at position x=0, y=0)
        uut.memory_inst.mem[4] = 32'h0041a023;
        // 0x14: sw   x4, 1300(x3)   (Draw White pixel at position x=5, y=5)
        uut.memory_inst.mem[5] = 32'h5041aa23;
        // 0x18: jal  x0, 0          (Halt loop)
        uut.memory_inst.mem[6] = 32'h0000006f;

        // Initialize signals
        clk       = 0;
        rst_n     = 0;
        btn_up    = 0;
        btn_down  = 0;
        btn_left  = 0;
        btn_right = 1; // Press the RIGHT button (Bit 3 = 8)
        video_x   = 0;
        video_y   = 0;

        // Reset
        #15;
        rst_n = 1;

        // Run processor for 25 clock cycles
        for (int i = 0; i < 25; i++) begin
            @(posedge clk);
            if (debug_mem_write) begin
                $display("[CPU WRITE] PC=0x%08h wrote %0d to Address 0x%08h", 
                         debug_pc, debug_mem_wdata, debug_mem_addr);
            end
        end

        // Test 1: Verify Button Read
        // Button register has: bit0=UP, bit1=DOWN, bit2=LEFT, bit3=RIGHT
        // btn_right is pressed, so register x2 should equal 8!
        if (uut.core_inst.rf.registers[2] !== 32'd8) begin
            $display("[FAIL] Button Read: Expected 8 (RIGHT button), got %0d", uut.core_inst.rf.registers[2]);
            errors++;
        end else begin
            $display("[PASS] CPU read hardware button input correctly: RIGHT button detected!");
        end

        // Test 2: Check Screen Pixel (0, 0)
        video_x = 6'd0;
        video_y = 5'd0;
        #5;
        if (pixel_color !== 2'd1) begin
            $display("[FAIL] Screen pixel (0,0): Expected White (1), got %0d", pixel_color);
            errors++;
        end else begin
            $display("[PASS] Screen pixel (0,0) is WHITE (pixel drew successfully)!");
        end

        // Test 3: Check Screen Pixel (5, 5)
        video_x = 6'd5;
        video_y = 5'd5;
        #5;
        if (pixel_color !== 2'd1) begin
            $display("[FAIL] Screen pixel (5,5): Expected White (1), got %0d", pixel_color);
            errors++;
        end else begin
            $display("[PASS] Screen pixel (5,5) is WHITE (pixel drew successfully)!");
        end

        // Test 4: Check Unpainted Pixel (2, 2) - should be Black (0)
        video_x = 6'd2;
        video_y = 5'd2;
        #5;
        if (pixel_color !== 2'd0) begin
            $display("[FAIL] Screen pixel (2,2): Expected Black (0), got %0d", pixel_color);
            errors++;
        end else begin
            $display("[PASS] Screen pixel (2,2) is BLACK (unpainted background)!");
        end

        // Summary
        if (errors == 0) begin
            $display("=== ALL PHASE 3 TESTS PASSED! ===");
            $display("=== SCREEN & BUTTONS ARE FULLY OPERATIONAL! ===");
        end else begin
            $display("=== COMPLETED WITH %0d ERRORS ===", errors);
        end

        $finish;
    end

endmodule
