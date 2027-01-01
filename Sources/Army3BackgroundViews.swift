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


/// 3. Hậu cảnh Sảnh Tết 2027 chuẩn gốc Mobi Army 3 (bgId=37 — hỗ trợ đủ 3 khung giờ: Sáng "", Hoàng hôn "_s", Đêm "_n")
/// Gồm bầu trời b373, mặt trời/trăng vt37, 3 tầng phố cổ 2027 b372/b371/b370, 2 cánh diều fw37_k0/k1, đèn lồng & pháo hoa đêm.
struct ArmyTet2027BgView: View {
    let scrollX: CGFloat
    let worldScale: CGFloat
    let timeSuffix: String // "" = Sáng, "_s" = Hoàng hôn, "_n" = Đêm
    var lowGraphics: Bool = false
    var showEffects: Bool = true

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let store = Army3AssetStore.shared
                let w = size.width
                let h = size.height
                let s = max(worldScale, 0.01)
                let suf = timeSuffix
                let isNight = (suf == "_n")
                let isSunset = (suf == "_s")

                // 1. Bầu trời b373 (Sáng / Hoàng hôn / Đêm)
                if let sky = store.tetImage(named: "b373\(suf).jpg") ?? store.tetImage(named: "b373.jpg") {
                    drawTiledBgLayer(in: &context, image: sky, canvasW: w, bottomY: h, targetH: h, scrollX: scrollX * s * 0.04)
                }

                // 2. Mặt trời / Trăng vt37 (ban ngày/hoàng hôn rực ấm, ban đêm ánh trăng tròn)
                if let orb = store.tetImage(named: "vt37\(suf).png") ?? store.tetImage(named: "vt37.png") {
                    let orbScale = s * 0.62
                    let ow = orb.size.width * orbScale
                    let oh = orb.size.height * orbScale
                    let ox = w * (isNight ? 0.72 : (isSunset ? 0.68 : 0.64)) - scrollX * s * 0.02
                    let oy = h * (isSunset ? 0.24 : 0.10)
                    context.draw(context.resolve(Image(uiImage: orb)), in: CGRect(x: ox, y: oy, width: ow, height: oh))
                }

                // 3. Pháo hoa đêm Tết (khi là buổi Đêm và bật hiệu ứng)
                if isNight && showEffects {
                    drawTetNightFireworks(in: &context, store: store, w: w, h: h, s: s, t: t, lowGraphics: lowGraphics)
                }

                // 4. Tầng chùa tháp xa b372
                if let farBg = store.tetImage(named: "b372\(suf).png") ?? store.tetImage(named: "b372.png") {
                    drawTiledBgLayer(
                        in: &context,
                        image: farBg,
                        canvasW: w,
                        bottomY: h + 2.0,
                        targetH: farBg.size.height * s * 0.88,
                        scrollX: scrollX * s * 0.14
                    )
                }

                // 5. Hai cánh diều Tết bay lượn trên bầu trời phố cổ (fw37_k0, fw37_k1)
                if showEffects {
                    if let k0 = store.tetImage(named: "fw37_k0.png") {
                        let kw = k0.size.width * s * 0.44
                        let kh = k0.size.height * s * 0.44
                        let kx = w * 0.20 + CGFloat(Foundation.sin(t * 0.65)) * 18.0 * s - scrollX * s * 0.06
                        let ky = h * 0.03 + CGFloat(Foundation.cos(t * 1.15)) * 6.0 * s
                        let rot = Angle(degrees: Foundation.sin(t * 1.3) * 5.0)
                        context.drawLayer { layer in
                            layer.translateBy(x: kx + kw * 0.5, y: ky + kh * 0.5)
                            layer.rotate(by: rot)
                            layer.draw(layer.resolve(Image(uiImage: k0)), in: CGRect(x: -kw * 0.5, y: -kh * 0.5, width: kw, height: kh))
                        }
                    }
                    if let k1 = store.tetImage(named: "fw37_k1.png") {
                        let kw = k1.size.width * s * 0.46
                        let kh = k1.size.height * s * 0.46
                        let kx = w * 0.48 + CGFloat(Foundation.cos(t * 0.52 + 1.1)) * 22.0 * s - scrollX * s * 0.08
                        let ky = h * 0.06 + CGFloat(Foundation.sin(t * 1.05 + 0.7)) * 7.0 * s
                        let rot = Angle(degrees: Foundation.cos(t * 1.1) * 6.0)
                        context.drawLayer { layer in
                            layer.translateBy(x: kx + kw * 0.5, y: ky + kh * 0.5)
                            layer.rotate(by: rot)
                            layer.draw(layer.resolve(Image(uiImage: k1)), in: CGRect(x: -kw * 0.5, y: -kh * 0.5, width: kw, height: kh))
                        }
                    }
                }

