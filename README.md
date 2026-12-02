# 32-Bit RISC-V SoC & Retro Snake Console

A custom **32-bit RISC-V (`RV32I`) System-on-Chip** designed from scratch in **SystemVerilog**, running a **bare-metal C Snake game** with zero OS, verified in **AMD Vivado live hardware co-simulation**, synthesized to an **Artix-7 FPGA bitstream (`640×480 @ 60 Hz` VGA)**, and paired with a **custom 2-layer KiCad 10 handheld console PCB**.

---

## Highlights

- **Custom RV32I Processor Core:** Single-cycle 32-bit CPU written from scratch in SystemVerilog (`alu`, `regfile`, `control_unit`, `riscv_core`).
- **Memory-Mapped SoC Architecture:** Unified bus connecting **16 KB dual-port RAM**, a **64×32 2-bit color framebuffer**, **4-direction button inputs**, and a **32-bit cycle timer**.
- **Bare-Metal C Firmware:** Compiled straight to `0x0000_0000` with a custom linker script and naked `_start()` entry point (`sw/snake.c`, `sw/start.s`, `sw/linker.ld`).
- **Live Hardware Co-Simulation:** Play the C Snake game in real time against the simulated SystemVerilog processor in Vivado `xsim` via `launch_game.bat` and `sw/pixel_monitor.exe`, inspecting live PC, instructions, registers, and memory waveforms.
- **Physical FPGA Target:** Top-level VGA + pushbutton wrapper (`rtl/board_top.sv`) targeting **AMD/Xilinx Artix-7 (`xc7a35tcpg236-1`)** with a pre-built `riscv_processor.bit` bitstream.
- **Custom Handheld PCB:** 120 × 75 mm 2-layer KiCad 10 carrier board with USB-C 5V power, `AMS1117-3.3` regulation, D-pad buttons, 2.8" SPI IPS display interface, manufacturing Gerbers, and BOMs.

---

## System Architecture

```mermaid
flowchart TB
    CPU["riscv_core.sv<br/>PC + Control Unit + 32x32 RegFile + 32-bit ALU"]
    BUS["bus_interconnect.sv<br/>Address Decoder (Top Nibble)"]
    RAM["ram.sv<br/>16 KB Dual-Port RAM<br/>0x0000_0000 – 0x0000_3FFF"]
    FB["framebuffer.sv<br/>64x32 x 2-bit Video RAM<br/>0x8000_0000 – 0x8000_1FFF"]
    IO["io_controller.sv<br/>Buttons & 32-bit Timer<br/>0x9000_0000 – 0x9000_000F"]
    VGA["board_top.sv<br/>640x480 @ 60Hz VGA DAC<br/>(Artix-7 xc7a35tcpg236-1)"]
    COSIM["live_cosim_tb.sv + pixel_monitor.exe<br/>Vivado xsim Live Display & WSAD Input"]

    CPU -- "Instruction Fetch (PC)" --> RAM
    CPU -- "Load / Store Bus" --> BUS
    BUS -- "0x0..." --> RAM
    BUS -- "0x8..." --> FB
    BUS -- "0x9..." --> IO
    FB --> VGA
    FB -. "frame_screen.txt" .-> COSIM
    COSIM -. "buttons.txt" .-> IO
```

> A high-resolution standalone architecture diagram is also included at [`mermaid-diagram.svg`](mermaid-diagram.svg), along with the elaborated RTL schematic in [`schematic.pdf`](schematic.pdf).

### RTL Modules (`rtl/`)

| Module | File | Role |
| :--- | :--- | :--- |
| **ALU** | [`rtl/alu.sv`](rtl/alu.sv) | Combinational 32-bit arithmetic, shift, bitwise, and comparison unit (`ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`) + `zero` flag. |
| **Register File** | [`rtl/regfile.sv`](rtl/regfile.sv) | 32 × 32-bit general-purpose registers (`x0` hardwired to `0`), dual async read ports, synchronous write port. |
| **Control Unit** | [`rtl/control_unit.sv`](rtl/control_unit.sv) | Decodes 32-bit RV32I opcodes, sign-extends immediates (`I`, `S`, `B`, `U`, `J`), and drives datapath control signals. |
| **Processor Core** | [`rtl/riscv_core.sv`](rtl/riscv_core.sv) | Integrates PC logic, branch comparator (`BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`), jump targets (`JAL`, `JALR`), `LUI`, and write-back mux. |
| **Bus Interconnect** | [`rtl/bus_interconnect.sv`](rtl/bus_interconnect.sv) | Routes CPU memory accesses across RAM, Framebuffer, and I/O via top-nibble address decoding (`0x0`, `0x8`, `0x9`). |
| **Main RAM** | [`rtl/ram.sv`](rtl/ram.sv) | 4,096 × 32-bit words (16 KB) dual-port instruction/data memory initialized from [`sw/snake.hex`](sw/snake.hex). |
| **Framebuffer** | [`rtl/framebuffer.sv`](rtl/framebuffer.sv) | 2,048 × 2-bit pixel grid (`64 × 32`: `0` = Black, `1` = White, `2` = Red) with CPU R/W port, video scan port, and simulation frame dumper. |
| **I/O Controller** | [`rtl/io_controller.sv`](rtl/io_controller.sv) | Exposes active-high directional button inputs and a free-running 32-bit clock cycle counter. |
| **SoC Top** | [`rtl/riscv_top.sv`](rtl/riscv_top.sv) | Connects core, bus, RAM, framebuffer, and I/O controller, plus debug ports (`debug_pc`, `debug_instr`, memory bus). |
| **FPGA Board Top** | [`rtl/board_top.sv`](rtl/board_top.sv) | Divides 100 MHz clock to 25 MHz VGA pixel clock, generates `640×480 @ 60 Hz` sync timing, and maps 2-bit pixels to a 12-bit VGA DAC. |

