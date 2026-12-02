## 100 MHz Master Oscillator Clock
set_property PACKAGE_PIN W5 [get_ports clk]							
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Pushbuttons
# Center Button (Reset)
set_property PACKAGE_PIN U18 [get_ports btnC]						
set_property IOSTANDARD LVCMOS33 [get_ports btnC]
# Up Button (W)
set_property PACKAGE_PIN T18 [get_ports btnU]						
set_property IOSTANDARD LVCMOS33 [get_ports btnU]
# Down Button (S)
set_property PACKAGE_PIN U17 [get_ports btnD]						
set_property IOSTANDARD LVCMOS33 [get_ports btnD]
# Left Button (A)
set_property PACKAGE_PIN W19 [get_ports btnL]						
set_property IOSTANDARD LVCMOS33 [get_ports btnL]
# Right Button (D)
set_property PACKAGE_PIN T17 [get_ports btnR]						
set_property IOSTANDARD LVCMOS33 [get_ports btnR]

## VGA Connector Pins
# Red channel (4-bit DAC)
set_property PACKAGE_PIN G19 [get_ports {vgaRed[0]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRed[0]}]
set_property PACKAGE_PIN H19 [get_ports {vgaRed[1]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRed[1]}]
set_property PACKAGE_PIN J19 [get_ports {vgaRed[2]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRed[2]}]
set_property PACKAGE_PIN N19 [get_ports {vgaRed[3]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRed[3]}]

# Green channel (4-bit DAC)
set_property PACKAGE_PIN J17 [get_ports {vgaGreen[0]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaGreen[0]}]
set_property PACKAGE_PIN H17 [get_ports {vgaGreen[1]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaGreen[1]}]
set_property PACKAGE_PIN G17 [get_ports {vgaGreen[2]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaGreen[2]}]
set_property PACKAGE_PIN D17 [get_ports {vgaGreen[3]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaGreen[3]}]

# Blue channel (4-bit DAC)
set_property PACKAGE_PIN N18 [get_ports {vgaBlue[0]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaBlue[0]}]
set_property PACKAGE_PIN L18 [get_ports {vgaBlue[1]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaBlue[1]}]
set_property PACKAGE_PIN K18 [get_ports {vgaBlue[2]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaBlue[2]}]
set_property PACKAGE_PIN J18 [get_ports {vgaBlue[3]}]				
set_property IOSTANDARD LVCMOS33 [get_ports {vgaBlue[3]}]

# Sync signals
set_property PACKAGE_PIN P19 [get_ports Hsync]						
set_property IOSTANDARD LVCMOS33 [get_ports Hsync]
set_property PACKAGE_PIN R19 [get_ports Vsync]						
set_property IOSTANDARD LVCMOS33 [get_ports Vsync]

## Configuration options for Flash Boot
set_property CONFIG_VOLTAGE 3.3 [current_design]
set_property CFGBVS VCCO [current_design]
