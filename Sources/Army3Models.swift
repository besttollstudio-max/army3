import Foundation
import UIKit
import CoreGraphics

// MARK: - Authentic Mobi Army 3 Data Models

struct ClassicHairOption: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let partId: Int
}

struct ClassicOutfitOption: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let body: Int
    let leg: Int
    let bag: Int
    let hat: Int
    let hp: Int
    let def: Int
    let atk: Int
    let luck: Int
    let team: Int
}

struct ClassicWeaponOption: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let partId: Int
    let dmg: Int
    let reload: Int
    let bullets: Int
}

struct ClassicLobbyPropPlacement: Codable, Equatable {
    let col: Int
    let row: Int
    let propId: Int
}

struct ClassicLobbyNPCPlacement: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let col: Double
    let sprite: String
    let isGate: Bool
    let facingRight: Bool
}

struct ClassicLobbyMapData: Codable {
    let cols: Int
    let rows: Int
    let tileSizeX1: Int
    let tiles: [Int]
    let props: [ClassicLobbyPropPlacement]
    let npcs: [ClassicLobbyNPCPlacement]
    let hqLights: [[Int]]
    let hqRadarRect: [Int]
}

struct ClassicPartDef: Codable {
    let type: Int
    let pi: [[Int]]
}

struct ShopItemDef: Codable, Identifiable, Equatable {
    let id: Int
    let itype: Int
    let category: String
    let name: String
    let desc: String
    let tier: Int
    let iconId: Int
    let partId: Int
    let price: Int
    let isGem: Bool
    let stackable: Bool
    let reqLevel: Int?
    let altGemPrice: Int?
    let customStats: [[Int]]?
    let skinHeadPartId: Int?
    let skinBodyPartId: Int?
    let skinLegPartId: Int?
    let skinBagPartId: Int?
    let skinGunPartId: Int?

    var requiredLevel: Int {
        if let lv = reqLevel { return max(0, lv) }
        if itype == 5 {
            switch tier {
            case 2: return 10
            case 3: return 20
            case 4: return 30
            case 5: return 40
            case 6: return 50
            default: return 0
            }
        }
        return 0
    }

    /// Bộ option chỉ số chuẩn gốc dataItem (optId: 0=HP, 1=Tấn công, 2=Giáp, 3=May mắn, 4=Đồng đội, 5=Tốc độ, 6..11=+%, 12=Đạn, 13=Ngăn chứa, 14=Nạp đạn, 18=Tất cả +%)
    var statOptions: [ItemStatOption] {
        // Ưu tiên bảng chỉ số chuẩn gốc 100% nhúng trong army3_data.json
        if let cs = customStats, !cs.isEmpty {
            return cs.compactMap { pair in
                guard pair.count >= 2 else { return nil }
                return ItemStatOption(optId: pair[0], value: pair[1])
            }
        }
        // Ngọc thường I..XI (id 299..348, 620..624)
        if let rb = regularGemBonus() {
            switch rb.statIndex {
            case 0: return [ItemStatOption(optId: 6, value: rb.pct)]
            case 1: return [ItemStatOption(optId: 8, value: rb.pct)]
            case 2: return [ItemStatOption(optId: 7, value: rb.pct)]
            case 3: return [ItemStatOption(optId: 9, value: rb.pct)]
            case 4: return [ItemStatOption(optId: 10, value: rb.pct)]
            default: break
            }
        }
        // 5 Đá sao (470..474)
        if isStarStone {
            switch id {
            case 470: return [ItemStatOption(optId: 7, value: 3)]
            case 471: return [ItemStatOption(optId: 6, value: 3)]
            case 472: return [ItemStatOption(optId: 8, value: 3)]
            case 473: return [ItemStatOption(optId: 9, value: 3)]
            case 474: return [ItemStatOption(optId: 10, value: 3)]
            default: break
            }
        }
        // 6 Đá vô cực (627..632)
        if isInfinityStone {
            switch id {
            case 627: return [ItemStatOption(optId: 10, value: 15)]
            case 628: return [ItemStatOption(optId: 9, value: 15)]
            case 629: return [ItemStatOption(optId: 8, value: 15)]
            case 630: return [ItemStatOption(optId: 6, value: 15)]
            case 631: return [ItemStatOption(optId: 7, value: 15)]
            case 632: return [ItemStatOption(optId: 18, value: 5)]
            default: break
            }
        }
        // Đá thiên hà I..X (527..566)
        if itype == 12 && (527...566).contains(id) {
            let pct = max(1, min(10, ((id - 527) / 4) + 1))
            if name.contains("Lưu Tinh") { return [ItemStatOption(optId: 34, value: pct)] }
            if name.contains("Phá Quân") { return [ItemStatOption(optId: 35, value: pct)] }
            if name.contains("Huyết Nguyệt") { return [ItemStatOption(optId: 36, value: pct)] }
            if name.contains("Phượng Hoàng") { return [ItemStatOption(optId: 37, value: pct)] }
        }
        // Tóc (itype == 0): opt[6..10] hoặc opt[18]
        if let hb = hairStatBonus() {
            if hb.isAllStats {
                return [ItemStatOption(optId: 18, value: hb.pct)]
            }
            switch hb.statIndex {
            case 0: return [ItemStatOption(optId: 6, value: hb.pct)]
            case 1: return [ItemStatOption(optId: 8, value: hb.pct)]
            case 2: return [ItemStatOption(optId: 7, value: hb.pct)]
            case 3: return [ItemStatOption(optId: 9, value: hb.pct)]
            case 4: return [ItemStatOption(optId: 10, value: hb.pct)]
            case 5: return [ItemStatOption(optId: 11, value: hb.pct)]
            default: break
            }
        }
        // Bộ Skin biến hình toàn thân
        if isFullBodySkin {
            return [
                ItemStatOption(optId: 0, value: 400),
                ItemStatOption(optId: 1, value: 320),
                ItemStatOption(optId: 2, value: 25),
                ItemStatOption(optId: 5, value: 15),
                ItemStatOption(optId: 12, value: 2),
                ItemStatOption(optId: 14, value: 240)
            ]
        }
        // Vũ khí (itype == 5) — đồng bộ chuẩn 100% số đạn & tốc độ nạp theo nhánh gốc GameLogic.dll
        if itype == 5 {
            let baseDmg: Int
            let bullets: Int
            let reload: Int
            let lower = name.lowercased()
            if lower.contains("k98") || lower.contains("garand") || lower.contains("carbine") || lower.contains("dragunov") || lower.contains("mg36") {
                baseDmg = 125; bullets = 2; reload = 250
            } else if lower.contains("mg42") || lower.contains("mg60") || lower.contains("m134") || lower.contains("vulcan") || lower.contains("xm196") || lower.contains("m61") {
                baseDmg = 70; bullets = 5; reload = 350
            } else if [400, 401, 493].contains(id) || lower.contains("chuối") || lower.contains("khỉ") {
                baseDmg = 140; bullets = 4; reload = 320
            } else if lower.contains("flint") || lower.contains("rm-870") || lower.contains("leone") || lower.contains("gp-30") || lower.contains("m1216") {
                baseDmg = 110; bullets = 3; reload = 300
            } else if lower.contains("cối") || lower.contains("rocket") {
                baseDmg = 260; bullets = 3; reload = 330
            } else if lower.contains("gà") {
                baseDmg = 155; bullets = 1; reload = 500
            } else if lower.contains("rìu") || lower.contains("apache") {
                baseDmg = 240; bullets = 1; reload = 480
            } else if lower.contains("boomerang") {
                baseDmg = 210; bullets = 1; reload = 300
            } else if lower.contains("lazer") {
                baseDmg = 250; bullets = 1; reload = 500
            } else {
                baseDmg = 280; bullets = 1; reload = 280
            }
            let scaledDmg = baseDmg + max(0, tier - 1) * 45
            return [
                ItemStatOption(optId: 1, value: scaledDmg),
                ItemStatOption(optId: 12, value: bullets),
                ItemStatOption(optId: 14, value: reload)
            ]
        }
        // Balo (itype == 4)
        if itype == 4 {
            let t = max(1, tier)
            return [ItemStatOption(optId: 13, value: t + 1)]
        }
        // Quần / Áo / Nón (itype 1..3): bảng chỉ số chuẩn gốc 5 bộ SWAT/SAS/SEAL/DELTA/CYBER bậc I..V
        if (1...3).contains(itype) {
            let t = max(1, min(5, tier))
            let upper = name.uppercased()
            if upper.contains("SWAT") {
                switch t {
                case 1: return [ItemStatOption(optId: 0, value: 50)]
                case 2: return [ItemStatOption(optId: 0, value: 100), ItemStatOption(optId: 2, value: 4)]
                case 3: return [ItemStatOption(optId: 0, value: 150), ItemStatOption(optId: 2, value: 8), ItemStatOption(optId: 1, value: 10)]
                case 4: return [ItemStatOption(optId: 0, value: 300), ItemStatOption(optId: 2, value: 15), ItemStatOption(optId: 1, value: 20), ItemStatOption(optId: 3, value: 15)]
                default: return [ItemStatOption(optId: 0, value: 600), ItemStatOption(optId: 2, value: 30), ItemStatOption(optId: 1, value: 30), ItemStatOption(optId: 3, value: 20)]
                }
            } else if upper.contains("SAS") {
                switch t {
                case 1: return [ItemStatOption(optId: 1, value: 5)]
                case 2: return [ItemStatOption(optId: 1, value: 10), ItemStatOption(optId: 2, value: 4)]
                case 3: return [ItemStatOption(optId: 1, value: 15), ItemStatOption(optId: 2, value: 8), ItemStatOption(optId: 3, value: 10)]
                case 4: return [ItemStatOption(optId: 1, value: 30), ItemStatOption(optId: 2, value: 15), ItemStatOption(optId: 3, value: 20), ItemStatOption(optId: 4, value: 10)]
                default: return [ItemStatOption(optId: 1, value: 60), ItemStatOption(optId: 2, value: 30), ItemStatOption(optId: 3, value: 30), ItemStatOption(optId: 4, value: 20)]
                }
            } else if upper.contains("SEAL") {
                switch t {
                case 1: return [ItemStatOption(optId: 2, value: 5)]
                case 2: return [ItemStatOption(optId: 2, value: 10), ItemStatOption(optId: 0, value: 50)]
                case 3: return [ItemStatOption(optId: 2, value: 15), ItemStatOption(optId: 0, value: 100), ItemStatOption(optId: 4, value: 10)]
                case 4: return [ItemStatOption(optId: 2, value: 30), ItemStatOption(optId: 0, value: 200), ItemStatOption(optId: 4, value: 20), ItemStatOption(optId: 3, value: 15)]
                default: return [ItemStatOption(optId: 2, value: 60), ItemStatOption(optId: 0, value: 400), ItemStatOption(optId: 4, value: 30), ItemStatOption(optId: 3, value: 20)]
                }
            } else if upper.contains("DELTA") {
                switch t {
                case 1: return [ItemStatOption(optId: 3, value: 5)]
                case 2: return [ItemStatOption(optId: 3, value: 10), ItemStatOption(optId: 1, value: 5)]
                case 3: return [ItemStatOption(optId: 3, value: 15), ItemStatOption(optId: 1, value: 10), ItemStatOption(optId: 4, value: 10)]
                case 4: return [ItemStatOption(optId: 3, value: 30), ItemStatOption(optId: 1, value: 20), ItemStatOption(optId: 4, value: 20), ItemStatOption(optId: 2, value: 10)]
                default: return [ItemStatOption(optId: 3, value: 60), ItemStatOption(optId: 1, value: 30), ItemStatOption(optId: 4, value: 30), ItemStatOption(optId: 2, value: 20)]
                }
            } else if upper.contains("CYBER") {
                switch t {
                case 1: return [ItemStatOption(optId: 4, value: 5)]
                case 2: return [ItemStatOption(optId: 4, value: 10), ItemStatOption(optId: 3, value: 5)]
                case 3: return [ItemStatOption(optId: 4, value: 15), ItemStatOption(optId: 3, value: 10), ItemStatOption(optId: 0, value: 100)]
                case 4: return [ItemStatOption(optId: 4, value: 30), ItemStatOption(optId: 3, value: 20), ItemStatOption(optId: 0, value: 200), ItemStatOption(optId: 1, value: 15)]
                default: return [ItemStatOption(optId: 4, value: 60), ItemStatOption(optId: 3, value: 30), ItemStatOption(optId: 0, value: 400), ItemStatOption(optId: 1, value: 30)]
                }
            }
        }
        return []
    }

    /// Số viên đạn chuẩn theo nhánh vũ khí (dùng khi customStats không ghi optId=12)
    var weaponBulletCount: Int {
        guard itype == 5 else { return 1 }
        if let opt = statOptions.first(where: { $0.optId == 12 }) {
            return max(1, opt.value)
        }
        switch id {
        case 110...119, 417...421, 635, 694: return 1 // AT
        case 120...129, 636, 695: return 2            // K98 / Súng trường
        case 150...159, 637, 696: return 3            // Hoa cải / Shotgun (chùm 3)
        case 140...149, 400, 401, 493, 504, 638, 697, 9504: return 4 // Súng chuối & Khỉ (4 viên)
        case 160...169, 639, 698: return 3            // Súng cối (3 viên liên thanh)
        case 130...139, 427...431, 640, 699: return 5 // Tiểu liên MG (5 viên liên thanh)
        case 170...179, 491, 641, 700, 9600: return 1 // Súng Gà
        case 180...189, 643, 702: return 1            // Rìu / Apache
        case 190...199, 395, 422...426, 642, 701: return 1 // Boomerang & Captain
        case 200...209, 644, 703: return 1            // Lazer
        default: return 1
        }
    }

    /// Gộp các dòng trùng optId (vd: Nón DELTA IV/V/CN có 2 dòng May mắn) và nhân hệ số +cấp CN / Tăng cường
    func effectiveStatOptions(meta: ItemSocketMeta = .empty) -> [ItemStatOption] {
        let rawOpts = statOptions
        guard !rawOpts.isEmpty else { return [] }
        var order: [Int] = []
        var totals: [Int: Int] = [:]
        for opt in rawOpts {
            if totals[opt.optId] == nil {
                order.append(opt.optId)
                totals[opt.optId] = opt.value
            } else {
                totals[opt.optId] = (totals[opt.optId] ?? 0) + opt.value
            }
        }
        let mult = 1.0 + Double(meta.techLevel * 5 + meta.enhanceBonusPct) / 100.0
        return order.map { optId in
            let baseVal = totals[optId] ?? 0
            let scaledVal: Int
            if (0...5).contains(optId) && mult > 1.0001 {
                scaledVal = Int((Double(baseVal) * mult).rounded())
            } else {
                scaledVal = baseVal
            }
            return ItemStatOption(optId: optId, value: scaledVal)
        }
    }

    var statSummaryLines: [String] {
        effectiveStatLines(meta: .empty)
    }

    func effectiveStatLines(meta: ItemSocketMeta) -> [String] {
        if isInfinityGauntlet {
            return ["Tối đa 6 lỗ Đá vô cực"]
        }
        if itype == 10 {
            if id == 220 { return ["Hồi phục 350 HP"] }
            if id == 230 { return ["Hồi phục 250 HP toàn đội"] }
            return []
        }
        return effectiveStatOptions(meta: meta).map { $0.formattedText }
    }

    /// Trả về bộ 6 chỉ số cộng phẳng (HP, Tấn công, Phòng thủ, May mắn, Đồng đội, Tốc độ) đồng bộ 100% từ statOptions
    func flatStatBonuses() -> (hp: Int, atk: Int, def: Int, luck: Int, team: Int, speed: Int, bullets: Int, reload: Int) {
        var hp = 0, atk = 0, def = 0, luck = 0, team = 0, speed = 0, bullets = 0, reload = 0
        for opt in statOptions {
            switch opt.optId {
            case 0: hp += opt.value
            case 1: atk += opt.value
            case 2: def += opt.value
            case 3: luck += opt.value
            case 4: team += opt.value
            case 5: speed += opt.value
            case 12: bullets = max(bullets, opt.value)
            case 14: reload = opt.value
            default: break
            }
        }
        return (hp, atk, def, luck, team, speed, bullets, reload)
    }

    var isRegularGem: Bool { itype == 12 && ((299...348).contains(id) || (620...624).contains(id)) }
    var isStarStone: Bool { itype == 12 && (470...474).contains(id) }
    var isGalaxyStone: Bool { itype == 12 && (527...566).contains(id) }
    var isInfinityStone: Bool { itype == 12 && (627...632).contains(id) }
    var isHammer: Bool { itype == 13 && (id == 349 || id == 469) }
    var isLuckStone: Bool { itype == 14 && (350...352).contains(id) }
    var isInsurance: Bool { itype == 15 && id == 353 }
    var fullBodySkinKey: String? {
        switch id {
        case 9504: return "khivang"
        default: return nil
        }
    }
    var skinPartsOverride: ArmySkinPartsOverride? {
        guard let body = skinBodyPartId, let leg = skinLegPartId else { return nil }
        return ArmySkinPartsOverride(
            headPartId: skinHeadPartId,
            bodyPartId: body,
            legPartId: leg,
            bagPartId: skinBagPartId,
            gunPartId: skinGunPartId
        )
    }
    var isFullBodySkin: Bool { fullBodySkinKey != nil || skinPartsOverride != nil }
    var isInfinityGauntlet: Bool { id == 646 || itype == 17 }
    var shopBundleQuantity: Int { CombatItemRegistry.spec(for: id)?.bundleBuyCount ?? 1 }
    var isTechGear: Bool { (506...525).contains(id) }
    var isNanoGear: Bool { (649...668).contains(id) }
    var isTechEdgeGear: Bool { (672...691).contains(id) }
    var isTechWorkshopItem: Bool { category == "linhkien" }
    var isBlackMarketItem: Bool {
        category == "choden" || category == "riacn" || id == 9600 || (452...460).contains(id) || (635...644).contains(id) || (694...703).contains(id)
    }
    var isLobbyConsumable: Bool {
        [477, 256, 257, 434, 501, 503, 567, 577, 581, 582, 478, 479, 492, 495, 569, 570, 625, 645, 647, 707, 710].contains(id)
    }
    var isPackableBattleItem: Bool {
        guard let spec = CombatItemRegistry.spec(for: id) else { return false }
        return spec.deliveryKind != .lobbyConsumable && spec.maxPerMatch > 0
    }
    var maxSocketHoles: Int { isInfinityGauntlet ? 6 : 4 }
    var isSocketableEquipment: Bool { ((0...5).contains(itype) && partId >= 0) || isInfinityGauntlet }
    var equipSlotIndex: Int? {
        if (0...5).contains(itype) && partId >= 0 { return itype }
        if isInfinityGauntlet { return 6 }
        return nil
    }

    /// Tóc (itype == 0) chuẩn ảnh gốc:
    /// - 5 tóc cơ bản (5.000 xu): Tóc xanh dương (+5% Đồng đội), Tóc đen (+5% Giáp), Tóc cam (+5% HP), Tóc lá cây (+5% Tấn công), Tóc xanh dạ (+5% May mắn)
    /// - Tóc Dragon Ball & Đầu siêu anh hùng: Tất cả chỉ số +1%
    func hairStatBonus() -> (statIndex: Int?, pct: Int, isAllStats: Bool)? {
        guard itype == 0 else { return nil }
        switch id {
        case 0: return (4, 5, false) // Tóc xanh dương -> Đồng đội +5%
        case 1: return (1, 5, false) // Tóc đen -> Giáp +5%
        case 2: return (0, 5, false) // Tóc cam -> HP +5%
        case 3: return (2, 5, false) // Tóc lá cây -> Tấn công +5%
        case 4: return (3, 5, false) // Tóc xanh dạ -> May mắn +5%
        default:
            return (nil, 1, true)    // Tóc Broly SS / Dragon Ball / Đầu siêu anh hùng -> Tất cả chỉ số +1%
        }
    }

    /// 6 Đá vô cực (id 627..632): mỗi viên cộng +15% theo hệ, riêng Đá Thời Gian (632) cộng +5% tất cả chỉ số
    func infinityStoneBonus() -> (statIndex: Int?, pct: Int, isAllStats: Bool)? {
        guard isInfinityStone else { return nil }
        switch id {
        case 627: return (4, 15, false) // Đá Không Gian -> Đồng đội +15%
        case 628: return (3, 15, false) // Đá Tâm Trí -> May mắn +15%
        case 629: return (1, 15, false) // Đá Thực Tại -> Giáp +15%
        case 630: return (0, 15, false) // Đá Linh Hồn -> HP +15%
        case 631: return (2, 15, false) // Đá Quyền Năng -> Tấn công +15%
        case 632: return (nil, 5, true) // Đá Thời Gian -> Tất cả chỉ số +5%
        default: return nil
        }
    }

    /// Ngọc thường I..XI: (statIdx: 0=HP, 1=Phòng thủ, 2=Tấn công, 3=May mắn, 4=Đồng đội, pct)
    func regularGemBonus() -> (statIndex: Int, pct: Int)? {
        guard isRegularGem else { return nil }
        let pct = max(1, min(tier, 11))
        if name.contains("Hồng ngọc") { return (0, pct) }
        if name.contains("Lam ngọc") { return (1, pct) }
        if name.contains("Thạch anh") { return (2, pct) }
        if name.contains("Hoàng ngọc") { return (3, pct) }
        if name.contains("Lục bảo") { return (4, pct) }
        return nil
    }

    /// 5 Đá sao ngũ hành (lỗ 4 mọi trang bị): +3% theo hệ
    func starStoneBonus() -> (statIndex: Int, pct: Int)? {
        guard isStarStone else { return nil }
        switch id {
        case 470: return (2, 3) // Kim -> Tấn công +3%
        case 471: return (0, 3) // Mộc -> HP +3%
        case 472: return (1, 3) // Thủy -> Giáp +3%
        case 473: return (3, 3) // Hỏa -> May mắn +3%
        case 474: return (4, 3) // Thổ -> Đồng đội +3%
        default: return nil
        }
    }

    /// Đá thiên hà I..X (527..566) lỗ 4: loại đồ cho phép + hiệu ứng 1%..10%
    func galaxyStoneAllowedTypes() -> Set<Int> {
        guard isGalaxyStone else { return [] }
        switch (id - 527) % 4 {
        case 0: return [5]       // Đá Lưu Tinh -> Vũ khí
        case 1: return [1, 2]    // Đá Phá Quân -> Quần, Áo
        case 2: return [0]       // Đá Huyết Nguyệt -> Tóc
        case 3: return [3, 4]    // Đá Phượng Hoàng -> Nón, Balo
        default: return []
        }
    }

    var galaxyStonePct: Int {
        guard isGalaxyStone else { return 0 }
        return max(1, min(10, ((id - 527) / 4) + 1))
    }

    var luckStoneBonusPct: Int {
        switch id {
        case 350: return 20
        case 351: return 30
        case 352: return 40
        default: return 0
        }
    }
}

struct LevelRankDef: Codable, Equatable {
    let level: Int
    let rank: String
    let exp: Int
    let iconId: Int
}

struct BattleMapDef: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let bgId: Int
    let width: Int
    let height: Int
    let bricks: [[Int]]   // [brickId, x, y] in x1 coordinates
    let spawns: [[Int]]   // [x, y] in x1 coordinates
}

struct BattleMapsCatalog: Codable {
    let maps: [BattleMapDef]
}

struct ClassicRigBundle: Codable {
    let version: String
    let zoom: Int
    let baldHeadPartId: Int
    let charInfo: [[[Int]]]
    let images: [String: [Int]]
    let parts: [String: ClassicPartDef]
    let hairs: [ClassicHairOption]
    let outfits: [ClassicOutfitOption]
    let weapons: [ClassicWeaponOption]
    let lobbyMap: ClassicLobbyMapData
    let shopCatalog: [ShopItemDef]
    let levels: [LevelRankDef]?
}

struct ArmySkinPartsOverride: Equatable {
    let headPartId: Int?
    let bodyPartId: Int
    let legPartId: Int
    let bagPartId: Int?
    let gunPartId: Int?
}

struct ArmyClassicLoadout: Equatable {
    var hairIndex: Int
    var outfitIndex: Int
    var weaponIndex: Int

    // True khi người chơi bấm "Tháo ra" trên ô Tóc -> lộ đầu trọc (part 59) + Nón chuẩn $ias::$RLY
    var hairRemoved: Bool = false
    // True khi bật "Hiện nón" trong Tab Chức Năng -> ưu tiên hiển thị Nón thay cho Tóc
    var showHatOverHair: Bool = false
    // True khi người chơi bấm "Tháo ra" trên ô Balo -> ẩn Balo chuẩn $ias::$RLY ($dyg == -1)
    var bagRemoved: Bool = false

    // Live overrides when equipping items from Hành trang in the lobby
    var overrideHairPartId: Int? = nil
    var overrideBodyPartId: Int? = nil
    var overrideLegPartId: Int? = nil
    var overrideHatPartId: Int? = nil
    var overrideBagPartId: Int? = nil
    var overrideGunPartId: Int? = nil
    var fullBodySkinId: String? = nil
    var skinPartsOverride: ArmySkinPartsOverride? = nil
    var equippedSkinItemId: Int? = nil
    var equippedHairItemId: Int? = nil
    var equippedBagItemId: Int? = nil
    var techAuraVariant: Int = 0

    static let defaultStarter = ArmyClassicLoadout(
        hairIndex: 3,    // Tóc lá cây
        outfitIndex: 0,  // SWAT
        weaponIndex: 0   // AT
    )

    func resolvedParts(using data: ClassicRigBundle) -> (hair: Int?, body: Int, leg: Int, hat: Int?, bag: Int?, gun: Int) {
        let h = data.hairs[max(0, min(hairIndex, data.hairs.count - 1))]
        let o = data.outfits[max(0, min(outfitIndex, data.outfits.count - 1))]
        let w = data.weapons[max(0, min(weaponIndex, data.weapons.count - 1))]
        let finalHair: Int? = (hairRemoved || showHatOverHair) ? nil : (overrideHairPartId ?? h.partId)
        let finalHat: Int? = overrideHatPartId ?? o.hat
        let finalBag: Int? = bagRemoved ? nil : (overrideBagPartId ?? o.bag)
        return (
            hair: finalHair,
            body: overrideBodyPartId ?? o.body,
            leg: overrideLegPartId ?? o.leg,
            hat: finalHat,
            bag: finalBag,
            gun: overrideGunPartId ?? w.partId
        )
    }

    func computedStats(using data: ClassicRigBundle) -> ArmyClassicStats {
        let o = data.outfits[max(0, min(outfitIndex, data.outfits.count - 1))]
        let w = data.weapons[max(0, min(weaponIndex, data.weapons.count - 1))]
        return ArmyClassicStats(
            hp: o.hp,
            def: o.def,
            atk: o.atk + w.dmg,
            luck: o.luck,
            team: o.team,
            reload: w.reload,
            bullets: w.bullets
        )
    }
}

struct ArmyClassicStats: Equatable {
    let hp: Int
    let def: Int
    let atk: Int
    let luck: Int
    let team: Int
    let reload: Int
    let bullets: Int
}

struct ArmySpriteLayer {
    let image: UIImage
    let dx: CGFloat
    let dy: CGFloat
    var rotationDeg: Double = 0.0
    var useCenterAnchor: Bool = false
    var slot: Int = -1
}

struct FullBodySkinFrames {
    let baseRows: [[UIImage]]           // 3 hàng (0=Idle, 1=Move, 2=Throw) x N cột (8)
    let glowRows: [[UIImage]]           // Mạch giáp tím nền dịu 3x8
    let leakSparks: [UIImage]           // 16 khung tia điện tím rò rỉ nhảy khớp ngẫu nhiên
    let throwSnapVariants: [[UIImage]]  // 3 biến thể x 8 cột tia điện trên chuối & phóng đầu ngón tay
    var colsPerRow: Int { baseRows.first?.count ?? 4 }
}

