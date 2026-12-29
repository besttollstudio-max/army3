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

/// Engine điều khiển nhân vật trên nền gạch phẳng bằng đúng ma trận CF[30][7][3] gốc (KHÔNG lưu nhân vật).
final class BrickLobbyEngine: ObservableObject {
    static let virtualHeight: CGFloat = 390.0

    @Published var frameTick: UInt64 = 0
    @Published var loadout: ArmyOriginalLoadout

    let playerName: String

    var playerX: CGFloat = 1100.0
    var facingRight: Bool = true
    var cameraX: CGFloat = 1100.0
    var inputMoveDir: Int = 0 // -1 trái, 0 đứng, +1 phải

    var animState: BrickLobbyAnimState = .idle
    var currentFrameIndex: Int = 0
    var dust: [BrickDustParticle] = []

    private var animTimer: Double = 0.0
    private var animFrameIndex: Int = 0
    private var displayLink: BrickLobbyDisplayLink?

    // Khung hình gốc CF[30]:
    // Idle: 0, 1 | Holster: 10->9->8->7 | Run: 2, 3, 4, 5, 6 | Aim: 17, 16, 11, 12, 13, 14, 15
    private let holsterFrames: [Int] = [10, 9, 8, 7]
    private let unholsterFrames: [Int] = [7, 8, 9, 10]
    private let runFrames: [Int] = [2, 3, 4, 5, 6]
    private let aimSweepFrames: [(Int, Double)] = [
        (17, 0.042), (16, 0.042), (11, 0.050),
        (12, 0.042), (13, 0.042), (14, 0.042), (15, 0.065),
        (14, 0.042), (13, 0.042), (12, 0.042), (11, 0.045),
        (16, 0.042), (17, 0.042)
    ]

    var floorTopRatio: CGFloat {
        CGFloat(min(max(LiveAssetManager.shared.config.floorTopRatio, 0.50), 0.85))
    }

    var floorTopY: CGFloat {
        Self.virtualHeight * floorTopRatio
    }

    var brickTileSize: CGFloat {
        CGFloat(min(max(LiveAssetManager.shared.config.brickTileSize, 16.0), 64.0))
    }

    var worldWidth: CGFloat {
        CGFloat(max(LiveAssetManager.shared.config.worldWidth, 900.0))
    }

    var characterScale: CGFloat {
        CGFloat(min(max(LiveAssetManager.shared.config.characterScale, 0.18), 0.65))
    }

    var runSpeed: CGFloat {
        CGFloat(min(max(LiveAssetManager.shared.config.runSpeed, 120.0), 600.0))
    }

    init(playerName: String, loadout: ArmyOriginalLoadout) {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.playerName = trimmed.isEmpty ? "Chiến Binh" : trimmed
        self.loadout = loadout
        let midX = CGFloat(max(LiveAssetManager.shared.config.worldWidth, 900.0)) * 0.5
        self.playerX = midX
        self.cameraX = midX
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
        currentFrameIndex = aimSweepFrames[0].0
    }

    private func step(dt: Double) {
        let cfg = LiveAssetManager.shared.config
        let minWalkX: CGFloat = 56.0
        let maxWalkX: CGFloat = max(minWalkX + 100.0, worldWidth - 56.0)
        let wantsRun = (inputMoveDir != 0)

        if wantsRun {
            facingRight = (inputMoveDir > 0)
            let dx = CGFloat(inputMoveDir) * runSpeed * CGFloat(dt)
            playerX = min(max(playerX + dx, minWalkX), maxWalkX)
        } else {
            playerX = min(max(playerX, minWalkX), maxWalkX)
        }

        let camLerp = min(1.0, CGFloat(dt) * 10.5)
        cameraX += (playerX - cameraX) * camLerp

        let holsterDt = max(0.008, cfg.holsterFrameMs / 1000.0)
        let unholsterDt = max(0.008, cfg.unholsterFrameMs / 1000.0)
        let runDt = max(0.018, cfg.runFrameMs / 1000.0)

        switch animState {
        case .idle:
            if wantsRun {
                animState = .holstering
                animFrameIndex = 0
                animTimer = 0.0
                currentFrameIndex = holsterFrames[0]
            } else {
                animTimer += dt
                let cycle = animTimer.truncatingRemainder(dividingBy: 0.280)
                currentFrameIndex = cycle < 0.170 ? 0 : 1
            }

        case .aiming:
            if wantsRun {
                animState = .holstering
                animFrameIndex = 0
                animTimer = 0.0
                currentFrameIndex = holsterFrames[0]
            } else {
                animTimer += dt
                let cur = aimSweepFrames[min(animFrameIndex, aimSweepFrames.count - 1)]
                currentFrameIndex = cur.0
                if animTimer >= cur.1 {
                    animTimer -= cur.1
                    animFrameIndex += 1
                    if animFrameIndex >= aimSweepFrames.count {
                        animState = .idle
                        animFrameIndex = 0
                        animTimer = 0.0
                        currentFrameIndex = 0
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
                currentFrameIndex = holsterFrames[min(animFrameIndex, holsterFrames.count - 1)]
                if animTimer >= holsterDt {
                    animTimer -= holsterDt
                    animFrameIndex += 1
                    if animFrameIndex >= holsterFrames.count {
                        animState = .running
                        animFrameIndex = 0
                        animTimer = 0.0
                        currentFrameIndex = runFrames[0]
                    }
                }
            }

        case .running:
            if !wantsRun {
                animState = .unholstering
                animFrameIndex = 0
                animTimer = 0.0
                currentFrameIndex = unholsterFrames[0]
            } else {
                animTimer += dt
                currentFrameIndex = runFrames[animFrameIndex % runFrames.count]
                if animTimer >= runDt {
                    animTimer -= runDt
                    animFrameIndex = (animFrameIndex + 1) % runFrames.count
                    let nextF = runFrames[animFrameIndex]
                    if nextF == 3 || nextF == 6 {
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
                currentFrameIndex = unholsterFrames[min(animFrameIndex, unholsterFrames.count - 1)]
                if animTimer >= unholsterDt {
                    animTimer -= unholsterDt
                    animFrameIndex += 1
                    if animFrameIndex >= unholsterFrames.count {
                        animState = .idle
                        animFrameIndex = 0
                        animTimer = 0.0
                        currentFrameIndex = 0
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
                y: floorTopY - 2.0,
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
