import SwiftUI

/// Semantic colour tokens.
///
/// Light values are taken 1:1 from the Figma file (comments name the layer they come from).
/// Feature code never creates colours itself; it picks a token, so a palette change is a one-file edit.
/// Dark values follow the iOS system palette and are ready for when the artwork gets a dark variant.
public enum DSColor {
    // MARK: - Surfaces

    /// Screen background. Figma: `Paywall` frame fill (`#F2F2F7`).
    public static let backgroundPrimary = Color.ds(light: 0xF2F2F7, dark: 0x000000)
    /// Card surface. Figma: `Yearly` / `Monthly` product cards.
    public static let surfacePrimary = Color.ds(light: 0xFFFFFF, dark: 0x1C1C1E)

    // MARK: - Content

    /// Figma: `Title` ("Premium Bricks").
    public static let textTitle = Color.ds(light: 0x212121, dark: 0xF5F5F7)
    /// Figma: feature titles.
    public static let textPrimary = Color.ds(light: 0x000000, dark: 0xFFFFFF)
    /// Figma: plan names and prices.
    public static let textEmphasis = Color.ds(light: 0x0C0C0D, dark: 0xFFFFFF)
    /// Figma: descriptions, plan details, legal copy.
    public static let textSecondary = Color.ds(light: 0x767C89, dark: 0x98989F)
    /// Text on filled accent/status surfaces.
    public static let textOnAccent = Color.ds(light: 0xFFFFFF, dark: 0xFFFFFF)

    // MARK: - Brand & status

    /// Figma: CTA, links, selection.
    public static let accent = Color.ds(light: 0x007AFF, dark: 0x0A84FF)
    /// Figma: feature icon background (`#007AFF`, 10%).
    public static let accentSubtle = Color.ds(light: 0x007AFF, dark: 0x0A84FF, lightOpacity: 0.1, darkOpacity: 0.2)
    /// Figma: "Best value" chip.
    public static let success = Color.ds(light: 0x34C759, dark: 0x30D158)
    public static let warning = Color.ds(light: 0xFF9500, dark: 0xFF9F0A)
    public static let danger = Color.ds(light: 0xFF3B30, dark: 0xFF453A)

    // MARK: - Controls

    /// Figma: unselected plan indicator ring.
    public static let borderMuted = Color.ds(light: 0xD7D7D7, dark: 0x48484A)
    /// Figma: close button background (`#141419`, 42%).
    public static let controlOverlay = Color.ds(light: 0x141419, dark: 0x141419, lightOpacity: 0.42, darkOpacity: 0.6)
    /// Figma: close button glyph.
    public static let iconOnOverlay = Color.ds(light: 0xFFFFFF, dark: 0xFFFFFF)
    /// Secondary (neutral) button fill.
    public static let fillSecondary = Color.ds(light: 0x767680, dark: 0x767680, lightOpacity: 0.12, darkOpacity: 0.24)

    // MARK: - Effects

    public static let skeleton = Color.ds(light: 0xE9E9EE, dark: 0x2C2C2E)
    public static let shimmerHighlight = Color.ds(light: 0xFFFFFF, dark: 0xFFFFFF, lightOpacity: 0.75, darkOpacity: 0.12)
    public static let scrim = Color.ds(light: 0x000000, dark: 0x000000, lightOpacity: 0.16, darkOpacity: 0.45)
    /// Hairline used by the pre-iOS 26 glass fallback.
    public static let glassStroke = Color.ds(light: 0xFFFFFF, dark: 0xFFFFFF, lightOpacity: 0.6, darkOpacity: 0.18)
    public static let glassShadow = Color.ds(light: 0x000000, dark: 0x000000, lightOpacity: 0.14, darkOpacity: 0.5)
}
