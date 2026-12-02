# Bill of Materials (BOM) — Custom Handheld Console PCB

This BOM lists all components required to assemble the custom **RISC-V Retro Console PCB** (`120 mm × 75 mm`).

---

## 1. Electronic Components

| Item | Component | Designation | Quantity | Package / Mounting | Approx. Cost |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1** | **2.8-inch SPI IPS Color Display** (ST7789 / ILI9341, 320×240) | `DISP1` | 1 | 8-Pin Header (2.54 mm pitch) | \$6.00 |
| **2** | **Tactile Push Buttons** (Up, Down, Left, Right, Reset) | `SW1`–`SW5` | 5 | 6×6 mm Through-Hole | \$0.50 |
| **3** | **Power Slide Switch** (1P2T) | `SW_PWR` | 1 | SS12D00 Through-Hole | \$0.25 |
| **4** | **USB-C Power In Jack** (5V DC Power) | `J_PWR` | 1 | TYPE-C 6-Pin / 16-Pin SMD | \$0.40 |
| **5** | **3.3V Linear Voltage Regulator** | `U1` | 1 | AMS1117-3.3 (SOT-223) | \$0.20 |
| **6** | **Decoupling Capacitors** (10 µF, 16V) | `C1`, `C2` | 2 | 0805 SMD / Ceramic | \$0.10 |
| **7** | **Power Indicator LED** (Green) | `LED1` | 1 | 0805 SMD | \$0.05 |
| **8** | **Current Limiting Resistor** (330 Ω) | `R_LED` | 1 | 0805 SMD | \$0.05 |
| **9** | **Pull-Down Resistors** (10 kΩ) | `R1`–`R5` | 5 | 0805 SMD | \$0.10 |
| **10**| **Female Pin Headers (FPGA Socket)** | `J1`, `J2` | 2 | 2×16 Pin Header (2.54 mm pitch) | \$0.60 |
| **11**| **Female Pin Header (Display Socket)** | `J_DISP` | 1 | 1×8 Pin Header (2.54 mm pitch) | \$0.20 |

---

## 2. PCB Fabrication Specs (For JLCPCB / PCBWay)

- **Dimensions:** 120 mm × 75 mm
- **Layers:** 2 Layers
- **PCB Thickness:** 1.6 mm
- **Copper Weight:** 1 oz
- **Solder Mask Color:** Matte Black or Classic Green
- **Silkscreen:** White
- **Surface Finish:** HASL (Lead-Free)
- **Fabrication Cost:** ~\$2.00 for 5 boards (plus shipping).

---

## 3. Screen Scaling & Aspect Ratio Fit

- **Game Resolution:** 64 × 32 grid.
- **Display Resolution:** 320 × 240 pixels (2.8" diagonal).
- **Scaling:**
  - **Width:** 64 cells × 5 pixels = 320 pixels (fills the screen width 100% edge-to-edge).
  - **Height:** 32 cells × 5 pixels = 160 pixels (cleanly centered with 40-pixel retro borders top and bottom).
  - **Result:** Crisp, square pixels with zero blurring or distortion.
