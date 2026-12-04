---
paths:
  - "**/*.swift"
---

# Swift conventions

- **Build settings.** Swift 6 language mode with:
  - `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor`;
  - approachable concurrency;
  - `MemberImportVisibility`, so import what you use (`OSLog`, `Combine`).
- **iOS 16 floor.** Use `ObservableObject` + `@Published`, not `@Observable`. Gate iOS 17+ and iOS 26 APIs with `#available` and ship a fallback that looks intentional.
- **Style.**
  - Prefer `let`, value types and `guard` for early exits.
  - No force unwrapping outside tests.
  - Organise with `// MARK: -`.
- **Tools.** SwiftFormat formats (`.swiftformat`) and SwiftLint lints (`.swiftlint.yml`). The `format-swift` hook runs both on every edited file, so never hand-format against them.
- **Comments.** Doc comments explain why and reference the spec. They don't narrate the code.
