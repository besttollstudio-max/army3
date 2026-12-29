import SwiftUI

struct HDCharacterView: View {
    let headIdx: Int
    let animMode: CharAnimMode
    let aimStep: Int
    let holsterStep: Int
    let animTick: Int
    let facingRight: Bool
    let frameSize: CGFloat
    var showMuzzleFlash: Bool = false

    private static let aimAssets = [
        "hd_aim_m45", "hd_aim_m22", "hd_aim_0", "hd_aim_p22", "hd_aim_p45", "hd_aim_p68", "hd_aim_p90"
    ]
    private static let holsterAssets = [
        "hd_holster_0", "hd_holster_1", "hd_holster_2", "hd_holster_3"
    ]
    private static let runAssets = [
        "hd_run_0", "hd_run_1", "hd_run_2", "hd_run_3"
    ]

    private var currentAssetName: String {
        switch animMode {
        case .idle:
            // Idle 1 (100ms) <-> Idle 2 (200ms) at 60ms/tick => 2 ticks vs 3 ticks
            return (animTick % 5 < 2) ? "hd_idle_0" : "hd_idle_1"
        case .aim:
            let idx = max(0, min(6, aimStep))
            return Self.aimAssets[idx]
        case .holstering, .drawing:
            let idx = max(0, min(3, holsterStep))
            return Self.holsterAssets[idx]
        case .run:
            return Self.runAssets[animTick % Self.runAssets.count]
        }
    }

    private var hueShiftDeg: Double {
        switch headIdx % 5 {
        case 0: return 0
        case 1: return -55
        case 2: return 115
        case 3: return 180
        default: return 65
        }
    }

    var body: some View {
        let recoilX: CGFloat = showMuzzleFlash ? -2.5 : 0
        let aimDeg = Double(OfflineGameState.aimAnglesDeg[max(0, min(6, aimStep))])

        ZStack {
            // Subtle contact shadow under boots
            Ellipse()
                .fill(Color.black.opacity(0.28))
                .frame(width: frameSize * 0.42, height: frameSize * 0.09)
                .offset(y: frameSize * 0.44)

            // Crisp 17-frame HD sprite
            Image(currentAssetName)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: frameSize, height: frameSize)
                .hueRotation(.degrees(hueShiftDeg))
                .offset(x: recoilX)

            if showMuzzleFlash && animMode == .aim {
                let rad = aimDeg * .pi / 180.0
                let fx = CGFloat(cos(rad)) * frameSize * 0.36 + frameSize * 0.08
                let fy = -CGFloat(sin(rad)) * frameSize * 0.36 + frameSize * 0.04
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.white, Color(hex: 0xFFE650), Color(hex: 0xFF6B1A).opacity(0)],
                            center: .center,
                            startRadius: 1,
                            endRadius: frameSize * 0.16
                        )
                    )
                    .frame(width: frameSize * 0.32, height: frameSize * 0.32)
                    .offset(x: fx, y: fy)
            }
        }
        .scaleEffect(x: facingRight ? 1.0 : -1.0, y: 1.0)
    }
}
