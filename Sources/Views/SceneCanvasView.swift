import SwiftUI
import UIKit
import CoreGraphics

@MainActor
final class StudioDisplayLinkProxy: NSObject {
    weak var target: StudioCanvasUIView?
    init(target: StudioCanvasUIView) { self.target = target }
    @objc func tick(_ link: CADisplayLink) {
        target?.onTick(link)
    }
}

final class StudioCanvasUIView: UIView {
    var controller: StudioController?
    private var displayLink: CADisplayLink?
    private var lastTS: CFTimeInterval = 0
    private var elapsed: Double = 0

    // Gesture tracking
    private var draggingNodeId: UUID? = nil
    private var dragStartNodePos: CGPoint = .zero
    private var dragStartTouchWorld: CGPoint = .zero
    private var isPanningCamera: Bool = false
    private var lastPanScreen: CGPoint = .zero

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = UIColor.fromHex(0x0C0E12)
        isOpaque = true

        let tap = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
        addGestureRecognizer(tap)

        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.minimumNumberOfTouches = 1
        pan.maximumNumberOfTouches = 1
        addGestureRecognizer(pan)

        let pinch = UIPinchGestureRecognizer(target: self, action: #selector(handlePinch(_:)))
        addGestureRecognizer(pinch)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window != nil { startLoop() } else { stopLoop() }
    }

