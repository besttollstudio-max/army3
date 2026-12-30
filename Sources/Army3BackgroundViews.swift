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

/// 1. Hậu cảnh chuẩn 100% Mobi Army 3 bgId=18 (dùng cho màn Chọn Nhân Vật & chế độ Sảnh Căn Cứ).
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

                // 1. Trời b183
                if let sky = store.lobbyImage(named: "b183.jpg") {
                    drawTiledBgLayer(in: &context, image: sky, canvasW: w, bottomY: h, targetH: h, scrollX: scrollX * s * 0.05)
                }

                // 2. Mây trôi cl0..2
                drawDriftingClouds(in: &context, store: store, w: w, h: h, s: s, t: t, tintOpacity: 0.95)

                // 3. Tiêm kích jet18 bay ngang trời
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

                // 4. Chân trời thành phố xa b182
                if let farCity = store.lobbyImage(named: "b182.png") {
                    drawTiledBgLayer(in: &context, image: farCity, canvasW: w, bottomY: h - 18.0 * s, targetH: farCity.size.height * s * 0.48, scrollX: scrollX * s * 0.14)
                }

                // 5. Tàu tuần tra ship18a & ship18b trên mặt biển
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

                // 6. Trung cảnh b181
                if let midBase = store.lobbyImage(named: "b181.png") {
                    drawTiledBgLayer(in: &context, image: midBase, canvasW: w, bottomY: h + 1.0, targetH: midBase.size.height * s * 0.46, scrollX: scrollX * s * 0.26)
                }

                // 7. Cận cảnh b180
                if let nearBase = store.lobbyImage(named: "b180.png") {
                    drawTiledBgLayer(in: &context, image: nearBase, canvasW: w, bottomY: h + 1.0, targetH: nearBase.size.height * s * 0.48, scrollX: scrollX * s * 0.42)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

/// 2. Hậu cảnh Sảnh Chính Thành Phố chuẩn 100% Mobi Army 3 (bgId=34 — $YTa::$sIx / $nvJ / $vlW):
/// Đủ 4 tầng thành phố Ngày/Chiều/Đêm + Mặt trời/Mặt trăng vt34 + Mây trôi + Phản lực + Sao lấp lánh + Đèn rọi bầu trời + 6 lớp đèn cao ốc/phố động b34m1..3 & b34n1..3.
struct ArmyCityLobbyBgView: View {
    let scrollX: CGFloat
    let worldScale: CGFloat
    let timeOfDay: LobbyTimeOfDay

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let store = Army3AssetStore.shared
                let w = size.width
                let h = size.height
                let s = max(worldScale, 0.01)
                let suf = timeOfDay.suffix

                // 1. Nền trời thành phố b343 (+ _s / _n)
                if let sky = store.lobbyImage(named: "b343\(suf).jpg") ?? store.lobbyImage(named: "b343.jpg") {
                    drawTiledBgLayer(
                        in: &context,
                        image: sky,
                        canvasW: w,
                        bottomY: h,
                        targetH: h,
                        scrollX: scrollX * s * 0.04
                    )
                }

                // 2. Sao đêm lấp lánh (hiện vào Chiều muộn & Đêm)
                if timeOfDay != .day {
                    let starBaseAlpha: Double = (timeOfDay == .night) ? 0.90 : 0.32
                    for i in 0..<36 {
                        let fx = CGFloat((i * 73 + 19) % 100) / 100.0
                        let fy = CGFloat((i * 41 + 7) % 44) / 100.0
                        let sx = fx * w
                        let sy = fy * h
                        let twinkle = 0.45 + 0.55 * Foundation.sin(t * (1.8 + Double(i % 5) * 0.45) + Double(i) * 1.1)
                        let r = (i % 4 == 0 ? 1.55 : 1.0) * s
                        let rect = CGRect(x: sx - r, y: sy - r, width: r * 2.0, height: r * 2.0)
                        context.fill(
                            Path(ellipseIn: rect),
                            with: .color(Color(red: 0.92, green: 0.96, blue: 1.0).opacity(starBaseAlpha * twinkle))
                        )
                    }
                }

                // 3. Mặt Trời / Hoàng Hôn / Mặt Trăng vt34 (+ _s / _n) lơ lửng êm ái ($YTa::$sIx)
                if let celestial = store.lobbyImage(named: "vt34\(suf).png") ?? store.lobbyImage(named: "vt34.png") {
                    let cScale: CGFloat = s * (timeOfDay == .night ? 0.34 : 0.36)
                    let cw = celestial.size.width * cScale
                    let ch = celestial.size.height * cScale
                    let cx = w * 0.72 - scrollX * s * 0.03
                    let cy = h * (timeOfDay == .sunset ? 0.34 : 0.16) + CGFloat(Foundation.sin(t * 0.65)) * 2.5 * s

                    // Quầng hào quang dịu quanh Mặt Trời / Mặt Trăng
                    let haloR = max(cw, ch) * 0.92
                    let haloColor: Color = {
                        switch timeOfDay {
                        case .day: return Color(red: 1.0, green: 0.96, blue: 0.78).opacity(0.32)
                        case .sunset: return Color(red: 1.0, green: 0.56, blue: 0.28).opacity(0.38)
                        case .night: return Color(red: 0.62, green: 0.80, blue: 1.0).opacity(0.30)
                        }
                    }()
                    let haloRect = CGRect(x: cx + cw * 0.5 - haloR, y: cy + ch * 0.5 - haloR, width: haloR * 2.0, height: haloR * 2.0)
                    context.fill(
                        Path(ellipseIn: haloRect),
                        with: .radialGradient(
                            Gradient(colors: [haloColor, Color.clear]),
                            center: CGPoint(x: cx + cw * 0.5, y: cy + ch * 0.5),
                            startRadius: cw * 0.18,
                            endRadius: haloR
                        )
                    )
                    context.draw(context.resolve(Image(uiImage: celestial)), in: CGRect(x: cx, y: cy, width: cw, height: ch))
                }

                // 4. Mây trôi đa tầng cl0..2
                let cloudAlpha: Double = (timeOfDay == .night) ? 0.36 : (timeOfDay == .sunset ? 0.72 : 0.92)
                drawDriftingClouds(in: &context, store: store, w: w, h: h, s: s, t: t, tintOpacity: cloudAlpha)

                // 5. Tiêm kích jet18 bay ngang bầu trời thành phố
                if let jet = store.lobbyImage(named: "jet18.png") {
                    let jScale = s * 0.30
                    let jw = jet.size.width * jScale
                    let jh = jet.size.height * jScale
                    let span = w + jw * 5.5
                    let p = armyWrapUnit(t * 0.052 + 0.12)
                    let jx = -jw * 2.0 + CGFloat(p) * span
                    let jy = h * 0.20 + CGFloat(Foundation.sin(t * 1.1)) * 3.5 * s
                    context.drawLayer { layer in
                        layer.opacity = (timeOfDay == .night) ? 0.72 : 0.95
                        layer.draw(layer.resolve(Image(uiImage: jet)), in: CGRect(x: jx, y: jy, width: jw, height: jh))
                    }
                }

                // 6. Chân trời thành phố xa b342
                if let farCity = store.lobbyImage(named: "b342\(suf).png") ?? store.lobbyImage(named: "b342.png") {
                    drawTiledBgLayer(
                        in: &context,
                        image: farCity,
                        canvasW: w,
                        bottomY: h + 2.0,
                        targetH: farCity.size.height * s * 0.42,
                        scrollX: scrollX * s * 0.14
                    )
                }

                // 7. Chùm đèn rọi bầu trời thành phố (Sky Searchlights — nổi bật vào Chiều & Đêm)
                let beamAlpha: Double = (timeOfDay == .night) ? 0.22 : (timeOfDay == .sunset ? 0.11 : 0.04)
                let beamColor: Color = (timeOfDay == .sunset)
                    ? Color(red: 1.0, green: 0.85, blue: 0.58)
                    : Color(red: 0.62, green: 0.90, blue: 1.0)
                for bIdx in 0..<3 {
                    let baseRatio: CGFloat = [0.22, 0.54, 0.82][bIdx]
                    let bx = baseRatio * w - (scrollX * s * 0.20).truncatingRemainder(dividingBy: max(1.0, w))
                    let swing = CGFloat(Foundation.sin(t * (0.55 + Double(bIdx) * 0.18) + Double(bIdx) * 2.1)) * 0.36
                    let topX = bx + CGFloat(Foundation.sin(Double(swing))) * h * 0.95
                    var beam = Path()
                    beam.move(to: CGPoint(x: bx - 6.0 * s, y: h))
                    beam.addLine(to: CGPoint(x: bx + 6.0 * s, y: h))
                    beam.addLine(to: CGPoint(x: topX + 36.0 * s, y: 0.0))
                    beam.addLine(to: CGPoint(x: topX - 36.0 * s, y: 0.0))
                    beam.closeSubpath()
                    context.fill(
                        beam,
                        with: .linearGradient(
                            Gradient(colors: [beamColor.opacity(beamAlpha), beamColor.opacity(0.0)]),
                            startPoint: CGPoint(x: bx, y: h),
                            endPoint: CGPoint(x: topX, y: 0.0)
                        )
                    )
                }

                // 8. Cụm cao ốc trung cảnh b341 + 3 lớp đèn cửa sổ/biển quảng cáo động b34m1..3 ($YTa::$nvJ)
                if let midCity = store.lobbyImage(named: "b341\(suf).png") ?? store.lobbyImage(named: "b341.png") {
                    let midH = midCity.size.height * s * 0.44
                    let midScroll = scrollX * s * 0.26
                    drawTiledBgLayer(in: &context, image: midCity, canvasW: w, bottomY: h + 1.0, targetH: midH, scrollX: midScroll)

                    let mBoost: Double = (timeOfDay == .night) ? 1.0 : (timeOfDay == .sunset ? 0.78 : 0.35)
                    let mAlphas: [Double] = [
                        (0.42 + 0.58 * (0.5 + 0.5 * Foundation.sin(t * 1.45))) * mBoost,
                        (0.38 + 0.62 * (0.5 + 0.5 * Foundation.sin(t * 2.05 + 2.1))) * mBoost,
                        (0.35 + 0.65 * (0.5 + 0.5 * Foundation.sin(t * 1.72 + 4.2))) * mBoost
                    ]
                    for idx in 1...3 {
                        if let lit = store.lobbyImage(named: "b34m\(idx).png") {
                            drawTiledBgLayer(
                                in: &context,
                                image: lit,
                                canvasW: w,
                                bottomY: h + 1.0,
                                targetH: midH,
                                scrollX: midScroll,
                                opacity: mAlphas[idx - 1]
                            )
                        }
                    }
                }

                // 9. Dãy phố cận cảnh b340 + 3 lớp đèn neon phố động b34n1..3 ($YTa::$vlW)
                if let nearCity = store.lobbyImage(named: "b340\(suf).png") ?? store.lobbyImage(named: "b340.png") {
                    let nearH = nearCity.size.height * s * 0.46
                    let nearScroll = scrollX * s * 0.42
                    drawTiledBgLayer(in: &context, image: nearCity, canvasW: w, bottomY: h + 1.0, targetH: nearH, scrollX: nearScroll)

                    let nBoost: Double = (timeOfDay == .night) ? 1.0 : (timeOfDay == .sunset ? 0.80 : 0.38)
                    let nAlphas: [Double] = [
                        (0.45 + 0.55 * (0.5 + 0.5 * Foundation.sin(t * 1.95 + 0.5))) * nBoost,
                        (0.40 + 0.60 * (0.5 + 0.5 * Foundation.sin(t * 2.50 + 2.4))) * nBoost,
                        (0.42 + 0.58 * (0.5 + 0.5 * Foundation.sin(t * 1.60 + 4.7))) * nBoost
                    ]
                    for idx in 1...3 {
                        if let lit = store.lobbyImage(named: "b34n\(idx).png") {
                            drawTiledBgLayer(
                                in: &context,
                                image: lit,
                                canvasW: w,
                                bottomY: h + 1.0,
                                targetH: nearH,
                                scrollX: nearScroll,
                                opacity: nAlphas[idx - 1]
                            )
                        }
                    }
                }
            }
        }
        .allowsHitTesting(false)
    }
}
