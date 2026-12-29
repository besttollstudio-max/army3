import SwiftUI
import UIKit

/// Bộ vẽ nhân vật Mobi Army 3 chuẩn công thức gốc + Hào quang 2 lớp sau/trước (setaura_halo / neon / pad).
enum ArmyCharacterRenderer {
    static let previewCanvasW: CGFloat = 216.0
    static let previewCanvasH: CGFloat = 214.0
    static let previewAnchorX: CGFloat = 92.0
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
        showGroundShadow: Bool = true,
        elapsedTime: Double = 0.0
    ) {
        let store = ArmyCharacterAssetStore.shared
        let layers = store.resolveLayers(cf: cf, loadout: loadout)
        guard !layers.isEmpty else { return }

        // 1. Bóng mặt đất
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

        // 2. Lớp Hào Quang SAU nhân vật (setaura_*_sau)
        if loadout.aura != .none {
            drawAuraLayer(
                in: &context,
                aura: loadout.aura,
                isFront: false,
                footX: footX,
                footY: footY,
                scale: scale,
                elapsedTime: elapsedTime
            )
        }

        // 3. Các mảnh bộ phận nhân vật chuẩn Z-Order & tọa độ gốc (có hỗ trợ xoay mượt cho đồ 4Small* 1 góc)
        context.drawLayer { layer in
            layer.translateBy(x: footX, y: footY)
            layer.scaleBy(x: (facingRight ? 1.0 : -1.0) * scale, y: scale)

            for item in layers {
                let resolved = layer.resolve(Image(uiImage: item.image))
                let w = item.image.size.width
                let h = item.image.size.height

                if abs(item.rotationDeg) > 0.1 {
                    let px = item.dx + w * item.pivotX
                    let py = item.dy + h * item.pivotY
                    layer.drawLayer { rotLayer in
                        rotLayer.translateBy(x: px, y: py)
                        rotLayer.rotate(by: Angle(degrees: Double(item.rotationDeg)))
                        let localRect = CGRect(x: -w * item.pivotX, y: -h * item.pivotY, width: w, height: h)
                        rotLayer.draw(resolved, in: localRect)
                    }
                } else {
                    let drawRect = CGRect(x: item.dx, y: item.dy, width: w, height: h)
                    layer.draw(resolved, in: drawRect)
                }
            }
        }

        // 4. Lớp Hào Quang TRƯỚC nhân vật (setaura_*_truoc)
        if loadout.aura != .none {
            drawAuraLayer(
                in: &context,
                aura: loadout.aura,
                isFront: true,
                footX: footX,
                footY: footY,
                scale: scale,
                elapsedTime: elapsedTime
            )
        }
    }

    private static func drawAuraLayer(
        in context: inout GraphicsContext,
        aura: ArmyAuraKind,
        isFront: Bool,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        elapsedTime: Double
    ) {
        let store = ArmyCharacterAssetStore.shared
        let img: UIImage?
        let yLift: CGFloat
        let auraScale: CGFloat

        switch aura {
        case .none:
            return
        case .pad:
            let fname = isFront ? "aura_pad_front.png" : "aura_pad_back.png"
            img = store.effectImage(named: fname)
            yLift = 16.0
            auraScale = 1.05
        case .neon:
            let fname = isFront ? "aura_neon_front.png" : "aura_neon_back.png"
            let frames = store.effectFrames(named: fname, frameCount: 16)
            let idx = frames.isEmpty ? 0 : (Int(elapsedTime * 12.0) % frames.count)
            img = frames.isEmpty ? nil : frames[idx]
            yLift = 18.0
            auraScale = 1.15
        case .halo:
            let fname = isFront ? "aura_halo_front.png" : "aura_halo_back.png"
            let frames = store.effectFrames(named: fname, frameCount: 16)
            let idx = frames.isEmpty ? 0 : (Int(elapsedTime * 12.0) % frames.count)
            img = frames.isEmpty ? nil : frames[idx]
            yLift = 20.0
            auraScale = 1.12
        }

        guard let auraImg = img else { return }
        let drawW = auraImg.size.width * scale * auraScale
        let drawH = auraImg.size.height * scale * auraScale
        let rect = CGRect(
            x: footX - drawW * 0.5,
            y: footY - drawH + yLift * scale,
            width: drawW,
            height: drawH
        )
        let resolved = context.resolve(Image(uiImage: auraImg))
        context.drawLayer { layer in
            if isFront {
                layer.blendMode = .plusLighter
                layer.opacity = 0.85
            } else {
                layer.opacity = 0.92
            }
            layer.draw(resolved, in: rect)
        }
    }
}

/// Bộ vẽ 7 NPC Sảnh Chính chuẩn gốc 4Small9661..4Small9667 (đã sửa đúng hướng mặt gốc + thở không méo hình).
enum ArmyOriginalNPCRenderer {
    static func draw(
        in context: inout GraphicsContext,
        spriteName: String,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        nativeFacesRight: Bool,
        wantFaceRight: Bool,
        isBreathingDown: Bool,
        isHighlighted: Bool
    ) {
        guard let uiImg = ArmyCharacterAssetStore.shared.lobbyImage(named: spriteName) else { return }

        let drawW = uiImg.size.width * scale
        let drawH = uiImg.size.height * scale
        let shouldMirror = (nativeFacesRight != wantFaceRight)

        // Bóng chân NPC
        let shadowRx = max(14.0, min(26.0, drawW * 0.34))
        let shadowRy: CGFloat = 4.2
        let shadowRect = CGRect(x: footX - shadowRx, y: footY - shadowRy * 0.8, width: shadowRx * 2.0, height: shadowRy * 2.0)
        context.fill(
            Path(ellipseIn: shadowRect),
            with: .color(Color.black.opacity(0.36))
        )

        if isHighlighted {
            let ringRect = CGRect(x: footX - shadowRx * 1.18, y: footY - shadowRy * 1.25, width: shadowRx * 2.36, height: shadowRy * 2.5)
            context.stroke(
                Path(ellipseIn: ringRect),
                with: .color(Color(red: 255.0 / 255.0, green: 226.0 / 255.0, blue: 76.0 / 255.0).opacity(0.95)),
                lineWidth: 1.5
            )
        }

        // Nhịp thở nhẹ không làm méo pixel chân (bob nhẹ toàn thân 0.9pt)
        let bobY: CGFloat = isBreathingDown ? 0.9 : 0.0
        context.drawLayer { layer in
            layer.translateBy(x: footX, y: footY)
            layer.scaleBy(x: shouldMirror ? -1.0 : 1.0, y: 1.0)
            let resolved = layer.resolve(Image(uiImage: uiImg))
            let rect = CGRect(
                x: -drawW * 0.5,
                y: -drawH + bobY,
                width: drawW,
                height: drawH
            )
            layer.draw(resolved, in: rect)
        }
    }
}

/// Khung xem trước nhân vật 30-frame gốc + Hào quang thật trong ô xanh biển.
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
                let fitScale = min(size.width / rigW, size.height / rigH) * 0.94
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
                    showGroundShadow: showGroundShadow,
                    elapsedTime: elapsed
                )
            }
        }
        .allowsHitTesting(false)
    }
}
