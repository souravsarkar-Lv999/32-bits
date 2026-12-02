# Setup & Recovery Notes (`32-bits`)

Quick guide to what lives where in this repository and what to do after cloning it fresh from GitHub.

---

## 1. Where Everything Lives

- `rtl/` — SystemVerilog source files for the 32-bit RV32I RISC-V SoC (`alu.sv`, `regfile.sv`, `control_unit.sv`, `riscv_core.sv`, `ram.sv`, `framebuffer.sv`, `io_controller.sv`, `bus_interconnect.sv`, `riscv_top.sv`, `board_top.sv`).
- `sim/` — Vivado testbenches (`live_cosim_tb.sv`, `snake_game_tb.sv`, unit testbenches) and waveform view config (`live_waves.wcfg`, `gui_auto_run.tcl`).
- `constraints/` — Artix-7 (`xc7a35tcpg236-1`) pin constraints (`riscv_board.xdc` for physical VGA + buttons, `riscv_top.xdc` for internal SoC pins).
- `sw/` — Bare-metal Snake game (`snake.c`, `start.s`, `linker.ld`), compiled boot image (`snake.hex`), and the Windows co-simulation screen/keyboard bridge (`pixel_monitor.cs`, `pixel_monitor.exe`).
- `pcb/` — KiCad 10 schematic, 2-layer PCB layout, manufacturing Gerbers (`gerbers/`), BOM markdown guides (`BOM_custom_pcb.md`, `BOM_fpga_boards.md`), renders, PDFs, and generator script (`generate_pcb.py`).
- Root files:
  - `riscv_32bit.xpr` — Vivado project file (uses relative `$PPRDIR/rtl/...` paths; does not include `sim/live_cosim_tb.sv`).
  - `riscv_processor.bit` — Ready-to-flash Artix-7 FPGA bitstream.
  - `launch_game.bat` — Starts `sw/pixel_monitor.exe` and Vivado `xsim` live co-simulation together.
  - `create_vivado_project.tcl`, `build_bitstream.tcl`, `export_schematic.tcl` — Vivado Tcl automation scripts.
  - `GOAL.txt`, `REQUIREMENTS.md`, `SETUP_NOTES.md`, `mermaid-diagram.svg`, `schematic.pdf` — Project overview, requirements, and architecture files.

---

## 2. What Will Break on a Fresh Clone (And How to Fix It)

Generated folders (`xsim.dir/`, `vivado_project/`, `*.wdb`, logs) are excluded by `.gitignore`. After cloning from GitHub, check these items before running scripts:

### A. Build `xsim.dir\snake_sim_v2` Before Running `launch_game.bat`
`launch_game.bat` tries to run `xsim.bat snake_sim_v2`, which lives inside the ignored `xsim.dir/` folder. On a fresh clone, compile the simulation snapshot once from inside `32-bits/`:

```bat
xvlog -sv rtl/alu.sv rtl/regfile.sv rtl/control_unit.sv rtl/riscv_core.sv rtl/ram.sv rtl/framebuffer.sv rtl/io_controller.sv rtl/bus_interconnect.sv rtl/riscv_top.sv sim/live_cosim_tb.sv
xelab -top live_cosim_tb -s snake_sim_v2 -debug all
```

Then double-click `launch_game.bat` (keep the launcher window open while playing; `buttons.txt` and `frame_screen.txt` are created automatically at runtime).

### B. Hardcoded Paths in Scripts (Left Untouched for Now)
Several scripts still point to the original local paths and will fail if your folder path or Vivado version/location changes:

1. **`launch_game.bat`**
   - Hardcodes `C:\AMDDesignTools\2026.2\Vivado` (`PATH`, `XILINX_VIVADO`, `RDI_*`, and `xsim.bat`).
   - Update those lines if Vivado is installed elsewhere or on a different version.
2. **`create_vivado_project.tcl`**
   - Hardcodes `c:/Users/Sourav/GitHub/32-bits/...` for `proj_dir` (`vivado_project/`), `rtl/*.sv`, and `sim/live_cosim_tb.sv`.
   - Update to your cloned folder path before running `vivado -mode batch -source create_vivado_project.tcl`.
3. **`build_bitstream.tcl`**
   - Hardcodes `c:/Users/Sourav/GitHub/32-bits/...` for `rtl/*.sv`, `constraints/riscv_board.xdc`, and output `riscv_processor.bit`.
   - Update before running `vivado -mode batch -source build_bitstream.tcl`.
4. **`export_schematic.tcl`**
   - Hardcodes `c:/Users/Sourav/GitHub/32-bits/...` for `rtl/*.sv` and output `processor_circuit.pdf`.
   - Update before running `vivado -mode batch -source export_schematic.tcl`.

---

## 3. Rebuilding Software Outputs (Only If You Edit `sw/`)

- **Rebuilding `sw/pixel_monitor.exe`** from `sw/pixel_monitor.cs` (from a Windows Developer Command Prompt or .NET Framework `csc.exe`):
  ```bat
  csc.exe /target:winexe /out:sw\pixel_monitor.exe sw\pixel_monitor.cs
  ```
- **Rebuilding `sw/snake.hex`** from `sw/snake.c` + `sw/start.s`:
  - Requires a 32-bit RISC-V compiler targeting `rv32i` (no `M` or `C` extensions) linked with `sw/linker.ld` starting at `0x00000000`, converted into 32-bit ASCII hex words (one 8-hex-digit word per line) for `$readmemh("sw/snake.hex", mem)` in `rtl/ram.sv`.
