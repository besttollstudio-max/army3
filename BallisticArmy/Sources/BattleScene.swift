import SpriteKit
import UIKit

final class BattleScene: SKScene {
    weak var hud: GameHUDState?

    private var terrain: TerrainNode!
    private var player: CharacterNode!
    private var enemy: CharacterNode!
    private var aimDots: [SKShapeNode] = []

    private var moveDirection: CGFloat = 0 // -1 left, 1 right, 0 idle
    private var lastUpdateTime: TimeInterval = 0
    private var turnElapsed: TimeInterval = 0
    private var projectileActive: Bool = false

    private struct Projectile {
        let node: SKShapeNode
        var velocity: CGVector
        let isTeleport: Bool
        let damageMultiplier: CGFloat
        let owner: TurnOwner
    }
    private var activeProjectiles: [Projectile] = []

    override func didMove(to view: SKView) {
        backgroundColor = UIColor(red: 0.16, green: 0.24, blue: 0.34, alpha: 1.0)
        scaleMode = .aspectFill
        setupSky()
        setupWorld()
    }

    private func setupSky() {
        let topBar = SKShapeNode(rectOf: CGSize(width: size.width, height: size.height * 0.5))
        topBar.fillColor = UIColor(red: 0.10, green: 0.16, blue: 0.24, alpha: 1.0)
        topBar.strokeColor = .clear
        topBar.position = CGPoint(x: size.width * 0.5, y: size.height * 0.75)
        topBar.zPosition = 0
        addChild(topBar)
    }

    private func setupWorld() {
        removeAllChildren()
        setupSky()

        terrain = TerrainNode(width: Int(size.width), height: Int(size.height))
        addChild(terrain)

        let pX = size.width * 0.18
        player = CharacterNode(isEnemy: false, hairColor: hud?.selectedHair.uiColor ?? HairColorOption.blue.uiColor)
        player.position = CGPoint(x: pX, y: terrain.surfaceY(at: pX))
        player.zPosition = 5
        addChild(player)

        let eX = size.width * 0.82
        enemy = CharacterNode(isEnemy: true, hairColor: .darkGray)
        enemy.position = CGPoint(x: eX, y: terrain.surfaceY(at: eX))
        enemy.zPosition = 5
        addChild(enemy)

        aimDots = (0..<10).map { _ in
            let dot = SKShapeNode(circleOfRadius: 2.5)
            dot.fillColor = UIColor(red: 0.98, green: 0.86, blue: 0.42, alpha: 0.85)
            dot.strokeColor = .clear
            dot.zPosition = 6
            addChild(dot)
            return dot
        }

        randomizeWind()
        updateAimPreview()
    }

    func resetMatch() {
        activeProjectiles.forEach { $0.node.removeFromParent() }
        activeProjectiles.removeAll()
        projectileActive = false
        turnElapsed = 0

        DispatchQueue.main.async {
            self.hud?.playerHP = 1000
            self.hud?.enemyHP = 1000
            self.hud?.stamina = 1.0
            self.hud?.power = 0.0
            self.hud?.isCharging = false
            self.hud?.currentTurn = .player
            self.hud?.turnSeconds = 25
            self.hud?.activeSkill = .none
            self.hud?.gameOverMessage = nil
            self.hud?.statusBanner = "LƯỢT CỦA BẠN"
        }
        setupWorld()
    }

    func setMoveDirection(_ dir: CGFloat) {
        moveDirection = dir
        if dir > 0 { player?.setFacing(right: true) }
        if dir < 0 { player?.setFacing(right: false) }
    }

    func adjustAngle(delta: CGFloat) {
        guard let hud = hud, hud.currentTurn == .player, !projectileActive else { return }
        let next = max(-20, min(88, hud.aimAngle + delta))
        hud.aimAngle = next
        player.updateAim(angleDeg: next)
        updateAimPreview()
    }

    func updateHairColor(_ option: HairColorOption) {
        player?.setHairColor(option.uiColor)
    }

    func beginCharge() {
        guard let hud = hud, hud.currentTurn == .player, !projectileActive, hud.gameOverMessage == nil else { return }
        hud.isCharging = true
        hud.power = 0.05
    }

    func releaseFire() {
        guard let hud = hud, hud.isCharging, hud.currentTurn == .player else { return }
        hud.isCharging = false
        let pwr = max(0.15, hud.power)
        fireShot(from: .player, angleDeg: hud.aimAngle, power: pwr, skill: hud.activeSkill)
        hud.activeSkill = .none
        hud.power = 0
    }

