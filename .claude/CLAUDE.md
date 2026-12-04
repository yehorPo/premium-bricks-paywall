# Premium Bricks: project context for Claude Code

This is a job-application test task: a SwiftUI subscription paywall for "Premium Bricks", a LEGO-crate subscription, built from the employer's Figma file. It's one screen, every state must be reachable, purchase and restore are stubs (no StoreKit), and there are no third-party dependencies.

## Hard constraints
- iOS 16.0+, Xcode 26+, Swift 6 language mode. Anything newer than iOS 16 needs an `#available` gate and a fallback: Liquid Glass is iOS 26, `symbolEffect` is iOS 17.
- No third-party packages in the app. Dev tooling (SwiftLint, SwiftFormat, argent) stays outside the build.
- The paywall is the first screen at launch. Never put anything in front of it.
- Light appearance only (`UIUserInterfaceStyle = Light`), because the hero artwork has no dark variant. Colour tokens still carry dark values.
- Don't commit or push unless asked.

## Map
| Path | Contents |
|---|---|
| `PremiumBricks/App` | `@main`, `CompositionRoot`, `AppCoordinator` (root navigation), launch arguments |
| `PremiumBricks/Core` | The hand-written DI container (`DependencyContainer`, `Resolver`, `Assembly`), logging, utilities |
| `PremiumBricks/Services` | Protocols and stubs for purchases, analytics, haptics and legal links |
| `PremiumBricks/Features/Paywall` | `Model`, `ViewModel` (state and intents), `View` (design-system composition), `Coordinator` (flow, module builder, assembly) |
| `PremiumBricks/Debug` | The shake-to-open debug menu (DEBUG only), which switches stub scenarios at runtime |
| `Packages/DesignSystem` | Tokens, components, Liquid Glass, overlays and the gallery |
| `PremiumBricksTests`, `PremiumBricksUITests` | Swift Testing unit tests and XCTest UI tests. `PremiumBricks.xctestplan` runs everything |

## Architecture rules
- **MVVM + Coordinators.**
  - Views render state and forward intents.
  - View models own presentation logic and never import SwiftUI, UIKit or DesignSystem.
  - Coordinators own navigation. A view model reaches its coordinator through `PaywallRouting`, held weakly.
- **Dependencies.** Register them in `Assembly` types. Only factories and the composition root resolve them; features never call the container. A new service needs a protocol, an implementation, a registration and a test double.
- **State.** One `Equatable` value (`PaywallViewState`). Overlays are domain values (`PaywallOverlay`) that the view layer maps to design-system overlays (`PaywallOverlay+DesignSystem.swift`).
- **Design system only.** Every visual element comes from the design system's tokens and components. Feature code never uses raw colours, fonts or numeric paddings.

## Commands
```sh
xcodebuild test -project PremiumBricks.xcodeproj -scheme PremiumBricks \
  -destination 'platform=iOS Simulator,name=iPhone 17' -parallel-testing-enabled NO   # serial: parallel runs clone the simulator
# Without OS=<version> xcodebuild searches only the newest runtime; the iPhone 16e (390 pt, like Figma) needs OS=26.x here
swiftformat . && swiftlint --strict
```

## Reaching states
- **Launch arguments:**
  - `-PBProductsScenario success|failure`
  - `-PBPurchaseScenario success|pending|cancelled|failure|notAllowed`
  - `-PBRestoreScenario success|nothingToRestore|failure`
  - `-PBLatency instant|realistic|slow`
- **Debug menu** (Debug builds only): shake the device (⌃⌘Z in Simulator) to change scenarios, restart the paywall or open the design-system gallery.

## Workflow
- **Hooks.** After every edit:
  - `format-swift` formats and lints the Swift file you changed;
  - `ds-guard` rejects raw styling in feature code.
  - Fix what they report before moving on.
- **Rules.** The files in `.claude/rules/` (architecture, design system, testing, Swift) load by path.
- **Skills:** `add-paywall-state`, `create-ds-component`, `scaffold-feature`, `figma-to-tokens`, `verify-on-simulator`.
- **Agents:**
  - `test-engineer` writes and runs tests;
  - `architecture-reviewer` and `design-system-guardian` review a diff, read-only;
  - `simulator-qa` proves UI changes on a simulator.
- **Done means:**
  - the full test plan passes serially;
  - `swiftlint --strict` is clean;
  - UI changes are verified on a simulator: screenshots and the VoiceOver tree.

## Lessons learned (read before touching UI)
- **Text styles.** Use `DSText` or `dsTextStyle`, never `.font` alone. SwiftUI renders text at the font's natural line height, so plain fonts drift about 2 pt per line from Figma.
- **New paywall flow.** It needs a fresh view identity (`.id(route.id)` in `AppCoordinatorView`). Otherwise `.task` never starts the new view model.
- **Accessibility checks.** The XCUITest tree is not what VoiceOver reads: it lists hidden elements that carry identifiers.
  - Verify VoiceOver with the native accessibility tree (argent's `native-describe-screen`) or Accessibility Inspector.
  - In UI tests, assert behaviour instead.
- **Loading buttons.** A label faded out with `opacity(0)` disappears from accessibility. Loading buttons keep their title through `dsLoadingAccessibility`.
- **SourceKit noise.** Single-file "Cannot find type … in scope" diagnostics are indexing noise. `xcodebuild` is the source of truth.
