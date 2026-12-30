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

/// CADisplayLink 60 FPS chuẩn iOS 16+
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

/// Engine Sảnh Chính gốc Mobi Army 3 (lưới map1 50×20, 1 ô = 28.8pt trên khung ảo 390pt, chưa có NPC).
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
    static let runSpeed: CGFloat = 260.0

    @Published var frameTick: UInt64 = 0

    let playerName: String
    let loadout: ArmyClassicLoadout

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
    private var displayLink: CityLobbyDisplayLink?

    private let holsterFrames: [(Int, Double)] = [
        (10, 0.032), (9, 0.035), (8, 0.035), (7, 0.036)
    ]
    private let unholsterFrames: [(Int, Double)] = [
        (7, 0.034), (8, 0.034), (9, 0.034), (10, 0.034)
    ]
    private let runFrames: [(Int, Double)] = [
        (2, 0.056), (3, 0.056), (4, 0.056), (5, 0.056), (6, 0.056)
    ]
    private let aimFireFrames: [(Int, Double)] = [
        (11, 0.055), (12, 0.055), (13, 0.075), (25, 0.085), (13, 0.075), (11, 0.055)
    ]

    init(playerName: String, loadout: ArmyClassicLoadout) {
        self.playerName = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.loadout = loadout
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

    func triggerAimShot() {
        guard animState != .aiming else { return }
        animState = .aiming
        animFrameIndex = 0
        animTimer = 0.0
        currentCf = aimFireFrames[0].0
    }

    private func fireShell() {
        let dir: CGFloat = facingRight ? 1.0 : -1.0
        let muzzleX = playerX + dir * 24.0
        let muzzleY = Self.floorTopY - 34.0
        shells.append(
            LobbyShellProjectile(
                x: muzzleX,
                y: muzzleY,
                vx: dir * 245.0,
                vy: -255.0,
                age: 0.0,
                smokeTimer: 0.0
            )
        )
        for _ in 0..<4 {
            smokes.append(
                LobbySmokeParticle(
                    x: muzzleX,
                    y: muzzleY,
                    vx: dir * CGFloat.random(in: 24.0...58.0),
                    vy: CGFloat.random(in: -38.0 ... -12.0),
                    scale: CGFloat.random(in: 0.24...0.34),
                    age: 0.0,
                    lifetime: 0.30
                )
            )
        }
    }

    private func step(dt: Double) {
        elapsedTime += dt
        let dir = inputMoveDir

        if dir != 0 {
            facingRight = dir > 0
            if animState == .idle || animState == .unholstering || animState == .aiming {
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
                let nextX = playerX + CGFloat(dir) * Self.runSpeed * CGFloat(dt)
                playerX = min(max(nextX, Self.minWalkX), Self.maxWalkX)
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

        case .aiming:
            animTimer += dt
            let dur = aimFireFrames[animFrameIndex].1
            if animTimer >= dur {
                animTimer -= dur
                animFrameIndex += 1
                if animFrameIndex == 3 {
                    fireShell()
                }
                if animFrameIndex >= aimFireFrames.count {
                    animState = .idle
                    animFrameIndex = 0
                    animTimer = 0.0
                    currentCf = 0
                } else {
                    currentCf = aimFireFrames[animFrameIndex].0
                }
            }
        }

        // Camera mượt bám nhân vật
        let camLerp = CGFloat(min(1.0, dt * 8.5))
        cameraX += (playerX - cameraX) * camLerp

        // Đạn bay parabol & vụ nổ
        for i in shells.indices.reversed() {
            shells[i].age += dt
            shells[i].vy += 420.0 * CGFloat(dt)
            shells[i].x += shells[i].vx * CGFloat(dt)
            shells[i].y += shells[i].vy * CGFloat(dt)
            shells[i].smokeTimer += dt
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
