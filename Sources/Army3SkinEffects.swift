import Foundation
import SwiftUI
import UIKit

/// Hệ thống hiệu ứng gốc Mobi Army 3 cho toàn bộ 30 bộ Skin & Trang bị Công Nghệ / Rìa Công Nghệ.
/// Tách chuẩn 2 lớp: Back (vẽ dưới lưng nhân vật) và Front (vẽ phủ trước nhân vật + cộng sáng plusLighter).
enum ArmySkinEffectKind: Equatable {
    case ironMan(tier: Int)          // 0=Iron Man, 1=Nano, 2=Mark 50 (bay + phản lực + lò Arc + vòng Nano)
    case ultron(tier: Int)           // 0=Ultron, 1=Tối Thượng, 2=Mã Hóa Nano (bay + phản lực đỏ/tím/cyan + lưới năng lượng)
    case scarletWitch                // WandaFx: bay lơ lửng + vòng năng lượng Chaos đỏ + hạt phép
    case doctorDoom                  // DoomFx: bay nhẹ + khí độc xanh lục khoidoc + vòng rune xoay
    case doctorStrange               // Đĩa phép Mandala vàng cam xoay tròn + tia sao vàng
    case loki                        // Ảo ảnh xanh ngọc gốc eff/loki
    case thor(tier: Int)             // ThorNuFx: 0=Thor, 1=Stormbreaker, 2=Thor Jane (sét electric 4f + tia zigzag)
    case hulk(tier: Int)             // HulkArmorFx: 0=Hulk xanh, 1=Red Hulk lửa, 2=Iron Hulk giáp, 3=Hulk Ragnarok đấu trường
    case captain(isFrost: Bool)      // Khiên sao năng lượng / Captain Noel băng tuyết freeze 4f
    case winterSoldier(isFrost: Bool)// Tia ngắm đỏ / Winter Mùa Đông băng tuyết freeze 4f
    case hawkeye(isTech: Bool)       // Tia ngắm / Hawk Eyes Công Nghệ & Dạ Ưng vòng radar công nghệ
    case monkeyClassic(isGold: Bool) // Khỉ đỏ lửa lua 4f / Khỉ vàng kim quang sao 3f
    case monkeyTech(isGold: Bool)    // Khỉ đỏ/vàng công nghệ gốc: hào quang SetAura + điện công nghệ
    case techGearAura(variant: Int)  // Trang bị Công Nghệ / Rìa Công Nghệ (Balo SAS CN, DELTA CN, SWAT CN, Tu Sĩ...): SetAura 2 lớp gốc
}

enum ArmySkinEffects {
    /// Xác định loại hiệu ứng từ Skin đang mặc hoặc từ bộ đồ Công Nghệ / Rìa Công Nghệ.
    static func resolve(skinItemId: Int?, techAuraVariant: Int) -> ArmySkinEffectKind? {
        if let sid = skinItemId {
            switch sid {
            case 391: return .ironMan(tier: 0)
            case 415: return .ironMan(tier: 1)
            case 416: return .ironMan(tier: 2)
            case 398: return .ultron(tier: 0)
            case 463: return .ultron(tier: 1)
            case 671: return .ultron(tier: 2)
            case 490: return .scarletWitch
            case 576: return .doctorDoom
            case 465: return .doctorStrange
            case 394: return .loki
            case 393: return .thor(tier: 0)
            case 414: return .thor(tier: 1)
            case 648: return .thor(tier: 2)
            case 392: return .hulk(tier: 0)
            case 413: return .hulk(tier: 1)
            case 575: return .hulk(tier: 2)
            case 706: return .hulk(tier: 3)
            case 395, 435, 436: return .captain(isFrost: false)
            case 586: return .captain(isFrost: true)
            case 396: return .winterSoldier(isFrost: false)
            case 464: return .winterSoldier(isFrost: true)
            case 397: return .hawkeye(isTech: false)
            case 462, 693: return .hawkeye(isTech: true)
            case 400: return .monkeyClassic(isGold: false)
            case 401: return .monkeyClassic(isGold: true)
            case 493: return .monkeyTech(isGold: false)
            case 504: return .monkeyTech(isGold: true)
            default: break
            }
        }
        if techAuraVariant > 0 {
            return .techGearAura(variant: techAuraVariant)
        }
        return nil
    }

    /// Độ nhấc lơ lửng (tính theo pixel x4 trước khi nhân scale) cho các tướng bay.
    static func hoverOffsetX4(for kind: ArmySkinEffectKind?, elapsedTime t: Double) -> CGFloat {
        guard let kind = kind else { return 0.0 }
        switch kind {
        case .ironMan, .ultron:
            return -20.0 - CGFloat(Foundation.sin(t * 4.2)) * 7.5
        case .scarletWitch:
            return -18.0 - CGFloat(Foundation.sin(t * 3.4)) * 7.0
        case .doctorDoom, .doctorStrange:
            return -10.0 - CGFloat(Foundation.sin(t * 3.0)) * 5.0
        default:
            return 0.0
        }
    }

    // MARK: - Back Layer (Vẽ phía SAU lưng nhân vật)

    static func drawBack(
        in context: inout GraphicsContext,
        kind: ArmySkinEffectKind,
        footX: CGFloat,
        footY: CGFloat,
        groundY: CGFloat,
        scale: CGFloat,
        elapsedTime t: Double
    ) {
        let store = Army3AssetStore.shared
        let cy = footY - 68.0 * scale

        switch kind {
        case .ironMan(let tier):
            let accent = tier == 0
                ? Color(red: 1.0, green: 0.64, blue: 0.16)
                : (tier == 1 ? Color(red: 0.30, green: 0.88, blue: 1.0) : Color(red: 1.0, green: 0.36, blue: 0.18))
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 74.0 * scale, color: accent, opacity: 0.34)
            drawJetThrusters(in: &context, footX: footX, footY: footY, scale: scale, t: t, primary: Color(red: 1.0, green: 0.72, blue: 0.22), core: Color(red: 0.55, green: 0.96, blue: 1.0))
            if tier >= 1 {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_halo_sau.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.78, fps: 14.0)
            }

