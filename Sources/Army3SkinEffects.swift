import Foundation
import SwiftUI
import UIKit

/// Hiệu ứng gắn trực tiếp trên trang bị chuẩn gốc GameLogic.dll (KHÔNG thêm hào quang quanh người):
/// - Balo SAS Công Nghệ (517 / part 390): M#866 ($SuR) + M#863 ($zAc) — 9 đốm khói sinh học xanh độc bốc từ miệng bình (+5.9, +3.9) + đốm sáng nắp bình #AAFF46/#FFFABE (vẽ ngay sau lớp Balo, trước mặt bình)
/// - Balo DELTA Công Nghệ (509 / part 382): luồng xả nhiệt cam-vàng & lõi nóng tại miệng nòng pháo sau lưng (+2.4, +2.0) (vẽ ngay sau lớp Balo)
/// - Balo SWAT Công Nghệ (513 / part 386): M#861 ($SjK) + M#859 ($fkd) — chấm LED đỏ #FF2818 2 lớp tại đỉnh ăng-ten (+13.0, +2.0) + vòng sóng radar đỏ bung tròn chu kỳ 1.4s (vẽ lớp trên cùng giống M#870 $iUE)
enum ArmyBagEffectKind: Equatable {
    case bioChemicalSmoke      // Balo SAS Công Nghệ (517)
    case deltaPlasmaExhaust    // Balo DELTA Công Nghệ (509)
    case swatTechRedRadar      // Balo SWAT Công Nghệ (513)
}

enum ArmyEquipmentEffects {
    static func resolveBag(bagItemId: Int?, bagVisible: Bool) -> ArmyBagEffectKind? {
        guard bagVisible, let bid = bagItemId else { return nil }
        switch bid {
        case 517: return .bioChemicalSmoke
        case 509: return .deltaPlasmaExhaust
        case 513: return .swatTechRedRadar
        default: return nil
        }
    }

    private static func bagSlotOffset(cf: Int) -> (CGFloat, CGFloat) {
        var cDx: CGFloat = -14.0
        var cDy: CGFloat = -20.0
        if let data = Army3AssetStore.shared.data, !data.charInfo.isEmpty {
            let safeCf = max(0, min(cf, data.charInfo.count - 1))
            if data.charInfo[safeCf].count > 5 && data.charInfo[safeCf][5].count == 3 {
                cDx = CGFloat(data.charInfo[safeCf][5][1])
                cDy = CGFloat(data.charInfo[safeCf][5][2])
            }
        }
        return (cDx, cDy)
    }

