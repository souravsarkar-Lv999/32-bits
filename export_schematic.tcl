# Elaborate RTL design and export schematic to PDF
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
]
synth_design -top riscv_top -rtl
write_schematic -format pdf -force "$root_dir/schematic.pdf"
puts "=== Schematic PDF Generated Successfully: $root_dir/schematic.pdf ==="
exit