    private func fireShot(from owner: TurnOwner, angleDeg: CGFloat, power: CGFloat, skill: ActiveSkill) {
        projectileActive = true
        let shooter = owner == .player ? player! : enemy!
        let start = shooter.muzzleWorldPosition(in: self)
        let dirSign: CGFloat = shooter.facingRight ? 1.0 : -1.0
        let rad = angleDeg * .pi / 180.0
        let speed = 260.0 + power * 520.0
        let vx = cos(rad) * speed * dirSign
        let vy = sin(rad) * speed

        let shots = (skill == .doubleShot) ? 2 : 1
        let dmgMult: CGFloat = (skill == .powerBoost) ? 1.5 : 1.0
        let isPlane = (skill == .teleportPlane)

        for i in 0..<shots {
            let delay = Double(i) * 0.22
            run(SKAction.wait(forDuration: delay)) { [weak self] in
                guard let self = self else { return }
                let bullet = SKShapeNode(circleOfRadius: isPlane ? 6.0 : 4.5)
                bullet.fillColor = isPlane
                    ? UIColor(red: 0.34, green: 0.84, blue: 0.97, alpha: 1.0)
                    : UIColor(red: 0.98, green: 0.78, blue: 0.25, alpha: 1.0)
                bullet.strokeColor = .black
                bullet.lineWidth = 1.6
                bullet.position = start
                bullet.zPosition = 8
                self.addChild(bullet)

                let proj = Projectile(
                    node: bullet,
                    velocity: CGVector(dx: vx, dy: vy),
                    isTeleport: isPlane,
                    damageMultiplier: dmgMult,
                    owner: owner
                )
                self.activeProjectiles.append(proj)
            }
        }
    }

    private func randomizeWind() {
        let w = CGFloat(Int.random(in: -5...5))
        DispatchQueue.main.async {
            self.hud?.wind = w
        }
    }

    private func updateAimPreview() {
        guard let hud = hud, let player = player else { return }
        let hide = hud.currentTurn != .player || projectileActive
        let start = player.muzzleWorldPosition(in: self)
        let dirSign: CGFloat = player.facingRight ? 1.0 : -1.0
        let rad = hud.aimAngle * .pi / 180.0
        let previewSpeed: CGFloat = 460.0
        let vx = cos(rad) * previewSpeed * dirSign
        let vy = sin(rad) * previewSpeed

        for (i, dot) in aimDots.enumerated() {
            dot.isHidden = hide
            let t = CGFloat(i + 1) * 0.06
            let px = start.x + vx * t + 0.5 * (hud.wind * 26.0) * t * t
            let py = start.y + vy * t - 0.5 * 420.0 * t * t
            dot.position = CGPoint(x: px, y: py)
        }
    }

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 { lastUpdateTime = currentTime }
        let dt = min(0.05, CGFloat(currentTime - lastUpdateTime))
        lastUpdateTime = currentTime

        guard let hud = hud, hud.gameOverMessage == nil else { return }

        // 1. Charging power bar
        if hud.isCharging {
            hud.power = min(1.0, hud.power + dt * 0.78)
        }

        // 2. Player movement
        if hud.currentTurn == .player && !projectileActive && moveDirection != 0 && hud.stamina > 0 {
            let nextX = max(24, min(size.width - 24, player.position.x + moveDirection * 95.0 * dt))
            let groundY = terrain.surfaceY(at: nextX)
            if abs(groundY - player.position.y) < 28 {
                player.position = CGPoint(x: nextX, y: groundY)
                player.setMoving(true, dt: dt)
                hud.stamina = max(0, hud.stamina - dt * 0.35)
                updateAimPreview()
            }
        } else {
            player.setMoving(false, dt: dt)
        }

        // Keep characters grounded if terrain beneath was carved
        snapToGround(player)
        snapToGround(enemy)

