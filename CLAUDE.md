# HobbyKernel

A from-scratch hobby OS kernel. Low expectations, high fun — this is a learning project, not production software.

## Working conventions

- Claude does most of the implementation work; the user makes final design calls (target architecture, language, boot method, etc). Propose options, don't just decide and proceed on major forks.
- Always commit and push after meaningful changes — don't leave work sitting uncommitted.
- Commit author: **Tankun Sriket**. Commit co-author trailer: Anthropic's Claude (`Co-Authored-By: Claude <noreply@anthropic.com>`) — not the `gh`-authenticated GitHub account, which is a separate identity used only for repo operations.
- Use the `gh` CLI for GitHub operations (repo creation, pushes, PRs).
- License: Apache 2.0.

## Status

- Implementation language: **Rust + Zig for the kernel core, Rust only for the OS surface above it** (decided 2026-08-01/03). Rust was chosen first for its strict, pedagogical compiler diagnostics — valuable for AI-driven implementation since it catches bugs at compile time instead of as silent runtime failures in QEMU. Zig was then added into the kernel core alongside Rust at the user's request (this is a "just for fun" project — breakage is fine). Wherever Zig and Rust code meet inside the kernel, they'll need to cross a C-ABI boundary (`extern "C"`) since neither language's native calling convention/type layout is compatible with the other. The specific split of which kernel modules are Zig vs. Rust is not yet decided — likely to shake out per-module as implementation starts.
- Target architecture: undecided.
- Boot method: undecided.
