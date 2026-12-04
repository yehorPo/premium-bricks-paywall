---
name: add-paywall-state
description: Adds a new paywall outcome end to end, such as a purchase or restore result, an error or a loading variant. It covers the stub scenario, the view-model branch, the overlay mapping, reachability from the debug menu and launch arguments, and tests. Use when the paywall must show a state it can't reach today.
---

# Add a paywall state

Every state must be reachable from a running build and covered by tests. Work through these steps in order.

## 1. Model the outcome
- **What the service returns.**
  - A success-like result is a case of `PurchaseOutcome` or `RestoreOutcome` (`Services/Purchases/PurchaseService.swift`).
  - A failure is a `PurchaseError` case. Set `isRetryable` to `true` only if trying again can succeed.
- **What the screen shows.**
  - Feedback is a `PaywallOverlay` case (`Features/Paywall/ViewModel/PaywallViewState.swift`).
  - Inline content is a field on `PaywallViewState`.
  - Both stay `nonisolated` and `Equatable`.

## 2. Make the stub produce it
- Add a case to the matching enum in `Services/Purchases/PurchaseScenario.swift`: `ProductsScenario`, `PurchaseScenario` or `RestoreScenario`.
- Handle the case in `StubPurchaseService`.
- Nothing else is needed for reachability:
  - the debug menu's pickers list `allCases`;
  - `LaunchConfiguration` parses raw values, so `-PBPurchaseScenario <rawValue>` works at once.

## 3. View model
In `PaywallViewModel`, handle the outcome inside its intent (`purchase()` or `restorePurchases()`):
1. Set `state.overlay`.
2. Play the haptic that matches: success, warning or error.
3. Track an `AnalyticsEvent`. Add a case if none fits.

Keep `state.activity` and the re-entrancy guards consistent.

## 4. View
- Map the overlay to a `DSOverlay` in `Features/Paywall/View/PaywallOverlay+DesignSystem.swift`:
  - `.progress` for work in flight;
  - `.popup` for a blocking result;
  - `.toast` for non-blocking news.
- Add the copy to `PaywallStrings` with `String(localized: "paywall.<area>.<name>", defaultValue:, comment:)`.
- Take actions from `PaywallOverlayAction`. Offer retry only when `isRetryable` is true.
- If the design system can't present the state, run the `create-ds-component` skill first. Feature code never styles anything itself.

## 5. Tests (doubles live in `PremiumBricksTests/TestDoubles/TestDoubles.swift`)
- **`PaywallViewModelTests`:**
  - the outcome produces the right state, haptic and analytics, using `PurchaseServiceSpy`, `HapticsSpy` and `AnalyticsSpy`;
  - check the in-flight state with `AsyncGate`.
- **`PaywallOverlayMappingTests`:** the actions match, and so does the retry rule.
- **`StubPurchaseServiceTests`:** the new scenario produces the outcome.
- **`PaywallUITests`:** launch with `launch(purchase: "<rawValue>")` and assert what the user sees and can do.

## 6. Make it discoverable
- Add a disabled launch-argument preset to `PremiumBricks.xcodeproj/xcshareddata/xcschemes/PremiumBricks.xcscheme`.
- Add a row to the state table in `README.md`, and the value to the launch-argument list in `.claude/CLAUDE.md`.

## 7. Verify
- Run the full test plan serially (see `.claude/CLAUDE.md`).
- Run `verify-on-simulator` for the new state. Take a screenshot and check what VoiceOver reads with `native-describe-screen`.
