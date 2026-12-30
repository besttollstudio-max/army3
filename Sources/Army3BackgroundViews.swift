import SwiftUI
import UIKit

func armyWrapUnit(_ value: Double) -> Double {
    let r = value.truncatingRemainder(dividingBy: 1.0)
    return r < 0.0 ? r + 1.0 : r
}

fileprivate func drawTiledBgLayer(
    in context: inout GraphicsContext,
    image: UIImage,
    canvasW: CGFloat,
    bottomY: CGFloat,
    targetH: CGFloat,
    scrollX: CGFloat,
    opacity: Double = 1.0
) {
    guard image.size.height > 0.0, targetH > 1.0, opacity > 0.005 else { return }
    let drawW = image.size.width * (targetH / image.size.height)
    guard drawW > 1.0 else { return }
    let rawOffset = scrollX.truncatingRemainder(dividingBy: drawW)
    let offset = rawOffset < 0.0 ? rawOffset + drawW : rawOffset
    var startX = -offset
    if startX > 0.0 { startX -= drawW }

    context.drawLayer { layer in
        layer.opacity = opacity
        let resolved = layer.resolve(Image(uiImage: image))
        var x = startX
        while x < canvasW + drawW {
            let rect = CGRect(x: x, y: bottomY - targetH, width: drawW + 0.6, height: targetH)
            layer.draw(resolved, in: rect)
            x += drawW
        }
    }
}

fileprivate func drawDriftingClouds(
    in context: inout GraphicsContext,
    store: Army3AssetStore,
    w: CGFloat,
    h: CGFloat,
    s: CGFloat,
    t: Double,
    tintOpacity: Double
) {
    let specs: [(String, CGFloat, CGFloat, Double, Double, CGFloat)] = [
        ("cl0.png", 0.08, 0.34, 0.0085, 0.08, 0.90),
        ("cl1.png", 0.17, 0.36, 0.0110, 0.44, 0.85),
        ("cl2.png", 0.11, 0.30, 0.0068, 0.78, 0.80),
        ("cl0.png", 0.25, 0.28, 0.0125, 0.26, 0.72),
        ("cl1.png", 0.05, 0.30, 0.0092, 0.64, 0.76)
    ]
    for (name, yRatio, imgScale, speed, phase, alpha) in specs {
        guard let img = store.lobbyImage(named: name) else { continue }
        let cw = img.size.width * s * imgScale
        let ch = img.size.height * s * imgScale
        let span = w + cw * 2.2
        let p = armyWrapUnit(t * speed + phase)
        let cx = -cw + CGFloat(p) * span
        let cy = h * yRatio
        context.drawLayer { layer in
            layer.opacity = Double(alpha) * tintOpacity
            layer.draw(layer.resolve(Image(uiImage: img)), in: CGRect(x: cx, y: cy, width: cw, height: ch))
        }
    }
}

/// 1. Hậu cảnh chuẩn 100% Mobi Army 3 bgId=18 dùng cho màn Chọn Nhân Vật.
struct ArmyClassicBaseBgView: View {
    let scrollX: CGFloat
    let worldScale: CGFloat

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let store = Army3AssetStore.shared
                let w = size.width
                let h = size.height
                let s = max(worldScale, 0.01)

                if let sky = store.lobbyImage(named: "b183.jpg") {
                    drawTiledBgLayer(in: &context, image: sky, canvasW: w, bottomY: h, targetH: h, scrollX: scrollX * s * 0.05)
                }

                drawDriftingClouds(in: &context, store: store, w: w, h: h, s: s, t: t, tintOpacity: 0.95)

                if let jet = store.lobbyImage(named: "jet18.png") {
                    let jScale = s * 0.34
                    let jw = jet.size.width * jScale
                    let jh = jet.size.height * jScale
                    let span = w + jw * 4.5
                    let p = armyWrapUnit(t * 0.058 + 0.16)
                    let jx = -jw * 2.0 + CGFloat(p) * span
                    let jy = h * 0.21 + CGFloat(Foundation.sin(t * 1.15)) * 4.0 * s
                    context.draw(context.resolve(Image(uiImage: jet)), in: CGRect(x: jx, y: jy, width: jw, height: jh))
                }

                if let farCity = store.lobbyImage(named: "b182.png") {
                    drawTiledBgLayer(in: &context, image: farCity, canvasW: w, bottomY: h - 18.0 * s, targetH: farCity.size.height * s * 0.48, scrollX: scrollX * s * 0.14)
                }

