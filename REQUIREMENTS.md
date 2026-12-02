# Requirements & System Check (`32-bits`)

This file lists every tool used by this project, what was found on your machine during setup, and what you need to install if setting up on a fresh PC.

---

## 1. Check Run on Your Machine

Checked commands available on `PATH` when preparing this repository:

| Tool | Purpose | Status on Your System |
| :--- | :--- | :--- |
| **AMD Vivado (2026.2)** (`vivado`, `xsim`, `xvlog`, `xelab`) | Required to simulate the processor, run the Snake game co-simulation, synthesize RTL, and generate the FPGA bitstream | **Installed** (`C:\AMDDesignTools\2026.2\Vivado\bin\`) |
| **KiCad (10.0.8)** (`kicad`, `kicad-cli`) | Optional — edit the handheld console schematic and PCB layout in `pcb/` | **Installed** (`C:\Users\Sourav\AppData\Local\Programs\KiCad\10.0\bin\`) |
| **Python (3.15.2)** (`python`) | Optional — re-run `pcb/generate_pcb.py` to regenerate KiCad PCB/schematic files | **Installed** |
| **Git (2.55.0)** (`git`) | Clone and manage this repository | **Installed** |
| **.NET SDK** (`dotnet`) | Optional — C#/.NET tooling | **Installed** |
| **RISC-V 32-bit C Compiler** (`riscv32-unknown-elf-gcc` or LLVM with `riscv32` target) | Optional — only needed if you edit `sw/snake.c` or `sw/start.s` and rebuild `sw/snake.hex` (current `clang`/`llc` 23.1.3 on `PATH` does **not** include the `riscv32` target) | **Missing** |
| **C# Windows Forms Compiler** (`csc.exe`) | Optional — only needed if you edit `sw/pixel_monitor.cs` and rebuild `sw/pixel_monitor.exe` (Windows includes `csc.exe` under `.NET Framework`, though it is not on `PATH`) | **Not on PATH** |
| **GitHub CLI** (`gh`) | Optional — create/manage GitHub repositories from the command line | **Missing** |

> **Note:** Prebuilt `sw/snake.hex`, `sw/pixel_monitor.exe`, and `riscv_processor.bit` are included in Git so you can run the simulation or flash an Artix-7 board without installing a RISC-V compiler.

---

## 2. Where to Get the Tools (When Re-Downloading Later)

### Required to Run Simulation & FPGA Build
- **AMD Vivado Design Suite (2026.2 or compatible)**
  - Download from AMD's official website (requires an AMD account login; large multi-gigabyte installer).
  - Used by `launch_game.bat`, `create_vivado_project.tcl`, `build_bitstream.tcl`, and `export_schematic.tcl`.

### Optional (Only Needed If Modifying Those Parts)
- **RISC-V 32-bit Bare-Metal Toolchain** *(only if editing `sw/snake.c` or `sw/start.s`)*:
  - Install either `riscv32-unknown-elf-gcc` (xPack GNU RISC-V Embedded GCC) or an LLVM/Clang build that includes the `riscv32` backend (`llc` + `ld.lld` + `llvm-objcopy`).
  - Target architecture is pure `rv32i` (no `M` multiply or `C` compressed extensions), linked with `sw/linker.ld`.
- **KiCad 10+** *(only if editing `pcb/riscv_retro_console.*`)*:
  - Download from `kicad.org` (or `winget install KiCad.KiCad`).
- **Python 3** *(only if re-running `pcb/generate_pcb.py`)*:
  - Uses only Python's built-in `os` and `uuid` modules (no `pip` packages needed).
- **Windows .NET Framework `csc.exe`** *(only if editing `sw/pixel_monitor.cs`)*:
  - Built into Windows under the `.NET Framework` installation folder (uses `System.Windows.Forms` and `System.Drawing`), or build via `dotnet`/Visual Studio Build Tools.
