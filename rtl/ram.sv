// ============================================================================
// Module: ram (Memory Unit)
// Description: Dual-port RAM holding both Instructions (program) and Data.
//              - Size: 4096 words (16 Kilobytes).
//              - Port 1: Instruction fetch for PC.
//              - Port 2: Data load / store for variables and memory.
// ============================================================================

`timescale 1ns / 1ps

module ram #(
    parameter MEM_WORDS = 4096,               // 16 KB total
    parameter INIT_FILE = "sw/snake.hex"      // Modular boot software hex
)(
    input  logic        clk,

    // Instruction Port
    input  logic [31:0] instr_addr,
    output logic [31:0] instr,

    // Data Port
    input  logic [31:0] data_addr,
    input  logic [31:0] data_wdata,
    input  logic        data_we,
    output logic [31:0] data_rdata
);

    // 16KB of memory
    logic [31:0] mem [0:MEM_WORDS-1];

    // Load compiled program on startup
    initial begin
        for (int i = 0; i < MEM_WORDS; i++) begin
            mem[i] = 32'd0;
        end
        if (INIT_FILE != "") begin
            $readmemh(INIT_FILE, mem);
        end
    end

    // Word-aligned addresses (divide by 4)
    wire [11:0] instr_word_addr = instr_addr[13:2];
    wire [11:0] data_word_addr  = data_addr[13:2];

    // Read instructions (combinational for instant fetch)
    assign instr = (instr_word_addr < MEM_WORDS) ? mem[instr_word_addr] : 32'd0;

    // Read and Write data
    always_ff @(posedge clk) begin
        if (data_we && (data_word_addr < MEM_WORDS)) begin
            mem[data_word_addr] <= data_wdata;
        end
    end

    assign data_rdata = (data_word_addr < MEM_WORDS) ? mem[data_word_addr] : 32'd0;

endmodule
