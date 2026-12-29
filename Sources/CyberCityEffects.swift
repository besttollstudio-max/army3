import SwiftUI
import Foundation

private func wrapUnit(_ value: Double) -> Double {
    let r = value.truncatingRemainder(dividingBy: 1.0)
    return r < 0.0 ? r + 1.0 : r
}

struct CyberFarEffectsCanvas: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let rect = CyberCityLayout.imageDrawRect(for: size)
                drawSearchlights(in: &context, rect: rect, time: t)
                drawTrafficList(CyberCityLayout.farTraffic, in: &context, size: size, time: t)
                for blimp in CyberCityLayout.farBlimps {
                    drawCyberBlimp(blimp, in: &context, size: size, time: t)
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct CyberNearEffectsCanvas: View {
    var body: some View {
        TimelineView(.animation) { timeline in
            let t = timeline.date.timeIntervalSinceReferenceDate
            Canvas { context, size in
                let rect = CyberCityLayout.imageDrawRect(for: size)
                drawHoloBillboards(in: &context, rect: rect, time: t)
                drawTowerBeacons(in: &context, rect: rect, time: t)
                for blimp in CyberCityLayout.nearBlimps {
                    drawCyberBlimp(blimp, in: &context, size: size, time: t)
                }
                drawTrafficList(CyberCityLayout.nearTraffic, in: &context, size: size, time: t)
                drawNeonMotes(in: &context, size: size, time: t)
                drawCyberRain(in: &context, size: size, time: t)
                drawEdgeVignette(in: &context, size: size)
            }
        }
        .allowsHitTesting(false)
    }
}

private func drawSearchlights(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    context.drawLayer { layer in
        layer.blendMode = .plusLighter
        let beamLen = max(rect.width, rect.height) * 1.15
        for spec in CyberCityLayout.searchlights {
            let ox = rect.minX + rect.width * spec.originX
            let oy = rect.minY + rect.height * spec.originY
            let angle = spec.baseAngle + sin(time * spec.speed + spec.phase) * spec.sweepRange
            let halfSpread = Double(spec.widthFactor) * 0.55

            let tipLeft = CGPoint(
                x: ox + CGFloat(sin(angle - halfSpread)) * beamLen,
                y: oy - CGFloat(cos(angle - halfSpread)) * beamLen
            )
            let tipRight = CGPoint(
                x: ox + CGFloat(sin(angle + halfSpread)) * beamLen,
                y: oy - CGFloat(cos(angle + halfSpread)) * beamLen
            )
            let tipCenter = CGPoint(
                x: ox + CGFloat(sin(angle)) * beamLen,
                y: oy - CGFloat(cos(angle)) * beamLen
            )

            var beam = Path()
            beam.move(to: CGPoint(x: ox - 6.0, y: oy))
            beam.addLine(to: tipLeft)
            beam.addLine(to: tipRight)
            beam.addLine(to: CGPoint(x: ox + 6.0, y: oy))
            beam.closeSubpath()

            let grad = Gradient(stops: [
                .init(color: spec.color.opacity(0.22), location: 0.0),
                .init(color: spec.color.opacity(0.08), location: 0.45),
                .init(color: spec.color.opacity(0.0), location: 1.0)
            ])
            layer.fill(beam, with: .linearGradient(grad, startPoint: CGPoint(x: ox, y: oy), endPoint: tipCenter))
        }
    }
}

private func drawCyberBlimp(_ spec: CyberBlimpSpec, in context: inout GraphicsContext, size: CGSize, time: Double) {
    let unitScale = min(size.height / 420.0, 1.35) * spec.scale
    let hullW: CGFloat = 136.0 * unitScale
    let hullH: CGFloat = 46.0 * unitScale

    let margin = hullW * 1.4
    let span = size.width + margin * 2.0
    let p = wrapUnit(time * spec.speed + spec.startOffset)
    let xPos: CGFloat = spec.direction > 0.0
        ? (-margin + CGFloat(p) * span)
        : (size.width + margin - CGFloat(p) * span)
    let yPos: CGFloat = size.height * spec.yBase + CGFloat(sin(time * spec.bobSpeed + spec.startOffset * 6.0)) * size.height * spec.bobAmp

    if spec.hasSpotlight {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            let sweep = CGFloat(sin(time * 0.9 + spec.startOffset * 5.0)) * hullW * 0.65
            let coneTop = CGPoint(x: xPos + spec.direction * hullW * 0.08, y: yPos + hullH * 0.62)
            let coneLen = size.height * (0.34 * spec.scale)
            let coneHalfW = hullW * 0.72
            let botCenter = CGPoint(x: coneTop.x + sweep, y: coneTop.y + coneLen)

            var cone = Path()
            cone.move(to: CGPoint(x: coneTop.x - 4.0 * unitScale, y: coneTop.y))
            cone.addLine(to: CGPoint(x: botCenter.x - coneHalfW, y: botCenter.y))
            cone.addLine(to: CGPoint(x: botCenter.x + coneHalfW, y: botCenter.y))
            cone.addLine(to: CGPoint(x: coneTop.x + 4.0 * unitScale, y: coneTop.y))
            cone.closeSubpath()

            let grad = Gradient(stops: [
                .init(color: spec.accentColor.opacity(0.24), location: 0.0),
                .init(color: spec.accentColor.opacity(0.07), location: 0.55),
                .init(color: spec.accentColor.opacity(0.0), location: 1.0)
            ])
            layer.fill(cone, with: .linearGradient(grad, startPoint: coneTop, endPoint: botCenter))
        }
    }

    context.drawLayer { layer in
        layer.blendMode = .plusLighter
        let flicker = 0.82 + 0.18 * sin(time * 24.0 + spec.startOffset * 10.0)
        let tailX = xPos - spec.direction * hullW * 0.52
        let plumeLen = hullW * 0.36 * CGFloat(flicker)
        let plumeRect = CGRect(
            x: spec.direction > 0.0 ? tailX - plumeLen : tailX,
            y: yPos - hullH * 0.14,
            width: plumeLen,
            height: hullH * 0.28
        )
        let pStart = CGPoint(x: tailX, y: yPos)
        let pEnd = CGPoint(x: tailX - spec.direction * plumeLen, y: yPos)
        let plumeGrad = Gradient(stops: [
            .init(color: Color.white.opacity(0.85), location: 0.0),
            .init(color: spec.accentColor.opacity(0.65), location: 0.35),
            .init(color: spec.accentColor.opacity(0.0), location: 1.0)
        ])
        layer.fill(Path(ellipseIn: plumeRect), with: .linearGradient(plumeGrad, startPoint: pStart, endPoint: pEnd))
    }

    let tailBaseX = xPos - spec.direction * hullW * 0.36
    let tailTipX = xPos - spec.direction * hullW * 0.54
    var topFin = Path()
    topFin.move(to: CGPoint(x: tailBaseX, y: yPos - hullH * 0.28))
    topFin.addLine(to: CGPoint(x: tailTipX, y: yPos - hullH * 0.68))
    topFin.addLine(to: CGPoint(x: tailTipX + spec.direction * hullW * 0.05, y: yPos - hullH * 0.16))
    topFin.closeSubpath()
    context.fill(topFin, with: .color(Color(red: 18.0 / 255.0, green: 24.0 / 255.0, blue: 42.0 / 255.0)))

    var botFin = Path()
    botFin.move(to: CGPoint(x: tailBaseX, y: yPos + hullH * 0.28))
    botFin.addLine(to: CGPoint(x: tailTipX, y: yPos + hullH * 0.64))
    botFin.addLine(to: CGPoint(x: tailTipX + spec.direction * hullW * 0.05, y: yPos + hullH * 0.16))
    botFin.closeSubpath()
    context.fill(botFin, with: .color(Color(red: 14.0 / 255.0, green: 18.0 / 255.0, blue: 34.0 / 255.0)))

    let gondolaW = hullW * 0.30
    let gondolaH = hullH * 0.24
    let gondolaRect = CGRect(
        x: xPos - gondolaW * 0.5 + spec.direction * hullW * 0.05,
        y: yPos + hullH * 0.44,
        width: gondolaW,
        height: gondolaH
    )
    context.fill(
        Path(roundedRect: gondolaRect, cornerRadius: 3.0 * unitScale),
        with: .color(Color(red: 16.0 / 255.0, green: 22.0 / 255.0, blue: 38.0 / 255.0))
    )

    let winCount = 4
    let winStep = gondolaW / CGFloat(winCount + 1)
    for i in 1...winCount {
        let wx = gondolaRect.minX + winStep * CGFloat(i) - 1.5 * unitScale
        let wy = gondolaRect.midY - 1.5 * unitScale
        context.fill(
            Path(CGRect(x: wx, y: wy, width: 3.0 * unitScale, height: 2.6 * unitScale)),
            with: .color(CyberPalette.amber.opacity(0.9))
        )
    }

    let hullRect = CGRect(x: xPos - hullW * 0.5, y: yPos - hullH * 0.5, width: hullW, height: hullH)
    let hullPath = Path(ellipseIn: hullRect)
    let hullGrad = Gradient(stops: [
        .init(color: Color(red: 46.0 / 255.0, green: 58.0 / 255.0, blue: 88.0 / 255.0), location: 0.0),
        .init(color: Color(red: 22.0 / 255.0, green: 28.0 / 255.0, blue: 48.0 / 255.0), location: 0.48),
        .init(color: Color(red: 11.0 / 255.0, green: 14.0 / 255.0, blue: 26.0 / 255.0), location: 1.0)
    ])
    context.fill(
        hullPath,
        with: .linearGradient(hullGrad, startPoint: CGPoint(x: xPos, y: hullRect.minY), endPoint: CGPoint(x: xPos, y: hullRect.maxY))
    )
    context.stroke(hullPath, with: .color(spec.accentColor.opacity(0.55)), lineWidth: max(1.0, 1.4 * unitScale))

    let screenW = hullW * 0.48
    let screenH = hullH * 0.34
    let screenRect = CGRect(x: xPos - screenW * 0.5, y: yPos - screenH * 0.5, width: screenW, height: screenH)
    context.fill(Path(roundedRect: screenRect, cornerRadius: 2.5 * unitScale), with: .color(Color.black.opacity(0.65)))

    let pulse = 0.72 + 0.28 * sin(time * 4.5 + spec.startOffset * 8.0)
    context.stroke(Path(roundedRect: screenRect, cornerRadius: 2.5 * unitScale), with: .color(spec.accentColor.opacity(pulse)), lineWidth: max(0.8, 1.2 * unitScale))

    let scrollPhase = wrapUnit(time * 0.55 + spec.startOffset)
    let barCount = 5
    for idx in 0..<barCount {
        let localP = wrapUnit(scrollPhase + Double(idx) / Double(barCount))
        let bx = screenRect.minX + 3.0 * unitScale + CGFloat(localP) * (screenW - 10.0 * unitScale)
        let bh = screenH * (idx % 2 == 0 ? 0.55 : 0.32)
        let barColor = idx % 2 == 0 ? spec.accentColor : spec.secondaryColor
        context.fill(
            Path(CGRect(x: bx, y: screenRect.midY - bh * 0.5, width: 4.0 * unitScale, height: bh)),
            with: .color(barColor.opacity(0.85 * pulse))
        )
    }

    let blink = sin(time * 5.2 + spec.startOffset * 4.0) > 0.2 ? 1.0 : 0.25
    let nosePt = CGPoint(x: xPos + spec.direction * hullW * 0.49, y: yPos)
    let navR = 2.6 * unitScale
    context.fill(
        Path(ellipseIn: CGRect(x: nosePt.x - navR, y: nosePt.y - navR, width: navR * 2.0, height: navR * 2.0)),
        with: .color(CyberPalette.red.opacity(blink))
    )
}