struct BananaProjectileAssets {
    let spinFrames: [UIImage]           // 8 khung chuối xoay 360° (64x64)
    let leakFrames: [UIImage]           // 12 khung tia điện tím rò rỉ nhảy điểm trên chuối (64x64)
    let impactFrames: [UIImage]         // 8 khung nổ sét tím chạm sàn (128x128)
}

// MARK: - Player Inventory & Live Equipment Store (Quân nhu + Hành trang chuẩn gốc)

struct ItemSocketMeta: Codable, Equatable {
    var holes: Int
    var gemIds: [Int]
    var techLevel: Int
    var enhanceRank: String
    var techGenCount: Int

    init(holes: Int = 0, gemIds: [Int] = [], techLevel: Int = 0, enhanceRank: String = "", techGenCount: Int = 0) {
        self.holes = holes
        self.gemIds = gemIds
        self.techLevel = techLevel
        self.enhanceRank = enhanceRank
        self.techGenCount = techGenCount
    }

    enum CodingKeys: String, CodingKey {
        case holes, gemIds, techLevel, enhanceRank, techGenCount
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.holes = (try? c.decode(Int.self, forKey: .holes)) ?? 0
        self.gemIds = (try? c.decode([Int].self, forKey: .gemIds)) ?? []
        self.techLevel = (try? c.decode(Int.self, forKey: .techLevel)) ?? 0
        self.enhanceRank = (try? c.decode(String.self, forKey: .enhanceRank)) ?? ""
        self.techGenCount = (try? c.decode(Int.self, forKey: .techGenCount)) ?? 0
    }

    static let empty = ItemSocketMeta(holes: 0, gemIds: [], techLevel: 0, enhanceRank: "", techGenCount: 0)

    var enhanceBonusPct: Int {
        switch enhanceRank {
        case "S": return 15
        case "A": return 12
        case "B": return 10
        case "C": return 8
        case "D": return 6
        case "E": return 5
        case "F": return 4
        case "G": return 3
        case "H": return 2
        case "I": return 1
        default: return 0
        }
    }

    var shortTechBadgeText: String {
        var parts: [String] = []
        if techLevel > 0 { parts.append("+\(techLevel)") }
        if !enhanceRank.isEmpty { parts.append(enhanceRank) }
        if techGenCount > 0 { parts.append("G\(techGenCount)") }
        return parts.joined(separator: "·")
    }

    var hasAnyBadge: Bool {
        holes > 0 || !shortTechBadgeText.isEmpty
    }

    var techSummaryLines: [String] {
        var lines: [String] = []
        if techLevel > 0 {
            lines.append("Cấp công nghệ: +\(techLevel) (+\(techLevel * 5)% chỉ số gốc)")
        }
        if !enhanceRank.isEmpty {
            lines.append("Tăng cường: Bậc \(enhanceRank) (+\(enhanceBonusPct)% chỉ số gốc)")
        }
        if techGenCount > 0 {
            lines.append("Gen công nghệ: \(techGenCount)/2 (+\(techGenCount)% tất cả chỉ số)")
        }
        return lines
    }

    var emptyHoleCount: Int {
        max(0, holes - gemIds.count)
    }

    /// Mặt nạ 6 bit chuẩn gốc M#3223 ($eaU): bit 0..5 tương ứng 6 Đá vô cực id 627..632
    var infinityStoneBitmask: Int {
        var mask = 0
        for gid in gemIds where (627...632).contains(gid) {
            mask |= (1 << (gid - 627))
        }
        return mask
    }

    var distinctInfinityStoneCount: Int {
        var count = 0
        var m = infinityStoneBitmask
        while m > 0 {
            count += (m & 1)
            m >>= 1
        }
        return count
    }
}

enum EquipmentRef: Equatable, Hashable {
    case equipped(slot: Int)
    case bag(entryId: UUID)
}

struct CharacterStatRow: Identifiable {
    let id: Int
    let name: String
    let iconFilename: String
    let baseValue: Int
    let bonusFlat: Int
    let bonusPct: Int
    let totalValue: Int
}

struct CharacterCombatSummary {
    let rankName: String
    let rankIconId: Int
    let rows: [CharacterStatRow]
    let maxHP: Int
    let damage: Int
    let defReductionPct: Double
    let defOverflow: Int
    let luckPct: Double
    let luckOverflow: Int
    let reloadTime: Int
    let bullets: Int
    let movePx: Int
    let reloadReducePct: Int
    let piercePct: Int
    let lifestealPct: Int
    let regenPct: Int
    let gauntletEquipped: Bool
    let gauntletStoneCount: Int
    let gauntletBitmask: Int
    let teamStat: Int
    let powerScore: Int
    let expBonusPct: Int
    let expPercent: Int
    let totalMatches: Int
    let totalWins: Int
    let kdaText: String
}

struct BagItemEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let itemId: Int
    var quantity: Int
    var holes: Int
    var socketedGemIds: [Int]
    var techLevel: Int
    var enhanceRank: String
    var techGenCount: Int

    init(
        id: UUID = UUID(),
        itemId: Int,
        quantity: Int = 1,
        holes: Int = 0,
        socketedGemIds: [Int] = [],
        techLevel: Int = 0,
        enhanceRank: String = "",
        techGenCount: Int = 0
    ) {
        self.id = id
        self.itemId = itemId
        self.quantity = quantity
        self.holes = holes
        self.socketedGemIds = socketedGemIds
        self.techLevel = techLevel
        self.enhanceRank = enhanceRank
        self.techGenCount = techGenCount
    }

    enum CodingKeys: String, CodingKey {
        case id, itemId, quantity, holes, socketedGemIds, techLevel, enhanceRank, techGenCount
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(UUID.self, forKey: .id)
        self.itemId = try c.decode(Int.self, forKey: .itemId)
        self.quantity = try c.decode(Int.self, forKey: .quantity)
        self.holes = (try? c.decode(Int.self, forKey: .holes)) ?? 0
        self.socketedGemIds = (try? c.decode([Int].self, forKey: .socketedGemIds)) ?? []
        self.techLevel = (try? c.decode(Int.self, forKey: .techLevel)) ?? 0
        self.enhanceRank = (try? c.decode(String.self, forKey: .enhanceRank)) ?? ""
        self.techGenCount = (try? c.decode(Int.self, forKey: .techGenCount)) ?? 0
    }

    var socketMeta: ItemSocketMeta {
        ItemSocketMeta(holes: holes, gemIds: socketedGemIds, techLevel: techLevel, enhanceRank: enhanceRank, techGenCount: techGenCount)
    }
}

struct CombatBaloSlot: Codable, Identifiable, Equatable {
    let id: UUID
    let itemId: Int
    var quantity: Int
    var bagEntryId: UUID?

    init(id: UUID = UUID(), itemId: Int, quantity: Int = 1, bagEntryId: UUID? = nil) {
        self.id = id
        self.itemId = itemId
        self.quantity = quantity
        self.bagEntryId = bagEntryId
    }

    enum CodingKeys: String, CodingKey {
        case id, itemId, quantity, bagEntryId
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(UUID.self, forKey: .id)
        self.itemId = try c.decode(Int.self, forKey: .itemId)
        self.quantity = (try? c.decode(Int.self, forKey: .quantity)) ?? 1
        self.bagEntryId = try? c.decode(UUID.self, forKey: .bagEntryId)
    }
}

struct TrashItemEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let itemId: Int
    var quantity: Int
    var holes: Int
    var socketedGemIds: [Int]
    var techLevel: Int
    var enhanceRank: String
    var techGenCount: Int
    let deletedAt: TimeInterval

    init(
        id: UUID = UUID(),
        itemId: Int,
        quantity: Int = 1,
        holes: Int = 0,
        socketedGemIds: [Int] = [],
        techLevel: Int = 0,
        enhanceRank: String = "",
        techGenCount: Int = 0,
        deletedAt: TimeInterval = Date().timeIntervalSince1970
    ) {
        self.id = id
        self.itemId = itemId
        self.quantity = quantity
        self.holes = holes
        self.socketedGemIds = socketedGemIds
        self.techLevel = techLevel
        self.enhanceRank = enhanceRank
        self.techGenCount = techGenCount
        self.deletedAt = deletedAt
    }

    enum CodingKeys: String, CodingKey {
        case id, itemId, quantity, holes, socketedGemIds, techLevel, enhanceRank, techGenCount, deletedAt
    }

    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try c.decode(UUID.self, forKey: .id)
        self.itemId = try c.decode(Int.self, forKey: .itemId)
        self.quantity = (try? c.decode(Int.self, forKey: .quantity)) ?? 1
        self.holes = (try? c.decode(Int.self, forKey: .holes)) ?? 0
        self.socketedGemIds = (try? c.decode([Int].self, forKey: .socketedGemIds)) ?? []
        self.techLevel = (try? c.decode(Int.self, forKey: .techLevel)) ?? 0
        self.enhanceRank = (try? c.decode(String.self, forKey: .enhanceRank)) ?? ""
        self.techGenCount = (try? c.decode(Int.self, forKey: .techGenCount)) ?? 0
        self.deletedAt = (try? c.decode(TimeInterval.self, forKey: .deletedAt)) ?? Date().timeIntervalSince1970
    }

    var socketMeta: ItemSocketMeta {
        ItemSocketMeta(holes: holes, gemIds: socketedGemIds, techLevel: techLevel, enhanceRank: enhanceRank, techGenCount: techGenCount)
    }
}

struct ItemStatOption: Hashable {
    let optId: Int
    let value: Int

    var formattedText: String {
        switch optId {
        case 0: return "HP +\(value)"
        case 1: return "Tấn công +\(value)"
        case 2: return "Giáp +\(value)"
        case 3: return "May mắn +\(value)"
        case 4: return "Đồng đội +\(value)"
        case 5: return "Tốc độ +\(value)"
        case 6: return "HP +\(value)%"
        case 7: return "Tấn công +\(value)%"
        case 8: return "Giáp +\(value)%"
        case 9: return "May mắn +\(value)%"
        case 10: return "Đồng đội +\(value)%"
        case 11: return "Tốc độ +\(value)%"
        case 12: return "Đạn +\(value)"
        case 13: return "Ngăn chứa +\(value)"
        case 14: return "Thời gian nạp đạn \(value)"
        case 18: return "Tất cả chỉ số +\(value)%"
        case 26: return "Cự ly di chuyển +\(value)%"
        case 34: return "Giảm thời gian nạp đạn \(value)%"
        case 35: return "Xuyên giáp \(value)%"
        case 36: return "Hút máu \(value)% sát thương gây ra"
        case 37: return "Hồi \(value)% sát thương nhận vào"
        case 48: return "Gen công nghệ: Tất cả chỉ số +\(value)%"
        case 49: return "HP +\(value)% khi dùng súng thường"
        case 50: return "Sát thương +\(value)% khi dùng súng thường"
        default: return "+\(value)"
        }
    }

    /// Chuẩn $mPM::$iLm khi đồ mới KHÔNG có chỉ số mà đồ đang mặc đang có (hiển thị màu đỏ -val)
    var formattedLostText: String {
        switch optId {
        case 0: return "HP -\(value)"
        case 1: return "Tấn công -\(value)"
        case 2: return "Giáp -\(value)"
        case 3: return "May mắn -\(value)"
        case 4: return "Đồng đội -\(value)"
        case 5: return "Tốc độ -\(value)"
        case 6: return "HP -\(value)%"
        case 7: return "Tấn công -\(value)%"
        case 8: return "Giáp -\(value)%"
        case 9: return "May mắn -\(value)%"
        case 10: return "Đồng đội -\(value)%"
        case 11: return "Tốc độ -\(value)%"
        case 12: return "Đạn -\(value)"
        case 13: return "Ngăn chứa -\(value)"
        case 14: return "Thời gian nạp đạn -\(value)"
        case 18: return "Tất cả chỉ số -\(value)%"
        case 26: return "Cự ly di chuyển -\(value)%"
        case 49: return "HP -\(value)% (súng thường)"
        case 50: return "Sát thương -\(value)% (súng thường)"
        default: return "-\(value)"
        }
    }
}

enum StatCompareTone: Hashable {
    case neutral
    case positive
    case negative
}

struct ComparedStatLine: Identifiable, Hashable {
    let id: String
    let text: String
    let tone: StatCompareTone
}

struct EquippedSlotDisplay: Identifiable {
    let id: Int       // 0: Tóc, 1: Quần, 2: Áo, 3: Nón, 4: Balo, 5: Súng, 6: Huy chương / Găng vô cực
    let label: String
    let item: ShopItemDef?
    let socketMeta: ItemSocketMeta
}

struct PotentialStatSpec: Identifiable {
    let id: Int
    let name: String
    let iconFilename: String
    let baseValue: Int
    let stepPerPoint: Int
}


// MARK: - NPC Gián Điệp ($BQU Hòm đảm bảo · $Dfr Hòm bí ẩn) & NPC Đại Úy ($yqN Nhiệm vụ · $lJP Vòng quay · $aGS Pass)

enum SpyRewardKind: String, Codable, Equatable {
    case xu
    case ngoc
    case item
}

struct SpyRewardEntry: Identifiable, Codable, Equatable {
    let id: Int
    let name: String
    let kind: SpyRewardKind
    let itemId: Int?
    let amount: Int
    let rarity: Int // 0=Thường, 1=Hiếm, 2=Rất hiếm, 3=Cực hiếm, 4=Đặc biệt (Ô vàng)
    let isGoldSlot: Bool
}

struct CaptainDailyQuest: Identifiable, Codable, Equatable {
    let id: Int
    let title: String
    let detail: String
    let target: Int
    var progress: Int
    var claimed: Bool
    let rewardXu: Int
    let rewardNgoc: Int
    let rewardExp: Int
    let rewardItemId: Int?
    let rewardItemQty: Int

    var isCompleted: Bool { progress >= target }
}

struct CaptainPassQuest: Identifiable, Codable, Equatable {
    let id: Int
    let isSeason: Bool
    let title: String
    let target: Int
    var progress: Int
    var claimed: Bool
    let passExpReward: Int

    var isCompleted: Bool { progress >= target }
}

struct CaptainPassTierReward: Identifiable, Equatable {
    let id: Int // level 1..10
    let title: String
    let kind: SpyRewardKind
    let itemId: Int?
    let amount: Int
}

struct CaptainPassState: Codable, Equatable {
    var activePlanName: String // "" | "Thẻ tuần (7 ngày)" | "Thẻ tháng (30 ngày)"
    var expiresAt: Double
    var passExp: Int
    var claimedTiers: [Int]
    var quests: [CaptainPassQuest]

    var isActive: Bool { !activePlanName.isEmpty && expiresAt > Date().timeIntervalSince1970 }
    var currentLevel: Int { min(10, passExp / 100) }
    var expInCurrentLevel: Int { currentLevel >= 10 ? 100 : (passExp % 100) }
}

struct WheelRewardSlot: Identifiable, Equatable {
    let id: Int
    let label: String
    let kind: SpyRewardKind
    let itemId: Int?
    let amount: Int
    let weight: Int
    let isJackpot: Bool
}

private struct InventorySaveSnapshot: Codable {
    let xu: Int
    let ngoc: Int
    let playerLevel: Int?
    let playerExp: Int?
    let bagCapacity: Int
    let equippedByType: [String: Int]
    let equippedMetaByType: [String: ItemSocketMeta]?
    let bagEntries: [BagItemEntry]
    let chestEntries: [BagItemEntry]?
    let combatBaloSlots: [CombatBaloSlot]?
    let trashEntries: [TrashItemEntry]?
    let expBoostUntilTimestamp: Double?
    let exp5BoostUntilTimestamp: Double?
    let afkHoursBank: Int?
    let customPlayerName: String?
    let exclusiveAnnouncement: String?
    let testBoostV62Applied: Bool?
    let potentialPoints: Int?
    let allocatedPotential: [Int]?
    let showHatOverHair: Bool?
    let hideLobbyIcons: Bool?
    let currentZone: Int?
    let lowGraphicsMode: Bool?
    let soundEnabled: Bool?
    let effectsEnabled: Bool?
    let acceptPKInvites: Bool?
    let guaranteedRound: Int?
    let guaranteedClaimedIds: [Int]?
    let dailyQuests: [CaptainDailyQuest]?
    let passState: CaptainPassState?
    let spyStarterGranted: Bool?
    let lastDailyResetDay: String?
    let lastDrillDay: String?
    let drillsDoneToday: Int?
    let lobbyThemeMode: Int?
    let totalMatches: Int?
    let totalWins: Int?
    let totalKills: Int?
    let totalDeaths: Int?
}

final class PlayerInventoryStore: ObservableObject {
    // Chuẩn shop gốc:
    // - Đồ mặc chỉ 5 bộ SWAT/SAS/SEAL/DELTA/CYBER bậc I..V (ẩn đồ Boss Cảm Tử 291..294 & Nón IS I 262)
    // - Súng shop chỉ 40 khẩu bậc 1..4 chuẩn gốc (ẩn Printstream/Kim cương/Gamma/Doppler/Noel/Thánh chiến & 4 súng biến hình chưa có sprite)
    // - Tóc ẩn 4 đầu siêu anh hùng (357 Captain America, 358 Loki, 362 Hawkeye, 363 Winter Soldier)
    // - Ẩn Găng vô cực (646, chỉ ghép ở Tiến sĩ) & Ngọc VI..XI (chỉ nhập ngọc)
    static let hiddenShopItemIds: Set<Int> = {
        var s: Set<Int> = [
            262, 291, 292, 293, 294, 295, 357, 358, 362, 363, 400, 401, 493, 646,
            114, 124, 134, 144, 154, 164, 174, 184, 194, 204,
            115, 125, 135, 145, 155, 165, 175, 185, 195, 205
        ]
        s.formUnion(506...525)
        s.formUnion(324...348)
        s.formUnion(417...431)
        s.formUnion(620...624)
        s.formUnion(635...644)
        s.formUnion(649...668)
        s.formUnion(672...691)
        s.formUnion(694...703)
        return s
    }()
    static let defaultPotentialPoints: Int = 650
    static let potentialSpecs: [PotentialStatSpec] = [
        PotentialStatSpec(id: 0, name: "Sinh lực",  iconFilename: "stat_0.png", baseValue: 1000, stepPerPoint: 10),
        PotentialStatSpec(id: 1, name: "Phòng thủ", iconFilename: "stat_1.png", baseValue: 0,    stepPerPoint: 1),
        PotentialStatSpec(id: 2, name: "Tấn công",  iconFilename: "stat_2.png", baseValue: 0,    stepPerPoint: 1),
        PotentialStatSpec(id: 3, name: "May mắn",   iconFilename: "stat_3.png", baseValue: 0,    stepPerPoint: 1),
        PotentialStatSpec(id: 4, name: "Đồng đội",  iconFilename: "stat_4.png", baseValue: 0,    stepPerPoint: 1),
        PotentialStatSpec(id: 5, name: "Tốc độ",    iconFilename: "stat_5.png", baseValue: 0,    stepPerPoint: 1)
    ]

    @Published var xu: Int = 900_000_000
    @Published var ngoc: Int = 900_000
    @Published var playerLevel: Int = 111
    @Published var playerExp: Int = 1_400_000_000

    static func rankDef(forLevel level: Int) -> LevelRankDef? {
        guard let list = Army3AssetStore.shared.data?.levels, !list.isEmpty else { return nil }
        let idx = max(0, min(level - 1, list.count - 1))
        return list[idx]
    }

    static func rankName(forLevel level: Int) -> String {
        if let def = rankDef(forLevel: level) {
            return def.rank
        }
        return "Tân binh"
    }

    var currentRankName: String {
        Self.rankName(forLevel: playerLevel)
    }

    var currentRankIconId: Int {
        Self.rankDef(forLevel: playerLevel)?.iconId ?? 1300
    }

    /// Tính % kinh nghiệm chuẩn $ias::$imt từ bảng 111 cấp dataLevel (0%..99%)
    var currentExpPercent: Int {
        guard let list = Army3AssetStore.shared.data?.levels, !list.isEmpty else { return 0 }
        let idx = max(0, min(playerLevel - 1, list.count - 1))
        if idx >= list.count - 1 { return 0 }
        let curReq = list[idx].exp
        let nextReq = list[idx + 1].exp
        let span = max(1, nextReq - curReq)
        let clampedExp = max(curReq, playerExp)
        if clampedExp <= curReq { return 0 }
        let rem = max(0, nextReq - clampedExp)
        let pct = 100 - Int((Int64(rem) * 100) / Int64(span))
        return max(0, min(99, pct))
    }

    func meetsLevelRequirement(for item: ShopItemDef) -> Bool {
        playerLevel >= item.requiredLevel
    }
    @Published var bagCapacity: Int = 80 // Mở rộng sẵn 80 ô cho bản test (tối đa 200)
    @Published var equippedByType: [Int: Int] = [:] // itype (0..6) -> ShopItemDef.id
    @Published var equippedMetaByType: [Int: ItemSocketMeta] = [:] // itype (0..5) -> lỗ & ngọc đã khảm
    static let chestCapacity: Int = 50

    @Published var bagEntries: [BagItemEntry] = []
    @Published var chestEntries: [BagItemEntry] = []
    @Published var combatBaloSlots: [CombatBaloSlot] = []
    @Published var trashEntries: [TrashItemEntry] = []
    @Published var expBoostUntilTimestamp: Double = 0.0
    @Published var exp5BoostUntilTimestamp: Double = 0.0
    @Published var afkHoursBank: Int = 0
    @Published var customPlayerName: String = ""
    @Published var exclusiveAnnouncement: String = ""
    private var testBoostV62Applied: Bool = false
    @Published var potentialPoints: Int = 650
    @Published var showHatOverHair: Bool = false
    @Published var hideLobbyIcons: Bool = false
    @Published var currentZone: Int = 0
    @Published var lowGraphicsMode: Bool = false
    @Published var soundEnabled: Bool = true
    @Published var effectsEnabled: Bool = true
    @Published var acceptPKInvites: Bool = true
    /// 0 = Tết Tự động theo giờ · 1 = Tết Sáng · 2 = Tết Hoàng hôn · 3 = Tết Đêm · 4 = Thành phố Công Nghệ
    @Published var lobbyThemeMode: Int = 0
    @Published var totalMatches: Int = 0
    @Published var totalWins: Int = 0
    @Published var totalKills: Int = 0
    @Published var totalDeaths: Int = 0
    @Published var allocatedPotential: [Int] = [0, 0, 0, 0, 0, 0]
    @Published var guaranteedRound: Int = 1
    @Published var guaranteedClaimedIds: [Int] = []
    @Published var dailyQuests: [CaptainDailyQuest] = []
    @Published var passState: CaptainPassState = PlayerInventoryStore.makeDefaultPassState()
    @Published var drillsDoneToday: Int = 0
    private var lastDailyResetDay: String = ""
    private var lastDrillDay: String = ""
    private var spyStarterGranted: Bool = false

    static let maxDailyDrills: Int = 10

    private static func currentDayStamp() -> String {
        let df = DateFormatter()
        df.calendar = Calendar(identifier: .gregorian)
        df.locale = Locale(identifier: "en_US_POSIX")
        df.dateFormat = "yyyy-MM-dd"
        return df.string(from: Date())
    }

    var remainingDailyDrills: Int {
        let today = Self.currentDayStamp()
        if lastDrillDay != today { return Self.maxDailyDrills }
        return max(0, Self.maxDailyDrills - drillsDoneToday)
    }
    @Published var loadout: ArmyClassicLoadout

    private let catalogById: [Int: ShopItemDef]
    private let saveKey: String

    init(playerName: String = "", initialLoadout: ArmyClassicLoadout) {
        self.loadout = initialLoadout
        let cleanName = playerName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        self.saveKey = "army3_v46_inv_\(cleanName.isEmpty ? "default" : cleanName)"

        let catalog = Army3AssetStore.shared.data?.shopCatalog ?? []
        var map: [Int: ShopItemDef] = [:]
        for item in catalog {
            map[item.id] = item
        }
        self.catalogById = map

        if loadSavedState() {
            applyTestBoostV62IfNeeded()
            applyOverridesToLoadout()
            return
        }

        // Mặc định tân thủ mặc sẵn đủ 6 món (Tóc, Quần, Áo, Nón, Balo, Súng) — ô 7 Huy chương trống
        if let data = Army3AssetStore.shared.data {
            let parts = initialLoadout.resolvedParts(using: data)
            if let hairPid = parts.hair,
               let hairItem = catalog.first(where: { $0.itype == 0 && $0.partId == hairPid }) {
                equippedByType[0] = hairItem.id
            }
            if let legItem = catalog.first(where: { $0.itype == 1 && $0.partId == parts.leg }) {
                equippedByType[1] = legItem.id
            }
            if let bodyItem = catalog.first(where: { $0.itype == 2 && $0.partId == parts.body }) {
                equippedByType[2] = bodyItem.id
            }
            if let hatPid = parts.hat,
               let hatItem = catalog.first(where: { $0.itype == 3 && $0.partId == hatPid }) {
                equippedByType[3] = hatItem.id
            }
            if let bagPid = parts.bag,
               let bagItem = catalog.first(where: { $0.itype == 4 && $0.partId == bagPid }) {
                equippedByType[4] = bagItem.id
            }
            if let gunItem = catalog.first(where: { $0.itype == 5 && $0.partId == parts.gun }) {
                equippedByType[5] = gunItem.id
            }
        }

        var starterBag: [BagItemEntry] = []
        if map[477] != nil { starterBag.append(BagItemEntry(itemId: 477, quantity: 1)) } // Túi hành trang
        if map[349] != nil { starterBag.append(BagItemEntry(itemId: 349, quantity: 2)) } // Búa chuyên dụng
        if map[220] != nil { starterBag.append(BagItemEntry(itemId: 220, quantity: 2)) } // Cứu thương
        self.bagEntries = starterBag
        self.dailyQuests = Self.makeDefaultDailyQuests()
        self.passState = Self.makeDefaultPassState()
        self.lastDailyResetDay = Self.currentDayStamp()
        self.lastDrillDay = Self.currentDayStamp()
        self.drillsDoneToday = 0
        self.spyStarterGranted = true
        self.testBoostV62Applied = true
        applyOverridesToLoadout()
        saveState()
    }

    private func applyTestBoostV62IfNeeded() {
        guard !testBoostV62Applied else { return }
        testBoostV62Applied = true
        if playerLevel < 111 {
            playerLevel = 111
            playerExp = max(playerExp, 1_400_000_000)
        }
        if xu < 900_000_000 { xu = 900_000_000 }
        if ngoc < 900_000 { ngoc = 900_000 }
        if potentialPoints < 650 { potentialPoints = 650 }
        if bagCapacity < 80 { bagCapacity = 80 }
        saveState()
    }

    func resolvedPlayerName(fallback: String) -> String {
        let c = customPlayerName.trimmingCharacters(in: .whitespacesAndNewlines)
        if !c.isEmpty { return c }
        let fb = fallback.trimmingCharacters(in: .whitespacesAndNewlines)
        return fb.isEmpty ? "Chiến Binh" : fb
    }

