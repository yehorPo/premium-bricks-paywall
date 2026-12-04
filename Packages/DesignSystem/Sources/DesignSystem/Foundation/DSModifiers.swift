import SwiftUI

public extension View {
    /// Paints the screen background token edge to edge.
    func dsScreenBackground() -> some View {
        background(DSColor.backgroundPrimary.ignoresSafeArea())
    }
}

/// Press feedback shared by tappable surfaces: a subtle scale while pressed, dimming when disabled.
public struct DSPressableButtonStyle: ButtonStyle {
    private let pressedScale: CGFloat
    private let disabledOpacity: Double

    public init(pressedScale: CGFloat = 0.97, disabledOpacity: Double = 0.45) {
        self.pressedScale = pressedScale
        self.disabledOpacity = disabledOpacity
    }

    public func makeBody(configuration: Configuration) -> some View {
        PressableBody(configuration: configuration, pressedScale: pressedScale, disabledOpacity: disabledOpacity)
    }
}

private struct PressableBody: View {
    let configuration: ButtonStyleConfiguration
    let pressedScale: CGFloat
    let disabledOpacity: Double

    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? pressedScale : 1)
            .opacity(isEnabled ? 1 : disabledOpacity)
            .animation(DSMotion.press, value: configuration.isPressed)
            .animation(DSMotion.standard, value: isEnabled)
    }
}