private func drawTrafficList(_ cars: [FlyingCarSpec], in context: inout GraphicsContext, size: CGSize, time: Double) {
    let baseUnit = min(size.height / 430.0, 1.35)

    for car in cars {
        let u = baseUnit * car.scale
        let bodyW: CGFloat = 24.0 * u
        let bodyH: CGFloat = 7.5 * u
        let trailLen: CGFloat = car.trailLength * baseUnit

        let margin = trailLen + bodyW * 2.0
        let span = size.width + margin * 2.0
        let p = wrapUnit(time * car.speed + car.phase)
        let x: CGFloat = car.direction > 0.0
            ? (-margin + CGFloat(p) * span)
            : (size.width + margin - CGFloat(p) * span)
        let hover = CGFloat(sin(time * 5.5 + car.phase * 18.0)) * car.hoverAmp
        let y: CGFloat = size.height * car.laneY + hover

        context.drawLayer { layer in
            layer.blendMode = .plusLighter

            let rearX = x - car.direction * bodyW * 0.44
            let tailEndX = rearX - car.direction * trailLen
            let ribbonH = max(1.4, bodyH * 0.36)

            var trailPath = Path()
            trailPath.move(to: CGPoint(x: rearX, y: y - ribbonH * 0.5))
            trailPath.addLine(to: CGPoint(x: tailEndX, y: y))
            trailPath.addLine(to: CGPoint(x: rearX, y: y + ribbonH * 0.5))
            trailPath.closeSubpath()

            let tailGrad = Gradient(stops: [
                .init(color: Color.white.opacity(car.isNear ? 0.90 : 0.65), location: 0.0),
                .init(color: car.accentColor.opacity(car.isNear ? 0.80 : 0.55), location: 0.22),
                .init(color: car.accentColor.opacity(0.0), location: 1.0)
            ])
            layer.fill(
                trailPath,
                with: .linearGradient(tailGrad, startPoint: CGPoint(x: rearX, y: y), endPoint: CGPoint(x: tailEndX, y: y))
            )

            let noseX = x + car.direction * bodyW * 0.50
            let beamLen = bodyW * (car.isNear ? 2.4 : 1.5)
            let beamTipX = noseX + car.direction * beamLen
            var headBeam = Path()
            headBeam.move(to: CGPoint(x: noseX, y: y - bodyH * 0.14))
            headBeam.addLine(to: CGPoint(x: beamTipX, y: y - bodyH * 0.72))
            headBeam.addLine(to: CGPoint(x: beamTipX, y: y + bodyH * 0.95))
            headBeam.addLine(to: CGPoint(x: noseX, y: y + bodyH * 0.22))
            headBeam.closeSubpath()

            let headGrad = Gradient(stops: [
                .init(color: Color.white.opacity(car.isNear ? 0.42 : 0.24), location: 0.0),
                .init(color: CyberPalette.cyan.opacity(car.isNear ? 0.14 : 0.06), location: 0.45),
                .init(color: CyberPalette.cyan.opacity(0.0), location: 1.0)
            ])
            layer.fill(
                headBeam,
                with: .linearGradient(headGrad, startPoint: CGPoint(x: noseX, y: y), endPoint: CGPoint(x: beamTipX, y: y))
            )

            if car.isNear {
                let glowRect = CGRect(x: x - bodyW * 0.36, y: y + bodyH * 0.28, width: bodyW * 0.72, height: bodyH * 0.52)
                layer.fill(Path(ellipseIn: glowRect), with: .color(car.accentColor.opacity(0.35)))
            }
        }

        if car.isNear {
            var hull = Path()
            let d = car.direction
            hull.move(to: CGPoint(x: x - d * bodyW * 0.50, y: y + bodyH * 0.28))
            hull.addLine(to: CGPoint(x: x - d * bodyW * 0.42, y: y - bodyH * 0.26))
            hull.addLine(to: CGPoint(x: x - d * bodyW * 0.08, y: y - bodyH * 0.54))
            hull.addLine(to: CGPoint(x: x + d * bodyW * 0.24, y: y - bodyH * 0.38))
            hull.addLine(to: CGPoint(x: x + d * bodyW * 0.52, y: y + bodyH * 0.06))
            hull.addLine(to: CGPoint(x: x + d * bodyW * 0.46, y: y + bodyH * 0.38))
            hull.addLine(to: CGPoint(x: x - d * bodyW * 0.44, y: y + bodyH * 0.40))
            hull.closeSubpath()

            context.fill(hull, with: .color(Color(red: 14.0 / 255.0, green: 18.0 / 255.0, blue: 32.0 / 255.0)))
            context.stroke(hull, with: .color(car.accentColor.opacity(0.65)), lineWidth: max(0.7, 0.9 * u))

            var canopy = Path()
            canopy.move(to: CGPoint(x: x - d * bodyW * 0.16, y: y - bodyH * 0.16))
            canopy.addLine(to: CGPoint(x: x - d * bodyW * 0.05, y: y - bodyH * 0.44))
            canopy.addLine(to: CGPoint(x: x + d * bodyW * 0.20, y: y - bodyH * 0.30))
            canopy.addLine(to: CGPoint(x: x + d * bodyW * 0.18, y: y - bodyH * 0.10))
            canopy.closeSubpath()
            context.fill(canopy, with: .color(CyberPalette.cyan.opacity(0.65)))
        } else {
            let dotW = max(3.5, bodyW * 0.62)
            let dotH = max(1.8, bodyH * 0.50)
            context.fill(
                Path(roundedRect: CGRect(x: x - dotW * 0.5, y: y - dotH * 0.5, width: dotW, height: dotH), cornerRadius: dotH * 0.5),
                with: .color(Color.white.opacity(0.85))
            )
        }
    }
}

