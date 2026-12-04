---
name: scaffold-feature
description: Scaffolds a new screen or flow in the MVVM + Coordinators architecture, with its model, view model, view, coordinator, module builder, DI assembly and tests, and wires it into the composition root and the app coordinator. Use when adding a screen or flow beyond the paywall.
---

# Scaffold a feature

Use `Features/Paywall` as the reference implementation. The project uses synchronized folders, so new files under `PremiumBricks/` join the app target automatically.

## Layout: `PremiumBricks/Features/<Feature>/`
| Folder | Contents |
|---|---|
| `Model/` | `nonisolated` value types and a `<Feature>Strings` enum (`String(localized:defaultValue:comment:)`) |
| `ViewModel/` | `<Feature>ViewState`: one `Equatable` value. `<Feature>ViewModel`: `final class`, `ObservableObject`, `@Published private(set) var state`, async intents, services through `init`, `weak var router: (any <Feature>Routing)?`. Imports Foundation, Combine and OSLog only |
| `View/` | Renders state and forwards intents. Built from the design system only. `<Feature>AccessibilityID` for UI tests |
| `Coordinator/` | `<Feature>Routing` protocol. `<Feature>Coordinator` owns sheets and the `onFinish` result. `<Feature>FlowView` hosts the screen and its sheets. `<Feature>ModuleBuilding` and `<Feature>CoordinatorMaking` protocols with their implementations. `<Feature>Assembly: Assembly` registers them |

## Wiring
1. Add `<Feature>Assembly()` to the list in `CompositionRoot` (`App/PremiumBricksApp.swift`).
2. Give the screen a case in `AppCoordinator.Route`, and a branch in `AppCoordinatorView`. A screen that starts work in `.task` also needs `.id(route.id)`, so that each new flow starts its view model.
3. A new service follows `.claude/rules/architecture.md`: a protocol, an implementation, a registration in `ServicesAssembly` and a test double.

## Tests
- `<Feature>ViewModelTests`: every intent, plus its in-flight states through `AsyncGate`.
- Coordinator tests: routing, sheets and the finish result.
- Extend `CompositionRootTests` so the new graph resolves.
- A UI test for every flow a user can see.

## Done when
- The full test plan passes serially.
- `swiftlint --strict` passes.
- The `architecture-reviewer` agent has no findings.
- The UI is verified with `verify-on-simulator`.
