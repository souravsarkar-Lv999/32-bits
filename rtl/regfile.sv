// ============================================================================
// Module: regfile (Register File)
// Description: 32 storage shelves (x0 to x31), each holding a 32-bit number.
//              - Can read two numbers at the same time (rs1_data, rs2_data).
//              - Can write one number on clock tick when wr_en is 1.
//              - Shelf x0 is ALWAYS hardwired to zero (RISC-V rule).
// ============================================================================

`timescale 1ns / 1ps

module regfile (
    input  logic        clk,        // Heartbeat clock tick
    input  logic        rst_n,      // Reset button (0 = reset, 1 = normal)
    
    // Read Port 1
    input  logic [4:0]  rs1_addr,   // Shelf number 0 to 31
    output logic [31:0] rs1_data,   // Value on shelf rs1
    
    // Read Port 2
    input  logic [4:0]  rs2_addr,   // Shelf number 0 to 31
    output logic [31:0] rs2_data,   // Value on shelf rs2
    
    // Write Port
    input  logic [4:0]  rd_addr,    // Which shelf to write to (0 to 31)
    input  logic [31:0] rd_data,    // The value to put on the shelf
    input  logic        wr_en       // 1 = write now, 0 = do not change
);

    // 32 shelves, each 32-bit wide
    logic [31:0] registers [31:0];

    // Writing: On each clock tick, update register if enabled and not x0
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int i = 0; i < 32; i++) begin
                registers[i] <= 32'd0;
            end
        end else if (wr_en && (rd_addr != 5'd0)) begin
            registers[rd_addr] <= rd_data;
        end
    end

    // Reading: Shelf 0 is always 0. Other shelves return their stored value.
    assign rs1_data = (rs1_addr == 5'd0) ? 32'd0 : registers[rs1_addr];
    assign rs2_data = (rs2_addr == 5'd0) ? 32'd0 : registers[rs2_addr];

endmodule
