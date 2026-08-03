comptime {
    _ = @import("main.zig");
}

export fn _start() linksection(".text.boot") callconv(.naked) noreturn {
    asm volatile (
        \\ ldr x0, =stack_top
        \\ mov sp, x0
        \\ bl kmain
        \\ 1: wfe
        \\ b 1b
    );
}
