import SwiftUI
import UIKit

/// Hậu cảnh chuẩn 100% Mobi Army 3 bgId=18 ($YTa::$jRK / $Rrj / $PZQ):
/// Dùng chung cho cả Màn Chọn Nhân Vật và Sảnh Chính gốc (b183 trời -> mây cl0..2 -> tiêm kích jet18 -> chân trời b182 -> tàu tuần tra ship18a/b -> căn cứ b181 -> cận cảnh b180).
struct ArmyOriginalCityBgView: View {
    let scrollX: CGFloat
    let worldScale: CGFloat

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let store = ArmyClassicAssetStore.shared
                let w = size.width
                let h = size.height
                let s = max(worldScale, 0.01)

                // 1. Nền trời gốc b183 phủ trọn chiều cao khung nền
                if let sky = store.lobbyImage(named: "bg_183.png") {
                    drawTiledLayer(
                        in: &context,
                        image: sky,
                        canvasW: w,
                        bottomY: h,
                        targetH: h,
                        scrollX: scrollX * s * 0.05
                    )
                } else {
                    let skyGrad = Gradient(colors: [
                        Color(red: 116.0 / 255.0, green: 153.0 / 255.0, blue: 205.0 / 255.0),
                        Color(red: 199.0 / 255.0, green: 224.0 / 255.0, blue: 244.0 / 255.0)
                    ])
                    context.fill(
                        Path(CGRect(x: 0, y: 0, width: w, height: h)),
                        with: .linearGradient(skyGrad, startPoint: .zero, endPoint: CGPoint(x: 0, y: h))
                    )
                }

                // 2. Mây trôi gốc cl0, cl1, cl2 trên bầu trời
                drawDriftingClouds(in: &context, store: store, w: w, h: h, s: s, t: t)

                // 3. Tiêm kích jet18 bay ngang trời (giống $YTa::$Rrj)
                if let jet = store.lobbyImage(named: "jet18.png") {
                    let jScale = s * 0.34
                    let jw = jet.size.width * jScale
                    let jh = jet.size.height * jScale
                    let span = w + jw * 4.0
                    let p = wrapUnit(t * 0.065 + 0.18)
                    let jx = -jw * 2.0 + CGFloat(p) * span
                    let jy = h * 0.22 + CGFloat(Foundation.sin(t * 1.1)) * 4.0 * s
                    let resolved = context.resolve(Image(uiImage: jet))
                    context.draw(resolved, in: CGRect(x: jx, y: jy, width: jw, height: jh))
                }

                // 4. Dải đường chân trời xa b182
                if let farCity = store.lobbyImage(named: "bg_182.png") {
                    drawTiledLayer(
                        in: &context,
                        image: farCity,
                        canvasW: w,
                        bottomY: h - 18.0 * s,
                        targetH: farCity.size.height * s * 0.48,
                        scrollX: scrollX * s * 0.14
                    )
                }

                // 5. Tàu tuần tra ship18a & ship18b di chuyển chậm trên mặt biển (giống $YTa::$PZQ)
                drawPatrolShips(in: &context, store: store, w: w, h: h, s: s, t: t)

                // 6. Căn cứ quân sự trung cảnh b181
                if let midBase = store.lobbyImage(named: "bg_181.png") {
                    drawTiledLayer(
                        in: &context,
                        image: midBase,
                        canvasW: w,
                        bottomY: h + 1.0,
                        targetH: midBase.size.height * s * 0.46,
                        scrollX: scrollX * s * 0.26
                    )
                }

                // 7. Căn cứ cận cảnh b180 bám sát mép mặt sàn gạch
                if let nearBase = store.lobbyImage(named: "bg_180.png") {
                    drawTiledLayer(
                        in: &context,
                        image: nearBase,
                        canvasW: w,
                        bottomY: h + 2.0,
                        targetH: nearBase.size.height * s * 0.46,
                        scrollX: scrollX * s * 0.42
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func wrapUnit(_ val: Double) -> Double {
        let r = val.truncatingRemainder(dividingBy: 1.0)
        return r < 0.0 ? r + 1.0 : r
    }

    private func drawDriftingClouds(
        in context: inout GraphicsContext,
        store: ArmyClassicAssetStore,
        w: CGFloat,
        h: CGFloat,
        s: CGFloat,
        t: Double
    ) {
        let specs: [(String, CGFloat, Double, Double, CGFloat)] = [
            ("cl0.png", 0.12, 0.008, 0.10, 0.34),
            ("cl1.png", 0.24, 0.006, 0.55, 0.32),
            ("cl2.png", 0.16, 0.005, 0.80, 0.28),
            ("cl0.png", 0.32, 0.007, 0.36, 0.26)
        ]
        for (fname, ny, speed, phase, cScale) in specs {
            guard let img = store.lobbyImage(named: fname) else { continue }
            let cw = img.size.width * s * cScale
            let ch = img.size.height * s * cScale
            let span = w + cw * 1.6
            let p = wrapUnit(t * speed + phase)
            let cx = -cw * 0.8 + CGFloat(p) * span
            let cy = h * ny
            let resolved = context.resolve(Image(uiImage: img))
            context.drawLayer { layer in
                layer.opacity = 0.86
                layer.draw(resolved, in: CGRect(x: cx, y: cy, width: cw, height: ch))
            }
        }
    }

    private func drawPatrolShips(
        in context: inout GraphicsContext,
        store: ArmyClassicAssetStore,
        w: CGFloat,
        h: CGFloat,
        s: CGFloat,
        t: Double
    ) {
        if let shipA = store.lobbyImage(named: "ship18a.png") {
            let sw = shipA.size.width * s * 0.36
            let sh = shipA.size.height * s * 0.36
            let span = w + sw * 3.0
            let p = wrapUnit(t * 0.012 + 0.15)
            let sx = -sw * 1.5 + CGFloat(p) * span
            let sy = h - 38.0 * s - sh
            let resolved = context.resolve(Image(uiImage: shipA))
            context.draw(resolved, in: CGRect(x: sx, y: sy, width: sw, height: sh))
        }
        if let shipB = store.lobbyImage(named: "ship18b.png") {
            let sw = shipB.size.width * s * 0.36
            let sh = shipB.size.height * s * 0.36
            let span = w + sw * 3.0
            let p = wrapUnit(t * 0.010 + 0.65)
            let sx = w + sw * 1.5 - CGFloat(p) * span
            let sy = h - 32.0 * s - sh
            let resolved = context.resolve(Image(uiImage: shipB))
            context.draw(resolved, in: CGRect(x: sx, y: sy, width: sw, height: sh))
        }
    }

    private func drawTiledLayer(
        in context: inout GraphicsContext,
        image: UIImage,
        canvasW: CGFloat,
        bottomY: CGFloat,
        targetH: CGFloat,
        scrollX: CGFloat
    ) {
        guard image.size.height > 0, targetH > 1 else { return }
        let drawW = image.size.width * (targetH / image.size.height)
        guard drawW > 1 else { return }
        let offset = scrollX.truncatingRemainder(dividingBy: drawW)
        var startX = -offset
        if startX > 0 { startX -= drawW }

        let resolved = context.resolve(Image(uiImage: image))
        var x = startX
        while x < canvasW + drawW {
            let rect = CGRect(x: x, y: bottomY - targetH, width: drawW + 0.5, height: targetH)
            context.draw(resolved, in: rect)
            x += drawW
        }
    }
}