    /// So sánh chỉ số trang bị chuẩn 100% (đã gộp dòng trùng optId & tính cả +cấp CN / Tăng cường của cả 2 món)
    /// - delta > 0: xanh lá "(+X)" · delta < 0: đỏ "(-X)" · delta == 0: trắng · chỉ số mất đi: đỏ "-X"
    /// - Riêng optId == 14 (Thời gian nạp đạn): số càng NHỎ càng tốt (delta < 0 -> xanh lá, delta > 0 -> đỏ)
    func comparedStatLines(for item: ShopItemDef, meta: ItemSocketMeta = .empty, compareWithEquipped: Bool = true) -> [ComparedStatLine] {
        let newOpts = item.effectiveStatOptions(meta: meta)
        guard compareWithEquipped,
              let slotIdx = item.equipSlotIndex,
              let eqId = equippedByType[slotIdx],
              let eqItem = catalogById[eqId],
              !newOpts.isEmpty else {
            return item.effectiveStatLines(meta: meta).enumerated().map { idx, line in
                ComparedStatLine(id: "s_\(idx)_\(line)", text: line, tone: .neutral)
            }
        }
        let eqMeta = equippedMetaByType[slotIdx] ?? .empty
        let eqOpts = eqItem.effectiveStatOptions(meta: eqMeta)
        guard !eqOpts.isEmpty else {
            return newOpts.enumerated().map { idx, opt in
                ComparedStatLine(id: "n_\(idx)_\(opt.optId)", text: opt.formattedText, tone: .neutral)
            }
        }

        var result: [ComparedStatLine] = []
        for (idx, opt) in newOpts.enumerated() {
            let oldVal = eqOpts.first(where: { $0.optId == opt.optId })?.value ?? 0
            let delta = opt.value - oldVal
            let lowerIsBetter = (opt.optId == 14)
            if delta > 0 {
                result.append(ComparedStatLine(
                    id: "c_\(idx)_\(opt.optId)",
                    text: "\(opt.formattedText) (+\(delta))",
                    tone: lowerIsBetter ? .negative : .positive
                ))
            } else if delta < 0 {
                result.append(ComparedStatLine(
                    id: "c_\(idx)_\(opt.optId)",
                    text: "\(opt.formattedText) (\(delta))",
                    tone: lowerIsBetter ? .positive : .negative
                ))
            } else {
                result.append(ComparedStatLine(
                    id: "c_\(idx)_\(opt.optId)",
                    text: opt.formattedText,
                    tone: .neutral
                ))
            }
        }
        for (idx, eqOpt) in eqOpts.enumerated() {
            if !newOpts.contains(where: { $0.optId == eqOpt.optId }) {
                result.append(ComparedStatLine(
                    id: "lost_\(idx)_\(eqOpt.optId)",
                    text: eqOpt.formattedLostText,
                    tone: .negative
                ))
            }
        }
        return result
    }

    func itemDef(forId id: Int) -> ShopItemDef? {
        catalogById[id]
    }

    /// Chuẩn 7 ô trang bị gốc trên đầu Hành trang: Tóc (0) -> Quần (1) -> Áo (2) -> Nón (3) -> Balo (4) -> Súng (5) -> Huy chương (6)
    var allEquippedSlots: [EquippedSlotDisplay] {
        let specs: [(Int, String)] = [
            (0, "Tóc"),
            (1, "Quần"),
            (2, "Áo"),
            (3, "Nón"),
            (4, "Balo"),
            (5, "Súng"),
            (6, "Huy chương")
        ]
        return specs.map { (itype, label) in
            let item = equippedByType[itype].flatMap { catalogById[$0] }
            let meta = equippedMetaByType[itype] ?? .empty
            return EquippedSlotDisplay(id: itype, label: label, item: item, socketMeta: meta)
        }
    }

    func bagEntry(at slotIndex: Int) -> BagItemEntry? {
        guard slotIndex >= 0 && slotIndex < bagEntries.count else { return nil }
        return bagEntries[slotIndex]
    }

    /// Số ngăn Balo mang vật phẩm chiến đấu dựa trên Balo đang mặc (không mặc Balo = 2 ô, Balo bậc I..V = 2..6 ô)
    var maxCombatBaloSlots: Int {
        if let bagId = equippedByType[4], let def = catalogById[bagId] {
            if let slotOpt = def.statOptions.first(where: { $0.optId == 13 }) {
                return min(5, max(2, slotOpt.value))
            }
            return min(5, max(2, def.tier + 1))
        }
        return 2
    }

    func isExpBoostActive(at now: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        expBoostUntilTimestamp > now
    }

    func isExp5BoostActive(at now: TimeInterval = Date().timeIntervalSince1970) -> Bool {
        exp5BoostUntilTimestamp > now
    }

    /// Chuẩn gốc dataItem 434: x2 = 2, x5 = 5, dùng cùng lúc x2 + x5 = x7 EXP!
    func effectiveExpMultiplier(at now: TimeInterval = Date().timeIntervalSince1970) -> Int {
        let has2 = isExpBoostActive(at: now)
        let has5 = isExp5BoostActive(at: now)
        if has2 && has5 { return 7 }
        if has5 { return 5 }
        if has2 { return 2 }
        return 1
    }

    func remainingExpBoostText(at now: TimeInterval = Date().timeIntervalSince1970) -> String? {
        let rem = max(expBoostUntilTimestamp - now, exp5BoostUntilTimestamp - now)
        guard rem > 0 else { return nil }
        let totalMin = Int(ceil(rem / 60.0))
        let h = totalMin / 60
        let m = totalMin % 60
        let mult = effectiveExpMultiplier(at: now)
        let timeStr = h > 0 ? "\(h)h\(String(format: "%02d", m))p" : "\(max(1, m))p"
        return "x\(mult) · \(timeStr)"
    }

    @discardableResult
    func buy(_ item: ShopItemDef, quantity: Int = 1, useAltGem: Bool = false) -> String {
        let qty = max(1, min(quantity, 999))
        let bundleQty = max(1, item.shopBundleQuantity)
        let receivedQty = qty * bundleQty
        let payingGem: Bool
        let unitPrice: Int
        if useAltGem, let gemP = item.altGemPrice {
            payingGem = true
            unitPrice = gemP
        } else {
            payingGem = item.isGem
            unitPrice = item.price
        }
        let totalCost = unitPrice * qty

        let slotsNeeded: Int
        if item.stackable {
            slotsNeeded = bagEntries.contains(where: { $0.itemId == item.id }) ? 0 : 1
        } else {
            slotsNeeded = qty
        }
        if bagEntries.count + slotsNeeded > bagCapacity {
            return "Hành trang không đủ ô trống (\(bagEntries.count)/\(bagCapacity) ô)!"
        }

        if item.isTechEdgeGear {
            guard quantityOfItemInBag(692) >= qty else {
                return "Cần kèm \(qty) Vé Rìa công nghệ (mua tại tab Hàng Hiếm · Chợ đen) để mua \(item.name)."
            }
        }

        if payingGem {
            guard ngoc >= totalCost else {
                return "Bạn chưa đủ ngọc để mua."
            }
            ngoc -= totalCost
        } else {
            guard xu >= totalCost else {
                return "Bạn chưa đủ tiền để mua."
            }
            xu -= totalCost
        }
        if item.isTechEdgeGear {
            _ = consumeItemById(692, amount: qty)
        }


        if item.stackable {
            if let idx = bagEntries.firstIndex(where: { $0.itemId == item.id }) {
                bagEntries[idx].quantity += receivedQty
            } else {
                bagEntries.append(BagItemEntry(itemId: item.id, quantity: receivedQty))
            }
        } else {
            for _ in 0..<qty {
                bagEntries.append(BagItemEntry(itemId: item.id, quantity: 1))
            }
        }

        recordQuestProgress(questId: 1, delta: 1)
        recordPassProgress(questId: 101, delta: 1)
        saveState()
        return "Cám ơn bạn đã mua hàng!"
    }

    func baloPackedCount(for entryId: UUID) -> Int {
        combatBaloSlots.filter { $0.bagEntryId == entryId }.count
    }

    func isEntryInBalo(_ entryId: UUID) -> Bool {
        combatBaloSlots.contains(where: { $0.bagEntryId == entryId })
    }

    func canPackIntoBalo(entry: BagItemEntry) -> Bool {
        guard let item = catalogById[entry.itemId] else { return false }
        if item.isPackableBattleItem, let spec = CombatItemRegistry.spec(for: item.id) {
            let sameTypeCount = combatBaloSlots.filter { $0.itemId == item.id }.count
            let entryCount = baloPackedCount(for: entry.id)
            return sameTypeCount < spec.maxPerMatch && entryCount < entry.quantity
        }
        if item.itype == 5 && !item.isFullBodySkin {
            return !isEntryInBalo(entry.id)
        }
        return false
    }

    /// Chuẩn gốc Mobi Army 3 ($hsr::$adH / $hgP::$nkG): đánh dấu vật phẩm / vũ khí phụ vào Ba lô (nền cam #FFAA33), KHÔNG trừ số lượng trong Hành trang
    @discardableResult
    func packIntoCombatBalo(entry: BagItemEntry) -> (ok: Bool, message: String) {
        guard let item = catalogById[entry.itemId],
              let bagIdx = bagEntries.firstIndex(where: { $0.id == entry.id }) else {
            return (false, "Vật phẩm không hợp lệ.")
        }
        let isGun = (item.itype == 5 && !item.isFullBodySkin)
        let maxPerMatch: Int
        if item.isPackableBattleItem, let spec = CombatItemRegistry.spec(for: item.id) {
            maxPerMatch = spec.maxPerMatch
        } else if isGun {
            maxPerMatch = 1
        } else {
            return (false, "Vật phẩm này không thể cất vào balô.")
        }

        if !meetsLevelRequirement(for: item) {
            return (false, "Cần đạt cấp \(item.requiredLevel) để dùng \(item.name).")
        }

        if isGun {
            if isEntryInBalo(entry.id) {
                return (false, "\(item.name) đã nằm trong balô.")
            }
        } else {
            let currentPackedOfSame = combatBaloSlots.filter { $0.itemId == item.id }.count
            if currentPackedOfSame >= maxPerMatch {
                return (false, "Chỉ có thể mang theo \(maxPerMatch) item này")
            }
            let packedFromEntry = baloPackedCount(for: entry.id)
            if packedFromEntry >= bagEntries[bagIdx].quantity {
                return (false, "Số lượng \(item.name) trong hành trang không đủ.")
            }
        }

        guard combatBaloSlots.count < maxCombatBaloSlots else {
            return (false, "Balô đã đầy (\(combatBaloSlots.count)/\(maxCombatBaloSlots) ngăn).")
        }

        combatBaloSlots.append(CombatBaloSlot(itemId: item.id, quantity: 1, bagEntryId: entry.id))
        saveState()
        return (true, "")
    }

    @discardableResult
    func unpackFromCombatBalo(slotId: UUID) -> String {
        guard let sIdx = combatBaloSlots.firstIndex(where: { $0.id == slotId }) else { return "" }
        combatBaloSlots.remove(at: sIdx)
        saveState()
        return ""
    }

    @discardableResult
    func unpackEntryFromCombatBalo(entryId: UUID) -> String {
        combatBaloSlots.removeAll(where: { $0.bagEntryId == entryId })
        saveState()
        return ""
    }

    /// Tiêu hao 1 vật phẩm chiến đấu khỏi Hành trang khi dùng trong trận thường (1v1 / 2v2).
    func consumeBattleItem(itemId: Int) {
        guard let bIdx = bagEntries.firstIndex(where: { $0.itemId == itemId && $0.quantity > 0 }) else { return }
        let entryId = bagEntries[bIdx].id
        if bagEntries[bIdx].quantity > 1 {
            bagEntries[bIdx].quantity -= 1
            let remainingQty = bagEntries[bIdx].quantity
            while combatBaloSlots.filter({ $0.bagEntryId == entryId }).count > remainingQty {
                if let lastIdx = combatBaloSlots.lastIndex(where: { $0.bagEntryId == entryId }) {
                    combatBaloSlots.remove(at: lastIdx)
                } else {
                    break
                }
            }
        } else {
            bagEntries.remove(at: bIdx)
            combatBaloSlots.removeAll(where: { $0.bagEntryId == entryId })
        }
        saveState()
    }

    // MARK: - Rương Đồ (Cất / Lấy ra / Bán từ Rương 50 ô)

    @discardableResult
    func storeInChest(entry: BagItemEntry) -> String {
        guard let item = catalogById[entry.itemId],
              let bagIdx = bagEntries.firstIndex(where: { $0.id == entry.id }) else { return "" }
        if isEntryInBalo(entry.id) {
            return "Vật phẩm đã cất vào balô, bỏ ra khỏi balô rồi mới cất vào rương được."
        }
        let moving = bagEntries[bagIdx]
        if item.stackable && moving.holes == 0 && moving.socketedGemIds.isEmpty && moving.techLevel == 0 && moving.enhanceRank.isEmpty && moving.techGenCount == 0 {
            if let cIdx = chestEntries.firstIndex(where: { $0.itemId == item.id && $0.holes == 0 && $0.socketedGemIds.isEmpty && $0.techLevel == 0 && $0.enhanceRank.isEmpty && $0.techGenCount == 0 }) {
                chestEntries[cIdx].quantity += moving.quantity
            } else {
                guard chestEntries.count < Self.chestCapacity else {
                    return "Rương Đồ đã đầy (\(chestEntries.count)/\(Self.chestCapacity) ô)."
                }
                chestEntries.append(moving)
            }
        } else {
            guard chestEntries.count < Self.chestCapacity else {
                return "Rương Đồ đã đầy (\(chestEntries.count)/\(Self.chestCapacity) ô)."
            }
            chestEntries.append(moving)
        }
        bagEntries.remove(at: bagIdx)
        saveState()
        return "Đã cất \(item.name) vào Rương Đồ!"
    }

    @discardableResult
    func withdrawFromChest(entry: BagItemEntry) -> String {
        guard let item = catalogById[entry.itemId],
              let cIdx = chestEntries.firstIndex(where: { $0.id == entry.id }) else { return "" }
        let moving = chestEntries[cIdx]
        if item.stackable && moving.holes == 0 && moving.socketedGemIds.isEmpty && moving.techLevel == 0 && moving.enhanceRank.isEmpty && moving.techGenCount == 0 {
            if let bIdx = bagEntries.firstIndex(where: { $0.itemId == item.id && $0.holes == 0 && $0.socketedGemIds.isEmpty && $0.techLevel == 0 && $0.enhanceRank.isEmpty && $0.techGenCount == 0 }) {
                bagEntries[bIdx].quantity += moving.quantity
            } else {
                guard bagEntries.count < bagCapacity else {
                    return "Hành trang đã đầy (\(bagEntries.count)/\(bagCapacity) ô)."
                }
                bagEntries.append(moving)
            }
        } else {
            guard bagEntries.count < bagCapacity else {
                return "Hành trang đã đầy (\(bagEntries.count)/\(bagCapacity) ô)."
            }
            bagEntries.append(moving)
        }
        chestEntries.remove(at: cIdx)
        saveState()
        return "Đã lấy \(item.name) về Hành trang!"
    }

    @discardableResult
    func sellFromChest(entry: BagItemEntry) -> String {
        guard let item = catalogById[entry.itemId],
              let cIdx = chestEntries.firstIndex(where: { $0.id == entry.id }) else { return "" }
        if item.isInfinityStone {
            return "\(item.name) không thể bán hoặc giao dịch."
        }
        if !chestEntries[cIdx].socketedGemIds.isEmpty {
            return "Cần lấy ra và tháo ngọc ở NPC Tiến sĩ trước khi bán \(item.name)."
        }
        if chestEntries[cIdx].techLevel > 0 {
            return "\(item.name) đang ở cấp +\(chestEntries[cIdx].techLevel). Hãy chuyển hóa cấp công nghệ trước khi bán."
        }
        let bundle = max(1, item.shopBundleQuantity)
        let refundAmount: Int
        let refundInGem: Bool
        if item.isGem {
            let perUnitGem = item.price / (2 * bundle)
            if perUnitGem >= 1 {
                refundAmount = perUnitGem
                refundInGem = true
            } else {
                refundAmount = max(50, (item.price * 300) / bundle)
                refundInGem = false
            }
        } else {
            refundAmount = max(1, (item.price * 4 / 10) / bundle)
            refundInGem = false
        }
        if refundInGem { ngoc += refundAmount } else { xu += refundAmount }
        if chestEntries[cIdx].quantity > 1 {
            chestEntries[cIdx].quantity -= 1
        } else {
            chestEntries.remove(at: cIdx)
        }
        saveState()
        let unit = refundInGem ? "ngọc" : "xu"
        return "Đã bán \(item.name) (+\(Self.formatCurrency(refundAmount)) \(unit))."
    }

    // MARK: - Cài Đặt & Chức Năng Ngoài Sảnh (Hiện nón/tóc, Tắt icon, Đổi khu vực, Đồ họa, Hiệu ứng...)

    @discardableResult
    func toggleShowHatOverHair() -> String {
        showHatOverHair.toggle()
        applyOverridesToLoadout()
        saveState()
        return showHatOverHair ? "Đã chuyển sang Hiện nón." : "Đã chuyển sang Hiện tóc."
    }

    @discardableResult
    func toggleHideLobbyIcons() -> String {
        hideLobbyIcons.toggle()
        saveState()
        return hideLobbyIcons ? "Đã tắt icon trên sảnh." : "Đã bật icon trên sảnh."
    }

    @discardableResult
    func setZone(_ zone: Int) -> String {
        let clamped = max(0, min(9, zone))
        currentZone = clamped
        saveState()
        return "Đã chuyển sang Khu vực \(clamped)."
    }

    @discardableResult
    func toggleLowGraphics() -> String {
        lowGraphicsMode.toggle()
        saveState()
        return lowGraphicsMode ? "Đã bật chế độ Đồ họa thấp." : "Đã chuyển về Đồ họa cao."
    }

    @discardableResult
    func toggleSound() -> String {
        soundEnabled.toggle()
        saveState()
        return soundEnabled ? "Đã bật âm thanh." : "Đã tắt âm thanh."
    }

    @discardableResult
    func toggleEffects() -> String {
        effectsEnabled.toggle()
        saveState()
        return effectsEnabled ? "Đã bật hiệu ứng sảnh." : "Đã tắt hiệu ứng sảnh."
    }

    @discardableResult
    func togglePKInvites() -> String {
        acceptPKInvites.toggle()
        saveState()
        return acceptPKInvites ? "Lời mời PK: Luôn nhận." : "Lời mời PK: Đã tắt nhận lời mời."
    }

    var isTetLobbyTheme: Bool { lobbyThemeMode != 4 }

    var resolvedTetTimeSuffix: String {
        switch lobbyThemeMode {
        case 1: return ""
        case 2: return "_s"
        case 3: return "_n"
        default:
            let hour = Calendar.current.component(.hour, from: Date())
            if hour >= 6 && hour < 16 { return "" }
            if hour >= 16 && hour < 19 { return "_s" }
            return "_n"
        }
    }

    var lobbyThemeShortLabel: String {
        switch lobbyThemeMode {
        case 1: return "Tết\nSáng"
        case 2: return "Tết\nChiều"
        case 3: return "Tết\nĐêm"
        case 4: return "Sảnh\nCông Nghệ"
        default: return "Tết\nTự động"
        }
    }

    @discardableResult
    func cycleLobbyTheme() -> String {
        lobbyThemeMode = (lobbyThemeMode + 1) % 5
        saveState()
        switch lobbyThemeMode {
        case 1: return "Đã chuyển nền sảnh: Tết 2027 (Ban ngày)."
        case 2: return "Đã chuyển nền sảnh: Tết 2027 (Hoàng hôn)."
        case 3: return "Đã chuyển nền sảnh: Tết 2027 (Ban đêm)."
        case 4: return "Đã chuyển nền sảnh: Thành phố Công Nghệ."
        default: return "Đã chuyển nền sảnh: Tết 2027 (Tự động theo giờ)."
        }
    }

    @discardableResult
    func recordBattleOutcome(
        isTraining: Bool,
        victory: Bool,
        kills: Int,
        deaths: Int,
        rewardXu: Int,
        rewardNgoc: Int,
        rewardExp: Int
    ) -> (leveledUp: Bool, newLevel: Int, finalExp: Int) {
        totalMatches += 1
        if victory { totalWins += 1 }
        totalKills += max(0, kills)
        totalDeaths += max(0, deaths)
        xu += max(0, rewardXu)
        ngoc += max(0, rewardNgoc)
        if isTraining && victory {
            recordQuestProgress(questId: 4, delta: 1)
            recordPassProgress(questId: 203, delta: 1)
        }
        let mult = effectiveExpMultiplier()
        let finalExp = max(0, rewardExp) * mult
        let lvRes = addExp(max(0, rewardExp))
        saveState()
        return (lvRes.leveledUp, lvRes.newLevel, finalExp)
    }

    private func trimExcessCombatBaloSlots() {
        let limit = maxCombatBaloSlots
        while combatBaloSlots.count > limit {
            combatBaloSlots.removeLast()
        }
    }

    /// Đổi trang bị từ Hành trang lên người (món cũ trả lại vào đúng ô Hành trang)
    @discardableResult
    func equip(entry: BagItemEntry) -> String {
        guard let item = catalogById[entry.itemId] else { return "" }
        guard let targetSlot = item.equipSlotIndex else {
            return "\(item.name) dùng trong trận đấu hoặc nâng cấp."
        }
        if !meetsLevelRequirement(for: item) {
            return "Cần đạt cấp \(item.requiredLevel) để trang bị \(item.name)."
        }
        if item.isTechEdgeGear {
            if let eqGunId = equippedByType[5], let eqGun = catalogById[eqGunId], eqGun.isFullBodySkin {
                return "\(item.name) chỉ mặc cùng súng thường, không mặc chung trang phục biến hình (\(eqGun.name))."
            }
        }
        if item.isFullBodySkin {
            for slot in 1...4 {
                if let eqId = equippedByType[slot], let eqDef = catalogById[eqId], eqDef.isTechEdgeGear {
                    return "Đang mặc đồ Rìa công nghệ (\(eqDef.name)) — chỉ mặc cùng súng thường, không mặc chung \(item.name)."
                }
            }
        }
        guard let bagIdx = bagEntries.firstIndex(where: { $0.id == entry.id }) else { return "" }

        combatBaloSlots.removeAll(where: { $0.bagEntryId == entry.id })

        let oldEquippedId = equippedByType[targetSlot]
        let oldEquippedMeta = equippedMetaByType[targetSlot] ?? .empty
        let incomingMeta = bagEntries[bagIdx].socketMeta

        equippedByType[targetSlot] = item.id
        equippedMetaByType[targetSlot] = incomingMeta

        bagEntries.remove(at: bagIdx)
        if let oldId = oldEquippedId {
            bagEntries.insert(
                BagItemEntry(itemId: oldId, quantity: 1, holes: oldEquippedMeta.holes, socketedGemIds: oldEquippedMeta.gemIds, techLevel: oldEquippedMeta.techLevel, enhanceRank: oldEquippedMeta.enhanceRank, techGenCount: oldEquippedMeta.techGenCount),
                at: min(bagIdx, bagEntries.count)
            )
        }

        if targetSlot == 4 {
            trimExcessCombatBaloSlots()
        }
        applyOverridesToLoadout()
        saveState()

        return "Đã trang bị \(item.name)!"
    }

    /// Chuẩn gốc Army 3 ($ias::$RLY): tháo được Tóc (ô 0 -> lộ đầu trọc + Nón) và Balo (ô 4 -> ẩn balo)
    @discardableResult
    func unequipHair() -> String {
        guard let hairId = equippedByType[0], let item = catalogById[hairId] else { return "" }
        guard bagEntries.count < bagCapacity else {
            return "Hành trang đã đầy, không thể tháo \(item.name)."
        }
        let meta = equippedMetaByType.removeValue(forKey: 0) ?? .empty
        equippedByType.removeValue(forKey: 0)
        bagEntries.insert(BagItemEntry(itemId: hairId, quantity: 1, holes: meta.holes, socketedGemIds: meta.gemIds, techLevel: meta.techLevel, enhanceRank: meta.enhanceRank, techGenCount: meta.techGenCount), at: 0)
        applyOverridesToLoadout()
        saveState()
        return "Đã tháo \(item.name)!"
    }

    @discardableResult
    func unequipBag() -> String {
        guard let bagId = equippedByType[4], let item = catalogById[bagId] else { return "" }
        guard bagEntries.count < bagCapacity else {
            return "Hành trang đã đầy, không thể tháo \(item.name)."
        }
        let meta = equippedMetaByType.removeValue(forKey: 4) ?? .empty
        equippedByType.removeValue(forKey: 4)
        bagEntries.insert(BagItemEntry(itemId: bagId, quantity: 1, holes: meta.holes, socketedGemIds: meta.gemIds, techLevel: meta.techLevel, enhanceRank: meta.enhanceRank, techGenCount: meta.techGenCount), at: 0)
        trimExcessCombatBaloSlots()
        applyOverridesToLoadout()
        saveState()
        return "Đã tháo \(item.name)!"
    }

    @discardableResult
    func unequipAccessorySlot() -> String {
        guard let accId = equippedByType[6], let item = catalogById[accId] else { return "" }
        guard bagEntries.count < bagCapacity else {
            return "Hành trang đã đầy, không thể tháo \(item.name)."
        }
        let meta = equippedMetaByType.removeValue(forKey: 6) ?? .empty
        equippedByType.removeValue(forKey: 6)
        bagEntries.insert(BagItemEntry(itemId: accId, quantity: 1, holes: meta.holes, socketedGemIds: meta.gemIds, techLevel: meta.techLevel, enhanceRank: meta.enhanceRank, techGenCount: meta.techGenCount), at: 0)
        saveState()
        return "Đã tháo \(item.name)!"
    }

    var totalSpentPotential: Int {
        allocatedPotential.reduce(0, +)
    }

    func potentialStatValue(at index: Int) -> Int {
        guard index >= 0 && index < Self.potentialSpecs.count else { return 0 }
        let spec = Self.potentialSpecs[index]
        let spent = index < allocatedPotential.count ? allocatedPotential[index] : 0
        return spec.baseValue + spent * spec.stepPerPoint
    }

    @discardableResult
    func allocatePotential(statIndex: Int, amount: Int) -> (ok: Bool, message: String) {
        guard statIndex >= 0 && statIndex < Self.potentialSpecs.count else {
            return (false, "Chỉ số không hợp lệ.")
        }
        guard potentialPoints > 0 else {
            return (false, "Bạn hãy tiếp tục chiến đấu để có thêm điểm tiềm năng.")
        }
        guard amount >= 1 && amount <= potentialPoints else {
            return (false, "Số điểm không hợp lệ (1 - \(potentialPoints)).")
        }
        if allocatedPotential.count != Self.potentialSpecs.count {
            allocatedPotential = Array(repeating: 0, count: Self.potentialSpecs.count)
        }
        let spec = Self.potentialSpecs[statIndex]
        potentialPoints -= amount
        allocatedPotential[statIndex] += amount
        saveState()
        let gain = amount * spec.stepPerPoint
        return (true, "Đã tăng +\(gain) \(spec.name)!")
    }

