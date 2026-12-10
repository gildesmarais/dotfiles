---
name: rust-dev
description: >-
  Rust deltas: cargo validation, crate docsets, Criterion. Perf recipes in
  reference.md.
disable-model-invocation: true
---

# Rust Dev

**Stop:** apply `$dev` Shared prep first; skip if already read.

## Docsets

Dash: **Rust** / installed crates; then `cargo doc`.

## Stable surfaces

Crate public API (semver) and documented FFI boundaries, unless `AGENTS.md` says otherwise.

## Deltas

- Modern baseline: `let … else`, let chains (2024 edition), `?` over `match` on Result/Option, inline format args, `LazyLock` over `lazy_static`.
- Entrypoints: `cargo test`, `cargo clippy`, project wrappers, `mise exec --`, Make targets.
- Measured perf / hot path → `$dev` `design` → `architecture` `performance`; then [`reference.md`](reference.md).
