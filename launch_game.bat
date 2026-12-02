@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title 32-Bit RISC-V Processor Game Launcher

echo =====================================================================
echo    32-Bit RISC-V Processor: Live Hardware Simulation and Snake Game
echo =====================================================================
echo.

:: Locate Vivado (1. PATH, 2. XILINX_VIVADO, 3. Standard install folders)
set "XSIM_BAT="
for %%I in (xsim.bat) do set "XSIM_BAT=%%~$PATH:I"

if not defined XSIM_BAT if defined XILINX_VIVADO (
    if exist "%XILINX_VIVADO%\bin\xsim.bat" set "XSIM_BAT=%XILINX_VIVADO%\bin\xsim.bat"
)

if not defined XSIM_BAT (
    for /d %%D in ("C:\AMDDesignTools\*") do (
        if exist "%%~fD\Vivado\bin\xsim.bat" set "XSIM_BAT=%%~fD\Vivado\bin\xsim.bat"
    )
)

if not defined XSIM_BAT (
    for /d %%D in ("C:\Xilinx\Vivado\*") do (
        if exist "%%~fD\bin\xsim.bat" set "XSIM_BAT=%%~fD\bin\xsim.bat"
    )
)

if not defined XSIM_BAT (
    echo [ERROR] AMD Vivado ^(xsim.bat^) was not found.
    echo         Install AMD Vivado or add Vivado\bin to your PATH.
    pause
    exit /b 1
)

for %%I in ("%XSIM_BAT%") do set "VIVADO_BIN=%%~dpI"
set "VIVADO_BIN=%VIVADO_BIN:~0,-1%"
for %%I in ("%VIVADO_BIN%\..") do set "XILINX_VIVADO=%%~fI"

set "PATH=%VIVADO_BIN%;%XILINX_VIVADO%\lib\win64.o;%PATH%"

:: Verify GUI display window exists
if not exist "sw\pixel_monitor.exe" (
    echo [ERROR] Missing sw\pixel_monitor.exe.
    echo         Rebuild it from sw\pixel_monitor.cs using csc.exe.
    pause
    exit /b 1
)

:: Build simulation snapshot automatically if missing (e.g. fresh Git clone)
if not exist "xsim.dir\snake_sim_v2\xsimk.exe" (
    echo [0/2] Simulation snapshot not found. Compiling RTL with xvlog + xelab...
    call "%VIVADO_BIN%\xvlog.bat" -sv ^
        rtl/alu.sv rtl/regfile.sv rtl/control_unit.sv rtl/riscv_core.sv ^
        rtl/ram.sv rtl/framebuffer.sv rtl/io_controller.sv ^
        rtl/bus_interconnect.sv rtl/riscv_top.sv sim/live_cosim_tb.sv
    if errorlevel 1 (
        echo [ERROR] xvlog compilation failed.
        pause
        exit /b 1
    )
    call "%VIVADO_BIN%\xelab.bat" -top live_cosim_tb -s snake_sim_v2 -debug all
    if errorlevel 1 (
        echo [ERROR] xelab elaboration failed.
        pause
        exit /b 1
    )
    echo.
)

:: Ensure initial button state is neutral (0)
echo 0 > buttons.txt

:: Ensure screen buffer file exists
if not exist "frame_screen.txt" (
    echo. > frame_screen.txt
)

echo [1/2] Starting Snake Game Window...
start "" "sw\pixel_monitor.exe"

echo [2/2] Starting Vivado Hardware Waveform Simulator...
start "" "%XSIM_BAT%" snake_sim_v2 -gui -view sim/live_waves.wcfg -tclbatch sim/gui_auto_run.tcl

echo.
echo =====================================================================
echo   SIMULATION AND GAME ARE RUNNING!
echo   - Play in the 'RISC-V Snake' window using W, S, A, D or Arrow keys.
echo   - Watch the PC, Registers, and Memory write LIVE inside Vivado!
echo   - Press any of W, S, A, D to restart if you hit a wall.
echo =====================================================================
echo.
echo Leave this window open while playing. Press any key to exit launcher.
pause >nul
