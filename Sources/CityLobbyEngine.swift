import Foundation
import CoreGraphics
import QuartzCore
import Combine

enum ClassicLobbyAnimState: Equatable {
    case idle
    case holstering
    case running
    case unholstering
}

struct LobbySmokeParticle: Identifiable {
    let id: UUID = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var scale: CGFloat
    var age: Double
    var lifetime: Double
}

final class CityLobbyDisplayLink {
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

/// Engine Sảnh Chính chuẩn 100% Mobi Army 3 (không bắn đạn ngoài sảnh, trỏ mục tiêu NPC gần nhất, vứt súng chạy tức thì).
final class CityLobbyEngine: ObservableObject {
    static let virtualHeight: CGFloat = 390.0
    static let x4ToVirtual: CGFloat = 0.30
    static let x1ToVirtual: CGFloat = 1.20
    static let tileSize: CGFloat = 24.0 * x1ToVirtual
    static let mapCols: Int = 50
    static let mapRows: Int = 20
    static let floorRow: Int = 15
    static let floorTopY: CGFloat = virtualHeight - 4.0 * tileSize
    static let worldOriginY: CGFloat = floorTopY - CGFloat(floorRow) * tileSize
    static let worldWidth: CGFloat = CGFloat(mapCols) * tileSize
    static let minWalkX: CGFloat = tileSize + 18.0
    static let maxWalkX: CGFloat = CGFloat(mapCols - 1) * tileSize - 18.0
    static let runSpeed: CGFloat = 265.0

    @Published var frameTick: UInt64 = 0
    @Published var targetedNPCId: Int? = nil

    let playerName: String
    var loadout: ArmyClassicLoadout

    // Xuất phát gần Quân nhu (cột 9.5) để vừa vào sảnh là thấy ngay Quân nhu & cả dãy NPC!
    var playerX: CGFloat = 9.8 * tileSize
    var facingRight: Bool = false
    var cameraX: CGFloat = 12.0 * tileSize
    var inputMoveDir: Int = 0

    var animState: ClassicLobbyAnimState = .idle
    var currentCf: Int = 0
    var elapsedTime: Double = 0.0
    var smokes: [LobbySmokeParticle] = []

    private var animTimer: Double = 0.0
    private var animFrameIndex: Int = 0
    private var displayLink: CityLobbyDisplayLink?

    private let holsterFrames: [(Int, Double)] = [
        (10, 0.015), (9, 0.015), (8, 0.015), (7, 0.015)
    ]
    private let unholsterFrames: [(Int, Double)] = [
        (7, 0.017), (8, 0.017), (9, 0.017), (10, 0.017)
    ]
    private let runFrames: [(Int, Double)] = [
        (2, 0.052), (3, 0.052), (4, 0.052), (5, 0.052), (6, 0.052)
    ]

    init(playerName: String, loadout: ArmyClassicLoadout) {
        self.playerName = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.loadout = loadout
        updateTargetedNPC()
    }

    func start() {
        guard displayLink == nil else { return }
        let dl = CityLobbyDisplayLink { [weak self] dt in
            self?.step(dt: dt)
        }
        displayLink = dl
        dl.start()
    }

    func stop() {
        displayLink?.stop()
        displayLink = nil
    }

    func nearestNPC(maxDistance: CGFloat = 130.0) -> ClassicLobbyNPCPlacement? {
        guard let npcs = Army3AssetStore.shared.data?.lobbyMap.npcs else { return nil }
        var best: ClassicLobbyNPCPlacement? = nil
        var bestDist = maxDistance
        for npc in npcs {
            let nx = CGFloat(npc.col) * Self.tileSize
            let d = abs(playerX - nx)
            if d < bestDist {
                bestDist = d
                best = npc
            }
        }
        return best
    }

    private func updateTargetedNPC() {
        let foundId = nearestNPC(maxDistance: 112.0)?.id
        if targetedNPCId != foundId {
            targetedNPCId = foundId
        }
    }

    private func step(dt: Double) {
        elapsedTime += dt
        let dir = inputMoveDir

        if dir != 0 {
            facingRight = dir > 0
            let nextX = playerX + CGFloat(dir) * Self.runSpeed * CGFloat(dt)
            playerX = min(max(nextX, Self.minWalkX), Self.maxWalkX)

            if animState == .idle || animState == .unholstering {
                animState = .holstering
                animFrameIndex = 0
                animTimer = 0.0
                currentCf = holsterFrames[0].0
            }
        }

        switch animState {
        case .idle:
            animTimer += dt
            let cycle = animTimer.truncatingRemainder(dividingBy: 0.88)
            currentCf = cycle < 0.44 ? 0 : 1

        case .holstering:
            animTimer += dt
            let dur = holsterFrames[animFrameIndex].1
            if animTimer >= dur {
                animTimer -= dur
                animFrameIndex += 1
                if animFrameIndex >= holsterFrames.count {
                    if dir != 0 {
                        animState = .running
                        animFrameIndex = 0
                        currentCf = runFrames[0].0
                    } else {
                        animState = .unholstering
                        animFrameIndex = 0
                        currentCf = unholsterFrames[0].0
                    }
                } else {
                    currentCf = holsterFrames[animFrameIndex].0
                }
            }

        case .running:
            if dir == 0 {
                animState = .unholstering
                animFrameIndex = 0
                animTimer = 0.0
                currentCf = unholsterFrames[0].0
            } else {
                animTimer += dt
                let dur = runFrames[animFrameIndex].1
                if animTimer >= dur {
                    animTimer -= dur
                    animFrameIndex = (animFrameIndex + 1) % runFrames.count
                    currentCf = runFrames[animFrameIndex].0
                    if animFrameIndex == 1 || animFrameIndex == 3 {
                        spawnStepSmoke()
                    }
                }
            }

        case .unholstering:
            animTimer += dt
            let dur = unholsterFrames[animFrameIndex].1
            if animTimer >= dur {
                animTimer -= dur
                animFrameIndex += 1
                if animFrameIndex >= unholsterFrames.count {
                    animState = .idle
                    animFrameIndex = 0
                    animTimer = 0.0
                    currentCf = 0
                } else {
                    currentCf = unholsterFrames[animFrameIndex].0
                }
            }
        }

        let camLerp = CGFloat(min(1.0, dt * 8.5))
        cameraX += (playerX - cameraX) * camLerp

        for i in smokes.indices.reversed() {
            smokes[i].age += dt
            smokes[i].x += smokes[i].vx * CGFloat(dt)
            smokes[i].y += smokes[i].vy * CGFloat(dt)
            if smokes[i].age >= smokes[i].lifetime {
                smokes.remove(at: i)
            }
        }

        updateTargetedNPC()
        frameTick &+= 1
    }

    private func spawnStepSmoke() {
        if smokes.count > 24 { return }
        let backDir: CGFloat = facingRight ? -1.0 : 1.0
        smokes.append(
            LobbySmokeParticle(
                x: playerX + backDir * 8.0,
                y: Self.floorTopY - 3.0,
                vx: backDir * 22.0,
                vy: -11.0,
                scale: 0.25,
                age: 0.0,
                lifetime: 0.24
            )
        )
    }
}
