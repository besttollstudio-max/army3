import SwiftUI
import UIKit
import CoreGraphics

@MainActor
final class DisplayLinkProxy: NSObject {
    weak var target: BattleCanvasUIView?
    init(target: BattleCanvasUIView) { self.target = target }
    @objc func tick(_ link: CADisplayLink) {
        target?.onTick(link)
    }
}

@MainActor
final class PreviewLinkProxy: NSObject {
    weak var target: CharacterPreviewUIView?
    init(target: CharacterPreviewUIView) { self.target = target }
    @objc func tick(_ link: CADisplayLink) {
        target?.onTick(link)
    }
}

final class BattleCanvasUIView: UIView {
    var engine: GameEngine?
    private var displayLink: CADisplayLink?
    private var lastTimestamp: CFTimeInterval = 0
    private var elapsed: Double = 0
    private var lastPanPoint: CGPoint = .zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.fromHex(0x0C0E12)
        isOpaque = true

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.minimumNumberOfTouches = 1
        addGestureRecognizer(pan)

        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        addGestureRecognizer(pinch)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            startLoop()
        } else {
            stopLoop()
        }
    }

    private func startLoop() {
        guard displayLink == nil else { return }
        lastTimestamp = 0
        let proxy = DisplayLinkProxy(target: self)
        let link = CADisplayLink(target: proxy, selector: #selector(DisplayLinkProxy.tick(_:)))
        link.preferredFramesPerSecond = 60
        link.add(to: .main, forMode: .common)
        displayLink = link
    }

    func stopLoop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    @objc private func handlePan(_ gr: UIPanGestureRecognizer) {
        guard let engine = engine else { return }
        let pt = gr.translation(in: self)
        if gr.state == .began {
            lastPanPoint = .zero
            engine.cameraFollowAuto = false
        }
        let dx = pt.x - lastPanPoint.x
        let dy = pt.y - lastPanPoint.y
        lastPanPoint = pt
        let z = max(0.6, engine.camZoom)
        engine.manualPanOffset = CGPoint(
            x: engine.manualPanOffset.x - dx / CGFloat(z),
            y: engine.manualPanOffset.y - dy / CGFloat(z)
        )
    }

    @objc private func handlePinch(_ gr: UIPinchGestureRecognizer) {
        guard let engine = engine else { return }
        if gr.state == .changed {
            engine.camZoom = max(0.65, min(1.85, engine.camZoom * Double(gr.scale)))
            gr.scale = 1.0
        }
    }

    func onTick(_ link: CADisplayLink) {
        if lastTimestamp == 0 {
            lastTimestamp = link.timestamp
            return
        }
        let dt = min(0.05, max(0.0, link.timestamp - lastTimestamp))
        lastTimestamp = link.timestamp
        elapsed += dt

        if let engine = engine {
            engine.step(dt: dt, viewportSize: bounds.size)
        }
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext(), let engine = engine else { return }
        let viewW = bounds.width
        let viewH = bounds.height

        // 1. Background sky gradient + parallax real bg layers
        drawSkyAndParallax(ctx: ctx, viewW: viewW, viewH: viewH, engine: engine)

        // 2. Apply world camera transform + screen shake
        let shakeX = engine.screenShake > 0.1 ? CGFloat.random(in: -CGFloat(engine.screenShake)...CGFloat(engine.screenShake)) : 0
        let shakeY = engine.screenShake > 0.1 ? CGFloat.random(in: -CGFloat(engine.screenShake)...CGFloat(engine.screenShake)) : 0
        let zoom = CGFloat(engine.camZoom)

        ctx.saveGState()
        ctx.translateBy(x: viewW * 0.5 + shakeX, y: viewH * 0.5 + shakeY)
        ctx.scaleBy(x: zoom, y: zoom)
        ctx.translateBy(x: -CGFloat(engine.camX), y: -CGFloat(engine.camY))
        ctx.interpolationQuality = .none

        // 3. Draw destructible terrain bitmap
        if let terrainCG = engine.terrain.makeCGImage() {
            ctx.saveGState()
            let th = CGFloat(engine.terrain.height)
            let tw = CGFloat(engine.terrain.width)
            ctx.translateBy(x: 0, y: th)
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(terrainCG, in: CGRect(x: 0, y: 0, width: tw, height: th))
            ctx.restoreGState()
        }

        // 4. Water/danger line along bottom edge
        let waterY = CGFloat(engine.terrain.height - 16)
        ctx.setFillColor(UIColor.fromHex(0x56D6F8, alpha: 0.25).cgColor)
        ctx.fill(CGRect(x: -200, y: waterY, width: CGFloat(engine.terrain.width + 400), height: 80))

        // 5. Short tactical aim sightline during player turn
        if !engine.matchEnded && engine.isPlayerTurn && !engine.isResolvingShot, let p = engine.player {
            drawAimGuide(ctx: ctx, fighter: p, charging: engine.isCharging, charge: engine.currentCharge, wind: engine.wind)
        }

        // 6. Fighters + overhead compact HP bars
        if let p = engine.player, p.isAlive {
            FighterRenderer.drawFighter(ctx: ctx, fighter: p, loader: engine.loader, time: elapsed, isActive: engine.isPlayerTurn && !engine.matchEnded)
            drawOverheadHP(ctx: ctx, fighter: p)
        }
        if let b = engine.bot, b.isAlive {
            FighterRenderer.drawFighter(ctx: ctx, fighter: b, loader: engine.loader, time: elapsed, isActive: !engine.isPlayerTurn && !engine.matchEnded)
            drawOverheadHP(ctx: ctx, fighter: b)
        }

        // 7. Laser beams
        for lb in engine.laserBeams {
            let alpha = CGFloat(max(0.0, lb.life / lb.maxLife))
            ctx.setStrokeColor(UIColor.fromHex(0x56D6F8, alpha: alpha * 0.45).cgColor)
            ctx.setLineWidth(12 * alpha)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: lb.x1, y: lb.y1))
            ctx.addLine(to: CGPoint(x: lb.x2, y: lb.y2))
            ctx.strokePath()

            ctx.setStrokeColor(UIColor.white.withAlphaComponent(alpha).cgColor)
            ctx.setLineWidth(3.5 * alpha)
            ctx.beginPath()
            ctx.move(to: CGPoint(x: lb.x1, y: lb.y1))
            ctx.addLine(to: CGPoint(x: lb.x2, y: lb.y2))
            ctx.strokePath()
        }

        // 8. Projectiles & smoke trails
        for proj in engine.projectiles {
            if proj.trail.count >= 2 {
                for i in 1..<proj.trail.count {
                    let frac = CGFloat(i) / CGFloat(proj.trail.count)
                    ctx.setFillColor(UIColor.fromHex(proj.isTeleport ? 0xF8C040 : proj.weapon.accentHex, alpha: frac * 0.55).cgColor)
                    let r = 1.6 + frac * 2.6
                    let pt = proj.trail[i]
                    ctx.fillEllipse(in: CGRect(x: pt.x - r, y: pt.y - r, width: r * 2, height: r * 2))
                }
            }
            let ang = atan2(proj.vy, proj.vx)
            ctx.saveGState()
            ctx.translateBy(x: CGFloat(proj.x), y: CGFloat(proj.y))
            ctx.rotate(by: CGFloat(ang))
            if let sprite = engine.loader.itemImage(name: proj.weapon.itemSpriteName), !proj.isTeleport {
                let sw = min(22, max(12, CGFloat(sprite.width) / 4.0))
                let sh = min(22, max(10, CGFloat(sprite.height) / 4.0))
                ctx.translateBy(x: -sw * 0.5, y: sh * 0.5)
                ctx.scaleBy(x: 1, y: -1)
                ctx.draw(sprite, in: CGRect(x: 0, y: 0, width: sw, height: sh))
            } else {
                let col: UInt32 = proj.isTeleport ? 0xF8C040 : (proj.isEggChild ? 0xFFF2A6 : proj.weapon.accentHex)
                ctx.setFillColor(UIColor.fromHex(col).cgColor)
                ctx.fillEllipse(in: CGRect(x: -6, y: -4.5, width: 12, height: 9))
                ctx.setFillColor(UIColor.white.cgColor)
                ctx.fillEllipse(in: CGRect(x: 1, y: -2, width: 4, height: 4))
            }
            ctx.restoreGState()
        }

        // 9. Particles
        for pt in engine.particles {
            let a = CGFloat(max(0.0, pt.life / pt.maxLife))
            ctx.setFillColor(UIColor.fromHex(pt.hex, alpha: a).cgColor)
            let s = CGFloat(pt.size) * (0.4 + 0.6 * a)
            ctx.fill(CGRect(x: CGFloat(pt.x) - s * 0.5, y: CGFloat(pt.y) - s * 0.5, width: s, height: s))
        }

        // 10. Floating damage / status numbers
        for ft in engine.floatingTexts {
            let a = CGFloat(max(0.0, ft.life / ft.maxLife))
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 13, weight: .bold),
                .foregroundColor: UIColor.fromHex(ft.hex, alpha: a)
            ]
            let ns = ft.text as NSString
            let sz = ns.size(withAttributes: attrs)
            // Subtle dark backing for crisp readability
            let shadowAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.monospacedSystemFont(ofSize: 13, weight: .bold),
                .foregroundColor: UIColor(white: 0, alpha: a * 0.85)
            ]
            ns.draw(at: CGPoint(x: CGFloat(ft.x) - sz.width * 0.5 + 1, y: CGFloat(ft.y) + 1), withAttributes: shadowAttrs)
            ns.draw(at: CGPoint(x: CGFloat(ft.x) - sz.width * 0.5, y: CGFloat(ft.y)), withAttributes: attrs)
        }

        ctx.restoreGState()
    }

    private func drawSkyAndParallax(ctx: CGContext, viewW: CGFloat, viewH: CGFloat, engine: GameEngine) {
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let topColors: [UIColor] = [
            UIColor.fromHex(0x0E1522),
            UIColor.fromHex(0x1B1A24),
            UIColor.fromHex(0x0B1018),
            UIColor.fromHex(0x101C2A),
            UIColor.fromHex(0x0E141C)
        ]
        let botColors: [UIColor] = [
            UIColor.fromHex(0x1B2838),
            UIColor.fromHex(0x362C27),
            UIColor.fromHex(0x172230),
            UIColor.fromHex(0x1F3545),
            UIColor.fromHex(0x17202B)
        ]
        let s = max(0, min(4, engine.terrain.styleIndex))
        if let grad = CGGradient(
            colorsSpace: colorSpace,
            colors: [topColors[s].cgColor, botColors[s].cgColor] as CFArray,
            locations: [0.0, 1.0]
        ) {
            ctx.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: viewH), options: [])
        }

        if !engine.currentBgImages.isEmpty {
            for (idx, cg) in engine.currentBgImages.enumerated() {
                let ratio = CGFloat(idx + 1) * 0.14
                let parallaxX = -CGFloat(engine.camX) * ratio
                let drawH = viewH
                let aspect = CGFloat(cg.width) / max(1.0, CGFloat(cg.height))
                let drawW = max(viewW, drawH * aspect)
                let startX = parallaxX.truncatingRemainder(dividingBy: drawW)
                ctx.saveGState()
                ctx.setAlpha(idx == 0 ? 0.65 : 0.78)
                for offset in [startX - drawW, startX, startX + drawW] {
                    ctx.saveGState()
                    ctx.translateBy(x: offset, y: viewH)
                    ctx.scaleBy(x: 1, y: -1)
                    ctx.draw(cg, in: CGRect(x: 0, y: 0, width: drawW, height: drawH))
                    ctx.restoreGState()
                }
                ctx.restoreGState()
            }
        } else {
            // Subtle technical grid backdrop matching ZERO DEPLOY feel
            ctx.setStrokeColor(UIColor.fromHex(0x56D6F8, alpha: 0.05).cgColor)
            ctx.setLineWidth(1)
            ctx.beginPath()
            let offX = (-CGFloat(engine.camX) * 0.25).truncatingRemainder(dividingBy: 48)
            var gx = offX - 48
            while gx < viewW + 48 {
                ctx.move(to: CGPoint(x: gx, y: 0))
                ctx.addLine(to: CGPoint(x: gx, y: viewH))
                gx += 48
            }
            var gy: CGFloat = 0
            while gy < viewH + 48 {
                ctx.move(to: CGPoint(x: 0, y: gy))
                ctx.addLine(to: CGPoint(x: viewW, y: gy))
                gy += 48
            }
            ctx.strokePath()
        }
    }

    private func drawAimGuide(ctx: CGContext, fighter: Fighter, charging: Bool, charge: Double, wind: Double) {
        let rad = fighter.aimAngleDeg * .pi / 180.0
        let dx = cos(rad) * Double(fighter.facing)
        let dy = -sin(rad)
        let sx = fighter.x + dx * 26.0
        let sy = fighter.y - 22.0 + dy * 26.0

        // Short crisp aim vector dots
        let dotCount = 7
        for i in 1...dotCount {
            let dist = Double(i) * 14.0
            let px = sx + dx * dist
            let py = sy + dy * dist
            let alpha = CGFloat(1.0 - Double(i) / Double(dotCount + 2))
            ctx.setFillColor(UIColor.fromHex(fighter.weapon.accentHex, alpha: alpha * 0.85).cgColor)
            ctx.fillEllipse(in: CGRect(x: px - 2.2, y: py - 2.2, width: 4.4, height: 4.4))
        }

        // If charging, draw subtle live arc preview of first 0.55s
        if charging && fighter.weapon != .lazer {
            let spd = max(140.0, charge * fighter.weapon.maxSpeed)
            var vx = dx * spd
            var vy = dy * spd
            var px = sx
            var py = sy
            let stepDt = 0.06
            for i in 0..<8 {
                vx += wind * 18.0 * fighter.weapon.windFactor * stepDt
                vy += 460.0 * stepDt
                px += vx * stepDt
                py += vy * stepDt
                ctx.setFillColor(UIColor.fromHex(0xF8C040, alpha: CGFloat(0.75 - Double(i) * 0.08)).cgColor)
                ctx.fillEllipse(in: CGRect(x: px - 2.0, y: py - 2.0, width: 4.0, height: 4.0))
            }
        }
    }

    private func drawOverheadHP(ctx: CGContext, fighter: Fighter) {
        let barW: CGFloat = 34
        let barH: CGFloat = 4
        let bx = CGFloat(fighter.x) - barW * 0.5
        let by = CGFloat(fighter.y) - 44.0
        let ratio = max(0, min(1, CGFloat(fighter.hp) / max(1, CGFloat(fighter.maxHP))))

        ctx.setFillColor(UIColor(red: 0.05, green: 0.06, blue: 0.08, alpha: 0.85).cgColor)
        ctx.fill(CGRect(x: bx - 1, y: by - 1, width: barW + 2, height: barH + 2))
        let fillHex: UInt32 = fighter.isPlayer ? (ratio > 0.35 ? 0x40E894 : 0xF8C040) : 0xF8525E
        ctx.setFillColor(UIColor.fromHex(fillHex).cgColor)
        ctx.fill(CGRect(x: bx, y: by, width: barW * ratio, height: barH))
    }
}

