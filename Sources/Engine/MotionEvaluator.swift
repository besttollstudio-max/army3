import Foundation

struct EvaluatedMotion {
    var offsetX: Double = 0
    var offsetY: Double = 0
    var extraRotationDeg: Double = 0
    var opacityMultiplier: Double = 1.0
    var scaleMultiplier: Double = 1.0
    var autoFlipX: Bool = false

    static let identity = EvaluatedMotion()
}

enum MotionEvaluator {
    static func evaluate(tween: TweenConfig?, time: Double, allowPreview: Bool) -> EvaluatedMotion {
        guard let tw = tween, allowPreview && tw.hasAnyMotion else {
            return .identity
        }

        var out = EvaluatedMotion()

        // 1. Bồng bềnh (smooth vertical sine bobbing)
        if tw.bobEnabled {
            out.offsetY += sin(time * tw.bobSpeed) * tw.bobAmplitude
        }

        // 2. Qua lại A <-> B (ping-pong with optional cosine ease-in-out & auto flip)
        if tw.pingPongEnabled {
            let dur = max(0.3, tw.moveDuration)
            let cycle = (time / dur).truncatingRemainder(dividingBy: 2.0)
            let normCycle = cycle < 0 ? cycle + 2.0 : cycle
            let headingBack = normCycle >= 1.0
            let u = headingBack ? (2.0 - normCycle) : normCycle
            let eased = tw.easeSmooth ? (0.5 - 0.5 * cos(u * .pi)) : u

            out.offsetX += tw.moveDX * eased
            out.offsetY += tw.moveDY * eased
            if tw.autoFlipOnReturn && headingBack {
                out.autoFlipX = true
            }
        }

        // 3. Xoay đều (continuous spin in degrees/sec)
        if tw.spinEnabled {
            out.extraRotationDeg = (time * tw.spinSpeedDeg).truncatingRemainder(dividingBy: 360.0)
        }

        // 4. Nhấp nháy / Thở (opacity + subtle scale breathing)
        if tw.pulseEnabled {
            let wave = 0.5 + 0.5 * sin(time * tw.pulseSpeed)
            let minA = max(0.05, min(0.98, tw.pulseMinOpacity))
            out.opacityMultiplier = minA + (1.0 - minA) * wave
            out.scaleMultiplier = 1.0 + tw.pulseScaleAmount * (wave - 0.5) * 2.0
        }

        return out
    }

    static func frameIndex(
        count: Int,
        fps: Double,
        loop: Bool,
        pingPong: Bool,
        time: Double
    ) -> Int {
        guard count > 1 else { return 0 }
        let safeFPS = max(0.5, min(60.0, fps))
        let raw = max(0, Int(time * safeFPS))

        if !loop {
            return min(count - 1, raw)
        }
        if pingPong && count >= 3 {
            let period = (count - 1) * 2
            let step = raw % period
            return step < count ? step : (period - step)
        }
        return raw % count
    }
}
