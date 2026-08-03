const uart0: *volatile u8 = @ptrFromInt(0x09000000);

fn uartPutc(c: u8) void {
    uart0.* = c;
}

fn uartPuts(s: []const u8) void {
    for (s) |c| uartPutc(c);
}

export fn kmain() callconv(.c) noreturn {
    var current_el: u64 = undefined;
    asm volatile ("mrs %[out], CurrentEL"
        : [out] "=r" (current_el),
    );
    const el = (current_el >> 2) & 0b11;
    uartPutc('E');
    uartPutc('L');
    uartPutc('0' + @as(u8, @intCast(el)));
    uartPutc('\n');
    uartPuts("Hello from HobbyKernel!\n");
    while (true) {
        asm volatile ("wfe");
    }
}