                if let shipA = store.lobbyImage(named: "ship18a.png") {
                    let sw = shipA.size.width * s * 0.36
                    let sh = shipA.size.height * s * 0.36
                    let span = w + sw * 3.0
                    let p = armyWrapUnit(t * 0.014 + 0.20)
                    let sx = -sw * 1.5 + CGFloat(p) * span
                    let sy = h - 30.0 * s - sh
                    context.draw(context.resolve(Image(uiImage: shipA)), in: CGRect(x: sx, y: sy, width: sw, height: sh))
                }
                if let shipB = store.lobbyImage(named: "ship18b.png") {
                    let sw = shipB.size.width * s * 0.36
                    let sh = shipB.size.height * s * 0.36
                    let span = w + sw * 3.0
                    let p = armyWrapUnit(t * 0.010 + 0.65)
                    let sx = w + sw * 1.5 - CGFloat(p) * span
                    let sy = h - 32.0 * s - sh
                    context.draw(context.resolve(Image(uiImage: shipB)), in: CGRect(x: sx, y: sy, width: sw, height: sh))
                }

                if let midBase = store.lobbyImage(named: "b181.png") {
                    drawTiledBgLayer(in: &context, image: midBase, canvasW: w, bottomY: h + 1.0, targetH: midBase.size.height * s * 0.46, scrollX: scrollX * s * 0.26)
                }

