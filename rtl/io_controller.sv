// ============================================================================
// Module: io_controller (Buttons & Timer Controller)
// Description: Manages the 4 game buttons (Up, Down, Left, Right)
//              and a hardware timer tick for controlling game speed.
//
// Addresses:
//   0x9000_0000: Button status register
//                Bit 0: UP
//                Bit 1: DOWN
//                Bit 2: LEFT
//                Bit 3: RIGHT
//   0x9000_0004: Hardware timer counter (increments every clock cycle)
// ============================================================================

`timescale 1ns / 1ps

module io_controller (
    input  logic        clk,
    input  logic        rst_n,

    // Button Inputs (1 = Pressed, 0 = Released)
    input  logic        btn_up,
    input  logic        btn_down,
    input  logic        btn_left,
    input  logic        btn_right,

    // Bus Interface
    input  logic [31:0] addr,
    output logic [31:0] rdata
);

    // 32-bit hardware timer
    logic [31:0] timer_count;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            timer_count <= 32'd0;
        end else begin
            timer_count <= timer_count + 32'd1;
        end
    end

    // Read Registers
    always_comb begin
        case (addr[3:0])
            4'h0: rdata = {28'd0, btn_right, btn_left, btn_down, btn_up}; // 0x9000_0000
            4'h4: rdata = timer_count;                                      // 0x9000_0004
            default: rdata = 32'd0;
        endcase
    end

endmodule
