const uart = @import("uart.zig");
const exceptions = @import("exceptions.zig");

export fn kmain() callconv(.c) noreturn {
    var current_el: u64 = undefined;
    asm volatile ("mrs %[out], CurrentEL"
        : [out] "=r" (current_el),
    );
    const el = (current_el >> 2) & 0b11;
    uart.puts("EL");
    uart.putc('0' + @as(u8, @intCast(el)));
    uart.putc('\n');
    uart.puts("Hello from HobbyKernel!\n");

    exceptions.init();
    uart.puts("Exception vectors installed.\n");

    while (true) {
        asm volatile ("wfe");
    }
}
