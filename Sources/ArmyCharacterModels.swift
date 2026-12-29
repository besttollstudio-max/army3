import Foundation
import UIKit
import CoreGraphics

// MARK: - Original Mobi Army 3 JSON Data Models (GameLogic.dll + dataPart + dataImage + dataItem + dataMap + dataLevel)

struct ArmyHairOption: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let short: String
    let partId: Int
    let price: Int
}

struct ArmyArmorSetOption: Codable, Identifiable, Equatable {
    let id: String
    let line: String
    let tier: Int
    let name: String
    let body: Int
    let leg: Int
    let hat: Int
    let bag: Int
    let hp: Int
    let atk: Int
    let def: Int
    let luck: Int
    let team: Int
    let price: Int
}

struct ArmySpecialAccessoryOption: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let partId: Int
    let price: Int
}

struct ArmyWeaponOption: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let category: String
    let partId: Int
    let dmg: Int
    let reload: Int
    let bullets: Int
    let price: Int
}

struct ArmyMapOption: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let isBoss: Bool
}

struct ArmyRankOption: Codable, Identifiable, Equatable {
    let level: Int
    let name: String
    let exp: Int
    var id: Int { level }
}

struct ArmyPartDef: Codable {
    let type: Int
    /// Mỗi phần tử: [iconId, p_dx_x1, p_dy_x1] từ dataPart gốc
    let pi: [[Int]]
}

struct ArmyOriginalRigData: Codable {
    let version: String
    let zoom: Int
    let baldHeadPartId: Int
    /// CharInfo[30][7][3] trích nguyên bản từ $ias::$Tvd: [piIdx, c_dx_x1, c_dy_x1]
    let charInfo: [[[Int]]]
    /// dataImage[iconId] = [bigId, x1, y1, w1, h1] (Big0..Big5)
    let images: [String: [Int]]
    /// dataPart[partId] = { type, pi }
    let parts: [String: ArmyPartDef]
    let hairs: [ArmyHairOption]
    let armorSets: [ArmyArmorSetOption]
    let specialHats: [ArmySpecialAccessoryOption]
    let specialBags: [ArmySpecialAccessoryOption]
    let weapons: [ArmyWeaponOption]
    let maps: [ArmyMapOption]
    let ranks: [ArmyRankOption]
}

// MARK: - Modular 6-Slot Equipment Loadout (Hỗ trợ chọn bộ nhanh + phối rời từng khe độc lập)

struct ArmyCharacterLoadout: Equatable {
    var hairPartId: Int
    var bodyPartId: Int
    var legPartId: Int
    var hatPartId: Int       // -1 = không đội nón
    var bagPartId: Int       // -1 = không đeo balo
    var weaponPartId: Int    // -1 = tay không

    static let defaultStarter = ArmyCharacterLoadout(
        hairPartId: 16,      // Tóc lá cây
        bodyPartId: 8,       // Áo SWAT I
        legPartId: 7,        // Quần SWAT I
        hatPartId: -1,       // Chưa đội nón
        bagPartId: 10,       // Balo SWAT I
        weaponPartId: 57     // AT4
    )

    mutating func applyArmorSet(_ set: ArmyArmorSetOption, keepHatState: Bool = true, keepBagState: Bool = true) {
        bodyPartId = set.body
        legPartId = set.leg
        if !keepHatState || hatPartId >= 0 {
            hatPartId = set.hat
        }
        if !keepBagState || bagPartId >= 0 {
            bagPartId = set.bag
        }
    }

    func matchedArmorSetIndex(in rig: ArmyOriginalRigData) -> Int {
        if let idx = rig.armorSets.firstIndex(where: { $0.body == bodyPartId && $0.leg == legPartId }) {
            return idx
        }
        if let idx = rig.armorSets.firstIndex(where: { $0.body == bodyPartId }) {
            return idx
        }
        return 0
    }

    func matchedHairIndex(in rig: ArmyOriginalRigData) -> Int {
        rig.hairs.firstIndex(where: { $0.partId == hairPartId }) ?? 0
    }

    func matchedWeaponIndex(in rig: ArmyOriginalRigData) -> Int {
        rig.weapons.firstIndex(where: { $0.partId == weaponPartId }) ?? 0
    }