    private func startLoop() {
        guard displayLink == nil else { return }
        lastTS = 0
        let proxy = StudioDisplayLinkProxy(target: self)
        let dl = CADisplayLink(target: proxy, selector: #selector(StudioDisplayLinkProxy.tick(_:)))
        dl.preferredFramesPerSecond = 60
        dl.add(to: .main, forMode: .common)
        displayLink = dl
    }

    func stopLoop() {
        displayLink?.invalidate()
        displayLink = nil
    }

    func onTick(_ link: CADisplayLink) {
        if lastTS == 0 { lastTS = link.timestamp; return }
        let dt = min(0.05, max(0.0, link.timestamp - lastTS))
        lastTS = link.timestamp
        elapsed += dt

        if let c = controller, c.isPlaying {
            c.stepPlay(dt: dt)
        }
        setNeedsDisplay()
    }

    // MARK: - Coordinate Conversion
    private func screenToWorld(_ pt: CGPoint) -> CGPoint {
        guard let c = controller else { return pt }
        let z = CGFloat(max(0.25, c.camZoom))
        let wx = (pt.x - bounds.width * 0.5) / z + CGFloat(c.camX)
        let wy = (pt.y - bounds.height * 0.5) / z + CGFloat(c.camY)
        return CGPoint(x: wx, y: wy)
    }

    private func currentTimeForPreview(c: StudioController) -> Double {
        return c.isPlaying ? c.playTime : elapsed
    }

    private func evaluatedMotion(for node: SceneNode, c: StudioController) -> EvaluatedMotion {
        if node.id == draggingNodeId { return .identity }
        if c.isPlaying {
            return MotionEvaluator.evaluate(tween: node.tween, time: c.playTime, allowPreview: true)
        }
        let allow = c.previewMotionInEditor && (node.tween?.previewInEditor ?? false)
        return MotionEvaluator.evaluate(tween: node.tween, time: elapsed, allowPreview: allow)
    }

    private func nodeWorldBounds(_ node: SceneNode, motion: EvaluatedMotion = .identity) -> CGRect {
        let w = CGFloat(node.effectiveWidth * motion.scaleMultiplier)
        let h = CGFloat(node.effectiveHeight * motion.scaleMultiplier)
        let cx = CGFloat(node.x + motion.offsetX)
        let cy = CGFloat(node.y + motion.offsetY)
        if node.kind == .character {
            return CGRect(x: cx - w * 0.5, y: cy - h, width: w, height: h)
        }
        return CGRect(x: cx - w * 0.5, y: cy - h * 0.5, width: w, height: h)
    }

    private func hitTestNode(at worldPt: CGPoint) -> SceneNode? {
        guard let c = controller else { return nil }
        let sorted = c.scene.nodes
            .filter { $0.visible && !$0.locked }
            .sorted { $0.zIndex > $1.zIndex }

        for node in sorted {
            let mot = evaluatedMotion(for: node, c: c)
            let liveBox = nodeWorldBounds(node, motion: mot).insetBy(dx: -8, dy: -8)
            let baseBox = nodeWorldBounds(node).insetBy(dx: -8, dy: -8)
            if liveBox.contains(worldPt) || baseBox.contains(worldPt) {
                return node
            }
        }
        return nil
    }

    // MARK: - Touch Gestures
    @objc private func handleTap(_ gr: UITapGestureRecognizer) {
        guard let c = controller, !c.isPlaying else { return }
        let worldPt = screenToWorld(gr.location(in: self))
        if let hit = hitTestNode(at: worldPt) {
            c.selectedNodeId = hit.id
        } else {
            c.selectedNodeId = nil
        }
    }

    @objc private func handlePan(_ gr: UIPanGestureRecognizer) {
        guard let c = controller else { return }
        let loc = gr.location(in: self)

        if gr.state == .began {
            lastPanScreen = loc
            if !c.isPlaying {
                let worldPt = screenToWorld(loc)
                if let sel = c.selectedNode, !sel.locked {
                    let selMot = evaluatedMotion(for: sel, c: c)
                    if nodeWorldBounds(sel, motion: selMot).insetBy(dx: -14, dy: -14).contains(worldPt)
                        || nodeWorldBounds(sel).insetBy(dx: -14, dy: -14).contains(worldPt) {
                        draggingNodeId = sel.id
                        dragStartNodePos = CGPoint(x: sel.x, y: sel.y)
                        dragStartTouchWorld = worldPt
                        isPanningCamera = false
                        return
                    }
                }
                if let hit = hitTestNode(at: worldPt) {
                    c.selectedNodeId = hit.id
                    draggingNodeId = hit.id
                    dragStartNodePos = CGPoint(x: hit.x, y: hit.y)
                    dragStartTouchWorld = worldPt
                    isPanningCamera = false
                    return
                }
            }
            draggingNodeId = nil
            isPanningCamera = true
        } else if gr.state == .changed {
            if let dragId = draggingNodeId, !c.isPlaying {
                let worldPt = screenToWorld(loc)
                let dx = Double(worldPt.x - dragStartTouchWorld.x)
                let dy = Double(worldPt.y - dragStartTouchWorld.y)
                var nx = Double(dragStartNodePos.x) + dx
                var ny = Double(dragStartNodePos.y) + dy
                if c.gridSnap {
                    nx = c.snapValue(nx)
                    ny = c.snapValue(ny)
                }
                if let idx = c.scene.nodes.firstIndex(where: { $0.id == dragId }) {
                    c.scene.nodes[idx].x = nx
                    c.scene.nodes[idx].y = ny
                }
            } else if isPanningCamera {
                let dx = loc.x - lastPanScreen.x
                let dy = loc.y - lastPanScreen.y
                lastPanScreen = loc
                let z = CGFloat(max(0.25, c.camZoom))
                c.camX -= Double(dx / z)
                c.camY -= Double(dy / z)
            }
        } else {
            draggingNodeId = nil
            isPanningCamera = false
        }
    }

    @objc private func handlePinch(_ gr: UIPinchGestureRecognizer) {
        guard let c = controller else { return }
        if gr.state == .changed {
            c.camZoom = max(0.30, min(3.50, c.camZoom * Double(gr.scale)))
            gr.scale = 1.0
        }
    }

    // MARK: - 60 FPS Render Pipeline
    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext(), let c = controller else { return }
        let vw = bounds.width
        let vh = bounds.height

        let cs = CGColorSpaceCreateDeviceRGB()
        if let grad = CGGradient(
            colorsSpace: cs,
            colors: [
                UIColor.fromHex(c.scene.skyTopHex).cgColor,
                UIColor.fromHex(c.scene.skyBottomHex).cgColor
            ] as CFArray,
            locations: [0.0, 1.0]
        ) {
            ctx.drawLinearGradient(grad, start: .zero, end: CGPoint(x: 0, y: vh), options: [])
        }

        let zoom = CGFloat(c.camZoom)
        ctx.saveGState()
        ctx.translateBy(x: vw * 0.5, y: vh * 0.5)
        ctx.scaleBy(x: zoom, y: zoom)
        ctx.translateBy(x: -CGFloat(c.camX), y: -CGFloat(c.camY))
        ctx.interpolationQuality = .none

        let worldW = CGFloat(c.scene.worldWidth)
        let worldH = CGFloat(c.scene.worldHeight)

        if !c.isPlaying {
            drawEditorGrid(ctx: ctx, worldW: worldW, worldH: worldH, step: CGFloat(max(8.0, c.gridSize * 4.0)), showLines: c.showGrid)
        }

        let renderList = c.scene.nodes
            .filter { $0.visible }
            .sorted { $0.zIndex < $1.zIndex }

        let runtimeById: [UUID: PlayRuntimeCharacter] = Dictionary(
            uniqueKeysWithValues: c.runtimeChars.map { ($0.nodeId, $0) }
        )

        for node in renderList {
            if node.kind == .character {
                drawCharacterNode(ctx: ctx, c: c, node: node, runtime: runtimeById[node.id])
            } else {
                drawSpriteOrBrickNode(ctx: ctx, c: c, node: node, worldW: worldW)
            }
        }

        if c.isPlaying {
            drawPlayModeFX(ctx: ctx, c: c)
        } else if let sel = c.selectedNode, sel.visible {
            let mot = evaluatedMotion(for: sel, c: c)
            drawMotionPathGuide(ctx: ctx, node: sel, zoom: zoom)
            drawSelectionGizmo(ctx: ctx, node: sel, motion: mot, zoom: zoom)
        }

        ctx.restoreGState()
    }

