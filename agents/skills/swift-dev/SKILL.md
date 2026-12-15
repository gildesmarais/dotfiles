---
name: swift-dev
description: >-
  Swift deltas: MainActor/@Observable, Swift Testing, SwiftUI/AppKit UI.
  Perf recipes in reference.md.
disable-model-invocation: true
---

# Swift Dev

**Stop:** apply `$dev` Shared prep first; skip if already read.

## Docsets

Dash: **Swift**, **Objective-C**, Apple API Reference as installed. Secondary: Apple docs.

## Deltas

- `@Observable` over Combine; Swift 6 mode with strict concurrency unless the repo pins otherwise; honest MainActor/background boundaries.
- Never nest `#require` inside `#require`; unwrap on separate lines — nested expansion fails to compile.
- Entrypoints: `xcodebuild`, `swift test`, project wrappers, Make targets.
- Foreign-exception / TLS / text-storage hardening: [`reference.md`](reference.md).

## Performance & allocation hygiene

Hot path → `$dev` `design` → `architecture` `performance` first; then [`reference.md`](reference.md).

## UI

SwiftUI, navigation, WidgetKit, AppKit bridges. Design or private-seam cases → `$dev` → `architecture`.

- Stay in SwiftUI until AppKit/UIKit is earned by a concrete gap. Ask before adding third-party UI kits.
- `NSViewRepresentable`/`UIViewRepresentable`: track focus via coordinator `lastFocusedField`; never spoof prior focus from native first-responder state.
- Outbound data mirroring stays unidirectional: no `.onChange` on properties updated by outbound text flushes.
- Persist via one non-reentrant trigger, not stacked `.onChange` modifiers.
- `@Observable` over `ObservableObject`, `NavigationStack`, `#Preview`, two-arg `.onChange`.
- Handoff adds: UI-layer impact, AppKit bridge touch, validation gaps.
