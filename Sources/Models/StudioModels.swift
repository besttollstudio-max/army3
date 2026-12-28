import Foundation
import CoreGraphics

// MARK: - Decoded Army 3 Binary Data Structures
struct ArmyPartFrame: Codable, Equatable, Sendable {
    var id: Int
    var dx: Int
    var dy: Int
}

struct ArmyPartData: Codable, Equatable, Sendable {
    var type: Int
    var frames: [ArmyPartFrame]
}

struct ArmyBigRect: Codable, Equatable, Sendable {
    var big: Int
    var x: Int
    var y: Int
    var w: Int
    var h: Int
}

struct ArmyMapBrick: Codable, Equatable, Sendable {
    var id: Int
    var x: Int
    var y: Int
}

struct ArmyRawMapData: Codable, Identifiable, Equatable, Sendable {
    var id: Int
    var name: String
    var bg: Int
    var mapType: Int
    var w: Int
    var h: Int
    var bricks: [ArmyMapBrick]
}

// MARK: - Indexed External Asset Entry
enum AssetCategory: String, CaseIterable, Identifiable, Sendable {
    case all = "TẤT CẢ"
    case bg = "bg"
    case brick = "brick"
    case gui2 = "gui2"
    case gui = "gui"
    case item = "item"
    case eff = "eff"
    case boss = "boss"
    case small = "4Small"
    case big = "Big"
    case other = "khác"

    var id: String { rawValue }
}

struct AssetEntry: Identifiable, Hashable, Sendable {
    let id: String              // relative path key (e.g. "x4/brick/215.png" or "hot_decrypted/x4/brick/215.png")
    let name: String            // display stem (e.g. "215")
    let category: AssetCategory
    let url: URL
    let fileSize: Int
    let encryptedPath: String?  // non-nil when file is AES-256-CBC encrypted in hot/res/files/ (e.g. "x4/bg/b310")

    init(
        id: String,
        name: String,
        category: AssetCategory,
        url: URL,
        fileSize: Int,
        encryptedPath: String? = nil
    ) {
        self.id = id
        self.name = name
        self.category = category
        self.url = url
        self.fileSize = fileSize
        self.encryptedPath = encryptedPath
    }
}

struct AssetSequenceGroup: Identifiable, Hashable, Sendable {
    let id: String              // folder + "|" + lowercased prefix
    let displayName: String     // e.g. "car31f"
    let category: AssetCategory
    let entries: [AssetEntry]   // sorted strictly by trailing numeric index

    var frameKeys: [String] { entries.map { $0.id } }
    var frameCount: Int { entries.count }
}

// MARK: - Original Army 3 Starter Presets (from GameLogic.dll $kfj)
struct StarterHairPreset: Identifiable, Equatable {
    let id: Int
    let name: String
    let headPartId: Int

    static let all: [StarterHairPreset] = [
        StarterHairPreset(id: 0, name: "Tóc xanh", headPartId: 0),
        StarterHairPreset(id: 1, name: "Tóc đen", headPartId: 6),
        StarterHairPreset(id: 2, name: "Tóc cam", headPartId: 11),
        StarterHairPreset(id: 3, name: "Tóc lá cây", headPartId: 16),
        StarterHairPreset(id: 4, name: "Tóc xanh dạ", headPartId: 21)
    ]
}

struct StarterOutfitPreset: Identifiable, Equatable {
    let id: Int
    let name: String
    let bodyPartId: Int
    let legPartId: Int
    let backPartId: Int

    static let all: [StarterOutfitPreset] = [
        StarterOutfitPreset(id: 0, name: "SWAT",  bodyPartId: 8,  legPartId: 7,  backPartId: 10),
        StarterOutfitPreset(id: 1, name: "SAS",   bodyPartId: 2,  legPartId: 1,  backPartId: 4),
        StarterOutfitPreset(id: 2, name: "SEAL",  bodyPartId: 17, legPartId: 18, backPartId: 20),
        StarterOutfitPreset(id: 3, name: "DELTA", bodyPartId: 22, legPartId: 23, backPartId: 25),
        StarterOutfitPreset(id: 4, name: "CYBER", bodyPartId: 12, legPartId: 13, backPartId: 15)
    ]
}

struct StarterGunPreset: Identifiable, Equatable {
    let id: Int
    let name: String
    let gunPartId: Int

    static let all: [StarterGunPreset] = [
        StarterGunPreset(id: 0, name: "AT",   gunPartId: 57),
        StarterGunPreset(id: 1, name: "K98",  gunPartId: 27),
        StarterGunPreset(id: 2, name: "MG42", gunPartId: 54)
    ]
}

// MARK: - Scene Editor Document & Animation/Tween Configs
enum NodeKind: String, Codable, CaseIterable {
    case sprite
    case character
    case brick

    var badge: String {
        switch self {
        case .sprite: return "IMG"
        case .character: return "CHAR"
        case .brick: return "ĐẤT"
        }
    }
}

enum NodeBehavior: String, Codable, CaseIterable, Identifiable {
    case prop
    case solidGround
    case parallaxScroll
    case playableCharacter
    case uiOverlay

    var id: String { rawValue }

    var label: String {
        switch self {
        case .prop: return "Trang trí"
        case .solidGround: return "Đất / Gạch đứng"
        case .parallaxScroll: return "Nền trôi tự động"
        case .playableCharacter: return "Nhân vật chơi"
        case .uiOverlay: return "Giao diện UI"
        }
    }
}

struct CharacterRigConfig: Codable, Equatable {
    var headPartId: Int = 11     // Tóc cam
    var bodyPartId: Int = 8      // SWAT
    var legPartId: Int = 7       // SWAT
    var backPartId: Int = 10     // SWAT
    var gunPartId: Int = 57      // AT
    var previewFrame: Int = 0    // 0..29 in CharInfo[30][7][3]
    var aimAngleDeg: Double = 22
    var autoAnimateInEditor: Bool = true
}

