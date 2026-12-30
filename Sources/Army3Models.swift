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

    var requiredLevel: Int {
        if let lv = reqLevel, lv > 0 { return lv }
        if itype == 5 {
            switch tier {
            case 2: return 10
            case 3: return 20
            case 4: return 30
            case 5: return 40
            case 6: return 50
            default: return 1
            }
        }
        return 1
    }

    var statSummaryLines: [String] {
        // Ngọc thường I..V (299..323) — chuẩn 100% bản gốc ($hsr::$tBo + video)
        if itype == 12 && (299...323).contains(id) {
            let pct = max(1, min(tier, 10))
            if name.contains("Hồng ngọc") { return ["HP +\(pct)%"] }
            if name.contains("Lam ngọc") { return ["Giáp +\(pct)%"] }
            if name.contains("Hoàng ngọc") { return ["May mắn +\(pct)%"] }
            if name.contains("Lục bảo") { return ["Đồng đội +\(pct)%"] }
            if name.contains("Thạch anh") { return ["Tấn công +\(pct)%"] }
        }
        // Đá thiên hà V..VI (543..550) — chuẩn mô tả dataItem
        if itype == 12 && (543...550).contains(id) {
            let pct = (id >= 547) ? 6 : 5
            if name.contains("Lưu Tinh") { return ["Giảm thời gian nạp đạn \(pct)%"] }
            if name.contains("Phá Quân") { return ["Xuyên giáp \(pct)%"] }
            if name.contains("Huyết Nguyệt") { return ["Hút máu \(pct)% sát thương gây ra"] }
            if name.contains("Phượng Hoàng") { return ["Hồi \(pct)% sát thương nhận vào"] }
        }
        // Vũ khí (itype == 5)
        if itype == 5 {
            let baseDmg: Int
            let bullets: Int
            let reload: Int
            let lower = name.lowercased()
            if lower.contains("k98") || lower.contains("garand") || lower.contains("carbine") || lower.contains("dragunov") || lower.contains("mg36") {
                baseDmg = 125; bullets = 2; reload = 250
            } else if lower.contains("mg42") || lower.contains("mg60") || lower.contains("m134") || lower.contains("vulcan") || lower.contains("xm196") || lower.contains("m61") {
                baseDmg = 70; bullets = 3; reload = 350
            } else if lower.contains("chuối") {
                baseDmg = 140; bullets = 2; reload = 280
            } else if lower.contains("flint") || lower.contains("rm-870") || lower.contains("leone") || lower.contains("gp-30") || lower.contains("m1216") {
                baseDmg = 110; bullets = 3; reload = 300
            } else if lower.contains("cối") || lower.contains("rocket") {
                baseDmg = 260; bullets = 1; reload = 290
            } else if lower.contains("gà") {
                baseDmg = 155; bullets = 2; reload = 270
            } else if lower.contains("rìu") || lower.contains("apache") {
                baseDmg = 240; bullets = 1; reload = 260
            } else if lower.contains("boomerang") {
                baseDmg = 210; bullets = 1; reload = 240
            } else if lower.contains("lazer") {
                baseDmg = 250; bullets = 1; reload = 280
            } else {
                baseDmg = 280; bullets = 1; reload = 280
            }
            let scaledDmg = baseDmg + max(0, tier - 1) * 45
            return [
                "Tấn công +\(scaledDmg)",
                "Đạn: \(bullets)  ·  Thời gian nạp đạn: \(reload)"
            ]
        }
        // Balo (itype == 4): tăng ngăn chứa theo bậc
        if itype == 4 {
            let t = max(1, tier)
            return ["Ngăn chứa +\(t + 1)"]
        }
        // Quần / Áo / Nón (itype 1..3): chuẩn theo mô tả bộ gốc dataItem
        if (1...3).contains(itype) {
            let t = max(1, tier)
            let upper = name.uppercased()
            if upper.contains("SWAT") {
                return t == 1 ? ["HP +100"] : ["HP +\(t * 100)", "Giáp +\((t - 1) * 5)"]
            } else if upper.contains("SAS") {
                return t == 1 ? ["Tấn công +10"] : ["Tấn công +\(t * 10)", "HP +\((t - 1) * 60)"]
            } else if upper.contains("SEAL") {
                return t == 1 ? ["Giáp +10"] : ["Giáp +\(t * 10)", "HP +\((t - 1) * 60)"]
            } else if upper.contains("DELTA") {
                return t == 1 ? ["May mắn +15"] : ["May mắn +\(t * 15)", "Tấn công +\((t - 1) * 8)"]
            } else if upper.contains("CYBER") {
                return t == 1 ? ["Đồng đội +15"] : ["Đồng đội +\(t * 15)", "Tốc độ +\((t - 1) * 5)"]
            }
        }
        return []
    }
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
}

