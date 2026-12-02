import os
import uuid

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

def uid():
    return str(uuid.uuid4())

# ==============================================================================
# 1. GENERATE KICAD 10 SCHEMATIC
# ==============================================================================
def create_schematic():
    sch_content = f"""(kicad_sch
	(version 20231120)
	(generator "eeschema")
	(generator_version "10.0")
	(uuid "{uid()}")
	(paper "A4")
	(title_block
		(title "32-Bit RISC-V Retro Handheld Console")
		(date "2026-11-17")
		(rev "v2.0")
		(company "Retro Hardware Systems")
		(comment 1 "Handheld System for Artix-7 FPGA Core")
		(comment 2 "Integrated 2.8\\" IPS Screen, 4-Direction D-Pad & USB-C Power")
	)
	(lib_symbols
	)
	(wire
		(pts
			(xy 30 40)
			(xy 50 40)
		)
		(stroke (width 0) (type default))
		(uuid "{uid()}")
	)
	(text "POWER SUPPLY (5V to 3.3V LDO)"
		(at 30 35 0)
		(effects
			(font (size 2 2) (bold yes))
			(justify left)
		)
		(uuid "{uid()}")
	)
	(text "USB-C 5V IN --> [SW_PWR] --> [AMS1117-3.3V] --> +3.3V System Bus"
		(at 30 45 0)
		(effects
			(font (size 1.5 1.5))
			(justify left)
		)
		(uuid "{uid()}")
	)
	(text "D-PAD CONTROLS (Active High with 10k Pull-down Resistors)"
		(at 30 65 0)
		(effects
			(font (size 2 2) (bold yes))
			(justify left)
		)
		(uuid "{uid()}")
	)
	(text "SW1: UP    (FPGA Pin T18)    SW2: DOWN  (FPGA Pin U17)\\nSW3: LEFT  (FPGA Pin W19)    SW4: RIGHT (FPGA Pin T17)\\nSW5: RESET (FPGA Pin U18)"
		(at 30 75 0)
		(effects
			(font (size 1.5 1.5))
			(justify left)
		)
		(uuid "{uid()}")
	)
	(text "BUILT-IN 2.8\\" IPS COLOR DISPLAY (ST7789 / ILI9341 320x240)"
		(at 30 95 0)
		(effects
			(font (size 2 2) (bold yes))
			(justify left)
		)
		(uuid "{uid()}")
	)
	(text "Pin 1: GND            Pin 2: VCC (3.3V)\\nPin 3: SCL / SCK      Pin 4: SDA / MOSI\\nPin 5: RES / RESET    Pin 6: DC / Data-Command\\nPin 7: CS / Chip Sel  Pin 8: BLK (Backlight 3.3V)"
		(at 30 107 0)
		(effects
			(font (size 1.5 1.5))
			(justify left)
		)
		(uuid "{uid()}")
	)
	(text "ARTIX-7 FPGA CORE MODULE CARRIER (Dual 2x16 2.54mm Headers J1 & J2)"
		(at 30 130 0)
		(effects
			(font (size 2 2) (bold yes))
			(justify left)
		)
		(uuid "{uid()}")
	)
	(text "Compatible with QMTECH Artix-7 XC7A35T Core Board or standard FPGA module.\\nCarries master 100MHz clock, 3.3V IO lines to buttons, and high-speed display bus."
		(at 30 140 0)
		(effects
			(font (size 1.5 1.5))
			(justify left)
		)
		(uuid "{uid()}")
	)
	(sheet_instances
		(path "/"
			(page "1")
		)
	)
)
"""
    sch_out = os.path.join(BASE_DIR, "riscv_retro_console.kicad_sch")
    with open(sch_out, "w", encoding="utf-8") as f:
        f.write(sch_content)
    print(f"Created {sch_out}")