    /// Vẽ ngay sau lớp Balo (slot 5) — trước thân Balo nhưng sau đầu/áo/quần chuẩn M#870 $asf::$iUE (gọi $SuR sau $tKn bag).
    static func drawMidBagEffect(
        in context: inout GraphicsContext,
        cf: Int,
        bagFx: ArmyBagEffectKind,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        elapsedTime t: Double
    ) {
        let dir: CGFloat = facingRight ? 1.0 : -1.0
        let z: CGFloat = 4.0 * scale
        let (cDx, cDy) = bagSlotOffset(cf: cf)

        switch bagFx {
        case .bioChemicalSmoke:
            // Chuẩn 100% M#866 ($SuR) + M#863 ($zAc): part 390 (pDx=-9, pDy=-1), miệng bình (+5.9, +3.9) hệ x1
            let ox = footX + dir * (cDx - 9.0 + 5.9) * z
            let oy = footY + (cDy - 1.0 + 3.9) * z

            for i in 0..<9 {
                let p = armyWrapUnit(t / 1.8 + Double(i) / 9.0)
                let pf = CGFloat(p)
                let wobble = CGFloat(Foundation.sin(Double(i) * 2.1 + p * 4.2))
                let px = ox + dir * (-1.0 - 7.0 * pf + 2.6 * wobble * pf) * z
                let py = oy + (-2.0 - 27.0 * pf * (1.15 - 0.15 * pf)) * z
                let r = (1.3 + 3.6 * pf) * z
                let fade = (1.0 - p) * (1.0 - 0.25 * p) * min(1.0, p / 0.08)
                let col = sasSmokeColorM863(p: p)

                let rOut = r * 1.4
                context.fill(
                    Path(ellipseIn: CGRect(x: px - rOut, y: py - rOut, width: rOut * 2.0, height: rOut * 2.0)),
                    with: .color(col.opacity(fade * (52.0 / 255.0)))
                )
                context.fill(
                    Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                    with: .color(col.opacity(fade * (105.0 / 255.0)))
                )
            }

            let pulse = 0.5 + 0.5 * Foundation.sin(t * 2.0 * Double.pi / 1.6)
            let gx1 = 2.3 * z
            let gy1 = 1.4 * z
            context.fill(
                Path(ellipseIn: CGRect(x: ox - gx1, y: oy - gy1, width: gx1 * 2.0, height: gy1 * 2.0)),
                with: .color(Color(red: 170.0 / 255.0, green: 255.0 / 255.0, blue: 70.0 / 255.0).opacity((40.0 + 45.0 * pulse) / 255.0))
            )
            let gx2 = 0.825 * z
            let gy2 = 0.42 * z
            context.fill(
                Path(ellipseIn: CGRect(x: ox - gx2, y: oy - gy2, width: gx2 * 2.0, height: gy2 * 2.0)),
                with: .color(Color(red: 255.0 / 255.0, green: 250.0 / 255.0, blue: 190.0 / 255.0).opacity((50.0 + 100.0 * pulse) / 255.0))
            )

        case .deltaPlasmaExhaust:
            // Balo DELTA Công Nghệ (part 382: pDx=-9, pDy=-7): miệng nòng pháo sau lưng (+2.4, +2.0) hệ x1
            let ox = footX + dir * (cDx - 9.0 + 2.4) * z
            let oy = footY + (cDy - 7.0 + 2.0) * z
            let pulse = 0.5 + 0.5 * Foundation.sin(t * 4.8)

            // 6 hạt khói nhiệt cam-vàng bay chéo ra sau từ đầu nòng pháo
            for i in 0..<6 {
                let p = armyWrapUnit(t / 1.35 + Double(i) / 6.0)
                let pf = CGFloat(p)
                let drift = CGFloat(Foundation.sin(Double(i) * 1.9 + p * 3.8))
                let px = ox + dir * (-1.2 - 8.5 * pf + 1.5 * drift * pf) * z
                let py = oy + (-1.0 - 13.0 * pf) * z
                let r = (1.15 + 2.35 * pf) * z
                let fade = (1.0 - p) * min(1.0, p / 0.10)
                let col = deltaHeatColor(p: p)

                let rOut = r * 1.38
                context.fill(
                    Path(ellipseIn: CGRect(x: px - rOut, y: py - rOut, width: rOut * 2.0, height: rOut * 2.0)),
                    with: .color(col.opacity(fade * 0.24))
                )
                context.fill(
                    Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                    with: .color(col.opacity(fade * 0.46))
                )
            }

            // Lõi nhiệt nòng pháo 2 lớp (cam đậm + tâm vàng sáng)
            let grOut = (2.2 + 0.5 * CGFloat(pulse)) * z
            context.drawLayer { layer in
                layer.blendMode = .plusLighter
                layer.fill(
                    Path(ellipseIn: CGRect(x: ox - grOut, y: oy - grOut, width: grOut * 2.0, height: grOut * 2.0)),
                    with: .radialGradient(
                        Gradient(colors: [
                            Color(red: 1.0, green: 0.72, blue: 0.24).opacity(0.52 + 0.25 * pulse),
                            Color(red: 1.0, green: 0.36, blue: 0.08).opacity(0.22 * pulse),
                            Color.clear
                        ]),
                        center: CGPoint(x: ox, y: oy),
                        startRadius: 0.4,
                        endRadius: grOut
                    )
                )
            }
            let grCore = 0.95 * z
            context.fill(
                Path(ellipseIn: CGRect(x: ox - grCore, y: oy - grCore, width: grCore * 2.0, height: grCore * 2.0)),
                with: .color(Color(red: 1.0, green: 0.95, blue: 0.72).opacity(0.45 + 0.40 * pulse))
            )

        case .swatTechRedRadar:
            break
        }
    }