struct GameCanvasView: UIViewRepresentable {
    @ObservedObject var engine: GameEngine

    func makeUIView(context: Context) -> BattleCanvasUIView {
        let v = BattleCanvasUIView()
        v.engine = engine
        return v
    }

    func updateUIView(_ uiView: BattleCanvasUIView, context: Context) {
        uiView.engine = engine
    }

    static func dismantleUIView(_ uiView: BattleCanvasUIView, coordinator: ()) {
        uiView.stopLoop()
    }
}

// Shared live preview view for Armory & Title screens
final class CharacterPreviewUIView: UIView {
    var fighter: Fighter?
    var loader: ArmyAssetLoader?
    var scaleFactor: CGFloat = 3.1
    private var link: CADisplayLink?
    private var elapsed: Double = 0
    private var lastTS: CFTimeInterval = 0

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil {
            start()
        } else {
            stop()
        }
    }

    private func start() {
        guard link == nil else { return }
        lastTS = 0
        let proxy = PreviewLinkProxy(target: self)
        let dl = CADisplayLink(target: proxy, selector: #selector(PreviewLinkProxy.tick(_:)))
        dl.preferredFramesPerSecond = 30
        dl.add(to: .main, forMode: .common)
        link = dl
    }

    func stop() {
        link?.invalidate()
        link = nil
    }

    fileprivate func onTick(_ dl: CADisplayLink) {
        if lastTS == 0 { lastTS = dl.timestamp; return }
        elapsed += min(0.05, dl.timestamp - lastTS)
        lastTS = dl.timestamp
        setNeedsDisplay()
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext(),
              var f = fighter,
              let loader = loader else { return }

        // Subtle platform grid line beneath boots
        let groundY = bounds.height * 0.78
        ctx.setStrokeColor(UIColor.fromHex(0x56D6F8, alpha: 0.35).cgColor)
        ctx.setLineWidth(1.5)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: bounds.width * 0.16, y: groundY))
        ctx.addLine(to: CGPoint(x: bounds.width * 0.84, y: groundY))
        ctx.strokePath()

        ctx.saveGState()
        ctx.translateBy(x: bounds.width * 0.5, y: groundY)
        ctx.scaleBy(x: scaleFactor, y: scaleFactor)
        f.x = 0
        f.y = 0
        FighterRenderer.drawFighter(ctx: ctx, fighter: f, loader: loader, time: elapsed, isActive: false)
        ctx.restoreGState()
    }
}

struct CharacterPreviewView: UIViewRepresentable {
    var fighter: Fighter
    var loader: ArmyAssetLoader
    var scaleFactor: CGFloat = 3.0

    func makeUIView(context: Context) -> CharacterPreviewUIView {
        let v = CharacterPreviewUIView()
        v.fighter = fighter
        v.loader = loader
        v.scaleFactor = scaleFactor
        return v
    }

    func updateUIView(_ uiView: CharacterPreviewUIView, context: Context) {
        uiView.fighter = fighter
        uiView.loader = loader
        uiView.scaleFactor = scaleFactor
        uiView.setNeedsDisplay()
    }

    static func dismantleUIView(_ uiView: CharacterPreviewUIView, coordinator: ()) {
        uiView.stop()
    }
}
