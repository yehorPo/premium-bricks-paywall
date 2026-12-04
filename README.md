# Premium Bricks — subscription paywall

A SwiftUI build of the **Premium Bricks** paywall from the test-task Figma file. Premium Bricks is a LEGO-crate subscription with monthly and yearly plans. The paywall is the first screen at launch. Purchase, restore and the legal links are stubs, and every state can be reached from a running build.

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

Every visual element on screen comes from the package.

- **Tokens:** colours, spacing, radii, sizes, motion, icons and typography. Each text style pairs an Apple text style (so Dynamic Type works) with Figma's line height. SwiftUI renders text at the font's natural line height, which is about 2 pt shorter per line than Figma. `dsTextStyle` adds the missing leading, so line boxes match Figma and still scale with Dynamic Type.
- **Components:** `DSButton`, `DSLinkButton`, `DSCloseButton`, `DSPlanCard`, `DSRadioIndicator`, `DSBadge`, `DSFeatureList`, `DSSkeleton`, `DSStatusCard`, `DSHeroScrollLayout`, `DSText`.
- **Overlays:**
  - A feature describes its feedback as a value: `DSOverlay.progress`, `.popup` or `.toast`.
  - `dsOverlay` renders it, including transitions and Liquid Glass.
  - Blocking overlays hide the content below from VoiceOver, are modal and support the Escape gesture.
- **Liquid Glass (iOS 26):**
  - Surfaces use `glassEffect` inside a `GlassEffectContainer`.
  - `glassEffectID` morphs the restore HUD into its result popup.
  - Popup buttons use the `.glass` and `.glassProminent` styles, and the toast is interactive glass.
  - Before iOS 26 the surfaces fall back to `ultraThinMaterial` with a matched-geometry morph. Under Reduce Transparency they turn opaque.
- **Gallery:** Debug menu → *Design system gallery* shows every token and component, including live overlay demos.

The layout was checked against Figma on an iPhone 16e, which is 390 pt wide like the Figma frame. Element positions and heights are within 1 pt of the design.

## Assumptions: what was unclear

- **"Save 30%" doesn't match the prices.** $129.99 a year against 12 × $14.99 = $179.88 is a 27.7% saving. The badge is computed from the products and rounded down to "Save 27%", so the claim is never overstated.
- **Default plan:** Monthly, as in the first Figma frame. The CTA follows the selected plan: "Start Free Trial" for monthly (it has a 7-day trial) and "Continue" for yearly.
- **Close button:** the Figma frame includes a 54 pt status bar. The button is pinned to the safe area instead, so it sits just below the status bar on every device.
- **Prices:** the stub products are in USD. With StoreKit, `Product.displayPrice` would localise them.
- **Legal links:**
  - Terms of Use opens Apple's standard EULA, which is the usual choice for auto-renewable subscriptions.
  - Privacy Policy opens an `example.com` placeholder, because a privacy policy is specific to the product.
- **After the paywall:** a placeholder home screen (free or premium) gives purchase and close a visible outcome. "See Premium Plans" brings the paywall back.
- **Light appearance only.**
  - The Figma file is light-only, and the hero artwork has its light background baked in.
  - The app therefore opts out of dark mode (`UIUserInterfaceStyle = Light`).
  - The colour tokens already carry dark values, ready for when the artwork gets a dark variant.
- Portrait iPhone only, like the Figma frames. The stub keeps entitlements in memory for the session. The debug menu is compiled into Debug builds only.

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

I built this with Claude Code as a pair programmer. The workspace it ran in is committed under `.claude/` and described at the end of this section.

**Delegated to the AI:**
- the scaffolding of the architecture and the DI container
- the design-system components and the tests
- reading the Figma specs into tokens
- driving the iOS simulator to check every state and record the walkthrough
- the first drafts of this README

**Checked against the running app, not taken on trust:**
- Every state in the table above was walked on an iOS 26 simulator and recorded on video.
- The layout was measured against the Figma frame.
- What VoiceOver reads was checked through the native accessibility tree.
- Each fix below was confirmed with the same measurement or test that exposed the problem.

**Where the AI got it wrong, and how it was caught:**
- **Line heights.** The first version used plain fonts, so text came out about 2 pt shorter per line than Figma and the whole screen drifted. Measuring the simulator layout against Figma exposed it. The `DSTextStyle` line-height model fixed it.
- **Restarting the paywall.** "Restart paywall" hung on the skeleton, because SwiftUI reused the old view and its `.task` never started the new view model. Fixed with an explicit view identity and a `start()` that resumes a cancelled load. Both have tests.
- **Dead-end retry.** Restricted payments offered "Try Again", which could never succeed. `PurchaseError.isRetryable` now decides when retry is offered.
- **Accessibility assumptions.** The first UI tests assumed the XCUITest tree is what VoiceOver reads. On iOS 26 it isn't: it also lists hidden elements that carry identifiers. Checking the native accessibility tree instead found a real bug: a loading button lost its title and was read as "1, button". Buttons now keep their title and report "In progress" while loading.
- **Layout shift.** The error card overflowed the space it reserves by about 3 pt and pushed the CTA down. This was caught on the simulator.
- **Dark mode.** The colour tokens adapt to dark mode, but the hero artwork doesn't. In dark mode the title disappeared into the artwork's light background. Switching the simulator to dark during the final check exposed it.

### The AI workspace (`.claude/`)

The setup Claude Code worked in is committed, so it can be reviewed and reused for the next feature.

| Path | What it does |
|---|---|
| `.claude/CLAUDE.md` | Project context: constraints, architecture rules, commands, how to reach each state, and lessons learned during the build |
| `.claude/rules/` | Architecture, design-system, testing and Swift rules. Each loads only when Claude works on the files it covers |
| `.claude/skills/` | Step-by-step procedures: `add-paywall-state`, `create-ds-component`, `scaffold-feature`, `figma-to-tokens`, `verify-on-simulator` |
| `.claude/agents/` | Subagents with narrow briefs: two read-only reviewers (`architecture-reviewer`, `design-system-guardian`), plus `test-engineer` and `simulator-qa` |
| `.claude/settings.json`, `.claude/hooks/` | After each edit, SwiftFormat and SwiftLint run on the changed Swift file, and `ds-guard` rejects raw colours, fonts and layout numbers in feature code. Commits and pushes ask first. Force pushes and `git reset --hard` are denied |
| `.mcp.json` | The argent MCP server (`@swmansion/argent`), which drives the iOS simulator |

Personal settings (`.claude/settings.local.json`) stay out of the repo.

## Next steps

- **StoreKit 2 `PurchaseService`:**
  - load products with `Product.products(for:)`;
  - buy with `purchase()` and verify the transaction;
  - restore with `AppStore.sync()` and `Transaction.currentEntitlements`;
  - listen to `Transaction.updates`.
- **String Catalog.** Every string already has a stable key and an English default.
- **Dark mode.** Add dark hero artwork, then turn dark mode back on.
- **Snapshot tests** for the design-system components across text sizes.
