# HobbyKernel

A from-scratch hobby OS kernel. Low expectations, high fun — this is a learning project, not production software.

## Working conventions

- Claude does most of the implementation work; the user makes final design calls (target architecture, language, boot method, etc). Propose options, don't just decide and proceed on major forks.
- Always commit and push after meaningful changes — don't leave work sitting uncommitted.
- Commit author: **Tankun Sriket**. Commit co-author trailer: Anthropic's Claude (`Co-Authored-By: Claude <noreply@anthropic.com>`) — not the `gh`-authenticated GitHub account, which is a separate identity used only for repo operations.
- Use the `gh` CLI for GitHub operations (repo creation, pushes, PRs).
- License: Apache 2.0.

## Status

- Implementation language: **Zig for the kernel core, Rust for the OS surface above it** (decided 2026-08-03, revisable). Rust was the original pick for the kernel core too (its strict compiler diagnostics catch bugs at compile time, valuable for AI-driven implementation), then Zig was briefly added alongside it, but the two were consolidated to Zig-only for the kernel core: most of the kernel core is raw hardware-facing code (MMIO, interrupt stubs, boot shim) that lives in `unsafe` anyway, where Rust's ownership-checking advantage doesn't apply — so Zig alone avoids the C-ABI interop tax for no real safety loss. Rust's ownership checking still earns its keep on the OS surface, where more of the code is logic (not raw hardware access). Open to revisiting per-module if a piece of the kernel core turns out to be logic-heavy enough that Rust would help.
- Target architecture: **ARM64 (AArch64), targeting QEMU's `virt` machine** (decided 2026-08-03). No real hardware for now — QEMU `virt` gives a well-documented memory map/UART and fast iteration without needing a physical board.
- Boot method: **Custom bootloader** (decided 2026-08-03). Simpler than it sounds on ARM64: unlike x86 there's no real-mode BIOS legacy to negotiate — QEMU loads the kernel ELF directly and jumps to its entry point. Verified empirically (not assumed): with `-M virt -cpu cortex-a53` and no virtualization flag, QEMU boots straight into **EL1**, so the entry stub only needs to set up a stack and jump into the Zig kernel entry — no EL2→EL1 drop is needed for this configuration.
- First milestone reached (2026-08-03): a minimal Zig kernel builds, boots in QEMU, and prints its boot exception level + a hello-world message over the PL011 UART. See `kernel/` (`build.zig`, `linker.ld`, `src/start.zig`, `src/main.zig`). Run with `cd kernel && zig build run`.
- Second milestone reached (2026-08-03): AArch64 exception vector table installed (`kernel/src/vectors.zig`, `kernel/src/exceptions.zig`). `VBAR_EL1` points at a linker-aligned (2 KiB) vector table; each entry saves full register state and calls into a Zig handler that decodes `ESR_EL1`/`FAR_EL1`/`ELR_EL1` and prints a diagnostic instead of the CPU silently locking up. Verified empirically by deliberately faulting on an unmapped address and confirming the printed fault report matched (then removed the deliberate fault before committing). Handler is fatal-only for now (halts after printing) — no recovery/resumption yet.
