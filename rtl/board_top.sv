// ============================================================================
// Module: board_top
// Description: Physical Hardware Top-Level Wrapper for Artix-7 FPGA boards.
//              - Instantiates the 32-bit RISC-V SoC (riscv_top).
//              - Generates standard 640x480 @ 60Hz VGA timing from 100 MHz clock.
//              - Displays 64x32 retro snake pixels scaled up on VGA monitors.
//              - Red apple (2) -> Bright Red (4'hF, 4'h0, 4'h0)
//              - White snake/border (1) -> Bright White (4'hF, 4'hF, 4'hF)
//              - Connects physical pushbuttons (WSAD / Directions & Reset).
// ============================================================================

`timescale 1ns / 1ps

module board_top (
    input  logic        clk,        // 100 MHz master clock (Pin W5)
    input  logic        btnC,       // Reset button (Pin U18)
    input  logic        btnU,       // Up (Pin T18)
    input  logic        btnD,       // Down (Pin U17)
    input  logic        btnL,       // Left (Pin W19)
    input  logic        btnR,       // Right (Pin T17)

    // Physical 15-pin VGA connector outputs
    output logic [3:0]  vgaRed,     // Pins G19, H19, J19, N19
    output logic [3:0]  vgaGreen,   // Pins J17, H17, G17, D17
    output logic [3:0]  vgaBlue,    // Pins N18, L18, K18, J18
    output logic        Hsync,      // Pin P19
    output logic        Vsync       // Pin R19
);

    // ------------------------------------------------------------------------
    // 1. Clock Divider: 100 MHz -> 25 MHz for standard 640x480 @ 60Hz VGA
    // ------------------------------------------------------------------------
    logic [1:0] clk_div = 2'b0;
    always_ff @(posedge clk) begin
        clk_div <= clk_div + 1'b1;
    end
    wire pix_clk = (clk_div == 2'b00);

    // ------------------------------------------------------------------------
    // 2. VGA Timing Generator (640 x 480 @ 60Hz)
    // ------------------------------------------------------------------------
    // Horizontal: Visible=640, FrontPorch=16, SyncPulse=96, BackPorch=48 -> Total=800
    // Vertical:   Visible=480, FrontPorch=10, SyncPulse=2,  BackPorch=33 -> Total=525
    logic [9:0] h_count = 10'd0;
    logic [9:0] v_count = 10'd0;

    always_ff @(posedge clk) begin
        if (pix_clk) begin
            if (h_count == 10'd799) begin
                h_count <= 10'd0;
                if (v_count == 10'd524)
                    v_count <= 10'd0;
                else
                    v_count <= v_count + 1'b1;
            end else begin
                h_count <= h_count + 1'b1;
            end
        end
    end

    // Sync Pulses (Negative Polarity)
    assign Hsync = ~((h_count >= 10'd656) && (h_count < 10'd752));
    assign Vsync = ~((v_count >= 10'd490) && (v_count < 10'd492));

    // Visible Display Region (640 x 480)
    wire video_active = (h_count < 10'd640) && (v_count < 10'd480);

    // Scale 64x32 Game Grid across 640x480 display (Each cell is 10x15 pixels)
    // 640 / 64 = 10 pixels wide per cell
    // 480 / 32 = 15 pixels tall per cell
    wire [5:0] video_x = (h_count < 640) ? (h_count / 10) : 6'd0;
    wire [4:0] video_y = (v_count < 480) ? (v_count / 15) : 5'd0;
    logic [1:0] pixel_color;

    // ------------------------------------------------------------------------
    // 3. Instantiate the 32-Bit RISC-V SoC
    // ------------------------------------------------------------------------
    wire rst_n = ~btnC; // Active Low reset

    riscv_top #(
        .BOOT_HEX("sw/snake.hex")
    ) processor_soc (
        .clk(clk),
        .rst_n(rst_n),
        .btn_up(btnU),
        .btn_down(btnD),
        .btn_left(btnL),
        .btn_right(btnR),
        .video_x(video_x),
        .video_y(video_y),
        .pixel_color(pixel_color),
        .debug_pc(),
        .debug_instr(),
        .debug_mem_addr(),
        .debug_mem_wdata(),
        .debug_mem_write()
    );

    // ------------------------------------------------------------------------
    // 4. Color DAC Mapping
    // ------------------------------------------------------------------------
    always_comb begin
        if (!video_active) begin
            vgaRed   = 4'h0;
            vgaGreen = 4'h0;
            vgaBlue  = 4'h0;
        end else begin
            case (pixel_color)
                2'd2: begin // RED APPLE
                    vgaRed   = 4'hF;
                    vgaGreen = 4'h0;
                    vgaBlue  = 4'h0;
                end
                2'd1: begin // WHITE SNAKE & BORDER
                    vgaRed   = 4'hF;
                    vgaGreen = 4'hF;
                    vgaBlue  = 4'hF;
                end
                default: begin // BLACK BACKGROUND
                    vgaRed   = 4'h0;
                    vgaGreen = 4'h0;
                    vgaBlue  = 4'h0;
                end
            endcase
        end
    end

endmodule
