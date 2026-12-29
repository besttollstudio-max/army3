import Foundation
import CoreGraphics
import QuartzCore
import Combine

enum BrickLobbyAnimState: Equatable {
    case idle
    case holstering
    case running
    case unholstering
    case aiming
}

enum ArmyNPCKind: Int, CaseIterable, Identifiable {
    case quartermaster = 0   // Quân nhu (4Small9661 -> npc_0.png)
    case intel = 1           // Tình báo (4Small9662 -> npc_1.png)
    case captain = 2         // Đội trưởng (4Small9663 -> npc_2.png)
    case major = 3           // Đại úy (4Small9664 -> npc_3.png)
    case scientist = 4       // Tiến sĩ (4Small9665 -> npc_4.png)
    case treasurer = 5       // Thủ quỹ (4Small9666 -> npc_5.png)
    case spy = 6             // Gián điệp (4Small9667 -> npc_6.png)

    var id: Int { rawValue }
}

struct ArmyLobbyNPC: Identifiable, Equatable {
    let kind: ArmyNPCKind
    let name: String
    let roleTitle: String
    let actionLabel: String
    let spriteName: String
    let x: CGFloat
    let scale: CGFloat
    let phaseOffset: Double
    let defaultFacingRight: Bool

    var id: Int { kind.rawValue }
}

struct ArmyLobbyProp: Identifiable {
    let id: Int
    let imageName: String
    let x: CGFloat
    let scale: CGFloat
    let yOffset: CGFloat
}

struct BrickDustParticle: Identifiable {
    let id: UUID = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var radius: CGFloat
    var age: Double
    var lifetime: Double

    var opacity: Double {
        let p = max(0.0, min(1.0, age / max(lifetime, 0.01)))
        return (1.0 - p) * 0.55
    }
}

struct LobbyTestShell: Identifiable {
    let id: UUID = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var age: Double
}

struct LobbyExplosionFx: Identifiable {
    let id: UUID = UUID()
    var x: CGFloat
    var y: CGFloat
    var age: Double
    var duration: Double
}

/// CADisplayLink 60 FPS tương thích iOS 16.0+
final class BrickLobbyDisplayLink {
    private var link: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0.0
    private let onTick: (Double) -> Void

    init(onTick: @escaping (Double) -> Void) {
        self.onTick = onTick
    }

