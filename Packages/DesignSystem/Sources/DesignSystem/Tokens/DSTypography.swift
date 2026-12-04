import SwiftUI
import UIKit

/// Typography tokens.
///
/// Each token pairs an Apple text style with the line height Figma gives it (22/28, 17/22, 15/20, 13/18, 12/16).
/// The text style brings Dynamic Type and SF Pro's optical tracking. Figma's letter-spacing values *are* those default
/// trackings, so no extra `tracking` is applied.
///
/// Line height needs work, though: SwiftUI sets text at the font's natural line height (about 17.9 pt for 15 pt
/// SF Pro), while Figma uses the leading from Apple's type table (20 pt). `dsTextStyle(_:)` adds the difference as
/// spacing between lines plus half of it above and below the block. Every line box ends up exactly Figma's height,
/// scaled with Dynamic Type the same way the font is.
public struct DSTextStyle: Equatable {
    enum Source: Equatable {
        case textStyle(Font.TextStyle, weight: Font.Weight?)
        /// For sizes below the smallest text style; still scales with Dynamic Type.
        case scaled(size: CGFloat, weight: Font.Weight, relativeTo: Font.TextStyle)
    }

    let source: Source
    /// Figma line height at the default content size.
    let lineHeight: CGFloat
    let isUppercased: Bool

    init(source: Source, lineHeight: CGFloat, isUppercased: Bool = false) {
        self.source = source
        self.lineHeight = lineHeight
        self.isUppercased = isUppercased
    }

    /// 22/28 Bold. Figma: screen title.
    public static let title = DSTextStyle(source: .textStyle(.title2, weight: .bold), lineHeight: 28)
    /// 20/25 Semibold. Popup titles.
    public static let titleSmall = DSTextStyle(source: .textStyle(.title3, weight: .semibold), lineHeight: 25)
    /// 17/22 Semibold. Figma: plan names, prices, primary button.
    public static let headline = DSTextStyle(source: .textStyle(.headline, weight: nil), lineHeight: 22)
    /// 15/20 Regular. Figma: description, feature subtitles.
    public static let body = DSTextStyle(source: .textStyle(.subheadline, weight: nil), lineHeight: 20)
    /// 15/20 Semibold. Figma: feature titles.
    public static let bodyEmphasized = DSTextStyle(source: .textStyle(.subheadline, weight: .semibold), lineHeight: 20)
    /// 13/18 Regular. Figma: plan details, footer links.
    public static let footnote = DSTextStyle(source: .textStyle(.footnote, weight: nil), lineHeight: 18)
    /// 12/16 Regular. Figma: renewal terms.
    public static let caption = DSTextStyle(source: .textStyle(.caption, weight: nil), lineHeight: 16)
    /// 10/14 Semibold, uppercase. Figma: "Best value" chip.
    public static let badge = DSTextStyle(
        source: .scaled(size: 10, weight: .semibold, relativeTo: .caption2),
        lineHeight: 14,
        isUppercased: true
    )
}

/// A typography token resolved for one Dynamic Type size.
struct DSResolvedTextStyle {
    let font: Font
    /// Target line height, scaled with the font.
    let lineHeight: CGFloat
    /// Line height the font has on its own.
    let naturalLineHeight: CGFloat

    /// What has to be added to each line to reach `lineHeight`.
    var extraLeading: CGFloat {
        max(0, lineHeight - naturalLineHeight)
    }
}

extension DSTextStyle {
    func resolved(for dynamicTypeSize: DynamicTypeSize) -> DSResolvedTextStyle {
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(dynamicTypeSize))
        let scaling = UIFontMetrics(forTextStyle: UIFont.TextStyle(scalingStyle))
        let lineHeight = scaling.scaledValue(for: lineHeight, compatibleWith: traits)

        switch source {
        case let .textStyle(textStyle, weight):
            let measured = UIFont.preferredFont(forTextStyle: UIFont.TextStyle(textStyle), compatibleWith: traits)
            return DSResolvedTextStyle(
                font: .system(textStyle, weight: weight),
                lineHeight: lineHeight,
                naturalLineHeight: measured.lineHeight
            )
        case let .scaled(size, weight, _):
            let scaledSize = scaling.scaledValue(for: size, compatibleWith: traits)
            return DSResolvedTextStyle(
                font: .system(size: scaledSize, weight: weight),
                lineHeight: lineHeight,
                naturalLineHeight: UIFont.systemFont(ofSize: scaledSize).lineHeight
            )
        }
    }

    private var scalingStyle: Font.TextStyle {
        switch source {
        case let .textStyle(textStyle, _): textStyle
        case let .scaled(_, _, relativeTo): relativeTo
        }
    }
}

public extension View {
    /// Applies a typography token (font, case, line height) to the text in this view.
    func dsTextStyle(_ style: DSTextStyle) -> some View {
        modifier(DSTextStyleModifier(style: style))
    }
}

private struct DSTextStyleModifier: ViewModifier {
    let style: DSTextStyle

    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        let resolved = style.resolved(for: dynamicTypeSize)
        content
            .font(resolved.font)
            .textCase(style.isUppercased ? .uppercase : nil)
            .lineSpacing(resolved.extraLeading)
            .padding(.vertical, resolved.extraLeading / 2)
    }
}

private extension UIFont.TextStyle {
    init(_ textStyle: Font.TextStyle) {
        self = switch textStyle {
        case .largeTitle: .largeTitle
        case .title: .title1
        case .title2: .title2
        case .title3: .title3
        case .headline: .headline
        case .subheadline: .subheadline
        case .body: .body
        case .callout: .callout
        case .footnote: .footnote
        case .caption: .caption1
        case .caption2: .caption2
        @unknown default: .body
        }
    }
}
