import Foundation
import CoreGraphics
import QuartzCore
import Combine

enum ClassicLobbyAnimState: Equatable {
    case idle
    case holstering
    case running
    case unholstering
    case aiming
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

struct LobbyShellProjectile: Identifiable {
    let id: UUID = UUID()
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var age: Double
    var smokeTimer: Double
}

struct LobbyExplosionEffect: Identifiable {
    let id: UUID = UUID()
    var x: CGFloat
    var y: CGFloat
    var age: Double
    var duration: Double
    var scale: CGFloat
}

/// CADisplayLink 60 FPS tương thích iOS 16.0+
final class ClassicLobbyDisplayLink {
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

/// Engine Sảnh Chính gốc 100% Mobi Army 3 (lưới map1 50x20 ô, mỗi ô 24x24 x1 = 96x96 x4 -> 28.8pt trên khung ảo 390pt).
final class ClassicLobbyEngine: ObservableObject {
    // Tỷ lệ đồng bộ tuyệt đối 1:1 giữa map1, đạo cụ itemmap1 và nhân vật 30-frame:
    // 1 px x4 = 0.30 pt | 1 px x1 = 1.20 pt | 1 ô gạch 24 x1 = 96 x4 = 28.8 pt
    // 4 hàng gạch sàn (hàng 15..18) = 115.2 pt (~29.5% chiều cao 390 pt) -> mặt sàn ở y = 274.8 pt
    static let virtualHeight: CGFloat = 390.0
    static let x4ToVirtual: CGFloat = 0.30
    static let x1ToVirtual: CGFloat = 1.20
    static let tileSize: CGFloat = 24.0 * x1ToVirtual       // 28.8 pt
    static let mapCols: Int = 50
    static let mapRows: Int = 20
    static let floorRow: Int = 15                           // Hàng mặt sàn chính xác từ res/rpg/map1
    static let floorTopY: CGFloat = virtualHeight - 4.0 * tileSize // 274.8 pt
    static let worldOriginY: CGFloat = floorTopY - CGFloat(floorRow) * tileSize
    static let worldWidth: CGFloat = CGFloat(mapCols) * tileSize   // 1440.0 pt (cột 0..49)
    static let minWalkX: CGFloat = tileSize + 18.0          // Chặn đúng tường biên cột 0
    static let maxWalkX: CGFloat = CGFloat(mapCols - 1) * tileSize - 18.0 // Chặn đúng tường biên cột 49
    static let runSpeed: CGFloat = 260.0                    // Tốc độ chạy chuẩn gốc (~9 ô gạch/giây)

    @Published var frameTick: UInt64 = 0

    let playerName: String
    let loadout: ArmyClassicLoadout

    // Điểm xuất phát chính giữa Sảnh Chính (cột 24)
    var playerX: CGFloat = 24.0 * tileSize
    var facingRight: Bool = true
    var cameraX: CGFloat = 24.0 * tileSize
    var inputMoveDir: Int = 0

    var animState: ClassicLobbyAnimState = .idle
    var currentCf: Int = 0
    var elapsedTime: Double = 0.0
    var smokes: [LobbySmokeParticle] = []
    var shells: [LobbyShellProjectile] = []
    var explosions: [LobbyExplosionEffect] = []

    private var animTimer: Double = 0.0
    private var animFrameIndex: Int = 0
    private var displayLink: ClassicLobbyDisplayLink?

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
        (17, 0.038), (16, 0.038), (11, 0.042), (12, 0.038),
        (13, 0.042), (14, 0.038), (15, 0.050), (27, 0.070),
        (15, 0.042), (13, 0.042), (25, 0.070), (11, 0.045),
        (23, 0.070), (11, 0.045)
    ]

    init(playerName: String, loadout: ArmyClassicLoadout) {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.playerName = trimmed.isEmpty ? "Chiến Binh" : trimmed
        self.loadout = loadout
    }

    func start() {
        if displayLink == nil {
            displayLink = ClassicLobbyDisplayLink { [weak self] dt in
                self?.step(dt: dt)
            }
        }
        displayLink?.start()
    }

    func stop() {
        displayLink?.stop()
    }

    func triggerAimAndFire() {
        guard inputMoveDir == 0 else { return }
        animState = .aiming
        animFrameIndex = 0
        animTimer = 0.0
        currentCf = aimSweepFrames[0].0

        let dir: CGFloat = facingRight ? 1.0 : -1.0
        let rad: Double = 40.0 * Double.pi / 180.0
        let speed: CGFloat = 370.0
        shells.append(
            LobbyShellProjectile(
                x: playerX + dir * 22.0,
                y: Self.floorTopY - 25.0,
                vx: CGFloat(Foundation.cos(rad)) * speed * dir,
                vy: -CGFloat(Foundation.sin(rad)) * speed,
                age: 0.0,
                smokeTimer: 0.0
            )
        )
    }

    private func step(dt: Double) {
        elapsedTime += dt

        let wantsRun = (inputMoveDir != 0)
        if wantsRun {
            facingRight = (inputMoveDir > 0)
            let dx = CGFloat(inputMoveDir) * Self.runSpeed * CGFloat(dt)
            playerX = min(max(playerX + dx, Self.minWalkX), Self.maxWalkX)
        }

        let camLerp = min(1.0, CGFloat(dt) * 10.0)
        cameraX += (playerX - cameraX) * camLerp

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
                        spawnStepSmoke()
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

        let gravity: CGFloat = 540.0
        for i in shells.indices.reversed() {
            shells[i].age += dt
            shells[i].smokeTimer += dt
            shells[i].vy += gravity * CGFloat(dt)
            shells[i].x += shells[i].vx * CGFloat(dt)
            shells[i].y += shells[i].vy * CGFloat(dt)
            if shells[i].smokeTimer >= 0.032 {
                shells[i].smokeTimer = 0.0
                if smokes.count < 36 {
                    smokes.append(LobbySmokeParticle(x: shells[i].x, y: shells[i].y, vx: 0.0, vy: -8.0, scale: 0.24, age: 0.0, lifetime: 0.28))
                }
            }
            if shells[i].y >= Self.floorTopY || shells[i].age > 2.5 {
                explosions.append(LobbyExplosionEffect(x: shells[i].x, y: Self.floorTopY - 2.0, age: 0.0, duration: 0.40, scale: 0.54))
                shells.remove(at: i)
            }
        }

        for i in explosions.indices.reversed() {
            explosions[i].age += dt
            if explosions[i].age >= explosions[i].duration {
                explosions.remove(at: i)
            }
        }

        for i in smokes.indices.reversed() {
            smokes[i].age += dt
            smokes[i].x += smokes[i].vx * CGFloat(dt)
            smokes[i].y += smokes[i].vy * CGFloat(dt)
            if smokes[i].age >= smokes[i].lifetime {
                smokes.remove(at: i)
            }
        }

        frameTick &+= 1
    }

    private func spawnStepSmoke() {
        if smokes.count > 28 { return }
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
