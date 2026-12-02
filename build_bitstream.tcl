# ============================================================================
# Vivado Bitstream Generation Script for 32-Bit RISC-V Processor
# ============================================================================

set root_dir [file normalize [file dirname [info script]]]
cd $root_dir

set_part xc7a35tcpg236-1

read_verilog -sv [list \
    "$root_dir/rtl/alu.sv" \
    "$root_dir/rtl/regfile.sv" \
    "$root_dir/rtl/control_unit.sv" \
    "$root_dir/rtl/riscv_core.sv" \
    "$root_dir/rtl/ram.sv" \
    "$root_dir/rtl/framebuffer.sv" \
    "$root_dir/rtl/io_controller.sv" \
    "$root_dir/rtl/bus_interconnect.sv" \
    "$root_dir/rtl/riscv_top.sv" \
    "$root_dir/rtl/board_top.sv" \
]

read_xdc "$root_dir/constraints/riscv_board.xdc"

# 1. Synthesis
synth_design -top board_top -part xc7a35tcpg236-1

# 2. Logic Optimization
opt_design

# 3. Placement
place_design

# 4. Routing
route_design

# 5. Bitstream File Generation
write_bitstream -force "$root_dir/riscv_processor.bit"
puts "=== BITSTREAM GENERATED SUCCESSFULLY: $root_dir/riscv_processor.bit ==="
exit