# ==============================================================================
# 2. GENERATE KICAD 10 PCB LAYOUT WITH 3D MODELS
# ==============================================================================
def create_pcb():
    W = 120.0
    H = 75.0
    
    pcb_lines = [
        '(kicad_pcb',
        '\t(version 20240108)',
        '\t(generator "pcbnew")',
        '\t(generator_version "10.0")',
        f'\t(general\n\t\t(thickness 1.6)\n\t\t(legacy_teardrops no)\n\t)',
        '\t(paper "A4")',
        '\t(layers',
        '\t\t(0 "F.Cu" signal)',
        '\t\t(31 "B.Cu" signal)',
        '\t\t(36 "B.SilkS" user)',
        '\t\t(37 "F.SilkS" user)',
        '\t\t(38 "B.Mask" user)',
        '\t\t(39 "F.Mask" user)',
        '\t\t(44 "Edge.Cuts" user)',
        '\t)',
        '\t(setup',
        '\t\t(pad_to_mask_clearance 0.05)',
        '\t\t(pcbplotparams',
        '\t\t\t(layerselection 0x00010fc_ffffffff)',
        '\t\t\t(plotframeref no)',
        '\t\t\t(viasonmask no)',
        '\t\t\t(mode 1)',
        '\t\t\t(usegerberextensions yes)',
        '\t\t\t(usegerberattributes yes)',
        '\t\t\t(usegerberadvancedattributes yes)',
        '\t\t\t(creategerberjobfile yes)',
        '\t\t\t(dashed_line_dash_ratio 12.000000)',
        '\t\t\t(dashed_line_gap_ratio 3.000000)',
        '\t\t\t(svguseinch no)',
        '\t\t\t(svgprecision 6)',
        '\t\t\t(excludeedgelayer yes)',
        '\t\t\t(plot_black_and_white yes)',
        '\t\t)',
        '\t)',
        '\t(net 0 "")',
        '\t(net 1 "GND")',
        '\t(net 2 "+3V3")',
        '\t(net 3 "+5V")',
        '\t(net 4 "BTN_UP")',
        '\t(net 5 "BTN_DOWN")',
        '\t(net 6 "BTN_LEFT")',
        '\t(net 7 "BTN_RIGHT")',
        '\t(net 8 "BTN_RESET")',
        '\t(net 9 "DISP_SCL")',
        '\t(net 10 "DISP_SDA")',
        '\t(net 11 "DISP_RES")',
        '\t(net 12 "DISP_DC")',
        '\t(net 13 "DISP_CS")',
    ]

    # --- Edge.Cuts (Board Outline 120 x 75 mm with rounded corners) ---
    r = 4.0
    edges = [
        ((r, 0), (W-r, 0)),
        ((W-r, 0), (W, r)),
        ((W, r), (W, H-r)),
        ((W, H-r), (W-r, H)),
        ((W-r, H), (r, H)),
        ((r, H), (0, H-r)),
        ((0, H-r), (0, r)),
        ((0, r), (r, 0)),
    ]
    for p1, p2 in edges:
        pcb_lines.append(f'\t(gr_line (start {p1[0]} {p1[1]}) (end {p2[0]} {p2[1]}) (stroke (width 0.15) (type default)) (layer "Edge.Cuts") (uuid "{uid()}"))')

    # --- Silkscreen Text & Titles ---
    pcb_lines.append(f'\t(gr_text "RISC-V 32-BIT RETRO CONSOLE" (at {W/2} 5) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 2.2 2.2) (thickness 0.35))))')
    pcb_lines.append(f'\t(gr_text "ARTIX-7 FPGA HARDWARE CORE" (at {W/2} 8.5) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.2 1.2) (thickness 0.2))))')
    pcb_lines.append(f'\t(gr_text "D-PAD" (at 22 28) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.5 1.5) (thickness 0.25))))')
    pcb_lines.append(f'\t(gr_text "UP" (at 22 31) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.2 1.2) (thickness 0.2))))')
    pcb_lines.append(f'\t(gr_text "DOWN" (at 22 63) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.2 1.2) (thickness 0.2))))')
    pcb_lines.append(f'\t(gr_text "LEFT" (at 7 46.5) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.2 1.2) (thickness 0.2))))')
    pcb_lines.append(f'\t(gr_text "RIGHT" (at 37 46.5) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.2 1.2) (thickness 0.2))))')
    pcb_lines.append(f'\t(gr_text "RESET" (at 102 38) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.3 1.3) (thickness 0.25))))')
    pcb_lines.append(f'\t(gr_text "PAUSE" (at 102 54) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.3 1.3) (thickness 0.25))))')
    pcb_lines.append(f'\t(gr_text "POWER" (at 15 13) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.1 1.1) (thickness 0.18))))')
    pcb_lines.append(f'\t(gr_text "USB-C 5V" (at 30 13) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.1 1.1) (thickness 0.18))))')
    pcb_lines.append(f'\t(gr_text "2.8\\" IPS LCD (320x240)" (at 60 62) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1.4 1.4) (thickness 0.22))))')

    # --- 4x M3 Mounting Holes ---
    mount_holes = [(5, 5), (W-5, 5), (5, H-5), (W-5, H-5)]
    for mx, my in mount_holes:
        pcb_lines.append(f'''\t(footprint "MountingHole:MountingHole_3.2mm_M3" (layer "F.Cu") (uuid "{uid()}")
\t\t(at {mx} {my})
\t\t(pad "" np_thru_hole circle (at 0 0) (size 3.2 3.2) (drill 3.2) (layers "*.Cu" "*.Mask"))
\t)''')

    # Helper: Tactile button with 3D model
    def add_tact_switch(ref, label, cx, cy, net_id, net_name):
        return f'''\t(footprint "Button_Switch_THT:SW_PUSH_6mm" (layer "F.Cu") (uuid "{uid()}")
\t\t(at {cx} {cy})
\t\t(property "Reference" "{ref}" (at 0 -4.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(property "Value" "{label}" (at 0 4.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(fp_rect (start -3 -3) (end 3 3) (stroke (width 0.15) (type default)) (layer "F.SilkS"))
\t\t(fp_circle (center 0 0) (end 1.5 0) (stroke (width 0.15) (type default)) (layer "F.SilkS"))
\t\t(pad "1" thru_hole roundrect (at -3.25 -2.25) (size 1.6 1.4) (drill 1.0) (layers "*.Cu" "*.Mask") (roundrect_rratio 0.25) (net {net_id} "{net_name}"))
\t\t(pad "2" thru_hole roundrect (at 3.25 -2.25) (size 1.6 1.4) (drill 1.0) (layers "*.Cu" "*.Mask") (roundrect_rratio 0.25) (net 2 "+3V3"))
\t\t(pad "3" thru_hole roundrect (at -3.25 2.25) (size 1.6 1.4) (drill 1.0) (layers "*.Cu" "*.Mask") (roundrect_rratio 0.25) (net {net_id} "{net_name}"))
\t\t(pad "4" thru_hole roundrect (at 3.25 2.25) (size 1.6 1.4) (drill 1.0) (layers "*.Cu" "*.Mask") (roundrect_rratio 0.25) (net 2 "+3V3"))
\t\t(model "${{KICAD10_3DMODEL_DIR}}/Button_Switch_THT.3dshapes/SW_PUSH_6mm.step"
\t\t\t(offset (xyz 0 0 0))
\t\t\t(scale (xyz 1 1 1))
\t\t\t(rotate (xyz 0 0 0))
\t\t)
\t)'''

    # Place D-pad buttons
    pcb_lines.append(add_tact_switch("SW1", "UP", 22, 37, 4, "BTN_UP"))
    pcb_lines.append(add_tact_switch("SW2", "DOWN", 22, 57, 5, "BTN_DOWN"))
    pcb_lines.append(add_tact_switch("SW3", "LEFT", 12, 47, 6, "BTN_LEFT"))
    pcb_lines.append(add_tact_switch("SW4", "RIGHT", 32, 47, 7, "BTN_RIGHT"))
    pcb_lines.append(add_tact_switch("SW5", "RESET", 102, 44, 8, "BTN_RESET"))
    pcb_lines.append(add_tact_switch("SW6", "PAUSE", 102, 60, 1, "GND"))

    # Built-in 8-Pin Display Header with 3D model
    disp_pins = [
        (1, "GND", 1),
        (2, "+3V3", 2),
        (3, "DISP_SCL", 9),
        (4, "DISP_SDA", 10),
        (5, "DISP_RES", 11),
        (6, "DISP_DC", 12),
        (7, "DISP_CS", 13),
        (8, "+3V3", 2),
    ]
    pcb_lines.append(f'''\t(footprint "Connector_PinHeader_2.54mm:PinHeader_1x08_P2.54mm_Vertical" (layer "F.Cu") (uuid "{uid()}")
\t\t(at 60 14)
\t\t(property "Reference" "J_DISP" (at 0 -2.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(property "Value" "2.8_LCD_SPI" (at 0 2.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(fp_rect (start -10.16 -1.27) (end 10.16 1.27) (stroke (width 0.15) (type default)) (layer "F.SilkS"))''')
    for idx, (pnum, pname, pnet) in enumerate(disp_pins):
        px = -8.89 + idx * 2.54
        pad_shape = "rect" if pnum == 1 else "circle"
        pcb_lines.append(f'\t\t(pad "{pnum}" thru_hole {pad_shape} (at {px} 0) (size 1.7 1.7) (drill 1.0) (layers "*.Cu" "*.Mask") (net {pnet} "{pname}"))')
    pcb_lines.append(f'''\t\t(model "${{KICAD10_3DMODEL_DIR}}/Connector_PinHeader_2.54mm.3dshapes/PinHeader_1x08_P2.54mm_Vertical.step"
\t\t\t(offset (xyz 0 0 0))
\t\t\t(scale (xyz 1 1 1))
\t\t\t(rotate (xyz 0 0 0))
\t\t)
\t)''')

    # Color Display Module 3D Body (Centered at X=60, Y=37)
    pcb_lines.append(f'''\t(footprint "Display:EA_eDIP240-XXX" (layer "F.Cu") (uuid "{uid()}")
\t\t(at 60 37)
\t\t(property "Reference" "DISP1" (at 0 -20 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(property "Value" "2.8_IPS_TFT" (at 0 20 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(fp_rect (start -27 -18) (end 27 18) (stroke (width 0.2) (type default)) (layer "F.SilkS"))
\t\t(model "${{KICAD10_3DMODEL_DIR}}/Display.3dshapes/EA_eDIP240-XXX.step"
\t\t\t(offset (xyz 0 0 2.0))
\t\t\t(scale (xyz 0.6 0.65 0.6))
\t\t\t(rotate (xyz 0 0 0))
\t\t)
\t)''')

    # USB-C Connector with 3D model
    pcb_lines.append(f'''\t(footprint "Connector_USB:USB_C_Receptacle_GCT_USB4105-xx-A_16P_TopMnt_Horizontal" (layer "F.Cu") (uuid "{uid()}")
\t\t(at 30 7)
\t\t(property "Reference" "J_PWR" (at 0 -3.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(property "Value" "USB-C_5V" (at 0 3.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(fp_rect (start -4.5 -3.5) (end 4.5 3.5) (stroke (width 0.15) (type default)) (layer "F.SilkS"))
\t\t(pad "A1" smd rect (at -3.2 -2.8) (size 0.6 1.2) (layers "F.Cu" "F.Paste" "F.Mask") (net 1 "GND"))
\t\t(pad "A4" smd rect (at -2.4 -2.8) (size 0.6 1.2) (layers "F.Cu" "F.Paste" "F.Mask") (net 3 "+5V"))
\t\t(pad "B4" smd rect (at 2.4 -2.8) (size 0.6 1.2) (layers "F.Cu" "F.Paste" "F.Mask") (net 3 "+5V"))
\t\t(pad "B1" smd rect (at 3.2 -2.8) (size 0.6 1.2) (layers "F.Cu" "F.Paste" "F.Mask") (net 1 "GND"))
\t\t(pad "SH" thru_hole oval (at -4.3 0) (size 1.2 2.0) (drill 0.8 1.6) (layers "*.Cu" "*.Mask") (net 1 "GND"))
\t\t(pad "SH" thru_hole oval (at 4.3 0) (size 1.2 2.0) (drill 0.8 1.6) (layers "*.Cu" "*.Mask") (net 1 "GND"))
\t\t(model "${{KICAD10_3DMODEL_DIR}}/Connector_USB.3dshapes/USB_C_Receptacle_GCT_USB4105-xx-A_16P_TopMnt_Horizontal.step"
\t\t\t(offset (xyz 0 0 0))
\t\t\t(scale (xyz 1 1 1))
\t\t\t(rotate (xyz 0 0 0))
\t\t)
\t)''')

    # Slide Switch with 3D model
    pcb_lines.append(f'''\t(footprint "Button_Switch_THT:SW_Slide_1P2T_SS12D00" (layer "F.Cu") (uuid "{uid()}")
\t\t(at 15 7)
\t\t(property "Reference" "SW_PWR" (at 0 -2.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(property "Value" "POWER" (at 0 2.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(fp_rect (start -4.5 -2.2) (end 4.5 2.2) (stroke (width 0.15) (type default)) (layer "F.SilkS"))
\t\t(pad "1" thru_hole circle (at -2.5 0) (size 1.6 1.6) (drill 0.9) (layers "*.Cu" "*.Mask") (net 3 "+5V"))
\t\t(pad "2" thru_hole circle (at 0 0) (size 1.6 1.6) (drill 0.9) (layers "*.Cu" "*.Mask") (net 3 "+5V"))
\t\t(pad "3" thru_hole circle (at 2.5 0) (size 1.6 1.6) (drill 0.9) (layers "*.Cu" "*.Mask"))
\t\t(model "${{KICAD10_3DMODEL_DIR}}/Button_Switch_THT.3dshapes/SW_DIP_SPSTx01_Slide_9.78x4.72mm_W7.62mm_P2.54mm.step"
\t\t\t(offset (xyz 0 0 0))
\t\t\t(scale (xyz 0.8 0.8 0.8))
\t\t\t(rotate (xyz 0 0 0))
\t\t)
\t)''')

    # SOT-223 Voltage Regulator with 3D model
    pcb_lines.append(f'''\t(footprint "Package_TO_SOT_SMD:SOT-223-3_TabPin2" (layer "F.Cu") (uuid "{uid()}")
\t\t(at 42 7)
\t\t(property "Reference" "U1" (at 0 -3.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(property "Value" "AMS1117-3.3" (at 0 3.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(pad "1" smd rect (at -2.3 3.1) (size 1.0 1.5) (layers "F.Cu" "F.Paste" "F.Mask") (net 1 "GND"))
\t\t(pad "2" smd rect (at 0 3.1) (size 1.0 1.5) (layers "F.Cu" "F.Paste" "F.Mask") (net 2 "+3V3"))
\t\t(pad "3" smd rect (at 2.3 3.1) (size 1.0 1.5) (layers "F.Cu" "F.Paste" "F.Mask") (net 3 "+5V"))
\t\t(pad "2" smd rect (at 0 -3.1) (size 3.3 1.5) (layers "F.Cu" "F.Paste" "F.Mask") (net 2 "+3V3"))
\t\t(model "${{KICAD10_3DMODEL_DIR}}/Package_TO_SOT_SMD.3dshapes/SOT-223.step"
\t\t\t(offset (xyz 0 0 0))
\t\t\t(scale (xyz 1 1 1))
\t\t\t(rotate (xyz 0 0 0))
\t\t)
\t)''')

    # Decoupling Capacitors (0805)
    def add_smd_cap(ref, val, cx, cy, n1, n2, net_name):
        return f'''\t(footprint "Capacitor_SMD:C_0805_2012Metric" (layer "F.Cu") (uuid "{uid()}")
\t\t(at {cx} {cy})
\t\t(property "Reference" "{ref}" (at 0 -1.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 0.8 0.8) (thickness 0.12))))
\t\t(property "Value" "{val}" (at 0 1.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 0.8 0.8) (thickness 0.12))))
\t\t(pad "1" smd roundrect (at -0.95 0) (size 1.0 1.3) (layers "F.Cu" "F.Paste" "F.Mask") (roundrect_rratio 0.25) (net {n1} "GND"))
\t\t(pad "2" smd roundrect (at 0.95 0) (size 1.0 1.3) (layers "F.Cu" "F.Paste" "F.Mask") (roundrect_rratio 0.25) (net {n2} "{net_name}"))
\t\t(model "${{KICAD10_3DMODEL_DIR}}/Capacitor_SMD.3dshapes/C_0805_2012Metric.step"
\t\t\t(offset (xyz 0 0 0))
\t\t\t(scale (xyz 1 1 1))
\t\t\t(rotate (xyz 0 0 0))
\t\t)
\t)'''

    pcb_lines.append(add_smd_cap("C1", "10uF", 36, 7, 1, 3, "+5V"))
    pcb_lines.append(add_smd_cap("C2", "10uF", 48, 7, 1, 2, "+3V3"))

    # Power Indicator LED (0805 Green)
    pcb_lines.append(f'''\t(footprint "LED_SMD:LED_0805_2012Metric" (layer "F.Cu") (uuid "{uid()}")
\t\t(at 52 7)
\t\t(property "Reference" "LED1" (at 0 -1.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 0.8 0.8) (thickness 0.12))))
\t\t(property "Value" "PWR_ON" (at 0 1.5 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 0.8 0.8) (thickness 0.12))))
\t\t(pad "1" smd roundrect (at -1.05 0) (size 1.2 1.4) (layers "F.Cu" "F.Paste" "F.Mask") (roundrect_rratio 0.25) (net 1 "GND"))
\t\t(pad "2" smd roundrect (at 1.05 0) (size 1.2 1.4) (layers "F.Cu" "F.Paste" "F.Mask") (roundrect_rratio 0.25) (net 2 "+3V3"))
\t\t(model "${{KICAD10_3DMODEL_DIR}}/LED_SMD.3dshapes/LED_0805_2012Metric.step"
\t\t\t(offset (xyz 0 0 0))
\t\t\t(scale (xyz 1 1 1))
\t\t\t(rotate (xyz 0 0 0))
\t\t)
\t)''')

    # Dual 2x16 FPGA Socket Headers with 3D model
    def add_module_header(ref, cx, cy):
        pads_txt = []
        for r in range(16):
            py = -19.05 + r * 2.54
            p1 = 2 * r + 1
            p2 = 2 * r + 2
            net1 = 1 if p1 % 4 == 1 else 2
            net2 = 1 if p2 % 4 == 0 else 2
            pads_txt.append(f'\t\t(pad "{p1}" thru_hole circle (at -1.27 {py}) (size 1.7 1.7) (drill 1.0) (layers "*.Cu" "*.Mask") (net {net1} "GND"))')
            pads_txt.append(f'\t\t(pad "{p2}" thru_hole circle (at 1.27 {py}) (size 1.7 1.7) (drill 1.0) (layers "*.Cu" "*.Mask") (net {net2} "+3V3"))')
        pads_joined = "\n".join(pads_txt)
        return f'''\t(footprint "Connector_PinHeader_2.54mm:PinHeader_2x16_P2.54mm_Vertical" (layer "F.Cu") (uuid "{uid()}")
\t\t(at {cx} {cy})
\t\t(property "Reference" "{ref}" (at 0 -22 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(property "Value" "FPGA_SOCKET" (at 0 22 0) (layer "F.SilkS") (uuid "{uid()}") (effects (font (size 1 1) (thickness 0.15))))
\t\t(fp_rect (start -2.54 -20.32) (end 2.54 20.32) (stroke (width 0.15) (type default)) (layer "F.SilkS"))
{pads_joined}
\t\t(model "${{KICAD10_3DMODEL_DIR}}/Connector_PinHeader_2.54mm.3dshapes/PinHeader_2x16_P2.54mm_Vertical.step"
\t\t\t(offset (xyz 0 0 0))
\t\t\t(scale (xyz 1 1 1))
\t\t\t(rotate (xyz 0 0 0))
\t\t)
\t)'''

    pcb_lines.append(add_module_header("J1_FPGA", 48, 66))
    pcb_lines.append(add_module_header("J2_FPGA", 72, 66))

    # --- Copper Traces ---
    traces = [
        ((30, 7), (20, 7), 0.5, "F.Cu", 3, "+5V"),
        ((20, 7), (15, 7), 0.5, "F.Cu", 3, "+5V"),
        ((15, 7), (35, 7), 0.5, "F.Cu", 3, "+5V"),
        ((35, 7), (44.3, 7), 0.5, "F.Cu", 3, "+5V"),
        ((42, 10.1), (42, 12), 0.5, "F.Cu", 2, "+3V3"),
        ((42, 12), (51.11, 14), 0.5, "F.Cu", 2, "+3V3"),
        ((22, 37), (22, 25), 0.3, "F.Cu", 4, "BTN_UP"),
        ((22, 25), (46.73, 25), 0.3, "F.Cu", 4, "BTN_UP"),
        ((46.73, 25), (46.73, 47), 0.3, "F.Cu", 4, "BTN_UP"),
        ((22, 57), (30, 57), 0.3, "F.Cu", 5, "BTN_DOWN"),
        ((30, 57), (46.73, 50), 0.3, "F.Cu", 5, "BTN_DOWN"),
        ((12, 47), (18, 47), 0.3, "F.Cu", 6, "BTN_LEFT"),
        ((18, 47), (46.73, 53), 0.3, "F.Cu", 6, "BTN_LEFT"),
        ((32, 47), (46.73, 56), 0.3, "F.Cu", 7, "BTN_RIGHT"),
        ((102, 44), (85, 44), 0.3, "F.Cu", 8, "BTN_RESET"),
        ((85, 44), (73.27, 48), 0.3, "F.Cu", 8, "BTN_RESET"),
        ((53.65, 14), (53.65, 20), 0.3, "F.Cu", 9, "DISP_SCL"),
        ((53.65, 20), (73.27, 52), 0.3, "F.Cu", 9, "DISP_SCL"),
        ((56.19, 14), (56.19, 22), 0.3, "F.Cu", 10, "DISP_SDA"),
        ((56.19, 22), (73.27, 55), 0.3, "F.Cu", 10, "DISP_SDA"),
        ((58.73, 14), (58.73, 24), 0.3, "F.Cu", 11, "DISP_RES"),
        ((58.73, 24), (73.27, 58), 0.3, "F.Cu", 11, "DISP_RES"),
        ((61.27, 14), (61.27, 26), 0.3, "F.Cu", 12, "DISP_DC"),
        ((61.27, 26), (73.27, 61), 0.3, "F.Cu", 12, "DISP_DC"),
        ((63.81, 14), (63.81, 28), 0.3, "F.Cu", 13, "DISP_CS"),
        ((63.81, 28), (73.27, 64), 0.3, "F.Cu", 13, "DISP_CS"),
    ]
    for p1, p2, w, lay, nid, nname in traces:
        pcb_lines.append(f'\t(segment (start {p1[0]} {p1[1]}) (end {p2[0]} {p2[1]}) (width {w}) (layer "{lay}") (net {nid}) (uuid "{uid()}"))')

    pcb_lines.append(')')
    
    pcb_out = os.path.join(BASE_DIR, "riscv_retro_console.kicad_pcb")
    with open(pcb_out, "w", encoding="utf-8") as f:
        f.write("\n".join(pcb_lines))
    print(f"Created {pcb_out} with complete 3D models")

if __name__ == "__main__":
    create_schematic()
    create_pcb()
