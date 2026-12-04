---
paths:
  - "PremiumBricks/Features/**/*.swift"
  - "Packages/DesignSystem/**/*.swift"
---

# Design system

- **Feature views use design-system building blocks only.**
  - Tokens: `DSColor`, `DSSpacing`, `DSRadius`, `DSSize`, `DSMotion`, `DSIcon`, `DSSymbol`.
  - Text: `DSText` or `.dsTextStyle(_:)`.
  - Never `Color(...)`, `.font(.system(...))`, `.padding(16)` or `.frame(height: 54)` in a feature. If a token or component is missing, add it.
  - The `ds-guard` hook rejects violations.
- **New visual patterns go into the package first.** That means a component, a `#Preview` for every state, a section in `DSGalleryView`, and a test if it has logic. Only then does the feature use it.
- **Typography.** Every text style carries Figma's line height. A plain `.font` falls back to the font's natural line height and breaks the vertical rhythm (about 2 pt per line).
- **Liquid Glass.** Use only `dsGlassSurface` and `DSGlassContainer`. They gate the iOS 26 APIs and fall back to materials, which turn opaque under Reduce Transparency.
- **Accessibility is part of the component API:**
  - decorative images use `Image(decorative:)` or `.accessibilityHidden(true)`;
  - cards and rows combine into one element with a complete label;
  - selection uses `.isSelected`, and titles use `.isHeader`;
  - loading buttons keep their title (`dsLoadingAccessibility`);
  - blocking overlays hide the content below and are modal;
  - hit targets are at least 44 pt.
- **System settings.** Support Dynamic Type (layouts grow instead of clipping), Reduce Motion (`DSMotion.reduced`) and Reduce Transparency.
- **Documentation.** Document public API with `///` and name the Figma spec it implements.
