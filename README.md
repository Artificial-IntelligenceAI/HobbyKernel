# HobbyKernel

A hobby operating system kernel, built from scratch for fun and learning. No promises it'll do anything useful.

## Status

The kernel core is Zig, the OS surface above it is Rust, targeting ARM64 (AArch64) on QEMU's `virt` machine, with a custom bootloader. It boots, prints its exception level and a hello-world message, installs an exception vector table that reports unhandled faults instead of silently hanging, and has a physical page frame allocator (alloc/free over a 128 MiB bitmap).

## Building and running

Requires [Zig](https://ziglang.org/) 0.16+ and `qemu-system-aarch64` (e.g. `brew install qemu`).

```sh
cd kernel
zig build run
```

Exit QEMU with `Ctrl-A` then `X`.

## License

Apache License 2.0 — see [LICENSE](LICENSE).
