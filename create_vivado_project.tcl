# Create Vivado Project for 32-bit RISC-V Processor
set proj_name "riscv_32bit"
set proj_dir "c:/Users/Sourav/GitHub/32-bits/vivado_project"
create_project -force $proj_name $proj_dir -part xc7a35tcpg236-1

# Add RTL design sources
add_files -fileset sources_1 [list \
    c:/Users/Sourav/GitHub/32-bits/rtl/alu.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/regfile.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/control_unit.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/riscv_core.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/ram.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/framebuffer.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/io_controller.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/bus_interconnect.sv \
    c:/Users/Sourav/GitHub/32-bits/rtl/riscv_top.sv \
]

# Set Top-level module and enable full automatic hierarchy parsing
set_property top riscv_top [current_fileset]
set_property source_mgmt_mode All [current_project]

# Add Simulation sources
add_files -fileset sim_1 [list \
    c:/Users/Sourav/GitHub/32-bits/sim/live_cosim_tb.sv \
]

set_property top live_cosim_tb [get_filesets sim_1]

# Update Compile Order and Hierarchy
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "=== Vivado Project Created Successfully at: $proj_dir/$proj_name.xpr ==="
exit
