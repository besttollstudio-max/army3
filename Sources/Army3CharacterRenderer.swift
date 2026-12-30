import SwiftUI
import UIKit

/// Bộ vẽ nhân vật Mobi Army 3 chuẩn 100% tọa độ gốc ($ias::$Tvd + dataPart + dataImage × 4 + bóng gốc bong.png).
enum ArmyCharacterRenderer {
    static let previewCanvasW: CGFloat = 212.0
    static let previewCanvasH: CGFloat = 208.0
    static let previewAnchorX: CGFloat = 88.0
    static let previewAnchorY: CGFloat = 194.0

    static func draw(
        in context: inout GraphicsContext,
        cf: Int,
        loadout: ArmyClassicLoadout,
        footX: CGFloat,
        footY: CGFloat,
        groundY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        showGroundShadow: Bool = true
    ) {
        let store = Army3AssetStore.shared
        let layers = store.resolveLayers(cf: cf, loadout: loadout)
        guard !layers.isEmpty else { return }

        // Bóng chân nguyên bản từ x4/gui2/bong.png (92×28)
        if showGroundShadow {
            if let shadowImg = store.uiImage(named: "bong.png") {
                let sw = shadowImg.size.width * scale * 0.96
                let sh = shadowImg.size.height * scale * 0.96
                let rect = CGRect(
                    x: footX - sw * 0.5,
                    y: groundY - sh * 0.42,
                    width: sw,
                    height: sh
                )
                context.draw(context.resolve(Image(uiImage: shadowImg)), in: rect)
            } else {
                let shadowRect = CGRect(x: footX - 38.0 * scale, y: groundY - 9.0 * scale, width: 76.0 * scale, height: 18.0 * scale)
                context.fill(Path(ellipseIn: shadowRect), with: .color(Color.black.opacity(0.35)))
            }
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

/// Khung xem trước nhân vật 30-frame gốc đặt trực tiếp trên khung xanh của màn Chọn Nhân Vật.
struct ArmyCharacterPreviewView: View {
    let loadout: ArmyClassicLoadout
    var facingRight: Bool = true
    var showGroundShadow: Bool = true

    @State private var startTime: Double = Date().timeIntervalSinceReferenceDate

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = max(0.0, timeline.date.timeIntervalSinceReferenceDate - startTime)
            let cf = ArmyPreviewSequencer.classicShowcase.cf(at: elapsed)

            Canvas { context, size in
                let rigW = ArmyCharacterRenderer.previewCanvasW
                let rigH = ArmyCharacterRenderer.previewCanvasH
                let fitScale = min(size.width / rigW, size.height / rigH) * 0.98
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
