import Testing
import UIKit
@testable import DesignSystem

@MainActor
struct ColorTokenTests {
    @Test func hexInitializerDecodesChannels() {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        UIColor(hex: 0x007AFF, alpha: 0.5).getRed(&red, green: &green, blue: &blue, alpha: &alpha)

        #expect(abs(red - 0) < 0.001)
        #expect(abs(green - 122 / 255) < 0.001)
        #expect(abs(blue - 1) < 0.001)
        #expect(abs(alpha - 0.5) < 0.001)
    }

    @Test func dynamicColorFollowsInterfaceStyle() {
        let color = UIColor.dynamic(light: .white, dark: .black)

        #expect(color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .light)) == .white)
        #expect(color.resolvedColor(with: UITraitCollection(userInterfaceStyle: .dark)) == .black)
    }
}

@MainActor
struct IconTokenTests {
    @Test func everyIconShipsInTheBundle() {
        for icon in DSIcon.allCases {
            #expect(UIImage(named: icon.rawValue, in: .module, compatibleWith: nil) != nil, "Missing asset \(icon.rawValue)")
        }
    }

    @Test func everySymbolExistsInSFSymbols() {
        for symbol in DSSymbol.allCases {
            #expect(UIImage(systemName: symbol.rawValue) != nil, "Unknown SF Symbol \(symbol.rawValue)")
        }
    }
}

@MainActor
struct OverlayModelTests {
    private enum Action: Hashable {
        case confirm
        case cancel
    }

    @Test func onlyToastsAreNonBlocking() {
        let toast = DSToastContent(id: "toast", symbol: .cancelled, tone: .neutral, message: "Cancelled")

        #expect(DSOverlay<Action>.progress(DSProgressContent(title: "Loading")).isBlocking)
        #expect(DSOverlay<Action>.popup(makePopup(secondary: nil)).isBlocking)
        #expect(!DSOverlay<Action>.toast(toast).isBlocking)
    }

    @Test func escapeDefaultsToSecondaryAction() {
        let popup = makePopup(secondary: DSPopupAction("Cancel", id: .cancel))

        #expect(popup.escapeAction == .cancel)
    }

    @Test func singleActionPopupHasNoImplicitEscape() {
        #expect(makePopup(secondary: nil).escapeAction == nil)
    }

    @Test func explicitEscapeOverridesDefault() {
        let popup = DSPopupContent(
            id: "popup",
            symbol: .success,
            tone: .success,
            title: "Done",
            message: "All good",
            primaryAction: DSPopupAction("OK", id: Action.confirm),
            secondaryAction: DSPopupAction("Cancel", id: .cancel),
            escapeAction: .confirm
        )

        #expect(popup.escapeAction == .confirm)
    }

    private func makePopup(secondary: DSPopupAction<Action>?) -> DSPopupContent<Action> {
        DSPopupContent(
            id: "popup",
            symbol: .failure,
            tone: .danger,
            title: "Failed",
            message: "Try again",
            primaryAction: DSPopupAction("Retry", id: .confirm),
            secondaryAction: secondary
        )
    }
}

@MainActor
struct TypographyTests {
    // swiftlint:disable:next large_tuple
    private let figmaLineHeights: [(name: String, style: DSTextStyle, lineHeight: CGFloat)] = [
        ("title", .title, 28),
        ("titleSmall", .titleSmall, 25),
        ("headline", .headline, 22),
        ("body", .body, 20),
        ("bodyEmphasized", .bodyEmphasized, 20),
        ("footnote", .footnote, 18),
        ("caption", .caption, 16),
        ("badge", .badge, 14)
    ]

    /// SwiftUI would otherwise set every line at the font's natural height, about 2 pt short of Figma's.
    @Test func lineBoxesMatchFigmaAtTheDefaultSize() {
        for token in figmaLineHeights {
            let resolved = token.style.resolved(for: .large)

            #expect(abs(resolved.lineHeight - token.lineHeight) < 0.01, "\(token.name)")
            #expect(abs(resolved.naturalLineHeight + resolved.extraLeading - token.lineHeight) < 0.01, "\(token.name)")
            #expect(resolved.extraLeading > 0 && resolved.extraLeading < 4, "\(token.name) adds \(resolved.extraLeading) pt")
        }
    }

    @Test func lineHeightsScaleWithDynamicType() {
        for token in figmaLineHeights {
            let regular = token.style.resolved(for: .large)
            let accessibility = token.style.resolved(for: .accessibility3)

            #expect(accessibility.lineHeight > regular.lineHeight, "\(token.name)")
            #expect(accessibility.naturalLineHeight + accessibility.extraLeading >= accessibility.naturalLineHeight, "\(token.name)")
        }
    }
}
