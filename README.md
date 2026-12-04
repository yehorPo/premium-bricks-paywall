# Premium Bricks — subscription paywall

| | |
|---|---|
| Platform | iOS 16.0+, iPhone, portrait. Liquid Glass on iOS 26, material fallbacks below |
| Toolchain | Xcode 26+, Swift 6 language mode |
| Dependencies | None. The design system is a local Swift package in this repo |
| Tests | 73 app unit tests and 10 design-system tests (Swift Testing), 11 UI tests (XCTest) |

## Running

1. Open `PremiumBricks.xcodeproj`, choose the **PremiumBricks** scheme and an iPhone simulator, then Run.
2. Run the tests with ⌘U, or from the command line:

   ```sh
   xcodebuild test -project PremiumBricks.xcodeproj -scheme PremiumBricks \
     -destination 'platform=iOS Simulator,name=iPhone 17' -parallel-testing-enabled NO
   ```

   Any iPhone simulator works. Without an `OS=` value, xcodebuild searches only the newest installed iOS runtime. Add one, for example `,OS=26.5`, to target an older runtime.

   The tests run serially because parallel UI testing clones the simulator and shuts the original down.

## Reaching every state

The stub store answers according to a scenario. There are two ways to switch scenarios:

- **Debug menu** (Debug builds only). Shake the device (⌃⌘Z in Simulator). From there you can change the Plans, Purchase, Restore and Latency scenarios, restart the paywall, or open the design-system gallery.
- **Launch arguments.** The scheme has presets under *Edit Scheme → Run → Arguments*. The UI tests use the same arguments.

| State | How to reach it | What you see |
|---|---|---|
| Loading | Launch. Add `-PBLatency slow` to keep it on screen longer | Skeleton cards and a disabled CTA. Nothing shifts when the plans arrive |
| Loaded | Default | Monthly preselected. Yearly shows "Best value" |
| Plans failed | `-PBProductsScenario failure` | An inline status card with Try Again, in the space the cards occupy |
| Purchasing | Tap the CTA | A spinner in the CTA. The screen is locked |
| Purchase success | Default | A Liquid Glass popup, then the premium home screen |
| Pending (Ask to Buy) | `-PBPurchaseScenario pending` | A popup. The user stays on the paywall |
| Cancelled by the user | `-PBPurchaseScenario cancelled` | A non-blocking glass toast |
| Network failure | `-PBPurchaseScenario failure` | A popup with Try Again and Cancel |
| Payments restricted | `-PBPurchaseScenario notAllowed` | A popup with OK only, because retrying can't succeed |
| Restoring | Tap Restore Purchases | A glass HUD that morphs into the result popup |
| Restored | Default | A popup, then the premium home screen |
| Nothing to restore | `-PBRestoreScenario nothingToRestore` | A popup |
| Restore failure | `-PBRestoreScenario failure` | A popup with Try Again and Cancel |
| Terms / Privacy | Tap the links | An in-app Safari sheet |
| Closed | Tap ✕ | The free home screen with "See Premium Plans". It's the premium home screen if the session already bought or restored |

## Architecture

The app uses MVVM with Coordinators, a hand-written DI container and a design-system package.

```
PremiumBricksApp ─ CompositionRoot ─ DependencyContainer ◀─ ServicesAssembly, PaywallAssembly, AppAssembly
        │
        └─ AppCoordinator ─ route: .paywall(PaywallCoordinator) | .home(Membership)
                               │
                               └─ PaywallCoordinator ─ PaywallViewModel ─ PurchaseService ◀─ StubPurchaseService
                                  (sheet, finish)      (state, intents)    AnalyticsService, HapticsService, LegalLinks

PaywallView ─ DesignSystem package (tokens, components, Liquid Glass overlays)
```

Why it is built this way:

- **MVVM.** The screen is a pure function of one `Equatable` value, `PaywallViewState`. The view model's intents are `async`, so a test can await an operation and inspect the state before and after it. The view model imports neither SwiftUI nor the design system.
- **Coordinators.** Coordinators own navigation. The view model asks `PaywallRouting`, which it holds weakly, to open a legal document or to finish. `AppCoordinator` decides where the user lands, so the paywall knows nothing about what comes after it.
- **Custom DI** (`PremiumBricks/Core/DI`):
  - Registrations are keyed by type plus an optional name, with `transient` and `container` scopes.
  - Circular dependencies are detected and reported with the full chain, and errors are typed.
  - Assemblies group the registrations, and factories receive a read-only `Resolver`.
  - Only the composition root resolves. Features get builders and factories, never the container, so there is no service locator.
  - `CompositionRootTests` resolves the whole graph, so a wiring mistake fails the test run before it can stop the app.
- **Services behind protocols.** `PurchaseService` is shaped after StoreKit 2: `loadProducts`, `purchase` returning success, pending or userCancelled, and `restorePurchases`. Once a StoreKit 2 implementation exists, swapping it in for the stub is a one-line change in `ServicesAssembly`. Analytics logs to the console, and haptics are real.
- **iOS 16 floor.** The app uses `ObservableObject` rather than `@Observable`. iOS 17 and iOS 26 APIs sit behind `#available` checks with fallbacks. Swift 6 runs with MainActor default isolation, and domain values are `nonisolated` structs and enums.

### Design system (`Packages/DesignSystem`)

Every visual element comes from the package. It holds tokens (colours, spacing, typography with Figma line heights and Dynamic Type) and components. Overlays use Liquid Glass on iOS 26 and fall back to materials below. A gallery of all of it opens from the debug menu.

## Assumptions: what was unclear

- **"Save 30%" doesn't match the prices.** $129.99 a year is a 27.7% saving against 12 × $14.99, so the badge is computed from the products and shows "Save 27%".
- **Light appearance only.** The hero artwork has a light background baked in, so the app opts out of dark mode.
- **Legal links.** Terms opens Apple's standard EULA, and Privacy opens a placeholder URL.

## Testing

- **`PremiumBricksTests`** (Swift Testing) covers:
  - the DI container, the composition root and the launch configuration
  - the app and paywall coordinators, and the stub store
  - the plan factory: prices, savings rounding and trials
  - the view model: every flow, in-flight states (driven by an `AsyncGate` test double), cancellation and re-entrancy
  - the overlay mapping: retry is offered only for retryable errors
- **`DesignSystemTests`:** token maths, including Figma line heights at the default and accessibility text sizes.
- **`PremiumBricksUITests`:** every user-visible state through launch arguments, plus the VoiceOver labels of the plan cards and feature rows.
- **`PremiumBricks.xctestplan`** runs all three targets with code coverage.
- **SwiftLint** (`.swiftlint.yml`, passes `--strict`) and **SwiftFormat** (`.swiftformat`) are configured to match the code's style. Both pass.

## How AI was used

I built this with Claude Code as a pair programmer. The workspace it ran in is committed under `.claude/`.
