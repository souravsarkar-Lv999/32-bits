// ============================================================================
// File: start.s
// Description: Minimal bare-metal startup routine for our 32-bit RISC-V chip.
//              Initializes the stack pointer (sp) and calls main().
// ============================================================================

    .section .text.init
    .globl _start

_start:
    # Set stack pointer (sp) to top of 16 KB RAM (0x00003FF0)
    lui  sp, 4
    addi sp, sp, -16

    # Call the Snake game main()
    jal  ra, main

# Infinite loop if main ever returns
halt:
    jal  x0, halt
