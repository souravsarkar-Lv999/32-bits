# Requirements

This document lists the software and optional hardware needed to run, simulate, modify, or build this project.

---

## Required Software (Simulation and FPGA Build)

- **AMD Vivado Design Suite (2026.2 or compatible)**
  - Used to simulate the processor (`xsim`), generate the hardware schematic, and compile the chip design into an FPGA configuration file (`riscv_processor.bit`).
  - Supports the target Artix-7 chip (`xc7a35tcpg236-1`). Available from AMD's official website.
- **Windows (for `launch_game.bat` and `sw/pixel_monitor.exe`)**
  - Required to run the live interactive game window alongside the hardware simulator.
  - Standalone SystemVerilog testbenches without the Windows display app can run in Vivado on Windows or Linux.

---

## Optional Software (Only Needed If Editing Specific Parts)

| Tool | When It Is Needed | Notes |
| :--- | :--- | :--- |
| **32-bit RISC-V C Compiler (`rv32i`)** | Editing `sw/snake.c` or `sw/start.s` and rebuilding `sw/snake.hex` | Must target base `rv32i` (no multiply `M` or compressed `C` instructions) and link using `sw/linker.ld`. Prebuilt `sw/snake.hex` is included. |
| **C# Compiler (`csc.exe`)** | Editing `sw/pixel_monitor.cs` and rebuilding `sw/pixel_monitor.exe` | Included with Windows `.NET Framework` (uses `System.Windows.Forms` and `System.Drawing`). Prebuilt `sw/pixel_monitor.exe` is included. |
| **KiCad (10.0 or newer)** | Viewing or editing the schematic and circuit board layout in `pcb/` | Uses standard built-in KiCad libraries. Manufacturing Gerbers are already included in `pcb/gerbers/`. |
| **Python 3** | Re-running `pcb/generate_pcb.py` | Uses only built-in Python modules (`os` and `uuid`). No third-party packages are required. |

---

## Optional Hardware (For Running on a Physical Board)

- **Artix-7 FPGA Board (`xc7a35tcpg236-1`)** — for example a Digilent Basys 3 (built-in VGA port, pushbuttons, and USB programmer) or a compatible module paired with the custom board in `pcb/`.
- **VGA Monitor & Cable** — displays the `640x480` @ `60 Hz` output from `rtl/board_top.sv`.
- **USB-JTAG Programmer** — needed only if your FPGA board does not include an on-board programmer.

See [pcb/BOM_fpga_boards.md](pcb/BOM_fpga_boards.md) and [pcb/BOM_custom_pcb.md](pcb/BOM_custom_pcb.md) for part lists.