struct ArmyClassicLoadout: Equatable {
    var hairIndex: Int
    var outfitIndex: Int
    var weaponIndex: Int

    // True khi người chơi bấm "Tháo ra" trên ô Tóc -> lộ đầu trọc (part 59) + Nón chuẩn $ias::$RLY
    var hairRemoved: Bool = false
    // True khi người chơi bấm "Tháo ra" trên ô Balo -> ẩn Balo chuẩn $ias::$RLY ($dyg == -1)
    var bagRemoved: Bool = false

    // Live overrides when equipping items from Hành trang in the lobby
    var overrideHairPartId: Int? = nil
    var overrideBodyPartId: Int? = nil
    var overrideLegPartId: Int? = nil
    var overrideHatPartId: Int? = nil
    var overrideBagPartId: Int? = nil
    var overrideGunPartId: Int? = nil

    static let defaultStarter = ArmyClassicLoadout(
        hairIndex: 3,    // Tóc lá cây
        outfitIndex: 0,  // SWAT
        weaponIndex: 0   // AT
    )

    func resolvedParts(using data: ClassicRigBundle) -> (hair: Int?, body: Int, leg: Int, hat: Int?, bag: Int?, gun: Int) {
        let h = data.hairs[max(0, min(hairIndex, data.hairs.count - 1))]
        let o = data.outfits[max(0, min(outfitIndex, data.outfits.count - 1))]
        let w = data.weapons[max(0, min(weaponIndex, data.weapons.count - 1))]
        let finalHair: Int? = hairRemoved ? nil : (overrideHairPartId ?? h.partId)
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
}

// MARK: - Player Inventory & Live Equipment Store (Quân nhu + Hành trang chuẩn gốc)

struct BagItemEntry: Codable, Identifiable, Equatable {
    let id: UUID
    let itemId: Int
    var quantity: Int

    init(id: UUID = UUID(), itemId: Int, quantity: Int = 1) {
        self.id = id
        self.itemId = itemId
        self.quantity = quantity
    }
}

struct EquippedSlotDisplay: Identifiable {
    let id: Int       // 0: Tóc, 1: Quần, 2: Áo, 3: Nón, 4: Balo, 5: Súng, 6: Huy chương
    let label: String
    let item: ShopItemDef?
}

struct PotentialStatSpec: Identifiable {
    let id: Int
    let name: String
    let iconFilename: String
    let baseValue: Int
    let stepPerPoint: Int
}

private struct InventorySaveSnapshot: Codable {
    let xu: Int
    let ngoc: Int
    let bagCapacity: Int
    let equippedByType: [String: Int]
    let bagEntries: [BagItemEntry]
    let potentialPoints: Int?
    let allocatedPotential: [Int]?
}

final class PlayerInventoryStore: ObservableObject {
    static let hiddenShopItemIds: Set<Int> = [295, 400, 401, 493, 504] // 5 súng biến hình 4x4 tạm ẩn chờ làm skin nguyên bộ
    static let defaultPotentialPoints: Int = 100
    static let potentialSpecs: [PotentialStatSpec] = [
        PotentialStatSpec(id: 0, name: "Sinh lực",  iconFilename: "stat_0.png", baseValue: 1000, stepPerPoint: 10),
        PotentialStatSpec(id: 1, name: "Phòng thủ", iconFilename: "stat_1.png", baseValue: 0,    stepPerPoint: 1),
        PotentialStatSpec(id: 2, name: "Tấn công",  iconFilename: "stat_2.png", baseValue: 0,    stepPerPoint: 1),
        PotentialStatSpec(id: 3, name: "May mắn",   iconFilename: "stat_3.png", baseValue: 0,    stepPerPoint: 1),
        PotentialStatSpec(id: 4, name: "Đồng đội",  iconFilename: "stat_4.png", baseValue: 0,    stepPerPoint: 1),
        PotentialStatSpec(id: 5, name: "Tốc độ",    iconFilename: "stat_5.png", baseValue: 0,    stepPerPoint: 1)
    ]

