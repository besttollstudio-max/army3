import Foundation
import CoreGraphics

enum AppScreen: Equatable {
    case title
    case armory
    case mapSelect
    case battle
}

enum GameMode: String, Codable, CaseIterable {
    case vsBot
    case training

    var title: String {
        switch self {
        case .vsBot: return "ĐẤU BOT"
        case .training: return "SÂN TẬP"
        }
    }
}

enum BotDifficulty: String, Codable, CaseIterable, Identifiable {
    case easy
    case normal
    case hard

    var id: String { rawValue }

    var label: String {
        switch self {
        case .easy: return "DỄ"
        case .normal: return "VỪA"
        case .hard: return "KHÓ"
        }
    }

    var scatterPct: Double {
        switch self {
        case .easy: return 0.13
        case .normal: return 0.06
        case .hard: return 0.025
        }
    }
}

enum WeaponKind: String, Codable, CaseIterable, Identifiable {
    case bazooka
    case rocket
    case tazan
    case lazer
    case chicky

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .bazooka: return "Bazooka"
        case .rocket: return "Rocket"
        case .tazan: return "Tazan"
        case .lazer: return "Lazer"
        case .chicky: return "Chicky"
        }
    }

    var shortCode: String {
        switch self {
        case .bazooka: return "BZK"
        case .rocket: return "RKT"
        case .tazan: return "TZN"
        case .lazer: return "LZR"
        case .chicky: return "CHK"
        }
    }

    var baseDamage: Int {
        switch self {
        case .bazooka: return 310
        case .rocket: return 220
        case .tazan: return 340
        case .lazer: return 285
        case .chicky: return 165
        }
    }

    var craterRadius: Int {
        switch self {
        case .bazooka: return 30
        case .rocket: return 22
        case .tazan: return 34
        case .lazer: return 18
        case .chicky: return 20
        }
    }

    var windFactor: Double {
        switch self {
        case .bazooka: return 1.0
        case .rocket: return 0.65
        case .tazan: return 1.3
        case .lazer: return 0.0
        case .chicky: return 0.85
        }
    }

    var maxSpeed: Double {
        switch self {
        case .bazooka: return 680
        case .rocket: return 740
        case .tazan: return 620
        case .lazer: return 1100
        case .chicky: return 650
        }
    }

    var projectileCount: Int {
        switch self {
        case .rocket: return 2
        default: return 1
        }
    }

    var accentHex: UInt32 {
        switch self {
        case .bazooka: return 0xF8C040
        case .rocket: return 0xF8525E
        case .tazan: return 0x40E894
        case .lazer: return 0x56D6F8
        case .chicky: return 0xFFD966
        }
    }

    var itemSpriteName: String {
        switch self {
        case .bazooka: return "bomb"
        case .rocket: return "rocket2"
        case .tazan: return "daodat"
        case .lazer: return "laser"
        case .chicky: return "trungvang"
        }
    }
}

enum BattleItem: String, Codable, CaseIterable, Identifiable {
    case heal
    case doubleShot
    case shield
    case teleport

    var id: String { rawValue }

    var label: String {
        switch self {
        case .heal: return "HP+"
        case .doubleShot: return "x2"
        case .shield: return "KHIÊN"
        case .teleport: return "BAY"
        }
    }

    var initialCount: Int {
        switch self {
        case .heal: return 2
        case .doubleShot: return 2
        case .shield: return 2
        case .teleport: return 2
        }
    }

    var accentHex: UInt32 {
        switch self {
        case .heal: return 0x40E894
        case .doubleShot: return 0xF8525E
        case .shield: return 0x56D6F8
        case .teleport: return 0xF8C040
        }
    }
}

struct StatPreset: Codable, Identifiable, Equatable {
    var id: String
    var name: String
    var bonusHP: Int       // Gold HP bonus
    var bonusATK: Int      // Green ATK bonus
    var defense: Int

    static let all: [StatPreset] = [
        StatPreset(id: "balanced", name: "Cân Bằng", bonusHP: 180, bonusATK: 30, defense: 15),
        StatPreset(id: "tank", name: "Thép Đạn", bonusHP: 420, bonusATK: 12, defense: 30),
        StatPreset(id: "striker", name: "Sát Thương", bonusHP: 90, bonusATK: 65, defense: 10),
        StatPreset(id: "sniper", name: "Xạ Thủ", bonusHP: 220, bonusATK: 48, defense: 18)
    ]
}

struct HeadbandOption: Identifiable {
    let id: Int
    let name: String
    let hex: UInt32

    static let all: [HeadbandOption] = [
        HeadbandOption(id: 0, name: "Xanh lá", hex: 0x3BD66B),
        HeadbandOption(id: 1, name: "Vàng", hex: 0xF5C842),
        HeadbandOption(id: 2, name: "Đỏ", hex: 0xEB4B57),
        HeadbandOption(id: 3, name: "Xanh dương", hex: 0x3FA0F5),
        HeadbandOption(id: 4, name: "Tím", hex: 0xA86BFF),
        HeadbandOption(id: 5, name: "Nâu", hex: 0xA66E4E),
        HeadbandOption(id: 6, name: "Đen", hex: 0x262A33),
        HeadbandOption(id: 7, name: "Trắng", hex: 0xE8EEF5)
    ]
}

struct HairOption: Identifiable {
    let id: Int
    let name: String
    let hex: UInt32