struct SpriteSheetConfig: Codable, Equatable {
    var enabled: Bool = false
    var columns: Int = 1
    var rows: Int = 1
    var frameCount: Int = 1
    var fps: Double = 8.0
    var loop: Bool = true
    var pingPong: Bool = false
    var previewFrame: Int = 0
    var animateInEditor: Bool = true

    var maxGridCells: Int { max(1, columns) * max(1, rows) }
    var activeFrameCount: Int { max(1, min(frameCount, maxGridCells)) }
}

struct FrameSequenceConfig: Codable, Equatable {
    var enabled: Bool = false
    var frameKeys: [String] = []
    var fps: Double = 8.0
    var loop: Bool = true
    var pingPong: Bool = false
    var previewFrame: Int = 0
    var animateInEditor: Bool = true
}

enum TweenPreset: String, CaseIterable, Identifiable {
    case none = "Tắt"
    case float = "Bồng bềnh"
    case patrol = "Qua lại"
    case spin = "Xoay"
    case glow = "Nhấp nháy"

    var id: String { rawValue }
}

struct TweenConfig: Codable, Equatable {
    var previewInEditor: Bool = true

    // Bồng bềnh (vertical bobbing)
    var bobEnabled: Bool = false
    var bobAmplitude: Double = 10.0
    var bobSpeed: Double = 2.2

    // Qua lại A <-> B (ping-pong motion)
    var pingPongEnabled: Bool = false
    var moveDX: Double = 120.0
    var moveDY: Double = 0.0
    var moveDuration: Double = 2.6
    var easeSmooth: Bool = true
    var autoFlipOnReturn: Bool = true

    // Xoay đều (continuous spin)
    var spinEnabled: Bool = false
    var spinSpeedDeg: Double = 90.0

    // Nhấp nháy / Thở (opacity + optional scale pulse)
    var pulseEnabled: Bool = false
    var pulseMinOpacity: Double = 0.35
    var pulseSpeed: Double = 3.2
    var pulseScaleAmount: Double = 0.06

    var hasAnyMotion: Bool {
        bobEnabled || pingPongEnabled || spinEnabled || pulseEnabled
    }
}

struct SceneNode: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var kind: NodeKind
    var behavior: NodeBehavior

    // Reference into ExternalAssetStore
    var assetKey: String? = nil       // relative path for PNG asset
    var brickId: Int? = nil           // for bricks imported from dataMap
    var spriteId: Int? = nil          // for direct 4Small/Big ID from dataImage

    // 2D Transform (in world logical pixels, Y-down like Army 3)
    var x: Double
    var y: Double
    var width: Double                 // full logical width (usually png.width / 4)
    var height: Double                // full logical height (usually png.height / 4)
    var scale: Double = 1.0
    var rotationDeg: Double = 0.0
    var flipX: Bool = false
    var opacity: Double = 1.0
    var zIndex: Int = 0
    var visible: Bool = true
    var locked: Bool = false

    // Behavior parameters
    var scrollSpeedX: Double = 0.0    // px/sec when behavior == .parallaxScroll
    var tileRepeatX: Bool = false
    var characterRig: CharacterRigConfig? = nil

    // v1.1 Optional animation & 60 FPS motion extensions (100% backward compatible with v1 .json!)
    var spriteSheet: SpriteSheetConfig? = nil
    var frameSequence: FrameSequenceConfig? = nil
    var tween: TweenConfig? = nil

    var hasActiveSequence: Bool {
        if let seq = frameSequence, seq.enabled && seq.frameKeys.count >= 2 {
            return true
        }
        return false
    }

    var hasActiveSpriteSheet: Bool {
        if hasActiveSequence { return false }
        if let sheet = spriteSheet, sheet.enabled && (sheet.columns > 1 || sheet.rows > 1) {
            return true
        }
        return false
    }

    var effectiveWidth: Double {
        let baseW: Double
        if let sheet = spriteSheet, sheet.enabled && !hasActiveSequence {
            baseW = width / Double(max(1, sheet.columns))
        } else {
            baseW = width
        }
        return max(12.0, baseW * abs(scale))
    }

    var effectiveHeight: Double {
        let baseH: Double
        if let sheet = spriteSheet, sheet.enabled && !hasActiveSequence {
            baseH = height / Double(max(1, sheet.rows))
        } else {
            baseH = height
        }
        return max(12.0, baseH * abs(scale))
    }
}

struct StudioScene: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var worldWidth: Int = 1000
    var worldHeight: Int = 640
    var skyTopHex: UInt32 = 0x151B2B
    var skyBottomHex: UInt32 = 0x26354D
    var nodes: [SceneNode] = []
    var updatedAt: Date = Date()
}

// MARK: - Play Mode Runtime State
struct PlayProjectile {
    var x: Double
    var y: Double
    var vx: Double
    var vy: Double
    var age: Double = 0
    var trail: [CGPoint] = []
}

struct PlayParticle {
    var x: Double
    var y: Double
    var vx: Double
    var vy: Double
    var life: Double
    var maxLife: Double
    var size: Double
    var hex: UInt32
}

struct PlayRuntimeCharacter {
    var nodeId: UUID
    var x: Double
    var y: Double
    var vx: Double = 0
    var vy: Double = 0
    var facing: Int = 1
    var aimAngleDeg: Double = 22
    var grounded: Bool = false
    var isMoving: Bool = false
    var walkPhase: Double = 0
    var recoil: Double = 0
    var rig: CharacterRigConfig
    var scale: Double
    var standingPlatformId: UUID? = nil
}