    @discardableResult
    func useItem(entry: BagItemEntry) -> String {
        guard let item = catalogById[entry.itemId],
              let idx = bagEntries.firstIndex(where: { $0.id == entry.id }) else { return "" }
        if !meetsLevelRequirement(for: item) {
            return "Cần đạt cấp \(item.requiredLevel) để dùng \(item.name)."
        }

        if item.id == 477 {
            guard bagCapacity < 200 else {
                return "Hành trang đã đạt tối đa 200 ô!"
            }
            bagCapacity = min(200, bagCapacity + 5)
            if bagEntries[idx].quantity > 1 {
                bagEntries[idx].quantity -= 1
            } else {
                bagEntries.remove(at: idx)
            }
            saveState()
            return "Đã mở thêm 5 ô hành trang (\(bagCapacity) ô)!"
        }

        // Thuốc tẩy điểm (id 256): hoàn lại toàn bộ điểm tiềm năng đã cộng về quỹ điểm
        if item.id == 256 {
            let refunded = totalSpentPotential
            guard refunded > 0 else {
                return "Chưa có điểm tiềm năng nào đã cộng để tẩy."
            }
            potentialPoints += refunded
            allocatedPotential = Array(repeating: 0, count: Self.potentialSpecs.count)
            if bagEntries[idx].quantity > 1 {
                bagEntries[idx].quantity -= 1
            } else {
                bagEntries.remove(at: idx)
            }
            saveState()
            return "Đã tẩy điểm tiềm năng (hoàn lại \(refunded) điểm)!"
        }

        // x2 kinh nghiệm (id 257): kích hoạt hoặc cộng dồn +24 giờ x2 EXP (cộng dồn x5 thành x7)
        if item.id == 257 {
            let now = Date().timeIntervalSince1970
            expBoostUntilTimestamp = max(now, expBoostUntilTimestamp) + 86_400.0
            if bagEntries[idx].quantity > 1 {
                bagEntries[idx].quantity -= 1
            } else {
                bagEntries.remove(at: idx)
            }
            saveState()
            let rem = remainingExpBoostText(at: now) ?? "x2 · 24h00p"
            return "Đã kích hoạt x2 kinh nghiệm (\(rem))!"
        }

        // x5 kinh nghiệm (id 434): kích hoạt hoặc cộng dồn +24 giờ x5 EXP (dùng cùng x2 thành x7!)
        if item.id == 434 {
            let now = Date().timeIntervalSince1970
            exp5BoostUntilTimestamp = max(now, exp5BoostUntilTimestamp) + 86_400.0
            if bagEntries[idx].quantity > 1 {
                bagEntries[idx].quantity -= 1
            } else {
                bagEntries.remove(at: idx)
            }
            saveState()
            let rem = remainingExpBoostText(at: now) ?? "x5 · 24h00p"
            return "Đã kích hoạt x5 kinh nghiệm (\(rem))!"
        }

        // Thẻ AFK (id 567): cộng 8 giờ quỹ AFK và nhận EXP treo máy ngay (nhân hệ số x2/x5/x7)
        if item.id == 567 {
            afkHoursBank += 8
            if bagEntries[idx].quantity > 1 {
                bagEntries[idx].quantity -= 1
            } else {
                bagEntries.remove(at: idx)
            }
            let mult = effectiveExpMultiplier()
            let baseGain = 150_000
            let lvRes = addExp(baseGain)
            saveState()
            let lvNote = lvRes.leveledUp ? " · Lên cấp: \(currentRankName)!" : ""
            return "Đã dùng Thẻ AFK (+8h · quỹ \(afkHoursBank)h · +\(Self.formatCurrency(baseGain * mult)) EXP x\(mult))\(lvNote)!"
        }

        // Rương rỗng (id 577): gói 1 viên Ngọc cấp X (344..348) + 1 Rương rỗng -> 1 Rương Ngọc X (495)
        if item.id == 577 {
            guard let gemIdx = bagEntries.firstIndex(where: { (344...348).contains($0.itemId) && $0.quantity >= 1 }),
                  let gemDef = catalogById[bagEntries[gemIdx].itemId] else {
                return "Cần ít nhất 1 viên Ngọc cấp X trong hành trang để đóng gói Rương Ngọc X."
            }
            let gemEntryId = bagEntries[gemIdx].id
            _ = consumeBagEntry(id: entry.id, amount: 1)
            _ = consumeBagEntry(id: gemEntryId, amount: 1)
            _ = addStackableToBag(itemId: 495, quantity: 1)
            saveState()
            return "Đã đóng gói \(gemDef.name) + Rương rỗng thành 1 Rương Ngọc X!"
        }

        // Rương rỗng vô cực (id 710): đổi 1 Đá vô cực (627..632) sang ngẫu nhiên 1 trong 5 loại còn lại
        if item.id == 710 {
            guard let stoneIdx = bagEntries.firstIndex(where: { (627...632).contains($0.itemId) && $0.quantity >= 1 }),
                  let oldStoneDef = catalogById[bagEntries[stoneIdx].itemId] else {
                return "Cần ít nhất 1 viên Đá vô cực trong hành trang để đổi bằng Rương rỗng vô cực."
            }
            let oldStoneId = bagEntries[stoneIdx].itemId
            let stoneEntryId = bagEntries[stoneIdx].id
            let others = (627...632).filter { $0 != oldStoneId && catalogById[$0] != nil }
            guard let newStoneId = others.randomElement(), let newStoneDef = catalogById[newStoneId] else {
                return "Không tìm thấy Đá vô cực hợp lệ để đổi."
            }
            _ = consumeBagEntry(id: entry.id, amount: 1)
            _ = consumeBagEntry(id: stoneEntryId, amount: 1)
            _ = addStackableToBag(itemId: newStoneId, quantity: 1)
            saveState()
            return "Đã đổi \(oldStoneDef.name) thành \(newStoneDef.name)!"
        }

        if item.id == 503 {
            for slot in 1...4 {
                if equippedByType[slot] != nil {
                    let m = equippedMetaByType[slot] ?? .empty
                    if m.techGenCount < 2 {
                        return implantTechGene(target: .equipped(slot: slot)).message
                    }
                }
            }
            return "Tất cả Quần, Áo, Nón, Balo đang mặc đều đã đủ 2/2 Gen công nghệ (hoặc vào Cổng Khu công nghệ -> Cấy Gen để chọn món trong túi)."
        }

        if item.id == 581 {
            let sets: [(String, [Int])] = [
                ("DELTA Công Nghệ", [506, 507, 508, 509]),
                ("SWAT Công Nghệ",  [510, 511, 512, 513]),
                ("SAS Công Nghệ",   [514, 515, 516, 517]),
                ("SEAL Công Nghệ",  [518, 519, 520, 521]),
                ("CYBER Công Nghệ", [522, 523, 524, 525])
            ]
            let chosen = sets.randomElement()!
            let willFree = (bagEntries[idx].quantity == 1) ? 1 : 0
            guard bagEntries.count - willFree + chosen.1.count <= bagCapacity else {
                return "Hành trang cần ít nhất \(chosen.1.count) ô trống để mở \(item.name)."
            }
            if bagEntries[idx].quantity > 1 {
                bagEntries[idx].quantity -= 1
            } else {
                bagEntries.remove(at: idx)
            }
            for eqId in chosen.1 {
                bagEntries.insert(
                    BagItemEntry(itemId: eqId, quantity: 1, holes: 0, socketedGemIds: [], techLevel: 0, enhanceRank: "", techGenCount: 0),
                    at: 0
                )
            }
            saveState()
            return "Mở thành công! Nhận bộ \(chosen.0) nguyên bản (\(chosen.1.count) món · +0 · 0 lỗ)!"
        }

        if item.id == 582 {
            let piecePool = Array(506...525).filter { catalogById[$0] != nil }
            if let pickedId = piecePool.randomElement(), let pDef = catalogById[pickedId] {
                let willFree = (bagEntries[idx].quantity == 1) ? 1 : 0
                guard bagEntries.count - willFree + 1 <= bagCapacity else {
                    return "Hành trang cần ít nhất 1 ô trống để mở \(item.name)."
                }
                if bagEntries[idx].quantity > 1 {
                    bagEntries[idx].quantity -= 1
                } else {
                    bagEntries.remove(at: idx)
                }
                bagEntries.insert(
                    BagItemEntry(itemId: pickedId, quantity: 1, holes: 0, socketedGemIds: [], techLevel: 0, enhanceRank: "", techGenCount: 0),
                    at: 0
                )
                saveState()
                return "Mở thành công! Nhận \(pDef.name) nguyên bản (+0 · 0 lỗ)!"
            }
        }

        // Đúc Súng Kim Cương bậc 6 từ Công thức 707 (đang mặc súng bậc 5 Printstream / Thánh chiến + 3 Kim cương thô + 1.500.000 xu, tỉ lệ 25%)
        if item.id == 707 {
            let diamondMap: [Int: Int] = [
                114: 115, 694: 115, // AT -> Javelin Kim cương
                124: 125, 695: 125, // K98 -> Dragunov Kim cương
                134: 135, 699: 135, // MG42 -> M61 Kim cương
                144: 145, 697: 145, // Chuối -> Súng chuối kim cương
                154: 155, 696: 155, // Hoa cải -> GP-30 Kim cương
                164: 165, 698: 165, // Súng cối -> Súng cối Kim cương
                174: 175, 700: 175, // Gà -> Gà kim cương
                184: 185, 702: 185, // Rìu -> Rìu kim cương
                194: 195, 701: 195, // Boomerang -> Boomerang kim cương
                204: 205, 703: 205  // Lazer -> Lazer Kim cương
            ]
            guard let eqGunId = equippedByType[5],
                  let targetDiamondId = diamondMap[eqGunId],
                  let eqGunDef = catalogById[eqGunId],
                  let diamondDef = catalogById[targetDiamondId] else {
                return "Hãy trang bị 1 khẩu súng cấp 5 (Printstream hoặc Thánh chiến) trước khi dùng Công thức đúc súng Kim cương."
            }
            let forgeXuCost = 1_500_000
            let forgeDiamondNeed = 3
            let forgeRate = 25
            guard xu >= forgeXuCost else {
                return "Thiếu xu (cần \(Self.formatCurrency(forgeXuCost)) xu để đúc \(diamondDef.name))."
            }
            guard quantityOfItemInBag(709) >= forgeDiamondNeed else {
                return "Thiếu \(forgeDiamondNeed) Kim cương thô (mua ở Chợ đen NPC Gián điệp)."
            }
            xu -= forgeXuCost
            if bagEntries[idx].quantity > 1 {
                bagEntries[idx].quantity -= 1
            } else {
                bagEntries.remove(at: idx)
            }
            _ = consumeItemById(709, amount: forgeDiamondNeed)
            let roll = Int.random(in: 1...100)
            if roll <= forgeRate {
                equippedByType[5] = targetDiamondId
                applyOverridesToLoadout()
                saveState()
                return "Đúc thành công (\(forgeRate)%)! \(eqGunDef.name) thăng hoa thành \(diamondDef.name) (giữ nguyên +cấp, lỗ, ngọc)!"
            } else {
                saveState()
                return "Đúc thất bại (tỉ lệ \(forgeRate)%) — mất Công thức, \(forgeDiamondNeed) Kim cương thô & \(Self.formatCurrency(forgeXuCost)) xu. Súng \(eqGunDef.name) được giữ nguyên!"
            }
        }

        // Mở các rương Chợ Đen & Sự kiện chuẩn server (478, 479, 492, 495, 569, 570, 625, 645)
        let cratePools: [Int: [Int]] = [
            478: [452, 453, 454, 455, 456],                                      // Rương tóc Xicor Gamma
            479: [457, 458, 459, 460],                                           // Rương tóc Doppler
            492: [114, 124, 134, 144, 154, 164, 174, 184, 194, 204],             // Rương súng Printstream
            495: [344, 345, 346, 347, 348],                                      // Rương Ngọc X
            569: Array(309...328),                                               // Rương ngọc III..VI
            570: Array(527...546),                                               // Rương đá thiên hà I..V (2 viên)
            625: [563, 564, 565, 566],                                           // Rương đá thiên hà X (1 viên cấp X)
            645: [635, 636, 637, 638, 639, 640, 641, 642, 643, 644]              // Rương súng Noel
        ]
        if let rawPool = cratePools[item.id] {
            let validPool = rawPool.filter { catalogById[$0] != nil }
            var weightedIds: [Int] = []
            for rid in validPool {
                let w: Int
                if item.id == 569 {
                    if (309...313).contains(rid) { w = 14 }
                    else if (314...318).contains(rid) { w = 7 }
                    else if (319...323).contains(rid) { w = 3 }
                    else { w = 1 }
                } else if item.id == 570 {
                    let gLv = ((rid - 527) / 4) + 1
                    w = max(1, 7 - gLv)
                } else if item.id == 478 {
                    w = (rid == 456) ? 1 : 9
                } else {
                    w = 1
                }
                for _ in 0..<w { weightedIds.append(rid) }
            }
            let rewardQty: Int = (item.id == 570) ? 2 : 1
            if let rewardId = weightedIds.randomElement(), let rDef = catalogById[rewardId] {
                let willFreeSlot = (bagEntries[idx].quantity == 1)
                let canStackReward = rDef.stackable && bagEntries.contains(where: { $0.itemId == rewardId })
                if !willFreeSlot && !canStackReward && bagEntries.count >= bagCapacity {
                    return "Hành trang cần ít nhất 1 ô trống để mở \(item.name)."
                }
                if bagEntries[idx].quantity > 1 {
                    bagEntries[idx].quantity -= 1
                } else {
                    bagEntries.remove(at: idx)
                }
                if rDef.stackable {
                    _ = addStackableToBag(itemId: rewardId, quantity: rewardQty)
                } else {
                    bagEntries.insert(BagItemEntry(itemId: rewardId, quantity: 1), at: 0)
                }
                saveState()
                let qtySuffix = rewardQty > 1 ? " x\(rewardQty)" : ""
                return "Mở \(item.name) thành công! Nhận: \(rDef.name)\(qtySuffix)!"
            }
        }

        return "\(item.name) dùng trong trận đấu hoặc nâng cấp."
    }

    @discardableResult
    func renamePlayer(to newName: String, usingEntryId entryId: UUID) -> (ok: Bool, message: String) {
        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 1 && trimmed.count <= 20 else {
            return (false, "Tên nhân vật phải từ 1 đến 20 ký tự.")
        }
        guard consumeBagEntry(id: entryId, amount: 1) else {
            return (false, "Không tìm thấy Thẻ đổi tên trong hành trang.")
        }
        customPlayerName = trimmed
        saveState()
        return (true, "Đã đổi tên nhân vật thành \(trimmed)!")
    }

    @discardableResult
    func setExclusiveAnnouncement(_ text: String) -> (ok: Bool, message: String) {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        exclusiveAnnouncement = String(trimmed.prefix(64))
        saveState()
        if exclusiveAnnouncement.isEmpty {
            return (true, "Đã xóa câu thoại thông báo độc quyền (thẻ không mất).")
        }
        return (true, "Đã cập nhật Thông báo độc quyền: \(exclusiveAnnouncement) (thẻ không mất)!")
    }

    @discardableResult
    func expandBagDirectWithGem() -> String {
        guard bagCapacity < 200 else {
            return "Hành trang đã đạt tối đa 200 ô!"
        }
        // Ưu tiên dùng Túi hành trang có sẵn, nếu không có thì mua nhanh 20 ngọc
        if let bagEntry = bagEntries.first(where: { $0.itemId == 477 }) {
            return useItem(entry: bagEntry)
        }
        let cost = 20
        guard ngoc >= cost else {
            return "Cần 1 Túi hành trang hoặc 20 ngọc để mở thêm 5 ô."
        }
        ngoc -= cost
        bagCapacity = min(200, bagCapacity + 5)
        saveState()
        return "Đã mở thêm 5 ô hành trang (-20 ngọc, tổng \(bagCapacity) ô)!"
    }

    @discardableResult
    func sell(entry: BagItemEntry) -> String {
        guard let item = catalogById[entry.itemId],
              let idx = bagEntries.firstIndex(where: { $0.id == entry.id }) else { return "" }

        if isEntryInBalo(entry.id) {
            return "Vật phẩm đã cất vào balô, bỏ ra khỏi balô rồi mới bán được."
        }
        if item.isInfinityStone {
            return "\(item.name) không thể bán hoặc giao dịch."
        }
        if !bagEntries[idx].socketedGemIds.isEmpty {
            return "Cần tháo ngọc ở NPC Tiến sĩ trước khi bán \(item.name)."
        }
        if bagEntries[idx].techLevel > 0 {
            return "\(item.name) đang ở cấp +\(bagEntries[idx].techLevel). Hãy chuyển hóa cấp công nghệ trước khi bán."
        }

        let bundle = max(1, item.shopBundleQuantity)
        let refundAmount: Int
        let refundInGem: Bool
        if item.isGem {
            let perUnitGem = item.price / (2 * bundle)
            if perUnitGem >= 1 {
                refundAmount = perUnitGem
                refundInGem = true
            } else {
                // Vật phẩm gói 1-2 ngọc (mua 1 được 1/2/3/5): quy đổi trả Xu hợp lý để không thể trục lợi ngọc
                refundAmount = max(50, (item.price * 300) / bundle)
                refundInGem = false
            }
        } else {
            refundAmount = max(1, (item.price * 4 / 10) / bundle)
            refundInGem = false
        }

        if refundInGem {
            ngoc += refundAmount
        } else {
            xu += refundAmount
        }

        if bagEntries[idx].quantity > 1 {
            bagEntries[idx].quantity -= 1
        } else {
            bagEntries.remove(at: idx)
        }
        saveState()
        let unit = refundInGem ? "ngọc" : "xu"
        return "Đã bán \(item.name) (+\(Self.formatCurrency(refundAmount)) \(unit))."
    }

    static let maxTrashEntries: Int = 20
    static let trashRetentionSec: TimeInterval = 86_400.0
    static let trashRestoreGemCost: Int = 5

    func pruneExpiredTrash(now: TimeInterval = Date().timeIntervalSince1970) {
        let cutoff = now - Self.trashRetentionSec
        let before = trashEntries.count
        trashEntries.removeAll(where: { $0.deletedAt < cutoff })
        if trashEntries.count > Self.maxTrashEntries {
            trashEntries = Array(trashEntries.prefix(Self.maxTrashEntries))
        }
        if trashEntries.count != before {
            saveState()
        }
    }

    @discardableResult
    func destroy(entry: BagItemEntry) -> String {
        let res = destroyBatch([(entryId: entry.id, quantity: entry.quantity)])
        return res.message
    }

    @discardableResult
    func destroyBatch(_ selections: [(entryId: UUID, quantity: Int)]) -> (ok: Bool, message: String) {
        guard !selections.isEmpty else {
            return (false, "Chưa có vật phẩm nào trong ô phá hủy.")
        }
        pruneExpiredTrash()
        let now = Date().timeIntervalSince1970

        for sel in selections {
            guard let idx = bagEntries.firstIndex(where: { $0.id == sel.entryId }),
                  let item = catalogById[bagEntries[idx].itemId] else { continue }
            if isEntryInBalo(sel.entryId) {
                return (false, "Vật phẩm đã cất vào balô, bỏ ra khỏi balô rồi mới phá hủy được.")
            }
            if !bagEntries[idx].socketedGemIds.isEmpty {
                return (false, "Cần tháo hết ngọc ở NPC Tiến sĩ trước khi phá hủy \(item.name).")
            }
            if bagEntries[idx].techLevel > 0 {
                return (false, "\(item.name) đang ở cấp +\(bagEntries[idx].techLevel). Hãy chuyển hóa cấp công nghệ trước khi phá hủy.")
            }
        }

        var destroyedCount = 0
        for sel in selections {
            guard let idx = bagEntries.firstIndex(where: { $0.id == sel.entryId }) else { continue }
            let cur = bagEntries[idx]
            let take = max(1, min(sel.quantity, cur.quantity))
            trashEntries.insert(
                TrashItemEntry(
                    itemId: cur.itemId,
                    quantity: take,
                    holes: cur.holes,
                    socketedGemIds: cur.socketedGemIds,
                    techLevel: cur.techLevel,
                    enhanceRank: cur.enhanceRank,
                    techGenCount: cur.techGenCount,
                    deletedAt: now
                ),
                at: 0
            )
            if cur.quantity > take {
                bagEntries[idx].quantity -= take
            } else {
                bagEntries.remove(at: idx)
            }
            destroyedCount += 1
        }

        if trashEntries.count > Self.maxTrashEntries {
            trashEntries = Array(trashEntries.prefix(Self.maxTrashEntries))
        }
        saveState()
        return (true, "Đã phá hủy \(destroyedCount) loại vật phẩm.")
    }

    @discardableResult
    func restoreFromTrash(trashId: UUID) -> (ok: Bool, message: String) {
        let now = Date().timeIntervalSince1970
        guard let tIdx = trashEntries.firstIndex(where: { $0.id == trashId }),
              let item = catalogById[trashEntries[tIdx].itemId] else {
            return (false, "Vật phẩm không còn trong thùng rác.")
        }
        let entry = trashEntries[tIdx]
        if now - entry.deletedAt >= Self.trashRetentionSec {
            trashEntries.remove(at: tIdx)
            saveState()
            return (false, "\(item.name) đã quá 24 giờ, không nhận lại được.")
        }
        let cost = Self.trashRestoreGemCost
        guard ngoc >= cost else {
            return (false, "Không đủ \(cost) ngọc để nhận lại \(item.name).")
        }
        let canStack = item.stackable && entry.holes == 0 && entry.socketedGemIds.isEmpty
        if canStack, let bIdx = bagEntries.firstIndex(where: { $0.itemId == entry.itemId && $0.holes == 0 && $0.socketedGemIds.isEmpty }) {
            ngoc -= cost
            bagEntries[bIdx].quantity += entry.quantity
            trashEntries.remove(at: tIdx)
            saveState()
            return (true, "Đã nhận lại \(item.name) x\(entry.quantity)!")
        }
        guard bagEntries.count < bagCapacity else {
            return (false, "Hành trang đã đầy (\(bagEntries.count)/\(bagCapacity) ô).")
        }
        ngoc -= cost
        bagEntries.insert(
            BagItemEntry(itemId: entry.itemId, quantity: entry.quantity, holes: entry.holes, socketedGemIds: entry.socketedGemIds, techLevel: entry.techLevel, enhanceRank: entry.enhanceRank, techGenCount: entry.techGenCount),
            at: 0
        )
        trashEntries.remove(at: tIdx)
        saveState()
        return (true, "Đã nhận lại \(item.name)!")
    }

    // MARK: - Tổng Hợp Chỉ Số Nhân Vật (Chuẩn $hsr::$cgo: Gốc + Trang bị + Ngọc + Đá thiên hà)

    func computedCombatSummary() -> CharacterCombatSummary {
        // Thứ tự hiển thị $hsr::$cgo: 0=Sinh lực, 1=Tấn công, 2=Phòng thủ, 3=May mắn, 4=Đồng đội, 5=Tốc độ
        // Lưu ý potentialSpecs order: 0=Sinh lực, 1=Phòng thủ, 2=Tấn công, 3=May mắn, 4=Đồng đội, 5=Tốc độ
        var flatBonus = [0, 0, 0, 0, 0, 0] // indexed by potentialSpecs (0=HP,1=Def,2=Atk,3=Luck,4=Team,5=Speed)
        var pctBonus = [0, 0, 0, 0, 0, 0]
        var weaponReload = 280
        var weaponBullets = 1
        var reloadReducePct = 0
        var moveRangePct = 0
        var piercePct = 0
        var lifestealPct = 0
        var regenPct = 0
        var gauntletEquipped = false
        var gauntletStoneCount = 0
        var gauntletBitmask = 0
        let usingNormalGun: Bool = {
            guard let gId = equippedByType[5], let gDef = catalogById[gId] else { return true }
            return !gDef.isFullBodySkin
        }()

        for slot in 0...6 {
            guard let itemId = equippedByType[slot], let def = catalogById[itemId] else { continue }
            let meta = equippedMetaByType[slot] ?? .empty
            let fb = def.flatStatBonuses()
            let techMult = 1.0 + Double(meta.techLevel * 5 + meta.enhanceBonusPct) / 100.0
            flatBonus[0] += Int((Double(fb.hp) * techMult).rounded())
            flatBonus[1] += Int((Double(fb.def) * techMult).rounded())
            flatBonus[2] += Int((Double(fb.atk) * techMult).rounded())
            flatBonus[3] += Int((Double(fb.luck) * techMult).rounded())
            flatBonus[4] += Int((Double(fb.team) * techMult).rounded())
            flatBonus[5] += Int((Double(fb.speed) * techMult).rounded())
            if meta.techGenCount > 0 {
                for k in 0..<6 { pctBonus[k] += meta.techGenCount }
            }
            // Đọc toàn bộ dòng % (optId 6..11, 18) trực tiếp từ statOptions (đồng bộ 100% Tóc cơ bản, Tóc Xicor/Broly +5%/+7%, Skin +5%...)
            for opt in def.statOptions {
                switch opt.optId {
                case 6: pctBonus[0] += opt.value  // HP +%
                case 7: pctBonus[2] += opt.value  // Tấn công +%
                case 8: pctBonus[1] += opt.value  // Phòng thủ (Giáp) +%
                case 9: pctBonus[3] += opt.value  // May mắn +%
                case 10: pctBonus[4] += opt.value // Đồng đội +%
                case 11: pctBonus[5] += opt.value // Tốc độ +%
                case 18:
                    for k in 0..<6 { pctBonus[k] += opt.value }
                case 26:
                    moveRangePct += opt.value
                case 49:
                    if usingNormalGun { pctBonus[0] += opt.value }
                case 50:
                    if usingNormalGun { pctBonus[2] += opt.value }
                default: break
                }
            }
            if slot == 5 {
                if fb.reload > 0 { weaponReload = fb.reload }
                weaponBullets = def.weaponBulletCount
            }
            if def.isInfinityGauntlet {
                gauntletEquipped = true
                gauntletStoneCount = meta.distinctInfinityStoneCount
                gauntletBitmask = meta.infinityStoneBitmask
            }
            for gid in meta.gemIds {
                guard let gdef = catalogById[gid] else { continue }
                if let rb = gdef.regularGemBonus() {
                    pctBonus[rb.statIndex] += rb.pct
                } else if let sb = gdef.starStoneBonus() {
                    pctBonus[sb.statIndex] += sb.pct
                } else if let ib = gdef.infinityStoneBonus() {
                    if ib.isAllStats {
                        for k in 0..<6 { pctBonus[k] += ib.pct }
                    } else if let sIdx = ib.statIndex {
                        pctBonus[sIdx] += ib.pct
                    }
                } else if gdef.isGalaxyStone {
                    let p = gdef.galaxyStonePct
                    if gdef.name.contains("Lưu Tinh") { reloadReducePct += p }
                    else if gdef.name.contains("Phá Quân") { piercePct += p }
                    else if gdef.name.contains("Huyết Nguyệt") { lifestealPct += p }
                    else if gdef.name.contains("Phượng Hoàng") { regenPct += p }
                }
            }
        }

        // Bảng hiển thị 6 dòng theo đúng thứ tự Thông tin cá nhân: HP, Tấn công, Phòng thủ, May mắn, Đồng đội, Tốc độ
        let displayOrder = [0, 2, 1, 3, 4, 5]
        var rows: [CharacterStatRow] = []
        var totalsByPotentialIdx = [0, 0, 0, 0, 0, 0]

        for pIdx in displayOrder {
            let spec = Self.potentialSpecs[pIdx]
            let baseVal = potentialStatValue(at: pIdx)
            let bFlat = flatBonus[pIdx]
            let bPct = pctBonus[pIdx]
            let rawSum = baseVal + bFlat
            let totalVal = Int((Double(rawSum) * (1.0 + Double(bPct) / 100.0)).rounded())
            totalsByPotentialIdx[pIdx] = totalVal
            rows.append(
                CharacterStatRow(
                    id: pIdx,
                    name: spec.name,
                    iconFilename: spec.iconFilename,
                    baseValue: baseVal,
                    bonusFlat: bFlat,
                    bonusPct: bPct,
                    totalValue: totalVal
                )
            )
        }

        let totalHP = totalsByPotentialIdx[0]
        let totalDef = totalsByPotentialIdx[1]
        let totalAtk = totalsByPotentialIdx[2]
        let totalLuck = totalsByPotentialIdx[3]
        let totalTeam = totalsByPotentialIdx[4]
        let totalSpeed = totalsByPotentialIdx[5]

        // Công thức chuẩn 100% $TwH::$zZM & $hsr::$cgo:
        // - Giảm sát thương: 1.000 Phòng thủ tổng = 50% tối đa (0.05% / điểm); thừa gốc = rawDef - ceil(100000 / (100 + defPct))
        // - Tỉ lệ may mắn: 832 May mắn tổng = 75% tối đa (75 / 831.8 % / điểm); thừa gốc = rawLuck - ceil(83180 / (100 + luckPct))
        let defReductionPct = min(50.0, Double(totalDef) * 0.05)
        let rawDef = potentialStatValue(at: 1) + flatBonus[1]
        let defPctMult = 100 + pctBonus[1]
        let defNeedBase = (100_000 + defPctMult - 1) / max(1, defPctMult)
        let defOverflow = (defReductionPct >= 50.0) ? max(0, rawDef - defNeedBase) : 0

        let luckPct = min(75.0, Double(totalLuck) * 75.0 / 831.8)
        let rawLuck = potentialStatValue(at: 3) + flatBonus[3]
        let luckPctMult = 100 + pctBonus[3]
        let luckNeedBase = (83_180 + luckPctMult - 1) / max(1, luckPctMult)
        let luckOverflow = (luckPct >= 75.0) ? max(0, rawLuck - luckNeedBase) : 0

        // Chỉ số Tốc độ giúp rút ngắn thời gian nạp đạn (0.25%/điểm, trần -40%) trước khi áp dụng Đá Lưu Tinh
        let speedReloadReduce = min(0.40, Double(totalSpeed) * 0.0025)
        let afterSpeedReload = Double(weaponReload) * (1.0 - speedReloadReduce)
        let finalReload = max(100, Int((afterSpeedReload * (1.0 - Double(reloadReducePct) / 100.0)).rounded()))
        let baseMovePx = 45 + totalSpeed
        let movePx = max(35, Int((Double(baseMovePx) * (1.0 + Double(moveRangePct) / 100.0)).rounded()))
        let psBase: Int = (totalHP / 30) + (totalAtk / 3) + (totalDef * 2)
        let psExtra: Int = totalLuck + totalTeam + (totalSpeed * 2) + (gauntletStoneCount * 40)
        let powerScore: Int = max(1, psBase + psExtra)
        let expBonusPct = (effectiveExpMultiplier() - 1) * 100
        let kdaStr: String = {
            if totalKills == 0 && totalDeaths == 0 { return "0" }
            if totalDeaths == 0 { return "\(totalKills).0" }
            return String(format: "%.1f", Double(totalKills) / Double(totalDeaths))
        }()

        return CharacterCombatSummary(
            rankName: currentRankName,
            rankIconId: currentRankIconId,
            rows: rows,
            maxHP: totalHP,
            damage: totalAtk,
            defReductionPct: defReductionPct,
            defOverflow: defOverflow,
            luckPct: luckPct,
            luckOverflow: luckOverflow,
            reloadTime: finalReload,
            bullets: weaponBullets,
            movePx: movePx,
            reloadReducePct: reloadReducePct,
            piercePct: piercePct,
            lifestealPct: lifestealPct,
            regenPct: regenPct,
            gauntletEquipped: gauntletEquipped,
            gauntletStoneCount: gauntletStoneCount,
            gauntletBitmask: gauntletBitmask,
            teamStat: totalTeam,
            powerScore: powerScore,
            expBonusPct: expBonusPct,
            expPercent: currentExpPercent,
            totalMatches: totalMatches,
            totalWins: totalWins,
            kdaText: kdaStr
        )
    }