    static let all: [HairOption] = [
        HairOption(id: 0, name: "Xanh thép", hex: 0x2B6CB0),
        HairOption(id: 1, name: "Cam cháy", hex: 0xD9772B),
        HairOption(id: 2, name: "Rêu đậm", hex: 0x3E7A3C),
        HairOption(id: 3, name: "Tro xám", hex: 0x6B7280),
        HairOption(id: 4, name: "Đen tuyền", hex: 0x1E222A)
    ]
}

struct OutfitOption: Identifiable {
    let id: Int
    let name: String
    let bodyHex: UInt32
    let trimHex: UInt32
    let pantsHex: UInt32

    static let all: [OutfitOption] = [
        OutfitOption(id: 0, name: "Đặc nhiệm", bodyHex: 0x374151, trimHex: 0x56D6F8, pantsHex: 0x1F2937),
        OutfitOption(id: 1, name: "Chiến hào", bodyHex: 0x4D5B3E, trimHex: 0xD6C36B, pantsHex: 0x2F3826),
        OutfitOption(id: 2, name: "Huyết chiến", bodyHex: 0x6B2D36, trimHex: 0xF8525E, pantsHex: 0x33191D),
        OutfitOption(id: 3, name: "Hải quân", bodyHex: 0x24476E, trimHex: 0x7EC8E3, pantsHex: 0x182C42),
        OutfitOption(id: 4, name: "Sa mạc", bodyHex: 0x7A6244, trimHex: 0xF8C040, pantsHex: 0x453827)
    ]
}

struct PlayerLoadout: Codable, Equatable {
    var callsign: String = "CHIẾN BINH"
    var hairId: Int = 0
    var headbandId: Int = 0
    var outfitId: Int = 0
    var weapon: WeaponKind = .bazooka
    var presetId: String = "balanced"
    var useOriginalParts: Bool = true
    var realHeadPartIdx: Int = 0
    var realBodyPartIdx: Int = -1
    var realLegPartIdx: Int = -1
    var realGunPartIdx: Int = -1
    var selectedMapIndex: Int = 0
    var botDifficulty: BotDifficulty = .normal
    var wins: Int = 0
    var matches: Int = 0

    var preset: StatPreset {
        StatPreset.all.first(where: { $0.id == presetId }) ?? StatPreset.all[0]
    }
}

struct MapChoice: Identifiable, Equatable {
    let id: String
    let name: String
    let w: Int
    let h: Int
    let bgId: Int
    let isOriginal: Bool
    let originalIndex: Int?
    let brickCount: Int
    let styleIndex: Int

    static let fallbackMaps: [MapChoice] = [
        MapChoice(id: "fb_0", name: "Cầu Thép", w: 1080, h: 660, bgId: 0, isOriginal: false, originalIndex: nil, brickCount: 0, styleIndex: 0),
        MapChoice(id: "fb_1", name: "Đồi Cát", w: 1120, h: 660, bgId: 1, isOriginal: false, originalIndex: nil, brickCount: 0, styleIndex: 1),
        MapChoice(id: "fb_2", name: "Căn Cứ Đêm", w: 1080, h: 660, bgId: 2, isOriginal: false, originalIndex: nil, brickCount: 0, styleIndex: 2),
        MapChoice(id: "fb_3", name: "Đảo Đá", w: 1160, h: 680, bgId: 3, isOriginal: false, originalIndex: nil, brickCount: 0, styleIndex: 3),
        MapChoice(id: "fb_empty", name: "Sân Tập Trống", w: 1000, h: 620, bgId: 4, isOriginal: false, originalIndex: nil, brickCount: 0, styleIndex: 4)
    ]
}

struct Fighter {
    var isPlayer: Bool
    var name: String
    var x: Double
    var y: Double               // Feet position on terrain
    var vx: Double = 0
    var vy: Double = 0
    var facing: Int = 1         // +1 right, -1 left
    var aimAngleDeg: Double = 28 // -30..85 relative to horizontal forward
    var grounded: Bool = false
    var hp: Int
    var maxHP: Int
    var atkBonus: Int
    var defense: Int
    var shieldTurns: Int = 0
    var weapon: WeaponKind
    var stamina: Double = 100
    var walkPhase: Double = 0
    var hitFlash: Double = 0
    var recoil: Double = 0
    var lastPower: Double = 0.52
    var hairId: Int
    var headbandId: Int
    var outfitId: Int
    var useOriginalParts: Bool
    var realHeadPartIdx: Int
    var realBodyPartIdx: Int
    var realLegPartIdx: Int
    var realGunPartIdx: Int
    var items: [BattleItem: Int]

    var isAlive: Bool { hp > 0 }
}

struct Projectile {
    var ownerIsPlayer: Bool
    var weapon: WeaponKind
    var isTeleport: Bool
    var isEggChild: Bool
    var x: Double
    var y: Double
    var vx: Double
    var vy: Double
    var age: Double = 0
    var bounced: Bool = false
    var didSplit: Bool = false
    var trail: [CGPoint] = []
}

struct Particle {
    var x: Double
    var y: Double
    var vx: Double
    var vy: Double
    var life: Double
    var maxLife: Double
    var size: Double
    var hex: UInt32
    var gravity: Double
}

struct FloatingText {
    var x: Double
    var y: Double
    var vy: Double
    var text: String
    var hex: UInt32
    var life: Double
    var maxLife: Double
}

struct LaserBeamFX {
    var x1: Double
    var y1: Double
    var x2: Double
    var y2: Double
    var life: Double
    var maxLife: Double
}
