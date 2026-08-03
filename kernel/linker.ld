ENTRY(_start)

SECTIONS
{
    . = 0x40080000;

    .text : {
        KEEP(*(.text.boot))
    }

    /* VBAR_EL1 requires the vector table base to be 2 KiB (0x800) aligned. */
    .text.vectors ALIGN(0x800) : {
        KEEP(*(.text.vectors))
    }

    .text.rest : {
        *(.text*)
    }

    .rodata : {
        *(.rodata*)
    }

    .data : {
        *(.data*)
    }

    .bss (NOLOAD) : {
        . = ALIGN(16);
        __bss_start = .;
        *(.bss*)
        *(COMMON)
        __bss_end = .;
    }

    . = ALIGN(16);
    . += 0x4000; /* 16 KiB boot stack */
    stack_top = .;
}
