const uart = @import("uart.zig");

// Force the vector table to be linked in even though nothing else imports it.
comptime {
    _ = @import("vectors.zig");
}

extern fn vector_table() void;

pub fn init() void {
    const addr = @intFromPtr(&vector_table);
    asm volatile ("msr vbar_el1, %[addr]"
        :
        : [addr] "r" (addr),
    );
}

const exception_names = [_][]const u8{ "synchronous", "IRQ", "FIQ", "SError" };

export fn handleException(exc_type: u64, ctx: *anyopaque) callconv(.c) noreturn {
    _ = ctx;

    var esr: u64 = undefined;
    var far: u64 = undefined;
    var elr: u64 = undefined;
    asm volatile ("mrs %[out], ESR_EL1"
        : [out] "=r" (esr),
    );
    asm volatile ("mrs %[out], FAR_EL1"
        : [out] "=r" (far),
    );
    asm volatile ("mrs %[out], ELR_EL1"
        : [out] "=r" (elr),
    );

    uart.puts("\n!!! unhandled exception: ");
    uart.puts(exception_names[exc_type]);
    uart.puts(" !!!\nESR_EL1: ");
    uart.putHex(esr);
    uart.puts("\nFAR_EL1: ");
    uart.putHex(far);
    uart.puts("\nELR_EL1: ");
    uart.putHex(elr);
    uart.puts("\n");

    while (true) {
        asm volatile ("wfe");
    }
}