private func drawHoloBillboards(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    context.drawLayer { layer in
        layer.blendMode = .plusLighter

        for bb in CyberCityLayout.billboards {
            let frame = CGRect(
                x: rect.minX + rect.width * bb.nx,
                y: rect.minY + rect.height * bb.ny,
                width: rect.width * bb.nw,
                height: rect.height * bb.nh
            )

            let flickerWave = sin(time * 13.0 + bb.phase * 7.0) * sin(time * 3.1 + bb.phase)
            let brightness: Double = flickerWave < -0.82 ? 0.38 : (0.80 + 0.20 * sin(time * 2.4 + bb.phase))
            let primary = CyberPalette.accent(at: bb.style)
            let secondary = CyberPalette.accent(at: bb.style + 1)

            layer.fill(
                Path(roundedRect: frame, cornerRadius: 2.0),
                with: .color(primary.opacity(0.18 * brightness))
            )
            layer.stroke(
                Path(roundedRect: frame, cornerRadius: 2.0),
                with: .color(primary.opacity(0.82 * brightness)),
                lineWidth: 1.4
            )

            let scanP = CGFloat(wrapUnit(time * 0.45 + bb.phase))
            let scanY = frame.minY + frame.height * scanP
            layer.fill(
                Path(CGRect(x: frame.minX + 1.0, y: scanY, width: max(1.0, frame.width - 2.0), height: 2.0)),
                with: .color(Color.white.opacity(0.50 * brightness))
            )

            switch bb.style % 4 {
            case 0:
                let r = min(frame.width, frame.height) * 0.28
                let center = CGPoint(x: frame.minX + frame.width * 0.32, y: frame.midY)
                layer.stroke(
                    Path(ellipseIn: CGRect(x: center.x - r, y: center.y - r, width: r * 2.0, height: r * 2.0)),
                    with: .color(secondary.opacity(0.85 * brightness)),
                    lineWidth: 1.2
                )
                for row in 0..<3 {
                    let barW = frame.width * (0.28 + 0.14 * CGFloat(sin(time * 3.0 + Double(row) + bb.phase) * 0.5 + 0.5))
                    let by = frame.minY + frame.height * (0.26 + CGFloat(row) * 0.22)
                    layer.fill(
                        Path(CGRect(x: frame.minX + frame.width * 0.56, y: by, width: barW, height: 2.6)),
                        with: .color(primary.opacity(0.85 * brightness))
                    )
                }
            case 1:
                let cols = 6
                let step = (frame.width - 10.0) / CGFloat(cols)
                for c in 0..<cols {
                    let level = 0.25 + 0.65 * (sin(time * 4.2 + Double(c) * 0.9 + bb.phase) * 0.5 + 0.5)
                    let bh = (frame.height - 8.0) * CGFloat(level)
                    let bx = frame.minX + 5.0 + CGFloat(c) * step
                    let col = c % 2 == 0 ? primary : secondary
                    layer.fill(
                        Path(CGRect(x: bx, y: frame.maxY - 4.0 - bh, width: max(2.0, step * 0.6), height: bh)),
                        with: .color(col.opacity(0.78 * brightness))
                    )
                }
            case 2:
                let cx = frame.midX
                let cy = frame.midY
                let sz = min(frame.width, frame.height) * 0.34
                var diamond = Path()
                diamond.move(to: CGPoint(x: cx, y: cy - sz))
                diamond.addLine(to: CGPoint(x: cx + sz * 1.2, y: cy))
                diamond.addLine(to: CGPoint(x: cx, y: cy + sz))
                diamond.addLine(to: CGPoint(x: cx - sz * 1.2, y: cy))
                diamond.closeSubpath()
                layer.stroke(diamond, with: .color(primary.opacity(0.9 * brightness)), lineWidth: 1.5)
                layer.fill(
                    Path(CGRect(x: cx - sz * 0.45, y: cy - 1.5, width: sz * 0.9, height: 3.0)),
                    with: .color(secondary.opacity(0.9 * brightness))
                )
            default:
                for row in 0..<3 {
                    let frac = CGFloat(wrapUnit(time * 0.35 + Double(row) * 0.31 + bb.phase))
                    let by = frame.minY + frame.height * (0.22 + CGFloat(row) * 0.26)
                    let bw = frame.width * 0.45
                    let bx = frame.minX + 3.0 + frac * max(1.0, frame.width - bw - 6.0)
                    layer.fill(
                        Path(CGRect(x: bx, y: by, width: bw, height: 3.0)),
                        with: .color((row == 1 ? secondary : primary).opacity(0.85 * brightness))
                    )
                }
            }
        }
    }
}

