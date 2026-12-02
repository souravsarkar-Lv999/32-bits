# Elaborate RTL design and export schematic to PDF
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
]
synth_design -top riscv_top -rtl
write_schematic -format pdf -force c:/Users/Sourav/GitHub/32-bits/processor_circuit.pdf
puts "=== Schematic PDF Generated Successfully: processor_circuit.pdf ==="
exit
