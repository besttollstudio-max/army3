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
    let id: String          // relative path key (e.g. "hot_decrypted/x4/brick/215.png")
    let name: String        // display stem (e.g. "215")
    let category: AssetCategory
    let url: URL
    let fileSize: Int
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

// MARK: - Scene Editor Document & Objects (Unity/Godot-style Scene Graph)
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
    var width: Double                 // logical width (usually png.width / 4)
    var height: Double                // logical height (usually png.height / 4)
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

    var effectiveWidth: Double { max(12.0, width * abs(scale)) }
    var effectiveHeight: Double { max(12.0, height * abs(scale)) }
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

// MARK: - Play Mode Runtime State (non-destructive overlay on top of SceneNodes)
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
}
