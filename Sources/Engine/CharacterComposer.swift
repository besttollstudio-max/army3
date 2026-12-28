import Foundation
import CoreGraphics
import UIKit

enum CharacterComposer {
    // Exact CharInfo[30][7][3] extracted from GameLogic.dll ($ias::.cctor)
    // Slot order per frame: [0: Head, 1: Leg, 2: Body, 3: Gun, 4: Hat, 5: Back, 6: Extra]
    static let charInfo: [[(Int, Int, Int)]] = [
        // 0..1: Idle breathe
        [(0, -9, -33), (0, -5, -8), (0, -6, -15), (5, -17, -24), (0, -9, -33), (0, -14, -20), (0, -17, -33)],
        [(0, -9, -32), (0, -5, -8), (0, -6, -14), (5, -17, -23), (0, -9, -32), (0, -14, -19), (0, -17, -32)],
        // 2..6: Walk cycle
        [(0, -4, -33), (1, -4, -11), (1, -3, -16), (3, -14, -44), (0, -4, -34), (0, -11, -21), (0, -14, -44)],
        [(0, -6, -32), (2, -7, -9),  (2, -7, -16), (3, -16, -44), (0, -6, -33), (0, -13, -22), (0, -16, -44)],
        [(0, -5, -32), (3, -6, -9),  (3, -4, -16), (3, -13, -44), (0, -5, -33), (0, -11, -22), (0, -13, -44)],
        [(0, -6, -33), (4, -8, -10), (4, -7, -16), (3, -15, -46), (0, -6, -34), (0, -14, -23), (0, -15, -46)],
        [(0, -8, -33), (5, -7, -10), (5, -6, -17), (3, -17, -46), (0, -8, -34), (0, -15, -22), (0, -17, -46)],
        // 7..10: Jump / Airborne
        [(0, -10, -33), (0, -6, -8), (0, -7, -15), (3, -19, -42), (0, -10, -33), (0, -15, -20), (0, -19, -42)],
        [(1, -12, -33), (0, -6, -8), (0, -7, -17), (3, -19, -44), (1, -13, -33), (0, -13, -20), (0, -19, -44)],
        [(1, -12, -33), (0, -6, -8), (5, -6, -17), (3, -16, -48), (1, -13, -33), (0, -13, -20), (0, -16, -48)],
        [(1, -12, -33), (0, -6, -8), (7, -6, -19), (1, -17, -30), (1, -13, -33), (0, -13, -20), (0, -17, -33)],
        // 11..17: 7 Aim angles (0°, +22°, +45°, +68°, +90°, -22°, -45°)
        [(0, -6, -32),  (6, -7, -10), (6, -3, -15), (0, -15, -19), (0, -6, -33),  (0, -14, -20), (0, -15, -33)],
        [(1, -8, -33),  (6, -7, -10), (7, -3, -18), (1, -10, -27), (1, -10, -33), (0, -13, -19), (0, -12, -33)],
        [(2, -12, -30), (7, -7, -8),  (8, -3, -18), (2, -9, -33),  (1, -12, -30), (0, -13, -18), (0, -12, -33)],
        [(3, -12, -31), (7, -7, -8),  (9, -2, -23), (3, -2, -43),  (1, -14, -31), (0, -12, -18), (0, -14, -43)],
        [(3, -12, -32), (7, -7, -8),  (9, -4, -24), (4, 2, -45),   (1, -14, -32), (0, -11, -18), (0, -14, -43)],
        [(0, -7, -33),  (6, -7, -10), (5, -4, -17), (5, -16, -28), (0, -7, -34),  (0, -14, -22), (0, -15, -34)],
        [(0, -7, -33),  (6, -7, -10), (5, -3, -14), (6, -11, -36), (0, -7, -34),  (0, -15, -22), (0, -12, -36)],
        // 18..22: Hurt
        [(0, -6, -31), (6, -7, -10), (6, -3, -14), (0, -15, -18), (0, -6, -32), (0, -14, -19), (0, -15, -31)],
        [(0, -6, -32), (8, -3, -8),  (6, -3, -15), (0, -15, -19), (0, -6, -33), (0, -14, -20), (0, -15, -32)],
        [(0, -6, -31), (9, -3, -7),  (6, -3, -14), (0, -15, -18), (0, -6, -32), (0, -14, -19), (0, -15, -31)],
        [(0, -6, -30), (7, -7, -8),  (6, -3, -13), (0, -15, -17), (0, -6, -31), (0, -14, -18), (0, -15, -30)],
        [(0, -6, -32), (8, -3, -8),  (6, -3, -15), (0, -15, -19), (0, -6, -33), (0, -14, -20), (0, -15, -32)],
        // 23..29: Fire recoil
        [(0, -6, -32),  (6, -7, -10), (6, -3, -15), (0, -17, -19), (0, -6, -33),  (0, -14, -20), (0, -15, -33)],
        [(1, -8, -33),  (6, -7, -10), (7, -3, -18), (1, -12, -26), (1, -10, -33), (0, -13, -19), (0, -12, -33)],
        [(2, -12, -30), (7, -7, -8),  (8, -3, -18), (2, -11, -31), (1, -12, -30), (0, -13, -18), (0, -12, -33)],
        [(3, -12, -31), (7, -7, -8),  (9, -2, -23), (3, -3, -41),  (1, -14, -31), (0, -12, -18), (0, -14, -43)],
        [(3, -12, -32), (7, -7, -8),  (9, -4, -24), (4, 2, -43),   (1, -14, -32), (0, -11, -18), (0, -14, -43)],
        [(0, -7, -33),  (6, -7, -10), (5, -4, -17), (5, -18, -29), (0, -7, -34),  (0, -14, -22), (0, -15, -34)],
        [(0, -7, -33),  (6, -7, -10), (5, -3, -14), (6, -13, -38), (0, -7, -34),  (0, -15, -22), (0, -12, -36)]
    ]

