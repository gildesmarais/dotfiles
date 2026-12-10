---
name: typescript-dev
description: >-
  TypeScript/JavaScript deltas: named types over string/object soup, green ≠
  correct, one runtime truth for closed sets.
disable-model-invocation: true
---

# TypeScript Dev

**Stop:** apply `$dev` Shared prep first; skip if already read. Framework overlays (e.g. React Native) stay in project skills / `AGENTS.md`.

## Also earn `design` when

Wire types leaking past the adapter / parse-unwrap outside the transport edge / cache or form bags as live domain objects / check-then-act uniqueness across awaits / verified client unused beside hand transport.

## Docsets

Dash: **TypeScript** / **MDN** / **Node**; then `node_modules` types.

## Stable surfaces

Exported package/module types and published API contracts, unless `AGENTS.md` says otherwise.

## Stance

- **Named types with judgment.** Closed sets, domain types, precise records over bare `string` / `object` / `any` / `Record<string, unknown>` at module boundaries. No per-id brands or one-site generics. Plain shapes at rest (cache/wire/forms) are intentional; rehydrate at the read seam.
- **Green compile ≠ correct change.** `as`, `!`, and checker-silencing suppressions are failed surgical work: parse, narrow, or restructure. Suppressions need an owned reason + removal condition; bare `@ts-ignore` banned.
- **One runtime truth for a closed set.** No parallel hand interfaces, schemas, and guards that can disagree; infer/generate one direction, map at the boundary.

## Surgical posture

[`reference.md`](reference.md): boundary typing, dual compilers, schema ownership, Vitest/DOM testing.

## Compose routes

- React / Next performance → `vercel-react-best-practices` when installed.

Modern baseline: `satisfies`, `import type`, `using` (needs target/lib support), discriminated unions over flag bags, `unknown` over `any`.

## Non-goals

Type-level golf, default branded types, inventing ESLint rules (cite `AGENTS.md`), framework UI recipes.

## Handoff deltas

Boundary typing judgment when string/object/`any` appeared at a seam: named type, intentional plain-at-rest, or explicit deferral.
