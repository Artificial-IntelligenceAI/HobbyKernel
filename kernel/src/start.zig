comptime {
    _ = @import("main.zig");
}

export fn _start() linksection(".text.boot") callconv(.naked) noreturn {
    asm volatile (
        \\ ldr x0, =stack_top
        \\ mov sp, x0
        \\
        \\ // Enable FP/SIMD access at EL1 (CPACR_EL1.FPEN = 0b11): the
        \\ // compiler can emit NEON instructions for plain-looking code
        \\ // (array fills, etc), and those trap by default until this is set.
        \\ mov x0, #0x300000
        \\ msr cpacr_el1, x0
        \\ isb
        \\
        \\ bl kmain
        \\ 1: wfe
        \\ b 1b
    );
}