    // MARK: - NPC Tiến Sĩ (Đục lỗ · Đính ngọc · Nhập ngọc · Tháo ngọc / Hủy lỗ)

    func itemDef(for target: EquipmentRef) -> ShopItemDef? {
        switch target {
        case .equipped(let slot):
            guard let id = equippedByType[slot] else { return nil }
            return catalogById[id]
        case .bag(let entryId):
            guard let entry = bagEntries.first(where: { $0.id == entryId }) else { return nil }
            return catalogById[entry.itemId]
        }
    }

    func socketMeta(for target: EquipmentRef) -> ItemSocketMeta {
        switch target {
        case .equipped(let slot):
            return equippedMetaByType[slot] ?? .empty
        case .bag(let entryId):
            guard let entry = bagEntries.first(where: { $0.id == entryId }) else { return .empty }
            return entry.socketMeta
        }
    }

    private func setSocketMeta(_ meta: ItemSocketMeta, for target: EquipmentRef) {
        switch target {
        case .equipped(let slot):
            equippedMetaByType[slot] = meta
        case .bag(let entryId):
            if let idx = bagEntries.firstIndex(where: { $0.id == entryId }) {
                bagEntries[idx].holes = meta.holes
                bagEntries[idx].socketedGemIds = meta.gemIds
                bagEntries[idx].techLevel = meta.techLevel
                bagEntries[idx].enhanceRank = meta.enhanceRank
                bagEntries[idx].techGenCount = meta.techGenCount
            }
        }
    }

    private func consumeBagEntry(id: UUID, amount: Int = 1) -> Bool {
        guard let idx = bagEntries.firstIndex(where: { $0.id == id }),
              bagEntries[idx].quantity >= amount else { return false }
        if bagEntries[idx].quantity > amount {
            bagEntries[idx].quantity -= amount
        } else {
            bagEntries.remove(at: idx)
        }
        return true
    }

    private func addStackableToBag(itemId: Int, quantity: Int) -> Bool {
        if let idx = bagEntries.firstIndex(where: { $0.itemId == itemId }) {
            bagEntries[idx].quantity += quantity
            return true
        }
        guard bagEntries.count < bagCapacity else { return false }
        bagEntries.append(BagItemEntry(itemId: itemId, quantity: quantity))
        return true
    }

    static let gauntletCraftXuCost: Int = 500_000
    static let gauntletCraftGemCost: Int = 300
    static let gauntletCraftHammerCount: Int = 3
    static let gauntletCraftBaseRate: Double = 20.0
    static let gauntletFailGemLoss: Int = 150

    static func formatRatePct(_ pct: Double) -> String {
        let rounded = (pct * 10.0).rounded() / 10.0
        if abs(rounded - rounded.rounded()) < 0.05 {
            return "\(Int(rounded.rounded()))%"
        }
        return String(format: "%.1f%%", rounded)
    }

    func quantityOfItemInBag(_ itemId: Int) -> Int {
        bagEntries.filter { $0.itemId == itemId }.reduce(0) { $0 + $1.quantity }
    }

    private func consumeItemById(_ itemId: Int, amount: Int) -> Bool {
        guard quantityOfItemInBag(itemId) >= amount else { return false }
        var remaining = amount
        for idx in bagEntries.indices.reversed() {
            guard bagEntries[idx].itemId == itemId, remaining > 0 else { continue }
            let take = min(bagEntries[idx].quantity, remaining)
            bagEntries[idx].quantity -= take
            remaining -= take
            if bagEntries[idx].quantity <= 0 {
                bagEntries.remove(at: idx)
            }
        }
        return remaining == 0
    }

    func punchHoleRate(currentHoles: Int, isGauntlet: Bool = false) -> Int {
        if isGauntlet {
            switch currentHoles {
            case 0: return 55
            case 1: return 40
            case 2: return 28
            case 3: return 18
            case 4: return 12
            case 5: return 7
            default: return 0
            }
        }
        switch currentHoles {
        case 0: return 90
        case 1: return 65
        case 2: return 40
        case 3: return 30
        default: return 0
        }
    }

    func punchHoleXuCost(currentHoles: Int, isGauntlet: Bool) -> Int {
        guard isGauntlet else { return 0 }
        switch currentHoles {
        case 0: return 100_000
        case 1: return 200_000
        case 2: return 350_000
        case 3: return 550_000
        case 4: return 800_000
        case 5: return 1_200_000
        default: return 0
        }
    }

    func requiredHammerId(forCurrentHoles holes: Int, isGauntlet: Bool = false) -> Int {
        if isGauntlet { return 469 } // Găng vô cực cả 6 lỗ đều bắt buộc dùng Búa hợp kim (469)
        return holes >= 3 ? 469 : 349 // Đồ thường: Lỗ 1-3 Búa chuyên dụng (349), Lỗ 4 Búa hợp kim (469)
    }

    func punchHole(target: EquipmentRef, hammerEntryId: UUID) -> (ok: Bool, message: String) {
        guard let equipDef = itemDef(for: target), equipDef.isSocketableEquipment else {
            return (false, "Chọn trang bị, vũ khí hoặc Găng vô cực hợp lệ để đục lỗ.")
        }
        let isGauntlet = equipDef.isInfinityGauntlet
        let maxHoles = equipDef.maxSocketHoles
        var meta = socketMeta(for: target)
        guard meta.holes < maxHoles else {
            return (false, "\(equipDef.name) đã có tối đa \(maxHoles) lỗ.")
        }
        guard let hEntry = bagEntries.first(where: { $0.id == hammerEntryId }),
              let hammerDef = catalogById[hEntry.itemId], hammerDef.isHammer else {
            return (false, "Hãy bỏ búa vào ô thứ 2.")
        }
        let reqId = requiredHammerId(forCurrentHoles: meta.holes, isGauntlet: isGauntlet)
        if hammerDef.id != reqId {
            let needName: String
            if isGauntlet {
                needName = "Búa hợp kim (cho cả 6 lỗ Găng vô cực)"
            } else {
                needName = (reqId == 469) ? "Búa hợp kim (cho lỗ thứ 4)" : "Búa chuyên dụng (cho lỗ 1-3)"
            }
            return (false, "Lỗ thứ \(meta.holes + 1) cần \(needName).")
        }

        let xuCost = punchHoleXuCost(currentHoles: meta.holes, isGauntlet: isGauntlet)
        if xuCost > 0 && xu < xuCost {
            return (false, "Cần \(Self.formatCurrency(xuCost)) xu để đục lỗ \(meta.holes + 1)/6 Găng vô cực.")
        }

        let rate = punchHoleRate(currentHoles: meta.holes, isGauntlet: isGauntlet)
        if xuCost > 0 { xu -= xuCost }
        _ = consumeBagEntry(id: hammerEntryId, amount: 1) // Thất bại cũng mất búa + xu chuẩn gốc

        let roll = Int.random(in: 1...100)
        if roll <= rate {
            meta.holes += 1
            setSocketMeta(meta, for: target)
            saveState()
            return (true, "Đục lỗ thành công! \(equipDef.name) hiện có \(meta.holes)/\(maxHoles) lỗ.")
        } else {
            saveState()
            let xuNote = xuCost > 0 ? " + \(Self.formatCurrency(xuCost)) xu" : ""
            return (false, "Đục lỗ thất bại (tỉ lệ \(rate)%) — mất 1 \(hammerDef.name)\(xuNote).")
        }
    }

    func canSocket(gemItem: ShopItemDef, into target: EquipmentRef) -> (ok: Bool, reason: String) {
        guard let equipDef = itemDef(for: target), equipDef.isSocketableEquipment else {
            return (false, "Trang bị không hợp lệ.")
        }
        let meta = socketMeta(for: target)
        guard meta.emptyHoleCount > 0 else {
            return (false, "\(equipDef.name) chưa có lỗ trống (sang tab Đục lỗ trước).")
        }
        guard meetsLevelRequirement(for: gemItem) else {
            return (false, "Cần đạt cấp \(gemItem.requiredLevel) mới có thể khảm \(gemItem.name).")
        }

        // Nhánh riêng cho Găng vô cực (6 lỗ — mỗi lỗ 1 Đá vô cực khác loại)
        if equipDef.isInfinityGauntlet {
            guard gemItem.isInfinityStone else {
                return (false, "Găng vô cực chỉ khảm được 6 viên Đá vô cực (Không Gian, Tâm Trí, Thực Tại, Linh Hồn, Quyền Năng, Thời Gian).")
            }
            if meta.gemIds.contains(gemItem.id) {
                return (false, "Găng vô cực đã khảm \(gemItem.name) rồi (mỗi loại chỉ khảm 1 viên).")
            }
            let nextIdx = meta.gemIds.count + 1
            return (true, "Khảm \(gemItem.name) vào lỗ \(nextIdx)/\(meta.holes) · Thành công 100%.")
        }

        // Đồ thường (4 lỗ)
        let nextHoleIdx = meta.gemIds.count + 1
        if nextHoleIdx <= 3 {
            guard gemItem.isRegularGem else {
                return (false, "Lỗ 1-3 chỉ đính được ngọc thường (Hồng, Lam, Hoàng, Lục bảo, Thạch anh).")
            }
            return (true, "Đính vào lỗ \(nextHoleIdx)/\(meta.holes) · Thành công 100%.")
        } else {
            if gemItem.isStarStone {
                return (true, "Đính Đá sao vào lỗ 4/4 · Thành công 100%.")
            }
            guard gemItem.isGalaxyStone else {
                return (false, "Lỗ thứ 4 chỉ đính được Đá sao hoặc Đá thiên hà.")
            }
            let allowed = gemItem.galaxyStoneAllowedTypes()
            guard allowed.contains(equipDef.itype) else {
                return (false, "\(gemItem.name) không hợp lớp đồ của \(equipDef.name).")
            }
            return (true, "Đính vào lỗ 4/4 · Thành công 100%.")
        }
    }

    func socketGem(target: EquipmentRef, gemEntryId: UUID) -> (ok: Bool, message: String) {
        guard let gEntry = bagEntries.first(where: { $0.id == gemEntryId }),
              let gemDef = catalogById[gEntry.itemId] else {
            return (false, "Hãy chọn viên ngọc muốn đính.")
        }
        let check = canSocket(gemItem: gemDef, into: target)
        guard check.ok else { return (false, check.reason) }
        guard let equipDef = itemDef(for: target) else { return (false, "Trang bị không tồn tại.") }

        var meta = socketMeta(for: target)
        guard consumeBagEntry(id: gemEntryId, amount: 1) else {
            return (false, "Không đủ ngọc trong hành trang.")
        }
        meta.gemIds.append(gemDef.id)
        setSocketMeta(meta, for: target)
        saveState()
        if equipDef.isInfinityGauntlet {
            let cnt = meta.distinctInfinityStoneCount
            if cnt == 2 || cnt == 4 || cnt == 6 {
                return (true, "Đã khảm \(gemDef.name)! Mở khóa mốc thưởng \(cnt)/6 Đá vô cực!")
            }
        }
        return (true, "Đã đính \(gemDef.name) vào \(equipDef.name)!")
    }

    /// Bảng tỉ lệ & phí Xu nhập ngọc đồng bộ neo mốc chuẩn V->VI = 60.000 xu (5 viên -> 1 viên cấp trên):
    /// I->II 95% (2k) · II->III 85% (5k) · III->IV 70% (12k) · IV->V 50% (30k) · V->VI 35% (60k)
    /// VI->VII 26% (110k) · VII->VIII 20% (200k) · VIII->IX 15% (350k) · IX->X 11% (600k) · X->XI 8% (1.000k)
    /// Công thức Đá may mắn nhân theo tỉ lệ gốc: Tỉ lệ thực = Tỉ lệ gốc × (1 + %Đá / 100)
    func mergeGemInfo(gemItem: ShopItemDef, luckStoneItemId: Int?) -> (nextItem: ShopItemDef?, baseRate: Double, finalRate: Double, luckPct: Int, xuCost: Int) {
        let nextId: Int?
        let baseRate: Double
        let xuCost: Int
        if gemItem.isRegularGem && gemItem.tier < 11 {
            if gemItem.tier == 10 && (344...348).contains(gemItem.id) {
                nextId = 620 + (gemItem.id - 344) // Ngọc X -> Ngọc XI (Pha lê ánh sao 8 frame)
                baseRate = 8.0
                xuCost = 1_000_000
            } else {
                nextId = gemItem.id + 5
                switch gemItem.tier {
                case 1: baseRate = 95.0;  xuCost = 2_000
                case 2: baseRate = 85.0;  xuCost = 5_000
                case 3: baseRate = 70.0;  xuCost = 12_000
                case 4: baseRate = 50.0;  xuCost = 30_000
                case 5: baseRate = 35.0;  xuCost = 60_000
                case 6: baseRate = 26.0;  xuCost = 110_000
                case 7: baseRate = 20.0;  xuCost = 200_000
                case 8: baseRate = 15.0;  xuCost = 350_000
                default: baseRate = 11.0; xuCost = 600_000
                }
            }
        } else if (527...562).contains(gemItem.id) {
            let gLv = ((gemItem.id - 527) / 4) + 1
            nextId = gemItem.id + 4 // Đá thiên hà cấp I..IX -> cấp trên (tối đa X)
            switch gLv {
            case 1: baseRate = 90.0; xuCost = 15_000
            case 2: baseRate = 80.0; xuCost = 30_000
            case 3: baseRate = 65.0; xuCost = 60_000
            case 4: baseRate = 50.0; xuCost = 100_000
            case 5: baseRate = 35.0; xuCost = 150_000
            case 6: baseRate = 25.0; xuCost = 250_000
            case 7: baseRate = 18.0; xuCost = 400_000
            case 8: baseRate = 13.0; xuCost = 650_000
            default: baseRate = 9.0; xuCost = 1_000_000
            }
        } else {
            return (nil, 0.0, 0.0, 0, 0)
        }
        let nextDef = nextId.flatMap { catalogById[$0] }
        let luckBonus = luckStoneItemId.flatMap { catalogById[$0]?.luckStoneBonusPct } ?? 0
        let finalRate = min(100.0, baseRate * (1.0 + Double(luckBonus) / 100.0))
        return (nextDef, baseRate, finalRate, luckBonus, xuCost)
    }

    func mergeGems(gemEntryId: UUID, luckStoneEntryId: UUID?, insuranceEntryId: UUID?) -> (ok: Bool, message: String) {
        guard let gEntry = bagEntries.first(where: { $0.id == gemEntryId }),
              let gemDef = catalogById[gEntry.itemId] else {
            return (false, "Chọn ngọc hoặc Đá thiên hà muốn ghép (cần ít nhất 5 viên).")
        }
        guard gEntry.quantity >= 5 else {
            return (false, "Cần ít nhất 5 viên \(gemDef.name) để ghép (hiện có \(gEntry.quantity)).")
        }
        let luckId = luckStoneEntryId.flatMap { lid in bagEntries.first(where: { $0.id == lid })?.itemId }
        let info = mergeGemInfo(gemItem: gemDef, luckStoneItemId: luckId)
        guard let nextDef = info.nextItem else {
            return (false, "\(gemDef.name) đã đạt cấp tối đa, không ghép tiếp được.")
        }
        guard xu >= info.xuCost else {
            return (false, "Không đủ xu để nhập ngọc (cần \(Self.formatCurrency(info.xuCost)) xu/lượt).")
        }

        let hasResultStack = bagEntries.contains(where: { $0.itemId == nextDef.id })
        let willFreeSourceSlot = (gEntry.quantity == 5)
        if !hasResultStack && !willFreeSourceSlot && bagEntries.count >= bagCapacity {
            return (false, "Hành trang cần ít nhất 1 ô trống cho \(nextDef.name).")
        }

        xu -= info.xuCost
        if let lid = luckStoneEntryId {
            _ = consumeBagEntry(id: lid, amount: 1)
        }
        var hasInsurance = false
        if let iid = insuranceEntryId {
            hasInsurance = consumeBagEntry(id: iid, amount: 1)
        }

        let rateText = Self.formatRatePct(info.finalRate)
        let feeText = Self.formatCurrency(info.xuCost)
        let roll = Double.random(in: 0.0..<100.0)
        if roll < info.finalRate {
            _ = consumeBagEntry(id: gemEntryId, amount: 5)
            _ = addStackableToBag(itemId: nextDef.id, quantity: 1)
            saveState()
            return (true, "Ghép thành công! Nhận 1 \(nextDef.name) (tỉ lệ \(rateText) · phí \(feeText) xu).")
        } else {
            if hasInsurance {
                saveState()
                return (false, "Ghép thất bại (tỉ lệ \(rateText) · phí \(feeText) xu) — Bảo hiểm đã giữ lại ngọc!")
            } else {
                _ = consumeBagEntry(id: gemEntryId, amount: 1) // Chuẩn gốc $hsr::$KZL: thất bại mất 1 viên
                saveState()
                return (false, "Ghép thất bại (tỉ lệ \(rateText) · phí \(feeText) xu) — mất 1 viên \(gemDef.name).")
            }
        }
    }

    /// Ghép tối đa chuẩn gốc $lFm / $xNL.$iXk: chạy N/5 lượt liên tiếp; nếu gắn Đá may mắn / Bảo hiểm thì hết sẽ dừng ghép.
    func mergeGemsMax(gemEntryId: UUID, luckStoneEntryId: UUID?, insuranceEntryId: UUID?) -> (ok: Bool, message: String) {
        guard let initialEntry = bagEntries.first(where: { $0.id == gemEntryId }),
              let gemDef = catalogById[initialEntry.itemId] else {
            return (false, "Chọn ngọc hoặc Đá thiên hà muốn ghép (cần ít nhất 5 viên).")
        }
        guard initialEntry.quantity >= 5 else {
            return (false, "Cần ít nhất 5 viên \(gemDef.name) để ghép.")
        }
        let needLuck = (luckStoneEntryId != nil)
        let needIns = (insuranceEntryId != nil)
        let luckId = luckStoneEntryId.flatMap { lid in bagEntries.first(where: { $0.id == lid })?.itemId }
        let info = mergeGemInfo(gemItem: gemDef, luckStoneItemId: luckId)
        guard let nextDef = info.nextItem else {
            return (false, "\(gemDef.name) đã đạt cấp tối đa, không ghép tiếp được.")
        }
        guard xu >= info.xuCost else {
            return (false, "Không đủ xu để nhập ngọc (cần \(Self.formatCurrency(info.xuCost)) xu/lượt).")
        }
        let hasResultStack = bagEntries.contains(where: { $0.itemId == nextDef.id })
        let willFreeSourceSlot = (initialEntry.quantity == 5)
        if !hasResultStack && !willFreeSourceSlot && bagEntries.count >= bagCapacity {
            return (false, "Hành trang cần ít nhất 1 ô trống cho \(nextDef.name).")
        }

        var attempts = 0
        var successes = 0
        var totalFee = 0
        var lostGems = 0
        let maxCap = 200

        while attempts < maxCap {
            guard let curGem = bagEntries.first(where: { $0.id == gemEntryId }), curGem.quantity >= 5 else { break }
            guard xu >= info.xuCost else { break }
            if needLuck {
                guard let lid = luckStoneEntryId, bagEntries.contains(where: { $0.id == lid && $0.quantity >= 1 }) else { break }
            }
            if needIns {
                guard let iid = insuranceEntryId, bagEntries.contains(where: { $0.id == iid && $0.quantity >= 1 }) else { break }
            }

            xu -= info.xuCost
            totalFee += info.xuCost
            attempts += 1

            if let lid = luckStoneEntryId {
                _ = consumeBagEntry(id: lid, amount: 1)
            }
            var protectedTurn = false
            if let iid = insuranceEntryId {
                protectedTurn = consumeBagEntry(id: iid, amount: 1)
            }

            let roll = Double.random(in: 0.0..<100.0)
            if roll < info.finalRate {
                _ = consumeBagEntry(id: gemEntryId, amount: 5)
                _ = addStackableToBag(itemId: nextDef.id, quantity: 1)
                successes += 1
            } else if !protectedTurn {
                _ = consumeBagEntry(id: gemEntryId, amount: 1)
                lostGems += 1
            }
        }

        saveState()
        let feeStr = Self.formatCurrency(totalFee)
        if successes > 0 {
            let lossPart = lostGems > 0 ? " · xịt mất \(lostGems) viên" : ""
            return (true, "Ghép tối đa \(attempts) lượt: thành công \(successes) \(nextDef.name)\(lossPart) (tổng phí \(feeStr) xu).")
        } else {
            let lossPart = lostGems > 0 ? "mất \(lostGems) viên" : "Bảo hiểm giữ nguyên ngọc"
            return (false, "Ghép tối đa \(attempts) lượt: chưa lên viên nào (\(lossPart) · phí \(feeStr) xu).")
        }
    }

    // MARK: - Ghép Phôi Găng Vô Cực (NPC Tiến sĩ -> Ghép Găng vô cực)

    func gauntletCraftRateInfo(luckStoneItemId: Int?) -> (baseRate: Double, finalRate: Double, luckPct: Int) {
        let luckBonus = luckStoneItemId.flatMap { catalogById[$0]?.luckStoneBonusPct } ?? 0
        let finalRate = min(100.0, Self.gauntletCraftBaseRate * (1.0 + Double(luckBonus) / 100.0))
        return (Self.gauntletCraftBaseRate, finalRate, luckBonus)
    }

    func craftInfinityGauntlet(luckStoneEntryId: UUID?, insuranceEntryId: UUID?) -> (ok: Bool, message: String) {
        guard let gDef = catalogById[646] else {
            return (false, "Không tìm thấy dữ liệu Găng vô cực.")
        }
        guard meetsLevelRequirement(for: gDef) else {
            return (false, "Cần đạt cấp \(gDef.requiredLevel) mới có thể rèn Găng vô cực.")
        }
        guard bagEntries.count < bagCapacity else {
            return (false, "Hành trang cần ít nhất 1 ô trống để nhận Găng vô cực.")
        }
        guard xu >= Self.gauntletCraftXuCost else {
            return (false, "Không đủ xu (cần \(Self.formatCurrency(Self.gauntletCraftXuCost)) xu).")
        }
        guard ngoc >= Self.gauntletCraftGemCost else {
            return (false, "Không đủ ngọc (cần \(Self.gauntletCraftGemCost) ngọc).")
        }
        let ownedHammers = quantityOfItemInBag(469)
        guard ownedHammers >= Self.gauntletCraftHammerCount else {
            return (false, "Cần \(Self.gauntletCraftHammerCount) Búa hợp kim (hiện có \(ownedHammers)).")
        }

        let luckId = luckStoneEntryId.flatMap { lid in bagEntries.first(where: { $0.id == lid })?.itemId }
        let info = gauntletCraftRateInfo(luckStoneItemId: luckId)
        let rateText = Self.formatRatePct(info.finalRate)

        // Tiêu hao tùy chọn Đá may mắn & Bảo hiểm
        if let lid = luckStoneEntryId {
            _ = consumeBagEntry(id: lid, amount: 1)
        }
        var hasInsurance = false
        if let iid = insuranceEntryId {
            hasInsurance = consumeBagEntry(id: iid, amount: 1)
        }

        let roll = Double.random(in: 0.0..<100.0)
        if roll < info.finalRate {
            xu -= Self.gauntletCraftXuCost
            ngoc -= Self.gauntletCraftGemCost
            _ = consumeItemById(469, amount: Self.gauntletCraftHammerCount)
            bagEntries.insert(BagItemEntry(itemId: 646, quantity: 1, holes: 0, socketedGemIds: []), at: 0)
            saveState()
            return (true, "Rèn thành công Găng vô cực (0/6 lỗ) ở tỉ lệ \(rateText)! Đã cất vào Hành trang.")
        } else {
            xu -= Self.gauntletCraftXuCost
            if hasInsurance {
                saveState()
                return (false, "Rèn Găng thất bại (tỉ lệ \(rateText)) — Bảo hiểm giữ nguyên \(Self.gauntletCraftGemCost) ngọc & \(Self.gauntletCraftHammerCount) Búa hợp kim, chỉ mất công rèn \(Self.formatCurrency(Self.gauntletCraftXuCost)) xu!")
            } else {
                ngoc = max(0, ngoc - Self.gauntletFailGemLoss)
                _ = consumeItemById(469, amount: Self.gauntletCraftHammerCount)
                saveState()
                return (false, "Rèn Găng thất bại (tỉ lệ \(rateText)) — mất \(Self.formatCurrency(Self.gauntletCraftXuCost)) xu, \(Self.gauntletFailGemLoss) ngọc & \(Self.gauntletCraftHammerCount) Búa hợp kim!")
            }
        }
    }

    func removeGems(target: EquipmentRef) -> (ok: Bool, message: String) {
        guard let equipDef = itemDef(for: target) else {
            return (false, "Chọn trang bị đã đính ngọc để tháo.")
        }
        var meta = socketMeta(for: target)
        guard !meta.gemIds.isEmpty else {
            return (false, "\(equipDef.name) chưa đính ngọc nào.")
        }
        // Đếm số ô trống mới cần thiết cho các loại ngọc chưa có sẵn trong hành trang
        let uniqueNewTypes = Set(meta.gemIds).filter { gid in
            !bagEntries.contains(where: { $0.itemId == gid })
        }
        guard bagEntries.count + uniqueNewTypes.count <= bagCapacity else {
            return (false, "Hành trang cần thêm \(uniqueNewTypes.count) ô trống để chứa ngọc tháo ra.")
        }
        let removedCount = meta.gemIds.count
        for gid in meta.gemIds {
            _ = addStackableToBag(itemId: gid, quantity: 1)
        }
        meta.gemIds = []
        setSocketMeta(meta, for: target)
        saveState()
        return (true, "Tháo ngọc thành công! Đã trả \(removedCount) viên ngọc về hành trang.")
    }