                // 6. Tầng nhà cổ Hội An / 2027 trung cảnh b371
                if let midBg = store.tetImage(named: "b371\(suf).png") ?? store.tetImage(named: "b371.png") {
                    drawTiledBgLayer(
                        in: &context,
                        image: midBg,
                        canvasW: w,
                        bottomY: h + 2.0,
                        targetH: midBg.size.height * s * 0.86,
                        scrollX: scrollX * s * 0.28
                    )
                }

                // 7. Hàng rào hoa đào, mai, đèn lồng cận cảnh b370 bám sát mặt sàn đá
                if let nearBg = store.tetImage(named: "b370\(suf).png") ?? store.tetImage(named: "b370.png") {
                    drawTiledBgLayer(
                        in: &context,
                        image: nearBg,
                        canvasW: w,
                        bottomY: h + 2.0,
                        targetH: nearBg.size.height * s * 0.74,
                        scrollX: scrollX * s * 0.46
                    )
                }

                // 8. Đèn lồng đỏ đung đưa nhẹ dọc mái phố (rõ và lung linh hơn lúc Hoàng hôn / Đêm)
                if showEffects && !lowGraphics {
                    let lanternAlpha: Double = isNight ? 0.96 : (isSunset ? 0.86 : 0.72)
                    for idx in 0..<6 {
                        guard let lImg = store.tetImage(named: "fw37_l\(idx).png") else { continue }
                        let lw = lImg.size.width * s * 0.22
                        let lh = lImg.size.height * s * 0.22
                        let worldX = (CGFloat(idx) * 195.0 + 70.0) - scrollX * 0.46
                        let span = max(w + 180.0 * s, 1180.0 * s)
                        let wrapped = ((worldX * s).truncatingRemainder(dividingBy: span) + span).truncatingRemainder(dividingBy: span) - 60.0 * s
                        if wrapped < -lw || wrapped > w + lw { continue }
                        let ly = h * 0.36 + CGFloat(idx % 2) * 14.0 * s
                        let sway = Angle(degrees: Foundation.sin(t * 2.1 + Double(idx) * 1.1) * 4.5)
                        context.drawLayer { layer in
                            layer.opacity = lanternAlpha
                            layer.translateBy(x: wrapped, y: ly)
                            layer.rotate(by: sway)
                            layer.draw(layer.resolve(Image(uiImage: lImg)), in: CGRect(x: -lw * 0.5, y: 0.0, width: lw, height: lh))
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func drawTetNightFireworks(
        in context: inout GraphicsContext,
        store: Army3AssetStore,
        w: CGFloat,
        h: CGFloat,
        s: CGFloat,
        t: Double,
        lowGraphics: Bool
    ) {
        let burstCount = lowGraphics ? 2 : 4
        let colors: [Color] = [
            Color(red: 1.0, green: 0.32, blue: 0.36),
            Color(red: 1.0, green: 0.84, blue: 0.24),
            Color(red: 0.36, green: 0.92, blue: 1.0),
            Color(red: 1.0, green: 0.52, blue: 0.86)
        ]
        let sparkImg = store.tetImage(named: "fw37_s.png")
        for b in 0..<burstCount {
            let period = 2.4 + Double(b) * 0.55
            let p = armyWrapUnit(t / period + Double(b) * 0.29)
            guard p < 0.72 else { continue }
            let u = p / 0.72
            let cx = w * (0.18 + CGFloat(b) * 0.21)
            let cy = h * (0.14 + CGFloat(b % 2) * 0.11)
            let maxR = (30.0 + CGFloat(b % 2) * 10.0) * s
            let alpha = (1.0 - u) * min(1.0, u / 0.12)
            let col = colors[b % colors.count]
            let rayCount = lowGraphics ? 8 : 14
            for rIdx in 0..<rayCount {
                let ang = Double(rIdx) * (2.0 * Double.pi / Double(rayCount))
                let dist = maxR * CGFloat(u)
                let px = cx + CGFloat(Foundation.cos(ang)) * dist
                let py = cy + CGFloat(Foundation.sin(ang)) * dist + CGFloat(u * u) * 12.0 * s
                if let sp = sparkImg {
                    let sz = (4.5 - 2.0 * CGFloat(u)) * s
                    context.drawLayer { layer in
                        layer.opacity = alpha
                        layer.draw(layer.resolve(Image(uiImage: sp)), in: CGRect(x: px - sz * 0.5, y: py - sz * 0.5, width: sz, height: sz))
                    }
                } else {
                    let dotR = max(1.2, 2.2 * s * CGFloat(1.0 - u * 0.5))
                    context.fill(
                        Path(ellipseIn: CGRect(x: px - dotR, y: py - dotR, width: dotR * 2.0, height: dotR * 2.0)),
                        with: .color(col.opacity(alpha))
                    )
                }
            }
        }
    }
}