    static func aimFrameIndex(angleDeg: Double, recoil: Double) -> Int {
        let base: Int
        if angleDeg <= -30 { base = 17 }
        else if angleDeg < -10 { base = 16 }
        else if angleDeg < 12 { base = 11 }
        else if angleDeg < 34 { base = 12 }
        else if angleDeg < 56 { base = 13 }
        else if angleDeg < 78 { base = 14 }
        else { base = 15 }
        return recoil > 0.25 ? (base + 12) : base
    }

    @MainActor
    static func drawCharacter(
        ctx: CGContext,
        store: ExternalAssetStore,
        rig: CharacterRigConfig,
        feetX: CGFloat,
        feetY: CGFloat,
        scale: CGFloat,
        flipX: Bool,
        frameIndex: Int,
        opacity: CGFloat = 1.0
    ) {
        let cf = max(0, min(charInfo.count - 1, frameIndex))
        let frameSlots = charInfo[cf]

        ctx.saveGState()
        ctx.setAlpha(opacity)
        ctx.interpolationQuality = .none
        ctx.translateBy(x: feetX, y: feetY)
        ctx.scaleBy(x: flipX ? -scale : scale, y: scale)

        // Shadow beneath boots (gui2/bong.png if available)
        if let bong = store.shadowCGImage() {
            let bw = CGFloat(bong.width) / 4.0
            let bh = CGFloat(bong.height) / 4.0
            ctx.saveGState()
            ctx.translateBy(x: -bw * 0.5, y: bh * 0.5)
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(bong, in: CGRect(x: 0, y: 0, width: bw, height: bh))
            ctx.restoreGState()
        } else {
            ctx.setFillColor(UIColor(white: 0.0, alpha: 0.35).cgColor)
            ctx.fillEllipse(in: CGRect(x: -11, y: -2.5, width: 22, height: 5))
        }

        // Exact $ias::$nkT draw order: Gun(3) -> Back(5) -> Head(0) -> Leg(1) -> Body(2)
        let drawOrder: [(slot: Int, partId: Int)] = [
            (3, rig.gunPartId),
            (5, rig.backPartId),
            (0, rig.headPartId),
            (1, rig.legPartId),
            (2, rig.bodyPartId)
        ]

        var drewAny = false
        for item in drawOrder {
            guard item.partId >= 0, item.partId < store.parts.count else { continue }
            let part = store.parts[item.partId]
            let (pFrameIdx, sdx, sdy) = frameSlots[item.slot]
            guard pFrameIdx >= 0, pFrameIdx < part.frames.count else { continue }
            let pf = part.frames[pFrameIdx]
            guard let cg = store.spriteImage(id: pf.id) else { continue }

            let lw = CGFloat(cg.width) / 4.0
            let lh = CGFloat(cg.height) / 4.0
            let drawX = CGFloat(sdx + pf.dx)
            let drawY = CGFloat(sdy + pf.dy)

            ctx.saveGState()
            ctx.translateBy(x: drawX, y: drawY + lh)
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: lw, height: lh))
            ctx.restoreGState()
            drewAny = true
        }

        // Clean fallback marker if out_army not yet imported
        if !drewAny {
            ctx.setFillColor(UIColor.fromHex(0x1B202C).cgColor)
            ctx.fill(CGRect(x: -10, y: -36, width: 20, height: 36))
            ctx.setStrokeColor(UIColor.fromHex(0x56D6F8).cgColor)
            ctx.setLineWidth(1.5)
            ctx.stroke(CGRect(x: -10, y: -36, width: 20, height: 36))
            ctx.setFillColor(UIColor.fromHex(0x40E894).cgColor)
            ctx.fill(CGRect(x: -8, y: -32, width: 16, height: 5))
            ctx.setFillColor(UIColor.fromHex(0xF8C040).cgColor)
            ctx.fill(CGRect(x: 0, y: -22, width: 18, height: 5))
        }

        ctx.restoreGState()
    }
}