    func clearEmptyHoles(target: EquipmentRef) -> (ok: Bool, message: String) {
        guard let equipDef = itemDef(for: target) else {
            return (false, "Chọn trang bị cần hủy lỗ.")
        }
        var meta = socketMeta(for: target)
        guard meta.holes > 0 else {
            return (false, "\(equipDef.name) chưa có lỗ nào.")
        }
        guard meta.gemIds.isEmpty else {
            return (false, "Cần tháo hết ngọc trước khi hủy lỗ.")
        }
        meta.holes = 0
        setSocketMeta(meta, for: target)
        saveState()
        return (true, "Đã hủy toàn bộ lỗ trống của \(equipDef.name)!")
    }

    // MARK: - NPC Cơ Khí Lưu Động (Nâng cấp CN · Vượt bậc CN · Chuyển hóa · Tăng cường · Cấy Gen)

    func techUpgradeRequirements(currentLevel lv: Int) -> (energyNeed: Int, chipNeed: Int, xuCost: Int, baseRate: Double) {
        let next = lv + 1
        let energy = max(1, next * 2)
        let chip = max(1, (next + 1) / 2)
        let xuCost = next * 40_000
        let rates: [Double] = [80.0, 72.0, 64.0, 55.0, 45.0, 36.0, 28.0, 22.0, 16.0, 12.0, 8.0, 6.0, 4.0, 2.5, 1.5]
        let baseRate = (lv >= 0 && lv < rates.count) ? rates[lv] : 1.5
        return (energy, chip, xuCost, baseRate)
    }

    func techUpgrade(target: EquipmentRef, useTechStone: Bool, useProtectCircuit: Bool) -> (ok: Bool, message: String) {
        guard let equipDef = itemDef(for: target), (1...5).contains(equipDef.itype), !equipDef.isFullBodySkin else {
            return (false, "Chọn trang bị (Quần, Áo, Nón, Balo, Súng) để nâng cấp công nghệ.")
        }
        var meta = socketMeta(for: target)
        guard meta.techLevel < 15 else {
            return (false, "\(equipDef.name) đã đạt cấp tối đa +15.")
        }
        let req = techUpgradeRequirements(currentLevel: meta.techLevel)
        guard xu >= req.xuCost else {
            return (false, "Thiếu xu (cần \(Self.formatCurrency(req.xuCost)) xu).")
        }
        guard quantityOfItemInBag(489) >= req.energyNeed else {
            return (false, "Thiếu Năng lượng nâng cấp (cần \(req.energyNeed), mua ở Cửa hàng linh kiện).")
        }
        guard quantityOfItemInBag(487) >= req.chipNeed else {
            return (false, "Thiếu Chip dẫn truyền (cần \(req.chipNeed), mua ở Cửa hàng linh kiện).")
        }
        let hasStone = useTechStone && quantityOfItemInBag(486) >= 1
        let hasCircuit = useProtectCircuit && quantityOfItemInBag(488) >= 1

        xu -= req.xuCost
        _ = consumeItemById(489, amount: req.energyNeed)
        _ = consumeItemById(487, amount: req.chipNeed)
        if hasStone { _ = consumeItemById(486, amount: 1) }
        if hasCircuit { _ = consumeItemById(488, amount: 1) }

        // Đá công nghệ nhân ×1.2 tỉ lệ gốc (+20% tương đối chuẩn cơ chế đá hỗ trợ)
        let finalRate = min(100.0, req.baseRate * (hasStone ? 1.2 : 1.0))
        let rateStr = Self.formatRatePct(finalRate)
        let roll = Double.random(in: 0.0..<100.0)
        if roll < finalRate {
            meta.techLevel += 1
            setSocketMeta(meta, for: target)
            saveState()
            return (true, "Nâng cấp thành công! \(equipDef.name) lên +\(meta.techLevel) (tỉ lệ \(rateStr)).")
        } else {
            if hasCircuit || meta.techLevel == 0 {
                saveState()
                let note = meta.techLevel == 0 ? "giữ nguyên +0" : "Mạch bảo vệ đã giữ nguyên +\(meta.techLevel)"
                return (false, "Nâng cấp thất bại (tỉ lệ \(rateStr)) — \(note)!")
            } else {
                let drop = meta.techLevel >= 10 ? 2 : 1
                meta.techLevel = max(0, meta.techLevel - drop)
                setSocketMeta(meta, for: target)
                saveState()
                return (false, "Nâng cấp thất bại (tỉ lệ \(rateStr)) — \(equipDef.name) tụt -\(drop) về +\(meta.techLevel).")
            }
        }
    }

    func techEvolutionOutput(donorItem: ShopItemDef) -> ShopItemDef? {
        guard (1...4).contains(donorItem.itype), donorItem.tier == 5, !donorItem.isTechGear, !donorItem.isNanoGear, !donorItem.isTechEdgeGear else { return nil }
        let outId: Int?
        switch donorItem.id {
        case 29: outId = 506
        case 54: outId = 507
        case 79: outId = 508
        case 104: outId = 509
        case 14: outId = 510
        case 39: outId = 511
        case 64: outId = 512
        case 89: outId = 513
        case 19: outId = 514
        case 44: outId = 515
        case 69: outId = 516
        case 94: outId = 517
        case 24: outId = 518
        case 49: outId = 519
        case 74: outId = 520
        case 99: outId = 521
        case 34: outId = 522
        case 59: outId = 523
        case 84: outId = 524
        case 109: outId = 525
        default: outId = nil
        }
        return outId.flatMap { catalogById[$0] }
    }

    func nanoEvolutionOutput(techItem: ShopItemDef) -> ShopItemDef? {
        guard techItem.isTechGear else { return nil }
        let outId = 649 + (techItem.id - 506)
        return catalogById[outId]
    }

    func nanoEvolve(target: EquipmentRef, useTechStone: Bool) -> (ok: Bool, message: String) {
        guard let srcDef = itemDef(for: target), srcDef.isTechGear,
              let outDef = nanoEvolutionOutput(techItem: srcDef) else {
            return (false, "Chọn 1 món Đồ Công Nghệ (Quần, Áo, Nón hoặc Balo) để Nano hóa.")
        }
        let xuCost = 1_000_000
        let sampleNeed = 1
        let coreNeed = 10
        guard xu >= xuCost else {
            return (false, "Thiếu xu (cần \(Self.formatCurrency(xuCost)) xu để Nano hóa).")
        }
        guard quantityOfItemInBag(669) >= sampleNeed else {
            return (false, "Thiếu \(sampleNeed) Mẫu Nano (mua tại Cửa hàng linh kiện).")
        }
        guard quantityOfItemInBag(670) >= coreNeed else {
            return (false, "Thiếu \(coreNeed) Lõi Nano (mua tại Cửa hàng linh kiện).")
        }
        let hasStone = useTechStone && quantityOfItemInBag(486) >= 1
        xu -= xuCost
        _ = consumeItemById(669, amount: sampleNeed)
        _ = consumeItemById(670, amount: coreNeed)
        if hasStone { _ = consumeItemById(486, amount: 1) }

        let finalRate = min(100.0, 35.0 * (hasStone ? 1.2 : 1.0))
        let rateStr = Self.formatRatePct(finalRate)
        guard Double.random(in: 0.0..<100.0) < finalRate else {
            saveState()
            return (false, "Nano hóa thất bại (tỉ lệ \(rateStr)) — mất 1 Mẫu Nano, 10 Lõi Nano & \(Self.formatCurrency(xuCost)) xu. \(srcDef.name) được giữ nguyên!")
        }

        let keepMeta = socketMeta(for: target)
        switch target {
        case .equipped(let slot):
            equippedByType[slot] = outDef.id
            equippedMetaByType[slot] = keepMeta
        case .bag(let entryId):
            if let idx = bagEntries.firstIndex(where: { $0.id == entryId }) {
                bagEntries[idx] = BagItemEntry(
                    id: entryId, itemId: outDef.id, quantity: 1,
                    holes: keepMeta.holes, socketedGemIds: keepMeta.gemIds,
                    techLevel: keepMeta.techLevel, enhanceRank: keepMeta.enhanceRank, techGenCount: keepMeta.techGenCount
                )
            }
        }
        applyOverridesToLoadout()
        saveState()
        return (true, "Nano hóa thành công (\(rateStr))! Nhận \(outDef.name) (giữ nguyên +\(keepMeta.techLevel), lỗ, ngọc, Tăng cường, Gen)!")
    }

    func techEvolveToTechGear(baseTarget: EquipmentRef, donor1EntryId: UUID, donor2EntryId: UUID) -> (ok: Bool, message: String) {
        guard donor1EntryId != donor2EntryId else {
            return (false, "Phôi 1 và Phôi 2 phải là 2 món riêng biệt trong hành trang.")
        }
        guard let baseDef = itemDef(for: baseTarget),
              (1...4).contains(baseDef.itype), baseDef.tier == 5, !baseDef.isTechGear else {
            return (false, "Đồ gốc phải là trang bị thường cấp V (Quần, Áo, Nón hoặc Balo).")
        }
        if case .bag(let bId) = baseTarget, (bId == donor1EntryId || bId == donor2EntryId) {
            return (false, "Đồ gốc không được trùng với đồ phôi.")
        }
        guard let d1 = bagEntries.first(where: { $0.id == donor1EntryId }),
              let d2 = bagEntries.first(where: { $0.id == donor2EntryId }),
              let d1Def = catalogById[d1.itemId],
              let d2Def = catalogById[d2.itemId] else {
            return (false, "Không tìm thấy đủ 2 món phôi trong hành trang.")
        }
        guard d1Def.id == d2Def.id && d1Def.itype == baseDef.itype else {
            return (false, "2 món phôi phải cùng 1 loại trang bị cấp V và khớp loại với Đồ gốc.")
        }
        guard d1.techLevel == 0 && d1.socketedGemIds.isEmpty && d2.techLevel == 0 && d2.socketedGemIds.isEmpty else {
            return (false, "2 món phôi phải ở cấp +0 và chưa khảm ngọc.")
        }
        guard let outDef = techEvolutionOutput(donorItem: d1Def) else {
            return (false, "Bộ \(d1Def.name) chưa mở Vượt bậc công nghệ (hiện mở: DELTA & SAS đủ 4 món, SWAT Quần/Áo/Balo).")
        }
        let evoXuCost = 500_000
        let evoStoneNeed = 3
        let evoRate = 25
        guard xu >= evoXuCost else {
            return (false, "Thiếu xu (cần \(Self.formatCurrency(evoXuCost)) xu để Vượt bậc công nghệ).")
        }
        guard quantityOfItemInBag(486) >= evoStoneNeed else {
            return (false, "Thiếu \(evoStoneNeed) Đá công nghệ (mua ở Cửa hàng linh kiện).")
        }

        xu -= evoXuCost
        _ = consumeItemById(486, amount: evoStoneNeed)
        bagEntries.removeAll(where: { $0.id == donor1EntryId || $0.id == donor2EntryId })

        let roll = Int.random(in: 1...100)
        guard roll <= evoRate else {
            saveState()
            return (false, "Vượt bậc thất bại (tỉ lệ \(evoRate)%) — mất 2 món phôi, \(evoStoneNeed) Đá công nghệ & \(Self.formatCurrency(evoXuCost)) xu. Đồ gốc \(baseDef.name) được giữ nguyên!")
        }

        let keepMeta = socketMeta(for: baseTarget)
        switch baseTarget {
        case .equipped(let slot):
            equippedByType[slot] = outDef.id
            equippedMetaByType[slot] = keepMeta
        case .bag(let entryId):
            if let idx = bagEntries.firstIndex(where: { $0.id == entryId }) {
                bagEntries[idx] = BagItemEntry(
                    id: entryId,
                    itemId: outDef.id,
                    quantity: 1,
                    holes: keepMeta.holes,
                    socketedGemIds: keepMeta.gemIds,
                    techLevel: keepMeta.techLevel,
                    enhanceRank: keepMeta.enhanceRank,
                    techGenCount: keepMeta.techGenCount
                )
            }
        }
        applyOverridesToLoadout()
        saveState()
        return (true, "Vượt bậc thành công (\(evoRate)%)! Nhận \(outDef.name) (giữ nguyên +\(keepMeta.techLevel), lỗ, ngọc, Gen)!")
    }

    func techTransferLevel(from source: EquipmentRef, to target: EquipmentRef) -> (ok: Bool, message: String) {
        guard source != target else { return (false, "Đồ nguồn và đồ nhận phải khác nhau.") }
        guard let srcDef = itemDef(for: source), let dstDef = itemDef(for: target) else {
            return (false, "Trang bị không hợp lệ.")
        }
        guard srcDef.itype == dstDef.itype && (1...5).contains(srcDef.itype) else {
            return (false, "Chỉ chuyển hóa được giữa 2 trang bị cùng loại.")
        }
        guard dstDef.tier >= srcDef.tier else {
            return (false, "Trang bị nhận phải có cấp đồ bằng hoặc cao hơn trang bị nguồn.")
        }
        var srcMeta = socketMeta(for: source)
        var dstMeta = socketMeta(for: target)
        guard srcMeta.techLevel > 0 else {
            return (false, "\(srcDef.name) chưa có cấp công nghệ (+).")
        }
        let isHighTech = srcDef.isTechGear || dstDef.isTechGear || srcDef.isNanoGear || dstDef.isNanoGear || srcDef.isTechEdgeGear || dstDef.isTechEdgeGear
        let chipId = isHighTech ? 526 : 494
        guard quantityOfItemInBag(chipId) >= 1 else {
            let chipName = (chipId == 526) ? "Chip chuyển đổi cao cấp" : "Chip chuyển đổi"
            return (false, "Thiếu 1 \(chipName) (mua ở Cửa hàng linh kiện).")
        }
        _ = consumeItemById(chipId, amount: 1)
        let movedLv = srcMeta.techLevel
        srcMeta.techLevel = 0
        dstMeta.techLevel = movedLv
        setSocketMeta(srcMeta, for: source)
        setSocketMeta(dstMeta, for: target)
        saveState()
        return (true, "Chuyển hóa thành công! \(dstDef.name) lên +\(movedLv), \(srcDef.name) về +0.")
    }

    func techEnhance(target: EquipmentRef, useSuperStone: Bool) -> (ok: Bool, message: String) {
        guard let equipDef = itemDef(for: target), (1...4).contains(equipDef.itype) else {
            return (false, "Chỉ Tăng cường được cho Quần, Áo, Nón hoặc Balo.")
        }
        let enhanceXuCost = 100_000
        guard xu >= enhanceXuCost else {
            return (false, "Thiếu xu (cần \(Self.formatCurrency(enhanceXuCost)) xu cho mỗi lần Tăng cường).")
        }
        guard quantityOfItemInBag(578) >= 1 else {
            return (false, "Thiếu 1 Mẫu tăng cường (mua ở Cửa hàng linh kiện).")
        }
        let hasSuper = useSuperStone && quantityOfItemInBag(579) >= 1
        xu -= enhanceXuCost
        _ = consumeItemById(578, amount: 1)
        if hasSuper { _ = consumeItemById(579, amount: 1) }

        let finalRate: Double = 30.0 * (hasSuper ? 1.2 : 1.0)
        let rateStr = Self.formatRatePct(finalRate)
        if Double.random(in: 0.0..<100.0) < finalRate {
            let r = Int.random(in: 1...100)
            let rolled: String
            if r <= 2 { rolled = "S" }
            else if r <= 6 { rolled = "A" }
            else if r <= 12 { rolled = "B" }
            else if r <= 20 { rolled = "C" }
            else if r <= 31 { rolled = "D" }
            else if r <= 44 { rolled = "E" }
            else if r <= 58 { rolled = "F" }
            else if r <= 72 { rolled = "G" }
            else if r <= 86 { rolled = "H" }
            else { rolled = "I" }
            var meta = socketMeta(for: target)
            meta.enhanceRank = rolled
            setSocketMeta(meta, for: target)
            saveState()
            return (true, "Tăng cường thành công (\(rateStr))! \(equipDef.name) đạt bậc \(rolled) (+\(meta.enhanceBonusPct)% chỉ số gốc)!")
        } else {
            saveState()
            return (false, "Tăng cường thất bại (tỉ lệ \(rateStr)) — mất nguyên liệu & \(Self.formatCurrency(enhanceXuCost)) xu, trang bị giữ nguyên.")
        }
    }

    func techGeneRequirement(currentCount: Int) -> (rate: Int, xuCost: Int) {
        if currentCount <= 0 {
            return (40, 200_000)
        }
        return (20, 500_000)
    }

    func implantTechGene(target: EquipmentRef) -> (ok: Bool, message: String) {
        guard let equipDef = itemDef(for: target), (1...4).contains(equipDef.itype) else {
            return (false, "Chỉ cấy Gen công nghệ được cho Quần, Áo, Nón hoặc Balo.")
        }
        var meta = socketMeta(for: target)
        guard meta.techGenCount < 2 else {
            return (false, "\(equipDef.name) đã cấy tối đa 2/2 Gen công nghệ.")
        }
        let req = techGeneRequirement(currentCount: meta.techGenCount)
        guard xu >= req.xuCost else {
            return (false, "Thiếu xu (cần \(Self.formatCurrency(req.xuCost)) xu để cấy Gen \(meta.techGenCount + 1)).")
        }
        guard quantityOfItemInBag(503) >= 1 else {
            return (false, "Thiếu 1 Gen công nghệ (mua ở Cửa hàng linh kiện).")
        }
        xu -= req.xuCost
        _ = consumeItemById(503, amount: 1)

        let roll = Int.random(in: 1...100)
        if roll <= req.rate {
            meta.techGenCount += 1
            setSocketMeta(meta, for: target)
            saveState()
            return (true, "Cấy ghép thành công (\(req.rate)%)! \(equipDef.name) hiện có \(meta.techGenCount)/2 Gen (+\(meta.techGenCount)% tất cả chỉ số).")
        } else {
            saveState()
            return (false, "Cấy Gen \(meta.techGenCount + 1) thất bại (tỉ lệ \(req.rate)%) — mất 1 Gen công nghệ & \(Self.formatCurrency(req.xuCost)) xu!")
        }
    }

    private func applyOverridesToLoadout() {
        var next = loadout
        if let id = equippedByType[0], let it = catalogById[id], it.partId >= 0 {
            next.hairRemoved = false
            next.overrideHairPartId = it.partId
            next.equippedHairItemId = id
        } else {
            next.hairRemoved = true
            next.overrideHairPartId = nil
            next.equippedHairItemId = nil
        }
        if let id = equippedByType[1], let it = catalogById[id], it.partId >= 0 { next.overrideLegPartId = it.partId }
        if let id = equippedByType[2], let it = catalogById[id], it.partId >= 0 { next.overrideBodyPartId = it.partId }
        if let id = equippedByType[3], let it = catalogById[id], it.partId >= 0 { next.overrideHatPartId = it.partId }
        if let id = equippedByType[4], let it = catalogById[id], it.partId >= 0 {
            next.bagRemoved = false
            next.overrideBagPartId = it.partId
            next.equippedBagItemId = id
        } else {
            next.bagRemoved = true
            next.overrideBagPartId = nil
            next.equippedBagItemId = nil
        }
        next.showHatOverHair = showHatOverHair
        if let id = equippedByType[5], let it = catalogById[id], it.partId >= 0 {
            next.overrideGunPartId = it.partId
            next.fullBodySkinId = it.fullBodySkinKey
            next.skinPartsOverride = it.skinPartsOverride
            next.equippedSkinItemId = it.isFullBodySkin ? it.id : nil
        } else {
            next.fullBodySkinId = nil
            next.skinPartsOverride = nil
            next.equippedSkinItemId = nil
        }
        // Tự kích hoạt hào quang SetAura gốc khi mặc trang bị Công Nghệ (506..525) hoặc Rìa Công Nghệ (672..691)
        var detectedAura = 0
        for slot in 1...4 {
            if let eqId = equippedByType[slot] {
                if (649...691).contains(eqId) || (514...517).contains(eqId) {
                    detectedAura = 2
                    break
                } else if (506...525).contains(eqId) {
                    detectedAura = max(detectedAura, 1)
                }
            }
        }
        next.techAuraVariant = detectedAura
        loadout = next
    }


    // MARK: - EXP & Thăng Cấp Quân Hàm (111 cấp chuẩn dataLevel)

    @discardableResult
    func addExp(_ baseAmount: Int) -> (leveledUp: Bool, newLevel: Int, gainedPoints: Int) {
        guard baseAmount > 0 else { return (false, playerLevel, 0) }
        let mult = effectiveExpMultiplier()
        playerExp += baseAmount * mult
        var leveledUp = false
        var gainedPts = 0
        if let list = Army3AssetStore.shared.data?.levels, !list.isEmpty {
            while playerLevel < list.count {
                let nextReq = list[playerLevel].exp
                if playerExp >= nextReq {
                    playerLevel += 1
                    potentialPoints += 5
                    gainedPts += 5
                    leveledUp = true
                } else {
                    break
                }
            }
        }
        saveState()
        return (leveledUp, playerLevel, gainedPts)
    }

    @discardableResult
    private func grantRewardItem(itemId: Int, qty: Int) -> Bool {
        guard let def = catalogById[itemId], qty > 0 else { return false }
        if def.stackable {
            return addStackableToBag(itemId: itemId, quantity: qty)
        }
        guard bagEntries.count + qty <= bagCapacity else { return false }
        for _ in 0..<qty {
            bagEntries.insert(BagItemEntry(itemId: itemId, quantity: 1), at: 0)
        }
        return true
    }

    // MARK: - NPC Gián Điệp: Hòm Bí Ẩn ($Dfr) & Hòm Đảm Bảo ($BQU)

    static let mysteryBoxPool: [SpyRewardEntry] = [
        // 0 = Thường (70.0%)
        SpyRewardEntry(id: 1,  name: "10.000 Xu",              kind: .xu,   itemId: nil,  amount: 10_000, rarity: 0, isGoldSlot: false),
        SpyRewardEntry(id: 2,  name: "25.000 Xu",              kind: .xu,   itemId: nil,  amount: 25_000, rarity: 0, isGoldSlot: false),
        SpyRewardEntry(id: 3,  name: "Năng lượng nâng cấp x2", kind: .item, itemId: 489,  amount: 2,      rarity: 0, isGoldSlot: false),
        SpyRewardEntry(id: 4,  name: "Búa chuyên dụng x1",     kind: .item, itemId: 349,  amount: 1,      rarity: 0, isGoldSlot: false),
        // 1 = Hiếm (20.0%)
        SpyRewardEntry(id: 5,  name: "20 Ngọc",                kind: .ngoc, itemId: nil,  amount: 20,     rarity: 1, isGoldSlot: false),
        SpyRewardEntry(id: 6,  name: "Chip dẫn truyền x1",     kind: .item, itemId: 487,  amount: 1,      rarity: 1, isGoldSlot: false),
        SpyRewardEntry(id: 7,  name: "Đá công nghệ x1",        kind: .item, itemId: 486,  amount: 1,      rarity: 1, isGoldSlot: false),
        SpyRewardEntry(id: 8,  name: "Rương ngọc ngẫu nhiên",  kind: .item, itemId: 569,  amount: 1,      rarity: 1, isGoldSlot: false),
        // 2 = Rất hiếm (7.2%)
        SpyRewardEntry(id: 9,  name: "Búa hợp kim x1",         kind: .item, itemId: 469,  amount: 1,      rarity: 2, isGoldSlot: false),
        SpyRewardEntry(id: 10, name: "Mạch bảo vệ x1",         kind: .item, itemId: 488,  amount: 1,      rarity: 2, isGoldSlot: false),
        SpyRewardEntry(id: 11, name: "Vé quân nhu x1",         kind: .item, itemId: 468,  amount: 1,      rarity: 2, isGoldSlot: false),
        // 3 = Cực hiếm (2.4%)
        SpyRewardEntry(id: 12, name: "Rương đá thiên hà V-VI", kind: .item, itemId: 570,  amount: 1,      rarity: 3, isGoldSlot: false),
        SpyRewardEntry(id: 13, name: "Rương súng Noel",        kind: .item, itemId: 645,  amount: 1,      rarity: 3, isGoldSlot: false),
        SpyRewardEntry(id: 14, name: "Kim cương thô x1",       kind: .item, itemId: 709,  amount: 1,      rarity: 3, isGoldSlot: false),
        // 4 = Đặc biệt — Ô vàng bí ẩn (0.4% ~ 1/250 hòm)
        SpyRewardEntry(id: 15, name: "Chiến Giáp Đen Cam",     kind: .item, itemId: 9600, amount: 1,      rarity: 4, isGoldSlot: true),
        SpyRewardEntry(id: 16, name: "Rương súng Printstream", kind: .item, itemId: 492,  amount: 1,      rarity: 4, isGoldSlot: true),
        SpyRewardEntry(id: 17, name: "Rương Ngọc X",           kind: .item, itemId: 495,  amount: 1,      rarity: 4, isGoldSlot: true),
        SpyRewardEntry(id: 18, name: "Đá Thời Gian (Vô cực)",  kind: .item, itemId: 632,  amount: 1,      rarity: 4, isGoldSlot: true)
    ]

    static func rarityTitle(_ r: Int) -> String {
        switch r {
        case 0: return "Thường"
        case 1: return "Hiếm"
        case 2: return "Rất hiếm"
        case 3: return "Cực hiếm"
        default: return "Đặc biệt"
        }
    }

    func openMysteryBox(count: Int) -> (ok: Bool, message: String, rewards: [SpyRewardEntry]) {
        let n = max(1, min(count, 10))
        let boxes = quantityOfItemInBag(432)
        let keys = quantityOfItemInBag(433)
        if boxes < n {
            return (false, n == 1 ? "Bạn không đủ Hòm bí ẩn." : "Bạn không đủ \(n) Hòm bí ẩn.", [])
        }
        if keys < n {
            return (false, n == 1 ? "Bạn không đủ Chìa khóa bí ẩn." : "Bạn không đủ \(n) Chìa khóa bí ẩn.", [])
        }
        if bagEntries.count + min(n, 4) > bagCapacity {
            return (false, "Hành trang gần đầy, hãy dọn thêm ô trống trước khi mở hòm.", [])
        }

        _ = consumeItemById(432, amount: n)
        _ = consumeItemById(433, amount: n)

        var won: [SpyRewardEntry] = []
        for _ in 0..<n {
            let roll = Int.random(in: 1...1000)
            let tier: Int
            if roll <= 700 { tier = 0 }       // Thường: 70.0%
            else if roll <= 900 { tier = 1 }  // Hiếm: 20.0%
            else if roll <= 972 { tier = 2 }  // Rất hiếm: 7.2%
            else if roll <= 996 { tier = 3 }  // Cực hiếm: 2.4%
            else { tier = 4 }                 // Đặc biệt (Ô vàng): 0.4%

            let candidates = Self.mysteryBoxPool.filter { $0.rarity == tier }
            let picked = candidates.randomElement() ?? Self.mysteryBoxPool[0]
            won.append(picked)
            switch picked.kind {
            case .xu:
                xu += picked.amount
            case .ngoc:
                ngoc += picked.amount
            case .item:
                if let iid = picked.itemId {
                    if !grantRewardItem(itemId: iid, qty: picked.amount) {
                        xu += 25_000
                    }
                }
            }
        }
        recordQuestProgress(questId: 2, delta: n)
        recordPassProgress(questId: 102, delta: n)
        saveState()
        return (true, "Đã mở \(n) Hòm bí ẩn!", won)
    }