    @Published var xu: Int = 2_870_000
    @Published var ngoc: Int = 9_850
    @Published var bagCapacity: Int = 20 // Mặc định 20 ô hành trang tân thủ (mỗi Túi hành trang +5 ô, tối đa 200)
    @Published var equippedByType: [Int: Int] = [:] // itype (0..6) -> ShopItemDef.id
    @Published var bagEntries: [BagItemEntry] = []
    @Published var potentialPoints: Int = 100
    @Published var allocatedPotential: [Int] = [0, 0, 0, 0, 0, 0]
    @Published var loadout: ArmyClassicLoadout

    private let catalogById: [Int: ShopItemDef]
    private let saveKey: String

    init(playerName: String = "", initialLoadout: ArmyClassicLoadout) {
        self.loadout = initialLoadout
        let cleanName = playerName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        self.saveKey = "army3_v8_inv_\(cleanName.isEmpty ? "default" : cleanName)"

        let catalog = Army3AssetStore.shared.data?.shopCatalog ?? []
        var map: [Int: ShopItemDef] = [:]
        for item in catalog {
            map[item.id] = item
        }
        self.catalogById = map

        if loadSavedState() {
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
        if map[477] != nil { starterBag.append(BagItemEntry(itemId: 477, quantity: 5)) } // Túi hành trang
        if map[349] != nil { starterBag.append(BagItemEntry(itemId: 349, quantity: 3)) } // Búa chuyên dụng
        if map[220] != nil { starterBag.append(BagItemEntry(itemId: 220, quantity: 2)) } // Cứu thương
        self.bagEntries = starterBag
        applyOverridesToLoadout()
        saveState()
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
            return EquippedSlotDisplay(id: itype, label: label, item: item)
        }
    }

    func bagEntry(at slotIndex: Int) -> BagItemEntry? {
        guard slotIndex >= 0 && slotIndex < bagEntries.count else { return nil }
        return bagEntries[slotIndex]
    }

    @discardableResult
    func buy(_ item: ShopItemDef, quantity: Int = 1, useAltGem: Bool = false) -> String {
        let qty = max(1, min(quantity, 99))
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

        if payingGem {
            guard ngoc >= totalCost else {
                return "Không đủ ngọc để mua \(qty > 1 ? "\(qty) " : "")\(item.name)."
            }
            ngoc -= totalCost
        } else {
            guard xu >= totalCost else {
                return "Không đủ xu để mua \(qty > 1 ? "\(qty) " : "")\(item.name)."
            }
            xu -= totalCost
        }

        if item.stackable {
            if let idx = bagEntries.firstIndex(where: { $0.itemId == item.id }) {
                bagEntries[idx].quantity += qty
            } else {
                bagEntries.append(BagItemEntry(itemId: item.id, quantity: qty))
            }
        } else {
            for _ in 0..<qty {
                bagEntries.append(BagItemEntry(itemId: item.id, quantity: 1))
            }
        }

        saveState()
        return qty > 1 ? "Đã mua \(qty) \(item.name)!" : "Đã mua \(item.name)!"
    }

