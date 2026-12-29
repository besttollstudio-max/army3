import SwiftUI
import Foundation

private func wrapUnit(_ value: Double) -> Double {
    let r = value.truncatingRemainder(dividingBy: 1.0)
    return r < 0.0 ? r + 1.0 : r
}

struct TwilightCityEffectsCanvas: View {
    var overrideRect: CGRect? = nil
    var showHighwayCars: Bool = true

    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let rect = overrideRect ?? TwilightCityLayout.imageDrawRect(for: size)
                drawTwinklingStars(in: &context, rect: rect, time: t)
                drawDriftingClouds(in: &context, rect: rect, time: t)
                drawSpireBeacons(in: &context, rect: rect, time: t)
                drawBlimps(in: &context, rect: rect, time: t)
                drawHoverPods(in: &context, rect: rect, time: t)
                drawStreetLampGlows(in: &context, rect: rect, time: t)
                if showHighwayCars {
                    drawHighwayCars(in: &context, rect: rect, time: t)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

private func drawTwinklingStars(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    context.drawLayer { layer in
        layer.blendMode = .plusLighter
        for star in TwilightCityLayout.stars {
            let twinkle = 0.25 + 0.75 * (sin(time * star.speed + star.phase) * 0.5 + 0.5)
            let cx = rect.minX + rect.width * star.nx
            let cy = rect.minY + rect.height * star.ny
            let r = star.radius * CGFloat(0.75 + 0.35 * twinkle)

            if star.isFourPoint {
                let arm = r * 2.6
                var cross = Path()
                cross.move(to: CGPoint(x: cx - arm, y: cy))
                cross.addLine(to: CGPoint(x: cx + arm, y: cy))
                cross.move(to: CGPoint(x: cx, y: cy - arm))
                cross.addLine(to: CGPoint(x: cx, y: cy + arm))
                layer.stroke(cross, with: .color(Color.white.opacity(0.55 * twinkle)), lineWidth: 1.0)
            }

            layer.fill(
                Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2.0, height: r * 2.0)),
                with: .color(TwilightPalette.warmLight.opacity(0.68 * twinkle))
            )
        }
    }
}

private func drawDriftingClouds(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    for cloud in TwilightCityLayout.clouds {
        let w = rect.width * cloud.widthRatio
        let h = rect.height * cloud.heightRatio
        let span = rect.width + w * 1.4
        let p = wrapUnit(time * cloud.speed + cloud.startOffset)
        let cx = rect.minX - w * 0.7 + CGFloat(p) * span
        let cy = rect.minY + rect.height * cloud.ny

        let baseRect = CGRect(x: cx - w * 0.5, y: cy - h * 0.28, width: w, height: h * 0.56)
        let midPuff = CGRect(x: cx - w * 0.28, y: cy - h * 0.62, width: w * 0.46, height: h * 0.72)
        let sidePuff = CGRect(x: cx + w * 0.04, y: cy - h * 0.46, width: w * 0.34, height: h * 0.58)

        let col = TwilightPalette.cloudPink.opacity(cloud.opacity)
        context.fill(Path(ellipseIn: baseRect), with: .color(col))
        context.fill(Path(ellipseIn: midPuff), with: .color(col))
        context.fill(Path(ellipseIn: sidePuff), with: .color(TwilightPalette.cloudLavender.opacity(cloud.opacity * 0.85)))
    }
}

