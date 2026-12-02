# Setup and Build Guide

Instructions for running and rebuilding every part of the project after cloning from GitHub.

---

## 1. Run the Live Hardware Simulation (Windows)

Run `launch_game.bat` from the repository root:

```bat
launch_game.bat
```

What `launch_game.bat` does automatically:
1. Locates AMD Vivado (`PATH`, `XILINX_VIVADO`, `C:\AMDDesignTools\*`, or `C:\Xilinx\Vivado\*`).
2. Compiles `rtl/*.sv` and `sim/live_cosim_tb.sv` into `xsim.dir\snake_sim_v2` if not already built.
3. Initializes `buttons.txt` and `frame_screen.txt`.
4. Opens the `RISC-V Snake` display window (`sw\pixel_monitor.exe`) and starts Vivado Simulator with waveform tracking (`sim/live_waves.wcfg`).

**Controls:** Use `W`, `A`, `S`, `D` or the Arrow keys inside the `RISC-V Snake` window. After a wall or self-collision, press any direction key to restart.

---

## 2. Run Automated Testbenches (Command Line)

To run a testbench without the GUI (for example `sim/snake_game_tb.sv`), run these commands from the repository root:

```bat
xvlog -sv rtl/alu.sv rtl/regfile.sv rtl/control_unit.sv rtl/riscv_core.sv rtl/ram.sv rtl/framebuffer.sv rtl/io_controller.sv rtl/bus_interconnect.sv rtl/riscv_top.sv sim/snake_game_tb.sv
xelab -top snake_game_tb -s snake_test
xsim snake_test -R
```

Replace `sim/snake_game_tb.sv` and `snake_game_tb` with any other testbench in `sim/` (such as `phase3_tb`, `riscv_core_tb`, `alu_tb`, `regfile_tb`, `control_unit_tb`, or `screen_demo_tb`).

---

## 3. Vivado Project, Bitstream, and Schematic

All Tcl scripts resolve paths relative to their own folder location, so no manual path edits are needed. Note that Vivado requires the folder path to have no apostrophes (`'`) or special characters. Run from the repository root:

- **Create the full Vivado project** (places files in `vivado_project/`):
  ```bat
  vivado -mode batch -source create_vivado_project.tcl
  ```
- **Build the FPGA bitstream** (writes `riscv_processor.bit` for `xc7a35tcpg236-1`):
  ```bat
  vivado -mode batch -source build_bitstream.tcl
  ```
- **Export the RTL schematic** (writes `schematic.pdf`):
  ```bat
  vivado -mode batch -source export_schematic.tcl
  ```

You can also open `riscv_32bit.xpr` directly in Vivado to view or synthesize the RTL modules.

---

## 4. Rebuild Software Outputs (Optional)

- **Rebuild the display monitor (`sw/pixel_monitor.exe`):**
  Run from a Windows Developer Command Prompt or using `.NET Framework` `csc.exe`:
  ```bat
  csc.exe /target:winexe /out:sw\pixel_monitor.exe sw\pixel_monitor.cs
  ```
- **Rebuild the game machine code (`sw/snake.hex`):**
  Compile `sw/snake.c` for `rv32i` without standard libraries (`-nostdlib`), link at address `0x00000000` with `sw/linker.ld`, and convert the binary into 32-bit ASCII hex words (one 8-digit hex word per line) loaded by `$readmemh("sw/snake.hex", mem)` in `rtl/ram.sv`.
  - `sw/snake.c` includes its own `_start()` entry point jumping to `main_game()`.
  - `sw/start.s` provides an alternate minimal startup routine calling `main()`.

---

## 5. Regenerate Circuit Board Files (Optional)

To regenerate `pcb/riscv_retro_console.kicad_sch` and `pcb/riscv_retro_console.kicad_pcb` from Python:

```bat
python pcb/generate_pcb.py
```

Open `pcb/riscv_retro_console.kicad_pro` in KiCad 10 to inspect the layout, view 3D models, or re-export Gerber files to `pcb/gerbers/`.