    /// Vẽ lớp trên cùng sau toàn bộ nhân vật — chuẩn vị trí gọi M#861 $asf::$SjK trong M#870 $asf::$iUE.
    static func drawForegroundBagEffect(
        in context: inout GraphicsContext,
        cf: Int,
        bagFx: ArmyBagEffectKind,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        elapsedTime t: Double
    ) {
        guard bagFx == .swatTechRedRadar else { return }
        let dir: CGFloat = facingRight ? 1.0 : -1.0
        let z: CGFloat = 4.0 * scale
        let (cDx, cDy) = bagSlotOffset(cf: cf)

        // Chuẩn 100% M#861 ($SjK) + M#859 ($fkd) + M#860 ($mpw):
        // Balo SWAT CN (part 386: pDx=-3, pDy=-23), đỉnh ăng-ten (+13.0, +2.0) hệ x1, màu #FF2818 (16721944)
        let ox = footX + dir * (cDx - 3.0 + 13.0) * z
        let oy = footY + (cDy - 23.0 + 2.0) * z
        let pulse = 0.5 + 0.5 * Foundation.sin(t * 5.0)
        let redCore = Color(red: 255.0 / 255.0, green: 40.0 / 255.0, blue: 24.0 / 255.0)

        // Lớp quầng LED đỏ ngoài (r = 2.4 * z, alpha = (40 + 50 * pulse) / 255)
        let rHalo = 2.4 * z
        context.fill(
            Path(ellipseIn: CGRect(x: ox - rHalo, y: oy - rHalo, width: rHalo * 2.0, height: rHalo * 2.0)),
            with: .color(redCore.opacity((40.0 + 50.0 * pulse) / 255.0))
        )

        // Lớp lõi LED đỏ trong (r = 1.3 * z, alpha = (150 + 105 * pulse) / 255)
        let rCore = 1.3 * z
        context.fill(
            Path(ellipseIn: CGRect(x: ox - rCore, y: oy - rCore, width: rCore * 2.0, height: rCore * 2.0)),
            with: .color(redCore.opacity((150.0 + 105.0 * pulse) / 255.0))
        )

        // Vòng sóng radar bung tròn chu kỳ 1.4s (r = (2.5 + 6.5 * u) * z, lineWidth = 0.5 * z, alpha = 170 * (1 - u) / 255)
        let u = armyWrapUnit(t / 1.4)
        let rWave = (2.5 + 6.5 * CGFloat(u)) * z
        let waveAlpha = (170.0 * (1.0 - u)) / 255.0
        context.stroke(
            Path(ellipseIn: CGRect(x: ox - rWave, y: oy - rWave, width: rWave * 2.0, height: rWave * 2.0)),
            with: .color(redCore.opacity(waveAlpha)),
            lineWidth: max(1.1, 0.5 * z)
        )
    }

    private static func sasSmokeColorM863(p: Double) -> Color {
        func lerp(_ a: Double, _ b: Double, _ u: Double) -> Double { a + (b - a) * u }
        let r: Double
        let g: Double
        let b: Double
        if p < 0.30 {
            let u = p / 0.30
            r = lerp(235.0, 175.0, u)
            g = 255.0
            b = lerp(175.0, 80.0, u)
        } else if p < 0.65 {
            let u = (p - 0.30) / 0.35
            r = lerp(175.0, 80.0, u)
            g = lerp(255.0, 225.0, u)
            b = lerp(80.0, 110.0, u)
        } else {
            let u = min(1.0, (p - 0.65) / 0.35)
            r = lerp(80.0, 50.0, u)
            g = lerp(225.0, 170.0, u)
            b = lerp(110.0, 120.0, u)
        }
        return Color(red: r / 255.0, green: g / 255.0, blue: b / 255.0)
    }