        case .ultron(let tier):
            let accent = tier == 0
                ? Color(red: 1.0, green: 0.22, blue: 0.24)
                : (tier == 1 ? Color(red: 0.96, green: 0.28, blue: 0.86) : Color(red: 0.26, green: 0.94, blue: 1.0))
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 76.0 * scale, color: accent, opacity: 0.36)
            drawJetThrusters(in: &context, footX: footX, footY: footY, scale: scale, t: t, primary: accent, core: Color.white)
            if tier >= 1 {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_neon_sau.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.82, fps: 14.0)
            }

        case .scarletWitch:
            let crimson = Color(red: 1.0, green: 0.14, blue: 0.26)
            drawRadialAura(in: &context, cx: footX, cy: cy - 6.0 * scale, radius: 88.0 * scale, color: crimson, opacity: 0.42)
            drawChaosRings(in: &context, cx: footX, cy: cy - 4.0 * scale, radius: 56.0 * scale, scale: scale, t: t, color: crimson)

        case .doctorDoom:
            let emerald = Color(red: 0.22, green: 0.94, blue: 0.42)
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 84.0 * scale, color: emerald, opacity: 0.38)
            drawRuneFloorRing(in: &context, cx: footX, cy: groundY - 4.0 * scale, rx: 56.0 * scale, ry: 18.0 * scale, t: t, color: emerald)
            drawEffectStrip(in: &context, store: store, key: "fx/khoidoc.png", count: 5, cx: footX, cy: cy + 8.0 * scale, drawW: 126.0 * scale, drawH: 126.0 * scale, t: t, fps: 9.0, opacity: 0.56, additive: true)

        case .doctorStrange:
            let gold = Color(red: 1.0, green: 0.64, blue: 0.14)
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 82.0 * scale, color: gold, opacity: 0.36)
            drawMandalaDisk(in: &context, cx: footX, cy: cy - 4.0 * scale, radius: 58.0 * scale, scale: scale, t: t, color: gold)

        case .loki:
            let jade = Color(red: 0.24, green: 0.96, blue: 0.58)
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 78.0 * scale, color: jade, opacity: 0.34)
            drawEffectStrip(in: &context, store: store, key: "fx/loki.png", count: 4, cx: footX, cy: cy + 6.0 * scale, drawW: 132.0 * scale, drawH: 132.0 * scale, t: t, fps: 8.5, opacity: 0.72, additive: true)

        case .thor(let tier):
            let boltCol = tier == 2
                ? Color(red: 0.55, green: 0.92, blue: 1.0)
                : Color(red: 0.34, green: 0.78, blue: 1.0)
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 84.0 * scale, color: boltCol, opacity: 0.38)
            drawEffectStrip(in: &context, store: store, key: "fx/electric.png", count: 4, cx: footX, cy: cy, drawW: 136.0 * scale, drawH: 146.0 * scale, t: t, fps: 12.0, opacity: 0.68, additive: true)

        case .hulk(let tier):
            if tier == 0 {
                drawRadialAura(in: &context, cx: footX, cy: cy, radius: 84.0 * scale, color: Color(red: 0.28, green: 0.94, blue: 0.32), opacity: 0.38)
                drawRuneFloorRing(in: &context, cx: footX, cy: groundY - 3.0 * scale, rx: 52.0 * scale, ry: 15.0 * scale, t: t * 1.4, color: Color(red: 0.40, green: 1.0, blue: 0.38))
            } else if tier == 1 {
                drawRadialAura(in: &context, cx: footX, cy: cy, radius: 86.0 * scale, color: Color(red: 1.0, green: 0.24, blue: 0.10), opacity: 0.44)
                drawEffectStrip(in: &context, store: store, key: "fx/lua.png", count: 4, cx: footX, cy: footY - 56.0 * scale, drawW: 136.0 * scale, drawH: 156.0 * scale, t: t, fps: 11.0, opacity: 0.72, additive: true)
            } else if tier == 2 {
                drawRadialAura(in: &context, cx: footX, cy: cy, radius: 86.0 * scale, color: Color(red: 1.0, green: 0.64, blue: 0.14), opacity: 0.40)
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_pad_sau.png", frameCount: 1, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.90, fps: 1.0)
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_neon_sau.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.85, fps: 14.0)
            } else {
                drawRadialAura(in: &context, cx: footX, cy: cy - 8.0 * scale, radius: 92.0 * scale, color: Color(red: 0.35, green: 1.0, blue: 0.48), opacity: 0.42)
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_halo_sau.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.86, fps: 15.0)
            }

        case .captain(let isFrost):
            let col = isFrost ? Color(red: 0.46, green: 0.90, blue: 1.0) : Color(red: 0.30, green: 0.72, blue: 1.0)
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 72.0 * scale, color: col, opacity: 0.30)
            if isFrost {
                drawEffectStrip(in: &context, store: store, key: "fx/freeze.png", count: 4, cx: footX, cy: cy, drawW: 126.0 * scale, drawH: 126.0 * scale, t: t, fps: 8.0, opacity: 0.58, additive: true)
            } else {
                drawRuneFloorRing(in: &context, cx: footX, cy: groundY - 3.0 * scale, rx: 46.0 * scale, ry: 13.0 * scale, t: t, color: col)
            }

        case .winterSoldier(let isFrost):
            let col = isFrost ? Color(red: 0.52, green: 0.92, blue: 1.0) : Color(red: 1.0, green: 0.28, blue: 0.28)
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 70.0 * scale, color: col, opacity: 0.28)
            if isFrost {
                drawEffectStrip(in: &context, store: store, key: "fx/freeze.png", count: 4, cx: footX, cy: cy, drawW: 122.0 * scale, drawH: 122.0 * scale, t: t, fps: 8.0, opacity: 0.54, additive: true)
            }

        case .hawkeye(let isTech):
            let col = isTech ? Color(red: 0.58, green: 0.46, blue: 1.0) : Color(red: 0.76, green: 0.44, blue: 1.0)
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 72.0 * scale, color: col, opacity: 0.30)
            if isTech {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_pad_sau.png", frameCount: 1, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.85, fps: 1.0)
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_neon_sau.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.80, fps: 14.0)
            }

        case .monkeyClassic(let isGold):
            if isGold {
                drawRadialAura(in: &context, cx: footX, cy: cy, radius: 74.0 * scale, color: Color(red: 1.0, green: 0.84, blue: 0.22), opacity: 0.38)
                drawRuneFloorRing(in: &context, cx: footX, cy: groundY - 3.0 * scale, rx: 46.0 * scale, ry: 13.0 * scale, t: t, color: Color(red: 1.0, green: 0.88, blue: 0.30))
            } else {
                drawRadialAura(in: &context, cx: footX, cy: cy, radius: 74.0 * scale, color: Color(red: 1.0, green: 0.34, blue: 0.14), opacity: 0.38)
                drawEffectStrip(in: &context, store: store, key: "fx/lua.png", count: 4, cx: footX, cy: footY - 48.0 * scale, drawW: 118.0 * scale, drawH: 136.0 * scale, t: t, fps: 10.5, opacity: 0.65, additive: true)
            }

        case .monkeyTech(let isGold):
            let col = isGold ? Color(red: 1.0, green: 0.82, blue: 0.24) : Color(red: 1.0, green: 0.26, blue: 0.24)
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 80.0 * scale, color: col, opacity: 0.38)
            drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_pad_sau.png", frameCount: 1, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.90, fps: 1.0)
            drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_halo_sau.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.82, fps: 14.0)

        case .techGearAura(let variant):
            let col = variant == 2
                ? Color(red: 0.32, green: 0.96, blue: 0.56) // Rìa công nghệ / SAS sinh học xanh lá
                : Color(red: 0.34, green: 0.86, blue: 1.0)   // Bộ Công Nghệ xanh cyan / cam
            drawRadialAura(in: &context, cx: footX, cy: cy, radius: 74.0 * scale, color: col, opacity: 0.28)
            drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_pad_sau.png", frameCount: 1, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.88, fps: 1.0)
            if variant >= 2 {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_halo_sau.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.82, fps: 14.0)
            } else {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_neon_sau.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.84, fps: 14.0)
            }
        }
    }

    // MARK: - Front Layer (Vẽ phủ TRƯỚC nhân vật với plusLighter)

    static func drawFront(
        in context: inout GraphicsContext,
        kind: ArmySkinEffectKind,
        footX: CGFloat,
        footY: CGFloat,
        groundY: CGFloat,
        scale: CGFloat,
        elapsedTime t: Double
    ) {
        let store = Army3AssetStore.shared
        let cy = footY - 68.0 * scale

        switch kind {
        case .ironMan(let tier):
            // Lò phản ứng Arc sáng nhịp ở ngực
            let pulse = 0.65 + 0.35 * Foundation.sin(t * 7.0)
            let arcCol = tier == 2 ? Color(red: 1.0, green: 0.60, blue: 0.25) : Color(red: 0.45, green: 0.94, blue: 1.0)
            drawRadialAura(in: &context, cx: footX, cy: footY - 62.0 * scale, radius: 17.0 * scale, color: arcCol, opacity: 0.72 * pulse)
            if tier >= 1 {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_halo_truoc.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.78, fps: 14.0)
            }
            drawRisingSparks(in: &context, footX: footX, footY: footY, scale: scale, t: t, color: arcCol, count: 6)

        case .ultron(let tier):
            let col = tier == 0
                ? Color(red: 1.0, green: 0.25, blue: 0.25)
                : (tier == 1 ? Color(red: 1.0, green: 0.34, blue: 0.88) : Color(red: 0.32, green: 0.96, blue: 1.0))
            if tier >= 1 {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_neon_truoc.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.78, fps: 14.0)
            }
            drawLightningArcs(in: &context, cx: footX, cy: cy, radius: 48.0 * scale, scale: scale, t: t, color: col, boltCount: 2)

        case .scarletWitch:
            let crimson = Color(red: 1.0, green: 0.16, blue: 0.30)
            drawRisingSparks(in: &context, footX: footX, footY: footY, scale: scale, t: t, color: crimson, count: 10)
            drawOrbitingOrbs(in: &context, cx: footX, cy: cy - 2.0 * scale, rx: 46.0 * scale, ry: 20.0 * scale, scale: scale, t: t * 2.2, color: crimson, count: 3)

        case .doctorDoom:
            let emerald = Color(red: 0.26, green: 1.0, blue: 0.46)
            drawRisingSparks(in: &context, footX: footX, footY: footY, scale: scale, t: t, color: emerald, count: 8)
            drawLightningArcs(in: &context, cx: footX, cy: cy, radius: 52.0 * scale, scale: scale, t: t, color: emerald, boltCount: 2)

        case .doctorStrange:
            let gold = Color(red: 1.0, green: 0.72, blue: 0.18)
            drawOrbitingOrbs(in: &context, cx: footX, cy: cy, rx: 48.0 * scale, ry: 18.0 * scale, scale: scale, t: t * 2.0, color: gold, count: 4)
            drawEffectStrip(in: &context, store: store, key: "fx/sao.png", count: 3, cx: footX + CGFloat(Foundation.cos(t * 2.2)) * 34.0 * scale, cy: cy - 18.0 * scale, drawW: 42.0 * scale, drawH: 42.0 * scale, t: t, fps: 9.0, opacity: 0.85, additive: true)

        case .loki:
            drawRisingSparks(in: &context, footX: footX, footY: footY, scale: scale, t: t, color: Color(red: 0.30, green: 1.0, blue: 0.62), count: 8)

        case .thor(let tier):
            let boltCol = tier == 2
                ? Color(red: 0.66, green: 0.96, blue: 1.0)
                : Color(red: 0.42, green: 0.86, blue: 1.0)
            drawLightningArcs(in: &context, cx: footX, cy: cy, radius: 56.0 * scale, scale: scale, t: t, color: boltCol, boltCount: 4)

        case .hulk(let tier):
            let col: Color = {
                switch tier {
                case 1: return Color(red: 1.0, green: 0.34, blue: 0.14)
                case 2: return Color(red: 1.0, green: 0.74, blue: 0.22)
                case 3: return Color(red: 0.45, green: 1.0, blue: 0.52)
                default: return Color(red: 0.35, green: 0.96, blue: 0.38)
                }
            }()
            drawRisingSparks(in: &context, footX: footX, footY: footY, scale: scale, t: t, color: col, count: 9)
            if tier == 2 {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_pad_truoc.png", frameCount: 1, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.85, fps: 1.0)
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_neon_truoc.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.78, fps: 14.0)
            } else if tier == 3 {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_halo_truoc.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.80, fps: 15.0)
            }

        case .captain(let isFrost):
            let col = isFrost ? Color(red: 0.60, green: 0.94, blue: 1.0) : Color(red: 0.42, green: 0.82, blue: 1.0)
            drawOrbitingOrbs(in: &context, cx: footX, cy: cy + 6.0 * scale, rx: 40.0 * scale, ry: 14.0 * scale, scale: scale, t: t * 1.9, color: col, count: isFrost ? 4 : 2)

        case .winterSoldier(let isFrost):
            let col = isFrost ? Color(red: 0.62, green: 0.94, blue: 1.0) : Color(red: 1.0, green: 0.34, blue: 0.30)
            drawRisingSparks(in: &context, footX: footX, footY: footY, scale: scale, t: t, color: col, count: 6)

        case .hawkeye(let isTech):
            let col = isTech ? Color(red: 0.42, green: 0.92, blue: 1.0) : Color(red: 0.84, green: 0.56, blue: 1.0)
            if isTech {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_pad_truoc.png", frameCount: 1, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.84, fps: 1.0)
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_neon_truoc.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.72, fps: 14.0)
            } else {
                drawRisingSparks(in: &context, footX: footX, footY: footY, scale: scale, t: t, color: col, count: 6)
            }

        case .monkeyClassic(let isGold):
            let col = isGold ? Color(red: 1.0, green: 0.88, blue: 0.28) : Color(red: 1.0, green: 0.42, blue: 0.16)
            drawRisingSparks(in: &context, footX: footX, footY: footY, scale: scale, t: t, color: col, count: 8)
            if isGold {
                drawEffectStrip(in: &context, store: store, key: "fx/sao.png", count: 3, cx: footX + CGFloat(Foundation.sin(t * 2.5)) * 28.0 * scale, cy: cy - 22.0 * scale, drawW: 40.0 * scale, drawH: 40.0 * scale, t: t, fps: 8.5, opacity: 0.86, additive: true)
            }

        case .monkeyTech(let isGold):
            let col = isGold ? Color(red: 0.82, green: 0.48, blue: 1.0) : Color(red: 1.0, green: 0.34, blue: 0.24)
            drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_pad_truoc.png", frameCount: 1, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.86, fps: 1.0)
            drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_halo_truoc.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.76, fps: 14.0)
            drawLightningArcs(in: &context, cx: footX, cy: cy, radius: 48.0 * scale, scale: scale, t: t, color: col, boltCount: 3)

        case .techGearAura(let variant):
            drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_pad_truoc.png", frameCount: 1, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.86, fps: 1.0)
            if variant >= 2 {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_halo_truoc.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.76, fps: 14.0)
            } else {
                drawSetAuraSprite(in: &context, store: store, key: "fx/setaura_neon_truoc.png", frameCount: 16, footX: footX, groundY: groundY, scale: scale, t: t, opacity: 0.76, fps: 14.0)
            }
        }
    }

    // MARK: - Drawing Primitives (Thuần SwiftUI GraphicsContext + Sprite gốc)

    private static func drawSetAuraSprite(
        in context: inout GraphicsContext,
        store: Army3AssetStore,
        key: String,
        frameCount: Int,
        footX: CGFloat,
        groundY: CGFloat,
        scale: CGFloat,
        t: Double,
        opacity: Double,
        fps: Double
    ) {
        let frames = store.packedEffectFrames(packedKey: key, count: frameCount)
        guard !frames.isEmpty else { return }
        let idx = frameCount > 1 ? (Int(max(0.0, t) * fps) % frames.count) : 0
        let img = frames[idx]
        let w = img.size.width * scale * 0.92
        let h = img.size.height * scale * 0.92
        let yBase = frameCount == 1 ? (groundY + 14.0 * scale) : (groundY + 10.0 * scale)
        let rect = CGRect(x: footX - w * 0.5, y: yBase - h, width: w, height: h)
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            layer.opacity = opacity
            layer.draw(layer.resolve(Image(uiImage: img)), in: rect)
        }
    }

    private static func drawEffectStrip(
        in context: inout GraphicsContext,
        store: Army3AssetStore,
        key: String,
        count: Int,
        cx: CGFloat,
        cy: CGFloat,
        drawW: CGFloat,
        drawH: CGFloat,
        t: Double,
        fps: Double,
        opacity: Double,
        additive: Bool
    ) {
        let frames = store.packedEffectFrames(packedKey: key, count: count)
        guard !frames.isEmpty else { return }
        let idx = Int(max(0.0, t) * fps) % frames.count
        let img = frames[idx]
        let rect = CGRect(x: cx - drawW * 0.5, y: cy - drawH * 0.5, width: drawW, height: drawH)
        context.drawLayer { layer in
            if additive { layer.blendMode = .plusLighter }
            layer.opacity = opacity
            layer.draw(layer.resolve(Image(uiImage: img)), in: rect)
        }
    }

    private static func drawRadialAura(
        in context: inout GraphicsContext,
        cx: CGFloat,
        cy: CGFloat,
        radius: CGFloat,
        color: Color,
        opacity: Double
    ) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            let rect = CGRect(x: cx - radius, y: cy - radius, width: radius * 2.0, height: radius * 2.0)
            layer.fill(
                Path(ellipseIn: rect),
                with: .radialGradient(
                    Gradient(colors: [color.opacity(opacity), color.opacity(opacity * 0.35), Color.clear]),
                    center: CGPoint(x: cx, y: cy),
                    startRadius: 2.0,
                    endRadius: radius
                )
            )
        }
    }

    private static func drawJetThrusters(
        in context: inout GraphicsContext,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        t: Double,
        primary: Color,
        core: Color
    ) {
        let flicker = 0.78 + 0.22 * Foundation.sin(t * 42.0)
        for dxSign: CGFloat in [-11.0, 11.0] {
            let bx = footX + dxSign * scale
            let by = footY - 4.0 * scale
            let len = (28.0 + 10.0 * CGFloat(flicker)) * scale
            let halfW = 7.5 * scale

            var flame = Path()
            flame.move(to: CGPoint(x: bx - halfW, y: by))
            flame.addLine(to: CGPoint(x: bx + halfW, y: by))
            flame.addLine(to: CGPoint(x: bx, y: by + len))
            flame.closeSubpath()

            var inner = Path()
            inner.move(to: CGPoint(x: bx - halfW * 0.48, y: by))
            inner.addLine(to: CGPoint(x: bx + halfW * 0.48, y: by))
            inner.addLine(to: CGPoint(x: bx, y: by + len * 0.65))
            inner.closeSubpath()

            context.drawLayer { layer in
                layer.blendMode = .plusLighter
                layer.fill(flame, with: .linearGradient(Gradient(colors: [primary.opacity(0.88), primary.opacity(0.0)]), startPoint: CGPoint(x: bx, y: by), endPoint: CGPoint(x: bx, y: by + len)))
                layer.fill(inner, with: .linearGradient(Gradient(colors: [core.opacity(0.95), core.opacity(0.0)]), startPoint: CGPoint(x: bx, y: by), endPoint: CGPoint(x: bx, y: by + len * 0.65)))
            }
        }
    }

    private static func drawChaosRings(
        in context: inout GraphicsContext,
        cx: CGFloat,
        cy: CGFloat,
        radius: CGFloat,
        scale: CGFloat,
        t: Double,
        color: Color
    ) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            for k in 0..<2 {
                let angle = t * (k == 0 ? 1.8 : -2.3) + Double(k) * 1.1
                layer.drawLayer { sub in
                    sub.translateBy(x: cx, y: cy)
                    sub.rotate(by: Angle(radians: angle))
                    let rx = radius * (k == 0 ? 1.0 : 0.82)
                    let ry = radius * (k == 0 ? 0.38 : 0.46)
                    let rect = CGRect(x: -rx, y: -ry, width: rx * 2.0, height: ry * 2.0)
                    sub.stroke(Path(ellipseIn: rect), with: .color(color.opacity(0.75)), lineWidth: max(1.5, 3.0 * scale))
                }
            }
        }
    }

    private static func drawMandalaDisk(
        in context: inout GraphicsContext,
        cx: CGFloat,
        cy: CGFloat,
        radius: CGFloat,
        scale: CGFloat,
        t: Double,
        color: Color
    ) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            layer.translateBy(x: cx, y: cy)
            layer.rotate(by: Angle(radians: t * 1.25))
            let outer = CGRect(x: -radius, y: -radius, width: radius * 2.0, height: radius * 2.0)
            let inner = CGRect(x: -radius * 0.72, y: -radius * 0.72, width: radius * 1.44, height: radius * 1.44)
            layer.stroke(Path(ellipseIn: outer), with: .color(color.opacity(0.82)), lineWidth: max(1.4, 2.5 * scale))
            layer.stroke(Path(ellipseIn: inner), with: .color(color.opacity(0.62)), lineWidth: max(1.1, 1.8 * scale))

            for rot in [0.0, Double.pi / 4.0] {
                var sq = Path()
                let r = radius * 0.72
                for i in 0..<4 {
                    let a = rot + Double(i) * Double.pi / 2.0
                    let pt = CGPoint(x: CGFloat(Foundation.cos(a)) * r, y: CGFloat(Foundation.sin(a)) * r)
                    if i == 0 { sq.move(to: pt) } else { sq.addLine(to: pt) }
                }
                sq.closeSubpath()
                layer.stroke(sq, with: .color(color.opacity(0.72)), lineWidth: max(1.1, 1.8 * scale))
            }
        }
    }

    private static func drawRuneFloorRing(
        in context: inout GraphicsContext,
        cx: CGFloat,
        cy: CGFloat,
        rx: CGFloat,
        ry: CGFloat,
        t: Double,
        color: Color
    ) {
        let pulse = 0.70 + 0.30 * Foundation.sin(t * 4.5)
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            let rect = CGRect(x: cx - rx, y: cy - ry, width: rx * 2.0, height: ry * 2.0)
            layer.stroke(Path(ellipseIn: rect), with: .color(color.opacity(0.76 * pulse)), lineWidth: max(1.4, ry * 0.14))
            let rect2 = CGRect(x: cx - rx * 0.70, y: cy - ry * 0.70, width: rx * 1.40, height: ry * 1.40)
            layer.stroke(Path(ellipseIn: rect2), with: .color(color.opacity(0.45 * pulse)), lineWidth: max(1.0, ry * 0.09))
        }
    }

    private static func drawRisingSparks(
        in context: inout GraphicsContext,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        t: Double,
        color: Color,
        count: Int
    ) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            for i in 0..<count {
                let seed = Double(i) * 1.37
                let p = armyWrapUnit(t * (0.65 + Double(i % 3) * 0.22) + seed)
                let spread = CGFloat(Foundation.sin(seed * 5.7 + t * 2.4)) * 42.0 * scale
                let px = footX + spread
                let py = footY - CGFloat(p) * 138.0 * scale
                let alpha = Foundation.sin(p * Double.pi) * 0.90
                let r = (2.6 + CGFloat(i % 3) * 1.1) * scale
                layer.fill(
                    Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                    with: .color(color.opacity(alpha))
                )
            }
        }
    }

    private static func drawOrbitingOrbs(
        in context: inout GraphicsContext,
        cx: CGFloat,
        cy: CGFloat,
        rx: CGFloat,
        ry: CGFloat,
        scale: CGFloat,
        t: Double,
        color: Color,
        count: Int
    ) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            for i in 0..<count {
                let a = t + Double(i) * (2.0 * Double.pi / Double(max(1, count)))
                let ox = cx + CGFloat(Foundation.cos(a)) * rx
                let oy = cy + CGFloat(Foundation.sin(a)) * ry
                let r = 6.2 * scale
                layer.fill(
                    Path(ellipseIn: CGRect(x: ox - r, y: oy - r, width: r * 2.0, height: r * 2.0)),
                    with: .radialGradient(
                        Gradient(colors: [Color.white.opacity(0.95), color.opacity(0.85), Color.clear]),
                        center: CGPoint(x: ox, y: oy),
                        startRadius: 0.5,
                        endRadius: r
                    )
                )
            }
        }
    }

    private static func drawLightningArcs(
        in context: inout GraphicsContext,
        cx: CGFloat,
        cy: CGFloat,
        radius: CGFloat,
        scale: CGFloat,
        t: Double,
        color: Color,
        boltCount: Int
    ) {
        let step = Int(floor(max(0.0, t) * 14.0))
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            for b in 0..<boltCount {
                let h = (step * 73 + b * 197) & 0xFFFF
                let a0 = Double(h % 360) * Double.pi / 180.0
                let a1 = a0 + 1.15 + Double((h >> 5) % 90) * Double.pi / 180.0
                let p0 = CGPoint(x: cx + CGFloat(Foundation.cos(a0)) * radius * 0.72, y: cy + CGFloat(Foundation.sin(a0)) * radius * 0.85)
                let p3 = CGPoint(x: cx + CGFloat(Foundation.cos(a1)) * radius * 0.92, y: cy + CGFloat(Foundation.sin(a1)) * radius * 0.95)
                let jx1 = CGFloat(((h >> 2) % 29) - 14) * scale
                let jy1 = CGFloat(((h >> 6) % 29) - 14) * scale
                let jx2 = CGFloat(((h >> 9) % 29) - 14) * scale
                let jy2 = CGFloat(((h >> 11) % 29) - 14) * scale
                let p1 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.35 + jx1, y: p0.y + (p3.y - p0.y) * 0.35 + jy1)
                let p2 = CGPoint(x: p0.x + (p3.x - p0.x) * 0.70 + jx2, y: p0.y + (p3.y - p0.y) * 0.70 + jy2)

                var bolt = Path()
                bolt.move(to: p0)
                bolt.addLine(to: p1)
                bolt.addLine(to: p2)
                bolt.addLine(to: p3)
                layer.stroke(bolt, with: .color(color.opacity(0.85)), lineWidth: max(1.6, 3.0 * scale))
                layer.stroke(bolt, with: .color(Color.white.opacity(0.92)), lineWidth: max(0.8, 1.3 * scale))
            }
        }
    }
}


