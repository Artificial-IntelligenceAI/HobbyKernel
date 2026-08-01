# HobbyKernel

A from-scratch hobby OS kernel. Low expectations, high fun — this is a learning project, not production software.

## Working conventions

- Claude does most of the implementation work; the user makes final design calls (target architecture, language, boot method, etc). Propose options, don't just decide and proceed on major forks.
- Always commit and push after meaningful changes — don't leave work sitting uncommitted.
- Commit author: **Tankun Sriket**. Commit co-author trailer: Anthropic's Claude (`Co-Authored-By: Claude <noreply@anthropic.com>`) — not the `gh`-authenticated GitHub account, which is a separate identity used only for repo operations.
- Use the `gh` CLI for GitHub operations (repo creation, pushes, PRs).
- License: Apache 2.0.

## Status

- Implementation language: **Rust** (decided 2026-08-01). Reasoning: for AI-driven implementation, Rust's strict, pedagogical compiler diagnostics catch bugs at compile time instead of as silent runtime failures in QEMU — valuable given how expensive kernel bugs are to debug at runtime. Caveat: much of the actual kernel (MMIO, interrupt handlers, raw hardware access) will live in `unsafe` blocks where the borrow checker's guarantees don't apply.
- Target architecture: undecided.
- Boot method: undecided.
