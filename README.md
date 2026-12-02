# 32-Bit RISC-V Processor & Snake Console

A 32-bit RISC-V processor (`RV32I` instruction subset) written in SystemVerilog, running a C Snake game without an operating system, verified through live hardware simulation in AMD Vivado, targeted at an Artix-7 FPGA with VGA output, and paired with a 2-layer KiCad handheld circuit board.

---

## Overview

- **Custom 32-bit CPU (`rtl/`):** Single-cycle processor implementing arithmetic, logic, memory load/store, conditional branch, and jump instructions.
- **System-on-Chip Bus:** Connects 16 KB of instruction/data memory (RAM), a 64x32 pixel display memory (framebuffer), 4-direction button inputs, and a 32-bit cycle timer.
- **Bare-Metal C Software (`sw/`):** Game code compiled directly to address `0x0000_0000` with no operating system or standard library.
- **Live Hardware Co-Simulation:** Runs the simulated hardware in Vivado alongside a live Windows display window (`sw/pixel_monitor.exe`) while recording CPU signals and waveforms.
- **Artix-7 FPGA Output (`rtl/board_top.sv`):** Drives a 640x480 @ 60 Hz VGA display and physical pushbuttons on an `xc7a35tcpg236-1` chip using the included `riscv_processor.bit` file.
- **Custom Handheld PCB (`pcb/`):** 120 x 75 mm 2-layer KiCad 10 board for an Artix-7 FPGA module, USB-C 5V power, tactile buttons, and a 2.8-inch SPI display, complete with fabrication Gerbers and parts lists.

---

## System Architecture

```mermaid
flowchart TB
    CPU["riscv_core.sv<br/>Program Counter + Control Unit + 32 Registers + ALU"]
    BUS["bus_interconnect.sv<br/>Address Decoder (Top 4 Bits)"]
    RAM["ram.sv<br/>16 KB Memory<br/>0x0000_0000 - 0x0000_3FFF"]
    FB["framebuffer.sv<br/>64x32 Pixel Memory<br/>0x8000_0000 - 0x8000_1FFF"]
    IO["io_controller.sv<br/>Buttons and Cycle Timer<br/>0x9000_0000 - 0x9000_000F"]
    VGA["board_top.sv<br/>640x480 60Hz VGA Output<br/>(Artix-7 xc7a35tcpg236-1)"]
    COSIM["live_cosim_tb.sv + pixel_monitor.exe<br/>Live Display and Keyboard Input"]

    CPU -- "Instruction Address (PC)" --> RAM
    CPU -- "Data Read / Write" --> BUS
    BUS -- "0x0..." --> RAM
    BUS -- "0x8..." --> FB
    BUS -- "0x9..." --> IO
    FB --> VGA
    FB -. "frame_screen.txt" .-> COSIM
    COSIM -. "buttons.txt" .-> IO
```

A standalone architecture diagram is available in [`mermaid-diagram.svg`](mermaid-diagram.svg), and the synthesized circuit schematic is in [`schematic.pdf`](schematic.pdf).

### Hardware Modules (`rtl/`)

| Module | File | Function |
| :--- | :--- | :--- |
| **ALU (Arithmetic Logic Unit)** | [`rtl/alu.sv`](rtl/alu.sv) | Performs 32-bit math, bit shifts, bitwise logic, and comparisons (`ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`) plus a zero flag. |
| **Register File** | [`rtl/regfile.sv`](rtl/regfile.sv) | 32 general-purpose 32-bit registers (`x0` fixed at `0`), two read ports, and one clocked write port. |
| **Control Unit** | [`rtl/control_unit.sv`](rtl/control_unit.sv) | Decodes 32-bit instructions, extracts constant offsets, and sets control signals for the CPU. |
| **Processor Core** | [`rtl/riscv_core.sv`](rtl/riscv_core.sv) | Connects the program counter, control unit, registers, ALU, branch checks, and jump logic. |
| **Bus Interconnect** | [`rtl/bus_interconnect.sv`](rtl/bus_interconnect.sv) | Routes CPU reads and writes to RAM, display memory, or I/O using the top 4 bits of the address. |
| **Main Memory (RAM)** | [`rtl/ram.sv`](rtl/ram.sv) | 4,096 words (16 KB) of dual-port memory for code and variables, preloaded from [`sw/snake.hex`](sw/snake.hex). |
| **Display Memory (Framebuffer)** | [`rtl/framebuffer.sv`](rtl/framebuffer.sv) | 2,048 pixels (`64 x 32` grid, 2 bits per pixel: `0` = Black, `1` = White, `2` = Red) with a CPU port, video scan port, and simulation dump task. |
| **I/O Controller** | [`rtl/io_controller.sv`](rtl/io_controller.sv) | Provides directional button states and a 32-bit clock cycle counter. |
| **SoC Top Module** | [`rtl/riscv_top.sv`](rtl/riscv_top.sv) | Integrates the CPU core, bus, RAM, framebuffer, and I/O controller along with debug signals. |
| **FPGA Board Wrapper** | [`rtl/board_top.sv`](rtl/board_top.sv) | Divides the 100 MHz clock to 25 MHz, generates `640x480` VGA timing, and outputs 12-bit color signals. |

