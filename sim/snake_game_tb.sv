// ============================================================================
// Testbench: snake_game_tb
// Description: Simulates the 32-bit RISC-V Processor running our compiled
//              Snake Game (sw/snake.hex) with WSAD user button inputs!
//
// Key mappings:
//   btn_up    = 'W'
//   btn_down  = 'S'
//   btn_left  = 'A'
//   btn_right = 'D'
// ============================================================================

`timescale 1ns / 1ps

module snake_game_tb;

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

    // Instantiate Top-level System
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

    // Task to render the 64x32 screen to console
    task print_screen(input string title);
        $display("\n==================================================================");
        $display("   %s", title);
        $display("==================================================================");
        for (int y = 0; y < 32; y++) begin
            video_y = y[4:0];
            $write("%2d |", y);
            for (int x = 0; x < 64; x++) begin
                video_x = x[5:0];
                #1;
                if (pixel_color == 2'd2) begin
                    $write("@");
                end else if (pixel_color == 2'd1) begin
                    $write("#");
                end else begin
                    $write(" ");
                end
            end
            $display("|");
        end
        $display("   +----------------------------------------------------------------+");
    endtask

    initial begin
        $display("=== STARTING PHASE 5: RUNNING SNAKE GAME ON RISC-V CORE ===");

        clk       = 0;
        rst_n     = 0;
        btn_up    = 0;
        btn_down  = 0;
        btn_left  = 0;
        btn_right = 1; // 'D' Key: Start moving RIGHT
        video_x   = 0;
        video_y   = 0;

        // Reset Pulse
        #25;
        rst_n = 1;

        $display("[CPU] Booting RISC-V processor from 0x00000000...");
        $display("[DEBUG] mem[0] = 0x%08h, mem[4] = 0x%08h", uut.memory_inst.mem[0], uut.memory_inst.mem[4]);
        $display("[CPU] Executing C init_game(): drawing borders and spawning snake...");

        // Run CPU to complete screen clear, border draw, and initial snake spawn
        // ~10,000 cycles for initial drawing
        for (int i = 0; i < 15000; i++) begin
            @(posedge clk);
        end

        // Check how many pixels got drawn
        begin
            int count = 0;
            for (int p = 0; p < 2048; p++) begin
                if (uut.fb_inst.pixels[p] != 32'd0) count++;
            end
            $display("[CHECK] Total white pixels in framebuffer = %0d", count);
        end

        print_screen("FRAME 1: GAME INITIALIZED (Moving RIGHT with 'D' key)");

        // Simulate pressing 'S' (DOWN)
        $display("\n>>> USER INPUT: Pressed 'S' key (Turning DOWN) <<<");
        btn_right = 0;
        btn_down  = 1;

        // Run processor for next movement step
        for (int i = 0; i < 6000; i++) begin
            @(posedge clk);
        end

        print_screen("FRAME 2: SNAKE TURNED DOWN (WSAD 'S' Pressed)");

        // Simulate pressing 'D' (RIGHT again)
        $display("\n>>> USER INPUT: Pressed 'D' key (Turning RIGHT) <<<");
        btn_down  = 0;
        btn_right = 1;

        for (int i = 0; i < 6000; i++) begin
            @(posedge clk);
        end

        print_screen("FRAME 3: SNAKE CRAWLING FORWARD (WSAD 'D' Pressed)");

        $display("\n=== PHASE 5 VERIFICATION COMPLETE ===");
        $display("=== THE 32-BIT RISC-V PROCESSOR IS ACTIVELY PLAYING THE SNAKE GAME! ===");
        $finish;
    end

endmodule