// MARK: - Hiệu Ứng Tóc Đặc Biệt (Saiyan · Nguyên Tố · Xicor Gamma · Broly Doppler · Giáng Sinh) & Khói Balo Sinh Học / Công Nghệ

enum ArmyHairEffectKind: Equatable {
    case superSaiyanGold       // Tóc SSJ1/SSJ3/Goku/Super Saiyan: khí công vàng rực
    case superSaiyanElectric   // Tóc SSJ2 / SSJ2 Gohan: khí công vàng + tia sét xanh
    case superSaiyanBlue       // Tóc SSJ Blue / Vegeta SSJ Blue: khí công xanh lam + vòng rune
    case ultraInstinct         // Tóc Ultra Instinct: hào quang bạc-xanh trắng dịu + hạt sao
    case fire                  // Tóc Lửa / Ánh Nến / Lò Sưởi: lửa gốc fx/lua.png + tàn lửa
    case ice                   // Tóc Băng / Băng Tuyết / Bão Tuyết / Pha Lê Băng: băng gốc fx/freeze.png + tinh thể tuyết
    case lightning             // Tóc Sét: sét gốc fx/electric.png + tia điện quanh đầu
    case neonRainbow           // Tóc Neon / Cầu Vồng / Cực Quang: hào quang đổi sắc cầu vồng + sao
    case oceanWave             // Tóc Sóng Biển: quầng xanh ngọc + bong bóng nước bay lên
    case sakura                // Tóc Hoa Anh Đào / Hoa Trạng Nguyên: cánh hoa hồng rơi xoay
    case xicorGamma(phase: Int)// Tóc Xicor / Xicor Gamma Phase 1..4 & Emerald: khí công ngọc lục bảo / cyan
    case brolyDoppler(isRuby: Bool) // Tóc Broly SS / Doppler Phase 1..4 / Ruby: sét hồng đỏ hoặc xanh lam-tím
    case christmasSparkle      // Các tóc Giáng Sinh khác & Nón Noel: tuyết + sao vàng fx/sao.png
}