---

## Memory Map & ISA Subset

### SoC Address Map

| Address Range | Peripheral | Access | Details |
| :--- | :--- | :--- | :--- |
| `0x0000_0000 – 0x0000_3FFF` | **16 KB RAM** | R / W / Exec | Shared instruction & data memory (`4096 × 32-bit` words). Stack starts at `0x0000_3FF0`. |
| `0x8000_0000 – 0x8000_1FFF` | **Framebuffer** | R / W | Word-addressed `64 × 32` grid (`FRAMEBUFFER_BASE[y * 64 + x]`). Color codes: `0` Black, `1` White, `2` Red. |
| `0x9000_0000` | **Button Register** | Read | `Bit 0` = Up, `Bit 1` = Down, `Bit 2` = Left, `Bit 3` = Right. |
| `0x9000_0004` | **Hardware Timer** | Read | 32-bit counter incrementing every 100 MHz clock cycle. |

### Supported RV32I Instructions

- **Arithmetic & Logic (Register):** `ADD`, `SUB`, `SLL`, `SLT`, `SLTU`, `XOR`, `SRL`, `SRA`, `OR`, `AND`
- **Arithmetic & Logic (Immediate):** `ADDI`, `SLLI`, `SLTI`, `SLTIU`, `XORI`, `SRLI`, `SRAI`, `ORI`, `ANDI`
- **Memory Access:** `LW`, `SW`
- **Control Flow & Upper Immediate:** `BEQ`, `BNE`, `BLT`, `BGE`, `BLTU`, `BGEU`, `JAL`, `JALR`, `LUI`

---

## Hardware Target & Pinout (Artix-7 FPGA)

Synthesized for **`xc7a35tcpg236-1`** (Digilent Basys 3 compatible pin mapping in [`constraints/riscv_board.xdc`](constraints/riscv_board.xdc)):

| Signal | FPGA Pins | Notes |
| :--- | :--- | :--- |
| `clk` | `W5` | 100 MHz master oscillator (divided to 25 MHz VGA pixel clock) |
| `btnC` | `U18` | Center pushbutton (active-high reset input, inverted to `rst_n`) |
| `btnU`, `btnD`, `btnL`, `btnR` | `T18`, `U17`, `W19`, `T17` | 4-direction controls (`W`, `S`, `A`, `D`) |
| `vgaRed[3:0]` | `G19`, `H19`, `J19`, `N19` | 4-bit Red VGA DAC output |
| `vgaGreen[3:0]` | `J17`, `H17`, `G17`, `D17` | 4-bit Green VGA DAC output |
| `vgaBlue[3:0]` | `N18`, `L18`, `K18`, `J18` | 4-bit Blue VGA DAC output |
| `Hsync`, `Vsync` | `P19`, `R19` | Standard `640×480 @ 60 Hz` VGA sync pulses |

> Each `64 × 32` game cell maps cleanly onto a `10 × 15` pixel block across the `640 × 480` VGA frame.

---

## Custom Handheld Console PCB (`pcb/`)

Designed in **KiCad 10** (`120 mm × 75 mm`, 2-layer, 1.6 mm thickness) as a plug-in carrier board for an Artix-7 FPGA core module (such as the QMTECH XC7A35T board) with USB-C 5V input, `AMS1117-3.3` regulator, tactile D-pad + reset/pause switches, and a 2.8" SPI IPS (`320×240`) LCD socket.

| Top View Render | Isometric 3D Render |
| :---: | :---: |
| ![PCB Top Render](pcb/render_top.png) | ![PCB Isometric Render](pcb/render_isometric.png) |

