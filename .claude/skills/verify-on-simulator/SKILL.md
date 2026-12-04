---
name: verify-on-simulator
description: Builds Premium Bricks, installs it on an iOS simulator and walks every paywall state with the argent MCP tools. It captures screenshots, checks what VoiceOver reads and can record a walkthrough video. Use after any UI change, and before calling a UI task done.
---

# Verify on the simulator

Read the `argent-device-interact` skill first.

Rules:
- Drive the simulator only through argent tools, never `xcrun simctl`.
- Before every tap, take coordinates from `describe`, or from the element tree the last action returned. Never take them from a screenshot.

## 1. Build and install
1. Run `list-devices` and use a booted iPhone. The iPhone 16e is 390 pt wide like the Figma frame.
2. Build:
   ```sh
   xcodebuild build -project PremiumBricks.xcodeproj -scheme PremiumBricks \
     -destination 'platform=iOS Simulator,id=<UDID>' -derivedDataPath <scratch>/dd
   ```
3. Install `<scratch>/dd/Build/Products/Debug-iphonesimulator/PremiumBricks.app` with `reinstall-app`.
4. Open it with `launch-app` (`com.example.premiumbricks`).

## 2. Switch scenarios
1. `shake` opens the debug menu, which is in Debug builds only.
2. Pick the Plans, Purchase, Restore and Latency scenarios.
3. Tap *Restart paywall*.

Choose `realistic` latency to see the in-flight states, and `instant` for speed. The state matrix is in `README.md`.

## 3. Walk each state
- Batch known steps with `run-sequence`, and gate each one with `await-ui-element`. Popups are matched by their text: the tree lists only leaf elements.
- Wait about 1 s after a shake, a sheet dismissal or a popup dismissal. Until the scrim has faded it swallows taps.
- For each state:
  - take a screenshot;
  - check that layout doesn't shift between states (compare the CTA frame);
  - check what VoiceOver reads with `native-describe-screen` (bundle id `com.example.premiumbricks`). The automation tree from `describe` also lists hidden elements that carry identifiers.

## 4. Evidence
- For a walkthrough, wrap the run in `screen-recording-start` / `screen-recording-stop`, and copy the file wherever the user wants it.
- Report a table: state → reached → matches the design → issues.

## 5. Recovery and cleanup
- If `describe` returns an empty tree after a reinstall, run `stop-all-simulator-servers` for that device, then `restart-app`.
- When you finish, run `stop-all-simulator-servers` with `devices: [<UDID>]`, never unscoped. Other agents may share the tool-server.