enum ArmyBagEffectKind: Equatable {
    case bioChemicalSmoke      // Balo SAS Công Nghệ (517, 4Small5352): khói độc xanh neon + bong bóng hóa học bốc từ bình sau lưng
    case deltaPlasmaExhaust    // Balo DELTA Công Nghệ (509, 4Small2717): tia lửa & khói cam nóng từ nòng pháo sau lưng
    case swatTechVent          // Balo SWAT Công Nghệ (513) & Rìa Công Nghệ (675, 679, 683): khí xả công nghệ nhẹ sau lưng
}

enum ArmyAccessoryEffects {
    static func resolveHair(hairItemId: Int?, hairVisible: Bool) -> ArmyHairEffectKind? {
        guard hairVisible, let hid = hairItemId else { return nil }
        switch hid {
        case 283, 284, 285, 286, 437, 447:
            return .superSaiyanGold
        case 439, 448:
            return .superSaiyanElectric
        case 438, 449, 451:
            return .superSaiyanBlue
        case 440:
            return .ultraInstinct
        case 441, 601, 607:
            return .fire
        case 442, 605, 612, 614:
            return .ice
        case 445:
            return .lightning
        case 443, 450, 611:
            return .neonRainbow
        case 444:
            return .oceanWave
        case 446, 616:
            return .sakura
        case 289:
            return .xicorGamma(phase: 0)
        case 452...456:
            return .xicorGamma(phase: hid - 451)
        case 288, 457, 458, 459, 460:
            return .brolyDoppler(isRuby: false)
        case 461:
            return .brolyDoppler(isRuby: true)
        case 290, 600, 602, 603, 604, 606, 608, 609, 610, 613, 615, 617, 618, 619:
            return .christmasSparkle
        default:
            return nil
        }
    }