private func drawBlimps(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    let blimpImage: Image = {
        if let liveUI = LiveAssetManager.shared.loadImage(named: "BlimpSprite", category: "backgrounds", fallbackAsset: "BlimpSprite") {
            return Image(uiImage: liveUI)
        }
        return Image("BlimpSprite")
    }()
    let resolvedBlimp = context.resolve(blimpImage)

    for blimp in TwilightCityLayout.blimps {
        let w = rect.width * blimp.widthRatio
        let h = w / TwilightCityLayout.blimpAspect
        let margin = w * 0.85
        let span = rect.width + margin * 2.0
        let p = wrapUnit(time * blimp.speed + blimp.startOffset)
        let cx: CGFloat = blimp.direction > 0.0
            ? (rect.minX - margin + CGFloat(p) * span)
            : (rect.maxX + margin - CGFloat(p) * span)
        let bob = CGFloat(sin(time * blimp.bobSpeed + blimp.startOffset * 6.0)) * rect.height * blimp.bobAmp
        let cy = rect.minY + rect.height * blimp.yBase + bob

        context.drawLayer { layer in
            layer.opacity = blimp.opacity
            layer.translateBy(x: cx, y: cy)
            if blimp.direction > 0.0 {
                layer.scaleBy(x: -1.0, y: 1.0)
            }

            let spriteRect = CGRect(x: -w * 0.5, y: -h * 0.5, width: w, height: h)
            layer.draw(resolvedBlimp, in: spriteRect)

            if blimp.hasCabinGlow {
                let glowPulse = 0.72 + 0.28 * sin(time * 2.6)
                let cabinCenter = CGPoint(x: -w * 0.04, y: h * 0.34)
                let rx = w * 0.14
                let ry = h * 0.16
                let grad = Gradient(stops: [
                    .init(color: TwilightPalette.warmLight.opacity(0.32 * glowPulse), location: 0.0),
                    .init(color: TwilightPalette.amber.opacity(0.10 * glowPulse), location: 0.55),
                    .init(color: Color.clear, location: 1.0)
                ])
                layer.fill(
                    Path(ellipseIn: CGRect(x: cabinCenter.x - rx, y: cabinCenter.y - ry, width: rx * 2.0, height: ry * 2.0)),
                    with: .radialGradient(grad, center: cabinCenter, startRadius: 0.0, endRadius: rx)
                )

                let blink = sin(time * 3.8 + blimp.startOffset * 5.0) > 0.35 ? 1.0 : 0.15
                let beaconPt = CGPoint(x: w * 0.36, y: -h * 0.33)
                let br = max(2.2, w * 0.018)
                let bGrad = Gradient(stops: [
                    .init(color: Color.white.opacity(0.9 * blink), location: 0.0),
                    .init(color: TwilightPalette.red.opacity(0.75 * blink), location: 0.4),
                    .init(color: Color.clear, location: 1.0)
                ])
                layer.fill(
                    Path(ellipseIn: CGRect(x: beaconPt.x - br * 2.2, y: beaconPt.y - br * 2.2, width: br * 4.4, height: br * 4.4)),
                    with: .radialGradient(bGrad, center: beaconPt, startRadius: 0.0, endRadius: br * 2.2)
                )
            }

            if blimp.hasPropeller {
                let spin = abs(sin(time * 22.0))
                let propH = h * (0.14 + 0.18 * CGFloat(spin))
                let propW = max(2.0, w * 0.018)
                let propRect = CGRect(x: w * 0.465 - propW * 0.5, y: -h * 0.05 - propH * 0.5, width: propW, height: propH)
                layer.fill(Path(ellipseIn: propRect), with: .color(Color.white.opacity(0.28)))
            }
        }
    }
}

private func drawHoverPods(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    let unit = rect.height / 672.0

    for pod in TwilightCityLayout.hoverPods {
        let u = unit * pod.scale
        let w: CGFloat = 28.0 * u
        let h: CGFloat = 10.5 * u
        let margin = w * 3.0
        let span = rect.width + margin * 2.0
        let p = wrapUnit(time * pod.speed + pod.phase)
        let cx: CGFloat = pod.direction > 0.0
            ? (rect.minX - margin + CGFloat(p) * span)
            : (rect.maxX + margin - CGFloat(p) * span)
        let bob = CGFloat(sin(time * 3.6 + pod.phase * 14.0)) * pod.hoverAmp * unit
        let cy = rect.minY + rect.height * pod.ny + bob
        let d = pod.direction

        let accent = pod.isMintAccent ? TwilightPalette.mint : TwilightPalette.warmLight
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            let rearX = cx - d * w * 0.46
            let tailEndX = rearX - d * (w * 1.45)
            var trail = Path()
            trail.move(to: CGPoint(x: rearX, y: cy - h * 0.22))
            trail.addLine(to: CGPoint(x: tailEndX, y: cy))
            trail.addLine(to: CGPoint(x: rearX, y: cy + h * 0.22))
            trail.closeSubpath()
            let tGrad = Gradient(stops: [
                .init(color: accent.opacity(0.65), location: 0.0),
                .init(color: accent.opacity(0.0), location: 1.0)
            ])
            layer.fill(trail, with: .linearGradient(tGrad, startPoint: CGPoint(x: rearX, y: cy), endPoint: CGPoint(x: tailEndX, y: cy)))

            let thrusterRect = CGRect(x: cx - w * 0.30, y: cy + h * 0.32, width: w * 0.60, height: h * 0.42)
            layer.fill(Path(ellipseIn: thrusterRect), with: .color(accent.opacity(0.32)))
        }

        var hull = Path()
        hull.move(to: CGPoint(x: cx - d * w * 0.48, y: cy + h * 0.12))
        hull.addLine(to: CGPoint(x: cx - d * w * 0.32, y: cy - h * 0.42))
        hull.addLine(to: CGPoint(x: cx + d * w * 0.16, y: cy - h * 0.45))
        hull.addLine(to: CGPoint(x: cx + d * w * 0.50, y: cy + h * 0.06))
        hull.addLine(to: CGPoint(x: cx + d * w * 0.36, y: cy + h * 0.44))
        hull.addLine(to: CGPoint(x: cx - d * w * 0.38, y: cy + h * 0.42))
        hull.closeSubpath()

        context.fill(hull, with: .color(Color(red: 92.0 / 255.0, green: 100.0 / 255.0, blue: 126.0 / 255.0)))
        context.stroke(hull, with: .color(TwilightPalette.outline), lineWidth: max(1.0, 1.3 * u))

        let winRect = CGRect(
            x: cx + (d > 0.0 ? -w * 0.12 : -w * 0.24),
            y: cy - h * 0.32,
            width: w * 0.36,
            height: h * 0.36
        )
        context.fill(Path(roundedRect: winRect, cornerRadius: h * 0.18), with: .color(TwilightPalette.mint.opacity(0.75)))

        let tailDot = CGRect(x: cx - d * w * 0.44 - 1.5 * u, y: cy - 1.2 * u, width: 3.0 * u, height: 2.6 * u)
        context.fill(Path(ellipseIn: tailDot), with: .color(TwilightPalette.red))
    }
}

