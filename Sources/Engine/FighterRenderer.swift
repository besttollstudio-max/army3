import Foundation
import CoreGraphics
import UIKit

extension UIColor {
    static func fromHex(_ hex: UInt32, alpha: CGFloat = 1.0) -> UIColor {
        let r = CGFloat((hex >> 16) & 0xFF) / 255.0
        let g = CGFloat((hex >> 8) & 0xFF) / 255.0
        let b = CGFloat(hex & 0xFF) / 255.0
        return UIColor(red: r, green: g, blue: b, alpha: alpha)
    }
}

enum FighterRenderer {
    static func drawFighter(
        ctx: CGContext,
        fighter: Fighter,
        loader: ArmyAssetLoader,
        time: Double,
        isActive: Bool = false
    ) {
        ctx.saveGState()
        ctx.interpolationQuality = .none

        // Ground shadow ellipse
        ctx.setFillColor(UIColor(white: 0.0, alpha: 0.35).cgColor)
        ctx.fillEllipse(in: CGRect(x: fighter.x - 13, y: fighter.y - 2.5, width: 26, height: 6))

        // Active turn indicator arrow above head
        if isActive {
            let bob = sin(time * 5.0) * 3.0
            let ay = CGFloat(fighter.y - 52.0 + bob)
            let ax = CGFloat(fighter.x)
            ctx.setFillColor(UIColor.fromHex(fighter.isPlayer ? 0x56D6F8 : 0xF8525E).cgColor)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: ax, y: ay + 7))
            ctx.addLine(to: CGPoint(x: ax - 5.5, y: ay))
            ctx.addLine(to: CGPoint(x: ax + 5.5, y: ay))
            ctx.closePath()
            ctx.fillPath()
        }

        var drewOriginal = false
        if fighter.useOriginalParts && loader.isOriginalPacked {
            drewOriginal = drawOriginalPartCharacter(ctx: ctx, fighter: fighter, loader: loader)
        }
        if !drewOriginal {
            drawProceduralPixelWarrior(ctx: ctx, fighter: fighter, time: time)
        }

        // Draw shield aura bubble if active
        if fighter.shieldTurns > 0 {
            let pulse = 0.25 + 0.12 * sin(time * 6.0)
            ctx.setStrokeColor(UIColor.fromHex(0x56D6F8, alpha: CGFloat(pulse + 0.45)).cgColor)
            ctx.setFillColor(UIColor.fromHex(0x56D6F8, alpha: CGFloat(pulse * 0.45)).cgColor)
            ctx.setLineWidth(1.8)
            let rect = CGRect(x: fighter.x - 22, y: fighter.y - 44, width: 44, height: 46)
            ctx.fillEllipse(in: rect)
            ctx.strokeEllipse(in: rect)
        }

        // Hit flash overlay
        if fighter.hitFlash > 0.05 {
            ctx.setFillColor(UIColor.fromHex(0xF8525E, alpha: CGFloat(fighter.hitFlash * 0.5)).cgColor)
            ctx.fillEllipse(in: CGRect(x: fighter.x - 16, y: fighter.y - 38, width: 32, height: 38))
        }

        ctx.restoreGState()
    }

    private static func drawOriginalPartCharacter(
        ctx: CGContext,
        fighter: Fighter,
        loader: ArmyAssetLoader
    ) -> Bool {
        var anyPart = false
        ctx.saveGState()
        ctx.translateBy(x: CGFloat(fighter.x), y: CGFloat(fighter.y))
        if fighter.facing < 0 {
            ctx.scaleBy(x: -1, y: 1)
        }

        // Draw order: leg -> body -> head
        let partIndices = [fighter.realLegPartIdx, fighter.realBodyPartIdx, fighter.realHeadPartIdx]
        let anchorOffsets: [CGFloat] = [-16, -24, -36]

        for (slot, pIdx) in partIndices.enumerated() {
            guard pIdx >= 0 && pIdx < loader.parts.count else { continue }
            let part = loader.parts[pIdx]
            let frameIdx: Int
            if !fighter.grounded && part.frames.count > 1 {
                frameIdx = min(1, part.frames.count - 1)
            } else {
                let walkStep = Int(abs(fighter.walkPhase)) % max(1, min(2, part.frames.count))
                frameIdx = walkStep
            }
            let frame = part.frames[frameIdx]
            guard let cg = loader.spriteImage(id: frame.id) else { continue }

            let lw = max(6, CGFloat(cg.width) / 4.0)
            let lh = max(6, CGFloat(cg.height) / 4.0)
            let drawX = CGFloat(frame.dx) - lw * 0.5
            let drawY = anchorOffsets[slot] + CGFloat(frame.dy) - lh * 0.5

            // Flip Y strictly for image blit in Y-down CoreGraphics context
            ctx.saveGState()
            ctx.translateBy(x: drawX, y: drawY + lh)
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: lw, height: lh))
            ctx.restoreGState()
            anyPart = true
        }

        ctx.restoreGState()

        if anyPart {
            drawRotatingWeapon(ctx: ctx, fighter: fighter, loader: loader)
        }
        return anyPart
    }

    private static func drawProceduralPixelWarrior(
        ctx: CGContext,
        fighter: Fighter,
        time: Double
    ) {
        let hair = HairOption.all[max(0, min(HairOption.all.count - 1, fighter.hairId))]
        let band = HeadbandOption.all[max(0, min(HeadbandOption.all.count - 1, fighter.headbandId))]
        let outfit = OutfitOption.all[max(0, min(OutfitOption.all.count - 1, fighter.outfitId))]

        let skin = UIColor(red: 0.94, green: 0.78, blue: 0.64, alpha: 1.0)
        let darkOutline = UIColor(red: 0.08, green: 0.09, blue: 0.12, alpha: 1.0)
        let bootColor = UIColor(red: 0.13, green: 0.14, blue: 0.17, alpha: 1.0)
        let shieldRim = UIColor.fromHex(0x56D6F8)

        let swing = CGFloat(fighter.grounded ? sin(fighter.walkPhase) * 3.5 : 3.0)
        let breath = CGFloat(fighter.grounded ? sin(time * 3.2) * 0.6 : -1.0)

        ctx.saveGState()
        ctx.translateBy(x: CGFloat(fighter.x), y: CGFloat(fighter.y))
        if fighter.facing < 0 {
            ctx.scaleBy(x: -1, y: 1)
        }

        // Back leg & boot
        ctx.setFillColor(darkOutline.cgColor)
        ctx.fill(CGRect(x: -7 - swing * 0.7, y: -11, width: 7, height: 11))
        ctx.setFillColor(UIColor.fromHex(outfit.pantsHex).cgColor)
        ctx.fill(CGRect(x: -6 - swing * 0.7, y: -10, width: 5, height: 6))
        ctx.setFillColor(bootColor.cgColor)
        ctx.fill(CGRect(x: -6 - swing * 0.7, y: -4, width: 6, height: 3))

        // Front leg & boot
        ctx.setFillColor(darkOutline.cgColor)
        ctx.fill(CGRect(x: 0 + swing * 0.7, y: -11, width: 7, height: 11))
        ctx.setFillColor(UIColor.fromHex(outfit.pantsHex).cgColor)
        ctx.fill(CGRect(x: 1 + swing * 0.7, y: -10, width: 5, height: 6))
        ctx.setFillColor(bootColor.cgColor)
        ctx.fill(CGRect(x: 1 + swing * 0.7, y: -4, width: 6, height: 3))

        // Trailing headband ribbon (behind head)
        let wave = CGFloat(sin(time * 6.5 + fighter.walkPhase) * 2.0)
        ctx.setFillColor(UIColor.fromHex(band.hex).cgColor)
        ctx.fill(CGRect(x: -15, y: -30 + breath + wave * 0.3, width: 7, height: 2.5))
        ctx.fill(CGRect(x: -19, y: -28 + breath + wave * 0.7, width: 5, height: 2.5))

        // Torso (solid outfit + crisp dark outline + chest trim)
        ctx.setFillColor(darkOutline.cgColor)
        ctx.fill(CGRect(x: -8, y: -25 + breath, width: 16, height: 16))
        ctx.setFillColor(UIColor.fromHex(outfit.bodyHex).cgColor)
        ctx.fill(CGRect(x: -7, y: -24 + breath, width: 14, height: 14))
        // Tactical belt
        ctx.setFillColor(UIColor(red: 0.16, green: 0.17, blue: 0.21, alpha: 1.0).cgColor)
        ctx.fill(CGRect(x: -7, y: -14 + breath, width: 14, height: 3))
        ctx.setFillColor(UIColor.fromHex(outfit.trimHex).cgColor)
        ctx.fill(CGRect(x: -2, y: -14 + breath, width: 4, height: 3))
        // Shoulder strap / vest trim
        ctx.fill(CGRect(x: 2, y: -23 + breath, width: 3, height: 9))

        // Back shield buckler resting on front-shoulder flank
        ctx.setFillColor(darkOutline.cgColor)
        ctx.fill(CGRect(x: -10, y: -24 + breath, width: 5, height: 12))
        ctx.setFillColor(UIColor(red: 0.22, green: 0.26, blue: 0.33, alpha: 1.0).cgColor)
        ctx.fill(CGRect(x: -9, y: -23 + breath, width: 3, height: 10))
        ctx.setFillColor(shieldRim.cgColor)
        ctx.fill(CGRect(x: -9, y: -20 + breath, width: 3, height: 3))

        // Head (side profile facing RIGHT)
        ctx.setFillColor(darkOutline.cgColor)
        ctx.fill(CGRect(x: -9, y: -40 + breath, width: 18, height: 17))
        // Face
        ctx.setFillColor(skin.cgColor)
        ctx.fill(CGRect(x: -3, y: -33 + breath, width: 11, height: 9))
        // Determined dark eye + brow
        ctx.setFillColor(darkOutline.cgColor)
        ctx.fill(CGRect(x: 4, y: -31 + breath, width: 2.5, height: 3.5))
        ctx.fill(CGRect(x: 2, y: -32 + breath, width: 5, height: 1.2))
        // Solid Hair (top & back spikes, zero patchy spots)
        ctx.setFillColor(UIColor.fromHex(hair.hex).cgColor)
        ctx.fill(CGRect(x: -8, y: -39 + breath, width: 16, height: 6))
        ctx.fill(CGRect(x: -8, y: -34 + breath, width: 6, height: 10))
        ctx.fill(CGRect(x: -10, y: -37 + breath, width: 3, height: 4)) // clean side spike
        // Solid Headband (8 color choices!)
        ctx.setFillColor(UIColor.fromHex(band.hex).cgColor)
        ctx.fill(CGRect(x: -8, y: -35 + breath, width: 16, height: 3.2))
        // Small metal forehead plate
        ctx.setFillColor(UIColor(red: 0.80, green: 0.86, blue: 0.92, alpha: 1.0).cgColor)
        ctx.fill(CGRect(x: 2, y: -35 + breath, width: 5, height: 3.0))

        ctx.restoreGState()

        // Draw connected rotating weapon strictly around shoulder/hand pivot
        drawRotatingWeapon(ctx: ctx, fighter: fighter, loader: nil)
    }

    static func drawRotatingWeapon(ctx: CGContext, fighter: Fighter, loader: ArmyAssetLoader?) {
        let rad = CGFloat(fighter.aimAngleDeg * .pi / 180.0)
        let recoilShift = CGFloat(fighter.recoil * 4.0)
        let pivotX = CGFloat(fighter.x)
        let pivotY = CGFloat(fighter.y - 22.0)

        let darkOutline = UIColor(red: 0.08, green: 0.09, blue: 0.12, alpha: 1.0)
        let steel = UIColor(red: 0.34, green: 0.39, blue: 0.46, alpha: 1.0)
        let steelLight = UIColor(red: 0.62, green: 0.68, blue: 0.76, alpha: 1.0)
        let skin = UIColor(red: 0.94, green: 0.78, blue: 0.64, alpha: 1.0)
        let accent = UIColor.fromHex(fighter.weapon.accentHex)

        ctx.saveGState()
        ctx.translateBy(x: pivotX, y: pivotY)
        if fighter.facing < 0 {
            ctx.scaleBy(x: -1, y: 1)
        }
        // In UIKit Y-down coords, rotating by -rad moves +X axis UP-RIGHT (positive elevation angle)
        ctx.rotate(by: -rad)

        // Attempt real gun part sprite if explicitly selected & available
        var usedRealGun = false
        if let loader = loader, fighter.useOriginalParts, fighter.realGunPartIdx >= 0, fighter.realGunPartIdx < loader.parts.count {
            let gPart = loader.parts[fighter.realGunPartIdx]
            if let fr = gPart.frames.first, let cg = loader.spriteImage(id: fr.id) {
                let lw = max(14, CGFloat(cg.width) / 4.0)
                let lh = max(8, CGFloat(cg.height) / 4.0)
                ctx.saveGState()
                ctx.translateBy(x: -6 - recoilShift, y: lh * 0.5)
                ctx.scaleBy(x: 1, y: -1)
                ctx.draw(cg, in: CGRect(x: 0, y: 0, width: lw, height: lh))
                ctx.restoreGState()
                usedRealGun = true
            }
        }

        if !usedRealGun {
            switch fighter.weapon {
            case .bazooka:
                // Classic chunky shoulder launcher
                ctx.setFillColor(darkOutline.cgColor)
                ctx.fill(CGRect(x: -11 - recoilShift, y: -4.5, width: 32, height: 9))
                ctx.setFillColor(UIColor(red: 0.25, green: 0.34, blue: 0.27, alpha: 1.0).cgColor)
                ctx.fill(CGRect(x: -10 - recoilShift, y: -3.5, width: 30, height: 7))
                // Rear bell
                ctx.setFillColor(steel.cgColor)
                ctx.fill(CGRect(x: -12 - recoilShift, y: -5.5, width: 5, height: 11))
                // Amber warhead tip poking right (+X muzzle)
                ctx.setFillColor(accent.cgColor)
                ctx.fill(CGRect(x: 19 - recoilShift, y: -3.0, width: 6, height: 6))
                // Barrel highlight stripe
                ctx.setFillColor(steelLight.cgColor)
                ctx.fill(CGRect(x: -4 - recoilShift, y: -3.0, width: 20, height: 1.6))

            case .rocket:
                // Twin-rail crimson rocket launcher
                ctx.setFillColor(darkOutline.cgColor)
                ctx.fill(CGRect(x: -9 - recoilShift, y: -5.5, width: 29, height: 11))
                ctx.setFillColor(steel.cgColor)
                ctx.fill(CGRect(x: -8 - recoilShift, y: -4.5, width: 26, height: 9))
                // Twin rocket warheads
                ctx.setFillColor(accent.cgColor)
                ctx.fill(CGRect(x: 16 - recoilShift, y: -4.0, width: 7, height: 3.2))
                ctx.fill(CGRect(x: 16 - recoilShift, y: 0.8, width: 7, height: 3.2))
                ctx.setFillColor(UIColor.white.cgColor)
                ctx.fill(CGRect(x: -2 - recoilShift, y: -1.0, width: 14, height: 2.0))

            case .tazan:
                // Heavy tactical sling-cannon / axe thrower
                ctx.setFillColor(darkOutline.cgColor)
                ctx.fill(CGRect(x: -6 - recoilShift, y: -4.0, width: 24, height: 8))
                ctx.setFillColor(UIColor(red: 0.42, green: 0.29, blue: 0.19, alpha: 1.0).cgColor)
                ctx.fill(CGRect(x: -5 - recoilShift, y: -3.0, width: 21, height: 6))
                // Green blade head at muzzle
                ctx.setFillColor(accent.cgColor)
                ctx.fill(CGRect(x: 15 - recoilShift, y: -6.5, width: 7, height: 13))
                ctx.setFillColor(steelLight.cgColor)
                ctx.fill(CGRect(x: 20 - recoilShift, y: -5.5, width: 3, height: 11))

            case .lazer:
                // Sleek cyan beam emitter
                ctx.setFillColor(darkOutline.cgColor)
                ctx.fill(CGRect(x: -8 - recoilShift, y: -4.0, width: 31, height: 8))
                ctx.setFillColor(UIColor(red: 0.18, green: 0.23, blue: 0.30, alpha: 1.0).cgColor)
                ctx.fill(CGRect(x: -7 - recoilShift, y: -3.0, width: 28, height: 6))
                // Glowing cyan coils
                ctx.setFillColor(accent.cgColor)
                ctx.fill(CGRect(x: 4 - recoilShift, y: -2.2, width: 3.5, height: 4.4))
                ctx.fill(CGRect(x: 10 - recoilShift, y: -2.2, width: 3.5, height: 4.4))
                ctx.fill(CGRect(x: 19 - recoilShift, y: -2.5, width: 6, height: 5.0))

            case .chicky:
                // Flared brass egg mortar
                ctx.setFillColor(darkOutline.cgColor)
                ctx.fill(CGRect(x: -8 - recoilShift, y: -5.0, width: 27, height: 10))
                ctx.setFillColor(UIColor(red: 0.68, green: 0.50, blue: 0.18, alpha: 1.0).cgColor)
                ctx.fill(CGRect(x: -7 - recoilShift, y: -4.0, width: 22, height: 8))
                // Wide golden bell muzzle
                ctx.setFillColor(accent.cgColor)
                ctx.fill(CGRect(x: 14 - recoilShift, y: -6.0, width: 6, height: 12))
                ctx.setFillColor(UIColor.white.cgColor)
                ctx.fill(CGRect(x: 18 - recoilShift, y: -3.0, width: 4, height: 6))
            }
        }

        // Front & rear gripping hands firmly attached to weapon stock!
        ctx.setFillColor(darkOutline.cgColor)
        ctx.fill(CGRect(x: -1 - recoilShift, y: 1.0, width: 5.5, height: 5.5))
        ctx.fill(CGRect(x: 7 - recoilShift, y: 1.0, width: 5.5, height: 5.5))
        ctx.setFillColor(skin.cgColor)
        ctx.fill(CGRect(x: 0 - recoilShift, y: 2.0, width: 3.5, height: 3.5))
        ctx.fill(CGRect(x: 8 - recoilShift, y: 2.0, width: 3.5, height: 3.5))

        ctx.restoreGState()
    }
}