    static func resolveBag(bagItemId: Int?, bagVisible: Bool) -> ArmyBagEffectKind? {
        guard bagVisible, let bid = bagItemId else { return nil }
        switch bid {
        case 517:
            return .bioChemicalSmoke
        case 509:
            return .deltaPlasmaExhaust
        case 513, 675, 679, 683:
            return .swatTechVent
        default:
            return nil
        }
    }

    // MARK: - Vẽ Lớp Sau Nhân Vật (Khói Balo + Hào Quang Sau Tóc)

    static func drawBack(
        in context: inout GraphicsContext,
        hairFx: ArmyHairEffectKind?,
        bagFx: ArmyBagEffectKind?,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        elapsedTime t: Double
    ) {
        let store = Army3AssetStore.shared
        let headY = footY - 114.0 * scale

        // 1. Khói sinh học / Khí xả từ Balo phía sau lưng (đảo đúng chiều quay mặt)
        if let bag = bagFx {
            let backDir: CGFloat = facingRight ? -1.0 : 1.0
            switch bag {
            case .bioChemicalSmoke:
                // Miệng bình hóa học xanh neon nằm sau vai (khoảng -44px, -92px tính theo x4)
                let ventX = footX + backDir * 42.0 * scale
                let ventY = footY - 94.0 * scale

                // Quầng sáng xanh hóa học ngay miệng bình
                let pulse = 0.72 + 0.28 * Foundation.sin(t * 5.2)
                drawSoftGlow(in: &context, cx: ventX, cy: ventY, r: 30.0 * scale, color: Color(red: 0.30, green: 1.0, blue: 0.28), opacity: 0.50 * pulse)

                // Lớp khói độc gốc fx/khoidoc.png bốc lên theo chiều ngược hướng nhìn
                let smokeFrames = store.packedEffectFrames(packedKey: "fx/khoidoc.png", count: 5)
                if !smokeFrames.isEmpty {
                    for i in 0..<4 {
                        let phase = armyWrapUnit(t * 0.58 + Double(i) * 0.25)
                        let fIdx = min(smokeFrames.count - 1, Int(phase * Double(smokeFrames.count)))
                        let img = smokeFrames[fIdx]
                        let driftX = backDir * CGFloat(phase) * 34.0 * scale + CGFloat(Foundation.sin(t * 2.8 + Double(i) * 1.9)) * 7.0 * scale
                        let riseY = -CGFloat(phase) * 76.0 * scale
                        let sz = (34.0 + CGFloat(phase) * 44.0) * scale
                        let alpha = Foundation.sin(phase * Double.pi) * 0.78
                        let rect = CGRect(x: ventX + driftX - sz * 0.5, y: ventY + riseY - sz * 0.5, width: sz, height: sz)
                        context.drawLayer { layer in
                            layer.blendMode = .plusLighter
                            layer.opacity = alpha
                            layer.draw(layer.resolve(Image(uiImage: img)), in: rect)
                        }
                    }
                }

                // Khói sương mềm + bong bóng hóa học xanh neon bay lên
                context.drawLayer { layer in
                    layer.blendMode = .plusLighter
                    for i in 0..<8 {
                        let seed = Double(i) * 1.47
                        let p = armyWrapUnit(t * (0.50 + Double(i % 3) * 0.14) + seed * 0.31)
                        let px = ventX + backDir * CGFloat(p) * 38.0 * scale + CGFloat(Foundation.sin(t * 3.4 + seed * 4.0)) * 9.0 * scale
                        let py = ventY - CGFloat(p) * 84.0 * scale
                        let r = (3.0 + CGFloat(i % 3) * 1.6) * scale * (1.0 - CGFloat(p) * 0.35)
                        let alpha = Foundation.sin(p * Double.pi) * 0.85
                        layer.fill(
                            Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                            with: .color(Color(red: 0.44, green: 1.0, blue: 0.34).opacity(alpha))
                        )
                    }
                }

            case .deltaPlasmaExhaust:
                let ventX = footX + backDir * 44.0 * scale
                let ventY = footY - 102.0 * scale
                let pulse = 0.70 + 0.30 * Foundation.sin(t * 7.5)
                drawSoftGlow(in: &context, cx: ventX, cy: ventY, r: 28.0 * scale, color: Color(red: 1.0, green: 0.56, blue: 0.12), opacity: 0.52 * pulse)
                context.drawLayer { layer in
                    layer.blendMode = .plusLighter
                    for i in 0..<7 {
                        let seed = Double(i) * 1.63
                        let p = armyWrapUnit(t * (0.72 + Double(i % 3) * 0.18) + seed * 0.29)
                        let px = ventX + backDir * CGFloat(p) * 40.0 * scale + CGFloat(Foundation.sin(t * 4.0 + seed)) * 5.0 * scale
                        let py = ventY - CGFloat(p) * 58.0 * scale
                        let r = (2.8 + CGFloat(i % 3) * 1.2) * scale
                        let alpha = Foundation.sin(p * Double.pi) * 0.88
                        layer.fill(
                            Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                            with: .color(Color(red: 1.0, green: 0.66, blue: 0.20).opacity(alpha))
                        )
                    }
                }

            case .swatTechVent:
                let ventX = footX + backDir * 36.0 * scale
                let ventY = footY - 98.0 * scale
                drawSoftGlow(in: &context, cx: ventX, cy: ventY, r: 22.0 * scale, color: Color(red: 0.35, green: 0.90, blue: 1.0), opacity: 0.34)
                context.drawLayer { layer in
                    layer.blendMode = .plusLighter
                    for i in 0..<5 {
                        let p = armyWrapUnit(t * 0.55 + Double(i) * 0.20)
                        let px = ventX + backDir * CGFloat(p) * 28.0 * scale
                        let py = ventY - CGFloat(p) * 52.0 * scale
                        let r = (4.5 + CGFloat(p) * 6.0) * scale
                        let alpha = Foundation.sin(p * Double.pi) * 0.32
                        layer.fill(
                            Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                            with: .color(Color(red: 0.58, green: 0.94, blue: 1.0).opacity(alpha))
                        )
                    }
                }
            }
        }

        // 2. Hào quang phía sau Tóc đặc biệt
        guard let hair = hairFx else { return }
        switch hair {
        case .superSaiyanGold, .superSaiyanElectric:
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 64.0 * scale, color: Color(red: 1.0, green: 0.84, blue: 0.16), opacity: 0.44)
            drawKiFlameSpikes(in: &context, cx: footX, cy: headY + 12.0 * scale, r: 54.0 * scale, scale: scale, t: t, color: Color(red: 1.0, green: 0.88, blue: 0.25))

        case .superSaiyanBlue:
            let blue = Color(red: 0.20, green: 0.78, blue: 1.0)
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 66.0 * scale, color: blue, opacity: 0.46)
            drawKiFlameSpikes(in: &context, cx: footX, cy: headY + 12.0 * scale, r: 56.0 * scale, scale: scale, t: t, color: blue)