    static let guaranteedBoxPool: [SpyRewardEntry] = [
        SpyRewardEntry(id: 101, name: "Chiến Giáp Đen Cam",     kind: .item, itemId: 9600, amount: 1,      rarity: 4, isGoldSlot: true),
        SpyRewardEntry(id: 102, name: "Rương súng Printstream", kind: .item, itemId: 492,  amount: 1,      rarity: 4, isGoldSlot: true),
        SpyRewardEntry(id: 103, name: "Rương tóc Xicor Gamma",  kind: .item, itemId: 478,  amount: 1,      rarity: 3, isGoldSlot: false),
        SpyRewardEntry(id: 104, name: "Rương tóc Doppler",      kind: .item, itemId: 479,  amount: 1,      rarity: 3, isGoldSlot: false),
        SpyRewardEntry(id: 105, name: "Rương Ngọc X",           kind: .item, itemId: 495,  amount: 1,      rarity: 3, isGoldSlot: false),
        SpyRewardEntry(id: 106, name: "Rương đá thiên hà X",    kind: .item, itemId: 625,  amount: 1,      rarity: 3, isGoldSlot: false),
        SpyRewardEntry(id: 107, name: "Rương súng Noel",        kind: .item, itemId: 645,  amount: 1,      rarity: 2, isGoldSlot: false),
        SpyRewardEntry(id: 108, name: "Búa hợp kim x2",         kind: .item, itemId: 469,  amount: 2,      rarity: 2, isGoldSlot: false),
        SpyRewardEntry(id: 109, name: "Đá công nghệ x3",        kind: .item, itemId: 486,  amount: 3,      rarity: 2, isGoldSlot: false),
        SpyRewardEntry(id: 110, name: "Mạch bảo vệ x2",         kind: .item, itemId: 488,  amount: 2,      rarity: 2, isGoldSlot: false),
        SpyRewardEntry(id: 111, name: "Kim cương thô x3",       kind: .item, itemId: 709,  amount: 3,      rarity: 2, isGoldSlot: false),
        SpyRewardEntry(id: 112, name: "Hòm + Chìa bí ẩn x2",    kind: .item, itemId: 432,  amount: 2,      rarity: 1, isGoldSlot: false)
    ]

    enum GuaranteedPayCurrency {
        case xu
        case ngoc
        case ticket
    }

    func guaranteedSpinCost(currency: GuaranteedPayCurrency) -> Int {
        let step = max(0, min(guaranteedClaimedIds.count, 11))
        let xuLadder = [1_500_000, 2_500_000, 4_000_000, 6_000_000, 8_500_000, 11_500_000, 15_000_000, 19_000_000, 24_000_000, 30_000_000, 38_000_000, 48_000_000]
        let gemLadder = [350, 500, 700, 950, 1_250, 1_600, 2_000, 2_450, 2_950, 3_500, 4_100, 4_800]
        let tkLadder = [3, 5, 7, 10, 13, 17, 21, 26, 32, 38, 45, 55]
        switch currency {
        case .xu: return xuLadder[step]
        case .ngoc: return gemLadder[step]
        case .ticket: return tkLadder[step]
        }
    }

    func spinGuaranteedBox(currency: GuaranteedPayCurrency) -> (ok: Bool, message: String, reward: SpyRewardEntry?) {
        let remaining = Self.guaranteedBoxPool.filter { !guaranteedClaimedIds.contains($0.id) }
        guard !remaining.isEmpty else {
            return (false, "Bạn đã nhận hết quà vòng \(guaranteedRound). Hãy bấm Mở vòng mới.", nil)
        }
        guard bagEntries.count < bagCapacity else {
            return (false, "Hành trang cần ít nhất 1 ô trống.", nil)
        }
        let cost = guaranteedSpinCost(currency: currency)
        switch currency {
        case .xu:
            guard xu >= cost else { return (false, "Bạn không đủ \(Self.formatCurrency(cost)) xu.", nil) }
            xu -= cost
        case .ngoc:
            guard ngoc >= cost else { return (false, "Bạn không đủ \(cost) ngọc.", nil) }
            ngoc -= cost
        case .ticket:
            guard quantityOfItemInBag(468) >= cost else { return (false, "Bạn không đủ \(cost) vé quân nhu.", nil) }
            _ = consumeItemById(468, amount: cost)
        }

        // Trọng số giảm sâu cho ô vàng & đồ cực hiếm khi còn nhiều ô (đúng cơ chế Hòm đảm bảo cày chay!)
        var weighted: [SpyRewardEntry] = []
        for item in remaining {
            let w: Int
            if item.isGoldSlot { w = 1 }
            else if item.rarity >= 3 { w = 4 }
            else if item.rarity == 2 { w = 14 }
            else { w = 25 }
            for _ in 0..<w { weighted.append(item) }
        }
        let picked = weighted.randomElement() ?? remaining[0]
        guaranteedClaimedIds.append(picked.id)

        switch picked.kind {
        case .xu: xu += picked.amount
        case .ngoc: ngoc += picked.amount
        case .item:
            if let iid = picked.itemId {
                _ = grantRewardItem(itemId: iid, qty: picked.amount)
                if picked.id == 112 {
                    _ = grantRewardItem(itemId: 433, qty: picked.amount)
                }
            }
        }
        recordQuestProgress(questId: 2, delta: 1)
        recordPassProgress(questId: 102, delta: 1)
        saveState()
        return (true, "Bạn nhận được: \(picked.name)!", picked)
    }

    func resetGuaranteedBoxRound() {
        guaranteedRound += 1
        guaranteedClaimedIds = []
        saveState()
    }

    // MARK: - NPC Đại Úy: Nhiệm Vụ Hằng Ngày ($yqN) · Vòng Quay ($lJP) · Thẻ Pass ($aGS)

    static func makeDefaultDailyQuests() -> [CaptainDailyQuest] {
        [
            CaptainDailyQuest(id: 0, title: "Điểm danh chiến sĩ",        detail: "Báo danh tại NPC Đại úy mỗi ngày",        target: 1, progress: 1, claimed: false, rewardXu: 12_000, rewardNgoc: 5,  rewardExp: 250,   rewardItemId: nil, rewardItemQty: 0),
            CaptainDailyQuest(id: 1, title: "Tiếp tế quân nhu",          detail: "Mua 5 vật phẩm bất kỳ tại Cửa hàng",      target: 5, progress: 0, claimed: false, rewardXu: 20_000, rewardNgoc: 8,  rewardExp: 600,   rewardItemId: 349, rewardItemQty: 1),
            CaptainDailyQuest(id: 2, title: "Thợ săn hòm bí ẩn",         detail: "Mở Hòm bí ẩn hoặc quay Hòm đảm bảo 3 lần",target: 3, progress: 0, claimed: false, rewardXu: 35_000, rewardNgoc: 15, rewardExp: 1_200, rewardItemId: 489, rewardItemQty: 2),
            CaptainDailyQuest(id: 3, title: "Thử vận may vòng quay",     detail: "Quay Vòng quay may mắn 5 lượt",           target: 5, progress: 0, claimed: false, rewardXu: 40_000, rewardNgoc: 15, rewardExp: 1_800, rewardItemId: 432, rewardItemQty: 1),
            CaptainDailyQuest(id: 4, title: "Huấn luyện bắn tỉa",        detail: "Hoàn thành 5 bài tập thao trường",        target: 5, progress: 0, claimed: false, rewardXu: 60_000, rewardNgoc: 20, rewardExp: 2_500, rewardItemId: 487, rewardItemQty: 1)
        ]
    }

    static func makeDefaultPassState() -> CaptainPassState {
        CaptainPassState(
            activePlanName: "",
            expiresAt: 0.0,
            passExp: 0,
            claimedTiers: [],
            quests: [
                CaptainPassQuest(id: 101, isSeason: false, title: "Mua sắm 2 lần trong ngày",          target: 2,  progress: 0, claimed: false, passExpReward: 60),
                CaptainPassQuest(id: 102, isSeason: false, title: "Mở Hòm / Quay Hòm đảm bảo 1 lần",  target: 1,  progress: 0, claimed: false, passExpReward: 80),
                CaptainPassQuest(id: 103, isSeason: false, title: "Quay Vòng quay may mắn 2 lượt",     target: 2,  progress: 0, claimed: false, passExpReward: 70),
                CaptainPassQuest(id: 201, isSeason: true,  title: "Nhận 5 nhiệm vụ hằng ngày",         target: 5,  progress: 0, claimed: false, passExpReward: 150),
                CaptainPassQuest(id: 202, isSeason: true,  title: "Quay Vòng quay may mắn 15 lượt",    target: 15, progress: 0, claimed: false, passExpReward: 200),
                CaptainPassQuest(id: 203, isSeason: true,  title: "Tích lũy huấn luyện 10 lần",        target: 10, progress: 0, claimed: false, passExpReward: 180)
            ]
        )
    }

    static let passTierRewards: [CaptainPassTierReward] = [
        CaptainPassTierReward(id: 1,  title: "50.000 Xu",              kind: .xu,   itemId: nil,  amount: 50_000),
        CaptainPassTierReward(id: 2,  title: "Hòm bí ẩn x2",           kind: .item, itemId: 432,  amount: 2),
        CaptainPassTierReward(id: 3,  title: "Chìa khóa bí ẩn x2",     kind: .item, itemId: 433,  amount: 2),
        CaptainPassTierReward(id: 4,  title: "60 Ngọc",                kind: .ngoc, itemId: nil,  amount: 60),
        CaptainPassTierReward(id: 5,  title: "Rương ngọc ngẫu nhiên",  kind: .item, itemId: 569,  amount: 1),
        CaptainPassTierReward(id: 6,  title: "Vé quân nhu x2",         kind: .item, itemId: 468,  amount: 2),
        CaptainPassTierReward(id: 7,  title: "Búa hợp kim x2",         kind: .item, itemId: 469,  amount: 2),
        CaptainPassTierReward(id: 8,  title: "Rương súng Noel",        kind: .item, itemId: 645,  amount: 1),
        CaptainPassTierReward(id: 9,  title: "Rương đá thiên hà X",    kind: .item, itemId: 625,  amount: 1),
        CaptainPassTierReward(id: 10, title: "Rương súng Printstream", kind: .item, itemId: 492,  amount: 1)
    ]

    func recordQuestProgress(questId: Int, delta: Int) {
        if dailyQuests.isEmpty { dailyQuests = Self.makeDefaultDailyQuests() }
        if let idx = dailyQuests.firstIndex(where: { $0.id == questId }), !dailyQuests[idx].claimed {
            dailyQuests[idx].progress = min(dailyQuests[idx].target, dailyQuests[idx].progress + delta)
        }
    }

    func recordPassProgress(questId: Int, delta: Int) {
        guard passState.isActive else { return }
        if let idx = passState.quests.firstIndex(where: { $0.id == questId }), !passState.quests[idx].claimed {
            passState.quests[idx].progress = min(passState.quests[idx].target, passState.quests[idx].progress + delta)
        }
    }

    func completeTrainingDrill() -> String {
        let today = Self.currentDayStamp()
        if lastDrillDay != today {
            lastDrillDay = today
            drillsDoneToday = 0
        }
        guard drillsDoneToday < Self.maxDailyDrills else {
            return "Đã hết \(Self.maxDailyDrills)/\(Self.maxDailyDrills) lượt tập luyện hôm nay. Quay lại vào ngày mai nhé!"
        }
        drillsDoneToday += 1
        recordQuestProgress(questId: 4, delta: 1)
        recordPassProgress(questId: 203, delta: 1)
        let expRes = addExp(200)
        let rem = max(0, Self.maxDailyDrills - drillsDoneToday)
        if expRes.leveledUp {
            return "Tập luyện (+200 EXP, còn \(rem) lượt) — Thăng quân hàm: \(currentRankName) (+5 Tiềm năng)!"
        }
        return "Hoàn thành bài tập (+200 EXP · còn \(rem)/\(Self.maxDailyDrills) lượt hôm nay)!"
    }

    func claimDailyQuest(id: Int) -> (ok: Bool, message: String) {
        guard let idx = dailyQuests.firstIndex(where: { $0.id == id }) else {
            return (false, "Không tìm thấy nhiệm vụ.")
        }
        let q = dailyQuests[idx]
        guard !q.claimed else { return (false, "Nhiệm vụ này đã nhận thưởng.") }
        guard q.isCompleted else { return (false, "Chưa hoàn thành (\(q.progress)/\(q.target)).") }

        dailyQuests[idx].claimed = true
        xu += q.rewardXu
        ngoc += q.rewardNgoc
        var itemNote = ""
        if let iid = q.rewardItemId, q.rewardItemQty > 0 {
            if grantRewardItem(itemId: iid, qty: q.rewardItemQty), let def = catalogById[iid] {
                itemNote = " · \(def.name) x\(q.rewardItemQty)"
            }
        }
        recordPassProgress(questId: 201, delta: 1)
        let expRes = addExp(q.rewardExp)
        let lvNote = expRes.leveledUp ? " · Lên cấp: \(currentRankName)!" : ""
        return (true, "Nhận thưởng: +\(Self.formatCurrency(q.rewardXu)) xu · +\(q.rewardNgoc) ngọc · +\(q.rewardExp) EXP\(itemNote)\(lvNote)")
    }

    func resetDailyQuests() -> String {
        let today = Self.currentDayStamp()
        guard lastDailyResetDay != today else {
            return "Hôm nay đã làm mới nhiệm vụ rồi — sang ngày mới mới được làm mới tiếp!"
        }
        lastDailyResetDay = today
        dailyQuests = Self.makeDefaultDailyQuests()
        saveState()
        return "Đã làm mới bảng Nhiệm vụ hằng ngày cho ngày \(today)!"
    }

    func activatePass(isMonthly: Bool) -> (ok: Bool, message: String) {
        let cost = isMonthly ? 950 : 350
        guard ngoc >= cost else {
            return (false, "Cần \(cost) ngọc để kích hoạt \(isMonthly ? "Thẻ tháng" : "Thẻ tuần").")
        }
        ngoc -= cost
        let days: Double = isMonthly ? 30.0 : 7.0
        passState.activePlanName = isMonthly ? "Thẻ tháng (30 ngày)" : "Thẻ tuần (7 ngày)"
        passState.expiresAt = Date().timeIntervalSince1970 + days * 86_400.0
        if passState.quests.isEmpty {
            passState.quests = Self.makeDefaultPassState().quests
        }
        saveState()
        return (true, "Đã kích hoạt \(passState.activePlanName)!")
    }

    func claimPassQuest(id: Int) -> (ok: Bool, message: String) {
        guard passState.isActive else { return (false, "Hãy kích hoạt Thẻ tuần hoặc Thẻ tháng trước.") }
        guard let idx = passState.quests.firstIndex(where: { $0.id == id }) else { return (false, "Không tìm thấy nhiệm vụ Pass.") }
        let q = passState.quests[idx]
        guard !q.claimed else { return (false, "Đã nhận EXP nhiệm vụ này.") }
        guard q.isCompleted else { return (false, "Chưa hoàn thành (\(q.progress)/\(q.target)).") }
        passState.quests[idx].claimed = true
        passState.passExp += q.passExpReward
        saveState()
        return (true, "Nhận +\(q.passExpReward) EXP Pass (Cấp Pass: \(passState.currentLevel)/10)!")
    }

    func claimPassTier(level: Int) -> (ok: Bool, message: String) {
        guard passState.isActive else { return (false, "Chưa kích hoạt Thẻ Pass.") }
        guard passState.currentLevel >= level else { return (false, "Cần đạt Cấp Pass \(level) để nhận.") }
        guard !passState.claimedTiers.contains(level) else { return (false, "Đã nhận quà cấp \(level).") }
        guard let reward = Self.passTierRewards.first(where: { $0.id == level }) else { return (false, "Mốc quà không hợp lệ.") }
        if reward.kind == .item, bagEntries.count >= bagCapacity {
            return (false, "Hành trang cần ít nhất 1 ô trống.")
        }
        passState.claimedTiers.append(level)
        switch reward.kind {
        case .xu: xu += reward.amount
        case .ngoc: ngoc += reward.amount
        case .item:
            if let iid = reward.itemId {
                _ = grantRewardItem(itemId: iid, qty: reward.amount)
            }
        }
        saveState()
        return (true, "Đã nhận quà Cấp \(level): \(reward.title)!")
    }

    // Vòng quay may mắn ($lJP — 12 ô chuẩn server, Quay 1 lần / Quay 10 lần bằng Xu hoặc Ngọc)
    static let luckyWheelSlots: [WheelRewardSlot] = [
        WheelRewardSlot(id: 0,  label: "20.000 Xu",        kind: .xu,   itemId: nil,  amount: 20_000, weight: 260, isJackpot: false),
        WheelRewardSlot(id: 1,  label: "50.000 Xu",        kind: .xu,   itemId: nil,  amount: 50_000, weight: 160, isJackpot: false),
        WheelRewardSlot(id: 2,  label: "Búa chuyên x1",    kind: .item, itemId: 349,  amount: 1,      weight: 140, isJackpot: false),
        WheelRewardSlot(id: 3,  label: "Năng lượng x1",    kind: .item, itemId: 489,  amount: 1,      weight: 120, isJackpot: false),
        WheelRewardSlot(id: 4,  label: "15 Ngọc",          kind: .ngoc, itemId: nil,  amount: 15,     weight: 100, isJackpot: false),
        WheelRewardSlot(id: 5,  label: "Hòm bí ẩn x1",     kind: .item, itemId: 432,  amount: 1,      weight: 80,  isJackpot: false),
        WheelRewardSlot(id: 6,  label: "Chìa bí ẩn x1",    kind: .item, itemId: 433,  amount: 1,      weight: 55,  isJackpot: false),
        WheelRewardSlot(id: 7,  label: "Rương Ngọc III-VI",kind: .item, itemId: 569,  amount: 1,      weight: 35,  isJackpot: false),
        WheelRewardSlot(id: 8,  label: "Đá công nghệ x1",  kind: .item, itemId: 486,  amount: 1,      weight: 25,  isJackpot: false),
        WheelRewardSlot(id: 9,  label: "Búa hợp kim x1",   kind: .item, itemId: 469,  amount: 1,      weight: 15,  isJackpot: false),
        WheelRewardSlot(id: 10, label: "100 Ngọc",         kind: .ngoc, itemId: nil,  amount: 100,    weight: 8,   isJackpot: true),
        WheelRewardSlot(id: 11, label: "Chiến Giáp Đ.Cam", kind: .item, itemId: 9600, amount: 1,      weight: 2,   isJackpot: true)
    ]

    static func luckyWheelCost(times: Int, useGem: Bool) -> Int {
        if useGem { return times == 10 ? 550 : 60 }
        return times == 10 ? 950_000 : 100_000
    }

    func spinLuckyWheel(times: Int, useGem: Bool) -> (ok: Bool, message: String, results: [WheelRewardSlot]) {
        let count = (times == 10) ? 10 : 1
        let cost = Self.luckyWheelCost(times: count, useGem: useGem)
        if useGem {
            guard ngoc >= cost else { return (false, "Bạn không đủ \(cost) ngọc.", []) }
            ngoc -= cost
        } else {
            guard xu >= cost else { return (false, "Bạn không đủ \(Self.formatCurrency(cost)) xu.", []) }
            xu -= cost
        }

        let totalW = Self.luckyWheelSlots.reduce(0) { $0 + $1.weight }
        var won: [WheelRewardSlot] = []
        for _ in 0..<count {
            var r = Int.random(in: 0..<max(1, totalW))
            var picked = Self.luckyWheelSlots[0]
            for slot in Self.luckyWheelSlots {
                if r < slot.weight { picked = slot; break }
                r -= slot.weight
            }
            won.append(picked)
            switch picked.kind {
            case .xu: xu += picked.amount
            case .ngoc: ngoc += picked.amount
            case .item:
                if let iid = picked.itemId {
                    if !grantRewardItem(itemId: iid, qty: picked.amount) {
                        xu += 20_000
                    }
                }
            }
        }
        recordQuestProgress(questId: 3, delta: count)
        recordPassProgress(questId: 103, delta: count)
        recordPassProgress(questId: 202, delta: count)
        _ = addExp(count * 40)
        saveState()
        let lastName = won.last?.label ?? ""
        return (true, count == 1 ? "Trúng: \(lastName)!" : "Đã quay 10 lượt!", won)
    }

    private func saveState() {
        var strMap: [String: Int] = [:]
        for (k, v) in equippedByType { strMap[String(k)] = v }
        var metaStrMap: [String: ItemSocketMeta] = [:]
        for (k, v) in equippedMetaByType { metaStrMap[String(k)] = v }
        let snap = InventorySaveSnapshot(
            xu: xu,
            ngoc: ngoc,
            playerLevel: playerLevel,
            playerExp: playerExp,
            bagCapacity: bagCapacity,
            equippedByType: strMap,
            equippedMetaByType: metaStrMap,
            bagEntries: bagEntries,
            chestEntries: chestEntries,
            combatBaloSlots: combatBaloSlots,
            trashEntries: trashEntries,
            expBoostUntilTimestamp: expBoostUntilTimestamp,
            exp5BoostUntilTimestamp: exp5BoostUntilTimestamp,
            afkHoursBank: afkHoursBank,
            customPlayerName: customPlayerName,
            exclusiveAnnouncement: exclusiveAnnouncement,
            testBoostV62Applied: testBoostV62Applied,
            potentialPoints: potentialPoints,
            allocatedPotential: allocatedPotential,
            showHatOverHair: showHatOverHair,
            hideLobbyIcons: hideLobbyIcons,
            currentZone: currentZone,
            lowGraphicsMode: lowGraphicsMode,
            soundEnabled: soundEnabled,
            effectsEnabled: effectsEnabled,
            acceptPKInvites: acceptPKInvites,
            guaranteedRound: guaranteedRound,
            guaranteedClaimedIds: guaranteedClaimedIds,
            dailyQuests: dailyQuests,
            passState: passState,
            spyStarterGranted: spyStarterGranted,
            lastDailyResetDay: lastDailyResetDay,
            lastDrillDay: lastDrillDay,
            drillsDoneToday: drillsDoneToday,
            lobbyThemeMode: lobbyThemeMode,
            totalMatches: totalMatches,
            totalWins: totalWins,
            totalKills: totalKills,
            totalDeaths: totalDeaths
        )
        if let encoded = try? JSONEncoder().encode(snap) {
            UserDefaults.standard.set(encoded, forKey: saveKey)
        }
    }

    private func loadSavedState() -> Bool {
        guard let raw = UserDefaults.standard.data(forKey: saveKey),
              let snap = try? JSONDecoder().decode(InventorySaveSnapshot.self, from: raw) else {
            return false
        }
        self.xu = snap.xu
        self.ngoc = snap.ngoc
        self.playerLevel = max(1, snap.playerLevel ?? 1)
        self.playerExp = max(0, snap.playerExp ?? 0)
        self.bagCapacity = max(20, min(200, snap.bagCapacity))
        var intMap: [Int: Int] = [:]
        for (k, v) in snap.equippedByType {
            if let ik = Int(k), catalogById[v] != nil {
                intMap[ik] = v
            }
        }
        self.equippedByType = intMap
        var metaIntMap: [Int: ItemSocketMeta] = [:]
        if let savedMeta = snap.equippedMetaByType {
            for (k, v) in savedMeta {
                if let ik = Int(k) {
                    metaIntMap[ik] = v
                }
            }
        }
        self.equippedMetaByType = metaIntMap
        self.bagEntries = snap.bagEntries.filter { catalogById[$0.itemId] != nil }
        self.chestEntries = (snap.chestEntries ?? []).filter { catalogById[$0.itemId] != nil }
        self.showHatOverHair = snap.showHatOverHair ?? false
        self.hideLobbyIcons = snap.hideLobbyIcons ?? false
        self.currentZone = max(0, min(9, snap.currentZone ?? 0))
        self.lowGraphicsMode = snap.lowGraphicsMode ?? false
        self.soundEnabled = snap.soundEnabled ?? true
        self.effectsEnabled = snap.effectsEnabled ?? true
        self.acceptPKInvites = snap.acceptPKInvites ?? true
        self.guaranteedRound = max(1, snap.guaranteedRound ?? 1)
        self.guaranteedClaimedIds = snap.guaranteedClaimedIds ?? []
        self.dailyQuests = (snap.dailyQuests?.isEmpty == false) ? snap.dailyQuests! : Self.makeDefaultDailyQuests()
        self.passState = snap.passState ?? Self.makeDefaultPassState()
        self.spyStarterGranted = true
        self.lastDailyResetDay = snap.lastDailyResetDay ?? Self.currentDayStamp()
        self.lastDrillDay = snap.lastDrillDay ?? Self.currentDayStamp()
        self.drillsDoneToday = (self.lastDrillDay == Self.currentDayStamp()) ? max(0, snap.drillsDoneToday ?? 0) : 0
        self.lobbyThemeMode = max(0, min(4, snap.lobbyThemeMode ?? 0))
        self.totalMatches = max(0, snap.totalMatches ?? 0)
        self.totalWins = max(0, snap.totalWins ?? 0)
        self.totalKills = max(0, snap.totalKills ?? 0)
        self.totalDeaths = max(0, snap.totalDeaths ?? 0)
        // Chuẩn hóa ngăn Balo (liên kết trực tiếp bagEntryId, tự phục hồi bản cũ chưa có bagEntryId)
        var normalizedSlots: [CombatBaloSlot] = []
        var countsById: [Int: Int] = [:]
        for oldSlot in (snap.combatBaloSlots ?? []) {
            guard let def = catalogById[oldSlot.itemId] else { continue }
            let isGun = (def.itype == 5 && !def.isFullBodySkin)
            let maxMatch: Int
            if def.isPackableBattleItem, let spec = CombatItemRegistry.spec(for: def.id) {
                maxMatch = spec.maxPerMatch
            } else if isGun {
                maxMatch = 1
            } else {
                continue
            }

            if let existingId = oldSlot.bagEntryId,
               self.bagEntries.contains(where: { $0.id == existingId }) {
                let cur = countsById[def.id] ?? 0
                if cur < maxMatch {
                    normalizedSlots.append(CombatBaloSlot(id: oldSlot.id, itemId: def.id, quantity: 1, bagEntryId: existingId))
                    countsById[def.id] = cur + 1
                }
            } else {
                let linkedId: UUID
                if def.stackable, let bIdx = self.bagEntries.firstIndex(where: { $0.itemId == def.id }) {
                    self.bagEntries[bIdx].quantity += max(1, oldSlot.quantity)
                    linkedId = self.bagEntries[bIdx].id
                } else {
                    let restored = BagItemEntry(itemId: def.id, quantity: max(1, oldSlot.quantity))
                    self.bagEntries.append(restored)
                    linkedId = restored.id
                }
                let cur = countsById[def.id] ?? 0
                if cur < maxMatch {
                    normalizedSlots.append(CombatBaloSlot(itemId: def.id, quantity: 1, bagEntryId: linkedId))
                    countsById[def.id] = cur + 1
                }
            }
        }
        self.combatBaloSlots = normalizedSlots
        let now = Date().timeIntervalSince1970
        let cutoff = now - Self.trashRetentionSec
        self.trashEntries = Array(
            (snap.trashEntries ?? [])
                .filter { catalogById[$0.itemId] != nil && $0.deletedAt >= cutoff }
                .prefix(Self.maxTrashEntries)
        )
        self.expBoostUntilTimestamp = snap.expBoostUntilTimestamp ?? 0.0
        self.exp5BoostUntilTimestamp = snap.exp5BoostUntilTimestamp ?? 0.0
        self.afkHoursBank = max(0, snap.afkHoursBank ?? 0)
        self.customPlayerName = snap.customPlayerName ?? ""
        self.exclusiveAnnouncement = snap.exclusiveAnnouncement ?? ""
        self.testBoostV62Applied = snap.testBoostV62Applied ?? false
        trimExcessCombatBaloSlots()
        if let savedPts = snap.potentialPoints {
            self.potentialPoints = max(0, savedPts)
        } else {
            self.potentialPoints = Self.defaultPotentialPoints
        }
        if let savedAlloc = snap.allocatedPotential, savedAlloc.count == Self.potentialSpecs.count {
            self.allocatedPotential = savedAlloc.map { max(0, $0) }
        } else {
            self.allocatedPotential = Array(repeating: 0, count: Self.potentialSpecs.count)
        }
        return true
    }

