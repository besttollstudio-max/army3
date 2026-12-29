import SwiftUI
import UIKit

/// Bộ vẽ nhân vật Army 3 dùng chung cho màn chọn nhân vật và màn sảnh nền gạch.
/// Vẽ đúng 18 tư thế từ 6 khe trang bị tách rời (Tóc, Nón, Thân, Chân, Balo, Vũ khí) theo tọa độ & Z-order trong army3_rig.json.
enum ArmyCharacterRenderer {
    static func draw(
        in context: inout GraphicsContext,
        poseId: String,
        loadout: ArmyCharacterLoadout,
        footX: CGFloat,
        footY: CGFloat,
        groundY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        showGroundShadow: Bool = true
    ) {
        let store = ArmyCharacterAssetStore.shared
        guard let rig = store.rig,
              let pose = store.pose(for: poseId) ?? store.pose(for: "P08") else {
            return
        }

        let anchorX = CGFloat(rig.anchorX)
        let anchorY = CGFloat(rig.anchorY)

        if showGroundShadow {
            let shadowRx: CGFloat = 44.0 * scale
            let shadowRy: CGFloat = 11.5 * scale
            let shadowCx = footX
            let shadowCy = groundY - 4.0 * scale
            let shadowRect = CGRect(
                x: shadowCx - shadowRx,
                y: shadowCy - shadowRy,
                width: shadowRx * 2.0,
                height: shadowRy * 2.0
            )
            let grad = Gradient(stops: [
                .init(color: Color.black.opacity(0.40), location: 0.0),
                .init(color: Color.black.opacity(0.24), location: 0.65),
                .init(color: Color.clear, location: 1.0)
            ])
            context.fill(
                Path(ellipseIn: shadowRect),
                with: .radialGradient(
                    grad,
                    center: CGPoint(x: shadowCx, y: shadowCy),
                    startRadius: 1.0,
                    endRadius: max(2.0, shadowRx)
                )
            )
        }

        let sheetScale = CGFloat(rig.scaleVsSheet)
        context.drawLayer { layer in
            layer.translateBy(x: footX, y: footY)
            layer.scaleBy(x: (facingRight ? 1.0 : -1.0) * scale, y: scale)
            layer.translateBy(x: -anchorX, y: -anchorY)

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

/// Khung xem trước nhân vật trong ô vuông xanh (giữ nguyên 100% hiển thị giống video gốc).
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
                guard let rig = store.rig else { return }

                let rigW = CGFloat(rig.canvasWidth)
                let rigH = CGFloat(rig.canvasHeight)
                let fitScale = min(size.width / rigW, size.height / rigH) * 0.96
                let originX = (size.width - rigW * fitScale) * 0.5 + 3.0 * fitScale
                let originY = (size.height - rigH * fitScale) * 0.5 + 2.0 * fitScale

                let footX = originX + CGFloat(rig.anchorX) * fitScale
                let footY = originY + CGFloat(rig.anchorY) * fitScale

                ArmyCharacterRenderer.draw(
                    in: &context,
                    poseId: poseId,
                    loadout: loadout,
                    footX: footX,
                    footY: footY,
                    groundY: footY,
                    scale: fitScale,
                    facingRight: facingRight,
                    showGroundShadow: showGroundShadow
                )
            }
        }
        .allowsHitTesting(false)
    }
}
