import SwiftUI
import UIKit

enum ArmyCharacterViewportMode {
    /// Khung gọn căn giữa nhân vật cho ô chọn nhân vật.
    case previewCentered
    /// Khung đầy đủ cho cả 17 tư thế (kể cả lúc ngắm +90° và chạy bộ).
    case fullStage

    var rect: CGRect {
        switch self {
        case .previewCentered:
            return CGRect(x: 24.0, y: 44.0, width: 150.0, height: 150.0)
        case .fullStage:
            return CGRect(x: 0.0, y: -6.0, width: 214.0, height: 206.0)
        }
    }
}

enum ArmyCharacterRig {
    static let atlasScale: CGFloat = 2.5
    static let idle1Duration: Double = 0.11
    static let idle2Duration: Double = 0.20

    static func idlePose(at time: Double) -> ArmyCharacterPose {
        let cycle = idle1Duration + idle2Duration
        let phase = time.truncatingRemainder(dividingBy: cycle)
        let normalized = phase < 0.0 ? phase + cycle : phase
        return normalized < idle1Duration ? .idle1 : .idle2
    }
}

/// Cache cắt mảnh độc lập theo từng imageset món đồ -> đổi tóc hay đổi súng không tải lại các slot khác.
final class ArmySpriteSheetCache {
    static let shared = ArmySpriteSheetCache()

    private var sheetCGImages: [String: CGImage] = [:]
    private var sliceCache: [ArmySpriteSlice: UIImage] = [:]

    private init() {}

    func image(for slice: ArmySpriteSlice) -> UIImage? {
        if let cached = sliceCache[slice] {
            return cached
        }
        let cgSheet: CGImage
        if let existing = sheetCGImages[slice.assetName] {
            cgSheet = existing
        } else {
            guard let ui = UIImage(named: slice.assetName),
                  let cg = ui.cgImage else {
                return nil
            }
            sheetCGImages[slice.assetName] = cg
            cgSheet = cg
        }
        guard let cropped = cgSheet.cropping(to: slice.atlasRect) else {
            return nil
        }
        let result = UIImage(cgImage: cropped, scale: 1.0, orientation: .up)
        sliceCache[slice] = result
        return result
    }
}

struct ArmyCharacterSpriteView: View {
    var loadout: ArmyCharacterLoadout = .defaultGreenSoldier
    var fixedPose: ArmyCharacterPose? = nil
    var viewportMode: ArmyCharacterViewportMode = .previewCentered
    var facingRight: Bool = true
    var showShadow: Bool = true

    var body: some View {
        if let pose = fixedPose {
            renderCanvas(for: pose)
        } else {
            TimelineView(.animation) { timeline in
                let pose = ArmyCharacterRig.idlePose(at: timeline.date.timeIntervalSinceReferenceDate)
                renderCanvas(for: pose)
            }
        }
    }

    private func drawSlice(
        _ slice: ArmySpriteSlice,
        at joint: CGPoint,
        in layer: inout GraphicsContext,
        vp: CGRect,
        fitScale: CGFloat,
        originX: CGFloat,
        originY: CGFloat
    ) {
        guard let uiImg = ArmySpriteSheetCache.shared.image(for: slice) else { return }
        let ns = slice.nativeSize
        let natX = joint.x - slice.pivot.x
        let natY = joint.y - slice.pivot.y
        let dest = CGRect(
            x: originX + (natX - vp.minX) * fitScale,
            y: originY + (natY - vp.minY) * fitScale,
            width: ns.width * fitScale,
            height: ns.height * fitScale
        )
        let resolved = layer.resolve(Image(uiImage: uiImg))
        layer.draw(resolved, in: dest)
    }

    private func renderCanvas(for pose: ArmyCharacterPose) -> some View {
        let sk = pose.skeleton
        let hairSlice = ArmyHairCatalog.slice(for: loadout.hair, angle: sk.headAngle)
        let armSlice = ArmyBodyCatalog.armSlice(for: loadout.body, pose: sk.armPose)
        let torsoSlice = ArmyBodyCatalog.torsoSlice(for: loadout.body)
        let legSlice = ArmyLegsCatalog.slice(for: loadout.legs, pose: sk.legPose)
        let baloSlice = loadout.backpack.map { ArmyBackpackCatalog.slice(for: $0) }
        let weaponSlice = ArmyWeaponCatalog.slice(for: loadout.weapon, angle: sk.weaponAngle)

        return Canvas { context, size in
            let vp = viewportMode.rect
            let fitScale = min(size.width / vp.width, size.height / vp.height)
            let drawW = vp.width * fitScale
            let drawH = vp.height * fitScale
            let originX = (size.width - drawW) * 0.5
            let originY = (size.height - drawH) * 0.5

            context.drawLayer { layer in
                if !facingRight {
                    layer.translateBy(x: size.width, y: 0.0)
                    layer.scaleBy(x: -1.0, y: 1.0)
                }

                if showShadow {
                    let shCX = originX + (84.0 - vp.minX) * fitScale
                    let shCY = originY + (187.5 - vp.minY) * fitScale
                    let shW = 92.0 * fitScale
                    let shH = 18.0 * fitScale
                    let shRect = CGRect(x: shCX - shW * 0.5, y: shCY - shH * 0.5, width: shW, height: shH)
                    layer.fill(Path(ellipseIn: shRect), with: .color(Color.black.opacity(0.32)))
                }

                switch sk.zOrder {
                case .gunBehindBalo:
                    drawSlice(weaponSlice, at: sk.weaponJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    if let balo = baloSlice {
                        drawSlice(balo, at: sk.backJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    }
                    drawSlice(legSlice, at: sk.groundJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    if let tJoint = sk.torsoJoint {
                        drawSlice(torsoSlice, at: tJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    }
                    drawSlice(armSlice, at: sk.shoulderJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    drawSlice(hairSlice, at: sk.neckJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)

                case .aimGunBehindHead:
                    if let balo = baloSlice {
                        drawSlice(balo, at: sk.backJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    }
                    drawSlice(legSlice, at: sk.groundJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    if let tJoint = sk.torsoJoint {
                        drawSlice(torsoSlice, at: tJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    }
                    drawSlice(weaponSlice, at: sk.weaponJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    drawSlice(hairSlice, at: sk.neckJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    drawSlice(armSlice, at: sk.shoulderJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)

                case .holsterArmFront:
                    drawSlice(weaponSlice, at: sk.weaponJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    if let balo = baloSlice {
                        drawSlice(balo, at: sk.backJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    }
                    drawSlice(legSlice, at: sk.groundJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    if let tJoint = sk.torsoJoint {
                        drawSlice(torsoSlice, at: tJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    }
                    drawSlice(hairSlice, at: sk.neckJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                    drawSlice(armSlice, at: sk.shoulderJoint, in: &layer, vp: vp, fitScale: fitScale, originX: originX, originY: originY)
                }
            }
        }
        .allowsHitTesting(false)
    }
}