---

## Memory Map and Supported Instructions

### Memory-Mapped Addresses

| Address Range | Hardware Block | Access | Details |
| :--- | :--- | :--- | :--- |
| `0x0000_0000 - 0x0000_3FFF` | **16 KB RAM** | Read / Write / Execute | Stores compiled program instructions and data (`4,096 x 32-bit` words). Stack starts at `0x0000_3FF0`. |
| `0x8000_0000 - 0x8000_1FFF` | **Framebuffer** | Read / Write | Word-addressed `64 x 32` grid (`FRAMEBUFFER_BASE[y * 64 + x]`). Values: `0` Black, `1` White, `2` Red. |
| `0x9000_0000` | **Button Register** | Read | `Bit 0` = Up, `Bit 1` = Down, `Bit 2` = Left, `Bit 3` = Right. |
| `0x9000_0004` | **Hardware Timer** | Read | 32-bit counter incrementing on each 100 MHz clock tick. |

### Supported RV32I Instructions

- **Register Arithmetic & Logic:** `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`
- **Immediate Arithmetic & Logic:** `ADDI`, `SLLI`, `SLTI`, `SLTIU`, `XORI`, `SRLI`, `SRAI`, `ORI`, `ANDI`
- **Memory Access:** `LW`, `SW`
- **Branches, Jumps & Upper Immediate:** `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`, `JAL`, `JALR`, `LUI`

---

## FPGA Hardware Target (Artix-7)

Targets the **`xc7a35tcpg236-1`** FPGA (pin mapping in [`constraints/riscv_board.xdc`](constraints/riscv_board.xdc), compatible with the Digilent Basys 3 board):

| Signal | FPGA Pins | Function |
| :--- | :--- | :--- |
| `clk` | `W5` | 100 MHz clock input (divided to 25 MHz VGA pixel clock) |
| `btnC` | `U18` | Center reset button (active high on board, inverted internally) |
| `btnU`, `btnD`, `btnL`, `btnR` | `T18`, `U17`, `W19`, `T17` | Up, Down, Left, Right pushbuttons |
| `vgaRed[3:0]` | `G19`, `H19`, `J19`, `N19` | 4-bit Red VGA output |
| `vgaGreen[3:0]` | `J17`, `H17`, `G17`, `D17` | 4-bit Green VGA output |
| `vgaBlue[3:0]` | `N18`, `L18`, `K18`, `J18` | 4-bit Blue VGA output |
| `Hsync`, `Vsync` | `P19`, `R19` | `640x480 @ 60 Hz` horizontal and vertical sync |

Each `64 x 32` game cell scales to a `10 x 15` pixel block across the `640 x 480` display.

---

## Custom Handheld PCB (`pcb/`)

A 2-layer KiCad 10 circuit board (`120 x 75 mm`, `1.6 mm` thickness) designed to carry a plug-in Artix-7 FPGA core module (`J1_FPGA`, `J2_FPGA` 2x16 headers), USB-C 5V power input with an `AMS1117-3.3` voltage regulator, tactile pushbuttons, and a 2.8-inch SPI IPS display (`320x240`, `ST7789`/`ILI9341`).

