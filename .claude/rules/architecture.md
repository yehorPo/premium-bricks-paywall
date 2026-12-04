---
paths:
  - "PremiumBricks/**/*.swift"
---

# Architecture (app target)

- **Layering.**
  - The chain is View → ViewModel → service protocol.
  - A view model gets its services through `init`. It never resolves from the container, and never imports SwiftUI, UIKit or DesignSystem.
- **Navigation.**
  - Navigation belongs to coordinators. A view model asks its router (`PaywallRouting`, held `weak`) to navigate.
  - Views observe coordinator state (`sheet`, `route`) and never present anything on their own.
- **Composition.**
  - Wiring happens in `Assembly` types, and `CompositionRoot` is the only caller of `require()`.
  - Features receive builders and factories, never the container. That rules out a service locator.
- **Isolation.**
  - Reference types default to `@MainActor` (the module's default isolation).
  - Domain types are `nonisolated` value types (`struct`/`enum`, `Equatable`).
- **Intents.** Intents are `async`, so tests can await them. Guard re-entrancy with state (`canPurchase`, `isBusy`), not with flags in views.
- **Errors.**
  - The view model normalises service errors to `PurchaseError`.
  - The UI picks the copy, and offers retry only when `isRetryable` says it can succeed.
- **New service.** A new third-party-facing service needs:
  - a protocol;
  - a stub or real implementation;
  - a registration in `ServicesAssembly`;
  - a test double in `TestDoubles.swift`;
  - coverage in `CompositionRootTests`.
- **Logging.** Log through `Log.<category>` (OSLog). Use `privacy: .public` only for values that carry no personal data.