    func start() {
        guard link == nil else { return }
        lastTimestamp = CACurrentMediaTime()
        let dl = CADisplayLink(target: self, selector: #selector(handleFrame(_:)))
        link = dl
        dl.add(to: .main, forMode: .common)
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    @objc private func handleFrame(_ sender: CADisplayLink) {
        let now = sender.timestamp
        let rawDt = lastTimestamp > 0.0 ? (now - lastTimestamp) : (1.0 / 60.0)
        lastTimestamp = now
        let dt = min(max(rawDt, 0.001), 0.05)
        onTick(dt)
    }

    deinit {
        stop()
    }
}

/// Engine Sảnh Chính Mobi Army 3: Rig 30 frame gốc + 7 NPC thật (4Small9661..9667) + Hệ thống tính năng NPC + Tập bắn đạn parabol.
final class BrickLobbyEngine: ObservableObject {
    static let virtualHeight: CGFloat = 390.0
    static let floorTopRatio: CGFloat = 0.70
    static let floorTopY: CGFloat = virtualHeight * floorTopRatio // 273.0 pt
    static let brickTileSize: CGFloat = 28.75
    static let worldWidth: CGFloat = 2400.0
    static let minWalkX: CGFloat = 60.0
    static let maxWalkX: CGFloat = worldWidth - 60.0
    static let characterScale: CGFloat = 0.31
    static let runSpeed: CGFloat = 330.0

    @Published var frameTick: UInt64 = 0
    @Published var useOriginalLobbyMap: Bool = true
    @Published var activeFeatureNPC: ArmyLobbyNPC? = nil
    @Published var nearbyNPC: ArmyLobbyNPC? = nil
    @Published var toastMessage: String? = nil

    // Trạng thái nhân vật & kinh tế trực tiếp trên sảnh (mở từ 7 NPC)
    let playerName: String
    @Published var loadout: ArmyCharacterLoadout
    @Published var gold: Int = 50000
    @Published var gems: Int = 500
    @Published var exp: Int = 250
    @Published var durability: Int = 100
    @Published var selectedMapId: Int = 0
    @Published var firingRangeEnabled: Bool = true
    @Published var aimAngleIndex: Int = 2 // 0:-45, 1:-22, 2:0, 3:+22, 4:+45, 5:+68, 6:+90
    @Published var ownedPartIds: Set<Int>
    @Published var slotSockets: [ArmyEquipSlotKind: ArmySlotSocketState]
    @Published var missions: [ArmyDailyMission]
    @Published var visitedNpcIds: Set<Int> = []
    @Published var dailyAllowanceClaimed: Bool = false

    var playerX: CGFloat = 1040.0
    var facingRight: Bool = true
    var cameraX: CGFloat = 1040.0
    var inputMoveDir: Int = 0

    var animState: BrickLobbyAnimState = .idle
    var currentCf: Int = 0
    var dust: [BrickDustParticle] = []
    var shells: [LobbyTestShell] = []
    var explosions: [LobbyExplosionFx] = []
    var elapsedTime: Double = 0.0

    let npcs: [ArmyLobbyNPC]
    let lobbyProps: [ArmyLobbyProp]

    private var animTimer: Double = 0.0
    private var animFrameIndex: Int = 0
    private var runDistanceAccum: CGFloat = 0.0
    private var toastClearTime: Double = 0.0
    private var displayLink: BrickLobbyDisplayLink?

    private let holsterFrames: [(Int, Double)] = [
        (10, 0.032), (9, 0.035), (8, 0.035), (7, 0.036)
    ]
    private let unholsterFrames: [(Int, Double)] = [
        (7, 0.034), (8, 0.034), (9, 0.034), (10, 0.034)
    ]
    private let runFrames: [(Int, Double)] = [
        (2, 0.044), (3, 0.040), (4, 0.044), (5, 0.042), (6, 0.042)
    ]
    private let aimSweepFrames: [(Int, Double)] = [
        (17, 0.040), (16, 0.040), (11, 0.045), (12, 0.040),
        (13, 0.045), (14, 0.040), (15, 0.055), (27, 0.070),
        (15, 0.045), (13, 0.045), (25, 0.070), (11, 0.050),
        (23, 0.070), (11, 0.050)
    ]

    init(playerName: String, loadout: ArmyCharacterLoadout) {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.playerName = trimmed.isEmpty ? "Chiến Binh" : trimmed
        self.loadout = loadout

        var initialOwned: Set<Int> = [
            0, 6, 11, 16, 21,           // 5 tóc cơ bản
            8, 7, 9, 10,                // SWAT I
            2, 1, 3, 4,                 // SAS I
            17, 18, 19, 20,             // SEAL I
            22, 23, 24, 25,             // DELTA I
            12, 13, 14, 15,             // CYBER I
            57, 27, 54,                 // 3 súng tân thủ AT4, K98, MG42
            loadout.hairPartId,
            loadout.bodyPartId,
            loadout.legPartId,
            loadout.hatPartId,
            loadout.bagPartId,
            loadout.weaponPartId
        ]
        initialOwned.remove(-1)
        self.ownedPartIds = initialOwned

        var socketsInit: [ArmyEquipSlotKind: ArmySlotSocketState] = [:]
        for slot in ArmyEquipSlotKind.allCases {
            socketsInit[slot] = ArmySlotSocketState(unlockedSockets: 1, gems: [])
        }
        self.slotSockets = socketsInit

        self.missions = [
            ArmyDailyMission(id: "m_run", title: "Tuần tra Sảnh Chính", detail: "Chạy bộ quanh sảnh 300 bước", target: 300, progress: 0, rewardGold: 5000, rewardGems: 30, rewardExp: 350),
            ArmyDailyMission(id: "m_shoot", title: "Khởi động pháo thủ", detail: "Bấm bắn tập ngắm 3 phát trên sảnh", target: 3, progress: 0, rewardGold: 6000, rewardGems: 40, rewardExp: 450),
            ArmyDailyMission(id: "m_npc", title: "Gặp gỡ ban chỉ huy", detail: "Mở tính năng 3 NPC bất kỳ", target: 3, progress: 0, rewardGold: 8000, rewardGems: 60, rewardExp: 600),
            ArmyDailyMission(id: "m_socket", title: "Cường hóa trang bị", detail: "Khảm 1 viên ngọc tại NPC Tiến sĩ", target: 1, progress: 0, rewardGold: 10000, rewardGems: 80, rewardExp: 800)
        ]

        // 7 NPC Sảnh Chính chuẩn ảnh gốc giải mã từ 4Small9661..4Small9667 (npc_0..npc_6.png)
        self.npcs = [
            ArmyLobbyNPC(kind: .quartermaster, name: "Quân nhu",   roleTitle: "Cửa hàng súng & giáp", actionLabel: "Cửa hàng",   spriteName: "npc_0.png", x: 320.0,  scale: 0.34, phaseOffset: 0.00, defaultFacingRight: true),
            ArmyLobbyNPC(kind: .intel,         name: "Tình báo",   roleTitle: "Nhiệm vụ & Boss",      actionLabel: "Nhiệm vụ",   spriteName: "npc_1.png", x: 640.0,  scale: 0.34, phaseOffset: 0.12, defaultFacingRight: true),
            ArmyLobbyNPC(kind: .captain,       name: "Đội trưởng", roleTitle: "Chọn Map & Sửa đồ",    actionLabel: "Chiến đấu",  spriteName: "npc_2.png", x: 960.0,  scale: 0.34, phaseOffset: 0.24, defaultFacingRight: true),
            ArmyLobbyNPC(kind: .major,         name: "Đại úy",     roleTitle: "Quân hàm & Hành trang",actionLabel: "Hành trang", spriteName: "npc_3.png", x: 1290.0, scale: 0.33, phaseOffset: 0.08, defaultFacingRight: false),
            ArmyLobbyNPC(kind: .scientist,     name: "Tiến sĩ",    roleTitle: "Đục lỗ & Khảm ngọc",   actionLabel: "Khảm ngọc",  spriteName: "npc_4.png", x: 1600.0, scale: 0.34, phaseOffset: 0.20, defaultFacingRight: false),
            ArmyLobbyNPC(kind: .treasurer,     name: "Thủ quỹ",    roleTitle: "Kho bạc & Trợ cấp",    actionLabel: "Kho bạc",    spriteName: "npc_5.png", x: 1890.0, scale: 0.34, phaseOffset: 0.31, defaultFacingRight: false),
            ArmyLobbyNPC(kind: .spy,           name: "Gián điệp",  roleTitle: "Chợ đen & Mở rương",   actionLabel: "Mở rương",   spriteName: "npc_6.png", x: 2170.0, scale: 0.33, phaseOffset: 0.16, defaultFacingRight: false)
        ]

        // Đạo cụ Sảnh Chính gốc từ x4/itemrpg2/{7, 9, 10, 27}
        self.lobbyProps = [
            ArmyLobbyProp(id: 1,  imageName: "prop_wall.png", x: 210.0,  scale: 0.36, yOffset: 2.0),
            ArmyLobbyProp(id: 2,  imageName: "prop_lamp.png", x: 470.0,  scale: 0.42, yOffset: 2.0),
            ArmyLobbyProp(id: 3,  imageName: "prop_post.png", x: 790.0,  scale: 0.40, yOffset: 2.0),
            ArmyLobbyProp(id: 4,  imageName: "prop_hq.png",   x: 1120.0, scale: 0.42, yOffset: 3.0),
            ArmyLobbyProp(id: 5,  imageName: "prop_lamp.png", x: 1445.0, scale: 0.42, yOffset: 2.0),
            ArmyLobbyProp(id: 6,  imageName: "prop_wall.png", x: 1745.0, scale: 0.36, yOffset: 2.0),
            ArmyLobbyProp(id: 7,  imageName: "prop_post.png", x: 2030.0, scale: 0.40, yOffset: 2.0),
            ArmyLobbyProp(id: 8,  imageName: "prop_lamp.png", x: 2280.0, scale: 0.42, yOffset: 2.0)
        ]
    }

    var currentRank: ArmyRankOption {
        guard let ranks = ArmyCharacterAssetStore.shared.rig?.ranks, !ranks.isEmpty else {
            return ArmyRankOption(level: 1, name: "Tân binh", exp: 0)
        }
        var best = ranks[0]
        for r in ranks {
            if exp >= r.exp { best = r } else { break }
        }
        return best
    }

    var nextRankExp: Int {
        guard let ranks = ArmyCharacterAssetStore.shared.rig?.ranks, !ranks.isEmpty else { return 200 }
        for r in ranks {
            if r.exp > exp { return r.exp }
        }
        return ranks.last?.exp ?? exp
    }

    var totalGemBonus: ArmyGemBonus {
        var b = ArmyGemBonus()
        for state in slotSockets.values {
            for g in state.gems {
                switch g {
                case .ruby: b.atk += 25
                case .sapphire: b.hp += 80
                case .topaz: b.def += 12
                case .emerald: b.luck += 18
                case .amethyst: b.team += 18
                case .starStone: b.reloadReduction += 15
                }
            }
        }
        return b
    }

    var totalStats: ArmyCharacterStats {
        guard let rig = ArmyCharacterAssetStore.shared.rig else {
            return ArmyCharacterStats(hp: 400, def: 0, atk: 280, luck: 0, team: 0, reload: 280, bullets: 1)
        }
        return loadout.computedStats(using: rig, gemBonus: totalGemBonus)
    }

    func showToast(_ message: String) {
        toastMessage = message
        toastClearTime = elapsedTime + 2.4
    }

    func start() {
        if displayLink == nil {
            displayLink = BrickLobbyDisplayLink { [weak self] dt in
                self?.step(dt: dt)
            }
        }
        displayLink?.start()
    }

    func stop() {
        displayLink?.stop()
    }

    func openNPCFeature(_ npc: ArmyLobbyNPC) {
        activeFeatureNPC = npc
        visitedNpcIds.insert(npc.id)
        updateMission(id: "m_npc", setProgress: visitedNpcIds.count)
    }

    func teleportToNPC(_ npc: ArmyLobbyNPC) {
        playerX = min(max(npc.x - 36.0, Self.minWalkX), Self.maxWalkX)
        facingRight = (npc.x >= playerX)
        openNPCFeature(npc)
    }

    func triggerAimAndFire() {
        guard inputMoveDir == 0 else { return }
        animState = .aiming
        animFrameIndex = 0
        animTimer = 0.0
        currentCf = aimSweepFrames[0].0

        if firingRangeEnabled && loadout.weaponPartId >= 0 {
            spawnTestShell()
            durability = max(10, durability - 1)
        }
        incrementMission(id: "m_shoot", by: 1)
    }

    private func spawnTestShell() {
        let dir: CGFloat = facingRight ? 1.0 : -1.0
        let angleDeg: Double = 38.0
        let rad: Double = angleDeg * Double.pi / 180.0
        let speed: CGFloat = 380.0
        let shell = LobbyTestShell(
            x: playerX + dir * 20.0,
            y: Self.floorTopY - 26.0,
            vx: CGFloat(Foundation.cos(rad)) * speed * dir,
            vy: -CGFloat(Foundation.sin(rad)) * speed,
            age: 0.0
        )
        shells.append(shell)
    }

    // MARK: - NPC Feature Actions

    func buyOrEquip(partId: Int, slot: ArmyEquipSlotKind?, isHair: Bool = false, price: Int, displayName: String) {
        if partId >= 0 && !ownedPartIds.contains(partId) {
            if gold < price {
                showToast("Không đủ Xu (cần \(price) Xu). Ghé Thủ quỹ nhận trợ cấp!")
                return
            }
            gold -= price
            ownedPartIds.insert(partId)
            showToast("Đã mua & trang bị \(displayName)!")
        } else {
            showToast("Đã mặc \(displayName)")
        }

        if isHair {
            loadout.hairPartId = partId
            if partId >= 100 { loadout.hatPartId = -1 }
            return
        }
        guard let slot = slot else { return }
        switch slot {
        case .weapon: loadout.weaponPartId = partId
        case .body: loadout.bodyPartId = partId
        case .leg: loadout.legPartId = partId
        case .hat: loadout.hatPartId = partId
        case .bag: loadout.bagPartId = partId
        }
    }

    func unlockSocket(for slot: ArmyEquipSlotKind) {
        var state = slotSockets[slot] ?? ArmySlotSocketState()
        guard state.unlockedSockets < 4 else {
            showToast("\(slot.rawValue) đã đạt tối đa 4 lỗ!")
            return
        }
        let isFourth = (state.unlockedSockets == 3)
        let costGems = isFourth ? 60 : 25
        if gems < costGems {
            showToast("Cần \(costGems) Ngọc (ghé Thủ quỹ đổi thêm Ngọc).")
            return
        }
        gems -= costGems
        state.unlockedSockets += 1
        slotSockets[slot] = state
        exp += 120
        showToast("Đục thành công lỗ thứ \(state.unlockedSockets) cho \(slot.rawValue)!")
    }

    func socketGem(_ gem: ArmyGemType, into slot: ArmyEquipSlotKind) {
        var state = slotSockets[slot] ?? ArmySlotSocketState()
        guard state.gems.count < state.unlockedSockets else {
            showToast("Cần đục thêm lỗ trước khi khảm ngọc!")
            return
        }
        if gem.isSlot4Only && state.gems.count < 3 {
            showToast("Đá Lưu Tinh chỉ khảm được vào lỗ thứ 4!")
            return
        }
        if gems < gem.gemCost {
            showToast("Cần \(gem.gemCost) Ngọc để khảm \(gem.shortName).")
            return
        }
        gems -= gem.gemCost
        state.gems.append(gem)
        slotSockets[slot] = state
        exp += 150
        incrementMission(id: "m_socket", by: 1)
        showToast("Khảm \(gem.shortName) vào \(slot.rawValue) thành công!")
    }

    func clearSockets(for slot: ArmyEquipSlotKind) {
        var state = slotSockets[slot] ?? ArmySlotSocketState()
        state.gems.removeAll()
        slotSockets[slot] = state
        showToast("Đã tháo toàn bộ ngọc trên \(slot.rawValue).")
    }

    func repairEquipment() {
        if durability >= 100 {
            showToast("Trang bị đang đạt 100/100 độ bền.")
            return
        }
        let cost = (100 - durability) * 20
        if gold >= cost {
            gold -= cost
            durability = 100
            showToast("Đội trưởng đã sửa toàn bộ trang bị (100/100)!")
        } else {
            showToast("Không đủ \(cost) Xu để sửa đồ.")
        }
    }

    func claimDailyAllowance() {
        gold += 15000
        gems += 150
        exp += 600
        dailyAllowanceClaimed = true
        showToast("+15.000 Xu · +150 Ngọc · +600 EXP từ Thủ quỹ!")
    }

    func exchangeGemsToGold() {
        guard gems >= 10 else {
            showToast("Cần tối thiểu 10 Ngọc.")
            return
        }
        gems -= 10
        gold += 2500
        showToast("Đổi 10 Ngọc -> +2.500 Xu!")
    }

    func exchangeGoldToGems() {
        guard gold >= 2500 else {
            showToast("Cần tối thiểu 2.500 Xu.")
            return
        }
        gold -= 2500
        gems += 10
        showToast("Đổi 2.500 Xu -> +10 Ngọc!")
    }

    func claimMission(_ id: String) {
        guard let idx = missions.firstIndex(where: { $0.id == id }),
              missions[idx].isReadyToClaim else { return }
        let m = missions[idx]
        missions[idx].claimed = true
        gold += m.rewardGold
        gems += m.rewardGems
        exp += m.rewardExp
        showToast("Nhận thưởng: +\(m.rewardGold) Xu, +\(m.rewardGems) Ngọc, +\(m.rewardExp) EXP!")
    }

    func runBossRaidSim(map: ArmyMapOption) {
        let rewardGold = 4500
        let rewardExp = 500
        gold += rewardGold
        exp += rewardExp
        durability = max(10, durability - 5)
        showToast("Hoàn thành tập kích \(map.name): +\(rewardGold) Xu · +\(rewardExp) EXP!")
    }

    func openBlackMarketChest(tier: Int) -> ArmyChestReward? {
        guard let rig = ArmyCharacterAssetStore.shared.rig else { return nil }
        let cost = tier == 0 ? 50 : (tier == 1 ? 75 : 90)
        if gems < cost {
            showToast("Cần \(cost) Ngọc để mở rương này!")
            return nil
        }
        gems -= cost
        exp += 250

        if tier == 0 {
            let pool = rig.weapons.filter { $0.price > 0 }
            guard let picked = pool.randomElement() else { return nil }
            ownedPartIds.insert(picked.partId)
            showToast("Trúng súng hiếm: \(picked.name)!")
            return ArmyChestReward(title: picked.name, partId: picked.partId, slot: .weapon, isHair: false)
        } else if tier == 1 {
            let pool = rig.armorSets.filter { $0.tier >= 4 }
            guard let picked = pool.randomElement() else { return nil }
            ownedPartIds.insert(picked.body)
            ownedPartIds.insert(picked.leg)
            ownedPartIds.insert(picked.hat)
            ownedPartIds.insert(picked.bag)
            showToast("Trúng trọn bộ giáp \(picked.name)!")
            return ArmyChestReward(title: "Áo \(picked.name)", partId: picked.body, slot: .body, isHair: false)
        } else {
            let specialPool: [ArmyChestReward] = [
                ArmyChestReward(title: "Đầu Ultron", partId: 199, slot: nil, isHair: true),
                ArmyChestReward(title: "Đầu Hawkeye", partId: 202, slot: nil, isHair: true),
                ArmyChestReward(title: "Nón IS I", partId: 159, slot: .hat, isHair: false),
                ArmyChestReward(title: "Nón Cảm Tử", partId: 179, slot: .hat, isHair: false),
                ArmyChestReward(title: "Balo DELTA Công Nghệ", partId: 382, slot: .bag, isHair: false),
                ArmyChestReward(title: "Balo SAS Công Nghệ", partId: 390, slot: .bag, isHair: false),
                ArmyChestReward(title: "Balo Lính Tinh Nhuệ", partId: 514, slot: .bag, isHair: false)
            ]
            guard let picked = specialPool.randomElement() else { return nil }
            ownedPartIds.insert(picked.partId)
            showToast("Trúng vật phẩm đặc biệt: \(picked.title)!")
            return picked
        }
    }

    private func incrementMission(id: String, by amount: Int) {
        if let idx = missions.firstIndex(where: { $0.id == id }) {
            missions[idx].progress = min(missions[idx].target, missions[idx].progress + amount)
        }
    }

    private func updateMission(id: String, setProgress value: Int) {
        if let idx = missions.firstIndex(where: { $0.id == id }) {
            missions[idx].progress = min(missions[idx].target, max(missions[idx].progress, value))
        }
    }

    // MARK: - NPC Animation Helpers (Npc::$ikt 600ms breathing)

    func npcIsBreathingDown(for npc: ArmyLobbyNPC) -> Bool {
        let cyc = (elapsedTime + npc.phaseOffset).truncatingRemainder(dividingBy: 1.2)
        return cyc >= 0.6
    }

    func npcFacingRight(for npc: ArmyLobbyNPC) -> Bool {
        if abs(playerX - npc.x) < 130.0 {
            return playerX >= npc.x
        }
        return npc.defaultFacingRight
    }

    // MARK: - 60 FPS Simulation Step

    private func step(dt: Double) {
        elapsedTime += dt

        if toastMessage != nil && elapsedTime >= toastClearTime {
            toastMessage = nil
        }

        let wantsRun = (inputMoveDir != 0) && (activeFeatureNPC == nil)
        if wantsRun {
            facingRight = (inputMoveDir > 0)
            let dx = CGFloat(inputMoveDir) * Self.runSpeed * CGFloat(dt)
            let prevX = playerX
            playerX = min(max(playerX + dx, Self.minWalkX), Self.maxWalkX)
            runDistanceAccum += abs(playerX - prevX)
            if runDistanceAccum >= 12.0 {
                let steps = Int(runDistanceAccum / 12.0)
                runDistanceAccum -= CGFloat(steps) * 12.0
                incrementMission(id: "m_run", by: steps)
            }
        }

        let camLerp = min(1.0, CGFloat(dt) * 10.0)
        cameraX += (playerX - cameraX) * camLerp

        var closest: ArmyLobbyNPC? = nil
        var bestDist: CGFloat = 76.0
        for npc in npcs {
            let d = abs(playerX - npc.x)
            if d < bestDist {
                bestDist = d
                closest = npc
            }
        }
        if nearbyNPC?.id != closest?.id {
            nearbyNPC = closest
        }

        switch animState {
        case .idle:
            if wantsRun {
                animState = .holstering
                animFrameIndex = 0
                animTimer = 0.0
                currentCf = holsterFrames[0].0
            } else {
                animTimer += dt
                let cycle = animTimer.truncatingRemainder(dividingBy: 0.34)
                currentCf = cycle < 0.14 ? 0 : 1
            }

        case .aiming:
            if wantsRun {
                animState = .holstering
                animFrameIndex = 0
                animTimer = 0.0
                currentCf = holsterFrames[0].0
            } else {
                animTimer += dt
                let cur = aimSweepFrames[min(animFrameIndex, aimSweepFrames.count - 1)]
                currentCf = cur.0
                if animTimer >= cur.1 {
                    animTimer -= cur.1
                    animFrameIndex += 1
                    if animFrameIndex >= aimSweepFrames.count {
                        animState = .idle
                        animFrameIndex = 0
                        animTimer = 0.0
                        currentCf = 0
                    }
                }
            }

        case .holstering:
            if !wantsRun {
                animState = .unholstering
                animFrameIndex = max(0, unholsterFrames.count - 1 - animFrameIndex)
                animTimer = 0.0
            } else {
                animTimer += dt
                let cur = holsterFrames[min(animFrameIndex, holsterFrames.count - 1)]
                currentCf = cur.0
                if animTimer >= cur.1 {
                    animTimer -= cur.1
                    animFrameIndex += 1
                    if animFrameIndex >= holsterFrames.count {
                        animState = .running
                        animFrameIndex = 0
                        animTimer = 0.0
                        currentCf = runFrames[0].0
                    }
                }
            }

        case .running:
            if !wantsRun {
                animState = .unholstering
                animFrameIndex = 0
                animTimer = 0.0
                currentCf = unholsterFrames[0].0
            } else {
                animTimer += dt
                let cur = runFrames[animFrameIndex % runFrames.count]
                currentCf = cur.0
                if animTimer >= cur.1 {
                    animTimer -= cur.1
                    animFrameIndex = (animFrameIndex + 1) % runFrames.count
                    let nextCf = runFrames[animFrameIndex].0
                    if nextCf == 3 || nextCf == 5 {
                        spawnStepDust()
                    }
                }
            }

        case .unholstering:
            if wantsRun {
                animState = .holstering
                animFrameIndex = max(0, holsterFrames.count - 1 - animFrameIndex)
                animTimer = 0.0
            } else {
                animTimer += dt
                let cur = unholsterFrames[min(animFrameIndex, unholsterFrames.count - 1)]
                currentCf = cur.0
                if animTimer >= cur.1 {
                    animTimer -= cur.1
                    animFrameIndex += 1
                    if animFrameIndex >= unholsterFrames.count {
                        animState = .idle
                        animFrameIndex = 0
                        animTimer = 0.0
                        currentCf = 0
                    }
                }
            }
        }

        // Cập nhật đạn tập bắn parabol trên sảnh
        let gravity: CGFloat = 520.0
        for i in shells.indices.reversed() {
            shells[i].age += dt
            shells[i].vy += gravity * CGFloat(dt)
            shells[i].x += shells[i].vx * CGFloat(dt)
            shells[i].y += shells[i].vy * CGFloat(dt)
            if shells[i].y >= Self.floorTopY || shells[i].age > 2.5 {
                let hitX = shells[i].x
                explosions.append(LobbyExplosionFx(x: hitX, y: Self.floorTopY - 4.0, age: 0.0, duration: 0.36))
                shells.remove(at: i)
            }
        }

        for i in explosions.indices.reversed() {
            explosions[i].age += dt
            if explosions[i].age >= explosions[i].duration {
                explosions.remove(at: i)
            }
        }

        for i in dust.indices.reversed() {
            dust[i].age += dt
            dust[i].x += dust[i].vx * CGFloat(dt)
            dust[i].y += dust[i].vy * CGFloat(dt)
            dust[i].radius += CGFloat(dt) * 4.5
            if dust[i].age >= dust[i].lifetime {
                dust.remove(at: i)
            }
        }

        frameTick &+= 1
    }

    private func spawnStepDust() {
        if dust.count > 24 { return }
        let backDir: CGFloat = facingRight ? -1.0 : 1.0
        for i in 0..<2 {
            let p = BrickDustParticle(
                x: playerX + backDir * (6.0 + CGFloat(i) * 4.0),
                y: Self.floorTopY - 2.0,
                vx: backDir * (28.0 + CGFloat(i) * 14.0),
                vy: -12.0 - CGFloat(i) * 9.0,
                radius: 2.0 + CGFloat(i) * 0.8,
                age: 0.0,
                lifetime: 0.20
            )
            dust.append(p)
        }
    }
}
