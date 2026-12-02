// ============================================================================
// Module: bus_interconnect
// Description: Traffic cop for the processor bus.
//              Directs read and write requests to:
//                - RAM Memory:         0x0000_0000 to 0x0000_3FFF
//                - Screen Framebuffer: 0x8000_0000 to 0x8000_1FFF
//                - Buttons & IO:       0x9000_0000 to 0x9000_000F
// ============================================================================

`timescale 1ns / 1ps

module bus_interconnect (
    // CPU Port
    input  logic [31:0] cpu_addr,
    input  logic [31:0] cpu_wdata,
    input  logic        cpu_we,
    input  logic        cpu_re,
    output logic [31:0] cpu_rdata,

    // RAM Port
    output logic [31:0] ram_addr,
    output logic [31:0] ram_wdata,
    output logic        ram_we,
    input  logic [31:0] ram_rdata,

    // Framebuffer Port
    output logic [31:0] fb_addr,
    output logic [31:0] fb_wdata,
    output logic        fb_we,
    input  logic [31:0] fb_rdata,

    // IO / Buttons Port
    output logic [31:0] io_addr,
    input  logic [31:0] io_rdata
);

    // Address Decoding: Look at top nibble
    wire sel_ram = (cpu_addr[31:28] == 4'h0);
    wire sel_fb  = (cpu_addr[31:28] == 4'h8);
    wire sel_io  = (cpu_addr[31:28] == 4'h9);

    // RAM signals
    assign ram_addr  = cpu_addr;
    assign ram_wdata = cpu_wdata;
    assign ram_we    = cpu_we && sel_ram;

    // Framebuffer signals
    assign fb_addr   = cpu_addr;
    assign fb_wdata  = cpu_wdata;
    assign fb_we     = cpu_we && sel_fb;

    // IO signals
    assign io_addr   = cpu_addr;

    // CPU Read multiplexer
    always_comb begin
        if (sel_fb) begin
            cpu_rdata = fb_rdata;
        end else if (sel_io) begin
            cpu_rdata = io_rdata;
        end else begin
            cpu_rdata = ram_rdata;
        end
    end

endmodule
