---
name: rust-dev
description: >-
  Rust deltas: edition 2024 baseline, cargo validation, Criterion; measured
  perf recipes in reference.md.
disable-model-invocation: true
---

# Rust Dev

**Stop:** apply `$dev` Shared prep first; skip if already read.

## Docsets

Dash: **Rust** and installed crates; then `cargo doc --open`.

## Edition 2024 baseline

- Let chains and `let … else` over nested `if let` / `match`; `?` over `match` on `Result`/`Option`; inline format args.
- `LazyLock` / `OnceLock` over `lazy_static` / `once_cell`; native `async fn` in traits over `async-trait`.
- `#[expect(lint)]` over `#[allow]`; lints in the workspace `[lints]` table.
- Gate: `cargo fmt --check`, `cargo clippy --all-targets -- -D warnings`, `cargo test` (`cargo nextest` when the repo uses it); project wrappers and `mise exec --` first.

## Measured perf

Hot path → `$dev` `design` → `architecture` `performance`; then [`reference.md`](reference.md).
