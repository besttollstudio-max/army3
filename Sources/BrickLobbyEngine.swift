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

/// Engine điều khiển nhân vật trên nền gạch phẳng chuẩn Mobi Army 3 (chỉ giữ trạng thái tạm trên RAM, KHÔNG lưu nhân vật).
final class BrickLobbyEngine: ObservableObject {
    // Thông số đo khớp video gốc Mobi Army 3 (quy đổi theo chiều cao chuẩn 390pt):
    // - Mặt sàn ở 70% chiều cao màn hình -> nền gạch vuông chiếm đúng 30% phía dưới (4 hàng gạch 28.7x28.7pt)
    // - Chiều cao nhân vật ~10.8% H (42-43pt ≈ 1.48 ô gạch) -> characterScale = 0.31
    // - Tốc độ chạy ~11.5 ô gạch/giây -> 330 pt/giây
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

    let playerName: String
    let loadout: ArmyCharacterLoadout

    var playerX: CGFloat = 1100.0
    var facingRight: Bool = true
    var cameraX: CGFloat = 1100.0
    var inputMoveDir: Int = 0 // -1 trái, 0 đứng, +1 phải

    var animState: BrickLobbyAnimState = .idle
    var currentPoseId: String = "P08"
    var dust: [BrickDustParticle] = []

    private var animTimer: Double = 0.0
    private var animFrameIndex: Int = 0
    private var displayLink: BrickLobbyDisplayLink?

    private let holsterFrames: [(String, Double)] = [
        ("P09", 0.032), ("P10", 0.035), ("P11", 0.035), ("P12", 0.036)
    ]
    private let unholsterFrames: [(String, Double)] = [
        ("P12", 0.034), ("P11", 0.034), ("P10", 0.034), ("P09", 0.034)
    ]
    private let runFrames: [(String, Double)] = [
        ("P13", 0.044), ("P14", 0.034), ("P15", 0.046), ("P16", 0.042)
    ]
    private let aimSweepFrames: [(String, Double)] = [
        ("P00", 0.040), ("P01", 0.040), ("P02", 0.050),
        ("P03", 0.040), ("P04", 0.040), ("P05", 0.040),
        ("P06", 0.060),
        ("P05", 0.040), ("P04", 0.040), ("P03", 0.040),
        ("P02", 0.045), ("P01", 0.040), ("P00", 0.040)
    ]

    init(playerName: String, loadout: ArmyCharacterLoadout) {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        self.playerName = trimmed.isEmpty ? "Chiến Binh" : trimmed
        self.loadout = loadout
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
        currentPoseId = aimSweepFrames[0].0
    }

    private func step(dt: Double) {
        let wantsRun = (inputMoveDir != 0)
        if wantsRun {
            facingRight = (inputMoveDir > 0)
            let dx = CGFloat(inputMoveDir) * Self.runSpeed * CGFloat(dt)
            playerX = min(max(playerX + dx, Self.minWalkX), Self.maxWalkX)
        }

        // Camera bám chặt tốc độ chạy ngang (khớp cảm giác lướt sảnh gốc)
        let camLerp = min(1.0, CGFloat(dt) * 10.0)
        cameraX += (playerX - cameraX) * camLerp

        // Cập nhật trạng thái 18 tư thế chuẩn video gốc
        switch animState {
        case .idle:
            if wantsRun {
                animState = .holstering
                animFrameIndex = 0
                animTimer = 0.0
                currentPoseId = holsterFrames[0].0
            } else {
                animTimer += dt
                let cycle = animTimer.truncatingRemainder(dividingBy: 0.270)
                currentPoseId = cycle < 0.085 ? "P07" : "P08"
            }

        case .aiming:
            if wantsRun {
                animState = .holstering
                animFrameIndex = 0
                animTimer = 0.0
                currentPoseId = holsterFrames[0].0
            } else {
                animTimer += dt
                let cur = aimSweepFrames[min(animFrameIndex, aimSweepFrames.count - 1)]
                currentPoseId = cur.0
                if animTimer >= cur.1 {
                    animTimer -= cur.1
                    animFrameIndex += 1
                    if animFrameIndex >= aimSweepFrames.count {
                        animState = .idle
                        animFrameIndex = 0
                        animTimer = 0.0
                        currentPoseId = "P08"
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
                currentPoseId = cur.0
                if animTimer >= cur.1 {
                    animTimer -= cur.1
                    animFrameIndex += 1
                    if animFrameIndex >= holsterFrames.count {
                        animState = .running
                        animFrameIndex = 0
                        animTimer = 0.0
                        currentPoseId = runFrames[0].0
                    }
                }
            }

        case .running:
            if !wantsRun {
                animState = .unholstering
                animFrameIndex = 0
                animTimer = 0.0
                currentPoseId = unholsterFrames[0].0
            } else {
                animTimer += dt
                let cur = runFrames[animFrameIndex % runFrames.count]
                currentPoseId = cur.0
                if animTimer >= cur.1 {
                    animTimer -= cur.1
                    animFrameIndex = (animFrameIndex + 1) % runFrames.count
                    let nextPose = runFrames[animFrameIndex].0
                    if nextPose == "P14" || nextPose == "P16" {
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
                currentPoseId = cur.0
                if animTimer >= cur.1 {
                    animTimer -= cur.1
                    animFrameIndex += 1
                    if animFrameIndex >= unholsterFrames.count {
                        animState = .idle
                        animFrameIndex = 0
                        animTimer = 0.0
                        currentPoseId = "P08"
                    }
                }
            }
        }

        // Cập nhật bụi bước chân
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
