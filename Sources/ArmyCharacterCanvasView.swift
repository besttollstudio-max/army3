import SwiftUI
import UIKit

/// Bộ vẽ nhân vật Mobi Army 3 chuẩn 100% công thức tọa độ gốc ($ias::$Tvd + dataPart + dataImage × 4).
enum ArmyCharacterRenderer {
    static let previewCanvasW: CGFloat = 212.0
    static let previewCanvasH: CGFloat = 208.0
    static let previewAnchorX: CGFloat = 86.0
    static let previewAnchorY: CGFloat = 196.0

    static func draw(
        in context: inout GraphicsContext,
        cf: Int,
        loadout: ArmyCharacterLoadout,
        footX: CGFloat,
        footY: CGFloat,
        groundY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        showGroundShadow: Bool = true
    ) {
        let store = ArmyCharacterAssetStore.shared
        let layers = store.resolveLayers(cf: cf, loadout: loadout)
        guard !layers.isEmpty else { return }

        if showGroundShadow {
            let shadowRx: CGFloat = 42.0 * scale
            let shadowRy: CGFloat = 10.5 * scale
            let shadowCx = footX
            let shadowCy = groundY + 1.0 * scale
            let shadowRect = CGRect(
                x: shadowCx - shadowRx,
                y: shadowCy - shadowRy,
                width: shadowRx * 2.0,
                height: shadowRy * 2.0
            )
            let grad = Gradient(stops: [
                .init(color: Color.black.opacity(0.42), location: 0.0),
                .init(color: Color.black.opacity(0.24), location: 0.62),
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

        context.drawLayer { layer in
            layer.translateBy(x: footX, y: footY)
            layer.scaleBy(x: (facingRight ? 1.0 : -1.0) * scale, y: scale)

            for item in layers {
                let resolved = layer.resolve(Image(uiImage: item.image))
                let drawRect = CGRect(
                    x: item.dx,
                    y: item.dy,
                    width: item.image.size.width,
                    height: item.image.size.height
                )
                layer.draw(resolved, in: drawRect)
            }
        }
    }
}

/// Bộ vẽ 7 NPC Sảnh Chính chuẩn gốc giải mã từ 4Small9661..4Small9667 (npc_0..npc_6.png).
/// Mô phỏng đúng hiệu ứng thở trong Npc::$ikt (phần chân 1/7 giữ yên trên sàn, phần thân trên nhấp nhô nhẹ mỗi 600ms).
enum ArmyOriginalNPCRenderer {
    static func draw(
        in context: inout GraphicsContext,
        spriteName: String,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        isBreathingDown: Bool,
        isHighlighted: Bool
    ) {
        guard let uiImg = ArmyCharacterAssetStore.shared.lobbyImage(named: spriteName) else { return }

        let drawW = uiImg.size.width * scale
        let drawH = uiImg.size.height * scale

        // Bóng chân NPC
        let shadowRx = max(14.0, drawW * 0.34)
        let shadowRy: CGFloat = 4.2
        let shadowRect = CGRect(x: footX - shadowRx, y: footY - shadowRy * 0.8, width: shadowRx * 2.0, height: shadowRy * 2.0)
        context.fill(
            Path(ellipseIn: shadowRect),
            with: .color(Color.black.opacity(0.36))
        )

        if isHighlighted {
            let ringRect = CGRect(x: footX - shadowRx * 1.15, y: footY - shadowRy * 1.2, width: shadowRx * 2.3, height: shadowRy * 2.4)
            context.stroke(
                Path(ellipseIn: ringRect),
                with: .color(Color(red: 255.0 / 255.0, green: 222.0 / 255.0, blue: 72.0 / 255.0).opacity(0.95)),
                lineWidth: 1.5
            )
        }

        let bobY: CGFloat = isBreathingDown ? 1.1 : 0.0
        context.drawLayer { layer in
            layer.translateBy(x: footX, y: footY)
            layer.scaleBy(x: facingRight ? 1.0 : -1.0, y: 1.0)
            let resolved = layer.resolve(Image(uiImage: uiImg))
            // Giữ chân chạm sàn chắc chắn, thân hơi nén nhẹ 1.1pt tạo nhịp thở mượt như Npc::$ikt
            let rect = CGRect(
                x: -drawW * 0.5,
                y: -drawH + bobY,
                width: drawW,
                height: drawH - bobY * 0.35
            )
            layer.draw(resolved, in: rect)
        }
    }
}

/// Khung xem trước nhân vật 30-frame gốc trong ô xanh biển của màn Chọn Nhân Vật.
struct ArmyCharacterPreviewView: View {
    let loadout: ArmyCharacterLoadout
    var facingRight: Bool = true
    var poseMode: ArmyPreviewPoseMode = .auto
    var showGroundShadow: Bool = true

    @State private var startTime: Double = Date().timeIntervalSinceReferenceDate

    var body: some View {
        let sequencer = ArmyPreviewSequencer.sequencer(for: poseMode)
        TimelineView(.animation) { timeline in
            let elapsed = max(0.0, timeline.date.timeIntervalSinceReferenceDate - startTime)
            let cf = sequencer.cf(at: elapsed)

            Canvas { context, size in
                let rigW = ArmyCharacterRenderer.previewCanvasW
                let rigH = ArmyCharacterRenderer.previewCanvasH
                let fitScale = min(size.width / rigW, size.height / rigH) * 0.96
                let originX = (size.width - rigW * fitScale) * 0.5
                let originY = (size.height - rigH * fitScale) * 0.5

                let footX = originX + ArmyCharacterRenderer.previewAnchorX * fitScale
                let footY = originY + ArmyCharacterRenderer.previewAnchorY * fitScale

                ArmyCharacterRenderer.draw(
                    in: &context,
                    cf: cf,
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