    /// Đổi trang bị từ Hành trang lên người (món cũ trả lại vào đúng ô Hành trang)
    @discardableResult
    func equip(entry: BagItemEntry) -> String {
        guard let item = catalogById[entry.itemId] else { return "" }
        guard (0...5).contains(item.itype), item.partId >= 0 else {
            return "\(item.name) dùng trong trận đấu hoặc nâng cấp."
        }
        guard let bagIdx = bagEntries.firstIndex(where: { $0.id == entry.id }) else { return "" }

        let oldEquippedId = equippedByType[item.itype]
        equippedByType[item.itype] = item.id

        bagEntries.remove(at: bagIdx)
        if let oldId = oldEquippedId, oldId != item.id {
            bagEntries.insert(BagItemEntry(itemId: oldId, quantity: 1), at: min(bagIdx, bagEntries.count))
        }

        applyOverridesToLoadout()
        saveState()

        if item.itype == 3 && equippedByType[0] != nil {
            return "Đã đội \(item.name) (tháo Tóc để hiển thị Nón)."
        }
        return "Đã trang bị \(item.name)!"
    }

    /// Chuẩn gốc Army 3 ($ias::$RLY): tháo được Tóc (ô 0 -> lộ đầu trọc + Nón) và Balo (ô 4 -> ẩn balo)
    @discardableResult
    func unequipHair() -> String {
        guard let hairId = equippedByType[0], let item = catalogById[hairId] else { return "" }
        guard bagEntries.count < bagCapacity else {
            return "Hành trang đã đầy, không thể tháo \(item.name)."
        }
        equippedByType.removeValue(forKey: 0)
        bagEntries.insert(BagItemEntry(itemId: hairId, quantity: 1), at: 0)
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
        equippedByType.removeValue(forKey: 4)
        bagEntries.insert(BagItemEntry(itemId: bagId, quantity: 1), at: 0)
        applyOverridesToLoadout()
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

        return "\(item.name) dùng trong trận đấu hoặc nâng cấp."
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

        let refund = max(1, item.isGem ? (item.price / 2) : (item.price * 4 / 10))
        if item.isGem {
            ngoc += refund
        } else {
            xu += refund
        }

        if bagEntries[idx].quantity > 1 {
            bagEntries[idx].quantity -= 1
        } else {
            bagEntries.remove(at: idx)
        }
        saveState()
        let unit = item.isGem ? "ngọc" : "xu"
        return "Đã bán \(item.name) (+\(Self.formatCurrency(refund)) \(unit))."
    }

    @discardableResult
    func destroy(entry: BagItemEntry) -> String {
        guard let item = catalogById[entry.itemId],
              let idx = bagEntries.firstIndex(where: { $0.id == entry.id }) else { return "" }
        bagEntries.remove(at: idx)
        saveState()
        return "Đã phá hủy \(item.name)!"
    }

    private func applyOverridesToLoadout() {
        var next = loadout
        if let id = equippedByType[0], let it = catalogById[id], it.partId >= 0 {
            next.hairRemoved = false
            next.overrideHairPartId = it.partId
        } else {
            next.hairRemoved = true
            next.overrideHairPartId = nil
        }
        if let id = equippedByType[1], let it = catalogById[id], it.partId >= 0 { next.overrideLegPartId = it.partId }
        if let id = equippedByType[2], let it = catalogById[id], it.partId >= 0 { next.overrideBodyPartId = it.partId }
        if let id = equippedByType[3], let it = catalogById[id], it.partId >= 0 { next.overrideHatPartId = it.partId }
        if let id = equippedByType[4], let it = catalogById[id], it.partId >= 0 {
            next.bagRemoved = false
            next.overrideBagPartId = it.partId
        } else {
            next.bagRemoved = true
            next.overrideBagPartId = nil
        }
        if let id = equippedByType[5], let it = catalogById[id], it.partId >= 0 { next.overrideGunPartId = it.partId }
        loadout = next
    }

