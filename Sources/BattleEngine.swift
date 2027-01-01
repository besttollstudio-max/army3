import Foundation
import SwiftUI
import UIKit
import CoreGraphics

// MARK: - Battle Mode & Configuration

enum BattleModeKind: String, Equatable {
    case training      // Luyện tập solo 1v1 với Phiến quân (map Chiến trường #25)
    case duel1v1       // Chiến đấu 1v1 với Bot
    case team2v2       // Đấu đội 2v2 (có kích hoạt buff chỉ số Đồng đội)

    var title: String {
        switch self {
        case .training: return "Luyện tập (Phiến quân)"
        case .duel1v1: return "Chiến đấu 1v1"
        case .team2v2: return "Đấu đội 2v2"
        }
    }
}

enum BattleDifficulty: Int, CaseIterable, Identifiable, Equatable {
    case easy = 0      // Tập sự
    case normal = 1    // Tinh nhuệ
    case hard = 2      // Ác mộng

    var id: Int { rawValue }

    var label: String {
        switch self {
        case .easy: return "Tập sự"
        case .normal: return "Tinh nhuệ"
        case .hard: return "Ác mộng"
        }
    }

    var statMultiplier: Double {
        switch self {
        case .easy: return 0.78
        case .normal: return 1.05
        case .hard: return 1.42
        }
    }

    var aiErrorDeg: Double {
        switch self {
        case .easy: return 7.5
        case .normal: return 3.6
        case .hard: return 1.4
        }
    }

    var aiPowerError: Double {
        switch self {
        case .easy: return 0.13
        case .normal: return 0.065
        case .hard: return 0.028
        }
    }
}

struct BattleLaunchRequest: Equatable {
    let mode: BattleModeKind
    let mapId: Int?
    let difficulty: BattleDifficulty
}

// MARK: - Weapon Ballistics & Visual Spec (đồng bộ 10 nhánh súng + Chiến Giáp Đen Cam + Khỉ Vàng v2)

enum BattleBulletStyle: Equatable {
    case rocket          // AT / M72 / RPG / Javelin / Stinger
    case rifle           // K98 / Garand / Carbine / Dragunov / MG36
    case machineGun      // MG42 / MG60 / M134 / M61 / XM196
    case banana          // Súng chuối
    case shotgun         // Hoa cải / RM-870 / Leone / GP-30 / M1216
    case mortar          // Súng cối / Rocket
    case chicken         // Súng Gà (và Chiến Giáp Đen Cam dùng bản Gà 5-6!)
    case axe             // Rìu / Apache
    case boomerang       // Boomerang (lượn vòng ngược gió)
    case laser           // Lazer (tia năng lượng xuyên gió)
    case goldenMonkey    // Khỉ Vàng v2 (chuối sét tím)
    case itemBomb        // Bom phá đất / B52 / Lựu đạn
    case itemTeleport    // Dịch chuyển tức thời
    case itemLaser       // Đạn Laze vật phẩm
    case itemMeteor      // Mưa sao băng
    case itemMissile4    // Tên lửa x4
    case itemFreeze      // Đóng băng
    case itemWeb         // Tơ nhện
}

struct BattleWeaponBallistics {
    let style: BattleBulletStyle
    let spriteName: String
    let explosionName: String
    let explosionFrames: Int
    let craterRadius: Int
    let bulletsPerShot: Int
    let shotDelaySec: Double
    let spreadDeg: Double
    let gravityScale: CGFloat
    let windScale: CGFloat
    let spinsInFlight: Bool
    let isDarkOrangeChicken: Bool

    static func resolve(weaponItem: ShopItemDef?, equippedSkinId: Int?) -> BattleWeaponBallistics {
        if equippedSkinId == 9600 || weaponItem?.id == 9600 {
            // Chiến Giáp Đen Cam: tạm dùng đạn Gà bậc 5-6 (2 viên, lông gà + sét cam + nổ ex3)
            return BattleWeaponBallistics(
                style: .chicken,
                spriteName: "bull_chicken.png",
                explosionName: "eff_ex3.png",
                explosionFrames: 4,
                craterRadius: 22,
                bulletsPerShot: 2,
                shotDelaySec: 0.16,
                spreadDeg: 3.0,
                gravityScale: 1.0,
                windScale: 1.0,
                spinsInFlight: false,
                isDarkOrangeChicken: true
            )
        }
        if weaponItem?.id == 9504 {
            return BattleWeaponBallistics(
                style: .goldenMonkey,
                spriteName: "bull_2.png",
                explosionName: "eff_electric.png",
                explosionFrames: 4,
                craterRadius: 24,
                bulletsPerShot: 2,
                shotDelaySec: 0.17,
                spreadDeg: 2.5,
                gravityScale: 0.96,
                windScale: 0.95,
                spinsInFlight: true,
                isDarkOrangeChicken: false
            )
        }
        let lower = (weaponItem?.name ?? "AT4").lowercased()
        if lower.contains("k98") || lower.contains("garand") || lower.contains("carbine") || lower.contains("dragunov") || lower.contains("mg36") {
            return BattleWeaponBallistics(style: .rifle, spriteName: "bull_1.png", explosionName: "eff_no.png", explosionFrames: 5, craterRadius: 15, bulletsPerShot: 2, shotDelaySec: 0.13, spreadDeg: 1.2, gravityScale: 0.92, windScale: 0.85, spinsInFlight: false, isDarkOrangeChicken: false)
        } else if lower.contains("mg42") || lower.contains("mg60") || lower.contains("m134") || lower.contains("vulcan") || lower.contains("xm196") || lower.contains("m61") {
            return BattleWeaponBallistics(style: .machineGun, spriteName: "bull_dan.png", explosionName: "eff_no.png", explosionFrames: 5, craterRadius: 12, bulletsPerShot: 3, shotDelaySec: 0.10, spreadDeg: 2.6, gravityScale: 0.95, windScale: 0.95, spinsInFlight: false, isDarkOrangeChicken: false)
        } else if lower.contains("chuối") {
            return BattleWeaponBallistics(style: .banana, spriteName: "bull_2.png", explosionName: "eff_ex3.png", explosionFrames: 4, craterRadius: 20, bulletsPerShot: 2, shotDelaySec: 0.16, spreadDeg: 2.8, gravityScale: 1.0, windScale: 1.05, spinsInFlight: true, isDarkOrangeChicken: false)
        } else if lower.contains("flint") || lower.contains("rm-870") || lower.contains("leone") || lower.contains("gp-30") || lower.contains("m1216") {
            return BattleWeaponBallistics(style: .shotgun, spriteName: "bull_0.png", explosionName: "eff_no.png", explosionFrames: 5, craterRadius: 14, bulletsPerShot: 3, shotDelaySec: 0.04, spreadDeg: 5.5, gravityScale: 1.0, windScale: 1.0, spinsInFlight: false, isDarkOrangeChicken: false)
        } else if lower.contains("cối") || lower.contains("rocket") {
            return BattleWeaponBallistics(style: .mortar, spriteName: "bull_bomb.png", explosionName: "eff_ex3.png", explosionFrames: 4, craterRadius: 28, bulletsPerShot: 1, shotDelaySec: 0.0, spreadDeg: 0.0, gravityScale: 1.12, windScale: 1.1, spinsInFlight: true, isDarkOrangeChicken: false)
        } else if lower.contains("gà") {
            return BattleWeaponBallistics(style: .chicken, spriteName: "bull_chicken.png", explosionName: "eff_ex3.png", explosionFrames: 4, craterRadius: 20, bulletsPerShot: 2, shotDelaySec: 0.16, spreadDeg: 2.4, gravityScale: 1.0, windScale: 1.0, spinsInFlight: false, isDarkOrangeChicken: false)
        } else if lower.contains("rìu") || lower.contains("apache") {
            return BattleWeaponBallistics(style: .axe, spriteName: "bull_3.png", explosionName: "eff_ex3.png", explosionFrames: 4, craterRadius: 22, bulletsPerShot: 1, shotDelaySec: 0.0, spreadDeg: 0.0, gravityScale: 1.04, windScale: 0.9, spinsInFlight: true, isDarkOrangeChicken: false)
        } else if lower.contains("boomerang") {
            return BattleWeaponBallistics(style: .boomerang, spriteName: "bull_4.png", explosionName: "eff_no.png", explosionFrames: 5, craterRadius: 18, bulletsPerShot: 1, shotDelaySec: 0.0, spreadDeg: 0.0, gravityScale: 0.88, windScale: 1.35, spinsInFlight: true, isDarkOrangeChicken: false)
        } else if lower.contains("lazer") {
            return BattleWeaponBallistics(style: .laser, spriteName: "bull_laser.png", explosionName: "eff_electric.png", explosionFrames: 4, craterRadius: 20, bulletsPerShot: 1, shotDelaySec: 0.0, spreadDeg: 0.0, gravityScale: 0.25, windScale: 0.15, spinsInFlight: false, isDarkOrangeChicken: false)
        } else {
            return BattleWeaponBallistics(style: .rocket, spriteName: "bull_rocket.png", explosionName: "eff_ex3.png", explosionFrames: 4, craterRadius: 23, bulletsPerShot: 1, shotDelaySec: 0.0, spreadDeg: 0.0, gravityScale: 1.0, windScale: 1.0, spinsInFlight: false, isDarkOrangeChicken: false)
        }
    }
}

