# Create Vivado Project for 32-bit RISC-V Processor
set root_dir [file normalize [file dirname [info script]]]
cd $root_dir

set proj_name "riscv_32bit"
set proj_dir "$root_dir/vivado_project"
create_project -force $proj_name $proj_dir -part xc7a35tcpg236-1

# Add RTL design sources
add_files -fileset sources_1 [list \
    "$root_dir/rtl/alu.sv" \
    "$root_dir/rtl/regfile.sv" \
    "$root_dir/rtl/control_unit.sv" \
    "$root_dir/rtl/riscv_core.sv" \
    "$root_dir/rtl/ram.sv" \
    "$root_dir/rtl/framebuffer.sv" \
    "$root_dir/rtl/io_controller.sv" \
    "$root_dir/rtl/bus_interconnect.sv" \
    "$root_dir/rtl/riscv_top.sv" \
]

# Set Top-level module and enable full automatic hierarchy parsing
set_property top riscv_top [current_fileset]
set_property source_mgmt_mode All [current_project]

# Add Simulation sources
add_files -fileset sim_1 [list \
    "$root_dir/sim/live_cosim_tb.sv" \
]

set_property top live_cosim_tb [get_filesets sim_1]

# Update Compile Order and Hierarchy
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "=== Vivado Project Created Successfully at: $proj_dir/$proj_name.xpr ==="
exit
