import SwiftUI
import Combine

enum ScreenMode {
    case charSelect
    case offlineArena
}

enum CharAnimMode: String {
    case idle = "Đứng thở"
    case run = "Chạy bộ"
    case aim = "Ngắm góc"
    case recoil = "Giật nòng"
}

struct ArmyTheme {
    static let bgOuter = Color(hex: 0x0C0E12)
    static let bgCard = Color(hex: 0x14171F)
    static let bgInput = Color(hex: 0x1A1E28)
    static let cyan = Color(hex: 0x56D6F8)
    static let green = Color(hex: 0x40E894)
    static let amber = Color(hex: 0xF8C040)
    static let red = Color(hex: 0xF8525E)
    static let goldBorder = Color(hex: 0x6E3C0C)
    static let goldText = Color(hex: 0x3D1E04)
}

extension Color {
    init(hex: UInt, alpha: Double = 1.0) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(.sRGB, red: r, green: g, blue: b, opacity: alpha)
    }
}

final class OfflineGameState: ObservableObject {
    @Published var screen: ScreenMode = .charSelect
    @Published var playerName: String = ""
    @Published var headIdx: Int = 0
    @Published var bodyIdx: Int = 0
    @Published var legIdx: Int = 0
    @Published var weaponIdx: Int = 0
    @Published var bgIndex: Int = 0

    // Live animation state for Character Select preview
    @Published var animMode: CharAnimMode = .idle
    @Published var facingRight: Bool = true
    @Published var animTick: Int = 0
    @Published var aimStep: Int = 2 // 0..6 -> [-45°, -15°, 0°, +22°, +45°, +67°, +90°]
    @Published var isHoldingLeft: Bool = false
    @Published var isHoldingRight: Bool = false
    @Published var recoilTicks: Int = 0
    @Published var spriteScale: Double = 2.0
    @Published var showModPanel: Bool = false
    @Published var unlockAllParts: Bool = false

    let bgNames = ["b110", "b00", "b01", "b170"]
    let bgTitles = ["Khu công nghệ", "Rừng đá", "Vùng tuyết", "Căn cứ đêm"]

    // 7 exact angles mapped to CharInfo frames:
    // index 0..6: -45°, -15°, 0°, +22°, +45°, +67°, +90°
    static let aimAnglesDeg: [Int] = [-45, -15, 0, 22, 45, 67, 90]
    static let aimFrames: [Int] = [17, 16, 11, 12, 13, 14, 15]
    static let recoilFrames: [Int] = [29, 28, 23, 24, 25, 26, 27]
    static let runFrames: [Int] = [2, 3, 4, 5, 6]

    private let starterHairNames = ["Tóc xanh", "Tóc cam", "Tóc xanh dương", "Tóc bạc", "Tóc xanh ngọc"]
    private let starterOutfitNames = ["SWAT", "SAS", "DELTA", "CYBER", "MARINE"]
    private let starterWeaponNames = ["MG42", "AT", "K98"]

    private var timer: AnyCancellable?

    var heads: [PartEntry] { SpriteAtlasManager.shared.manifest.heads }
    var bodies: [PartEntry] { SpriteAtlasManager.shared.manifest.bodies }
    var legs: [PartEntry] { SpriteAtlasManager.shared.manifest.legs }
    var weapons: [PartEntry] { SpriteAtlasManager.shared.manifest.weapons }

    var maxHeads: Int { unlockAllParts ? max(1, heads.count) : min(5, max(1, heads.count)) }
    var maxOutfits: Int { unlockAllParts ? max(1, min(bodies.count, legs.count)) : min(5, max(1, min(bodies.count, legs.count))) }
    var maxWeapons: Int { unlockAllParts ? max(1, weapons.count) : min(3, max(1, weapons.count)) }

    var currentHead: PartEntry? { heads.isEmpty ? nil : heads[headIdx % heads.count] }
    var currentBody: PartEntry? { bodies.isEmpty ? nil : bodies[bodyIdx % bodies.count] }
    var currentLeg: PartEntry? { legs.isEmpty ? nil : legs[legIdx % legs.count] }
    var currentWeapon: PartEntry? { weapons.isEmpty ? nil : weapons[weaponIdx % weapons.count] }

    var currentHairLabel: String {
        if headIdx < starterHairNames.count { return starterHairNames[headIdx] }
        return "Tóc #\(headIdx + 1)"
    }

    var currentOutfitLabel: String {
        if bodyIdx < starterOutfitNames.count { return starterOutfitNames[bodyIdx] }
        return "Bộ đồ #\(bodyIdx + 1)"
    }

    var currentWeaponLabel: String {
        if weaponIdx < starterWeaponNames.count { return starterWeaponNames[weaponIdx] }
        return "Súng #\(weaponIdx + 1)"
    }

    // Authentic Mobi Army 3 starter stats
    var bonusHP: Int { (bodyIdx % 5 == 0) ? 400 : 0 }
    var bonusArmor: Int { (bodyIdx % 5 == 1) ? 20 : 0 }
    var bonusStar: Int { (bodyIdx % 5 == 2) ? 40 : 0 }
    var bonusTeam: Int { (bodyIdx % 5 == 3) ? 40 : ((bodyIdx % 5 == 4) ? 20 : 0) }

    var weaponBullets: Int {
        switch weaponIdx % 3 {
        case 0: return 3 // MG42
        case 1: return 1 // AT
        default: return 2 // K98
        }
    }

    var weaponDamage: Int {
        switch weaponIdx % 3 {
        case 0: return 70
        case 1: return 280
        default: return 125
        }
    }

    var weaponDelay: Int {
        switch weaponIdx % 3 {
        case 0: return 350
        case 1: return 280
        default: return 250
        }
    }

    var currentPreviewFrameIndex: Int {
        if isHoldingLeft || isHoldingRight {
            return Self.runFrames[animTick % Self.runFrames.count]
        }
        if recoilTicks > 0 {
            return Self.recoilFrames[max(0, min(6, aimStep))]
        }
        if animMode == .aim {
            return Self.aimFrames[max(0, min(6, aimStep))]
        }
        return (animTick % 6 < 3) ? 0 : 1
    }

    init() {
        timer = Timer.publish(every: 0.11, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self else { return }
                self.animTick = (self.animTick + 1) % 10000
                if self.recoilTicks > 0 {
                    self.recoilTicks -= 1
                }
            }
    }

    func cycleHead(_ d: Int = 1) {
        headIdx = (headIdx + d + maxHeads) % maxHeads
    }

    func cycleOutfit(_ d: Int = 1) {
        let m = maxOutfits
        bodyIdx = (bodyIdx + d + m) % m
        legIdx = bodyIdx
    }

    func cycleWeapon(_ d: Int = 1) {
        weaponIdx = (weaponIdx + d + maxWeapons) % maxWeapons
    }

    func cycleBackground(_ d: Int = 1) {
        bgIndex = (bgIndex + d + bgNames.count) % bgNames.count
    }

    func stepAimAngle(_ d: Int) {
        animMode = .aim
        aimStep = (aimStep + d + 7) % 7
    }

    func triggerPreviewFire() {
        animMode = .aim
        recoilTicks = 3
    }
}
