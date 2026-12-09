---
name: swiftui-dev
description: >-
  SwiftUI overlay: views, navigation, WidgetKit, and AppKit bridges.
disable-model-invocation: true
---

# SwiftUI Dev

**Stop:** apply `$dev` Shared prep first; skip if already read. Loaded with `swift-dev`; design or private-seam cases → `$dev` → `architecture`.

Scope: views, navigation, layout, WidgetKit, AppKit bridges, Transferable, presentation/chrome.

## Implementation deltas

- Stay in SwiftUI until AppKit/UIKit is earned by a concrete gap. Ask before adding third-party UI kits.
- `NSViewRepresentable`/`UIViewRepresentable`: track focus via coordinator `lastFocusedField`; never spoof prior focus from native first-responder state.
- Outbound data mirroring stays unidirectional: no `.onChange` on properties updated by outbound text flushes.
- Persist via one non-reentrant trigger, not stacked parallel `.onChange` modifiers.

- Modern baseline: when the declared version supports it (dev: Modernize touched code), `@Observable` (iOS 17+) over `ObservableObject`, `NavigationStack` over `NavigationView`, `#Preview` over `PreviewProvider`, `.onChange` two-arg form.

## Handoff deltas

UI-layer impact, AppKit bridge touch, optional-pack invocation status, validation gaps.
