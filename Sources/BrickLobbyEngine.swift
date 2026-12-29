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

struct ArmyLobbyNPC: Identifiable {
    let id: Int
    let name: String
    let roleTitle: String
    let greeting: String
    let x: CGFloat
    let loadout: ArmyCharacterLoadout
    let phaseOffset: Double
    var defaultFacingRight: Bool
}

struct ArmyLobbyProp: Identifiable {
    let id: Int
    let imageName: String
    let x: CGFloat
    let scale: CGFloat
    let yOffset: CGFloat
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

/// Engine điều khiển nhân vật 30-frame gốc + 6 NPC Sảnh Chính trên Map Sảnh gốc Mobi Army 3.
final class BrickLobbyEngine: ObservableObject {
    static let virtualHeight: CGFloat = 390.0
    static let floorTopRatio: CGFloat = 0.70
    static let floorTopY: CGFloat = virtualHeight * floorTopRatio // 273.0 pt
    static let brickTileSize: CGFloat = 28.75                     // ~4 hàng trong 117pt nền gạch
    static let worldWidth: CGFloat = 2200.0
    static let minWalkX: CGFloat = 56.0
    static let maxWalkX: CGFloat = worldWidth - 56.0
    static let characterScale: CGFloat = 0.31
    static let runSpeed: CGFloat = 330.0

    @Published var frameTick: UInt64 = 0
    @Published var useOriginalLobbyMap: Bool = true
    @Published var activeDialogueNPC: ArmyLobbyNPC? = nil
    @Published var nearbyNPC: ArmyLobbyNPC? = nil

    let playerName: String
    @Published var loadout: ArmyCharacterLoadout

    var playerX: CGFloat = 1100.0
    var facingRight: Bool = true
    var cameraX: CGFloat = 1100.0
    var inputMoveDir: Int = 0 // -1 trái, 0 đứng, +1 phải

    var animState: BrickLobbyAnimState = .idle
    var currentCf: Int = 0
    var dust: [BrickDustParticle] = []
    var elapsedTime: Double = 0.0

    let npcs: [ArmyLobbyNPC]
    let lobbyProps: [ArmyLobbyProp]

    private var animTimer: Double = 0.0
    private var animFrameIndex: Int = 0
    private var displayLink: BrickLobbyDisplayLink?

    // Chuỗi frame chuẩn gốc trích từ $ias::$Tvd (CharInfo[30][7][3])
    private let holsterFrames: [(Int, Double)] = [
        (10, 0.032), (9, 0.035), (8, 0.035), (7, 0.036)
    ]
    private let unholsterFrames: [(Int, Double)] = [
        (7, 0.034), (8, 0.034), (9, 0.034), (10, 0.034)
    ]
    // Chạy đủ 5 pha chuẩn gốc (cf = 2..6)
    private let runFrames: [(Int, Double)] = [
        (2, 0.044), (3, 0.040), (4, 0.044), (5, 0.042), (6, 0.042)
    ]
    // Quét 7 góc ngắm + bắn giật lùi chuẩn gốc (cf 17,16,11..15 + recoil 27,25,23)
    private let aimSweepFrames: [(Int, Double)] = [
        (17, 0.040), (16, 0.040), (11, 0.045), (12, 0.040),
        (13, 0.045), (14, 0.040), (15, 0.055), (27, 0.065),
        (15, 0.045), (14, 0.040), (13, 0.045), (25, 0.065),
        (13, 0.040), (12, 0.040), (11, 0.050), (23, 0.065),
        (11, 0.050)
    ]

