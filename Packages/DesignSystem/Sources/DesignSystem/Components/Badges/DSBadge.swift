import SwiftUI

/// Small filled label. Figma: "Best value" chip (10/14 Semibold, uppercase, 2×8 padding, 6 pt radius).
public struct DSBadge: View {
    private let title: String
    private let tone: DSTone

    public init(_ title: String, tone: DSTone = .success) {
        self.title = title
        self.tone = tone
    }

    public var body: some View {
        DSText(title, style: .badge, color: DSColor.textOnAccent, alignment: .center)
            .lineLimit(1)
            .padding(.vertical, DSSpacing.xxxs)
            .padding(.horizontal, DSSpacing.s)
            .background(RoundedRectangle(cornerRadius: DSRadius.badge, style: .continuous).fill(tone.color))
            .fixedSize()
    }
}

/// Rounded square holding a Figma icon. Figma: feature icons (32 pt, 8 pt radius, accent at 10%).
public struct DSIconBadge: View {
    private let icon: DSIcon

    public init(_ icon: DSIcon) {
        self.icon = icon
    }

    public var body: some View {
        icon.image
            .foregroundStyle(DSColor.accent)
            .frame(width: DSSize.iconBadge, height: DSSize.iconBadge)
            .background(RoundedRectangle(cornerRadius: DSRadius.small, style: .continuous).fill(DSColor.accentSubtle))
            .accessibilityHidden(true)
    }
}

/// Large circular status symbol shown at the top of popups. Bounces once on iOS 17+ unless Reduce Motion is on.
public struct DSSymbolBadge: View {
    private let symbol: DSSymbol
    private let tone: DSTone

    @ScaledMetric(relativeTo: .title) private var size: CGFloat = DSSize.symbolBadge
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var hasAppeared = false

    public init(_ symbol: DSSymbol, tone: DSTone) {
        self.symbol = symbol
        self.tone = tone
    }

    public var body: some View {
        symbol.image
            .accessibilityHidden(true)
            .font(.system(size: size * 0.44, weight: .semibold))
            .foregroundStyle(tone.color)
            .modifier(BounceOnAppear(trigger: hasAppeared, isEnabled: !reduceMotion))
            .frame(width: size, height: size)
            .background(Circle().fill(tone.subtleColor))
            .onAppear { hasAppeared = true }
    }
}

private struct BounceOnAppear: ViewModifier {
    let trigger: Bool
    let isEnabled: Bool

    func body(content: Content) -> some View {
        if #available(iOS 17.0, *), isEnabled {
            content.symbolEffect(.bounce, value: trigger)
        } else {
            content
        }
    }
}

#Preview {
    VStack(spacing: DSSpacing.l) {
        DSBadge("Best value")
        HStack {
            ForEach(DSIcon.allCases.filter { $0 != .close }, id: \.self) { DSIconBadge($0) }
        }
        HStack {
            DSSymbolBadge(.success, tone: .success)
            DSSymbolBadge(.failure, tone: .danger)
            DSSymbolBadge(.pending, tone: .warning)
        }
    }
    .padding()
}
