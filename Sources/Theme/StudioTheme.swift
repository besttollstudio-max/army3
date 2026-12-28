import SwiftUI
import UIKit

enum StudioTheme {
    static let bg = Color(hex: 0x0C0E12)
    static let card = Color(hex: 0x14171F)
    static let cardElevated = Color(hex: 0x1B202C)
    static let border = Color(hex: 0x293142)
    static let textPrimary = Color(hex: 0xEEF2F7)
    static let textMuted = Color(hex: 0x8692A6)

    static let cyan = Color(hex: 0x56D6F8)
    static let green = Color(hex: 0x40E894)
    static let amber = Color(hex: 0xF8C040)
    static let red = Color(hex: 0xF8525E)
}

extension Color {
    init(hex: UInt32, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

extension UIColor {
    static func fromHex(_ hex: UInt32, alpha: CGFloat = 1.0) -> UIColor {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: alpha)
    }
}

struct StudioCardModifier: ViewModifier {
    var borderColor: Color = StudioTheme.border
    var fillColor: Color = StudioTheme.card
    var radius: CGFloat = 6

    func body(content: Content) -> some View {
        content
            .background(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .fill(fillColor)
            )
            .overlay(
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .stroke(borderColor, lineWidth: 1)
            )
    }
}

extension View {
    func studioCard(
        border: Color = StudioTheme.border,
        fill: Color = StudioTheme.card,
        radius: CGFloat = 6
    ) -> some View {
        modifier(StudioCardModifier(borderColor: border, fillColor: fill, radius: radius))
    }
}