    private func drawEditorGrid(ctx: CGContext, worldW: CGFloat, worldH: CGFloat, step: CGFloat, showLines: Bool) {
        if showLines {
            ctx.setStrokeColor(UIColor.fromHex(0x56D6F8, alpha: 0.08).cgColor)
            ctx.setLineWidth(1.0)
            ctx.beginPath()
            var gx: CGFloat = 0
            while gx <= worldW {
                ctx.move(to: CGPoint(x: gx, y: 0))
                ctx.addLine(to: CGPoint(x: gx, y: worldH))
                gx += step
            }
            var gy: CGFloat = 0
            while gy <= worldH {
                ctx.move(to: CGPoint(x: 0, y: gy))
                ctx.addLine(to: CGPoint(x: worldW, y: gy))
                gy += step
            }
            ctx.strokePath()
        }

        ctx.saveGState()
        ctx.setStrokeColor(UIColor.fromHex(0x56D6F8, alpha: 0.45).cgColor)
        ctx.setLineWidth(1.5)
        ctx.setLineDash(phase: 0, lengths: [6, 4])
        ctx.stroke(CGRect(x: 0, y: 0, width: worldW, height: worldH))
        ctx.restoreGState()
    }

    private func resolveSpriteFrameImage(node: SceneNode, c: StudioController) -> CGImage? {
        let t = currentTimeForPreview(c: c)
        let allowAnim = c.isPlaying || c.previewMotionInEditor

        // Priority 1: Multi-file same-name Frame Sequence
        if let seq = node.frameSequence, seq.enabled && seq.frameKeys.count >= 2 {
            let fIdx: Int
            if allowAnim && (c.isPlaying || seq.animateInEditor) {
                fIdx = MotionEvaluator.frameIndex(
                    count: seq.frameKeys.count,
                    fps: seq.fps,
                    loop: seq.loop,
                    pingPong: seq.pingPong,
                    time: t
                )
            } else {
                fIdx = max(0, min(seq.frameKeys.count - 1, seq.previewFrame))
            }
            let key = seq.frameKeys[fIdx]
            let img = c.assets.cgImage(forKey: key)
            return img
        }

        // Priority 2: Sliced Sprite Sheet grid
        if let sheet = node.spriteSheet, sheet.enabled && (sheet.columns > 1 || sheet.rows > 1) {
            let count = sheet.activeFrameCount
            let fIdx: Int
            if allowAnim && (c.isPlaying || sheet.animateInEditor) {
                fIdx = MotionEvaluator.frameIndex(
                    count: count,
                    fps: sheet.fps,
                    loop: sheet.loop,
                    pingPong: sheet.pingPong,
                    time: t
                )
            } else {
                fIdx = max(0, min(count - 1, sheet.previewFrame))
            }
            let sliced = c.assets.spriteSheetSlice(
                for: node,
                cols: sheet.columns,
                rows: sheet.rows,
                frameIndex: fIdx
            )
            return sliced
        }

        // Default: Single image
        return c.assets.resolveNodeBaseCGImage(node: node)
    }

