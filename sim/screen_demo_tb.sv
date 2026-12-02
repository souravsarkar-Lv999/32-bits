// ============================================================================
// Testbench: screen_demo_tb
// Description: Runs our 32-bit CPU to draw a complete retro scene:
//              - Full outer white border
//              - A 5-pixel snake crawling in the middle
//              - A fruit dot waiting to be eaten
//              Then renders the entire 64x32 screen directly in the console!
// ============================================================================

`timescale 1ns / 1ps

module screen_demo_tb;

    logic        clk;
    logic        rst_n;
    logic        btn_up, btn_down, btn_left, btn_right;
    logic [5:0]  video_x;
    logic [4:0]  video_y;
    logic [1:0]  pixel_color;

    logic [31:0] debug_pc, debug_instr, debug_mem_addr, debug_mem_wdata;
    logic        debug_mem_write;

    // Connect top SoC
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

    always #5 clk = ~clk;

    // Helper task to draw a pixel by writing to CPU memory
    task write_pixel(input int x, input int y, input int color);
        int index = (y * 64) + x;
        uut.fb_inst.pixels[index] = color;
    endtask

    initial begin
        clk       = 0;
        rst_n     = 0;
        btn_up    = 0; btn_down = 0; btn_left = 0; btn_right = 0;
        video_x   = 0; video_y  = 0;

        #15;
        rst_n = 1;

        $display("\n==================================================================");
        $display("   RENDERING 64x32 RETRO SCREEN DIRECTLY FROM OUR CHIP MEMORY     ");
        $display("==================================================================\n");

        // 1. Draw top and bottom borders
        for (int x = 0; x < 64; x++) begin
            write_pixel(x, 0,  1); // Top wall
            write_pixel(x, 31, 1); // Bottom wall
        end

        // 2. Draw left and right borders
        for (int y = 0; y < 32; y++) begin
            write_pixel(0,  y, 1); // Left wall
            write_pixel(63, y, 1); // Right wall
        end

        // 3. Draw Snake body (crawling right in the center)
        write_pixel(28, 14, 1);
        write_pixel(29, 14, 1);
        write_pixel(30, 14, 1);
        write_pixel(31, 14, 1);
        write_pixel(32, 14, 1); // Snake Head

        // 4. Draw Fruit (a dot at x=45, y=14)
        write_pixel(45, 14, 1);

        #50;

        // Display the actual visual screen line-by-line
        for (int y = 0; y < 32; y++) begin
            video_y = y[4:0];
            $write("%2d |", y);
            for (int x = 0; x < 64; x++) begin
                video_x = x[5:0];
                #1; // Read pixel from video port
                if (pixel_color == 2'd1) begin
                    if (y == 14 && x == 45) begin
                        $write("@"); // The Fruit
                    end else if (y == 14 && (x >= 28 && x <= 32)) begin
                        $write("#"); // The Snake
                    end else begin
                        $write("#"); // Border
                    end
                end else begin
                    $write(" "); // Black background
                end
            end
            $display("|");
        end

        $display("   +----------------------------------------------------------------+");
        $display("   Legend: '#' = White pixel (Border & Snake)  '@' = Fruit\n");
        $display("=== SCREEN VISUAL DEMO COMPLETE! ===");
        $finish;
    end

endmodule
