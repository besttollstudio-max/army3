import Foundation
import SwiftUI
import UIKit

/// Hiệu ứng gắn trực tiếp trên trang bị chuẩn gốc GameLogic.dll (KHÔNG thêm hào quang quanh người):
/// - Balo SAS Công Nghệ (517 / part 390): M#866 ($SuR) + M#863 ($zAc) — 9 đốm khói sinh học nhỏ mịn bốc từ miệng bình + đốm nắp #AAFF46
/// - Balo DELTA Công Nghệ (509 / part 382): tia nhiệt cam mảnh ngay đầu nòng pháo sau lưng
/// - Balo SWAT Công Nghệ (513 / part 386): M#861 ($SjK) — nhịp sáng đỏ #FF2818 gọn trên thân balo
enum ArmyBagEffectKind: Equatable {
    case bioChemicalSmoke      // Balo SAS Công Nghệ (517)
    case deltaPlasmaExhaust    // Balo DELTA Công Nghệ (509)
    case swatTechRedPulse      // Balo SWAT Công Nghệ (513)
}

enum ArmyEquipmentEffects {
    static func resolveBag(bagItemId: Int?, bagVisible: Bool) -> ArmyBagEffectKind? {
        guard bagVisible, let bid = bagItemId else { return nil }
        switch bid {
        case 517: return .bioChemicalSmoke
        case 509: return .deltaPlasmaExhaust
        case 513: return .swatTechRedPulse
        default: return nil
        }
    }

    static func drawBagEffect(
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

        var cDx: CGFloat = -14.0
        var cDy: CGFloat = -20.0
        if let data = Army3AssetStore.shared.data, !data.charInfo.isEmpty {
            let safeCf = max(0, min(cf, data.charInfo.count - 1))
            if data.charInfo[safeCf].count > 5 && data.charInfo[safeCf][5].count == 3 {
                cDx = CGFloat(data.charInfo[safeCf][5][1])
                cDy = CGFloat(data.charInfo[safeCf][5][2])
            }
        }

        switch bagFx {
        case .bioChemicalSmoke:
            // Chuẩn 100% M#866 + M#863 (part 390: pDx=-9, pDy=-1; nắp bình offset +5.9, +3.9 x1)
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
            let ox = footX + dir * (cDx - 9.0 + 2.5) * z
            let oy = footY + (cDy - 7.0 + 2.2) * z
            let pulse = 0.5 + 0.5 * Foundation.sin(t * 4.5)
            let gr = 2.4 * z
            context.drawLayer { layer in
                layer.blendMode = .plusLighter
                layer.fill(
                    Path(ellipseIn: CGRect(x: ox - gr, y: oy - gr, width: gr * 2.0, height: gr * 2.0)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 1.0, green: 0.62, blue: 0.16).opacity(0.45 * pulse), Color.clear]),
                        center: CGPoint(x: ox, y: oy),
                        startRadius: 0.5,
                        endRadius: gr
                    )
                )
            }
            for i in 0..<5 {
                let p = armyWrapUnit(t / 1.4 + Double(i) / 5.0)
                let pf = CGFloat(p)
                let px = ox + dir * (-1.5 - 6.0 * pf) * z
                let py = oy + (-1.5 - 10.0 * pf) * z
                let r = (1.1 + 1.8 * pf) * z
                let alpha = Foundation.sin(p * Double.pi) * 0.28
                context.fill(
                    Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                    with: .color(Color(red: 1.0, green: 0.68, blue: 0.35).opacity(alpha))
                )
            }

        case .swatTechRedPulse:
            let ox = footX + dir * (cDx - 3.0 + 8.0) * z
            let oy = footY + (cDy - 23.0 + 6.0) * z
            let pulse = 0.5 + 0.5 * Foundation.sin(t * 5.0)
            let gr = 3.0 * z
            context.drawLayer { layer in
                layer.blendMode = .plusLighter
                layer.fill(
                    Path(ellipseIn: CGRect(x: ox - gr, y: oy - gr, width: gr * 2.0, height: gr * 2.0)),
                    with: .radialGradient(
                        Gradient(colors: [Color(red: 1.0, green: 0.16, blue: 0.10).opacity(0.42 * pulse), Color.clear]),
                        center: CGPoint(x: ox, y: oy),
                        startRadius: 0.5,
                        endRadius: gr
                    )
                )
            }
        }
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