// MARK: - Destructible Terrain Buffer (1px x1 mask + dynamic CGImage)

final class BattleTerrainBuffer {
    let width: Int
    let height: Int
    private var pixels: [UInt8] // RGBA8888
    private(set) var renderedImage: UIImage?

    init(map: BattleMapDef) {
        self.width = max(320, map.width)
        self.height = max(300, map.height)
        self.pixels = [UInt8](repeating: 0, count: self.width * self.height * 4)
        buildInitialTerrain(map: map)
    }

    private func buildInitialTerrain(map: BattleMapDef) {
        let store = Army3AssetStore.shared
        let cs = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)

        pixels.withUnsafeMutableBytes { rawBuf in
            guard let basePtr = rawBuf.baseAddress,
                  let ctx = CGContext(
                      data: basePtr,
                      width: width,
                      height: height,
                      bitsPerComponent: 8,
                      bytesPerRow: width * 4,
                      space: cs,
                      bitmapInfo: bitmapInfo.rawValue
                  ) else { return }

            // Flip Y so y=0 is top (matching dataMap coordinates)
            ctx.translateBy(x: 0.0, y: CGFloat(height))
            ctx.scaleBy(x: 1.0, y: -1.0)

            for entry in map.bricks where entry.count >= 3 {
                let bid = entry[0]
                let bx = CGFloat(entry[1])
                let by = CGFloat(entry[2])
                guard let img = store.battleImage(named: "brick_\(bid).png"),
                      let cg = img.cgImage else { continue }
                // Bricks were saved at x2 (0.5x of x4), so logical x1 size is width*0.5 x height*0.5
                let bw = CGFloat(cg.width) * 0.5
                let bh = CGFloat(cg.height) * 0.5
                ctx.saveGState()
                ctx.translateBy(x: bx, y: by + bh)
                ctx.scaleBy(x: 1.0, y: -1.0)
                ctx.draw(cg, in: CGRect(x: 0.0, y: 0.0, width: bw, height: bh))
                ctx.restoreGState()
            }
        }
        rebuildImage()
    }

    func isSolid(x: Int, y: Int) -> Bool {
        guard x >= 0 && x < width && y >= 0 && y < height else { return false }
        let idx = (y * width + x) * 4 + 3
        return pixels[idx] > 42
    }

    func groundY(nearX x: Int, startY: Int) -> Int? {
        let cx = max(0, min(width - 1, x))
        let sy = max(0, min(height - 1, startY))
        // If inside solid, scan upward slightly to stand on surface
        if isSolid(x: cx, y: sy) {
            var y = sy
            var steps = 0
            while y > 0 && isSolid(x: cx, y: y - 1) && steps < 28 {
                y -= 1
                steps += 1
            }
            return y
        }
        // Otherwise scan downward to find ground
        for y in sy..<height {
            if isSolid(x: cx, y: y) {
                return y
            }
        }
        return nil
    }

    func carveCrater(centerX: Int, centerY: Int, radius: Int) {
        let r = max(6, radius)
        let rRim = r + 3
        let rSq = r * r
        let rRimSq = rRim * rRim

        let minX = max(0, centerX - rRim)
        let maxX = min(width - 1, centerX + rRim)
        let minY = max(0, centerY - rRim)
        let maxY = min(height - 1, centerY + rRim)
        guard minX <= maxX && minY <= maxY else { return }

        var dirty = false
        for y in minY...maxY {
            let dy = y - centerY
            let dy2 = dy * dy
            let rowOff = y * width
            for x in minX...maxX {
                let dx = x - centerX
                let d2 = dx * dx + dy2
                let idx = (rowOff + x) * 4
                let a = pixels[idx + 3]
                if a == 0 { continue }
                if d2 <= rSq {
                    pixels[idx] = 0
                    pixels[idx + 1] = 0
                    pixels[idx + 2] = 0
                    pixels[idx + 3] = 0
                    dirty = true
                } else if d2 <= rRimSq {
                    // Scorched rim matching /hole2/
                    pixels[idx] = UInt8(Int(pixels[idx]) * 45 / 100)
                    pixels[idx + 1] = UInt8(Int(pixels[idx + 1]) * 38 / 100)
                    pixels[idx + 2] = UInt8(Int(pixels[idx + 2]) * 30 / 100)
                    dirty = true
                }
            }
        }
        if dirty {
            rebuildImage()
        }
    }

    private func rebuildImage() {
        let cs = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGBitmapInfo(rawValue: CGImageAlphaInfo.premultipliedLast.rawValue)
        let data = Data(pixels)
        guard let provider = CGDataProvider(data: data as CFData),
              let cg = CGImage(
                  width: width,
                  height: height,
                  bitsPerComponent: 8,
                  bitsPerPixel: 32,
                  bytesPerRow: width * 4,
                  space: cs,
                  bitmapInfo: bitmapInfo,
                  provider: provider,
                  decode: nil,
                  shouldInterpolate: false,
                  intent: .defaultIntent
              ) else { return }
        renderedImage = UIImage(cgImage: cg, scale: 1.0, orientation: .up)
    }
}

// MARK: - Battle Entities

struct BattleFighter: Identifiable {
    let id: Int
    let name: String
    let isPlayer: Bool
    let team: Int          // 0 = Phe người chơi, 1 = Phe địch
    let loadout: ArmyClassicLoadout
    let rankIconId: Int
    let ballistics: BattleWeaponBallistics

    var x: CGFloat
    var y: CGFloat
    var vy: CGFloat = 0.0
    var facingRight: Bool
    var aimAngleDeg: CGFloat = 35.0 // góc bắn nội bộ -45..+90
    var isAlive: Bool = true
    var isWalking: Bool = false
    var recoilTimer: Double = 0.0

    var maxHP: Int
    var hp: Int
    var damage: Int
    var defReductionPct: Double
    var luckPct: Double
    var reloadTime: Int
    var reloadClock: Int
    var maxMovePx: CGFloat
    var moveLeftPx: CGFloat
    var piercePct: Int
    var lifestealPct: Int
    var regenPct: Int
    var teamStat: Int

    var powMeter: Double = 0.0 // 0..100
    var powArmed: Bool = false
    var pendingShotsMultiplier: Int = 1 // Bắn x2 = 2
    var pierceBuffTurns: Int = 0
    var vampireBuffTurns: Int = 0
    var invisibleTurns: Int = 0
    var frozenTurns: Int = 0
    var moveBoostFactor: CGFloat = 1.0
    var pendingItemOverride: Int? = nil // 221 teleport, 226 bomb, 227 grenade, 228 B52, 235 laser, 238 missilex4, 240 meteor, 247 freeze
    var damageTakenLastTurn: Int = 0
    var lastPowerRatio: CGFloat = 0.55

    var displayCf: Int {
        if recoilTimer > 0.0 {
            return aimBaseCf + 12
        }
        if isWalking {
            return 2 + (Int(x * 0.25) % 5 + 5) % 5
        }
        return aimBaseCf
    }

    var aimBaseCf: Int {
        if aimAngleDeg < -30.0 { return 17 }
        if aimAngleDeg < -10.0 { return 16 }
        if aimAngleDeg < 12.0 { return 11 }
        if aimAngleDeg < 30.0 { return 12 }
        if aimAngleDeg < 50.0 { return 13 }
        if aimAngleDeg < 70.0 { return 14 }
        return 15
    }
}