    private func saveState() {
        var strMap: [String: Int] = [:]
        for (k, v) in equippedByType { strMap[String(k)] = v }
        let snap = InventorySaveSnapshot(
            xu: xu,
            ngoc: ngoc,
            bagCapacity: bagCapacity,
            equippedByType: strMap,
            bagEntries: bagEntries,
            potentialPoints: potentialPoints,
            allocatedPotential: allocatedPotential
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
        self.bagCapacity = max(20, min(200, snap.bagCapacity))
        var intMap: [Int: Int] = [:]
        for (k, v) in snap.equippedByType {
            if let ik = Int(k), catalogById[v] != nil {
                intMap[ik] = v
            }
        }
        self.equippedByType = intMap
        self.bagEntries = snap.bagEntries.filter { catalogById[$0.itemId] != nil }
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
    private let packedAssets: [String: Data]
    private let bigSheets: [CGImage?]
    private var iconCache: [Int: UIImage] = [:]
    private var uiImageCache: [String: UIImage] = [:]
    private var lobbyImageCache: [String: UIImage] = [:]
    private var npcImageCache: [String: UIImage] = [:]
    private var npcSplitCache: [String: (upper: UIImage, lower: UIImage, splitY: Int)] = [:]
    private var fxFramesCache: [String: [UIImage]] = [:]
    private var tileSheetCache: [String: [UIImage]] = [:]
    private let lock = NSLock()

    private init() {
        var loaded: ClassicRigBundle? = nil
        if let url = Self.resourceURL(subpath: "GameData/army3_data.json"),
           let raw = try? Data(contentsOf: url) {
            loaded = try? JSONDecoder().decode(ClassicRigBundle.self, from: raw)
        }
        self.data = loaded

        var index: [String: Data] = [:]
        Self.loadPack(named: "pack_core.bin", into: &index)
        Self.loadPack(named: "pack_cyber.bin", into: &index)
        Self.loadPack(named: "pack_shop.bin", into: &index)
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

    /// Hỗ trợ ảnh động 8 frame cho Đá thiên hà (8000..<8320, bước 8, 120ms/frame — $Hdm::$Kkp)
    func isAnimatedGalaxyStone(_ iconId: Int) -> Bool {
        iconId >= 8000 && iconId < 8320 && (iconId - 8000) % 8 == 0
    }

    func animatedIconId(for baseIconId: Int, nowMs: Int) -> Int {
        if isAnimatedGalaxyStone(baseIconId) {
            let step = (abs(nowMs) / 120) % 8
            let candidate = baseIconId + step
            if packedAssets["small/\(candidate).png"] != nil {
                return candidate
            }
        }
        return baseIconId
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
    func resolveLayers(cf: Int, loadout: ArmyClassicLoadout) -> [ArmySpriteLayer] {
        guard let data = data, !data.charInfo.isEmpty else { return [] }
        let safeCf = max(0, min(cf, data.charInfo.count - 1))
        let frameSlots = data.charInfo[safeCf]
        let pids = loadout.resolvedParts(using: data)
        let z = CGFloat(data.zoom)

        var drawPlan: [(slot: Int, partId: Int)] = [
            (3, pids.gun)
        ]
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

            let iconId = piItem[0]
            let pDx = piItem[1]
            let pDy = piItem[2]

            if let img = spriteImage(forIconId: iconId) {
                layers.append(
                    ArmySpriteLayer(
                        image: img,
                        dx: CGFloat(cDx + pDx) * z,
                        dy: CGFloat(cDy + pDy) * z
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
                        useCenterAnchor: true
                    )
                )
            } else {
                for alt in part.pi where alt.count == 3 && alt[0] != 0 {
                    if let fallbackImg = spriteImage(forIconId: alt[0]) {
                        layers.append(
                            ArmySpriteLayer(
                                image: fallbackImg,
                                dx: CGFloat(cDx + alt[1]) * z,
                                dy: CGFloat(cDy + alt[2]) * z
                            )
                        )
                        break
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
