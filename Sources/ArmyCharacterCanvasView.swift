import SwiftUI
import UIKit

/// Render nhân vật Army 3 ghép từ 6 khe trang bị độc lập theo đúng tọa độ & Z-order trong army3_rig.json.
/// Hỗ trợ lật hướng trái/phải quanh điểm neo chân (anchorX) để tái sử dụng thẳng cho bản đồ chiến đấu.
struct ArmyCharacterPreviewView: View {
    let loadout: ArmyCharacterLoadout
    var facingRight: Bool = true
    var sequencer: ArmyPreviewSequencer = .videoShowcase
    var showGroundShadow: Bool = true

    @State private var startTime: Double = Date().timeIntervalSinceReferenceDate

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = max(0.0, timeline.date.timeIntervalSinceReferenceDate - startTime)
            let poseId = sequencer.poseId(at: elapsed)

            Canvas { context, size in
                let store = ArmyCharacterAssetStore.shared
                guard let rig = store.rig,
                      let pose = store.pose(for: poseId) ?? store.pose(for: "P08") else {
                    return
                }

                // Tỷ lệ vừa khít khung vuông xanh 68x68*s giống hệt tỷ lệ hiển thị trong video gốc
                let rigW = CGFloat(rig.canvasWidth)
                let rigH = CGFloat(rig.canvasHeight)
                let fitScale = min(size.width / rigW, size.height / rigH) * 0.96

                // Căn tâm thị giác nhân vật (x≈101, chân y≈199) vào chính giữa & sát đáy khung
                let originX = (size.width - rigW * fitScale) * 0.5 + 3.0 * fitScale
                let originY = (size.height - rigH * fitScale) * 0.5 + 2.0 * fitScale

                context.drawLayer { layer in
                    layer.translateBy(x: originX, y: originY)
                    layer.scaleBy(x: fitScale, y: fitScale)

                    if !facingRight {
                        let pivotX = CGFloat(rig.anchorX)
                        layer.translateBy(x: pivotX, y: 0.0)
                        layer.scaleBy(x: -1.0, y: 1.0)
                        layer.translateBy(x: -pivotX, y: 0.0)
                    }

                    // 1. Bóng đổ elip cố định dưới hai bàn chân (khớp vị trí anchor_ground của video gốc)
                    if showGroundShadow {
                        let shadowCx = CGFloat(rig.anchorX)
                        let shadowCy = CGFloat(rig.anchorY) - 7.0
                        let shadowRx: CGFloat = 44.0
                        let shadowRy: CGFloat = 12.5
                        let shadowRect = CGRect(
                            x: shadowCx - shadowRx,
                            y: shadowCy - shadowRy,
                            width: shadowRx * 2.0,
                            height: shadowRy * 2.0
                        )
                        let grad = Gradient(stops: [
                            .init(color: Color.black.opacity(0.38), location: 0.0),
                            .init(color: Color.black.opacity(0.28), location: 0.65),
                            .init(color: Color.clear, location: 1.0)
                        ])
                        layer.fill(
                            Path(ellipseIn: shadowRect),
                            with: .radialGradient(
                                grad,
                                center: CGPoint(x: shadowCx, y: shadowCy),
                                startRadius: 2.0,
                                endRadius: shadowRx
                            )
                        )
                    }

                    // 2. Vẽ từng lớp bộ phận theo đúng thứ tự Z-order của pose
                    let sheetScale = CGFloat(rig.scaleVsSheet)
                    for item in pose.layers {
                        let sprites = store.resolveSprites(
                            role: item.role,
                            part: item.part,
                            loadout: loadout
                        )
                        for uiImg in sprites {
                            let resolved = layer.resolve(Image(uiImage: uiImg))
                            let drawW = uiImg.size.width * sheetScale
                            let drawH = uiImg.size.height * sheetScale
                            let drawRect = CGRect(
                                x: CGFloat(item.dx),
                                y: CGFloat(item.dy),
                                width: drawW,
                                height: drawH
                            )
                            layer.draw(resolved, in: drawRect)
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}
