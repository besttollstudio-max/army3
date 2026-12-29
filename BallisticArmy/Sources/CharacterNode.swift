import SpriteKit
import UIKit

final class CharacterNode: SKNode {
    let isEnemy: Bool
    private let rigNode = SKNode()
    private let backpackNode = SKShapeNode()
    private let torsoNode = SKShapeNode()
    private let headGroup = SKNode()
    private let hairNode = SKShapeNode()
    private let leftLeg = SKShapeNode()
    private let rightLeg = SKShapeNode()
    private let aimPivot = SKNode()
    private let weaponNode = SKNode()
    private let backWeaponNode = SKNode()
    private let hpBarFill = SKShapeNode()

    private var runPhase: CGFloat = 0
    private var isMoving: Bool = false
    private(set) var facingRight: Bool = true
    private(set) var aimAngleDeg: CGFloat = 35.0

    init(isEnemy: Bool, hairColor: UIColor) {
        self.isEnemy = isEnemy
        super.init()
        addChild(rigNode)
        buildModularParts(hairColor: hairColor)
        buildHPBar()
        if isEnemy {
            setFacing(right: false)
        }
        startIdleBreathing()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func buildModularParts(hairColor: UIColor) {
        let outline = UIColor.black
        let vestColor = isEnemy
            ? UIColor(red: 0.34, green: 0.42, blue: 0.28, alpha: 1.0)
            : UIColor(red: 0.72, green: 0.56, blue: 0.28, alpha: 1.0)
        let sleeveColor = isEnemy
            ? UIColor(red: 0.28, green: 0.35, blue: 0.24, alpha: 1.0)
            : UIColor(red: 0.76, green: 0.26, blue: 0.22, alpha: 1.0)
        let pantsColor = isEnemy
            ? UIColor(red: 0.26, green: 0.32, blue: 0.22, alpha: 1.0)
            : UIColor(red: 0.58, green: 0.44, blue: 0.24, alpha: 1.0)

        // 1. Backpack (Layer 1)
        let packPath = CGPath(roundedRect: CGRect(x: -17, y: 12, width: 12, height: 17), cornerWidth: 3, cornerHeight: 3, transform: nil)
        backpackNode.path = packPath
        backpackNode.fillColor = UIColor(red: 0.42, green: 0.48, blue: 0.26, alpha: 1.0)
        backpackNode.strokeColor = outline
        backpackNode.lineWidth = 2.0
        backpackNode.zPosition = 1
        rigNode.addChild(backpackNode)

        // Holstered weapon on back (visible while running)
        let backGun = buildGunShape()
        backGun.zRotation = .pi * 0.62
        backGun.position = CGPoint(x: -10, y: 22)
        backWeaponNode.addChild(backGun)
        backWeaponNode.zPosition = 1.5
        backWeaponNode.isHidden = true
        rigNode.addChild(backWeaponNode)

        // 2. Legs (Layer 2)
        let legPath = CGPath(roundedRect: CGRect(x: -4, y: -11, width: 8, height: 12), cornerWidth: 3, cornerHeight: 3, transform: nil)
        leftLeg.path = legPath
        leftLeg.fillColor = pantsColor
        leftLeg.strokeColor = outline
        leftLeg.lineWidth = 2.0
        leftLeg.position = CGPoint(x: -4, y: 12)
        leftLeg.zPosition = 2
        rigNode.addChild(leftLeg)

        rightLeg.path = legPath
        rightLeg.fillColor = pantsColor
        rightLeg.strokeColor = outline
        rightLeg.lineWidth = 2.0
        rightLeg.position = CGPoint(x: 4, y: 12)
        rightLeg.zPosition = 2.5
        rigNode.addChild(rightLeg)

        // 3. Torso / Vest (Layer 3)
        let torsoPath = CGPath(roundedRect: CGRect(x: -9, y: 10, width: 18, height: 18), cornerWidth: 4, cornerHeight: 4, transform: nil)
        torsoNode.path = torsoPath
        torsoNode.fillColor = vestColor
        torsoNode.strokeColor = outline
        torsoNode.lineWidth = 2.2
        torsoNode.zPosition = 3
        rigNode.addChild(torsoNode)

        // 4. Head + Face + Hair (Layer 4)
        headGroup.position = CGPoint(x: 1, y: 36)
        headGroup.zPosition = 4
        rigNode.addChild(headGroup)

        let head = SKShapeNode(circleOfRadius: 11.5)
        head.fillColor = UIColor(red: 0.98, green: 0.84, blue: 0.68, alpha: 1.0)
        head.strokeColor = outline
        head.lineWidth = 2.2
        headGroup.addChild(head)

        // Big expressive Army 3 eye
        let eyeWhite = SKShapeNode(ellipseOf: CGSize(width: 6.5, height: 7.5))
        eyeWhite.fillColor = .white
        eyeWhite.strokeColor = outline
        eyeWhite.lineWidth = 1.4
        eyeWhite.position = CGPoint(x: 5.5, y: -1)
        headGroup.addChild(eyeWhite)

        let pupil = SKShapeNode(circleOfRadius: 2.6)
        pupil.fillColor = .black
        pupil.strokeColor = .clear
        pupil.position = CGPoint(x: 6.3, y: -1)
        headGroup.addChild(pupil)

        let glint = SKShapeNode(circleOfRadius: 1.0)
        glint.fillColor = .white
        glint.strokeColor = .clear
        glint.position = CGPoint(x: 7.0, y: 0.6)
        headGroup.addChild(glint)

        // Headband
        let band = SKShapeNode(rectOf: CGSize(width: 23, height: 4.5), cornerRadius: 1.5)
        band.fillColor = isEnemy ? UIColor(red: 0.25, green: 0.30, blue: 0.20, alpha: 1.0) : .white
        band.strokeColor = outline
        band.lineWidth = 1.6
        band.position = CGPoint(x: 0, y: 4.5)
        headGroup.addChild(band)

        // Spiky Hair / Helmet
        let hp = CGMutablePath()
        if isEnemy {
            hp.addArc(center: CGPoint(x: 0, y: 2), radius: 13.5, startAngle: 0, endAngle: .pi, clockwise: false)
            hp.closeSubpath()
        } else {
            hp.move(to: CGPoint(x: -14, y: 3))
            hp.addLine(to: CGPoint(x: -17, y: 12))
            hp.addLine(to: CGPoint(x: -9, y: 11))
            hp.addLine(to: CGPoint(x: -10, y: 19))
            hp.addLine(to: CGPoint(x: -2, y: 14))
            hp.addLine(to: CGPoint(x: 4, y: 20))
            hp.addLine(to: CGPoint(x: 8, y: 13))
            hp.addLine(to: CGPoint(x: 15, y: 14))
            hp.addLine(to: CGPoint(x: 11, y: 5))
            hp.addLine(to: CGPoint(x: 13, y: 1))
            hp.addLine(to: CGPoint(x: 4, y: 6))
            hp.addLine(to: CGPoint(x: -6, y: 5))
            hp.closeSubpath()
        }
        hairNode.path = hp
        hairNode.fillColor = isEnemy ? UIColor(red: 0.30, green: 0.38, blue: 0.22, alpha: 1.0) : hairColor
        hairNode.strokeColor = outline
        hairNode.lineWidth = 2.0
        hairNode.zPosition = 2
        headGroup.addChild(hairNode)

        // 5. Aiming Arm + Weapon Pivot (Layer 5)
        aimPivot.position = CGPoint(x: 2, y: 20)
        aimPivot.zPosition = 5
        rigNode.addChild(aimPivot)

        let arm = SKShapeNode(rect: CGRect(x: -3, y: -3.5, width: 14, height: 7), cornerRadius: 3)
        arm.fillColor = sleeveColor
        arm.strokeColor = outline
        arm.lineWidth = 2.0
        aimPivot.addChild(arm)

        let gun = buildGunShape()
        gun.position = CGPoint(x: 6, y: 0)
        weaponNode.addChild(gun)
        aimPivot.addChild(weaponNode)

        updateAim(angleDeg: aimAngleDeg)
    }

    private func buildGunShape() -> SKNode {
        let g = SKNode()
        let body = SKShapeNode(rect: CGRect(x: -8, y: -3.5, width: 22, height: 7), cornerRadius: 1.5)
        body.fillColor = UIColor(red: 0.34, green: 0.37, blue: 0.42, alpha: 1.0)
        body.strokeColor = .black
        body.lineWidth = 2.0
        g.addChild(body)

        let barrel = SKShapeNode(rect: CGRect(x: 14, y: -2.0, width: 10, height: 4.0), cornerRadius: 1.0)
        barrel.fillColor = UIColor(red: 0.22, green: 0.24, blue: 0.28, alpha: 1.0)
        barrel.strokeColor = .black
        barrel.lineWidth = 1.6
        g.addChild(barrel)

        let stock = SKShapeNode(rect: CGRect(x: -14, y: -4.0, width: 7, height: 6.0), cornerRadius: 1.0)
        stock.fillColor = UIColor(red: 0.46, green: 0.32, blue: 0.18, alpha: 1.0)
        stock.strokeColor = .black
        stock.lineWidth = 1.6
        g.addChild(stock)
        return g
    }

    private func buildHPBar() {
        let bg = SKShapeNode(rectOf: CGSize(width: 44, height: 6), cornerRadius: 2)
        bg.fillColor = UIColor.black.withAlphaComponent(0.75)
        bg.strokeColor = UIColor.white.withAlphaComponent(0.3)
        bg.lineWidth = 1
        bg.position = CGPoint(x: 0, y: 60)
        bg.zPosition = 10
        addChild(bg)

        hpBarFill.path = CGPath(roundedRect: CGRect(x: -21, y: -2, width: 42, height: 4), cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
        hpBarFill.fillColor = isEnemy ? UIColor(red: 0.97, green: 0.32, blue: 0.37, alpha: 1.0) : UIColor(red: 0.25, green: 0.91, blue: 0.58, alpha: 1.0)
        hpBarFill.strokeColor = .clear
        hpBarFill.position = CGPoint(x: 0, y: 60)
        hpBarFill.zPosition = 11
        addChild(hpBarFill)
    }

    func updateHP(current: Int, maxHP: Int) {
        let ratio = max(0, min(1, CGFloat(current) / CGFloat(max(1, maxHP))))
        let width = 42.0 * ratio
        hpBarFill.path = CGPath(roundedRect: CGRect(x: -21, y: -2, width: width, height: 4), cornerWidth: 1.5, cornerHeight: 1.5, transform: nil)
    }

    func setHairColor(_ color: UIColor) {
        if !isEnemy {
            hairNode.fillColor = color
        }
    }

    func setFacing(right: Bool) {
        facingRight = right
        rigNode.xScale = right ? 1.0 : -1.0
    }

    func updateAim(angleDeg: CGFloat) {
        aimAngleDeg = max(-25, min(88, angleDeg))
        aimPivot.zRotation = aimAngleDeg * .pi / 180.0
    }

    func setMoving(_ moving: Bool, dt: CGFloat) {
        isMoving = moving
        aimPivot.isHidden = moving
        backWeaponNode.isHidden = !moving

        if moving {
            runPhase += dt * 16.0
            leftLeg.zRotation = sin(runPhase) * 0.48
            rightLeg.zRotation = -sin(runPhase) * 0.48
            rigNode.position.y = abs(cos(runPhase)) * 2.2
        } else {
            leftLeg.zRotation = 0
            rightLeg.zRotation = 0
            rigNode.position.y = 0
        }
    }

    func muzzleWorldPosition(in scene: SKScene) -> CGPoint {
        let localTip = CGPoint(x: 24, y: 0)
        return aimPivot.convert(localTip, to: scene)
    }

    private func startIdleBreathing() {
        let up = SKAction.moveBy(x: 0, y: 1.4, duration: 0.45)
        up.timingMode = .easeInEaseOut
        let down = up.reversed()
        headGroup.run(SKAction.repeatForever(SKAction.sequence([up, down])))
    }
}
