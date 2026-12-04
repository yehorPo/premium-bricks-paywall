import SwiftUI
import UIKit

extension Color {
    /// Builds an appearance-aware colour from two 24-bit sRGB hex values.
    static func ds(
        light: UInt32,
        dark: UInt32,
        lightOpacity: CGFloat = 1,
        darkOpacity: CGFloat = 1
    ) -> Color {
        Color(uiColor: .dynamic(
            light: UIColor(hex: light, alpha: lightOpacity),
            dark: UIColor(hex: dark, alpha: darkOpacity)
        ))
    }
}

extension UIColor {
    /// Creates an sRGB colour from a 24-bit hex value such as `0x007AFF`.
    convenience init(hex: UInt32, alpha: CGFloat = 1) {
        self.init(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: alpha
        )
    }

    /// `nonisolated` on purpose: UIKit may resolve dynamic colours off the main thread,
    /// so the provider closure must not inherit the module's default `MainActor` isolation.
    nonisolated static func dynamic(light: UIColor, dark: UIColor) -> UIColor {
        UIColor { traits in
            traits.userInterfaceStyle == .dark ? dark : light
        }
    }
}
