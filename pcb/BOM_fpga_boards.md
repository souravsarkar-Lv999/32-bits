# Bill of Materials (BOM) — Artix-7 FPGA Boards & Flashing Hardware

This guide covers ready-to-use FPGA boards compatible with your 32-bit RISC-V processor bitstream (`riscv_processor.bit`).

---

## 1. Top Recommendation: Plug-and-Play Turnkey Board

### **Digilent Basys 3**
- **FPGA Chip:** AMD / Xilinx Artix-7 `XC7A35T-1CPG236C` (Exact chip used in our build).
- **Price:** ~\$160 – \$190 (New) / ~\$100 – \$130 (Used / Academic).
- **On-Board Features:**
  - Standard 15-pin VGA Port (exact pinout matches our constraints).
  - USB-HID Host Port (supports standard USB keyboards directly).
  - 5 Directional Pushbuttons (Up, Down, Left, Right, Center/Reset).
  - 16 Slide Switches and 16 User LEDs.
  - Built-in USB-JTAG Programmer (micro-USB cable connects directly to Vivado; no extra programmer cable needed).
- **Verdict:** **Easiest and most reliable.** Zero soldering or extra cables required. Connect with a single micro-USB cable, open Vivado, click "Program Device", and play.

---

## 2. Best Budget Recommendation: Modular Core Board

### **QMTECH Artix-7 XC7A35T Core Board + Starter Baseboard**
- **FPGA Chip:** AMD / Xilinx Artix-7 `XC7A35T-1FTG256C` or `XC7A35T-2FGG484C`.
- **Price:** ~\$35 – \$50 (AliExpress / Amazon / eBay).
- **On-Board Features:**
  - 256 MB DDR3 RAM, SPI Flash.
  - Dual 2×25 / 2×16 pin headers: **Plugs directly into our custom handheld console PCB.**
  - Available Starter Baseboard includes VGA output, pushbuttons, and USB power.
- **Flashing Requirement:** Requires a low-cost USB-JTAG programmer cable (see below).
- **Verdict:** **Best value for building the custom handheld console.**

---

## 3. Alternative Boards

| Board | Chip | Price | Key Features |
| :--- | :--- | :--- | :--- |
| **ALINX AX7035** | Artix-7 XC7A35T | ~\$90 – \$120 | Industrial grade, HDMI output, Gigabit Ethernet, MicroSD slot. |
| **CMOD A7-35T** | Artix-7 XC7A35T | ~\$85 – \$95 | Breadboard-friendly 48-pin DIP form factor, USB-JTAG built-in. |

---

## 4. USB-JTAG Programmer Cables (Only needed for QMTECH / Bare boards)

If your chosen board does not have a built-in USB programmer:
- **Xilinx Platform Cable USB (DLC9G / DLC10):** ~\$15 – \$25 on Amazon / AliExpress. Works natively in Vivado.
- **Digilent JTAG-HS2 / HS3 Cable:** ~\$50 – \$65. High-speed, official Vivado plug-and-play.

---

## 5. Summary Comparison

| Requirement | Digilent Basys 3 | QMTECH 35T + Custom PCB |
| :--- | :--- | :--- |
| **Flashing Convenience** | ⭐⭐⭐⭐⭐ (Built-in micro-USB) | ⭐⭐⭐⭐ (Requires $15 JTAG cable) |
| **Form Factor** | Desktop Lab Board | Handheld Game Console |
| **Total Cost** | ~\$160 | ~\$45 (Board) + \$10 (PCB & parts) |
| **Setup Time** | 2 minutes | 30 minutes (assembly) |