        // 3. Update active projectiles
        if !activeProjectiles.isEmpty {
            let gravity: CGFloat = 420.0
            let windAccel: CGFloat = hud.wind * 26.0
            var remaining: [Projectile] = []

            for var p in activeProjectiles {
                p.velocity.dx += windAccel * dt
                p.velocity.dy -= gravity * dt
                p.node.position.x += p.velocity.dx * dt
                p.node.position.y += p.velocity.dy * dt

                let pos = p.node.position
                let outOfBounds = pos.x < -30 || pos.x > size.width + 30 || pos.y < -30
                let hitTerrain = terrain.isSolid(x: pos.x, y: pos.y)
                let targetNode = (p.owner == .player) ? enemy! : player!
                let hitTarget = hypot(pos.x - targetNode.position.x, pos.y - (targetNode.position.y + 22)) < 26

                if outOfBounds {
                    p.node.removeFromParent()
                } else if hitTerrain || hitTarget {
                    handleImpact(p, at: pos)
                    p.node.removeFromParent()
                } else {
                    remaining.append(p)
                }
            }

            activeProjectiles = remaining
            if activeProjectiles.isEmpty && projectileActive {
                projectileActive = false
                endTurn()
            }
        }
    }

    private func snapToGround(_ unit: CharacterNode) {
        let gy = terrain.surfaceY(at: unit.position.x)
        if unit.position.y > gy + 1 {
            unit.position.y = max(gy, unit.position.y - 6.0)
        } else {
            unit.position.y = gy
        }
    }

    private func handleImpact(_ proj: Projectile, at pos: CGPoint) {
        if proj.isTeleport {
            let shooter = (proj.owner == .player) ? player! : enemy!
            let clampedX = max(24, min(size.width - 24, pos.x))
            shooter.position = CGPoint(x: clampedX, y: terrain.surfaceY(at: clampedX))
            spawnExplosion(at: shooter.position, color: UIColor(red: 0.34, green: 0.84, blue: 0.97, alpha: 0.8))
            return
        }

        let blastRadius: CGFloat = 34.0
        terrain.carveCrater(centerX: pos.x, centerY: pos.y, radius: blastRadius)
        spawnExplosion(at: pos, color: UIColor(red: 0.98, green: 0.56, blue: 0.22, alpha: 0.9))

        // Check splash damage to both units
        applySplashDamage(to: player, isEnemyUnit: false, impact: pos, radius: blastRadius + 24, mult: proj.damageMultiplier)
        applySplashDamage(to: enemy, isEnemyUnit: true, impact: pos, radius: blastRadius + 24, mult: proj.damageMultiplier)
    }

    private func applySplashDamage(to unit: CharacterNode, isEnemyUnit: Bool, impact: CGPoint, radius: CGFloat, mult: CGFloat) {
        guard let hud = hud else { return }
        let dist = hypot(unit.position.x - impact.x, (unit.position.y + 20) - impact.y)
        if dist < radius {
            let falloff = max(0.35, 1.0 - (dist / radius))
            let dmg = Int(220.0 * falloff * mult)
            if isEnemyUnit {
                hud.enemyHP = max(0, hud.enemyHP - dmg)
                enemy.updateHP(current: hud.enemyHP, maxHP: hud.maxHP)
                if hud.enemyHP == 0 {
                    hud.gameOverMessage = "CHIẾN THẮNG!"
                }
            } else {
                hud.playerHP = max(0, hud.playerHP - dmg)
                player.updateHP(current: hud.playerHP, maxHP: hud.maxHP)
                if hud.playerHP == 0 {
                    hud.gameOverMessage = "THẤT BẠI!"
                }
            }
        }
    }

    private func spawnExplosion(at pos: CGPoint, color: UIColor) {
        let ring = SKShapeNode(circleOfRadius: 10)
        ring.fillColor = color
        ring.strokeColor = .white
        ring.lineWidth = 2
        ring.position = pos
        ring.zPosition = 9
        addChild(ring)

        let expand = SKAction.group([
            SKAction.scale(to: 3.4, duration: 0.24),
            SKAction.fadeOut(withDuration: 0.24)
        ])
        ring.run(SKAction.sequence([expand, SKAction.removeFromParent()]))
    }

    private func endTurn() {
        guard let hud = hud, hud.gameOverMessage == nil else { return }
        randomizeWind()

        if hud.currentTurn == .player {
            hud.currentTurn = .enemy
            hud.statusBanner = "LƯỢT ĐỊCH..."
            updateAimPreview()
            run(SKAction.wait(forDuration: 1.0)) { [weak self] in
                self?.performEnemyTurn()
            }
        } else {
            hud.currentTurn = .player
            hud.stamina = 1.0
            hud.statusBanner = "LƯỢT CỦA BẠN"
            updateAimPreview()
        }
    }

    private func performEnemyTurn() {
        guard let hud = hud, hud.gameOverMessage == nil else { return }
        let angle = CGFloat.random(in: 38...58)
        enemy.updateAim(angleDeg: angle)
        let power = CGFloat.random(in: 0.48...0.74)
        fireShot(from: .enemy, angleDeg: angle, power: power, skill: .none)
    }
}