    private func drawSpriteOrBrickNode(ctx: CGContext, c: StudioController, node: SceneNode, worldW: CGFloat) {
        let mot = evaluatedMotion(for: node, c: c)
        let w = CGFloat(node.effectiveWidth * mot.scaleMultiplier)
        let h = CGFloat(node.effectiveHeight * mot.scaleMultiplier)
        let cg = resolveSpriteFrameImage(node: node, c: c)
        let finalOpacity = CGFloat(max(0.05, min(1.0, node.opacity * mot.opacityMultiplier)))
        let finalFlip = node.flipX != mot.autoFlipX

        ctx.saveGState()
        ctx.setAlpha(finalOpacity)

        if node.behavior == .parallaxScroll && node.tileRepeatX, let img = cg {
            let drift = c.isPlaying ? CGFloat((c.playTime * node.scrollSpeedX).truncatingRemainder(dividingBy: Double(max(1, w)))) : 0
            let yTop = CGFloat(node.y + mot.offsetY) - h * 0.5
            var tx = drift - w
            while tx < worldW + w {
                blitImage(ctx: ctx, img: img, rect: CGRect(x: tx, y: yTop, width: w, height: h), flipX: finalFlip)
                tx += w
            }
            ctx.restoreGState()
            return
        }

        ctx.translateBy(x: CGFloat(node.x + mot.offsetX), y: CGFloat(node.y + mot.offsetY))
        let totalRot = node.rotationDeg + mot.extraRotationDeg
        if abs(totalRot) > 0.1 {
            ctx.rotate(by: CGFloat(totalRot * .pi / 180.0))
        }
        if finalFlip {
            ctx.scaleBy(x: -1, y: 1)
        }

        if let img = cg {
            ctx.saveGState()
            ctx.translateBy(x: -w * 0.5, y: h * 0.5)
            ctx.scaleBy(x: 1, y: -1)
            ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
            ctx.restoreGState()
        } else {
            let fillHex: UInt32 = (node.behavior == .solidGround) ? 0x263448 : 0x1E2534
            let topHex: UInt32 = (node.behavior == .solidGround) ? 0x40E894 : 0x56D6F8
            ctx.setFillColor(UIColor.fromHex(fillHex).cgColor)
            ctx.fill(CGRect(x: -w * 0.5, y: -h * 0.5, width: w, height: h))
            ctx.setFillColor(UIColor.fromHex(topHex).cgColor)
            ctx.fill(CGRect(x: -w * 0.5, y: -h * 0.5, width: w, height: min(6, h)))
            ctx.setStrokeColor(UIColor.fromHex(0x0C0E12).cgColor)
            ctx.setLineWidth(1.2)
            ctx.stroke(CGRect(x: -w * 0.5, y: -h * 0.5, width: w, height: h))
        }

        ctx.restoreGState()
    }


    private func drawCharacterNode(
        ctx: CGContext,
        c: StudioController,
        node: SceneNode,
        runtime: PlayRuntimeCharacter?
    ) {
        let rig = runtime?.rig ?? node.characterRig ?? CharacterRigConfig()
        let mot: EvaluatedMotion = (runtime == nil) ? evaluatedMotion(for: node, c: c) : .identity
        let x = CGFloat((runtime?.x ?? node.x) + mot.offsetX)
        let y = CGFloat((runtime?.y ?? node.y) + mot.offsetY)
        let sc = CGFloat((runtime?.scale ?? node.scale) * mot.scaleMultiplier)
        let flip = runtime != nil ? (runtime!.facing < 0) : (node.flipX != mot.autoFlipX)
        let op = CGFloat(max(0.05, min(1.0, node.opacity * mot.opacityMultiplier)))

        let cf: Int
        if let rt = runtime {
            if !rt.grounded {
                cf = rt.vy < 0 ? 8 : 9
            } else if rt.isMoving {
                cf = 2 + (Int(abs(rt.walkPhase)) % 5)
            } else {
                cf = CharacterComposer.aimFrameIndex(angleDeg: rt.aimAngleDeg, recoil: rt.recoil)
            }
        } else if rig.autoAnimateInEditor && rig.previewFrame == 0 && c.previewMotionInEditor {
            cf = (Int(elapsed / 0.34) % 2 == 0) ? 0 : 1
        } else {
            cf = rig.previewFrame
        }

        CharacterComposer.drawCharacter(
            ctx: ctx,
            store: c.assets,
            rig: rig,
            feetX: x,
            feetY: y,
            scale: sc,
            flipX: flip,
            frameIndex: cf,
            opacity: op
        )
    }