                if let nearBase = store.lobbyImage(named: "b180.png") {
                    drawTiledBgLayer(in: &context, image: nearBase, canvasW: w, bottomY: h + 1.0, targetH: nearBase.size.height * s * 0.48, scrollX: scrollX * s * 0.42)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// 2. Hậu cảnh Sảnh Chính Thành Phố Công Nghệ chuẩn 100% clip (bgId=31 — $YTa::$PUs / $PMp / $Eup / $MdL):
/// Bầu trời đêm tím b313 + sao lấp lánh + khinh khí cầu air31 + 3 tầng thành phố b312/b311/b310 + 10 xe bay công nghệ car31f/n + 4 Hologram 3D nổi.
struct ArmyCyberCityBgView: View {
    let scrollX: CGFloat
    let worldScale: CGFloat

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let store = Army3AssetStore.shared
                let w = size.width
                let h = size.height
                let s = max(worldScale, 0.01)

                // 1. Nền trời đêm tím + mây hồng tím b313
                if let sky = store.lobbyImage(named: "b313.jpg") {
                    drawTiledBgLayer(in: &context, image: sky, canvasW: w, bottomY: h, targetH: h, scrollX: scrollX * s * 0.03)
                }

                // 2. Sao đêm lấp lánh nhẹ trên nền trời
                for i in 0..<28 {
                    let fx = CGFloat((i * 79 + 17) % 100) / 100.0
                    let fy = CGFloat((i * 37 + 9) % 34) / 100.0
                    let sx = fx * w
                    let sy = fy * h
                    let twinkle = 0.35 + 0.65 * (0.5 + 0.5 * Foundation.sin(t * (1.5 + Double(i % 5) * 0.4) + Double(i) * 1.3))
                    let r = (i % 4 == 0 ? 1.45 : 0.95) * s
                    context.fill(
                        Path(ellipseIn: CGRect(x: sx - r, y: sy - r, width: r * 2.0, height: r * 2.0)),
                        with: .color(Color(red: 0.90, green: 0.94, blue: 1.0).opacity(0.82 * twinkle))
                    )
                }

                // 3. Khinh khí cầu khổng lồ air31 bay êm ngang trời đêm (giống hệt trong clip!)
                if let airship = store.lobbyImage(named: "air31.png") {
                    let aScale = s * 0.36
                    let aw = airship.size.width * aScale
                    let ah = airship.size.height * aScale
                    let span = w + aw * 2.6
                    let p = armyWrapUnit(t * 0.013 + 0.24)
                    let ax = w + aw * 1.1 - CGFloat(p) * span
                    let ay = h * 0.22 + CGFloat(Foundation.sin(t * 0.75)) * 3.0 * s

                    // Quầng sáng xanh cyan dịu ở động cơ sau khinh khí cầu
                    let glowR = ah * 0.46
                    let glowCx = ax + aw * 0.80
                    let glowCy = ay + ah * 0.52
                    let pulse = 0.55 + 0.45 * Foundation.sin(t * 3.6)
                    context.fill(
                        Path(ellipseIn: CGRect(x: glowCx - glowR, y: glowCy - glowR, width: glowR * 2.0, height: glowR * 2.0)),
                        with: .radialGradient(
                            Gradient(colors: [Color(red: 0.35, green: 0.92, blue: 1.0).opacity(0.32 * pulse), Color.clear]),
                            center: CGPoint(x: glowCx, y: glowCy),
                            startRadius: 2.0 * s,
                            endRadius: glowR
                        )
                    )
                    context.draw(context.resolve(Image(uiImage: airship)), in: CGRect(x: ax, y: ay, width: aw, height: ah))
                }

                // 4. Tầng thành phố xa b312 (gồm tháp đĩa bay UFO)
                if let farSky = store.lobbyImage(named: "b312.png") {
                    drawTiledBgLayer(
                        in: &context,
                        image: farSky,
                        canvasW: w,
                        bottomY: h + 1.0,
                        targetH: farSky.size.height * s * 0.46,
                        scrollX: scrollX * s * 0.14
                    )
                }

                // 5. 5 làn xe bay tầm xa (car31f0..4) chạy 2 chiều sau tòa nhà trung cảnh ($YTa::$PMp)
                drawCyberTraffic(
                    in: &context,
                    store: store,
                    prefix: "car31f",
                    w: w,
                    h: h,
                    s: s,
                    t: t,
                    carScale: 0.30,
                    lanes: [
                        (0, 0.54,  0.036, 0.12, true,  Color(red: 0.40, green: 0.92, blue: 1.0)),
                        (1, 0.60,  0.044, 0.55, false, Color(red: 0.96, green: 0.45, blue: 0.92)),
                        (2, 0.50,  0.030, 0.78, true,  Color(red: 0.55, green: 0.85, blue: 1.0)),
                        (3, 0.66,  0.048, 0.34, false, Color(red: 0.40, green: 0.96, blue: 0.85)),
                        (4, 0.57,  0.039, 0.91, true,  Color(red: 1.00, green: 0.72, blue: 0.42))
                    ]
                )

                // 6. Tầng cao ốc trung cảnh b311
                if let midCity = store.lobbyImage(named: "b311.png") {
                    drawTiledBgLayer(
                        in: &context,
                        image: midCity,
                        canvasW: w,
                        bottomY: h + 1.0,
                        targetH: midCity.size.height * s * 0.48,
                        scrollX: scrollX * s * 0.28
                    )
                }

                // 7. 4 Hình chiếu Hologram 3D nổi trên nóc tháp công nghệ (holo31tank / planet / robot / trophy — $YTa::$Eup)
                drawCyberHolograms(in: &context, store: store, w: w, h: h, s: s, t: t, scrollX: scrollX)

                // 8. 5 làn xe bay tầm gần (car31n0..4) lướt nhanh trước tòa nhà trung cảnh ($YTa::$MdL)
                drawCyberTraffic(
                    in: &context,
                    store: store,
                    prefix: "car31n",
                    w: w,
                    h: h,
                    s: s,
                    t: t,
                    carScale: 0.32,
                    lanes: [
                        (0, 0.72, 0.068, 0.08, true,  Color(red: 0.38, green: 0.95, blue: 1.0)),
                        (1, 0.78, 0.082, 0.46, false, Color(red: 1.00, green: 0.42, blue: 0.68)),
                        (2, 0.68, 0.058, 0.72, true,  Color(red: 0.58, green: 0.88, blue: 1.0)),
                        (3, 0.75, 0.074, 0.29, false, Color(red: 0.45, green: 1.00, blue: 0.82)),
                        (4, 0.82, 0.090, 0.84, true,  Color(red: 0.96, green: 0.78, blue: 0.38))
                    ]
                )

                // 9. Tầng phố công nghệ cận cảnh b310 bám sát mặt sàn gạch xanh
                if let nearCity = store.lobbyImage(named: "b310.png") {
                    drawTiledBgLayer(
                        in: &context,
                        image: nearCity,
                        canvasW: w,
                        bottomY: h + 1.0,
                        targetH: nearCity.size.height * s * 0.48,
                        scrollX: scrollX * s * 0.44
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func drawCyberTraffic(
        in context: inout GraphicsContext,
        store: Army3AssetStore,
        prefix: String,
        w: CGFloat,
        h: CGFloat,
        s: CGFloat,
        t: Double,
        carScale: CGFloat,
        lanes: [(idx: Int, yRatio: CGFloat, speed: Double, phase: Double, moveRight: Bool, trailColor: Color)]
    ) {
        for lane in lanes {
            guard let img = store.lobbyImage(named: "\(prefix)\(lane.idx).png") else { continue }
            let cw = img.size.width * s * carScale
            let ch = img.size.height * s * carScale
            let span = w + cw * 3.4
            let p = armyWrapUnit(t * lane.speed + lane.phase)
            let cx = lane.moveRight
                ? (-cw * 1.7 + CGFloat(p) * span)
                : (w + cw * 1.7 - CGFloat(p) * span)
            let cy = h * lane.yRatio + CGFloat(Foundation.sin(t * 2.4 + lane.phase * 9.0)) * 1.6 * s

            // Vệt đèn neon mảnh kéo theo sau xe bay
            let trailLen = cw * 1.35
            let trailRect = lane.moveRight
                ? CGRect(x: cx - trailLen, y: cy + ch * 0.44, width: trailLen, height: max(1.4, 2.2 * s))
                : CGRect(x: cx + cw, y: cy + ch * 0.44, width: trailLen, height: max(1.4, 2.2 * s))
            let startPt = lane.moveRight ? CGPoint(x: trailRect.minX, y: trailRect.midY) : CGPoint(x: trailRect.maxX, y: trailRect.midY)
            let endPt = lane.moveRight ? CGPoint(x: trailRect.maxX, y: trailRect.midY) : CGPoint(x: trailRect.minX, y: trailRect.midY)
            context.fill(
                Path(trailRect),
                with: .linearGradient(
                    Gradient(colors: [lane.trailColor.opacity(0.0), lane.trailColor.opacity(0.55)]),
                    startPoint: startPt,
                    endPoint: endPt
                )
            )

            context.drawLayer { layer in
                layer.translateBy(x: cx + cw * 0.5, y: cy + ch * 0.5)
                if !lane.moveRight {
                    layer.scaleBy(x: -1.0, y: 1.0)
                }
                layer.draw(layer.resolve(Image(uiImage: img)), in: CGRect(x: -cw * 0.5, y: -ch * 0.5, width: cw, height: ch))
            }
        }
    }

    private func drawCyberHolograms(
        in context: inout GraphicsContext,
        store: Army3AssetStore,
        w: CGFloat,
        h: CGFloat,
        s: CGFloat,
        t: Double,
        scrollX: CGFloat
    ) {
        let holos: [(name: String, worldCol: CGFloat, yRatio: CGFloat, tint: Color, phase: Double)] = [
            ("holo31tank.png",   9.5,  0.47, Color(red: 0.36, green: 0.94, blue: 1.0), 0.0),
            ("holo31planet.png", 21.5, 0.42, Color(red: 0.62, green: 0.80, blue: 1.0), 1.6),
            ("holo31robot.png",  34.0, 0.46, Color(red: 0.45, green: 0.98, blue: 0.88), 3.1),
            ("holo31trophy.png", 44.5, 0.44, Color(red: 0.98, green: 0.82, blue: 0.44), 4.7)
        ]
        for item in holos {
            guard let img = store.lobbyImage(named: item.name) else { continue }
            let hw = img.size.width * s * 0.36
            let hh = img.size.height * s * 0.36
            let worldPx = item.worldCol * CityLobbyEngine.tileSize
            let sx = (worldPx - scrollX * 0.34) * s
            let wrappedX = ((sx.truncatingRemainder(dividingBy: max(1.0, w * 1.45))) + w * 1.45).truncatingRemainder(dividingBy: max(1.0, w * 1.45)) - w * 0.15
            if wrappedX < -hw || wrappedX > w + hw { continue }

            let bob = CGFloat(Foundation.sin(t * 2.1 + item.phase)) * 3.0 * s
            let hy = h * item.yRatio + bob
            let flicker = 0.72 + 0.28 * (0.5 + 0.5 * Foundation.sin(t * 5.2 + item.phase))

            // Tia chiếu hologram hình nón từ đỉnh tháp lên
            var cone = Path()
            cone.move(to: CGPoint(x: wrappedX - hw * 0.14, y: hy + hh + 14.0 * s))
            cone.addLine(to: CGPoint(x: wrappedX + hw * 0.14, y: hy + hh + 14.0 * s))
            cone.addLine(to: CGPoint(x: wrappedX + hw * 0.52, y: hy + hh * 0.78))
            cone.addLine(to: CGPoint(x: wrappedX - hw * 0.52, y: hy + hh * 0.78))
            cone.closeSubpath()
            context.fill(
                cone,
                with: .linearGradient(
                    Gradient(colors: [item.tint.opacity(0.32 * flicker), item.tint.opacity(0.0)]),
                    startPoint: CGPoint(x: wrappedX, y: hy + hh + 14.0 * s),
                    endPoint: CGPoint(x: wrappedX, y: hy + hh * 0.40)
                )
            )

            // Quầng sáng mềm quanh hologram
            let r = max(hw, hh) * 0.72
            context.fill(
                Path(ellipseIn: CGRect(x: wrappedX - r, y: hy + hh * 0.5 - r, width: r * 2.0, height: r * 2.0)),
                with: .radialGradient(
                    Gradient(colors: [item.tint.opacity(0.24 * flicker), Color.clear]),
                    center: CGPoint(x: wrappedX, y: hy + hh * 0.5),
                    startRadius: 2.0 * s,
                    endRadius: r
                )
            )

            context.drawLayer { layer in
                layer.opacity = 0.86 * flicker
                layer.draw(layer.resolve(Image(uiImage: img)), in: CGRect(x: wrappedX - hw * 0.5, y: hy, width: hw, height: hh))
            }
        }
    }
}