private func drawHighwayCars(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    let unit = rect.height / 672.0

    for car in TwilightCityLayout.highwayCars {
        let u = unit * car.scale
        let w: CGFloat = 46.0 * u
        let h: CGFloat = 14.5 * u
        let margin = w * 2.0
        let span = rect.width + margin * 2.0
        let p = wrapUnit(time * car.speed + car.phase)
        let cx: CGFloat = car.direction > 0.0
            ? (rect.minX - margin + CGFloat(p) * span)
            : (rect.maxX + margin - CGFloat(p) * span)
        let baseY = rect.minY + rect.height * car.laneY
        let d = car.direction

        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            let noseX = cx + d * w * 0.48
            let beamLen = w * 1.35
            let beamEndX = noseX + d * beamLen
            var beam = Path()
            beam.move(to: CGPoint(x: noseX, y: baseY - h * 0.36))
            beam.addLine(to: CGPoint(x: beamEndX, y: baseY - h * 0.56))
            beam.addLine(to: CGPoint(x: beamEndX, y: baseY + h * 0.14))
            beam.addLine(to: CGPoint(x: noseX, y: baseY - h * 0.04))
            beam.closeSubpath()

            let headGrad = Gradient(stops: [
                .init(color: TwilightPalette.warmLight.opacity(0.62), location: 0.0),
                .init(color: TwilightPalette.warmLight.opacity(0.18), location: 0.45),
                .init(color: Color.clear, location: 1.0)
            ])
            layer.fill(beam, with: .linearGradient(headGrad, startPoint: CGPoint(x: noseX, y: baseY - h * 0.2), endPoint: CGPoint(x: beamEndX, y: baseY - h * 0.2)))

            let rearX = cx - d * w * 0.48
            let tailR = 6.5 * u
            let tGrad = Gradient(stops: [
                .init(color: TwilightPalette.red.opacity(0.55), location: 0.0),
                .init(color: Color.clear, location: 1.0)
            ])
            layer.fill(
                Path(ellipseIn: CGRect(x: rearX - tailR, y: baseY - h * 0.26 - tailR * 0.7, width: tailR * 2.0, height: tailR * 1.4)),
                with: .radialGradient(tGrad, center: CGPoint(x: rearX, y: baseY - h * 0.26), startRadius: 0.0, endRadius: tailR)
            )
        }

        context.fill(
            Path(ellipseIn: CGRect(x: cx - w * 0.48, y: baseY - h * 0.10, width: w * 0.96, height: h * 0.26)),
            with: .color(Color.black.opacity(0.32))
        )

        let bodyColor: Color
        switch car.styleIndex % 4 {
        case 0: bodyColor = Color(red: 138.0 / 255.0, green: 162.0 / 255.0, blue: 186.0 / 255.0)
        case 1: bodyColor = Color(red: 178.0 / 255.0, green: 170.0 / 255.0, blue: 188.0 / 255.0)
        case 2: bodyColor = Color(red: 112.0 / 255.0, green: 110.0 / 255.0, blue: 142.0 / 255.0)
        default: bodyColor = Color(red: 166.0 / 255.0, green: 132.0 / 255.0, blue: 148.0 / 255.0)
        }

        var body = Path()
        body.move(to: CGPoint(x: cx - d * w * 0.48, y: baseY - h * 0.12))
        body.addLine(to: CGPoint(x: cx - d * w * 0.46, y: baseY - h * 0.48))
        body.addLine(to: CGPoint(x: cx - d * w * 0.24, y: baseY - h * 0.56))
        body.addLine(to: CGPoint(x: cx - d * w * 0.10, y: baseY - h * 0.96))
        body.addLine(to: CGPoint(x: cx + d * w * 0.16, y: baseY - h * 0.96))
        body.addLine(to: CGPoint(x: cx + d * w * 0.30, y: baseY - h * 0.54))
        body.addLine(to: CGPoint(x: cx + d * w * 0.48, y: baseY - h * 0.42))
        body.addLine(to: CGPoint(x: cx + d * w * 0.50, y: baseY - h * 0.12))
        body.closeSubpath()

        context.fill(body, with: .color(bodyColor))
        context.stroke(body, with: .color(TwilightPalette.outline), lineWidth: max(1.0, 1.35 * u))

        var window = Path()
        window.move(to: CGPoint(x: cx - d * w * 0.16, y: baseY - h * 0.56))
        window.addLine(to: CGPoint(x: cx - d * w * 0.08, y: baseY - h * 0.86))
        window.addLine(to: CGPoint(x: cx + d * w * 0.13, y: baseY - h * 0.86))
        window.addLine(to: CGPoint(x: cx + d * w * 0.24, y: baseY - h * 0.56))
        window.closeSubpath()
        context.fill(window, with: .color(Color(red: 58.0 / 255.0, green: 62.0 / 255.0, blue: 86.0 / 255.0)))

        let wheelR = h * 0.22
        let wFrontX = cx + d * w * 0.28
        let wBackX = cx - d * w * 0.28
        for wx in [wBackX, wFrontX] {
            let wr = CGRect(x: wx - wheelR, y: baseY - wheelR * 1.4, width: wheelR * 2.0, height: wheelR * 2.0)
            context.fill(Path(ellipseIn: wr), with: .color(TwilightPalette.outline))
            let hubR = wheelR * 0.42
            context.fill(
                Path(ellipseIn: CGRect(x: wx - hubR, y: baseY - wheelR * 0.4 - hubR, width: hubR * 2.0, height: hubR * 2.0)),
                with: .color(Color(red: 160.0 / 255.0, green: 164.0 / 255.0, blue: 185.0 / 255.0))
            )
        }

        let hlRect = CGRect(x: cx + d * w * 0.45 - 1.5 * u, y: baseY - h * 0.38, width: 3.2 * u, height: 2.6 * u)
        context.fill(Path(ellipseIn: hlRect), with: .color(TwilightPalette.warmLight))
        let tlRect = CGRect(x: cx - d * w * 0.46 - 1.2 * u, y: baseY - h * 0.38, width: 2.6 * u, height: 2.6 * u)
        context.fill(Path(ellipseIn: tlRect), with: .color(TwilightPalette.red))
    }
}

