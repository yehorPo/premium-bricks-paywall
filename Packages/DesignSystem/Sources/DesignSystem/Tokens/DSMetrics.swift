import SwiftUI

/// Spacing scale. Every value appears in the Figma auto-layout (gaps and paddings).
public enum DSSpacing {
    /// 2 pt. Plan name ↔ plan details.
    public static let xxxs: CGFloat = 2
    /// 4 pt. Title ↔ description, link padding.
    public static let xxs: CGFloat = 4
    /// 6 pt. Button ↔ renewal terms.
    public static let xs: CGFloat = 6
    /// 8 pt. Between plans, inline elements.
    public static let s: CGFloat = 8
    /// 12 pt. Feature rows, card padding.
    public static let m: CGFloat = 12
    /// 16 pt. Screen margin, button vertical padding.
    public static let l: CGFloat = 16
    /// 20 pt. Header ↔ features.
    public static let xl: CGFloat = 20
    /// 24 pt. Between major sections.
    public static let xxl: CGFloat = 24
    /// 28 pt. Text block margin.
    public static let xxxl: CGFloat = 28
    /// 40 pt. Primary button horizontal padding.
    public static let huge: CGFloat = 40
}

/// Corner radii.
public enum DSRadius {
    /// 6 pt. Badges.
    public static let badge: CGFloat = 6
    /// 8 pt. Icon badges.
    public static let small: CGFloat = 8
    /// 12 pt. Cards and buttons.
    public static let medium: CGFloat = 12
    /// 32 pt. Glass popups.
    public static let popup: CGFloat = 32
}

/// Fixed component dimensions.
public enum DSSize {
    public static let iconBadge: CGFloat = 32
    public static let selectionIndicator: CGFloat = 24
    public static let selectionGlyph: CGFloat = 20
    public static let selectionStroke: CGFloat = 2
    public static let selectionBorder: CGFloat = 2
    public static let closeButton: CGFloat = 32
    /// Apple HIG minimum hit target.
    public static let minimumTapTarget: CGFloat = 44
    public static let symbolBadge: CGFloat = 64
    public static let popupMaxWidth: CGFloat = 340
    public static let hudMinWidth: CGFloat = 160
    /// Figma: the vertical separator inside plan details.
    public static let inlineSeparatorLength: CGFloat = 15
    /// Figma: the plan-details row grows to 20 pt when it holds a separator.
    public static let detailLineHeight: CGFloat = 20
    /// Figma: the home-indicator frame under the footer links.
    public static let homeIndicatorClearance: CGFloat = 21
}

/// Motion tokens. Components fall back to `reduced` when Reduce Motion is on.
public enum DSMotion {
    public static let standard = Animation.spring(response: 0.35, dampingFraction: 0.86)
    public static let selection = Animation.spring(response: 0.28, dampingFraction: 0.75)
    public static let press = Animation.easeOut(duration: 0.14)
    public static let overlay = Animation.spring(response: 0.5, dampingFraction: 0.82)
    public static let screen = Animation.spring(response: 0.5, dampingFraction: 0.9)
    public static let reduced = Animation.easeInOut(duration: 0.2)
    static let shimmer = Animation.linear(duration: 1.3).repeatForever(autoreverses: false)
}