    private func drawPlayModeFX(ctx: CGContext, c: StudioController) {
        if c.activePlayCharIndex < c.runtimeChars.count {
            let ch = c.runtimeChars[c.activePlayCharIndex]
            let rad = ch.aimAngleDeg * .pi / 180.0
            let dx = cos(rad) * Double(ch.facing)
            let dy = -sin(rad)
            let sx = ch.x + dx * 26.0 * ch.scale
            let sy = ch.y - 18.0 * ch.scale + dy * 26.0 * ch.scale
            for i in 1...6 {
                let px = sx + dx * Double(i) * 14.0
                let py = sy + dy * Double(i) * 14.0
                let a = CGFloat(1.0 - Double(i) / 8.0)
                ctx.setFillColor(UIColor.fromHex(0xF8C040, alpha: a).cgColor)
                ctx.fillEllipse(in: CGRect(x: CGFloat(px) - 2, y: CGFloat(py) - 2, width: 4, height: 4))
            }
        }

        for p in c.projectiles {
            for (idx, pt) in p.trail.enumerated() {
                let frac = CGFloat(idx + 1) / CGFloat(max(1, p.trail.count))
                ctx.setFillColor(UIColor.fromHex(0xF8C040, alpha: frac * 0.55).cgColor)
                let r = 1.5 + frac * 2.5
                ctx.fillEllipse(in: CGRect(x: pt.x - r, y: pt.y - r, width: r * 2, height: r * 2))
            }
            ctx.setFillColor(UIColor.fromHex(0xF8525E).cgColor)
            ctx.fillEllipse(in: CGRect(x: CGFloat(p.x) - 5, y: CGFloat(p.y) - 5, width: 10, height: 10))
            ctx.setFillColor(UIColor.white.cgColor)
            ctx.fillEllipse(in: CGRect(x: CGFloat(p.x) - 2, y: CGFloat(p.y) - 2, width: 4, height: 4))
        }

        for pt in c.particles {
            let a = CGFloat(max(0.0, pt.life / pt.maxLife))
            let s = CGFloat(pt.size) * (0.4 + 0.6 * a)
            ctx.setFillColor(UIColor.fromHex(pt.hex, alpha: a).cgColor)
            ctx.fill(CGRect(x: CGFloat(pt.x) - s * 0.5, y: CGFloat(pt.y) - s * 0.5, width: s, height: s))
        }
    }

    private func drawMotionPathGuide(ctx: CGContext, node: SceneNode, zoom: CGFloat) {
        guard let tw = node.tween, tw.pingPongEnabled else { return }
        let inv = 1.0 / max(0.4, zoom)
        let ax = CGFloat(node.x)
        let ay = CGFloat(node.y)
        let bx = CGFloat(node.x + tw.moveDX)
        let by = CGFloat(node.y + tw.moveDY)

        ctx.saveGState()
        ctx.setStrokeColor(UIColor.fromHex(0xF8C040, alpha: 0.78).cgColor)
        ctx.setLineWidth(1.5 * inv)
        ctx.setLineDash(phase: 0, lengths: [5 * inv, 4 * inv])
        ctx.beginPath()
        ctx.move(to: CGPoint(x: ax, y: ay))
        ctx.addLine(to: CGPoint(x: bx, y: by))
        ctx.strokePath()

        ctx.setLineDash(phase: 0, lengths: [])
        ctx.setFillColor(UIColor.fromHex(0xF8C040).cgColor)
        ctx.fillEllipse(in: CGRect(x: bx - 4 * inv, y: by - 4 * inv, width: 8 * inv, height: 8 * inv))
        ctx.restoreGState()
    }

