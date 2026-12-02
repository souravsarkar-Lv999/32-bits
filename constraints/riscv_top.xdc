## Clock signal (100 MHz master clock on Artix-7)
set_property PACKAGE_PIN W5 [get_ports clk]							
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Reset Button (Center button, Active Low in RTL so pulled up with inverter or mapped)
set_property PACKAGE_PIN U18 [get_ports rst_n]						
set_property IOSTANDARD LVCMOS33 [get_ports rst_n]

## Directional Pushbuttons (W, S, A, D)
# Up Button
set_property PACKAGE_PIN T18 [get_ports btn_up]						
set_property IOSTANDARD LVCMOS33 [get_ports btn_up]
# Down Button
set_property PACKAGE_PIN U17 [get_ports btn_down]						
set_property IOSTANDARD LVCMOS33 [get_ports btn_down]
# Left Button
set_property PACKAGE_PIN W19 [get_ports btn_left]						
set_property IOSTANDARD LVCMOS33 [get_ports btn_left]
# Right Button
set_property PACKAGE_PIN T17 [get_ports btn_right]						
set_property IOSTANDARD LVCMOS33 [get_ports btn_right]

## Video Outputs (Internal video coordinates and color)
set_property IOSTANDARD LVCMOS33 [get_ports pixel_color]
set_property PACKAGE_PIN G19 [get_ports pixel_color]

set_property IOSTANDARD LVCMOS33 [get_ports {video_x[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports {video_y[*]}]
set_property PACKAGE_PIN H19 [get_ports {video_x[0]}]
set_property PACKAGE_PIN J19 [get_ports {video_x[1]}]
set_property PACKAGE_PIN N19 [get_ports {video_x[2]}]
set_property PACKAGE_PIN N18 [get_ports {video_x[3]}]
set_property PACKAGE_PIN L18 [get_ports {video_x[4]}]
set_property PACKAGE_PIN K18 [get_ports {video_x[5]}]

set_property PACKAGE_PIN J18 [get_ports {video_y[0]}]
set_property PACKAGE_PIN J17 [get_ports {video_y[1]}]
set_property PACKAGE_PIN H17 [get_ports {video_y[2]}]
set_property PACKAGE_PIN G17 [get_ports {video_y[3]}]
set_property PACKAGE_PIN D17 [get_ports {video_y[4]}]

## Debug Monitor Signals (set to unconstrained / virtual for clean routing)
set_property IOSTANDARD LVCMOS33 [get_ports {debug_pc[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports {debug_instr[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports {debug_mem_addr[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports {debug_mem_wdata[*]}]
set_property IOSTANDARD LVCMOS33 [get_ports debug_mem_write]
