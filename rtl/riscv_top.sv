// ============================================================================
// Module: riscv_top
// Description: Complete Top-Level SoC with:
//              - 32-bit RISC-V Processor Core
//              - Bus Interconnect
//              - 16 KB RAM
//              - 64x32 Monochrome Screen Memory (Framebuffer)
//              - 4 Buttons & Hardware Timer
// ============================================================================

`timescale 1ns / 1ps

module riscv_top #(
    parameter BOOT_HEX = "sw/snake.hex"
)(
    input  logic        clk,
    input  logic        rst_n,

    // Button Inputs (4 Directions for Snake)
    input  logic        btn_up,
    input  logic        btn_down,
    input  logic        btn_left,
    input  logic        btn_right,

    // Video Output Signals (for Screen Display)
    input  logic [5:0]  video_x,
    input  logic [4:0]  video_y,
    output logic [1:0]  pixel_color,

    // Debug / Monitor Outputs
    output logic [31:0] debug_pc,
    output logic [31:0] debug_instr,
    output logic [31:0] debug_mem_addr,
    output logic [31:0] debug_mem_wdata,
    output logic        debug_mem_write
);

    // Core Instruction & Data Buses
    logic [31:0] instr_addr;
    logic [31:0] instr;
    logic [31:0] cpu_addr;
    logic [31:0] cpu_wdata;
    logic [31:0] cpu_rdata;
    logic        cpu_we;
    logic        cpu_re;

    // Subsystem Buses
    logic [31:0] ram_addr, ram_wdata, ram_rdata;
    logic        ram_we;
    logic [31:0] fb_addr, fb_wdata, fb_rdata;
    logic        fb_we;
    logic [31:0] io_addr, io_rdata;

    // 1. Processor Core
    riscv_core core_inst (
        .clk(clk),
        .rst_n(rst_n),
        .instr_addr(instr_addr),
        .instr(instr),
        .mem_addr(cpu_addr),
        .mem_wdata(cpu_wdata),
        .mem_write(cpu_we),
        .mem_read(cpu_re),
        .mem_rdata(cpu_rdata)
    );

    // 2. Bus Interconnect (Traffic Cop)
    bus_interconnect bus_inst (
        .cpu_addr(cpu_addr),
        .cpu_wdata(cpu_wdata),
        .cpu_we(cpu_we),
        .cpu_re(cpu_re),
        .cpu_rdata(cpu_rdata),
        .ram_addr(ram_addr),
        .ram_wdata(ram_wdata),
        .ram_we(ram_we),
        .ram_rdata(ram_rdata),
        .fb_addr(fb_addr),
        .fb_wdata(fb_wdata),
        .fb_we(fb_we),
        .fb_rdata(fb_rdata),
        .io_addr(io_addr),
        .io_rdata(io_rdata)
    );

    // 3. Main Memory (RAM)
    ram #(
        .INIT_FILE(BOOT_HEX)
    ) memory_inst (
        .clk(clk),
        .instr_addr(instr_addr),
        .instr(instr),
        .data_addr(ram_addr),
        .data_wdata(ram_wdata),
        .data_we(ram_we),
        .data_rdata(ram_rdata)
    );

    // 4. Screen Framebuffer (64x32 Monochrome Pixels)
    framebuffer fb_inst (
        .clk(clk),
        .addr(fb_addr),
        .wdata(fb_wdata),
        .we(fb_we),
        .rdata(fb_rdata),
        .video_x(video_x),
        .video_y(video_y),
        .pixel_color(pixel_color)
    );

    // 5. IO Controller (Buttons & Timer)
    io_controller io_inst (
        .clk(clk),
        .rst_n(rst_n),
        .btn_up(btn_up),
        .btn_down(btn_down),
        .btn_left(btn_left),
        .btn_right(btn_right),
        .addr(io_addr),
        .rdata(io_rdata)
    );

    // Assign Debug signals
    assign debug_pc        = instr_addr;
    assign debug_instr     = instr;
    assign debug_mem_addr  = cpu_addr;
    assign debug_mem_wdata = cpu_wdata;
    assign debug_mem_write = cpu_we;

endmodule
