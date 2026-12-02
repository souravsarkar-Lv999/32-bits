/* ============================================================================
 * Linker Script: linker.ld
 * Description: Maps code and data into our 16 KB RAM starting at address 0x0
 * ============================================================================ */

OUTPUT_ARCH( "riscv" )
ENTRY( _start )

SECTIONS
{
  . = 0x00000000;
  
  .text : {
    *(.text.init)
    *(.text*)
  }

  .rodata : {
    *(.rodata*)
  }

  .data : {
    *(.data*)
  }

  .bss : {
    *(.bss*)
    *(COMMON)
  }

  _end = .;
}
