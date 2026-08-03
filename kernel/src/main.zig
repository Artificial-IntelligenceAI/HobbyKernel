const uart = @import("uart.zig");
const exceptions = @import("exceptions.zig");
const pmm = @import("pmm.zig");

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

    pmm.init();
    uart.puts("PMM initialized. Free frames: ");
    uart.putDec(pmm.freeFrames());
    uart.puts("\n");

    const frame_a = pmm.alloc().?;
    const frame_b = pmm.alloc().?;
    uart.puts("Allocated frame A: ");
    uart.putHex(frame_a);
    uart.puts("\nAllocated frame B: ");
    uart.putHex(frame_b);
    uart.puts("\nFree frames remaining: ");
    uart.putDec(pmm.freeFrames());
    uart.puts("\n");

    pmm.free(frame_a);
    const frame_c = pmm.alloc().?;
    uart.puts("Freed frame A, reallocated as frame C: ");
    uart.putHex(frame_c);
    uart.puts(if (frame_c == frame_a) " (matches A, reuse works)\n" else " (MISMATCH, reuse broken)\n");

    while (true) {
        asm volatile ("wfe");
    }
}