    func computedStats(using rig: ArmyOriginalRigData, gemBonus: ArmyGemBonus = .zero) -> ArmyCharacterStats {
        let bodySet = rig.armorSets.first(where: { $0.body == bodyPartId }) ?? rig.armorSets.first
        let legSet = rig.armorSets.first(where: { $0.leg == legPartId }) ?? bodySet
        let hatBonus = hatPartId >= 0 ? 15 : 0
        let bagBonus = bagPartId >= 0 ? 10 : 0
        let weapon = rig.weapons.first(where: { $0.partId == weaponPartId })

        let baseHP = ((bodySet?.hp ?? 400) + (legSet?.hp ?? 400)) / 2 + hatBonus * 3
        let baseDef = ((bodySet?.def ?? 0) + (legSet?.def ?? 0)) / 2 + (hatPartId >= 0 ? 8 : 0)
        let baseAtk = (weapon?.dmg ?? 0) + ((bodySet?.atk ?? 0) + (legSet?.atk ?? 0)) / 2
        let baseLuck = ((bodySet?.luck ?? 0) + (legSet?.luck ?? 0)) / 2 + bagBonus
        let baseTeam = ((bodySet?.team ?? 0) + (legSet?.team ?? 0)) / 2

        return ArmyCharacterStats(
            hp: baseHP + gemBonus.hp,
            def: baseDef + gemBonus.def,
            atk: baseAtk + gemBonus.atk,
            luck: baseLuck + gemBonus.luck,
            team: baseTeam + gemBonus.team,
            reload: max(120, (weapon?.reload ?? 280) - gemBonus.reloadReduction),
            bullets: weapon?.bullets ?? 1
        )
    }
}

struct ArmyCharacterStats: Equatable {
    let hp: Int
    let def: Int
    let atk: Int
    let luck: Int
    let team: Int
    let reload: Int
    let bullets: Int
}

struct ArmyGemBonus: Equatable {
    var hp: Int = 0
    var atk: Int = 0
    var def: Int = 0
    var luck: Int = 0
    var team: Int = 0
    var reloadReduction: Int = 0

    static let zero = ArmyGemBonus()
}

// MARK: - Socket / Gem / Mission Models for Real Lobby NPC Features

enum ArmyEquipSlotKind: String, CaseIterable, Identifiable {
    case weapon = "Vũ khí"
    case body = "Áo giáp"
    case leg = "Quần"
    case hat = "Nón"
    case bag = "Balo"

    var id: String { rawValue }
}

enum ArmyGemType: String, CaseIterable, Identifiable {
    case ruby = "Hồng ngọc (+25 ATK)"
    case sapphire = "Lam ngọc (+80 HP)"
    case topaz = "Hoàng ngọc (+12 Giáp)"
    case emerald = "Lục bảo (+18 May mắn)"
    case amethyst = "Thạch anh (+18 Đồng đội)"
    case starStone = "Đá Lưu Tinh (-15 Nạp, Lỗ 4)"

    var id: String { rawValue }

    var shortName: String {
        switch self {
        case .ruby: return "Hồng ngọc"
        case .sapphire: return "Lam ngọc"
        case .topaz: return "Hoàng ngọc"
        case .emerald: return "Lục bảo"
        case .amethyst: return "Thạch anh"
        case .starStone: return "Đá Lưu Tinh"
        }
    }

    var gemCost: Int {
        self == .starStone ? 45 : 20
    }

    var isSlot4Only: Bool {
        self == .starStone
    }
}

struct ArmySlotSocketState: Equatable {
    var unlockedSockets: Int = 0   // 0..4
    var gems: [ArmyGemType] = []
}

struct ArmyDailyMission: Identifiable, Equatable {
    let id: String
    let title: String
    let detail: String
    let target: Int
    var progress: Int
    let rewardGold: Int
    let rewardGems: Int
    let rewardExp: Int
    var claimed: Bool = false

    var isReadyToClaim: Bool {
        !claimed && progress >= target
    }
}


struct ArmyChestReward: Equatable {
    let title: String
    let partId: Int
    let slot: ArmyEquipSlotKind?
    let isHair: Bool
}

struct ArmyResolvedSpriteLayer {
    let image: UIImage
    let dx: CGFloat
    let dy: CGFloat
}

// MARK: - Unified Sheet Cropper (Big0..Big5) + Real NPCs (npc_0..npc_6) + Lobby Map Store

final class ArmyCharacterAssetStore {
    static let shared = ArmyCharacterAssetStore()

