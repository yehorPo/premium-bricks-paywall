import SwiftUI

/// Circular dismiss control. Figma: `Close` (32 pt, `#141419` at 42%, white glyph).
///
/// Draws at 32 pt but hit-tests at 44 pt.
public struct DSCloseButton: View {
    private let accessibilityLabel: String
    private let action: () -> Void

    public init(accessibilityLabel: String, action: @escaping () -> Void) {
        self.accessibilityLabel = accessibilityLabel
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            DSIcon.close.image
                .foregroundStyle(DSColor.iconOnOverlay)
                .frame(width: DSSize.closeButton, height: DSSize.closeButton)
                .background(Circle().fill(DSColor.controlOverlay))
                .contentShape(Circle().inset(by: -(DSSize.minimumTapTarget - DSSize.closeButton) / 2))
        }
        .buttonStyle(DSPressableButtonStyle(pressedScale: 0.9))
        .accessibilityLabel(accessibilityLabel)
    }
}

#Preview {
    DSCloseButton(accessibilityLabel: "Close") {}
        .padding()
        .background(DSColor.accentSubtle)
}