        case .ultraInstinct:
            let silver = Color(red: 0.82, green: 0.94, blue: 1.0)
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 72.0 * scale, color: silver, opacity: 0.48)
            drawKiFlameSpikes(in: &context, cx: footX, cy: headY + 14.0 * scale, r: 60.0 * scale, scale: scale, t: t * 0.85, color: silver)

        case .fire:
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 60.0 * scale, color: Color(red: 1.0, green: 0.36, blue: 0.08), opacity: 0.46)
            drawPackedStrip(in: &context, store: store, key: "fx/lua.png", count: 4, cx: footX, cy: headY - 6.0 * scale, drawW: 112.0 * scale, drawH: 126.0 * scale, t: t, fps: 12.0, opacity: 0.76)

        case .ice:
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 62.0 * scale, color: Color(red: 0.46, green: 0.92, blue: 1.0), opacity: 0.44)
            drawPackedStrip(in: &context, store: store, key: "fx/freeze.png", count: 4, cx: footX, cy: headY, drawW: 112.0 * scale, drawH: 112.0 * scale, t: t, fps: 8.5, opacity: 0.64)

        case .lightning:
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 64.0 * scale, color: Color(red: 0.38, green: 0.86, blue: 1.0), opacity: 0.46)
            drawPackedStrip(in: &context, store: store, key: "fx/electric.png", count: 4, cx: footX, cy: headY, drawW: 118.0 * scale, drawH: 124.0 * scale, t: t, fps: 13.0, opacity: 0.72)

        case .neonRainbow:
            let hue = armyWrapUnit(t * 0.28)
            let col = Color(hue: hue, saturation: 0.92, brightness: 1.0)
            let col2 = Color(hue: armyWrapUnit(hue + 0.33), saturation: 0.92, brightness: 1.0)
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 68.0 * scale, color: col, opacity: 0.46)
            drawKiFlameSpikes(in: &context, cx: footX, cy: headY + 10.0 * scale, r: 52.0 * scale, scale: scale, t: t, color: col2)

        case .oceanWave:
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 62.0 * scale, color: Color(red: 0.16, green: 0.82, blue: 1.0), opacity: 0.42)

        case .sakura:
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 60.0 * scale, color: Color(red: 1.0, green: 0.54, blue: 0.76), opacity: 0.38)

        case .xicorGamma(let phase):
            let col = phase == 5
                ? Color(red: 0.16, green: 1.0, blue: 0.54)
                : (phase % 2 == 0 ? Color(red: 0.20, green: 0.95, blue: 0.76) : Color(red: 0.36, green: 0.84, blue: 1.0))
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 66.0 * scale, color: col, opacity: 0.46)
            drawKiFlameSpikes(in: &context, cx: footX, cy: headY + 12.0 * scale, r: 56.0 * scale, scale: scale, t: t * 1.15, color: col)

        case .brolyDoppler(let isRuby):
            let col = isRuby ? Color(red: 1.0, green: 0.18, blue: 0.34) : Color(red: 0.54, green: 0.36, blue: 1.0)
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 68.0 * scale, color: col, opacity: 0.48)
            drawKiFlameSpikes(in: &context, cx: footX, cy: headY + 12.0 * scale, r: 58.0 * scale, scale: scale, t: t * 1.2, color: col)

        case .christmasSparkle:
            drawSoftGlow(in: &context, cx: footX, cy: headY, r: 56.0 * scale, color: Color(red: 1.0, green: 0.88, blue: 0.48), opacity: 0.34)
        }
    }

    // MARK: - Vẽ Lớp Trước Nhân Vật (Hạt Bay, Tia Sét Tóc, Cánh Hoa, Tuyết Sao)

    static func drawFront(
        in context: inout GraphicsContext,
        hairFx: ArmyHairEffectKind?,
        bagFx: ArmyBagEffectKind?,
        footX: CGFloat,
        footY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        elapsedTime t: Double
    ) {
        let store = Army3AssetStore.shared
        let headY = footY - 114.0 * scale

        if let bag = bagFx, bag == .bioChemicalSmoke {
            // Một vài hạt bào tử xanh độc bay nhẹ phía trước nhân vật tạo chiều sâu
            let backDir: CGFloat = facingRight ? -1.0 : 1.0
            context.drawLayer { layer in
                layer.blendMode = .plusLighter
                for i in 0..<4 {
                    let p = armyWrapUnit(t * 0.62 + Double(i) * 0.25)
                    let px = footX + backDir * (20.0 + CGFloat(p) * 26.0) * scale + CGFloat(Foundation.cos(t * 3.1 + Double(i) * 2.0)) * 8.0 * scale
                    let py = footY - 82.0 * scale - CGFloat(p) * 62.0 * scale
                    let r = 2.6 * scale
                    layer.fill(
                        Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                        with: .color(Color(red: 0.56, green: 1.0, blue: 0.44).opacity(Foundation.sin(p * Double.pi) * 0.82))
                    )
                }
            }
        }

        guard let hair = hairFx else { return }
        switch hair {
        case .superSaiyanGold:
            drawHeadParticles(in: &context, cx: footX, cy: headY, scale: scale, t: t, color: Color(red: 1.0, green: 0.90, blue: 0.30), count: 8)

        case .superSaiyanElectric:
            drawHeadParticles(in: &context, cx: footX, cy: headY, scale: scale, t: t, color: Color(red: 1.0, green: 0.92, blue: 0.32), count: 6)
            drawHeadSparks(in: &context, cx: footX, cy: headY, r: 44.0 * scale, scale: scale, t: t, color: Color(red: 0.42, green: 0.90, blue: 1.0), count: 3)

        case .superSaiyanBlue:
            drawHeadParticles(in: &context, cx: footX, cy: headY, scale: scale, t: t, color: Color(red: 0.38, green: 0.88, blue: 1.0), count: 9)
            drawHeadSparks(in: &context, cx: footX, cy: headY, r: 44.0 * scale, scale: scale, t: t, color: Color(red: 0.55, green: 0.94, blue: 1.0), count: 2)

        case .ultraInstinct:
            drawHeadParticles(in: &context, cx: footX, cy: headY, scale: scale, t: t * 0.8, color: Color(red: 0.92, green: 0.97, blue: 1.0), count: 10)
            drawPackedStrip(in: &context, store: store, key: "fx/sao.png", count: 3, cx: footX + CGFloat(Foundation.cos(t * 2.1)) * 34.0 * scale, cy: headY - 12.0 * scale, drawW: 36.0 * scale, drawH: 36.0 * scale, t: t, fps: 8.0, opacity: 0.85)

        case .fire:
            drawHeadParticles(in: &context, cx: footX, cy: headY, scale: scale, t: t * 1.3, color: Color(red: 1.0, green: 0.58, blue: 0.14), count: 10)

        case .ice:
            drawSnowflakes(in: &context, cx: footX, cy: headY, scale: scale, t: t, color: Color(red: 0.72, green: 0.96, blue: 1.0), count: 6)

        case .lightning:
            drawHeadSparks(in: &context, cx: footX, cy: headY, r: 48.0 * scale, scale: scale, t: t, color: Color(red: 0.48, green: 0.92, blue: 1.0), count: 4)

        case .neonRainbow:
            let col = Color(hue: armyWrapUnit(t * 0.35 + 0.5), saturation: 0.90, brightness: 1.0)
            drawHeadParticles(in: &context, cx: footX, cy: headY, scale: scale, t: t, color: col, count: 10)
            drawPackedStrip(in: &context, store: store, key: "fx/sao.png", count: 3, cx: footX + CGFloat(Foundation.sin(t * 2.4)) * 30.0 * scale, cy: headY - 18.0 * scale, drawW: 34.0 * scale, drawH: 34.0 * scale, t: t, fps: 9.0, opacity: 0.88)

        case .oceanWave:
            context.drawLayer { layer in
                layer.blendMode = .plusLighter
                for i in 0..<8 {
                    let seed = Double(i) * 1.31
                    let p = armyWrapUnit(t * (0.55 + Double(i % 3) * 0.15) + seed)
                    let px = footX + CGFloat(Foundation.sin(t * 2.8 + seed * 4.0)) * 36.0 * scale
                    let py = headY + 20.0 * scale - CGFloat(p) * 74.0 * scale
                    let r = (3.2 + CGFloat(i % 3) * 1.3) * scale
                    let alpha = Foundation.sin(p * Double.pi) * 0.85
                    layer.stroke(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)), with: .color(Color(red: 0.45, green: 0.92, blue: 1.0).opacity(alpha)), lineWidth: max(1.0, 1.4 * scale))
                }
            }

        case .sakura:
            context.drawLayer { layer in
                for i in 0..<8 {
                    let seed = Double(i) * 1.73
                    let p = armyWrapUnit(t * (0.42 + Double(i % 3) * 0.10) + seed)
                    let px = footX + CGFloat(Foundation.sin(t * 2.2 + seed * 3.0)) * 44.0 * scale
                    let py = headY - 38.0 * scale + CGFloat(p) * 96.0 * scale
                    let alpha = Foundation.sin(p * Double.pi) * 0.90
                    layer.drawLayer { sub in
                        sub.translateBy(x: px, y: py)
                        sub.rotate(by: Angle(radians: t * 2.6 + seed))
                        let rect = CGRect(x: -4.2 * scale, y: -2.4 * scale, width: 8.4 * scale, height: 4.8 * scale)
                        sub.fill(Path(ellipseIn: rect), with: .color(Color(red: 1.0, green: 0.68, blue: 0.84).opacity(alpha)))
                    }
                }
            }

        case .xicorGamma(let phase):
            let col = phase == 5 ? Color(red: 0.24, green: 1.0, blue: 0.58) : Color(red: 0.36, green: 0.96, blue: 0.88)
            drawHeadParticles(in: &context, cx: footX, cy: headY, scale: scale, t: t, color: col, count: 8)
            drawHeadSparks(in: &context, cx: footX, cy: headY, r: 44.0 * scale, scale: scale, t: t, color: col, count: 2)

        case .brolyDoppler(let isRuby):
            let col = isRuby ? Color(red: 1.0, green: 0.26, blue: 0.44) : Color(red: 0.64, green: 0.48, blue: 1.0)
            drawHeadParticles(in: &context, cx: footX, cy: headY, scale: scale, t: t, color: col, count: 8)
            drawHeadSparks(in: &context, cx: footX, cy: headY, r: 48.0 * scale, scale: scale, t: t, color: col, count: 3)

        case .christmasSparkle:
            drawSnowflakes(in: &context, cx: footX, cy: headY, scale: scale, t: t, color: Color(red: 0.96, green: 0.98, blue: 1.0), count: 5)
            drawPackedStrip(in: &context, store: store, key: "fx/sao.png", count: 3, cx: footX + CGFloat(Foundation.cos(t * 2.0)) * 32.0 * scale, cy: headY - 14.0 * scale, drawW: 34.0 * scale, drawH: 34.0 * scale, t: t, fps: 8.5, opacity: 0.85)
        }
    }

    // MARK: - Helpers

    private static func drawSoftGlow(in context: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat, color: Color, opacity: Double) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            layer.fill(
                Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2.0, height: r * 2.0)),
                with: .radialGradient(
                    Gradient(colors: [color.opacity(opacity), color.opacity(opacity * 0.35), Color.clear]),
                    center: CGPoint(x: cx, y: cy),
                    startRadius: 1.5,
                    endRadius: r
                )
            )
        }
    }

    private static func drawPackedStrip(
        in context: inout GraphicsContext,
        store: Army3AssetStore,
        key: String,
        count: Int,
        cx: CGFloat,
        cy: CGFloat,
        drawW: CGFloat,
        drawH: CGFloat,
        t: Double,
        fps: Double,
        opacity: Double
    ) {
        let frames = store.packedEffectFrames(packedKey: key, count: count)
        guard !frames.isEmpty else { return }
        let idx = Int(max(0.0, t) * fps) % frames.count
        let img = frames[idx]
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            layer.opacity = opacity
            layer.draw(layer.resolve(Image(uiImage: img)), in: CGRect(x: cx - drawW * 0.5, y: cy - drawH * 0.5, width: drawW, height: drawH))
        }
    }

    private static func drawKiFlameSpikes(in context: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat, scale: CGFloat, t: Double, color: Color) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            for i in 0..<6 {
                let phase = armyWrapUnit(t * 2.6 + Double(i) * 0.17)
                let angle = -Double.pi * 0.85 + Double(i) * (Double.pi * 0.70 / 5.0)
                let len = r * (0.72 + 0.38 * CGFloat(Foundation.sin(phase * Double.pi)))
                let bx = cx + CGFloat(Foundation.cos(angle)) * r * 0.25
                let by = cy + CGFloat(Foundation.sin(angle)) * r * 0.18
                let tx = cx + CGFloat(Foundation.cos(angle)) * len
                let ty = cy + CGFloat(Foundation.sin(angle)) * len - 14.0 * scale
                let perpX = -CGFloat(Foundation.sin(angle)) * 10.0 * scale
                let perpY = CGFloat(Foundation.cos(angle)) * 10.0 * scale

                var spike = Path()
                spike.move(to: CGPoint(x: bx - perpX, y: by - perpY))
                spike.addLine(to: CGPoint(x: tx, y: ty))
                spike.addLine(to: CGPoint(x: bx + perpX, y: by + perpY))
                spike.closeSubpath()
                layer.fill(spike, with: .color(color.opacity(0.32 * Foundation.sin(phase * Double.pi))))
            }
        }
    }

    private static func drawHeadParticles(in context: inout GraphicsContext, cx: CGFloat, cy: CGFloat, scale: CGFloat, t: Double, color: Color, count: Int) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            for i in 0..<count {
                let seed = Double(i) * 1.49
                let p = armyWrapUnit(t * (0.75 + Double(i % 3) * 0.20) + seed * 0.37)
                let px = cx + CGFloat(Foundation.sin(seed * 5.1 + t * 2.6)) * 38.0 * scale
                let py = cy + 26.0 * scale - CGFloat(p) * 84.0 * scale
                let r = (2.4 + CGFloat(i % 3) * 1.0) * scale
                layer.fill(
                    Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                    with: .color(color.opacity(Foundation.sin(p * Double.pi) * 0.90))
                )
            }
        }
    }

    private static func drawSnowflakes(in context: inout GraphicsContext, cx: CGFloat, cy: CGFloat, scale: CGFloat, t: Double, color: Color, count: Int) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            for i in 0..<count {
                let seed = Double(i) * 1.91
                let p = armyWrapUnit(t * 0.45 + seed * 0.33)
                let px = cx + CGFloat(Foundation.sin(t * 1.8 + seed * 4.0)) * 42.0 * scale
                let py = cy - 34.0 * scale + CGFloat(p) * 88.0 * scale
                let r = (4.0 + CGFloat(i % 3) * 1.5) * scale
                let alpha = Foundation.sin(p * Double.pi) * 0.88
                var star = Path()
                for k in 0..<3 {
                    let a = t * 1.4 + seed + Double(k) * Double.pi / 3.0
                    let dx = CGFloat(Foundation.cos(a)) * r
                    let dy = CGFloat(Foundation.sin(a)) * r
                    star.move(to: CGPoint(x: px - dx, y: py - dy))
                    star.addLine(to: CGPoint(x: px + dx, y: py + dy))
                }
                layer.stroke(star, with: .color(color.opacity(alpha)), lineWidth: max(1.0, 1.3 * scale))
            }
        }
    }

    private static func drawHeadSparks(in context: inout GraphicsContext, cx: CGFloat, cy: CGFloat, r: CGFloat, scale: CGFloat, t: Double, color: Color, count: Int) {
        let step = Int(floor(max(0.0, t) * 15.0))
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            for b in 0..<count {
                let h = (step * 89 + b * 211) & 0xFFFF
                let a0 = Double(h % 360) * Double.pi / 180.0
                let a1 = a0 + 1.05 + Double((h >> 5) % 80) * Double.pi / 180.0
                let p0 = CGPoint(x: cx + CGFloat(Foundation.cos(a0)) * r * 0.78, y: cy + CGFloat(Foundation.sin(a0)) * r * 0.78)
                let p2 = CGPoint(x: cx + CGFloat(Foundation.cos(a1)) * r, y: cy + CGFloat(Foundation.sin(a1)) * r)
                let jx = CGFloat(((h >> 3) % 25) - 12) * scale
                let jy = CGFloat(((h >> 8) % 25) - 12) * scale
                let p1 = CGPoint(x: (p0.x + p2.x) * 0.5 + jx, y: (p0.y + p2.y) * 0.5 + jy)
                var bolt = Path()
                bolt.move(to: p0)
                bolt.addLine(to: p1)
                bolt.addLine(to: p2)
                layer.stroke(bolt, with: .color(color.opacity(0.86)), lineWidth: max(1.5, 2.6 * scale))
                layer.stroke(bolt, with: .color(Color.white.opacity(0.92)), lineWidth: max(0.8, 1.1 * scale))
            }
        }
    }
}
