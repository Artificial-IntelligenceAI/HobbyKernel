// Physical page frame allocator: a bitmap over 4 KiB frames spanning QEMU
// virt's RAM. Everything from the kernel's end (stack_top) to the end of RAM
// starts free; everything below that (the kernel image itself) stays marked
// used forever since we never track frames below stack_top.
const uart = @import("uart.zig");

pub const PAGE_SIZE: usize = 4096;

const RAM_BASE: usize = 0x40000000;
// Must match the `-m` size passed to QEMU in build.zig's run step.
const RAM_SIZE: usize = 128 * 1024 * 1024;
const RAM_END: usize = RAM_BASE + RAM_SIZE;
const TOTAL_FRAMES: usize = RAM_SIZE / PAGE_SIZE;
const BITMAP_WORDS: usize = TOTAL_FRAMES / 64;

extern const stack_top: u8;

// 1 = used, 0 = free. Start fully "used" so anything we never explicitly
// free (i.e. the kernel image and everything below it) stays unavailable.
var bitmap: [BITMAP_WORDS]u64 = [_]u64{0xFFFFFFFFFFFFFFFF} ** BITMAP_WORDS;
var free_count: usize = 0;

fn alignUp(addr: usize, alignment: usize) usize {
    return (addr + alignment - 1) & ~(alignment - 1);
}

fn setUsed(frame: usize) void {
    bitmap[frame / 64] |= (@as(u64, 1) << @intCast(frame % 64));
}

fn setFreeBit(frame: usize) void {
    bitmap[frame / 64] &= ~(@as(u64, 1) << @intCast(frame % 64));
}

fn isFree(frame: usize) bool {
    return (bitmap[frame / 64] & (@as(u64, 1) << @intCast(frame % 64))) == 0;
}

pub fn init() void {
    const kernel_end = alignUp(@intFromPtr(&stack_top), PAGE_SIZE);
    var addr = kernel_end;
    while (addr < RAM_END) : (addr += PAGE_SIZE) {
        setFreeBit((addr - RAM_BASE) / PAGE_SIZE);
        free_count += 1;
    }
}

pub fn alloc() ?usize {
    var i: usize = 0;
    while (i < TOTAL_FRAMES) : (i += 1) {
        if (isFree(i)) {
            setUsed(i);
            free_count -= 1;
            return RAM_BASE + i * PAGE_SIZE;
        }
    }
    return null;
}

pub fn free(addr: usize) void {
    const frame = (addr - RAM_BASE) / PAGE_SIZE;
    setFreeBit(frame);
    free_count += 1;
}

pub fn freeFrames() usize {
    return free_count;
}