private func drawStreetLampGlows(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    let unit = rect.height / 672.0
    context.drawLayer { layer in
        layer.blendMode = .plusLighter
        for lamp in TwilightCityLayout.streetLamps {
            let shimmer = 0.88 + 0.12 * sin(time * 2.2 + lamp.phase)
            let cx = rect.minX + rect.width * lamp.nx
            let cy = rect.minY + rect.height * lamp.ny
            let r = 18.0 * unit
            let grad = Gradient(stops: [
                .init(color: TwilightPalette.warmLight.opacity(0.42 * shimmer), location: 0.0),
                .init(color: TwilightPalette.amber.opacity(0.14 * shimmer), location: 0.45),
                .init(color: Color.clear, location: 1.0)
            ])
            layer.fill(
                Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2.0, height: r * 2.0)),
                with: .radialGradient(grad, center: CGPoint(x: cx, y: cy), startRadius: 0.0, endRadius: r)
            )
        }
    }
}

private func drawSpireBeacons(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    let unit = rect.height / 672.0
    context.drawLayer { layer in
        layer.blendMode = .plusLighter
        for beacon in TwilightCityLayout.spireBeacons {
            let pulse = 0.12 + 0.88 * pow(max(0.0, sin(time * 2.1 + beacon.phase)), 3.0)
            let cx = rect.minX + rect.width * beacon.nx
            let cy = rect.minY + rect.height * beacon.ny
            let r = 8.5 * unit * CGFloat(0.75 + 0.25 * pulse)
            let grad = Gradient(stops: [
                .init(color: Color.white.opacity(0.85 * pulse), location: 0.0),
                .init(color: TwilightPalette.red.opacity(0.72 * pulse), location: 0.3),
                .init(color: Color.clear, location: 1.0)
            ])
            layer.fill(
                Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2.0, height: r * 2.0)),
                with: .radialGradient(grad, center: CGPoint(x: cx, y: cy), startRadius: 0.0, endRadius: r)
            )
        }
    }
}
