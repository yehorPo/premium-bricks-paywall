import SwiftUI

/// Text-only accent button. Figma: footer links (13/18, 4×8 padding).
///
/// The hit area extends to the 44 pt minimum without changing the 26 pt layout height from Figma.
public struct DSLinkButton: View {
    private let title: String
    private let isLoading: Bool
    private let action: () -> Void

    public init(_ title: String, isLoading: Bool = false, action: @escaping () -> Void) {
        self.title = title
        self.isLoading = isLoading
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            ZStack {
                DSText(title, style: .footnote, color: DSColor.accent, alignment: .center)
                    .lineLimit(1)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .controlSize(.small)
                        .tint(DSColor.accent)
                }
            }
            .padding(.vertical, DSSpacing.xxs)
            .padding(.horizontal, DSSpacing.s)
            .contentShape(Rectangle().inset(by: -(DSSize.minimumTapTarget - 26) / 2))
        }
        .buttonStyle(DSLinkButtonStyle())
        .allowsHitTesting(!isLoading)
        .dsLoadingAccessibility(title: title, isLoading: isLoading)
    }
}

private struct DSLinkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        LinkButtonBody(configuration: configuration)
    }
}

private struct LinkButtonBody: View {
    let configuration: ButtonStyleConfiguration

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .opacity(isEnabled ? (configuration.isPressed ? 0.45 : 1) : 0.35)
            .animation(DSMotion.press, value: configuration.isPressed)
    }
}

#Preview {
    HStack(spacing: DSSpacing.s) {
        DSLinkButton("Restore Purchases") {}
        DSLinkButton("Terms of Use", isLoading: true) {}
        DSLinkButton("Privacy Policy") {}.disabled(true)
    }
    .padding()
}