| Top View Render | Isometric 3D Render |
| :---: | :---: |
| ![PCB Top Render](pcb/render_top.png) | ![PCB Isometric Render](pcb/render_isometric.png) |

- **KiCad Files:** [`pcb/riscv_retro_console.kicad_sch`](pcb/riscv_retro_console.kicad_sch), [`pcb/riscv_retro_console.kicad_pcb`](pcb/riscv_retro_console.kicad_pcb), [`pcb/generate_pcb.py`](pcb/generate_pcb.py)
- **Manufacturing & Drawings:** [`pcb/gerbers/`](pcb/gerbers/), [`pcb/schematic.pdf`](pcb/schematic.pdf), [`pcb/board_layout.pdf`](pcb/board_layout.pdf)
- **Parts Lists:** [`pcb/BOM_custom_pcb.md`](pcb/BOM_custom_pcb.md) and [`pcb/BOM_fpga_boards.md`](pcb/BOM_fpga_boards.md)

---

## Verification & Testbenches (`sim/`)

| Testbench | What It Verifies |
| :--- | :--- |
| [`sim/alu_tb.sv`](sim/alu_tb.sv) | ALU math, logic, shift operations, and zero flag |
| [`sim/regfile_tb.sv`](sim/regfile_tb.sv) | Register reads/writes and fixed-zero behavior of `x0` |
| [`sim/control_unit_tb.sv`](sim/control_unit_tb.sv) | Instruction decoding and immediate sign extension |
| [`sim/riscv_core_tb.sv`](sim/riscv_core_tb.sv) | CPU fetch, decode, execute, and branch execution |
| [`sim/phase3_tb.sv`](sim/phase3_tb.sv) | Memory-mapped button reads and framebuffer pixel writes |
| [`sim/screen_demo_tb.sv`](sim/screen_demo_tb.sv) | Console rendering of the 64x32 framebuffer grid |
| [`sim/snake_game_tb.sv`](sim/snake_game_tb.sv) | Compiled Snake firmware execution with console frame output |
| [`sim/live_cosim_tb.sv`](sim/live_cosim_tb.sv) | Real-time co-simulation bridge (`buttons.txt` and `frame_screen.txt`) |

---

## Quick Start

See [`REQUIREMENTS.md`](REQUIREMENTS.md) for required tools and [`SETUP_NOTES.md`](SETUP_NOTES.md) for detailed build commands.

### 1. Run Live Simulation (Windows)
Run the launcher from the repository root:
```bat
launch_game.bat
```
On the first run, it locates AMD Vivado, compiles the hardware design into `xsim.dir\snake_sim_v2`, opens the `RISC-V Snake` game window, and starts Vivado Simulator.
- **Controls:** `W`, `A`, `S`, `D` or Arrow keys (press any direction key to restart after a collision).

### 2. Build or Flash the FPGA Bitstream
Flash [`riscv_processor.bit`](riscv_processor.bit) directly using **Vivado Hardware Manager**, or rebuild it from source:
```bat
vivado -mode batch -source build_bitstream.tcl
```

---

## Repository Structure

```text
32-bits/
├── rtl/                        # SystemVerilog hardware modules (CPU, SoC, VGA top)
├── sim/                        # Unit, integration, and live co-simulation testbenches
├── constraints/                # Artix-7 FPGA pin and clock constraints (.xdc)
├── sw/                         # C Snake firmware, startup code, hex image, and GUI monitor
├── pcb/                        # KiCad 10 files, Gerbers, parts lists, PDFs, and renders
├── build_bitstream.tcl         # Builds riscv_processor.bit in batch mode
├── create_vivado_project.tcl   # Creates Vivado project in vivado_project/
├── export_schematic.tcl        # Exports RTL schematic to schematic.pdf
├── launch_game.bat             # Compiles simulation (if needed) and launches the game
├── riscv_32bit.xpr             # Vivado project file
├── riscv_processor.bit         # Pre-built Artix-7 FPGA bitstream
├── mermaid-diagram.svg         # System architecture diagram
├── schematic.pdf               # Exported RTL schematic
├── GOAL.txt                    # Initial project milestones
├── REQUIREMENTS.md             # Required and optional software/hardware
└── SETUP_NOTES.md              # Build, testbench, and regeneration commands
```
