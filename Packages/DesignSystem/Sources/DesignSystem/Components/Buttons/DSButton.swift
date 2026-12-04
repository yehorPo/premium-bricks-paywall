import SwiftUI

/// Primary call-to-action. Figma: `Button` (54 pt, 12 pt radius, accent fill).
///
/// States: enabled, pressed, disabled (environment `isEnabled`) and loading. While loading,
/// the label is swapped for a spinner and the button keeps its size, so nothing below it moves.
public struct DSButton: View {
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
                DSText(title, style: .headline, color: DSColor.textOnAccent, alignment: .center)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .opacity(isLoading ? 0 : 1)
                if isLoading {
                    ProgressView()
                        .progressViewStyle(.circular)
                        .tint(DSColor.textOnAccent)
                        .transition(.opacity.combined(with: .scale(scale: 0.6)))
                }
            }
            .animation(DSMotion.standard, value: isLoading)
            .animation(DSMotion.standard, value: title)
        }
        .buttonStyle(DSPrimaryButtonStyle())
        .allowsHitTesting(!isLoading)
        .dsLoadingAccessibility(title: title, isLoading: isLoading)
    }
}

/// Filled accent style used by `DSButton`.
public struct DSPrimaryButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        PrimaryButtonBody(configuration: configuration)
    }
}

private struct PrimaryButtonBody: View {
    let configuration: ButtonStyleConfiguration

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: DSRadius.medium, style: .continuous)
        configuration.label
            .frame(maxWidth: .infinity)
            .padding(.vertical, DSSpacing.l)
            .padding(.horizontal, DSSpacing.huge)
            .background(shape.fill(DSColor.accent))
            .contentShape(shape)
            .brightness(configuration.isPressed ? -0.06 : 0)
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(isEnabled ? 1 : 0.4)
            .animation(DSMotion.press, value: configuration.isPressed)
            .animation(DSMotion.standard, value: isEnabled)
    }
}

#Preview("States") {
    VStack(spacing: DSSpacing.m) {
        DSButton("Start Free Trial") {}
        DSButton("Continue", isLoading: true) {}
        DSButton("Continue") {}.disabled(true)
    }
    .padding()
    .dsScreenBackground()
}
