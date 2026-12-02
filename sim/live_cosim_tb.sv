// ============================================================================
// Testbench: live_cosim_tb
// Description: Live Hardware Co-Simulation Bridge for Vivado.
//              - Vivado runs our 32-bit RISC-V processor continuously.
//              - Reads real-time button inputs from "buttons.txt" into simulated wires.
//              - Dumps simulated chip Framebuffer pixels to "frame.txt".
//              - In Vivado GUI: All electrical waves (clock, PC, WSAD buttons,
//                memory writes) update LIVE on screen as you play!
// ============================================================================

`timescale 1ns / 1ps

module live_cosim_tb;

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

    // Instantiate Top-level RISC-V SoC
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

    // 100 MHz Clock (10ns period)
    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (debug_mem_write && debug_mem_addr[31:28] == 4'h8 && debug_mem_wdata != 0) begin
            $display("[COSIM WRITE] Address=0x%08h Data=%0d", debug_mem_addr, debug_mem_wdata);
        end
    end

    // Co-simulation File Exchange Loop
    integer btn_file;
    integer btn_code;
    integer last_btn_code = -1;
    integer scan_res;
    integer cycle_count = 0;

    initial begin
        clk       = 0;
        rst_n     = 0;
        btn_up    = 0;
        btn_down  = 0;
        btn_left  = 0;
        btn_right = 1; // Default moving right
        video_x   = 0;
        video_y   = 0;

        // Reset Pulse
        #30;
        rst_n = 1;

        $display("=== VIVADO LIVE CO-SIMULATION STARTED ===");
        $display("[VIVADO] mem[0]=0x%08h, mem[1]=0x%08h", uut.memory_inst.mem[0], uut.memory_inst.mem[1]);
        $display("[VIVADO] Processor running C game from sw/snake.hex");

        // Continuous execution loop
        forever begin
            // Run 5,000 clock cycles of processor execution (50 us)
            repeat (5000) @(posedge clk);
            cycle_count += 5000;

            // 1. Read live button inputs from user
            btn_file = $fopen("buttons.txt", "r");
            if (btn_file != 0) begin
                scan_res = $fscanf(btn_file, "%d", btn_code);
                if (scan_res == 1) begin
                    btn_up    = (btn_code & 1) ? 1'b1 : 1'b0;
                    btn_down  = (btn_code & 2) ? 1'b1 : 1'b0;
                    btn_left  = (btn_code & 4) ? 1'b1 : 1'b0;
                    btn_right = (btn_code & 8) ? 1'b1 : 1'b0;

                    if (btn_code != last_btn_code) begin
                        last_btn_code = btn_code;
                        $display("[INPUT] Key pressed! Code=%0d (W=%b, S=%b, A=%b, D=%b) at Sim Time=%0t ns",
                                 btn_code, btn_up, btn_down, btn_left, btn_right, $time);
                    end
                end
                $fclose(btn_file);
            end

            // 2. Dump live simulated framebuffer pixels (2048 chars)
            uut.fb_inst.dump_frame();
        end
    end

endmodule
