import SwiftUI

/// Inline status message on a card surface, with an optional action. Used where content failed to load.
///
/// Fills the space it is given, so a parent can reserve the height of the content it replaces. At the default
/// text size it fits the 142 pt of two plan cards; larger text sizes grow it instead of clipping.
public struct DSStatusCard: View {
    private let symbol: DSSymbol
    private let tone: DSTone
    private let title: String
    private let message: String
    private let actionTitle: String?
    private let action: (() -> Void)?

    public init(
        symbol: DSSymbol,
        tone: DSTone,
        title: String,
        message: String,
        actionTitle: String? = nil,
        action: (() -> Void)? = nil
    ) {
        self.symbol = symbol
        self.tone = tone
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
    }

    public var body: some View {
        VStack(spacing: DSSpacing.xs) {
            symbol.image
                .font(.title3.weight(.semibold))
                .foregroundStyle(tone.color)
                .padding(.bottom, DSSpacing.xxs)
                .accessibilityHidden(true)
            DSText(title, style: .headline, color: DSColor.textEmphasis, alignment: .center)
            DSText(message, style: .footnote, color: DSColor.textSecondary, alignment: .center)
                .fixedSize(horizontal: false, vertical: true)
            if let actionTitle, let action {
                DSLinkButton(actionTitle, action: action)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .padding(.vertical, DSSpacing.m)
        .padding(.horizontal, DSSpacing.l)
        .dsCardSurface(isHighlighted: false)
        .accessibilityElement(children: .contain)
    }
}

#Preview {
    DSStatusCard(
        symbol: .offline,
        tone: .warning,
        title: "Couldn't load plans",
        message: "Check your connection and try again.",
        actionTitle: "Try Again"
    ) {}
        .frame(height: 142)
        .padding()
        .dsScreenBackground()
}
