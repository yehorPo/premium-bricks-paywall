---
name: create-ds-component
description: Builds a new design-system component or token in Packages/DesignSystem from a Figma spec, with previews for every state, a gallery entry, accessibility and tests. Use whenever a feature needs a visual element the design system doesn't have yet. Feature code never styles anything itself.
---

# Create a design-system component

## 1. Check what exists
- Look in `Packages/DesignSystem/Sources/DesignSystem`:
  - `Tokens/`: `DSColor`, `DSMetrics` (`DSSpacing`, `DSRadius`, `DSSize`, `DSMotion`), `DSTypography` (`DSTextStyle`), `DSIconography` (`DSIcon`, `DSSymbol`, `DSTone`);
  - `Components/<Group>/`;
  - `Glass/`;
  - the gallery.
- Extend a component before you add a near-duplicate.

## 2. Spec
- Read sizes, spacing, radii, text styles, colours and every state from Figma (see `figma-to-tokens`).
- Map each value to a token. If one is missing, add it with a doc comment that names the Figma layer and value.
- Never put a literal inside a component body.

## 3. Implement `Components/<Group>/DS<Name>.swift`
- **API.** A `public struct DS<Name>: View` with a documented `init`. Configuration is plain values; actions are closures.
- **Styling.** Text goes through `DSText` or `.dsTextStyle(_:)`, colours through `DSColor`, and glass through `dsGlassSurface` or `DSGlassContainer`.
- **States.** Cover every state that applies (enabled, pressed, disabled, loading, selected, error). The size must not change between states, so nothing jumps.
- **Accessibility:**
  - one combined element with a complete label;
  - traits such as `.isSelected` and `.isHeader`;
  - decorative images use `Image(decorative:)`;
  - a loading button keeps its title (`dsLoadingAccessibility`);
  - hit targets are at least 44 pt.
- **Adaptivity:**
  - Dynamic Type grows the layout and never clips it.
  - Reduce Motion uses `DSMotion.reduced`.
  - Reduce Transparency is handled for glass and materials.
- **iOS 16 floor.** Gate newer APIs with `#available` and give each a deliberate fallback.
- **Strings.** Copy the component owns uses `Text("…", bundle: .module, comment:)`.

## 4. Previews and gallery
- Write a `#Preview` for each state, including one at an accessibility text size.
- Add a `section(...)` for the component to `Gallery/DSGalleryView.swift`. Reviewers and QA see it through the debug menu.

## 5. Tests and review
- Unit-test any logic (state derivation, maths, defaults) in `Packages/DesignSystem/Tests/DesignSystemTests`.
- Build and test with the full plan, or `-only-testing:DesignSystemTests`.
- Ask the `design-system-guardian` agent to review the diff.
