import SwiftUI
import UIKit

/// Bộ vẽ nhân vật Mobi Army 3 chuẩn 100% tọa độ gốc ($ias::$Tvd + dataPart + dataImage × 4 + bóng bong.png).
enum ArmyCharacterRenderer {
    static let previewCanvasW: CGFloat = 212.0
    static let previewCanvasH: CGFloat = 208.0
    static let previewAnchorX: CGFloat = 86.0
    static let previewAnchorY: CGFloat = 196.0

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

        if showGroundShadow {
            if let shadowImg = store.uiImage(named: "bong.png") {
                let sw = shadowImg.size.width * scale * 0.96
                let sh = shadowImg.size.height * scale * 0.96
                let rect = CGRect(x: footX - sw * 0.5, y: groundY - sh * 0.42, width: sw, height: sh)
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
                let w = item.image.size.width
                let h = item.image.size.height
                if item.useCenterAnchor {
                    layer.drawLayer { sub in
                        sub.translateBy(x: item.dx, y: item.dy)
                        sub.rotate(by: Angle(degrees: item.rotationDeg))
                        sub.draw(resolved, in: CGRect(x: -w * 0.5, y: -h * 0.5, width: w, height: h))
                    }
                } else {
                    let drawRect = CGRect(x: item.dx, y: item.dy, width: w, height: h)
                    layer.draw(resolved, in: drawRect)
                }
            }
        }
    }
}

/// Bộ vẽ toàn bộ NPC Sảnh Chính gốc Mobi Army 3 (7 NPC Thành Phố 4Small9661..9667 + Cổng Khu Công Nghệ 4Small7260..7267).
enum ArmyNPCRenderer {
    /// Vẽ NPC với nhịp thở chuẩn gốc $eCH.$CSU::$ikt (tách thân trên 70% nhún nhẹ 600ms, chân giữ nguyên mặt sàn).
    static func drawTargetArrow(
        in context: inout GraphicsContext,
        centerX: CGFloat,
        topY: CGFloat,
        worldScale s: CGFloat,
        elapsedTime t: Double
    ) {
        let bob = CGFloat(Foundation.sin(t * 7.5)) * 3.2 * s
        let ay = topY + bob
        let halfW: CGFloat = 6.5 * s
        let h: CGFloat = 8.0 * s

        var tri = Path()
        tri.move(to: CGPoint(x: centerX - halfW, y: ay - h))
        tri.addLine(to: CGPoint(x: centerX + halfW, y: ay - h))
        tri.addLine(to: CGPoint(x: centerX, y: ay))
        tri.closeSubpath()

        context.fill(tri, with: .color(Color(red: 1.0, green: 0.86, blue: 0.14)))
        context.stroke(tri, with: .color(Color(red: 0.35, green: 0.12, blue: 0.0)), lineWidth: max(1.2, 1.5 * s))
    }

    static func drawNPC(
        in context: inout GraphicsContext,
        npc: ClassicLobbyNPCPlacement,
        footX: CGFloat,
        floorY: CGFloat,
        x4Scale: CGFloat,
        worldScale: CGFloat,
        elapsedTime: Double,
        isTargeted: Bool = false
    ) {
        let store = Army3AssetStore.shared
        let filename = "\(npc.sprite).png"
        guard let fullImg = store.npcImage(named: filename) else { return }

        let totalW = fullImg.size.width * x4Scale
        let totalH = fullImg.size.height * x4Scale

        // Bóng chân gốc bong.png
        if let shadowImg = store.uiImage(named: "bong.png") {
            let sw = max(shadowImg.size.width * x4Scale * 0.96, totalW * 0.62)
            let sh = shadowImg.size.height * x4Scale * 0.92
            let sRect = CGRect(x: footX - sw * 0.5, y: floorY - sh * 0.42, width: sw, height: sh)
            context.draw(context.resolve(Image(uiImage: shadowImg)), in: sRect)
        }

        // Nhịp thở lệch pha nhẹ giữa các NPC (600ms giống $eCH.$CSU::$ikt)
        let phase = elapsedTime + Double(npc.id) * 0.23
        let isBreathDown = Int(phase / 0.60) % 2 == 1
        let breathOffset: CGFloat = isBreathDown ? (3.5 * x4Scale) : 0.0

        context.drawLayer { layer in
            layer.translateBy(x: footX, y: floorY)
            if !npc.facingRight {
                layer.scaleBy(x: -1.0, y: 1.0)
            }

            if let split = store.npcSplitSprite(named: filename) {
                let upH = split.upper.size.height * x4Scale
                let lowH = split.lower.size.height * x4Scale
                // Chân dưới đứng cố định trên sàn
                let lowRect = CGRect(x: -totalW * 0.5, y: -lowH, width: totalW, height: lowH)
                layer.draw(layer.resolve(Image(uiImage: split.lower)), in: lowRect)
                // Thân trên nhún nhẹ 1px (x1) theo nhịp thở
                let upRect = CGRect(x: -totalW * 0.5, y: -totalH + breathOffset, width: totalW, height: upH + 0.6)
                layer.draw(layer.resolve(Image(uiImage: split.upper)), in: upRect)
            } else {
                let rect = CGRect(x: -totalW * 0.5, y: -totalH, width: totalW, height: totalH)
                layer.draw(layer.resolve(Image(uiImage: fullImg)), in: rect)
            }
        }

        // Tên NPC chuẩn màu vàng kem (sáng vàng rực khi đang trỏ vào)
        let labelY = floorY - totalH - 9.0 * worldScale
        drawOutlinedLabel(
            in: &context,
            text: npc.name,
            at: CGPoint(x: footX, y: labelY),
            fontSize: (isTargeted ? 10.8 : 10.2) * worldScale,
            color: isTargeted ? Color(red: 1.0, green: 0.92, blue: 0.25) : Color(red: 1.0, green: 0.94, blue: 0.66)
        )
        if isTargeted {
            drawTargetArrow(in: &context, centerX: footX, topY: labelY - 9.0 * worldScale, worldScale: worldScale, elapsedTime: elapsedTime)
        }
    }