- **Design Files:** [`pcb/riscv_retro_console.kicad_sch`](pcb/riscv_retro_console.kicad_sch), [`pcb/riscv_retro_console.kicad_pcb`](pcb/riscv_retro_console.kicad_pcb), [`pcb/generate_pcb.py`](pcb/generate_pcb.py)
- **Fabrication & Docs:** [`pcb/gerbers/`](pcb/gerbers/), [`pcb/schematic.pdf`](pcb/schematic.pdf), [`pcb/board_layout.pdf`](pcb/board_layout.pdf)
- **Bills of Materials:** [`pcb/BOM_custom_pcb.md`](pcb/BOM_custom_pcb.md) & [`pcb/BOM_fpga_boards.md`](pcb/BOM_fpga_boards.md)

---

## Verification & Simulation (`sim/`)

Modular testbenches verify each layer from individual datapath blocks up to live interactive co-simulation:

| Testbench | Scope |
| :--- | :--- |
| [`sim/alu_tb.sv`](sim/alu_tb.sv) | ALU operations and zero-flag behavior |
| [`sim/regfile_tb.sv`](sim/regfile_tb.sv) | 32-register read/write and `x0` hardwired-zero enforcement |
| [`sim/control_unit_tb.sv`](sim/control_unit_tb.sv) | Opcode decoding and immediate sign-extension |
| [`sim/riscv_core_tb.sv`](sim/riscv_core_tb.sv) | Core instruction fetch/execute loop |
| [`sim/phase3_tb.sv`](sim/phase3_tb.sv) | SoC bus, RAM, framebuffer, and I/O integration |
| [`sim/screen_demo_tb.sv`](sim/screen_demo_tb.sv) | Framebuffer pixel output checks |
| [`sim/snake_game_tb.sv`](sim/snake_game_tb.sv) | Automated Snake firmware execution with ASCII console frame output |
| [`sim/live_cosim_tb.sv`](sim/live_cosim_tb.sv) | Continuous interactive co-simulation bridge (`buttons.txt` ↔ `frame_screen.txt`) |

---

## Quick Start

> Check [`REQUIREMENTS.md`](REQUIREMENTS.md) for required tools and [`SETUP_NOTES.md`](SETUP_NOTES.md) for path notes before running scripts on a freshly cloned copy.

### 1. Play Live Hardware Co-Simulation (Vivado `xsim`)
From the repository root, compile the simulation snapshot once:
```bat
xvlog -sv rtl/alu.sv rtl/regfile.sv rtl/control_unit.sv rtl/riscv_core.sv rtl/ram.sv rtl/framebuffer.sv rtl/io_controller.sv rtl/bus_interconnect.sv rtl/riscv_top.sv sim/live_cosim_tb.sv
xelab -top live_cosim_tb -s snake_sim_v2 -debug all
```
Then run:
```bat
launch_game.bat
```
- **Controls:** `W`, `A`, `S`, `D` or Arrow keys inside the `RISC-V Snake` window (press any direction key after a collision to restart).
- **Live Inspection:** Vivado Simulator displays live PC, instructions, registers, and memory writes alongside gameplay.

### 2. Flash to an Artix-7 FPGA
- Use the pre-built [`riscv_processor.bit`](riscv_processor.bit) directly in **Vivado Hardware Manager**, or update the paths in [`build_bitstream.tcl`](build_bitstream.tcl) and run:
  ```bat
  vivado -mode batch -source build_bitstream.tcl
  ```

---

## Repository Structure

```text
32-bits/
├── rtl/                  # SystemVerilog RTL for RV32I core, SoC, and VGA board top
├── sim/                  # Unit, integration, and live co-simulation testbenches
├── constraints/          # Artix-7 FPGA XDC pin & clock constraints
├── sw/                   # Bare-metal C Snake firmware, startup assembly, hex, and GUI monitor
├── pcb/                  # KiCad 10 PCB project, Gerbers, BOMs, PDFs, and 3D renders
├── build_bitstream.tcl   # Vivado synthesis, P&R, and bitstream script
├── create_vivado_project.tcl
├── export_schematic.tcl
├── launch_game.bat       # Launches PixelMonitor GUI + Vivado live waveform co-sim
├── riscv_32bit.xpr       # Vivado project file
├── riscv_processor.bit   # Pre-built Artix-7 FPGA bitstream
├── mermaid-diagram.svg   # Architecture diagram
├── schematic.pdf         # RTL schematic export
├── GOAL.txt              # Original project objectives
├── REQUIREMENTS.md       # System check & toolchain requirements
└── SETUP_NOTES.md        # Fresh-clone setup & hardcoded path notes
```
