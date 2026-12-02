@echo off
cd /d "%~dp0"
title 32-Bit RISC-V Processor Game Launcher

echo =====================================================================
echo    32-Bit RISC-V Processor: Live Hardware Simulation and Snake Game
echo =====================================================================
echo.

:: Setup Vivado Environment
set "PATH=C:\AMDDesignTools\2026.2\Vivado\bin;C:\AMDDesignTools\2026.2\Vivado\lib\win64.o;%PATH%"
set "XILINX_VIVADO=C:\AMDDesignTools\2026.2\Vivado"
set "RDI_BINROOT=C:/AMDDesignTools/2026.2/Vivado/bin"
set "RDI_APPROOT=C:/AMDDesignTools/2026.2/Vivado"
set "RDI_BASEROOT=C:/AMDDesignTools/2026.2"

:: Ensure initial button state is neutral (0)
echo 0 > buttons.txt

:: Ensure screen buffer file exists
if not exist "frame_screen.txt" (
    echo. > frame_screen.txt
)

echo [1/2] Starting Retro Snake Game Window...
start "" sw\pixel_monitor.exe

echo [2/2] Starting Vivado Hardware Waveform Simulator...
start "" "C:\AMDDesignTools\2026.2\Vivado\bin\xsim.bat" snake_sim_v2 -gui -view sim/live_waves.wcfg -tclbatch sim/gui_auto_run.tcl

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