    /// Vẽ Cổng Khu Công Nghệ 8 frame gốc (4Small7260..7263 chờ, tự sáng mở 7264..7267 khi người chơi lại gần).
    static func drawTechGate(
        in context: inout GraphicsContext,
        npc: ClassicLobbyNPCPlacement,
        footX: CGFloat,
        floorY: CGFloat,
        x4Scale: CGFloat,
        worldScale: CGFloat,
        elapsedTime: Double,
        isPlayerNear: Bool,
        isTargeted: Bool = false
    ) {
        let store = Army3AssetStore.shared
        let localIdx = Int(elapsedTime * 7.5) % 4
        let frameIdx = (isPlayerNear ? 4 : 0) + localIdx
        guard let img = store.npcImage(named: "gate_\(frameIdx).png")
                ?? store.npcImage(named: "gate_0.png") else { return }

        let gw = img.size.width * x4Scale
        let gh = img.size.height * x4Scale
        let rect = CGRect(x: footX - gw * 0.5, y: floorY - gh, width: gw, height: gh)
        context.draw(context.resolve(Image(uiImage: img)), in: rect)

        let gLabelY = floorY - gh - 10.0 * worldScale
        drawOutlinedLabel(
            in: &context,
            text: npc.name,
            at: CGPoint(x: footX, y: gLabelY),
            fontSize: 10.6 * worldScale,
            color: Color(red: 0.56, green: 0.94, blue: 1.0)
        )
        if isTargeted {
            drawTargetArrow(in: &context, centerX: footX, topY: gLabelY - 9.0 * worldScale, worldScale: worldScale, elapsedTime: elapsedTime)
        }
    }

    private static func drawOutlinedLabel(
        in context: inout GraphicsContext,
        text: String,
        at point: CGPoint,
        fontSize: CGFloat,
        color: Color
    ) {
        let shadow = Text(text)
            .font(.system(size: fontSize, weight: .heavy, design: .rounded))
            .foregroundColor(Color.black.opacity(0.90))
        let main = Text(text)
            .font(.system(size: fontSize, weight: .heavy, design: .rounded))
            .foregroundColor(color)

        let d: CGFloat = 1.0
        let resolvedShadow = context.resolve(shadow)
        context.draw(resolvedShadow, at: CGPoint(x: point.x - d, y: point.y), anchor: .center)
        context.draw(resolvedShadow, at: CGPoint(x: point.x + d, y: point.y), anchor: .center)
        context.draw(resolvedShadow, at: CGPoint(x: point.x, y: point.y - d), anchor: .center)
        context.draw(resolvedShadow, at: CGPoint(x: point.x, y: point.y + d), anchor: .center)
        context.draw(context.resolve(main), at: point, anchor: .center)
    }
}

/// Khung xem trước nhân vật 30-frame gốc trong ô xanh biển của màn Chọn Nhân Vật.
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
