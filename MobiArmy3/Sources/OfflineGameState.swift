import SwiftUI
import Combine

enum ScreenMode {
    case charSelect
    case offlineArena
}

enum PreviewAction: String, CaseIterable {
    case idle = "Đứng thở"
    case aimSweep = "Quét 7 góc"
    case run = "Chạy bộ"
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
    @Published var playerName: String = "Tân Binh"
    @Published var headIdx: Int = 0
    @Published var bodyIdx: Int = 0
    @Published var legIdx: Int = 0
    @Published var weaponIdx: Int = 0
    @Published var bgIndex: Int = 0

    @Published var previewAction: PreviewAction = .idle
    @Published var facingRight: Bool = true
    @Published var animTick: Int = 0
    @Published var aimIndex: Int = 2 // 0..6
    @Published var spriteScale: Double = 2.4
    @Published var showModPanel: Bool = false

    let bgNames = ["b00", "b01", "b110"]
    let bgTitles = ["Khu công nghệ", "Vùng tuyết", "Thành phố đêm"]

    private var timer: AnyCancellable?

    var heads: [PartEntry] { SpriteAtlasManager.shared.manifest.heads }
    var bodies: [PartEntry] { SpriteAtlasManager.shared.manifest.bodies }
    var legs: [PartEntry] { SpriteAtlasManager.shared.manifest.legs }
    var weapons: [PartEntry] { SpriteAtlasManager.shared.manifest.weapons }

    var currentHead: PartEntry? { heads.isEmpty ? nil : heads[headIdx % heads.count] }
    var currentBody: PartEntry? { bodies.isEmpty ? nil : bodies[bodyIdx % bodies.count] }
    var currentLeg: PartEntry? { legs.isEmpty ? nil : legs[legIdx % legs.count] }
    var currentWeapon: PartEntry? { weapons.isEmpty ? nil : weapons[weaponIdx % weapons.count] }

    var currentHP: Int { 1000 + (bodyIdx % 6) * 150 + (legIdx % 5) * 80 }
    var currentArmor: Int { 20 + (bodyIdx % 6) * 12 }
    var currentAttack: Int { 70 + (weaponIdx % 8) * 15 }
    var currentBullets: Int { (weaponIdx % 3 == 0) ? 3 : ((weaponIdx % 3 == 1) ? 2 : 1) }

    init() {
        timer = Timer.publish(every: 0.14, on: .main, in: .common)
            .autoconnect()
            .sink { [weak self] _ in
                guard let self = self, self.screen == .charSelect else { return }
                self.animTick = (self.animTick + 1) % 1000
                if self.previewAction == .aimSweep {
                    let seq = [0, 1, 2, 3, 4, 5, 6, 5, 4, 3, 2, 1]
                    self.aimIndex = seq[self.animTick % seq.count]
                }
            }
    }

    func cycleHead(_ d: Int = 1) {
        guard !heads.isEmpty else { return }
        headIdx = (headIdx + d + heads.count) % heads.count
    }

    func cycleOutfit(_ d: Int = 1) {
        guard !bodies.isEmpty && !legs.isEmpty else { return }
        bodyIdx = (bodyIdx + d + bodies.count) % bodies.count
        legIdx = (legIdx + d + legs.count) % legs.count
    }

    func cycleWeapon(_ d: Int = 1) {
        guard !weapons.isEmpty else { return }
        weaponIdx = (weaponIdx + d + weapons.count) % weapons.count
    }

    func cycleBackground(_ d: Int = 1) {
        bgIndex = (bgIndex + d + bgNames.count) % bgNames.count
    }

    func cyclePreviewAction() {
        let all = PreviewAction.allCases
        if let idx = all.firstIndex(of: previewAction) {
            previewAction = all[(idx + 1) % all.count]
            animTick = 0
        }
    }
}
