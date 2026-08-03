// AArch64 exception vector table: 16 entries (4 exception types x 4 sources),
// each entry exactly 0x80 bytes, whole table 0x800-aligned (required by VBAR_EL1
// bits[10:0] == 0). The table itself is placed at a linker-guaranteed aligned
// address via the .text.vectors output section in linker.ld, so no in-function
// alignment padding is needed before the first entry.
export fn vector_table() linksection(".text.vectors") callconv(.naked) noreturn {
    asm volatile (
        \\// Current EL with SP0
        \\.balign 0x80
        \\ b sync_common
        \\.balign 0x80
        \\ b irq_common
        \\.balign 0x80
        \\ b fiq_common
        \\.balign 0x80
        \\ b serror_common
        \\
        \\// Current EL with SPx
        \\.balign 0x80
        \\ b sync_common
        \\.balign 0x80
        \\ b irq_common
        \\.balign 0x80
        \\ b fiq_common
        \\.balign 0x80
        \\ b serror_common
        \\
        \\// Lower EL using AArch64
        \\.balign 0x80
        \\ b sync_common
        \\.balign 0x80
        \\ b irq_common
        \\.balign 0x80
        \\ b fiq_common
        \\.balign 0x80
        \\ b serror_common
        \\
        \\// Lower EL using AArch32
        \\.balign 0x80
        \\ b sync_common
        \\.balign 0x80
        \\ b irq_common
        \\.balign 0x80
        \\ b fiq_common
        \\.balign 0x80
        \\ b serror_common
        \\
        \\.macro SAVE_CONTEXT
        \\ sub sp, sp, #272
        \\ stp x0, x1, [sp, #0]
        \\ stp x2, x3, [sp, #16]
        \\ stp x4, x5, [sp, #32]
        \\ stp x6, x7, [sp, #48]
        \\ stp x8, x9, [sp, #64]
        \\ stp x10, x11, [sp, #80]
        \\ stp x12, x13, [sp, #96]
        \\ stp x14, x15, [sp, #112]
        \\ stp x16, x17, [sp, #128]
        \\ stp x18, x19, [sp, #144]
        \\ stp x20, x21, [sp, #160]
        \\ stp x22, x23, [sp, #176]
        \\ stp x24, x25, [sp, #192]
        \\ stp x26, x27, [sp, #208]
        \\ stp x28, x29, [sp, #224]
        \\ mrs x1, elr_el1
        \\ stp x30, x1, [sp, #240]
        \\ mrs x1, spsr_el1
        \\ str x1, [sp, #256]
        \\.endm
        \\
        \\.macro RESTORE_CONTEXT
        \\ ldp x30, x1, [sp, #240]
        \\ msr elr_el1, x1
        \\ ldr x1, [sp, #256]
        \\ msr spsr_el1, x1
        \\ ldp x0, x1, [sp, #0]
        \\ ldp x2, x3, [sp, #16]
        \\ ldp x4, x5, [sp, #32]
        \\ ldp x6, x7, [sp, #48]
        \\ ldp x8, x9, [sp, #64]
        \\ ldp x10, x11, [sp, #80]
        \\ ldp x12, x13, [sp, #96]
        \\ ldp x14, x15, [sp, #112]
        \\ ldp x16, x17, [sp, #128]
        \\ ldp x18, x19, [sp, #144]
        \\ ldp x20, x21, [sp, #160]
        \\ ldp x22, x23, [sp, #176]
        \\ ldp x24, x25, [sp, #192]
        \\ ldp x26, x27, [sp, #208]
        \\ ldp x28, x29, [sp, #224]
        \\ add sp, sp, #272
        \\.endm
        \\
        \\sync_common:
        \\ SAVE_CONTEXT
        \\ mov x0, #0
        \\ mov x1, sp
        \\ bl handleException
        \\
        \\irq_common:
        \\ SAVE_CONTEXT
        \\ mov x0, #1
        \\ mov x1, sp
        \\ bl handleException
        \\
        \\fiq_common:
        \\ SAVE_CONTEXT
        \\ mov x0, #2
        \\ mov x1, sp
        \\ bl handleException
        \\
        \\serror_common:
        \\ SAVE_CONTEXT
        \\ mov x0, #3
        \\ mov x1, sp
        \\ bl handleException
    );
}