struct BattleProjectile: Identifiable {
    let id = UUID()
    let shooterId: Int
    let shooterTeam: Int
    let style: BattleBulletStyle
    let spriteName: String
    let explosionName: String
    let explosionFrames: Int
    let craterRadius: Int
    let baseDamage: Int
    let isPow: Bool
    let isDarkOrangeChicken: Bool
    let gravityScale: CGFloat
    let windScale: CGFloat
    let spinsInFlight: Bool
    let boomerangReverseDir: CGFloat // non-zero for boomerang

    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var age: Double = 0.0
    var rotationDeg: Double = 0.0
    var trail: [CGPoint] = []
}

struct BattleExplosionVFX: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let spriteName: String
    let frameCount: Int
    let radius: CGFloat
    let isFeatherBurst: Bool
    let isPurpleSpark: Bool
    var age: Double = 0.0
    let duration: Double
}

struct BattleFloatingText: Identifiable {
    let id = UUID()
    let text: String
    let color: Color
    var x: CGFloat
    var y: CGFloat
    var age: Double = 0.0
    let duration: Double = 1.25
}

struct BattleQueuedShot {
    let delayRemaining: Double
    let shooterId: Int
    let angleDeg: CGFloat
    let powerRatio: CGFloat
    let styleOverride: BattleBulletStyle?
    let damageScale: Double
    let isPow: Bool
}

struct BattleItemSlotState: Identifiable {
    let id: UUID
    let itemId: Int
    let name: String
    let iconId: Int
    var used: Bool = false
}

struct BattleResultSummary {
    let victory: Bool
    let modeTitle: String
    let mapName: String
    let kills: Int
    let deaths: Int
    let damageDealt: Int
    let rewardXu: Int
    let rewardNgoc: Int
    let rewardExp: Int
    let leveledUp: Bool
    let newLevel: Int
}

// MARK: - Battle Engine (60 FPS Artillery Physics + Turn Loop + AI)

final class ArmyBattleEngine: ObservableObject {
    static let baseGravity: CGFloat = 310.0
    static let baseWindAccel: CGFloat = 24.0
    static let maxLaunchSpeed: CGFloat = 560.0
    static let minLaunchSpeed: CGFloat = 95.0

    let mode: BattleModeKind
    let difficulty: BattleDifficulty
    let mapDef: BattleMapDef
    let terrain: BattleTerrainBuffer

    @Published var frameTick: UInt64 = 0
    @Published var elapsedTime: Double = 0.0
    @Published var fighters: [BattleFighter] = []
    @Published var projectiles: [BattleProjectile] = []
    @Published var explosions: [BattleExplosionVFX] = []
    @Published var floatingTexts: [BattleFloatingText] = []
    @Published var itemSlots: [BattleItemSlotState] = []

    @Published var activeFighterIndex: Int = 0
    @Published var wind: Int = 0              // -5 ... +5
    @Published var windFreezeTurns: Int = 0
    @Published var turnNumber: Int = 1
    @Published var turnBannerText: String = ""
    @Published var isChargingShot: Bool = false
    @Published var chargePower: CGFloat = 0.0 // 0.0 ... 1.0
    @Published var cameraX: CGFloat = 300.0
    @Published var cameraY: CGFloat = 300.0
    @Published var battleResult: BattleResultSummary? = nil

    var moveInputDir: Int = 0     // -1 left, 0 idle, +1 right
    var angleInputDir: Int = 0    // -1 down, 0 idle, +1 up
    private var chargeGoingUp: Bool = true
    private var queuedShots: [BattleQueuedShot] = []
    private var awaitingTurnAdvance: Bool = false
    private var turnAdvanceDelay: Double = 0.0
    private var aiThinkTimer: Double = 0.0
    private var aiHasFiredThisTurn: Bool = false

    private var playerKills: Int = 0
    private var playerDeaths: Int = 0
    private var playerDamageDealt: Int = 0

    private var displayLink: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0.0
    private weak var inventoryRef: PlayerInventoryStore?

    var waterY: CGFloat { CGFloat(mapDef.height) - 18.0 }

    var activeFighter: BattleFighter? {
        guard activeFighterIndex >= 0 && activeFighterIndex < fighters.count else { return nil }
        return fighters[activeFighterIndex]
    }

    var isPlayerTurnInteractive: Bool {
        guard battleResult == nil,
              !awaitingTurnAdvance,
              projectiles.isEmpty,
              queuedShots.isEmpty,
              let cur = activeFighter else { return false }
        return cur.isPlayer && cur.isAlive && cur.frozenTurns <= 0
    }

    init(
        request: BattleLaunchRequest,
        playerName: String,
        inventory: PlayerInventoryStore
    ) {
        self.mode = request.mode
        self.difficulty = request.difficulty
        self.inventoryRef = inventory

        let maps = Army3AssetStore.shared.battleMaps
        let fallbackMap = BattleMapDef(id: 25, name: "Chiến trường", bgId: 20, width: 600, height: 650, bricks: [], spawns: [[154, 451], [451, 455]])
        if request.mode == .training {
            self.mapDef = maps.first(where: { $0.id == 25 }) ?? maps.first ?? fallbackMap
        } else if let mid = request.mapId, let found = maps.first(where: { $0.id == mid }) {
            self.mapDef = found
        } else {
            self.mapDef = maps.randomElement() ?? fallbackMap
        }
        self.terrain = BattleTerrainBuffer(map: self.mapDef)

        setupFighters(playerName: playerName, inventory: inventory)
        setupBaloItems(inventory: inventory)
        beginNextTurn(isFirstTurn: true)
    }

    deinit {
        stop()
    }