    private func drawSelectionGizmo(ctx: CGContext, node: SceneNode, motion: EvaluatedMotion, zoom: CGFloat) {
        let box = nodeWorldBounds(node, motion: motion)
        let inv = 1.0 / max(0.4, zoom)

        ctx.saveGState()
        ctx.setStrokeColor(UIColor.fromHex(0x56D6F8).cgColor)
        ctx.setLineWidth(1.5 * inv)
        ctx.stroke(box)

        let hs = 5.0 * inv
        ctx.setFillColor(UIColor.fromHex(0xF8C040).cgColor)
        for corner in [
            CGPoint(x: box.minX, y: box.minY),
            CGPoint(x: box.maxX, y: box.minY),
            CGPoint(x: box.minX, y: box.maxY),
            CGPoint(x: box.maxX, y: box.maxY)
        ] {
            ctx.fill(CGRect(x: corner.x - hs * 0.5, y: corner.y - hs * 0.5, width: hs, height: hs))
        }

        let px = CGFloat(node.x)
        let py = CGFloat(node.y)
        let arm = 7.0 * inv
        ctx.setStrokeColor(UIColor.fromHex(0x40E894).cgColor)
        ctx.setLineWidth(1.4 * inv)
        ctx.beginPath()
        ctx.move(to: CGPoint(x: px - arm, y: py))
        ctx.addLine(to: CGPoint(x: px + arm, y: py))
        ctx.move(to: CGPoint(x: px, y: py - arm))
        ctx.addLine(to: CGPoint(x: px, y: py + arm))
        ctx.strokePath()

        var extra = ""
        if node.hasActiveSequence, let seq = node.frameSequence {
            extra += " · \(seq.frameKeys.count)F@\(Int(seq.fps))"
        } else if node.hasActiveSpriteSheet, let sh = node.spriteSheet {
            extra += " · \(sh.columns)x\(sh.rows)@\(Int(sh.fps))"
        }
        if node.tween?.hasAnyMotion == true {
            extra += " · FX"
        }

        let label = "\(node.name)  (\(Int(node.x)), \(Int(node.y))) Z:\(node.zIndex)\(extra)" as NSString
        let fontSize = max(8.0, 10.5 * inv)
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.monospacedSystemFont(ofSize: fontSize, weight: .bold),
            .foregroundColor: UIColor.fromHex(0x56D6F8)
        ]
        let sz = label.size(withAttributes: attrs)
        let bgRect = CGRect(x: box.minX, y: box.minY - sz.height - 4 * inv, width: sz.width + 8 * inv, height: sz.height + 2 * inv)
        ctx.setFillColor(UIColor.fromHex(0x0C0E12, alpha: 0.85).cgColor)
        ctx.fill(bgRect)
        label.draw(at: CGPoint(x: bgRect.minX + 4 * inv, y: bgRect.minY + 1 * inv), withAttributes: attrs)

        ctx.restoreGState()
    }

    private func blitImage(ctx: CGContext, img: CGImage, rect: CGRect, flipX: Bool) {
        ctx.saveGState()
        if flipX {
            ctx.translateBy(x: rect.maxX, y: rect.maxY)
            ctx.scaleBy(x: -1, y: -1)
        } else {
            ctx.translateBy(x: rect.minX, y: rect.maxY)
            ctx.scaleBy(x: 1, y: -1)
        }
        ctx.draw(img, in: CGRect(x: 0, y: 0, width: rect.width, height: rect.height))
        ctx.restoreGState()
    }
}

struct SceneCanvasView: UIViewRepresentable {
    @ObservedObject var controller: StudioController

    func makeUIView(context: Context) -> StudioCanvasUIView {
        let v = StudioCanvasUIView()
        v.controller = controller
        return v
    }

    func updateUIView(_ uiView: StudioCanvasUIView, context: Context) {
        uiView.controller = controller
    }

    static func dismantleUIView(_ uiView: StudioCanvasUIView, coordinator: ()) {
        uiView.stopLoop()
    }
}
