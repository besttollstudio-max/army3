import Foundation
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
        showGroundShadow: Bool = true,
        elapsedTime: Double = 0.0,
        skinRow: Int? = nil,
        skinCol: Int? = nil,
        showEffects: Bool = true
    ) {
        let store = Army3AssetStore.shared

        // Nhánh biến hình toàn thân (kiểu Biệt đội / Khỉ Vàng Công Nghệ 4x3 base + glow)
        if let skinId = loadout.fullBodySkinId,
           let skin = store.fullBodySkinFrames(skinId: skinId),
           !skin.baseRows.isEmpty {
            if showGroundShadow {
                if let shadowImg = store.uiImage(named: "bong.png") {
                    let sw = shadowImg.size.width * scale * 1.10
                    let sh = shadowImg.size.height * scale * 0.98
                    let rect = CGRect(x: footX - sw * 0.5, y: groundY - sh * 0.42, width: sw, height: sh)
                    context.draw(context.resolve(Image(uiImage: shadowImg)), in: rect)
                } else {
                    let shadowRect = CGRect(x: footX - 42.0 * scale, y: groundY - 9.0 * scale, width: 84.0 * scale, height: 18.0 * scale)
                    context.fill(Path(ellipseIn: shadowRect), with: .color(Color.black.opacity(0.35)))
                }
            }

            let resolvedRow: Int
            let resolvedCol: Int
            if let r = skinRow, let c = skinCol {
                resolvedRow = max(0, min(r, skin.baseRows.count - 1))
                let colsCount = max(1, skin.baseRows[resolvedRow].count)
                resolvedCol = max(0, min(c, colsCount - 1))
            } else {
                let colsCount = max(1, skin.colsPerRow)
                if (2...6).contains(cf) {
                    resolvedRow = 1
                    resolvedCol = Int(elapsedTime * 14.5) % colsCount
                } else if (11...29).contains(cf) {
                    resolvedRow = 2
                    resolvedCol = Int(elapsedTime * 8.5) % colsCount
                } else {
                    resolvedRow = 0
                    resolvedCol = Int(elapsedTime * 8.5) % colsCount
                }
            }

            guard resolvedRow < skin.baseRows.count,
                  resolvedCol < skin.baseRows[resolvedRow].count else { return }
            let baseImg = skin.baseRows[resolvedRow][resolvedCol]
            let glowImg: UIImage? = (resolvedRow < skin.glowRows.count && resolvedCol < skin.glowRows[resolvedRow].count)
                ? skin.glowRows[resolvedRow][resolvedCol]
                : nil

            // Tỉ lệ x4 chuẩn khớp nhân vật gốc (~1.11x chiều cao) & khóa chân chuẩn lưới 216x216 (footY=188/216, chừa 28px cho sét đập đất)
            let isEightColSheet = (skin.colsPerRow >= 8)
            let cellDraw: CGFloat = isEightColSheet ? 218.0 : 186.0
            let footRatio: CGFloat = isEightColSheet ? (188.0 / 216.0) : (269.0 / 288.0)
            let drawRect = CGRect(
                x: -cellDraw * 0.5,
                y: -cellDraw * footRatio,
                width: cellDraw,
                height: cellDraw
            )

            let hasSporadicLeaks = !skin.leakSparks.isEmpty
            let leakIdx = hasSporadicLeaks ? (Int(max(0.0, elapsedTime) * 13.5) % skin.leakSparks.count) : 0
            let isThrowPeak = (resolvedRow == 2 && (3...4).contains(resolvedCol))
            let isSkillBurst = (resolvedRow == 2 && (1...5).contains(resolvedCol))

            // Khi có lớp tia rò nhảy khớp 16 frame: mạch giáp nền giữ dịu nhẹ & giật nhẹ theo xung tia mới
            let circuitOpacity: Double
            if hasSporadicLeaks {
                if isThrowPeak {
                    circuitOpacity = 0.68
                } else {
                    let isSnapBirth = (leakIdx == 0 || leakIdx == 4 || leakIdx == 8 || leakIdx == 12)
                    circuitOpacity = 0.26 + (isSnapBirth ? 0.32 : (leakIdx % 2 == 0 ? 0.08 : 0.0))
                }
            } else {
                circuitOpacity = electricFlickerIntensity(at: elapsedTime, isSkillBurst: isSkillBurst)
            }

            context.drawLayer { layer in
                layer.translateBy(x: footX, y: footY)
                layer.scaleBy(x: (facingRight ? 1.0 : -1.0) * scale, y: scale)
                layer.draw(layer.resolve(Image(uiImage: baseImg)), in: drawRect)

                if let gImg = glowImg, circuitOpacity > 0.015 {
                    layer.drawLayer { glowLayer in
                        glowLayer.blendMode = .plusLighter
                        glowLayer.opacity = circuitOpacity
                        glowLayer.draw(glowLayer.resolve(Image(uiImage: gImg)), in: drawRect)
                    }
                }

                // Lớp tia điện tím rò rỉ nhảy từng khớp giáp ngẫu nhiên (16 frame độc lập trên cả Đứng / Chạy / Ném)
                if hasSporadicLeaks {
                    let leakImg = skin.leakSparks[leakIdx]
                    layer.drawLayer { leakLayer in
                        leakLayer.blendMode = .plusLighter
                        leakLayer.opacity = 1.0
                        leakLayer.draw(leakLayer.resolve(Image(uiImage: leakImg)), in: drawRect)
                    }
                }

                // Tia điện chạy trên quả chuối cầm tay (cột 1..3) & chớp phóng điện đầu ngón tay lúc thả đạn (cột 4)
                if resolvedRow == 2 && !skin.throwSnapVariants.isEmpty {
                    let vIdx = Int(max(0.0, elapsedTime) * 18.0) % skin.throwSnapVariants.count
                    let vRow = skin.throwSnapVariants[vIdx]
                    if resolvedCol < vRow.count {
                        let snapImg = vRow[resolvedCol]
                        layer.drawLayer { snapLayer in
                            snapLayer.blendMode = .plusLighter
                            snapLayer.opacity = 1.0
                            snapLayer.draw(snapLayer.resolve(Image(uiImage: snapImg)), in: drawRect)
                        }
                    }
                }
            }
            return
        }

        let layers = store.resolveLayers(cf: cf, loadout: loadout, elapsedTime: elapsedTime)
        guard !layers.isEmpty else { return }

        let isWearingTransformSkin = (loadout.skinPartsOverride != nil)
        let activeFx = showEffects
            ? ArmySkinEffects.resolve(skinItemId: loadout.equippedSkinItemId, techAuraVariant: loadout.techAuraVariant)
            : nil
        let hairVisible = !isWearingTransformSkin && !loadout.hairRemoved && !loadout.showHatOverHair
        let bagVisible = !isWearingTransformSkin && !loadout.bagRemoved
        let activeHairFx = showEffects
            ? ArmyAccessoryEffects.resolveHair(hairItemId: loadout.equippedHairItemId, hairVisible: hairVisible)
            : nil
        let activeBagFx = showEffects
            ? ArmyAccessoryEffects.resolveBag(bagItemId: loadout.equippedBagItemId, bagVisible: bagVisible)
            : nil
        let hoverDy = ArmySkinEffects.hoverOffsetX4(for: activeFx, elapsedTime: elapsedTime) * scale
        let drawFootY = footY + hoverDy

        if showGroundShadow {
            let shadowShrink: CGFloat = hoverDy < -2.0 ? 0.84 : 1.0
            if let shadowImg = store.uiImage(named: "bong.png") {
                let sw = shadowImg.size.width * scale * 0.96 * shadowShrink
                let sh = shadowImg.size.height * scale * 0.96 * shadowShrink
                let rect = CGRect(x: footX - sw * 0.5, y: groundY - sh * 0.42, width: sw, height: sh)
                context.draw(context.resolve(Image(uiImage: shadowImg)), in: rect)
            } else {
                let shadowRect = CGRect(x: footX - 38.0 * scale * shadowShrink, y: groundY - 9.0 * scale, width: 76.0 * scale * shadowShrink, height: 18.0 * scale)
                context.fill(Path(ellipseIn: shadowRect), with: .color(Color.black.opacity(0.35)))
            }
        }

        if let fx = activeFx {
            ArmySkinEffects.drawBack(
                in: &context,
                kind: fx,
                footX: footX,
                footY: drawFootY,
                groundY: groundY,
                scale: scale,
                elapsedTime: elapsedTime
            )
        }
        if activeHairFx != nil || activeBagFx != nil {
            ArmyAccessoryEffects.drawBack(
                in: &context,
                hairFx: activeHairFx,
                bagFx: activeBagFx,
                footX: footX,
                footY: drawFootY,
                scale: scale,
                facingRight: facingRight,
                elapsedTime: elapsedTime
            )
        }

        context.drawLayer { layer in
            layer.translateBy(x: footX, y: drawFootY)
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

        if let fx = activeFx {
            ArmySkinEffects.drawFront(
                in: &context,
                kind: fx,
                footX: footX,
                footY: drawFootY,
                groundY: groundY,
                scale: scale,
                elapsedTime: elapsedTime
            )
        }
        if activeHairFx != nil || activeBagFx != nil {
            ArmyAccessoryEffects.drawFront(
                in: &context,
                hairFx: activeHairFx,
                bagFx: activeBagFx,
                footX: footX,
                footY: drawFootY,
                scale: scale,
                facingRight: facingRight,
                elapsedTime: elapsedTime
            )
        }
    }

    /// Nhịp phát sáng chập chờn kiểu robot rò điện đồng bộ với các tia sét pixel nhảy vị trí trên 24 frame.
    private static func electricFlickerIntensity(at t: Double, isSkillBurst: Bool) -> Double {
        if isSkillBurst {
            let rapid = Foundation.sin(t * 54.0) * Foundation.cos(t * 21.0)
            return rapid > -0.20 ? (0.56 + 0.28 * max(0.0, rapid)) : 0.30
        }

        // Kết hợp nhịp chập mạch bất quy tắc với ánh sáng nền rất dịu để giữ sắc giáp vàng
        let period: Double = 1.65
        let cycle = Int(floor(t / period))
        let phase = t.truncatingRemainder(dividingBy: period)

        // Các đợt phóng điện chập đôi ngắn (lóe mạnh rồi tụt ngay)
        if phase >= 0.42 && phase < 0.48 { return 0.62 }
        if phase >= 0.48 && phase < 0.52 { return 0.06 }
        if phase >= 0.52 && phase < 0.59 { return 0.72 }
        if phase >= 0.59 && phase < 0.64 { return 0.14 }

        if cycle % 2 == 0 {
            if phase >= 1.12 && phase < 1.18 { return 0.54 }
            if phase >= 1.20 && phase < 1.25 { return 0.34 }
        } else {
            if phase >= 0.14 && phase < 0.19 { return 0.46 }
            if phase >= 1.28 && phase < 1.34 { return 0.58 }
            if phase >= 1.36 && phase < 1.40 { return 0.20 }
        }

        // Chập chờn nhẹ theo sóng cao tần khi không phóng tia lớn (0.08..0.24)
        let micro = 0.5 + 0.5 * Foundation.sin(t * 17.0 + Foundation.sin(t * 5.3))
        return 0.08 + 0.16 * micro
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
        isTargeted: Bool = false,
        showLabel: Bool = true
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

        if showLabel {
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
        isTargeted: Bool = false,
        showLabel: Bool = true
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

        if showLabel {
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

                let isFullSkin = (loadout.fullBodySkinId != nil)
                let footX = originX + (isFullSkin ? (rigW * 0.5) : ArmyCharacterRenderer.previewAnchorX) * fitScale
                let footY = originY + (isFullSkin ? 192.0 : ArmyCharacterRenderer.previewAnchorY) * fitScale

                var previewSkinRow: Int? = nil
                var previewSkinCol: Int? = nil
                if isFullSkin {
                    let skinCols = loadout.fullBodySkinId
                        .flatMap { Army3AssetStore.shared.fullBodySkinFrames(skinId: $0)?.colsPerRow } ?? 8
                    let cyc = elapsed.truncatingRemainder(dividingBy: 6.6)
                    if cyc < 2.0 {
                        previewSkinRow = 0
                        previewSkinCol = Int(cyc / 0.115) % max(1, skinCols)
                    } else if cyc < 4.2 {
                        previewSkinRow = 1
                        previewSkinCol = Int((cyc - 2.0) / 0.068) % max(1, skinCols)
                    } else {
                        previewSkinRow = 2
                        previewSkinCol = Int((cyc - 4.2) / 0.105) % max(1, skinCols)
                    }
                }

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
                    elapsedTime: elapsed,
                    skinRow: previewSkinRow,
                    skinCol: previewSkinCol
                )
            }
        }
        .allowsHitTesting(false)
    }
}
