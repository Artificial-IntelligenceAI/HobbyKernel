# HobbyKernel

A hobby operating system kernel, built from scratch for fun and learning. No promises it'll do anything useful.

## Status

The kernel core is Zig, the OS surface above it is Rust, targeting ARM64 (AArch64) on QEMU's `virt` machine, with a custom bootloader. It currently boots and prints its exception level plus a hello-world message over the serial console — nothing more yet.

## Building and running

Requires [Zig](https://ziglang.org/) 0.16+ and `qemu-system-aarch64` (e.g. `brew install qemu`).

```sh
cd kernel
zig build run
```

Exit QEMU with `Ctrl-A` then `X`.

## License

Apache License 2.0 — see [LICENSE](LICENSE).