    init(playerName: String, loadout: ArmyCharacterLoadout) {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.playerName = trimmed.isEmpty ? "Chiến Binh" : trimmed
        self.loadout = loadout

        // 6 NPC Sảnh Chính gốc (tên khớp MethodDef#4449 Npc::.ctor, không cầm súng Hsr = -1)
        self.npcs = [
            ArmyLobbyNPC(
                id: 0,
                name: "Quân nhu",
                roleTitle: "Cửa hàng súng & giáp",
                greeting: "Chào chiến binh! Kho vũ khí AT4, K98, MG42, RPG-7 và 5 dòng giáp I–V luôn sẵn sàng.",
                x: 420.0,
                loadout: ArmyCharacterLoadout(hairIndex: 1, armorIndex: 7, weaponIndex: nil, wearHat: true, wearBackpack: true),
                phaseOffset: 0.00,
                defaultFacingRight: true
            ),
            ArmyLobbyNPC(
                id: 1,
                name: "Tình báo",
                roleTitle: "Nhiệm vụ & Boss",
                greeting: "Báo cáo: Toàn bộ bản đồ Boss và đội hình mặt trận đã được cập nhật mới nhất.",
                x: 730.0,
                loadout: ArmyCharacterLoadout(hairIndex: 4, armorIndex: 16, weaponIndex: nil, wearHat: false, wearBackpack: true),
                phaseOffset: 0.14,
                defaultFacingRight: true
            ),
            ArmyLobbyNPC(
                id: 2,
                name: "Đội trưởng",
                roleTitle: "Chỉ huy Sảnh Chính",
                greeting: "Đội hình vào vị trí! Bấm nút vàng bên phải để kiểm tra 7 góc ngắm & độ giật súng.",
                x: 1020.0,
                loadout: ArmyCharacterLoadout(hairIndex: 3, armorIndex: 3, weaponIndex: nil, wearHat: true, wearBackpack: true),
                phaseOffset: 0.27,
                defaultFacingRight: true
            ),
            ArmyLobbyNPC(
                id: 3,
                name: "Đại úy",
                roleTitle: "Đấu trường PvP",
                greeting: "Sảnh Gốc dùng mặt gạch t1 + đạo cụ itemrpg2 giải mã trực tiếp từ bản Army 3.",
                x: 1350.0,
                loadout: ArmyCharacterLoadout(hairIndex: 2, armorIndex: 12, weaponIndex: nil, wearHat: true, wearBackpack: false),
                phaseOffset: 0.09,
                defaultFacingRight: false
            ),
            ArmyLobbyNPC(
                id: 4,
                name: "Tiến sĩ",
                roleTitle: "Đục lỗ & Ngọc khảm",
                greeting: "Hệ thống rig 30 frame hiện đã đồng bộ 100% tọa độ CharInfo + độ lệch dataPart.",
                x: 1640.0,
                loadout: ArmyCharacterLoadout(hairIndex: 0, armorIndex: 23, weaponIndex: nil, wearHat: false, wearBackpack: true),
                phaseOffset: 0.19,
                defaultFacingRight: false
            ),
            ArmyLobbyNPC(
                id: 5,
                name: "Gián điệp",
                roleTitle: "Chợ đen & Rương hiếm",
                greeting: "Suỵt... Bấm nút góc phải trên để chuyển nhanh giữa Sảnh Gốc và Đêm Thành Phố.",
                x: 1920.0,
                loadout: ArmyCharacterLoadout(hairIndex: 1, armorIndex: 24, weaponIndex: nil, wearHat: true, wearBackpack: true),
                phaseOffset: 0.31,
                defaultFacingRight: false
            )
        ]

        // Đạo cụ Sảnh Chính gốc từ x4/itemrpg2/{7, 9, 10, 27} sắp theo mốc CMapRPG::$bpK
        self.lobbyProps = [
            ArmyLobbyProp(id: 1,  imageName: "prop_wall.png", x: 240.0,  scale: 0.36, yOffset: 2.0),
            ArmyLobbyProp(id: 2,  imageName: "prop_lamp.png", x: 340.0,  scale: 0.42, yOffset: 2.0),
            ArmyLobbyProp(id: 3,  imageName: "prop_post.png", x: 520.0,  scale: 0.40, yOffset: 2.0),
            ArmyLobbyProp(id: 4,  imageName: "prop_wall.png", x: 850.0,  scale: 0.36, yOffset: 2.0),
            ArmyLobbyProp(id: 5,  imageName: "prop_hq.png",   x: 1120.0, scale: 0.42, yOffset: 3.0),
            ArmyLobbyProp(id: 6,  imageName: "prop_lamp.png", x: 1255.0, scale: 0.42, yOffset: 2.0),
            ArmyLobbyProp(id: 7,  imageName: "prop_wall.png", x: 1480.0, scale: 0.36, yOffset: 2.0),
            ArmyLobbyProp(id: 8,  imageName: "prop_post.png", x: 1740.0, scale: 0.40, yOffset: 2.0),
            ArmyLobbyProp(id: 9,  imageName: "prop_lamp.png", x: 1850.0, scale: 0.42, yOffset: 2.0),
            ArmyLobbyProp(id: 10, imageName: "prop_wall.png", x: 2020.0, scale: 0.36, yOffset: 2.0)
        ]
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

    func triggerAimSweep() {
        guard inputMoveDir == 0 else { return }
        animState = .aiming
        animFrameIndex = 0
        animTimer = 0.0
        currentCf = aimSweepFrames[0].0
    }

    func toggleDialogueWithNearbyNPC() {
        if activeDialogueNPC != nil {
            activeDialogueNPC = nil
        } else if let npc = nearbyNPC {
            activeDialogueNPC = npc
        }
    }

    func npcBreathingCf(for npc: ArmyLobbyNPC) -> Int {
        let cyc = (elapsedTime + npc.phaseOffset).truncatingRemainder(dividingBy: 0.46)
        return cyc < 0.21 ? 0 : 1
    }

    func npcFacingRight(for npc: ArmyLobbyNPC) -> Bool {
        if abs(playerX - npc.x) < 130.0 {
            return playerX >= npc.x
        }
        return npc.defaultFacingRight
    }

    private func step(dt: Double) {
        elapsedTime += dt

        let wantsRun = (inputMoveDir != 0)
        if wantsRun {
            if activeDialogueNPC != nil {
                activeDialogueNPC = nil
            }
            facingRight = (inputMoveDir > 0)
            let dx = CGFloat(inputMoveDir) * Self.runSpeed * CGFloat(dt)
            playerX = min(max(playerX + dx, Self.minWalkX), Self.maxWalkX)
        }

        let camLerp = min(1.0, CGFloat(dt) * 10.0)
        cameraX += (playerX - cameraX) * camLerp

        // Cập nhật NPC gần nhất
        var closest: ArmyLobbyNPC? = nil
        var bestDist: CGFloat = 68.0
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

        // Máy trạng thái 30 frame chuẩn gốc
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
