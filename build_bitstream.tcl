# ============================================================================
# Vivado Bitstream Generation Script for 32-Bit RISC-V Processor
# ============================================================================

set_part xc7a35tcpg236-1

read_verilog -sv [list \
    c:/Users/Sourav/GitHub/32-bits/rtl/alu.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/regfile.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/control_unit.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/riscv_core.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/ram.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/framebuffer.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/io_controller.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/bus_interconnect.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/riscv_top.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/board_top.sv \
]

read_xdc c:/Users/Sourav/GitHub/32-bits/constraints/riscv_board.xdc

# 1. Synthesis
synth_design -top board_top -part xc7a35tcpg236-1

# 2. Logic Optimization
opt_design

# 3. Placement
place_design

# 4. Routing
route_design

# 5. Bitstream File Generation
write_bitstream -force c:/Users/Sourav/GitHub/32-bits/riscv_processor.bit
puts "=== BITSTREAM GENERATED SUCCESSFULLY: riscv_processor.bit ==="
exit
