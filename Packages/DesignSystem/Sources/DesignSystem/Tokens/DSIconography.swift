import SwiftUI

/// Vector icons exported from Figma as SVG. They're template images: tint them with `foregroundStyle`.
public enum DSIcon: String, CaseIterable {
    case bricks = "icon-bricks"
    case shipping = "icon-shipping"
    case guide = "icon-guide"
    case checkmark = "icon-checkmark"
    case close = "icon-close"

    /// The icon at its intrinsic Figma size. Decorative: the surrounding text or control carries the meaning.
    public var image: Image {
        Image(decorative: rawValue, bundle: .module)
    }
}

/// SF Symbols used by the design system, so feature code never passes raw symbol names around.
public enum DSSymbol: String, CaseIterable {
    case selected = "checkmark.circle.fill"
    case success = "checkmark.seal.fill"
    case pending = "hourglass"
    case failure = "exclamationmark.triangle.fill"
    case offline = "wifi.slash"
    case restored = "arrow.clockwise.circle.fill"
    case notFound = "magnifyingglass"
    case unavailable = "exclamationmark.icloud.fill"
    case cancelled = "xmark.circle.fill"
    case premium = "crown.fill"
    case freeTier = "shippingbox.fill"

    public var image: Image {
        Image(systemName: rawValue)
    }
}

/// Semantic tone for status-bearing components (popups, badges, symbols).
public enum DSTone: Equatable, CaseIterable {
    case accent
    case success
    case warning
    case danger
    case neutral

    public var color: Color {
        switch self {
        case .accent: DSColor.accent
        case .success: DSColor.success
        case .warning: DSColor.warning
        case .danger: DSColor.danger
        case .neutral: DSColor.textSecondary
        }
    }

    /// The tone at low opacity, for backgrounds behind tone-coloured glyphs.
    public var subtleColor: Color {
        color.opacity(0.14)
    }
}