    private static func deltaHeatColor(p: Double) -> Color {
        func lerp(_ a: Double, _ b: Double, _ u: Double) -> Double { a + (b - a) * u }
        let r: Double
        let g: Double
        let b: Double
        if p < 0.35 {
            let u = p / 0.35
            r = 255.0
            g = lerp(225.0, 150.0, u)
            b = lerp(120.0, 55.0, u)
        } else {
            let u = min(1.0, (p - 0.35) / 0.65)
            r = lerp(255.0, 195.0, u)
            g = lerp(150.0, 110.0, u)
            b = lerp(55.0, 85.0, u)
        }
        return Color(red: r / 255.0, green: g / 255.0, blue: b / 255.0)
    }

    /// Hiệu ứng rò rỉ điện màu cam thưa nhẹ khi mặc Skin Chiến Giáp Đen Cam (id 9600):
    /// Nghỉ yên 1.4-2.0 giây, sau đó giật 2-3 nhịp chớp điện cam ngắn sắc nét quanh mũ/vai/súng.
    static func sporadicOrangeLeakIntensity(at t: Double) -> Double {
        let period: Double = 2.10
        let ph = t.truncatingRemainder(dividingBy: period)
        if ph >= 1.38 && ph < 1.43 { return 0.92 }
        if ph >= 1.43 && ph < 1.48 { return 0.0 }
        if ph >= 1.48 && ph < 1.54 { return 1.0 }
        if ph >= 1.54 && ph < 1.60 { return 0.0 }
        if ph >= 1.60 && ph < 1.64 { return 0.58 }
        return 0.0
    }

    static func drawDarkOrangeSkinElectricLeak(
        in context: inout GraphicsContext,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        elapsedTime t: Double
    ) {
        let intensity = sporadicOrangeLeakIntensity(at: t)
        guard intensity > 0.05 else { return }
        let dir: CGFloat = facingRight ? 1.0 : -1.0
        let z: CGFloat = 4.0 * scale
        let cycle = Int(Foundation.floor(t / 2.10))
        let burstIdx = (t.truncatingRemainder(dividingBy: 2.10) > 1.47) ? 1 : 0
        let seed = abs(cycle * 7 + burstIdx * 3) % 4

        let anchors: [(CGFloat, CGFloat)] = [
            (-3.0, -34.0),  // đỉnh mũ
            (6.0,  -28.0),  // viền kính mũ
            (-11.0, -21.0), // vai / balo
            (8.0,  -15.0)   // thân súng
        ]
        let a = anchors[seed]
        let ax = footX + dir * a.0 * z
        let ay = footY + a.1 * z

        var bolt = Path()
        bolt.move(to: CGPoint(x: ax, y: ay))
        let sgn: CGFloat = (seed % 2 == 0) ? 1.0 : -1.0
        bolt.addLine(to: CGPoint(x: ax + dir * 3.5 * sgn * z, y: ay - 3.0 * z))
        bolt.addLine(to: CGPoint(x: ax + dir * 1.2 * sgn * z, y: ay - 6.2 * z))
        bolt.addLine(to: CGPoint(x: ax + dir * 5.2 * sgn * z, y: ay - 9.0 * z))

        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            layer.opacity = intensity
            layer.stroke(bolt, with: .color(Color(red: 1.0, green: 0.45, blue: 0.08).opacity(0.88)), lineWidth: max(1.6, 1.3 * z))
            layer.stroke(bolt, with: .color(Color(red: 1.0, green: 0.90, blue: 0.58)), lineWidth: max(0.8, 0.5 * z))
        }
    }
}