    static func formatCurrency(_ value: Int) -> String {
        let s = String(max(0, value))
        var out = ""
        let chars = Array(s)
        for (i, ch) in chars.enumerated() {
            if i > 0 && (chars.count - i) % 3 == 0 {
                out.append(".")
            }
            out.append(ch)
        }
        return out
    }
}

// MARK: - Packaged Binary Asset Store (pack_core.bin + pack_cyber.bin + pack_shop.bin)

final class Army3AssetStore {
    static let shared = Army3AssetStore()

    private static let gunFallbackAnglesDeg: [Double] = [0.0, -22.5, -45.0, -67.5, -90.0, 22.5, 45.0]
    private static let gunFallbackCenterX1: [(CGFloat, CGFloat)] = [
        (23.9, 5.9), (22.9, 10.9), (18.9, 14.7), (10.2, 20.2), (5.1, 18.2), (23.2, 11.9), (20.0, 20.8)
    ]

    let data: ClassicRigBundle?
    let battleMaps: [BattleMapDef]
    private let packedAssets: [String: Data]
    private let bigSheets: [CGImage?]
    private var iconCache: [Int: UIImage] = [:]
    private var uiImageCache: [String: UIImage] = [:]
    private var lobbyImageCache: [String: UIImage] = [:]
    private var tetImageCache: [String: UIImage] = [:]
    private var battleImageCache: [String: UIImage] = [:]
    private var npcImageCache: [String: UIImage] = [:]
    private var npcSplitCache: [String: (upper: UIImage, lower: UIImage, splitY: Int)] = [:]
    private var fxFramesCache: [String: [UIImage]] = [:]
    private var tileSheetCache: [String: [UIImage]] = [:]
    private var iconGlowCache: [Int: UIImage] = [:]
    private var fullBodySkinCache: [String: FullBodySkinFrames] = [:]
    private var bananaAssetsCache: BananaProjectileAssets? = nil
    private var bananaAssetsLoaded: Bool = false
    private let lock = NSLock()

    private init() {
        var loaded: ClassicRigBundle? = nil
        if let url = Self.resourceURL(subpath: "GameData/army3_data.json"),
           let raw = try? Data(contentsOf: url) {
            loaded = try? JSONDecoder().decode(ClassicRigBundle.self, from: raw)
        }
        self.data = loaded

        if let mUrl = Self.resourceURL(subpath: "GameData/battle_maps.json"),
           let mRaw = try? Data(contentsOf: mUrl),
           let catalog = try? JSONDecoder().decode(BattleMapsCatalog.self, from: mRaw) {
            self.battleMaps = catalog.maps
        } else {
            self.battleMaps = []
        }

        var index: [String: Data] = [:]
        Self.loadPack(named: "pack_core.bin", into: &index)
        Self.loadPack(named: "pack_cyber.bin", into: &index)
        Self.loadPack(named: "pack_shop.bin", into: &index)
        Self.loadPack(named: "pack_tet.bin", into: &index)
        Self.loadPack(named: "pack_battle.bin", into: &index)
        self.packedAssets = index

        var sheets: [CGImage?] = []
        for idx in 0..<5 {
            if let raw = index["sheets/Big\(idx).png"],
               let ui = UIImage(data: raw),
               let cg = ui.cgImage {
                sheets.append(cg)
            } else {
                sheets.append(nil)
            }
        }
        self.bigSheets = sheets
    }

    private static func readUInt32LE(_ data: Data, at offset: Int) -> UInt32 {
        let b0 = UInt32(data[offset])
        let b1 = UInt32(data[offset + 1]) << 8
        let b2 = UInt32(data[offset + 2]) << 16
        let b3 = UInt32(data[offset + 3]) << 24
        return b0 | b1 | b2 | b3
    }

    private static func loadPack(named filename: String, into dict: inout [String: Data]) {
        guard let url = Self.resourceURL(subpath: "GameData/\(filename)"),
              let raw = try? Data(contentsOf: url),
              raw.count >= 8 else {
            return
        }
        guard raw[0] == 0x41, raw[1] == 0x33, raw[2] == 0x50, raw[3] == 0x4B else {
            return
        }
        let count = Int(readUInt32LE(raw, at: 4))
        var offset = 8
        for _ in 0..<count {
            guard offset + 4 <= raw.count else { break }
            let nameLen = Int(readUInt32LE(raw, at: offset))
            offset += 4
            guard offset + nameLen + 4 <= raw.count else { break }
            let nameData = raw.subdata(in: offset..<(offset + nameLen))
            offset += nameLen
            let dataLen = Int(readUInt32LE(raw, at: offset))
            offset += 4
            guard offset + dataLen <= raw.count else { break }
            if let key = String(data: nameData, encoding: .utf8) {
                dict[key] = raw.subdata(in: offset..<(offset + dataLen))
            }
            offset += dataLen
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

    func uiImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = uiImageCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets["ui/\(filename)"],
              let img = UIImage(data: raw) else {
            return nil
        }

        lock.lock()
        uiImageCache[filename] = img
        lock.unlock()
        return img
    }

    func lobbyImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = lobbyImageCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets["lobby/\(filename)"],
              let img = UIImage(data: raw) else {
            return nil
        }

        lock.lock()
        lobbyImageCache[filename] = img
        lock.unlock()
        return img
    }

    func tetImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = tetImageCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets["tet/\(filename)"],
              let img = UIImage(data: raw) else {
            return nil
        }

        lock.lock()
        tetImageCache[filename] = img
        lock.unlock()
        return img
    }

    func tetMapTiles(suffix: String) -> [UIImage] {
        let key = "tet_map_t4\(suffix).png"
        lock.lock()
        if let cached = tileSheetCache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let ui = tetImage(named: "map_t4\(suffix).png") ?? tetImage(named: "map_t4.png"),
              let cg = ui.cgImage else {
            return []
        }
        let tileSize = cg.width
        let count = cg.height / max(1, tileSize)
        var tiles: [UIImage] = []
        tiles.reserveCapacity(count)
        for i in 0..<count {
            let rect = CGRect(x: 0, y: i * tileSize, width: tileSize, height: tileSize)
            if let sub = cg.cropping(to: rect) {
                tiles.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
            }
        }
        lock.lock()
        tileSheetCache[key] = tiles
        lock.unlock()
        return tiles
    }

    func battleImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = battleImageCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets["battle/\(filename)"],
              let img = UIImage(data: raw) else {
            return nil
        }

        lock.lock()
        battleImageCache[filename] = img
        lock.unlock()
        return img
    }

    func battleEffectFrames(named filename: String, count: Int) -> [UIImage] {
        let key = "batfx_\(filename)_\(count)"
        lock.lock()
        if let cached = fxFramesCache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let img = battleImage(named: filename),
              let cg = img.cgImage,
              count > 0 else {
            return []
        }
        let fw = cg.width
        let fh = cg.height / count
        guard fw > 0, fh > 0 else { return [] }
        var frames: [UIImage] = []
        frames.reserveCapacity(count)
        for i in 0..<count {
            let rect = CGRect(x: 0, y: i * fh, width: fw, height: fh)
            if let sub = cg.cropping(to: rect) {
                frames.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
            }
        }
        lock.lock()
        fxFramesCache[key] = frames
        lock.unlock()
        return frames
    }

    /// Icon quân hàm trên đầu nhân vật (hỗ trợ 20 frame động cho Thống soái 7170, Tổng tư lệnh 7130, Tối cao 7150 + tự lùi bậc gần nhất nếu thiếu cache)
    func rankIconImage(forIconId iconId: Int, nowMs: Int) -> UIImage? {
        if iconId == 7130 || iconId == 7150 || iconId == 7170 {
            let step = (abs(nowMs) / 85) % 20
            if let anim = spriteImage(forIconId: iconId + step) {
                return anim
            }
        }
        if let direct = spriteImage(forIconId: iconId) {
            return direct
        }
        // Fallback cho các icon bậc nhỏ chưa có trong cache về bậc gần nhất cùng dải
        let fallbackMap: [Int: Int] = [
            1248: 1253, 1249: 1253, 1250: 1254, 1251: 1255, 1252: 1256,
            1277: 1276, 1280: 1279, 1284: 1283, 1285: 1286, 1287: 1286,
            1289: 1288, 1290: 1288, 1291: 1292
        ]
        if let fb = fallbackMap[iconId], let img = spriteImage(forIconId: fb) {
            return img
        }
        return spriteImage(forIconId: 1300)
    }

    func npcImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = npcImageCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets["npc/\(filename)"],
              let img = UIImage(data: raw) else {
            return nil
        }

        lock.lock()
        npcImageCache[filename] = img
        lock.unlock()
        return img
    }

    func npcSplitSprite(named filename: String) -> (upper: UIImage, lower: UIImage, splitY: Int)? {
        lock.lock()
        if let cached = npcSplitCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let img = npcImage(named: filename),
              let cg = img.cgImage else {
            return nil
        }
        let w = cg.width
        let h = cg.height
        let splitY = max(1, min(h - 1, (h * 7) / 10))
        guard let upCg = cg.cropping(to: CGRect(x: 0, y: 0, width: w, height: splitY)),
              let lowCg = cg.cropping(to: CGRect(x: 0, y: splitY, width: w, height: h - splitY)) else {
            return nil
        }
        let pair = (
            upper: UIImage(cgImage: upCg, scale: 1.0, orientation: .up),
            lower: UIImage(cgImage: lowCg, scale: 1.0, orientation: .up),
            splitY: splitY
        )

        lock.lock()
        npcSplitCache[filename] = pair
        lock.unlock()
        return pair
    }

    func mapTiles(sheetName: String) -> [UIImage] {
        lock.lock()
        if let cached = tileSheetCache[sheetName] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let ui = lobbyImage(named: sheetName),
              let cg = ui.cgImage else {
            return []
        }

        let tileSize = cg.width
        let count = cg.height / max(1, tileSize)
        var tiles: [UIImage] = []
        tiles.reserveCapacity(count)
        for i in 0..<count {
            let rect = CGRect(x: 0, y: i * tileSize, width: tileSize, height: tileSize)
            if let sub = cg.cropping(to: rect) {
                tiles.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
            }
        }

        lock.lock()
        tileSheetCache[sheetName] = tiles
        lock.unlock()
        return tiles
    }

    func packedEffectFrames(packedKey: String, count: Int) -> [UIImage] {
        let key = "pk_\(packedKey)_\(count)"
        lock.lock()
        if let cached = fxFramesCache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets[packedKey],
              let img = UIImage(data: raw),
              let cg = img.cgImage,
              count > 0 else {
            return []
        }
        let fw = cg.width
        let fh = cg.height / count
        guard fw > 0, fh > 0 else { return [] }

        var frames: [UIImage] = []
        frames.reserveCapacity(count)
        if count == 1 {
            frames.append(img)
        } else {
            for i in 0..<count {
                let rect = CGRect(x: 0, y: i * fh, width: fw, height: fh)
                if let sub = cg.cropping(to: rect) {
                    frames.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
                }
            }
        }
        lock.lock()
        fxFramesCache[key] = frames
        lock.unlock()
        return frames
    }

    func effectFrames(named filename: String, count: Int) -> [UIImage] {
        let key = "\(filename)_\(count)"
        lock.lock()
        if let cached = fxFramesCache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let img = lobbyImage(named: filename),
              let cg = img.cgImage,
              count > 0 else {
            return []
        }

        let fw = cg.width
        let fh = cg.height / count
        guard fw > 0, fh > 0 else { return [] }

        var frames: [UIImage] = []
        frames.reserveCapacity(count)
        for i in 0..<count {
            let rect = CGRect(x: 0, y: i * fh, width: fw, height: fh)
            if let sub = cg.cropping(to: rect) {
                frames.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
            }
        }

        lock.lock()
        fxFramesCache[key] = frames
        lock.unlock()
        return frames
    }

    private static let celestialAnimatedBaseIds: Set<Int> = [
        9700, 9716, 9732, 9748, 9764,             // 5 Ngọc XI (8 frame/viên)
        9812, 9828, 9844, 9860, 9876, 9892,       // 6 Đá vô cực (8 frame/viên)
        7194, 7230, 7238, 7246, 7268, 7534,       // Linh kiện Cơ khí lưu động (8 frame)
        7900, 7910, 7920, 8320, 8336, 9151, 9159, 9780, 9796, 17599 // Rương & Linh kiện (8 frame)
    ]

    /// Hỗ trợ ảnh động 8 frame cho Đá thiên hà (8000..<8320), Ngọc XI và Đá vô cực
    func isAnimatedGalaxyStone(_ iconId: Int) -> Bool {
        (iconId >= 8000 && iconId < 8320 && (iconId - 8000) % 8 == 0)
            || Self.celestialAnimatedBaseIds.contains(iconId)
    }

    func animatedIconId(for baseIconId: Int, nowMs: Int) -> Int {
        if isAnimatedGalaxyStone(baseIconId) {
            let step = (abs(nowMs) / 110) % 8
            let candidate = baseIconId + step
            if packedAssets["small/\(candidate).png"] != nil {
                return candidate
            }
        }
        return baseIconId
    }

    /// Lớp phát sáng rời của icon vật phẩm đặc biệt (vd: small/4941_glow.png cho Skin Khỉ Vàng).
    func itemGlowImage(forIconId iconId: Int) -> UIImage? {
        lock.lock()
        if let cached = iconGlowCache[iconId] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets["small/\(iconId)_glow.png"],
              let img = UIImage(data: raw) else {
            return nil
        }

        lock.lock()
        iconGlowCache[iconId] = img
        lock.unlock()
        return img
    }

    /// Cắt bộ sprite biến hình toàn thân chuẩn 4 cột x 3 hàng (skins/<id>_base.png + skins/<id>_glow.png).
    func fullBodySkinFrames(skinId: String) -> FullBodySkinFrames? {
        lock.lock()
        if let cached = fullBodySkinCache[skinId] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let rawBase = packedAssets["skins/\(skinId)_base.png"],
              let uiBase = UIImage(data: rawBase),
              let cgBase = uiBase.cgImage else {
            return nil
        }

        let cgGlow: CGImage?
        if let rawGlow = packedAssets["skins/\(skinId)_glow.png"],
           let uiGlow = UIImage(data: rawGlow) {
            cgGlow = uiGlow.cgImage
        } else {
            cgGlow = nil
        }

        let rows = 3
        let approxCellH = max(1, cgBase.height / rows)
        let cols = max(1, Int((Double(cgBase.width) / Double(approxCellH)).rounded()))
        let cellW = cgBase.width / cols
        let cellH = cgBase.height / rows
        guard cellW > 0, cellH > 0 else { return nil }

        var baseRows: [[UIImage]] = []
        var glowRows: [[UIImage]] = []
        for r in 0..<rows {
            var bRow: [UIImage] = []
            var gRow: [UIImage] = []
            for c in 0..<cols {
                let rect = CGRect(x: c * cellW, y: r * cellH, width: cellW, height: cellH)
                if let bSub = cgBase.cropping(to: rect) {
                    bRow.append(UIImage(cgImage: bSub, scale: 1.0, orientation: .up))
                }
                if let cgG = cgGlow,
                   rect.maxX <= CGFloat(cgG.width),
                   rect.maxY <= CGFloat(cgG.height),
                   let gSub = cgG.cropping(to: rect) {
                    gRow.append(UIImage(cgImage: gSub, scale: 1.0, orientation: .up))
                }
            }
            baseRows.append(bRow)
            glowRows.append(gRow)
        }

        // Cắt thêm 16 khung tia điện rò rỉ nhảy điểm ngẫu nhiên (skins/<id>_leak_16f.png)
        var leakSparks: [UIImage] = []
        if let rawLeak = packedAssets["skins/\(skinId)_leak_16f.png"],
           let uiLeak = UIImage(data: rawLeak),
           let cgLeak = uiLeak.cgImage {
            let lCellH = max(1, cgLeak.height)
            let lCols = max(1, Int((Double(cgLeak.width) / Double(lCellH)).rounded()))
            let lCellW = cgLeak.width / lCols
            if lCellW > 0 {
                leakSparks.reserveCapacity(lCols)
                for i in 0..<lCols {
                    let lRect = CGRect(x: i * lCellW, y: 0, width: lCellW, height: lCellH)
                    if let sub = cgLeak.cropping(to: lRect) {
                        leakSparks.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
                    }
                }
            }
        }

        // Cắt 3 biến thể x 8 cột tia điện trên chuối cầm tay & phóng đầu ngón tay (skins/<id>_throw_snap.png)
        var throwSnapVariants: [[UIImage]] = []
        if let rawSnap = packedAssets["skins/\(skinId)_throw_snap.png"],
           let uiSnap = UIImage(data: rawSnap),
           let cgSnap = uiSnap.cgImage {
            let sCellW = cgSnap.width / cols
            let sRows = max(1, Int((Double(cgSnap.height) / Double(max(1, sCellW))).rounded()))
            let sCellH = cgSnap.height / sRows
            if sCellW > 0 && sCellH > 0 {
                for r in 0..<sRows {
                    var sRow: [UIImage] = []
                    for c in 0..<cols {
                        let sRect = CGRect(x: c * sCellW, y: r * sCellH, width: sCellW, height: sCellH)
                        if let sub = cgSnap.cropping(to: sRect) {
                            sRow.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
                        }
                    }
                    if !sRow.isEmpty {
                        throwSnapVariants.append(sRow)
                    }
                }
            }
        }

        let bundle = FullBodySkinFrames(
            baseRows: baseRows,
            glowRows: glowRows,
            leakSparks: leakSparks,
            throwSnapVariants: throwSnapVariants
        )
        lock.lock()
        fullBodySkinCache[skinId] = bundle
        lock.unlock()
        return bundle
    }

    private func sliceHorizontalStrip(packedKey: String, expectedCols: Int? = nil) -> [UIImage] {
        guard let raw = packedAssets[packedKey],
              let ui = UIImage(data: raw),
              let cg = ui.cgImage else {
            return []
        }
        let fh = max(1, cg.height)
        let cols = expectedCols ?? max(1, Int((Double(cg.width) / Double(fh)).rounded()))
        let fw = cg.width / max(1, cols)
        guard fw > 0 else { return [] }
        var out: [UIImage] = []
        out.reserveCapacity(cols)
        for i in 0..<cols {
            let rect = CGRect(x: i * fw, y: 0, width: fw, height: fh)
            if let sub = cg.cropping(to: rect) {
                out.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
            }
        }
        return out
    }

    /// Bộ sprite đạn chuối xoay 360°, 12 khung tia rò điện nhảy điểm trên chuối & 8 khung nổ sét tím.
    func bananaProjectileAssets() -> BananaProjectileAssets? {
        lock.lock()
        if bananaAssetsLoaded {
            let cached = bananaAssetsCache
            lock.unlock()
            return cached
        }
        lock.unlock()

        let spin = sliceHorizontalStrip(packedKey: "skins/banana_bullet_base.png", expectedCols: 8)
        let leak = sliceHorizontalStrip(packedKey: "skins/banana_leak_12f.png", expectedCols: 12)
        let impact = sliceHorizontalStrip(packedKey: "skins/banana_impact_vfx.png", expectedCols: 8)
        let result: BananaProjectileAssets? = spin.isEmpty ? nil : BananaProjectileAssets(
            spinFrames: spin,
            leakFrames: leak,
            impactFrames: impact
        )

        lock.lock()
        bananaAssetsCache = result
        bananaAssetsLoaded = true
        lock.unlock()
        return result
    }

    /// Tra thống nhất cả Big0..Big4 (dataImage) lẫn 4Small* trong pack_shop.bin.
    func spriteImage(forIconId iconId: Int) -> UIImage? {
        lock.lock()
        if let cached = iconCache[iconId] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        if let data = data,
           let rectInfo = data.images[String(iconId)],
           rectInfo.count == 5 {
            let bid = rectInfo[0]
            let x1 = rectInfo[1]
            let y1 = rectInfo[2]
            let w1 = rectInfo[3]
            let h1 = rectInfo[4]
            let z = data.zoom

            if bid >= 0, bid < bigSheets.count, let sheet = bigSheets[bid] {
                let cropRect = CGRect(x: x1 * z, y: y1 * z, width: w1 * z, height: h1 * z)
                if cropRect.maxX <= CGFloat(sheet.width),
                   cropRect.maxY <= CGFloat(sheet.height),
                   let cropped = sheet.cropping(to: cropRect) {
                    let img = UIImage(cgImage: cropped, scale: 1.0, orientation: .up)
                    lock.lock()
                    iconCache[iconId] = img
                    lock.unlock()
                    return img
                }
            }
        }

        if let raw = packedAssets["small/\(iconId).png"],
           let img = UIImage(data: raw) {
            lock.lock()
            iconCache[iconId] = img
            lock.unlock()
            return img
        }

        return nil
    }

    /// Z-Order & quy tắc Tóc/Nón chuẩn 100% Mobi Army 3 ($ias::$RLY):
    /// S3 (Súng) -> S5 (Balo) -> [Nếu còn Tóc: vẽ Tóc, ẨN Nón | Nếu đã Tháo Tóc: vẽ Đầu trọc part 59 + Nón] -> S1 (Quần) -> S2 (Áo/Tay)
    private static let animatedHairFrames: [Int: [Int]] = [:]

    func resolveLayers(cf: Int, loadout: ArmyClassicLoadout, elapsedTime: Double = 0.0) -> [ArmySpriteLayer] {
        guard let data = data, !data.charInfo.isEmpty else { return [] }
        let safeCf = max(0, min(cf, data.charInfo.count - 1))
        let frameSlots = data.charInfo[safeCf]
        let pids = loadout.resolvedParts(using: data)
        let z = CGFloat(data.zoom)

        var drawPlan: [(slot: Int, partId: Int)] = []
        if let skinParts = loadout.skinPartsOverride {
            if let gunPid = skinParts.gunPartId {
                drawPlan.append((3, gunPid))
            }
            if let bagPid = skinParts.bagPartId {
                drawPlan.append((5, bagPid))
            }
            if let headPid = skinParts.headPartId {
                drawPlan.append((0, headPid))
            }
            drawPlan.append((1, skinParts.legPartId))
            drawPlan.append((2, skinParts.bodyPartId))
        } else {
            drawPlan.append((3, pids.gun))
            if let bagPid = pids.bag {
                drawPlan.append((5, bagPid))
            }
            if let hairPid = pids.hair {
                drawPlan.append((0, hairPid))
            } else {
                drawPlan.append((0, data.baldHeadPartId))
                if let hatPid = pids.hat {
                    drawPlan.append((4, hatPid))
                }
            }
            drawPlan.append((1, pids.leg))
            drawPlan.append((2, pids.body))
        }

        var layers: [ArmySpriteLayer] = []
        layers.reserveCapacity(drawPlan.count)

        for entry in drawPlan {
            guard entry.slot >= 0, entry.slot < frameSlots.count else { continue }
            let slotMeta = frameSlots[entry.slot]
            guard slotMeta.count == 3 else { continue }
            let piIdx = slotMeta[0]
            let cDx = slotMeta[1]
            let cDy = slotMeta[2]

            guard let part = data.parts[String(entry.partId)],
                  piIdx >= 0, piIdx < part.pi.count else { continue }
            let piItem = part.pi[piIdx]
            guard piItem.count == 3 else { continue }

            var iconId = piItem[0]
            if entry.slot == 0,
               let animSeq = Self.animatedHairFrames[entry.partId],
               !animSeq.isEmpty {
                let frameIdx = Int(max(0.0, elapsedTime) * 8.5) % animSeq.count
                iconId = animSeq[frameIdx]
            }
            let pDx = piItem[1]
            let pDy = piItem[2]

            if let img = spriteImage(forIconId: iconId) {
                layers.append(
                    ArmySpriteLayer(
                        image: img,
                        dx: CGFloat(cDx + pDx) * z,
                        dy: CGFloat(cDy + pDy) * z,
                        slot: entry.slot
                    )
                )
            } else if entry.slot == 3,
                      let basePi = part.pi.first, basePi.count == 3,
                      let baseImg = spriteImage(forIconId: basePi[0]) {
                let safeIdx = max(0, min(piIdx, Self.gunFallbackAnglesDeg.count - 1))
                let refC = Self.gunFallbackCenterX1[safeIdx]
                layers.append(
                    ArmySpriteLayer(
                        image: baseImg,
                        dx: (CGFloat(cDx) + refC.0) * z,
                        dy: (CGFloat(cDy) + refC.1) * z,
                        rotationDeg: Self.gunFallbackAnglesDeg[safeIdx],
                        useCenterAnchor: true,
                        slot: entry.slot
                    )
                )
            } else {
                var resolvedWalkFallback = false
                if entry.slot == 1 && (6...9).contains(piIdx) {
                    let mappedIdx: Int
                    switch piIdx {
                    case 6: mappedIdx = 0
                    case 7: mappedIdx = 2
                    case 8: mappedIdx = 1
                    default: mappedIdx = 3
                    }
                    if mappedIdx < part.pi.count {
                        let alt = part.pi[mappedIdx]
                        if alt.count == 3 && alt[0] != 0, let fallbackImg = spriteImage(forIconId: alt[0]) {
                            layers.append(
                                ArmySpriteLayer(
                                    image: fallbackImg,
                                    dx: CGFloat(cDx + alt[1]) * z,
                                    dy: CGFloat(cDy + alt[2]) * z,
                                    slot: entry.slot
                                )
                            )
                            resolvedWalkFallback = true
                        }
                    }
                }
                if !resolvedWalkFallback {
                    for alt in part.pi where alt.count == 3 && alt[0] != 0 {
                        if let fallbackImg = spriteImage(forIconId: alt[0]) {
                            layers.append(
                                ArmySpriteLayer(
                                    image: fallbackImg,
                                    dx: CGFloat(cDx + alt[1]) * z,
                                    dy: CGFloat(cDy + alt[2]) * z,
                                    slot: entry.slot
                                )
                            )
                            break
                        }
                    }
                }
            }
        }
        return layers
    }
}

// MARK: - Authentic 30-Frame Preview Animation Sequencer

struct ArmyTimedFrame {
    let cf: Int
    let durationSec: Double
}

struct ArmyPreviewSequencer {
    let frames: [ArmyTimedFrame]
    let totalDuration: Double

    static let classicShowcase: ArmyPreviewSequencer = {
        var seq: [ArmyTimedFrame] = []
        func addIdle(_ cycles: Int) {
            for _ in 0..<cycles {
                seq.append(ArmyTimedFrame(cf: 0, durationSec: 0.16))
                seq.append(ArmyTimedFrame(cf: 1, durationSec: 0.20))
            }
        }
        addIdle(3)
        for cf in [17, 16, 11, 12, 13, 14, 15] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.055))
        }
        seq.append(ArmyTimedFrame(cf: 27, durationSec: 0.070))
        seq.append(ArmyTimedFrame(cf: 15, durationSec: 0.050))
        seq.append(ArmyTimedFrame(cf: 13, durationSec: 0.050))
        seq.append(ArmyTimedFrame(cf: 25, durationSec: 0.070))
        seq.append(ArmyTimedFrame(cf: 11, durationSec: 0.055))
        seq.append(ArmyTimedFrame(cf: 23, durationSec: 0.070))
        addIdle(3)
        for cf in [10, 9, 8, 7] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.020))
        }
        for _ in 0..<4 {
            for cf in [2, 3, 4, 5, 6] {
                seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.052))
            }
        }
        for cf in [7, 8, 9, 10] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.020))
        }
        addIdle(2)
        return ArmyPreviewSequencer(frames: seq)
    }()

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
