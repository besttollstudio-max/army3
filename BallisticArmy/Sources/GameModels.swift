import SwiftUI
import UIKit

enum HairColorOption: String, CaseIterable, Identifiable {
    case green = "Lá cây"
    case yellow = "Vàng"
    case red = "Đỏ"
    case blue = "Xanh dương"
    case purple = "Tím"
    case brown = "Nâu"
    case black = "Đen"
    case white = "Trắng"

    var id: String { rawValue }

    var uiColor: UIColor {
        switch self {
        case .green:  return UIColor(red: 0.22, green: 0.72, blue: 0.22, alpha: 1.0)
        case .yellow: return UIColor(red: 0.96, green: 0.76, blue: 0.14, alpha: 1.0)
        case .red:    return UIColor(red: 0.85, green: 0.18, blue: 0.18, alpha: 1.0)
        case .blue:   return UIColor(red: 0.14, green: 0.62, blue: 0.96, alpha: 1.0)
        case .purple: return UIColor(red: 0.62, green: 0.26, blue: 0.88, alpha: 1.0)
        case .brown:  return UIColor(red: 0.56, green: 0.34, blue: 0.16, alpha: 1.0)
        case .black:  return UIColor(red: 0.16, green: 0.18, blue: 0.20, alpha: 1.0)
        case .white:  return UIColor(red: 0.88, green: 0.91, blue: 0.95, alpha: 1.0)
        }
    }

    var swiftUIColor: Color {
        Color(uiColor)
    }
}

enum ActiveSkill: String {
    case none
    case doubleShot
    case powerBoost
    case teleportPlane
}

enum TurnOwner {
    case player
    case enemy
}

final class GameHUDState: ObservableObject {
    @Published var playerHP: Int = 1000
    @Published var maxHP: Int = 1000
    @Published var enemyHP: Int = 1000
    @Published var stamina: CGFloat = 1.0
    @Published var wind: CGFloat = 2.0
    @Published var aimAngle: CGFloat = 35.0
    @Published var power: CGFloat = 0.0
    @Published var isCharging: Bool = false
    @Published var currentTurn: TurnOwner = .player
    @Published var turnSeconds: Int = 25
    @Published var activeSkill: ActiveSkill = .none
    @Published var selectedHair: HairColorOption = .blue
    @Published var statusBanner: String = "LƯỢT CỦA BẠN"
    @Published var gameOverMessage: String? = nil
    @Published var showHairPicker: Bool = false
}
