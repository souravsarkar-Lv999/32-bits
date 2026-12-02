// ============================================================================
// Module: framebuffer (Screen Memory)
// Description: Word-addressed Screen Memory holding 64 x 32 retro pixels.
//              - Total pixels: 2048 (64 columns wide x 32 rows high).
//              - Values: 0 = Black, 1 = White.
//              - Memory mapped at: 0x8000_0000
//              - In C code: screen[y * 64 + x] = 1 (White) or 0 (Black)
// ============================================================================

`timescale 1ns / 1ps

module framebuffer #(
    parameter WIDTH  = 64,
    parameter HEIGHT = 32,
    parameter TOTAL_PIXELS = WIDTH * HEIGHT // 2048 words
)(
    input  logic        clk,
    
    // CPU Port
    input  logic [31:0] addr,         // Memory address (0x8000_0000 + index * 4)
    input  logic [31:0] wdata,        // 0 = Black, 1 = White
    input  logic        we,           // 1 = Write pixel
    output logic [31:0] rdata,        // Read pixel
    
    // Video Output Port (for screen display / VGA)
    input  logic [5:0]  video_x,      // 0 to 63
    input  logic [4:0]  video_y,      // 0 to 31
    output logic [1:0]  pixel_color   // 0 = Black, 1 = White, 2 = Red
);

    // 2048 pixel cells (2 bits per pixel: 0=Black, 1=White, 2=Red)
    logic [1:0] pixels [0:TOTAL_PIXELS-1];

    // Clear all pixels to Black (0) on startup
    initial begin
        for (int i = 0; i < TOTAL_PIXELS; i++) begin
            pixels[i] = 2'd0;
        end
    end

    // Word address (divide by 4)
    wire [10:0] pixel_index = addr[12:2];

    always_ff @(posedge clk) begin
        if (we && (pixel_index < TOTAL_PIXELS)) begin
            pixels[pixel_index] <= wdata[1:0];
        end
    end

    assign rdata = (pixel_index < TOTAL_PIXELS) ? {30'd0, pixels[pixel_index]} : 32'd0;

    // Video display port
    wire [10:0] video_index = (video_y * WIDTH) + video_x;
    assign pixel_color = pixels[video_index];

    // Frame dump task in local module scope
    task dump_frame();
        integer f;
        f = $fopen("frame_screen.txt", "w");
        if (f != 0) begin
            for (int i = 0; i < TOTAL_PIXELS; i++) begin
                if (pixels[i] == 2'd2)
                    $fwrite(f, "2");
                else if (pixels[i] == 2'd1)
                    $fwrite(f, "1");
                else
                    $fwrite(f, "0");
            end
            $fwrite(f, "\n");
            $fflush(f);
            $fclose(f);
        end else begin
            $display("[WARN] Could not open frame_screen.txt for writing!");
        end
    endtask

endmodule
