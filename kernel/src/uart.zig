const uart0: *volatile u8 = @ptrFromInt(0x09000000);

pub fn putc(c: u8) void {
    uart0.* = c;
}

pub fn puts(s: []const u8) void {
    for (s) |c| putc(c);
}

pub fn putHex(value: u64) void {
    puts("0x");
    var i: i32 = 60;
    while (i >= 0) : (i -= 4) {
        const shift: u6 = @intCast(i);
        const nibble: u8 = @intCast((value >> shift) & 0xf);
        const c: u8 = if (nibble < 10) '0' + nibble else 'a' + (nibble - 10);
        putc(c);
    }
}