private func drawTowerBeacons(in context: inout GraphicsContext, rect: CGRect, time: Double) {
    context.drawLayer { layer in
        layer.blendMode = .plusLighter
        for beacon in CyberCityLayout.beacons {
            let pulse = 0.20 + 0.80 * pow(max(0.0, sin(time * 2.6 + beacon.phase)), 3.0)
            let cx = rect.minX + rect.width * beacon.nx
            let cy = rect.minY + rect.height * beacon.ny
            let col: Color = beacon.colorIndex == 0 ? CyberPalette.red : (beacon.colorIndex == 1 ? CyberPalette.cyan : CyberPalette.amber)

            let haloR: CGFloat = 11.0 * CGFloat(0.65 + 0.35 * pulse)
            let haloGrad = Gradient(stops: [
                .init(color: Color.white.opacity(0.9 * pulse), location: 0.0),
                .init(color: col.opacity(0.75 * pulse), location: 0.25),
                .init(color: col.opacity(0.0), location: 1.0)
            ])
            layer.fill(
                Path(ellipseIn: CGRect(x: cx - haloR, y: cy - haloR, width: haloR * 2.0, height: haloR * 2.0)),
                with: .radialGradient(haloGrad, center: CGPoint(x: cx, y: cy), startRadius: 0.0, endRadius: haloR)
            )
        }
    }
}