    let rig: ArmyOriginalRigData?
    private let bigSheets: [CGImage?]
    private var iconCache: [Int: UIImage] = [:]
    private var lobbyCache: [String: UIImage] = [:]
    private var mapT1Tiles: [UIImage] = []
    private let lock = NSLock()

    private init() {
        var loadedRig: ArmyOriginalRigData? = nil
        if let url = Self.resourceURL(subpath: "GameData/army3_original_rig.json"),
           let data = try? Data(contentsOf: url) {
            loadedRig = try? JSONDecoder().decode(ArmyOriginalRigData.self, from: data)
        }
        self.rig = loadedRig

        var sheets: [CGImage?] = []
        for idx in 0..<6 {
            if let url = Self.resourceURL(subpath: "GameData/sheets/Big\(idx).png"),
               let ui = UIImage(contentsOfFile: url.path),
               let cg = ui.cgImage {
                sheets.append(cg)
            } else {
                sheets.append(nil)
            }
        }
        self.bigSheets = sheets

        if let url = Self.resourceURL(subpath: "GameData/lobby/map_t1.png"),
           let ui = UIImage(contentsOfFile: url.path),
           let cg = ui.cgImage {
            let tileSize = cg.width
            let count = cg.height / max(1, tileSize)
            var tiles: [UIImage] = []
            for i in 0..<count {
                let rect = CGRect(x: 0, y: i * tileSize, width: tileSize, height: tileSize)
                if let sub = cg.cropping(to: rect) {
                    tiles.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
                }
            }
            self.mapT1Tiles = tiles
        }
    }

    private static func resourceURL(subpath: String) -> URL? {
        if let direct = Bundle.main.resourceURL?.appendingPathComponent(subpath),
           FileManager.default.fileExists(atPath: direct.path) {
            return direct
        }
        let ns = subpath as NSString
        let ext = ns.pathExtension
        let name = (ns.lastPathComponent as NSString).deletingPathExtension
        let dir = ns.deletingLastPathComponent
        let subdir: String? = dir.isEmpty ? nil : dir
        return Bundle.main.url(forResource: name, withExtension: ext, subdirectory: subdir)
            ?? Bundle.main.url(forResource: name, withExtension: ext)
    }

    func lobbyImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = lobbyCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let url = Self.resourceURL(subpath: "GameData/lobby/\(filename)"),
              let img = UIImage(contentsOfFile: url.path) else {
            return nil
        }