    func start() {
        guard displayLink == nil else { return }
        lastTimestamp = 0.0
        let link = CADisplayLink(target: self, selector: #selector(onTick(_:)))
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    private func spawnPoint(index: Int) -> (CGFloat, CGFloat) {
        if index < mapDef.spawns.count && mapDef.spawns[index].count >= 2 {
            let sx = max(36, min(mapDef.width - 36, mapDef.spawns[index][0]))
            let sy = max(40, min(mapDef.height - 40, mapDef.spawns[index][1]))
            let gy = terrain.groundY(nearX: sx, startY: max(0, sy - 40)) ?? sy
            return (CGFloat(sx), CGFloat(gy))
        }
        let frac: CGFloat = (index % 2 == 0) ? 0.24 : 0.76
        let sx = Int(CGFloat(mapDef.width) * frac)
        let gy = terrain.groundY(nearX: sx, startY: 40) ?? (mapDef.height - 140)
        return (CGFloat(sx), CGFloat(gy))
    }

    private func setupFighters(playerName: String, inventory: PlayerInventoryStore) {
        let sum = inventory.computedCombatSummary()
        let weaponDef = inventory.equippedByType[5].flatMap { inventory.itemDef(forId: $0) }
        let pBallistics = BattleWeaponBallistics.resolve(weaponItem: weaponDef, equippedSkinId: inventory.loadout.equippedSkinItemId)
        let pName = playerName.isEmpty ? "Chiến Binh" : playerName
        let sp0 = spawnPoint(index: 0)

        let playerFighter = BattleFighter(
            id: 0,
            name: pName,
            isPlayer: true,
            team: 0,
            loadout: inventory.loadout,
            rankIconId: sum.rankIconId,
            ballistics: pBallistics,
            x: sp0.0,
            y: sp0.1,
            facingRight: sp0.0 < CGFloat(mapDef.width) * 0.5,
            aimAngleDeg: 35.0,
            maxHP: max(800, sum.maxHP),
            hp: max(800, sum.maxHP),
            damage: max(80, sum.damage),
            defReductionPct: sum.defReductionPct,
            luckPct: sum.luckPct,
            reloadTime: max(100, sum.reloadTime),
            reloadClock: 0,
            maxMovePx: CGFloat(max(50, sum.movePx)),
            moveLeftPx: CGFloat(max(50, sum.movePx)),
            piercePct: sum.piercePct,
            lifestealPct: sum.lifestealPct,
            regenPct: sum.regenPct,
            teamStat: sum.teamStat
        )

        var list: [BattleFighter] = [playerFighter]

        if mode == .training {
            // Luyện tập gốc: solo 1v1 với Bot Phiến quân (Nón IS I part 159 + Bộ Cảm Tử parts 177/178/180 + AT4 part 57)
            let sp1 = spawnPoint(index: 1)
            var rebelLoadout = ArmyClassicLoadout(hairIndex: 1, outfitIndex: 0, weaponIndex: 0)
            rebelLoadout.hairRemoved = true
            rebelLoadout.overrideHatPartId = 159
            rebelLoadout.overrideLegPartId = 177
            rebelLoadout.overrideBodyPartId = 178
            rebelLoadout.overrideBagPartId = 180
            rebelLoadout.overrideGunPartId = 57
            let rebelHP = max(900, Int(Double(sum.maxHP) * 0.72))
            let rebelDmg = max(95, Int(Double(sum.damage) * 0.58))
            let rebel = BattleFighter(
                id: 1,
                name: "Phiến quân",
                isPlayer: false,
                team: 1,
                loadout: rebelLoadout,
                rankIconId: 1300,
                ballistics: BattleWeaponBallistics.resolve(weaponItem: inventory.itemDef(forId: 110), equippedSkinId: nil),
                x: sp1.0,
                y: sp1.1,
                facingRight: sp1.0 < sp0.0,
                aimAngleDeg: 40.0,
                maxHP: rebelHP,
                hp: rebelHP,
                damage: rebelDmg,
                defReductionPct: 8.0,
                luckPct: 6.0,
                reloadTime: 290,
                reloadClock: 60,
                maxMovePx: 55.0,
                moveLeftPx: 55.0,
                piercePct: 0,
                lifestealPct: 0,
                regenPct: 0,
                teamStat: 0
            )
            list.append(rebel)
        } else {
            let mult = difficulty.statMultiplier
            let botWeaponIds = [110, 112, 121, 130, 140, 151, 160, 170, 180, 190, 200]
            func makeBot(id: Int, name: String, team: Int, spIdx: Int, outfitIdx: Int) -> BattleFighter {
                let sp = spawnPoint(index: spIdx)
                let wid = botWeaponIds[(id * 3 + mapDef.id) % botWeaponIds.count]
                let wDef = inventory.itemDef(forId: wid)
                var lo = ArmyClassicLoadout(hairIndex: id % 5, outfitIndex: outfitIdx % 5, weaponIndex: 0)
                if let wp = wDef?.partId, wp >= 0 { lo.overrideGunPartId = wp }
                if difficulty == .hard && team == 1 {
                    // Bot Ác mộng mặc đồ Công Nghệ!
                    lo.overrideLegPartId = 387
                    lo.overrideBodyPartId = 388
                    lo.overrideBagPartId = 390
                    lo.equippedBagItemId = 517
                }
                let hp = max(1000, Int(Double(sum.maxHP) * mult * (team == 0 ? 0.92 : 1.0)))
                let dmg = max(110, Int(Double(sum.damage) * mult * (team == 0 ? 0.90 : 0.88)))
                let defPct = min(48.0, max(6.0, sum.defReductionPct * mult))
                let luckP = min(65.0, max(8.0, sum.luckPct * mult))
                return BattleFighter(
                    id: id,
                    name: name,
                    isPlayer: false,
                    team: team,
                    loadout: lo,
                    rankIconId: difficulty == .hard ? 1294 : (difficulty == .normal ? 1274 : 1255),
                    ballistics: BattleWeaponBallistics.resolve(weaponItem: wDef, equippedSkinId: nil),
                    x: sp.0,
                    y: sp.1,
                    facingRight: sp.0 < CGFloat(mapDef.width) * 0.5,
                    aimAngleDeg: 40.0,
                    maxHP: hp,
                    hp: hp,
                    damage: dmg,
                    defReductionPct: defPct,
                    luckPct: luckP,
                    reloadTime: max(180, wDef?.flatStatBonuses().reload ?? 280),
                    reloadClock: id * 45,
                    maxMovePx: 65.0,
                    moveLeftPx: 65.0,
                    piercePct: difficulty == .hard ? 6 : 0,
                    lifestealPct: 0,
                    regenPct: 0,
                    teamStat: team == 0 ? sum.teamStat / 2 : 20
                )
            }

            if mode == .duel1v1 {
                list.append(makeBot(id: 1, name: difficulty == .hard ? "Đặc nhiệm Đỏ" : "Lính Đánh Thuê", team: 1, spIdx: 1, outfitIdx: 2))
            } else {
                // 2v2: Player + Đồng đội vs 2 Địch
                list.append(makeBot(id: 1, name: "Đồng đội SWAT", team: 0, spIdx: 2, outfitIdx: 0))
                list.append(makeBot(id: 2, name: "Xạ thủ Địch", team: 1, spIdx: 1, outfitIdx: 1))
                list.append(makeBot(id: 3, name: "Pháo thủ Địch", team: 1, spIdx: 3, outfitIdx: 3))
            }
        }

        self.fighters = list
        self.cameraX = sp0.0
        self.cameraY = sp0.1 - 30.0
    }

    private func setupBaloItems(inventory: PlayerInventoryStore) {
        var slots: [BattleItemSlotState] = []
        for s in inventory.combatBaloSlots {
            if let def = inventory.itemDef(forId: s.itemId), def.itype == 10 {
                slots.append(BattleItemSlotState(id: s.id, itemId: def.id, name: def.name, iconId: def.iconId, used: false))
            }
        }
        // Trong chế độ Luyện tập, tặng sẵn 2 item mẫu nếu người chơi chưa xếp Ba lô để thử nghiệm
        if mode == .training && slots.isEmpty {
            if let heal = inventory.itemDef(forId: 220) {
                slots.append(BattleItemSlotState(id: UUID(), itemId: heal.id, name: heal.name, iconId: heal.iconId, used: false))
            }
            if let x2 = inventory.itemDef(forId: 222) {
                slots.append(BattleItemSlotState(id: UUID(), itemId: x2.id, name: x2.name, iconId: x2.iconId, used: false))
            }
        }
        self.itemSlots = slots
    }

    // MARK: - Player Controls

    func beginChargeShot() {
        guard isPlayerTurnInteractive else { return }
        isChargingShot = true
        chargePower = 0.0
        chargeGoingUp = true
    }

    func releaseChargeShot() {
        guard isChargingShot else { return }
        isChargingShot = false
        let power = max(0.08, min(1.0, chargePower))
        fireActiveFighter(powerRatio: power)
    }

    func skipCurrentTurn() {
        guard isPlayerTurnInteractive else { return }
        fighters[activeFighterIndex].reloadClock += max(90, fighters[activeFighterIndex].reloadTime / 2)
        spawnFloatingText("BỎ LƯỢT", color: Color.white, x: fighters[activeFighterIndex].x, y: fighters[activeFighterIndex].y - 54.0)
        scheduleNextTurn(delay: 0.45)
    }

    func togglePow() {
        guard isPlayerTurnInteractive else { return }
        guard fighters[activeFighterIndex].powMeter >= 100.0 else { return }
        fighters[activeFighterIndex].powArmed.toggle()
        let txt = fighters[activeFighterIndex].powArmed ? "BẬT POW!" : "TẮT POW"
        spawnFloatingText(txt, color: Color(red: 1.0, green: 0.42, blue: 0.14), x: fighters[activeFighterIndex].x, y: fighters[activeFighterIndex].y - 60.0)
    }

    func useBaloItem(slotId: UUID) {
        guard isPlayerTurnInteractive else { return }
        guard let sIdx = itemSlots.firstIndex(where: { $0.id == slotId }), !itemSlots[sIdx].used else { return }
        let iid = itemSlots[sIdx].itemId
        let name = itemSlots[sIdx].name
        itemSlots[sIdx].used = true

        let fx = fighters[activeFighterIndex].x
        let fy = fighters[activeFighterIndex].y

        switch iid {
        case 220: // Cứu thương +350 HP (+ bonus Đồng đội)
            let heal = 350 + fighters[activeFighterIndex].teamStat * 2
            fighters[activeFighterIndex].hp = min(fighters[activeFighterIndex].maxHP, fighters[activeFighterIndex].hp + heal)
            spawnFloatingText("+\(heal) HP", color: Color.green, x: fx, y: fy - 56.0)
        case 251: // Hồi 50% HP
            let heal = fighters[activeFighterIndex].maxHP / 2
            fighters[activeFighterIndex].hp = min(fighters[activeFighterIndex].maxHP, fighters[activeFighterIndex].hp + heal)
            spawnFloatingText("+\(heal) HP", color: Color.green, x: fx, y: fy - 56.0)
        case 252: // Hồi 100% HP
            let heal = fighters[activeFighterIndex].maxHP - fighters[activeFighterIndex].hp
            fighters[activeFighterIndex].hp = fighters[activeFighterIndex].maxHP
            spawnFloatingText("+\(max(1, heal)) HP", color: Color.green, x: fx, y: fy - 56.0)
        case 230: // Cứu thương đồng đội
            let heal = 250 + fighters[activeFighterIndex].teamStat * 3
            for i in fighters.indices where fighters[i].isAlive && fighters[i].team == 0 {
                fighters[i].hp = min(fighters[i].maxHP, fighters[i].hp + heal)
                spawnFloatingText("+\(heal) HP", color: Color.green, x: fighters[i].x, y: fighters[i].y - 56.0)
            }
        case 222: // Bắn 2 lần
            fighters[activeFighterIndex].pendingShotsMultiplier = 2
            spawnFloatingText("BẮN x2!", color: Color.yellow, x: fx, y: fy - 56.0)
        case 223: // Di chuyển x2
            fighters[activeFighterIndex].moveBoostFactor = 2.0
            fighters[activeFighterIndex].moveLeftPx = fighters[activeFighterIndex].maxMovePx * 2.0
            spawnFloatingText("DI CHUYỂN x2", color: Color.cyan, x: fx, y: fy - 56.0)
        case 225: // Ngưng gió 5 lượt
            wind = 0
            windFreezeTurns = 5
            spawnFloatingText("NGƯNG GIÓ!", color: Color.cyan, x: fx, y: fy - 56.0)
        case 224, 253: // Tàng hình / Vô hình
            fighters[activeFighterIndex].invisibleTurns = 2
            spawnFloatingText(iid == 253 ? "VÔ HÌNH!" : "TÀNG HÌNH!", color: Color.purple, x: fx, y: fy - 56.0)
        case 254: // Ma cà rồng
            fighters[activeFighterIndex].vampireBuffTurns = 2
            spawnFloatingText("MA CÀ RỒNG!", color: Color.red, x: fx, y: fy - 56.0)
        case 296: // Nộ khí tăng nhanh
            fighters[activeFighterIndex].powMeter = 100.0
            fighters[activeFighterIndex].powArmed = true
            spawnFloatingText("ĐẦY POW!", color: Color.orange, x: fx, y: fy - 56.0)
        case 298: // Xuyên giáp
            fighters[activeFighterIndex].pierceBuffTurns = 3
            spawnFloatingText("XUYÊN GIÁP!", color: Color.orange, x: fx, y: fy - 56.0)
        case 221, 226, 227, 228, 235, 238, 240, 247, 229: // Đạn vật phẩm bắn ra ở phát tiếp theo
            fighters[activeFighterIndex].pendingItemOverride = iid
            spawnFloatingText(name.uppercased(), color: Color.yellow, x: fx, y: fy - 58.0)
        default:
            spawnFloatingText(name, color: Color.yellow, x: fx, y: fy - 56.0)
        }
    }

    // MARK: - Firing & Ballistics

    private func fireActiveFighter(powerRatio: CGFloat) {
        guard activeFighterIndex < fighters.count else { return }
        let idx = activeFighterIndex
        fighters[idx].lastPowerRatio = powerRatio
        fighters[idx].recoilTimer = 0.28

        let mult = max(1, fighters[idx].pendingShotsMultiplier)
        fighters[idx].pendingShotsMultiplier = 1

        let itemOvr = fighters[idx].pendingItemOverride
        fighters[idx].pendingItemOverride = nil

        let angle = fighters[idx].aimAngleDeg
        let firedWithPow = fighters[idx].powArmed
        var delayAcc = 0.0

        for volley in 0..<mult {
            if let ovr = itemOvr {
                let (style, count, dStep): (BattleBulletStyle, Int, Double) = {
                    switch ovr {
                    case 221: return (.itemTeleport, 1, 0.0)
                    case 226, 227: return (.itemBomb, 1, 0.0)
                    case 228: return (.itemBomb, 3, 0.14)
                    case 235: return (.itemLaser, 1, 0.0)
                    case 238: return (.itemMissile4, 4, 0.10)
                    case 240: return (.itemMeteor, 4, 0.14)
                    case 247: return (.itemFreeze, 1, 0.0)
                    case 229: return (.itemWeb, 1, 0.0)
                    default:  return (.itemBomb, 1, 0.0)
                    }
                }()
                for k in 0..<count {
                    let spread = count > 1 ? CGFloat(k - count / 2) * 3.0 : 0.0
                    queuedShots.append(BattleQueuedShot(
                        delayRemaining: delayAcc,
                        shooterId: fighters[idx].id,
                        angleDeg: angle + spread,
                        powerRatio: powerRatio,
                        styleOverride: style,
                        damageScale: ovr == 228 ? 0.65 : (ovr == 238 || ovr == 240 ? 0.50 : 1.25),
                        isPow: firedWithPow
                    ))
                    delayAcc += dStep
                }
            } else {
                let b = fighters[idx].ballistics
                let count = max(1, b.bulletsPerShot)
                let perBulletDmgScale = (count == 1) ? 1.0 : (count == 2 ? 0.62 : 0.44)
                for k in 0..<count {
                    let spread = count > 1 ? CGFloat(Double(k) - Double(count - 1) * 0.5) * CGFloat(b.spreadDeg) : 0.0
                    queuedShots.append(BattleQueuedShot(
                        delayRemaining: delayAcc,
                        shooterId: fighters[idx].id,
                        angleDeg: angle + spread,
                        powerRatio: powerRatio,
                        styleOverride: nil,
                        damageScale: perBulletDmgScale,
                        isPow: firedWithPow
                    ))
                    delayAcc += b.shotDelaySec
                }
            }
            if volley + 1 < mult { delayAcc += 0.34 }
        }

        // Cập nhật đồng hồ nạp đạn chuẩn $hnk (càng thấp càng sớm tới lượt kế)
        fighters[idx].reloadClock += fighters[idx].reloadTime
        if fighters[idx].powArmed {
            fighters[idx].powMeter = 0.0
            fighters[idx].powArmed = false
        }
        awaitingTurnAdvance = true
        turnAdvanceDelay = 0.65
    }

    private func spawnProjectile(from shot: BattleQueuedShot) {
        guard let shooter = fighters.first(where: { $0.id == shot.shooterId }) else { return }
        let isPow = shot.isPow
        let dir: CGFloat = shooter.facingRight ? 1.0 : -1.0
        let rad = Double(shot.angleDeg) * Double.pi / 180.0
        let speed = Self.minLaunchSpeed + (Self.maxLaunchSpeed - Self.minLaunchSpeed) * shot.powerRatio
        let vx = dir * speed * CGFloat(Foundation.cos(rad))
        let vy = -speed * CGFloat(Foundation.sin(rad))

        let startX = shooter.x + dir * 14.0
        let startY = shooter.y - 26.0

        let b = shooter.ballistics
        let style = shot.styleOverride ?? b.style
        let sprite: String
        let effName: String
        let effFrames: Int
        var crater = b.craterRadius
        var gScale = b.gravityScale
        var wScale = b.windScale
        var spins = b.spinsInFlight

        switch style {
        case .itemTeleport:
            sprite = "bull_special.png"; effName = "eff_teleport.png"; effFrames = 4; crater = 0; spins = true
        case .itemBomb:
            sprite = "bull_bomb.png"; effName = "eff_nuke.png"; effFrames = 4; crater = 34; spins = true
        case .itemLaser:
            sprite = "bull_laser.png"; effName = "eff_electric.png"; effFrames = 4; crater = 22; gScale = 0.20; wScale = 0.10; spins = false
        case .itemMissile4:
            sprite = "bull_missile.png"; effName = "eff_ex3.png"; effFrames = 4; crater = 20; spins = false
        case .itemMeteor:
            sprite = "bull_meteor.png"; effName = "eff_ex3.png"; effFrames = 4; crater = 26; spins = true
        case .itemFreeze:
            sprite = "bull_grenade.png"; effName = "eff_electric.png"; effFrames = 4; crater = 14; spins = true
        case .itemWeb:
            sprite = "bull_web.png"; effName = "eff_khoi.png"; effFrames = 5; crater = 8; spins = true
        default:
            sprite = b.spriteName; effName = b.explosionName; effFrames = b.explosionFrames
        }

        if isPow { crater = Int(Double(crater) * 1.35) }
        let powMult = isPow ? 1.40 : 1.0
        // Buff Đồng đội trong chế độ 2v2: mỗi 20 điểm Đồng đội cộng +1% sát thương cho đội (tối đa +25%)
        let teamBuff = (mode == .team2v2) ? (1.0 + min(0.25, Double(shooter.teamStat) / 2000.0)) : 1.0
        let rawDmg = max(12, Int((Double(shooter.damage) * shot.damageScale * powMult * teamBuff).rounded()))

        let proj = BattleProjectile(
            shooterId: shooter.id,
            shooterTeam: shooter.team,
            style: style,
            spriteName: sprite,
            explosionName: effName,
            explosionFrames: effFrames,
            craterRadius: crater,
            baseDamage: rawDmg,
            isPow: isPow,
            isDarkOrangeChicken: b.isDarkOrangeChicken && shot.styleOverride == nil,
            gravityScale: gScale,
            windScale: wScale,
            spinsInFlight: spins,
            boomerangReverseDir: (style == .boomerang) ? -dir : 0.0,
            x: startX,
            y: startY,
            vx: vx,
            vy: vy,
            rotationDeg: Foundation.atan2(Double(vy), Double(vx)) * 180.0 / Double.pi
        )
        projectiles.append(proj)
    }

    // MARK: - 60 FPS Simulation Loop

    @objc private func onTick(_ link: CADisplayLink) {
        let now = link.timestamp
        let dt: Double
        if lastTimestamp == 0.0 {
            dt = 1.0 / 60.0
        } else {
            dt = min(max(now - lastTimestamp, 1.0 / 120.0), 1.0 / 25.0)
        }
        lastTimestamp = now
        elapsedTime += dt

        updateInteractiveControls(dt: dt)
        updateQueuedShots(dt: dt)
        updateProjectiles(dt: dt)
        updateFighterPhysics(dt: dt)
        updateEffectsAndText(dt: dt)
        updateAIAndTurns(dt: dt)
        updateCamera(dt: dt)

        frameTick &+= 1
    }

    private func updateInteractiveControls(dt: Double) {
        for i in fighters.indices {
            if fighters[i].recoilTimer > 0.0 {
                fighters[i].recoilTimer = max(0.0, fighters[i].recoilTimer - dt)
            }
            fighters[i].isWalking = false
        }

        guard isPlayerTurnInteractive else { return }
        let idx = activeFighterIndex

        // Điều chỉnh góc ngắm (-45..+90)
        if angleInputDir != 0 {
            let nextAngle = fighters[idx].aimAngleDeg + CGFloat(angleInputDir) * 68.0 * CGFloat(dt)
            fighters[idx].aimAngleDeg = min(max(nextAngle, -45.0), 90.0)
        }

        // Di chuyển trái / phải (tốn moveLeftPx theo chỉ số Tốc độ)
        if moveInputDir != 0 && !isChargingShot {
            let dir = CGFloat(moveInputDir)
            fighters[idx].facingRight = (moveInputDir > 0)
            if fighters[idx].moveLeftPx > 0.0 {
                let step = min(fighters[idx].moveLeftPx, 64.0 * CGFloat(dt))
                let nextX = min(max(fighters[idx].x + dir * step, 18.0), CGFloat(mapDef.width) - 18.0)
                let curY = Int(fighters[idx].y)
                // Cho phép leo bậc nhỏ <= 12px
                if let newG = terrain.groundY(nearX: Int(nextX), startY: max(0, curY - 12)), newG <= curY + 14 {
                    fighters[idx].x = nextX
                    fighters[idx].y = CGFloat(newG)
                    fighters[idx].moveLeftPx = max(0.0, fighters[idx].moveLeftPx - step)
                    fighters[idx].isWalking = true
                } else if !terrain.isSolid(x: Int(nextX), y: max(0, curY - 6)) {
                    fighters[idx].x = nextX
                    fighters[idx].moveLeftPx = max(0.0, fighters[idx].moveLeftPx - step)
                    fighters[idx].isWalking = true
                }
            }
        }

        // Giữ nút bắn để tăng/giảm thanh lực (0..100%)
        if isChargingShot {
            let speed: CGFloat = 0.78
            if chargeGoingUp {
                chargePower += speed * CGFloat(dt)
                if chargePower >= 1.0 { chargePower = 1.0; chargeGoingUp = false }
            } else {
                chargePower -= speed * CGFloat(dt)
                if chargePower <= 0.05 { chargePower = 0.05; chargeGoingUp = true }
            }
        }
    }

    private func updateQueuedShots(dt: Double) {
        guard !queuedShots.isEmpty else { return }
        var remaining: [BattleQueuedShot] = []
        for s in queuedShots {
            let nextD = s.delayRemaining - dt
            if nextD <= 0.0 {
                spawnProjectile(from: s)
            } else {
                remaining.append(BattleQueuedShot(
                    delayRemaining: nextD,
                    shooterId: s.shooterId,
                    angleDeg: s.angleDeg,
                    powerRatio: s.powerRatio,
                    styleOverride: s.styleOverride,
                    damageScale: s.damageScale,
                    isPow: s.isPow
                ))
            }
        }
        queuedShots = remaining
    }

    private func updateProjectiles(dt: Double) {
        guard !projectiles.isEmpty else { return }
        var alive: [BattleProjectile] = []

        for var p in projectiles {
            p.age += dt
            let steps = 4
            let subDt = CGFloat(dt) / CGFloat(steps)
            var exploded = false

            for _ in 0..<steps {
                p.vx += CGFloat(wind) * Self.baseWindAccel * p.windScale * subDt
                if p.boomerangReverseDir != 0.0 && p.age > 0.45 {
                    p.vx += p.boomerangReverseDir * 240.0 * subDt
                }
                p.vy += Self.baseGravity * p.gravityScale * subDt
                p.x += p.vx * subDt
                p.y += p.vy * subDt

                if p.x < -80.0 || p.x > CGFloat(mapDef.width) + 80.0 || p.y > CGFloat(mapDef.height) + 40.0 {
                    if p.y >= waterY {
                        explosions.append(BattleExplosionVFX(x: p.x, y: waterY, spriteName: "eff_waterBum.png", frameCount: 6, radius: 34.0, isFeatherBurst: false, isPurpleSpark: false, duration: 0.55))
                    }
                    exploded = true
                    break
                }

                // Kiểm tra trúng nhân vật (bỏ qua chính người bắn trong 0.14s đầu)
                if p.style != .itemTeleport {
                    for f in fighters where f.isAlive {
                        if f.id == p.shooterId && p.age < 0.14 { continue }
                        let hitDx = abs(p.x - f.x)
                        let hitDy = abs(p.y - (f.y - 17.0))
                        if hitDx <= 13.0 && hitDy <= 17.0 {
                            detonate(projectile: p)
                            exploded = true
                            break
                        }
                    }
                    if exploded { break }
                }

                // Kiểm tra trúng địa hình
                if terrain.isSolid(x: Int(p.x), y: Int(p.y)) {
                    detonate(projectile: p)
                    exploded = true
                    break
                }
            }

            if !exploded {
                if p.spinsInFlight {
                    p.rotationDeg += 540.0 * dt
                } else {
                    p.rotationDeg = Foundation.atan2(Double(p.vy), Double(p.vx)) * 180.0 / Double.pi
                }
                p.trail.append(CGPoint(x: p.x, y: p.y))
                if p.trail.count > 16 { p.trail.removeFirst() }
                alive.append(p)
            }
        }
        projectiles = alive
    }

    private func detonate(projectile p: BattleProjectile) {
        // Dịch chuyển tức thời
        if p.style == .itemTeleport {
            if let sIdx = fighters.firstIndex(where: { $0.id == p.shooterId }) {
                let tx = min(max(p.x, 18.0), CGFloat(mapDef.width) - 18.0)
                let ty = max(18.0, p.y - 8.0)
                fighters[sIdx].x = tx
                fighters[sIdx].y = ty
                fighters[sIdx].vy = 0.0
                explosions.append(BattleExplosionVFX(x: tx, y: ty, spriteName: "eff_teleport.png", frameCount: 4, radius: 34.0, isFeatherBurst: false, isPurpleSpark: false, duration: 0.45))
                spawnFloatingText("DỊCH CHUYỂN!", color: Color.cyan, x: tx, y: ty - 42.0)
            }
            return
        }

        // Phá hố địa hình thật
        if p.craterRadius > 0 {
            terrain.carveCrater(centerX: Int(p.x), centerY: Int(p.y), radius: p.craterRadius)
        }

        let isFeather = (p.style == .chicken)
        let isPurple = (p.style == .goldenMonkey)
        explosions.append(BattleExplosionVFX(
            x: p.x,
            y: p.y,
            spriteName: p.explosionName,
            frameCount: p.explosionFrames,
            radius: CGFloat(max(20, p.craterRadius * 2)),
            isFeatherBurst: isFeather,
            isPurpleSpark: isPurple,
            duration: 0.48
        ))

        // Tính sát thương theo đúng hệ thống chỉ số Army 3 (Giáp 50%, May mắn 75% Lucky/Crit, Xuyên giáp, Hút máu)
        let blastR = CGFloat(max(26, p.craterRadius + 16))
        let shooterIdx = fighters.firstIndex(where: { $0.id == p.shooterId })
        let shooter = shooterIdx.map { fighters[$0] }

        for i in fighters.indices where fighters[i].isAlive {
            let cx = fighters[i].x
            let cy = fighters[i].y - 16.0
            let dist = CGFloat(Foundation.hypot(Double(cx - p.x), Double(cy - p.y)))
            guard dist <= blastR else { continue }

            // Vô hình (item 253) không nhận sát thương
            if fighters[i].invisibleTurns > 0 && fighters[i].team != p.shooterTeam {
                spawnFloatingText("NÉ (VÔ HÌNH)", color: Color.purple, x: cx, y: cy - 30.0)
                continue
            }

            let falloff = max(0.35, 1.0 - Double(dist / blastR) * 0.65)
            var dmg = Double(p.baseDamage) * falloff

            // Chí mạng (Critical) từ chỉ số May mắn người bắn
            let critChance = min(45.0, (shooter?.luckPct ?? 0.0) * 0.55)
            let isCrit = Double.random(in: 0.0..<100.0) < critChance
            if isCrit { dmg *= 1.45 }

            // Phòng thủ (Giáp tối đa 50%) trừ Xuyên giáp
            let pierce = (shooter?.piercePct ?? 0) + ((shooter?.pierceBuffTurns ?? 0) > 0 ? 100 : 0)
            let effDefPct = max(0.0, fighters[i].defReductionPct * (1.0 - min(100.0, Double(pierce)) / 100.0))
            dmg *= (1.0 - effDefPct / 100.0)

            // Nổ May mắn (Lucky tối đa 75%): giảm mạnh 50% sát thương nhận vào!
            let isLucky = Double.random(in: 0.0..<100.0) < fighters[i].luckPct
            if isLucky { dmg *= 0.50 }

            let finalDmg = max(1, Int(dmg.rounded()))
            fighters[i].hp = max(0, fighters[i].hp - finalDmg)
            fighters[i].damageTakenLastTurn += finalDmg
            fighters[i].powMeter = min(100.0, fighters[i].powMeter + Double(finalDmg) / Double(max(1, fighters[i].maxHP)) * 65.0)

            // Đóng băng nếu dùng item 247
            if p.style == .itemFreeze {
                fighters[i].frozenTurns = max(fighters[i].frozenTurns, 2)
                spawnFloatingText("ĐÓNG BĂNG!", color: Color.cyan, x: cx, y: cy - 46.0)
            }

            // Tăng nộ khí & Hút máu cho người bắn
            if let sIdx = shooterIdx {
                fighters[sIdx].powMeter = min(100.0, fighters[sIdx].powMeter + 18.0)
                if fighters[sIdx].isPlayer && fighters[i].team != fighters[sIdx].team {
                    playerDamageDealt += finalDmg
                }
                let vampPct = fighters[sIdx].lifestealPct + (fighters[sIdx].vampireBuffTurns > 0 ? 35 : 0)
                if vampPct > 0 && fighters[i].team != fighters[sIdx].team {
                    let steal = max(1, finalDmg * vampPct / 100)
                    fighters[sIdx].hp = min(fighters[sIdx].maxHP, fighters[sIdx].hp + steal)
                    spawnFloatingText("+\(steal) HP", color: Color.green, x: fighters[sIdx].x, y: fighters[sIdx].y - 54.0)
                }
            }

            let tagColor: Color = isCrit ? Color(red: 1.0, green: 0.25, blue: 0.20) : (isLucky ? Color(red: 1.0, green: 0.88, blue: 0.22) : Color.white)
            let prefix = isCrit ? "CHÍ MẠNG! -" : (isLucky ? "LUCKY! -" : "-")
            spawnFloatingText("\(prefix)\(finalDmg)", color: tagColor, x: cx, y: cy - 26.0)

            if fighters[i].hp <= 0 {
                killFighter(at: i, killerTeam: p.shooterTeam)
            }
        }
        checkBattleEnd()
    }

    private func killFighter(at idx: Int, killerTeam: Int) {
        guard fighters[idx].isAlive else { return }
        fighters[idx].isAlive = false
        fighters[idx].hp = 0
        if fighters[idx].isPlayer {
            playerDeaths += 1
        } else if fighters[idx].team == 1 && killerTeam == 0 {
            playerKills += 1
        }
        spawnFloatingText("HẠ GỤC!", color: Color(red: 1.0, green: 0.32, blue: 0.26), x: fighters[idx].x, y: fighters[idx].y - 44.0)
    }

    private func updateFighterPhysics(dt: Double) {
        let g = Self.baseGravity * 1.15
        for i in fighters.indices where fighters[i].isAlive {
            let fx = Int(fighters[i].x)
            let fy = Int(fighters[i].y)
            if !terrain.isSolid(x: fx, y: fy + 1) {
                fighters[i].vy += g * CGFloat(dt)
                let nextY = fighters[i].y + fighters[i].vy * CGFloat(dt)
                if let gY = terrain.groundY(nearX: fx, startY: max(0, fy)), CGFloat(gY) <= nextY {
                    fighters[i].y = CGFloat(gY)
                    fighters[i].vy = 0.0
                } else {
                    fighters[i].y = nextY
                }
                // Rơi xuống nước -> chết đuối chuẩn Army 3!
                if fighters[i].y >= waterY {
                    explosions.append(BattleExplosionVFX(x: fighters[i].x, y: waterY, spriteName: "eff_waterBum.png", frameCount: 6, radius: 40.0, isFeatherBurst: false, isPurpleSpark: false, duration: 0.60))
                    killFighter(at: i, killerTeam: fighters[i].team == 1 ? 0 : 1)
                    checkBattleEnd()
                }
            } else {
                fighters[i].vy = 0.0
            }
        }
    }

    private func updateEffectsAndText(dt: Double) {
        explosions = explosions.compactMap { var e = $0; e.age += dt; return e.age < e.duration ? e : nil }
        floatingTexts = floatingTexts.compactMap { var ft = $0; ft.age += dt; ft.y -= 24.0 * CGFloat(dt); return ft.age < ft.duration ? ft : nil }
    }

    private func updateAIAndTurns(dt: Double) {
        guard battleResult == nil else { return }

        if awaitingTurnAdvance {
            if projectiles.isEmpty && queuedShots.isEmpty {
                turnAdvanceDelay -= dt
                if turnAdvanceDelay <= 0.0 {
                    awaitingTurnAdvance = false
                    beginNextTurn(isFirstTurn: false)
                }
            }
            return
        }

        // Lượt của Bot AI
        guard let cur = activeFighter, !cur.isPlayer, cur.isAlive, !aiHasFiredThisTurn else { return }
        aiThinkTimer -= dt
        if aiThinkTimer <= 0.0 {
            aiHasFiredThisTurn = true
            executeAIShot(forIndex: activeFighterIndex)
        }
    }

    private func scheduleNextTurn(delay: Double) {
        awaitingTurnAdvance = true
        turnAdvanceDelay = delay
    }

    private func beginNextTurn(isFirstTurn: Bool) {
        checkBattleEnd()
        guard battleResult == nil else { return }

        if !isFirstTurn {
            turnNumber += 1
        }

        // Chọn người sống có reloadClock thấp nhất chuẩn $hnk
        let aliveIndices = fighters.indices.filter { fighters[$0].isAlive }
        guard let nextIdx = aliveIndices.min(by: { fighters[$0].reloadClock < fighters[$1].reloadClock }) else { return }

        // Chuẩn hóa reloadClock để số không tăng vô hạn
        let minClock = fighters[nextIdx].reloadClock
        for i in fighters.indices {
            fighters[i].reloadClock = max(0, fighters[i].reloadClock - minClock)
        }

        activeFighterIndex = nextIdx
        fighters[nextIdx].moveBoostFactor = 1.0
        fighters[nextIdx].moveLeftPx = fighters[nextIdx].maxMovePx
        if fighters[nextIdx].pierceBuffTurns > 0 { fighters[nextIdx].pierceBuffTurns -= 1 }
        if fighters[nextIdx].vampireBuffTurns > 0 { fighters[nextIdx].vampireBuffTurns -= 1 }
        if fighters[nextIdx].invisibleTurns > 0 { fighters[nextIdx].invisibleTurns -= 1 }

        // Hồi % sát thương đã nhận từ Đá Phượng Hoàng
        if fighters[nextIdx].regenPct > 0 && fighters[nextIdx].damageTakenLastTurn > 0 {
            let regen = max(1, fighters[nextIdx].damageTakenLastTurn * fighters[nextIdx].regenPct / 100)
            fighters[nextIdx].hp = min(fighters[nextIdx].maxHP, fighters[nextIdx].hp + regen)
            spawnFloatingText("+\(regen) HP", color: Color.green, x: fighters[nextIdx].x, y: fighters[nextIdx].y - 54.0)
        }
        fighters[nextIdx].damageTakenLastTurn = 0

        // Đổi gió ngẫu nhiên từng lượt (trừ khi đang Ngưng gió)
        if windFreezeTurns > 0 {
            windFreezeTurns -= 1
            wind = 0
        } else {
            wind = (mode == .training) ? Int.random(in: -2...2) : Int.random(in: -5...5)
        }

        // Nếu đang bị đóng băng -> mất lượt
        if fighters[nextIdx].frozenTurns > 0 {
            fighters[nextIdx].frozenTurns -= 1
            fighters[nextIdx].reloadClock += fighters[nextIdx].reloadTime
            turnBannerText = "\(fighters[nextIdx].name) bị đóng băng!"
            scheduleNextTurn(delay: 0.9)
            return
        }

        turnBannerText = fighters[nextIdx].isPlayer ? "ĐẾN LƯỢT BẠN" : "LƯỢT CỦA \(fighters[nextIdx].name.uppercased())"
        aiHasFiredThisTurn = false
        if !fighters[nextIdx].isPlayer {
            aiThinkTimer = 0.85
        }
    }

    private func executeAIShot(forIndex idx: Int) {
        let shooter = fighters[idx]
        let enemies = fighters.filter { $0.isAlive && $0.team != shooter.team }
        guard let target = enemies.min(by: { abs($0.x - shooter.x) < abs($1.x - shooter.x) }) else {
            scheduleNextTurn(delay: 0.5)
            return
        }

        let facingRight = (target.x >= shooter.x)
        fighters[idx].facingRight = facingRight
        let dir: CGFloat = facingRight ? 1.0 : -1.0

        // Giải góc & lực parabol tìm đường đạn chạm sát mục tiêu nhất (có bù gió)
        let b = shooter.ballistics
        let g = Self.baseGravity * b.gravityScale
        let wx = CGFloat(wind) * Self.baseWindAccel * b.windScale
        var bestAngle: CGFloat = 45.0
        var bestPower: CGFloat = 0.55
        var bestErr: CGFloat = 999_999.0

        for candDeg in stride(from: 20.0, through: 75.0, by: 5.0) {
            let rad = candDeg * Double.pi / 180.0
            let cosA = CGFloat(Foundation.cos(rad))
            let sinA = CGFloat(Foundation.sin(rad))
            for pStep in 1...18 {
                let pRatio = CGFloat(pStep) / 18.0
                let v0 = Self.minLaunchSpeed + (Self.maxLaunchSpeed - Self.minLaunchSpeed) * pRatio
                let vx0 = dir * v0 * cosA
                let vy0 = -v0 * sinA
                // Thử mô phỏng nhanh với bước 0.08s
                var sx = shooter.x + dir * 14.0
                var sy = shooter.y - 26.0
                var svx = vx0
                var svy = vy0
                var minD: CGFloat = 999_999.0
                for _ in 0..<45 {
                    svx += wx * 0.08
                    svy += g * 0.08
                    sx += svx * 0.08
                    sy += svy * 0.08
                    let d = CGFloat(Foundation.hypot(Double(sx - target.x), Double(sy - (target.y - 16.0))))
                    if d < minD { minD = d }
                    if terrain.isSolid(x: Int(sx), y: Int(sy)) || sy > waterY { break }
                }
                if minD < bestErr {
                    bestErr = minD
                    bestAngle = CGFloat(candDeg)
                    bestPower = pRatio
                }
            }
        }

        // Thêm độ lệch tự nhiên theo độ khó (Tập sự bắn lệch hơn, Ác mộng bắn rất gắt!)
        let errDeg = (mode == .training) ? 9.0 : difficulty.aiErrorDeg
        let errPow = (mode == .training) ? 0.14 : difficulty.aiPowerError
        let finalAngle = min(max(bestAngle + CGFloat(Double.random(in: -errDeg...errDeg)), -20.0), 85.0)
        let finalPower = min(max(bestPower + CGFloat(Double.random(in: -errPow...errPow)), 0.15), 0.98)

        fighters[idx].aimAngleDeg = finalAngle
        if fighters[idx].powMeter >= 100.0 && mode != .training {
            fighters[idx].powArmed = true
        }
        fireActiveFighter(powerRatio: finalPower)
    }

    private func updateCamera(dt: Double) {
        let targetPt: CGPoint
        if let firstP = projectiles.first {
            targetPt = CGPoint(x: firstP.x, y: firstP.y)
        } else if let cur = activeFighter {
            targetPt = CGPoint(x: cur.x, y: cur.y - 34.0)
        } else {
            return
        }
        let lerp = min(1.0, CGFloat(dt) * 6.5)
        cameraX += (targetPt.x - cameraX) * lerp
        cameraY += (targetPt.y - cameraY) * lerp
    }

    private func spawnFloatingText(_ text: String, color: Color, x: CGFloat, y: CGFloat) {
        floatingTexts.append(BattleFloatingText(text: text, color: color, x: x, y: y))
    }

    private func checkBattleEnd() {
        guard battleResult == nil else { return }
        let team0Alive = fighters.contains(where: { $0.team == 0 && $0.isAlive })
        let team1Alive = fighters.contains(where: { $0.team == 1 && $0.isAlive })
        if team0Alive && team1Alive { return }

        let victory = team0Alive && !team1Alive
        let (baseXu, baseNgoc, baseExp): (Int, Int, Int) = {
            if mode == .training {
                return victory ? (15_000, 5, 350) : (3_000, 0, 80)
            }
            let diffMult: Double = {
                switch difficulty {
                case .easy: return 1.0
                case .normal: return 1.8
                case .hard: return 3.2
                }
            }()
            let modeMult = (mode == .team2v2) ? 1.35 : 1.0
            if victory {
                let xu = Int((28_000.0 * diffMult * modeMult).rounded())
                let ng = Int((10.0 * diffMult * modeMult).rounded())
                let ex = Int((900.0 * diffMult * modeMult).rounded())
                return (xu, ng, ex)
            } else {
                let xu = Int((6_000.0 * diffMult).rounded())
                let ex = Int((220.0 * diffMult).rounded())
                return (xu, 0, ex)
            }
        }()

        let rec = inventoryRef?.recordBattleOutcome(
            isTraining: (mode == .training),
            victory: victory,
            kills: playerKills,
            deaths: playerDeaths,
            rewardXu: baseXu,
            rewardNgoc: baseNgoc,
            rewardExp: baseExp
        )

        battleResult = BattleResultSummary(
            victory: victory,
            modeTitle: mode.title,
            mapName: mapDef.name,
            kills: playerKills,
            deaths: playerDeaths,
            damageDealt: playerDamageDealt,
            rewardXu: baseXu,
            rewardNgoc: baseNgoc,
            rewardExp: rec?.finalExp ?? baseExp,
            leveledUp: rec?.leveledUp ?? false,
            newLevel: rec?.newLevel ?? (inventoryRef?.playerLevel ?? 1)
        )
    }
}