private func drawNeonMotes(in context: inout GraphicsContext, size: CGSize, time: Double) {
    context.drawLayer { layer in
        layer.blendMode = .plusLighter
        for mote in CyberCityLayout.neonMotes {
            let yP = wrapUnit(Double(mote.y) - time * mote.speed)
            let xDrift = sin(time * 0.9 + mote.phase) * 14.0
            let px = size.width * mote.x + CGFloat(xDrift)
            let py = size.height * CGFloat(yP)
            let twinkle = 0.35 + 0.65 * (sin(time * 3.0 + mote.phase) * 0.5 + 0.5)
            let col = CyberPalette.accent(at: mote.colorIndex)
            let r = mote.size
            layer.fill(
                Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)),
                with: .color(col.opacity(0.45 * twinkle))
            )
        }
    }
}

private func drawCyberRain(in context: inout GraphicsContext, size: CGSize, time: Double) {
    let slantX: CGFloat = -4.5
    for drop in CyberCityLayout.rainDrops {
        let p = wrapUnit(Double(drop.yOffset) + time * drop.speed)
        let x0 = size.width * drop.x + CGFloat(p) * slantX * 12.0
        let wrappedX = x0 < 0.0 ? x0 + size.width : x0
        let y0 = -drop.length + CGFloat(p) * (size.height + drop.length * 2.0)

        var streak = Path()
        streak.move(to: CGPoint(x: wrappedX, y: y0))
        streak.addLine(to: CGPoint(x: wrappedX + slantX, y: y0 + drop.length))
        context.stroke(
            streak,
            with: .color(CyberPalette.cyan.opacity(drop.alpha)),
            lineWidth: 0.9
        )
    }
}

private func drawEdgeVignette(in context: inout GraphicsContext, size: CGSize) {
    let center = CGPoint(x: size.width * 0.5, y: size.height * 0.5)
    let outerR = hypot(size.width, size.height) * 0.58
    let vig = Gradient(stops: [
        .init(color: Color.clear, location: 0.58),
        .init(color: Color.black.opacity(0.36), location: 1.0)
    ])
    context.fill(
        Path(CGRect(origin: .zero, size: size)),
        with: .radialGradient(vig, center: center, startRadius: outerR * 0.45, endRadius: outerR)
    )
}