        lock.lock()
        lobbyCache[filename] = img
        lock.unlock()
        return img
    }

    func mapTile(index: Int) -> UIImage? {
        guard index >= 0 && index < mapT1Tiles.count else { return nil }
        return mapT1Tiles[index]
    }

    func spriteImage(forIconId iconId: Int) -> UIImage? {
        lock.lock()
        if let cached = iconCache[iconId] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let rig = rig,
              let rectInfo = rig.images[String(iconId)],
              rectInfo.count == 5 else {
            return nil
        }

        let bid = rectInfo[0]
        let x1 = rectInfo[1]
        let y1 = rectInfo[2]
        let w1 = rectInfo[3]
        let h1 = rectInfo[4]
        let z = rig.zoom

        guard bid >= 0, bid < bigSheets.count, let sheet = bigSheets[bid] else {
            return nil
        }
        let cropRect = CGRect(x: x1 * z, y: y1 * z, width: w1 * z, height: h1 * z)
        guard cropRect.maxX <= CGFloat(sheet.width),
              cropRect.maxY <= CGFloat(sheet.height),
              let cropped = sheet.cropping(to: cropRect) else {
            return nil
        }

        let img = UIImage(cgImage: cropped, scale: 1.0, orientation: .up)
        lock.lock()
        iconCache[iconId] = img
        lock.unlock()
        return img
    }

    /// Ảnh thu nhỏ (preview icon) cho 1 partId bất kỳ trong Big0..Big5 để hiển thị ở Kho đồ & Shop NPC.
    func thumbnailImage(forPartId partId: Int) -> UIImage? {
        guard partId >= 0,
              let rig = rig,
              let part = rig.parts[String(partId)],
              let first = part.pi.first,
              !first.isEmpty else {
            return nil
        }
        return spriteImage(forIconId: first[0])
    }

    /// Danh sách đầy đủ Nón (25 nón theo bộ + 2 nón đặc biệt = 27 nón + tùy chọn tháo nón).
    func allHatChoices() -> [ArmySpecialAccessoryOption] {
        guard let rig = rig else { return [] }
        var list: [ArmySpecialAccessoryOption] = [
            ArmySpecialAccessoryOption(id: "hat_none", name: "Tháo nón", partId: -1, price: 0)
        ]
        for a in rig.armorSets {
            list.append(ArmySpecialAccessoryOption(id: "hat_\(a.id)", name: "Nón \(a.name)", partId: a.hat, price: a.price / 2))
        }
        for sh in rig.specialHats where sh.partId >= 0 {
            list.append(sh)
        }
        return list
    }

    /// Danh sách đầy đủ Balo (25 balo theo bộ + 5 balo đặc biệt = 30 balo + tùy chọn tháo balo).
    func allBagChoices() -> [ArmySpecialAccessoryOption] {
        guard let rig = rig else { return [] }
        var list: [ArmySpecialAccessoryOption] = [
            ArmySpecialAccessoryOption(id: "bag_none", name: "Tháo balo", partId: -1, price: 0)
        ]
        for a in rig.armorSets {
            list.append(ArmySpecialAccessoryOption(id: "bag_\(a.id)", name: "Balo \(a.name)", partId: a.bag, price: a.price / 2))
        }
        for sb in rig.specialBags where sb.partId >= 0 {
            list.append(sb)
        }
        return list
    }

    /// Giải lớp vẽ chuẩn 100% theo Z-Order & tọa độ gốc Mobi Army 3 ($ias::$RLY + $ias::$MWa).
    func resolveLayers(cf: Int, loadout: ArmyCharacterLoadout) -> [ArmyResolvedSpriteLayer] {
        guard let rig = rig, !rig.charInfo.isEmpty else { return [] }
        let safeCf = max(0, min(cf, rig.charInfo.count - 1))
        let frameSlots = rig.charInfo[safeCf]
        let z = CGFloat(rig.zoom)

        var drawPlan: [(slot: Int, partId: Int)] = []
        if loadout.weaponPartId >= 0 {
            drawPlan.append((3, loadout.weaponPartId))
        }
        if loadout.bagPartId >= 0 {
            drawPlan.append((5, loadout.bagPartId))
        }
        if loadout.hatPartId >= 0 {
            drawPlan.append((0, rig.baldHeadPartId))
            drawPlan.append((4, loadout.hatPartId))
        } else if loadout.hairPartId >= 0 {
            drawPlan.append((0, loadout.hairPartId))
        }
        if loadout.legPartId >= 0 {
            drawPlan.append((1, loadout.legPartId))
        }
        if loadout.bodyPartId >= 0 {
            drawPlan.append((2, loadout.bodyPartId))
        }

        var result: [ArmyResolvedSpriteLayer] = []
        result.reserveCapacity(drawPlan.count)

        for entry in drawPlan {
            guard entry.slot >= 0, entry.slot < frameSlots.count else { continue }
            let slotMeta = frameSlots[entry.slot]
            guard slotMeta.count == 3 else { continue }
            let piIdx = slotMeta[0]
            let cDx = slotMeta[1]
            let cDy = slotMeta[2]

            guard let part = rig.parts[String(entry.partId)],
                  piIdx >= 0, piIdx < part.pi.count else { continue }
            let piItem = part.pi[piIdx]
            guard piItem.count == 3 else { continue }

            let iconId = piItem[0]
            let pDx = piItem[1]
            let pDy = piItem[2]

            if let img = spriteImage(forIconId: iconId) {
                result.append(
                    ArmyResolvedSpriteLayer(
                        image: img,
                        dx: CGFloat(cDx + pDx) * z,
                        dy: CGFloat(cDy + pDy) * z
                    )
                )
            }
        }
        return result
    }
}

// MARK: - Preview Animation Modes (Tự động / Đứng / Chạy 5F / Ngắm 7 góc / Bắn giật)

enum ArmyPreviewPoseMode: String, CaseIterable, Identifiable {
    case auto = "Tự động"
    case idle = "Đứng"
    case run = "Chạy 5F"
    case aim = "Ngắm 7 góc"
    case shoot = "Bắn giật"

    var id: String { rawValue }
}

struct ArmyTimedFrame {
    let cf: Int
    let durationSec: Double
}

