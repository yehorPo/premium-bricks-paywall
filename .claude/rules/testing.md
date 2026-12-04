---
paths:
  - "PremiumBricksTests/**/*.swift"
  - "PremiumBricksUITests/**/*.swift"
  - "Packages/DesignSystem/Tests/**/*.swift"
---

# Testing

- **Frameworks.** Unit tests use Swift Testing (`@Test`, `#expect`, `#require`). UI tests use XCTest.
- **Names describe behaviour.** Write `failedLoadIsNotRetriedOnReappearance`, not `testLoad2`.
- **Doubles and fixtures** live in `PremiumBricksTests/TestDoubles/TestDoubles.swift`:
  - spies record calls, and stubs return canned results;
  - reuse the fixtures (`Entitlement.fixture()`, `SubscriptionProduct.fixture(...)`).
- **In-flight states.** Block the service with `AsyncGate`:
  1. start the intent in a `Task`;
  2. `await gate.untilReached()`;
  3. assert;
  4. `gate.open()`.
- **No timing.** Never sleep or assume timing. Inject `TaskSleeping` (`ImmediateSleeper`).
- **UI tests.**
  - Launch with `-PBLatency instant` plus scenario arguments, and query by `PaywallAccessibilityID`.
  - Assert behaviour, not accessibility. The automation tree lists hidden elements that carry identifiers, so it is not what VoiceOver reads.
- **Run serially** (`-parallel-testing-enabled NO`). A parallel run clones the simulator and shuts the original down.
- **Coverage for a new state:**
  - a view-model test;
  - a mapping test, if it shows feedback;
  - a UI test, if the user can see it.