struct ArmyPreviewSequencer {
    let frames: [ArmyTimedFrame]
    let totalDuration: Double

    static let autoShowcase: ArmyPreviewSequencer = {
        var seq: [ArmyTimedFrame] = []
        for _ in 0..<3 {
            seq.append(ArmyTimedFrame(cf: 0, durationSec: 0.16))
            seq.append(ArmyTimedFrame(cf: 1, durationSec: 0.20))
        }
        for cf in [17, 16, 11, 12, 13, 14, 15] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.055))
        }
        seq.append(ArmyTimedFrame(cf: 27, durationSec: 0.075))
        seq.append(ArmyTimedFrame(cf: 15, durationSec: 0.055))
        seq.append(ArmyTimedFrame(cf: 13, durationSec: 0.055))
        seq.append(ArmyTimedFrame(cf: 25, durationSec: 0.075))
        seq.append(ArmyTimedFrame(cf: 11, durationSec: 0.060))
        seq.append(ArmyTimedFrame(cf: 23, durationSec: 0.075))
        for cf in [10, 9, 8, 7] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.045))
        }
        for _ in 0..<3 {
            for cf in [2, 3, 4, 5, 6] {
                seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.052))
            }
        }
        for cf in [7, 8, 9, 10] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.045))
        }
        return ArmyPreviewSequencer(frames: seq)
    }()

    static let idleOnly = ArmyPreviewSequencer(frames: [
        ArmyTimedFrame(cf: 0, durationSec: 0.18),
        ArmyTimedFrame(cf: 1, durationSec: 0.22)
    ])

    static let runOnly = ArmyPreviewSequencer(frames: [
        ArmyTimedFrame(cf: 2, durationSec: 0.055),
        ArmyTimedFrame(cf: 3, durationSec: 0.052),
        ArmyTimedFrame(cf: 4, durationSec: 0.055),
        ArmyTimedFrame(cf: 5, durationSec: 0.052),
        ArmyTimedFrame(cf: 6, durationSec: 0.052)
    ])

    static let aimOnly = ArmyPreviewSequencer(frames: [
        ArmyTimedFrame(cf: 17, durationSec: 0.11),
        ArmyTimedFrame(cf: 16, durationSec: 0.11),
        ArmyTimedFrame(cf: 11, durationSec: 0.14),
        ArmyTimedFrame(cf: 12, durationSec: 0.11),
        ArmyTimedFrame(cf: 13, durationSec: 0.11),
        ArmyTimedFrame(cf: 14, durationSec: 0.11),
        ArmyTimedFrame(cf: 15, durationSec: 0.16),
        ArmyTimedFrame(cf: 14, durationSec: 0.10),
        ArmyTimedFrame(cf: 13, durationSec: 0.10),
        ArmyTimedFrame(cf: 12, durationSec: 0.10),
        ArmyTimedFrame(cf: 11, durationSec: 0.12),
        ArmyTimedFrame(cf: 16, durationSec: 0.10)
    ])

    static let shootOnly = ArmyPreviewSequencer(frames: [
        ArmyTimedFrame(cf: 11, durationSec: 0.14),
        ArmyTimedFrame(cf: 23, durationSec: 0.09),
        ArmyTimedFrame(cf: 13, durationSec: 0.14),
        ArmyTimedFrame(cf: 25, durationSec: 0.09),
        ArmyTimedFrame(cf: 15, durationSec: 0.14),
        ArmyTimedFrame(cf: 27, durationSec: 0.09)
    ])

    static func sequencer(for mode: ArmyPreviewPoseMode) -> ArmyPreviewSequencer {
        switch mode {
        case .auto: return .autoShowcase
        case .idle: return .idleOnly
        case .run: return .runOnly
        case .aim: return .aimOnly
        case .shoot: return .shootOnly
        }
    }

    init(frames: [ArmyTimedFrame]) {
        self.frames = frames
        self.totalDuration = max(0.001, frames.reduce(0.0) { $0 + $1.durationSec })
    }

    func cf(at elapsedSeconds: Double) -> Int {
        let wrapped = elapsedSeconds.truncatingRemainder(dividingBy: totalDuration)
        let t = wrapped < 0.0 ? wrapped + totalDuration : wrapped
        var acc = 0.0
        for f in frames {
            acc += f.durationSec
            if t < acc { return f.cf }
        }
        return frames.last?.cf ?? 0
    }
}
