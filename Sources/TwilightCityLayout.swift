import SwiftUI

struct TwinkleStar {
    let nx: CGFloat
    let ny: CGFloat
    let radius: CGFloat
    let speed: Double
    let phase: Double
    let isFourPoint: Bool
}

struct DriftingCloud {
    let ny: CGFloat
    let widthRatio: CGFloat
    let heightRatio: CGFloat
    let speed: Double
    let startOffset: Double
    let opacity: Double
}

struct BlimpSpec {
    let yBase: CGFloat
    let widthRatio: CGFloat
    let bobAmp: CGFloat
    let bobSpeed: Double
    let speed: Double
    let startOffset: Double
    let direction: CGFloat
    let opacity: Double
    let hasCabinGlow: Bool
    let hasPropeller: Bool
}

struct HoverPodSpec {
    let ny: CGFloat
    let speed: Double
    let phase: Double
    let direction: CGFloat
    let scale: CGFloat
    let hoverAmp: CGFloat
    let isMintAccent: Bool
}

struct HighwayCarSpec {
    let laneY: CGFloat
    let speed: Double
    let phase: Double
    let direction: CGFloat
    let scale: CGFloat
    let styleIndex: Int
}

struct StreetLampGlow {
    let nx: CGFloat
    let ny: CGFloat
    let phase: Double
}

struct SpireBeacon {
    let nx: CGFloat
    let ny: CGFloat
    let phase: Double
}

enum TwilightPalette {
    static let bg = Color(red: 12.0 / 255.0, green: 14.0 / 255.0, blue: 18.0 / 255.0)
    static let outline = Color(red: 36.0 / 255.0, green: 34.0 / 255.0, blue: 52.0 / 255.0)
    static let warmLight = Color(red: 255.0 / 255.0, green: 235.0 / 255.0, blue: 175.0 / 255.0)
    static let amber = Color(red: 248.0 / 255.0, green: 192.0 / 255.0, blue: 64.0 / 255.0)
    static let mint = Color(red: 130.0 / 255.0, green: 235.0 / 255.0, blue: 222.0 / 255.0)
    static let red = Color(red: 248.0 / 255.0, green: 82.0 / 255.0, blue: 94.0 / 255.0)
    static let cloudPink = Color(red: 174.0 / 255.0, green: 132.0 / 255.0, blue: 168.0 / 255.0)
    static let cloudLavender = Color(red: 132.0 / 255.0, green: 112.0 / 255.0, blue: 158.0 / 255.0)
}

enum TwilightCityLayout {
    static let imageAspect: CGFloat = 1456.0 / 672.0
    static let blimpAspect: CGFloat = 2.4043

    static func imageDrawRect(for canvasSize: CGSize) -> CGRect {
        let viewAspect = canvasSize.width / max(canvasSize.height, 1.0)
        if viewAspect > imageAspect {
            let w = canvasSize.width
            let h = w / imageAspect
            return CGRect(x: 0.0, y: (canvasSize.height - h) * 0.5, width: w, height: h)
        } else {
            let h = canvasSize.height
            let w = h * imageAspect
            return CGRect(x: (canvasSize.width - w) * 0.5, y: 0.0, width: w, height: h)
        }
    }

    static let blimps: [BlimpSpec] = [
        BlimpSpec(
            yBase: 0.215,
            widthRatio: 0.044,
            bobAmp: 0.005,
            bobSpeed: 0.85,
            speed: 0.011,
            startOffset: 0.24,
            direction: 1.0,
            opacity: 0.72,
            hasCabinGlow: false,
            hasPropeller: false
        ),
        BlimpSpec(
            yBase: 0.335,
            widthRatio: 0.155,
            bobAmp: 0.009,
            bobSpeed: 0.72,
            speed: 0.024,
            startOffset: 0.26,
            direction: -1.0,
            opacity: 1.0,
            hasCabinGlow: true,
            hasPropeller: true
        )
    ]

    static let clouds: [DriftingCloud] = [
        DriftingCloud(ny: 0.22, widthRatio: 0.19, heightRatio: 0.042, speed: 0.0055, startOffset: 0.10, opacity: 0.22),
        DriftingCloud(ny: 0.31, widthRatio: 0.24, heightRatio: 0.048, speed: 0.0040, startOffset: 0.52, opacity: 0.18),
        DriftingCloud(ny: 0.38, widthRatio: 0.21, heightRatio: 0.040, speed: 0.0068, startOffset: 0.82, opacity: 0.16),
        DriftingCloud(ny: 0.16, widthRatio: 0.16, heightRatio: 0.032, speed: 0.0035, startOffset: 0.35, opacity: 0.14)
    ]

    static let hoverPods: [HoverPodSpec] = [
        HoverPodSpec(ny: 0.615, speed: 0.075, phase: 0.12, direction: 1.0, scale: 0.72, hoverAmp: 2.2, isMintAccent: true),
        HoverPodSpec(ny: 0.665, speed: 0.095, phase: 0.64, direction: -1.0, scale: 0.88, hoverAmp: 2.6, isMintAccent: false),
        HoverPodSpec(ny: 0.715, speed: 0.118, phase: 0.34, direction: 1.0, scale: 1.05, hoverAmp: 3.0, isMintAccent: true),
        HoverPodSpec(ny: 0.742, speed: 0.105, phase: 0.78, direction: -1.0, scale: 1.15, hoverAmp: 2.8, isMintAccent: false),
        HoverPodSpec(ny: 0.575, speed: 0.062, phase: 0.48, direction: -1.0, scale: 0.62, hoverAmp: 1.8, isMintAccent: true)
    ]

    static let highwayCars: [HighwayCarSpec] = [
        HighwayCarSpec(laneY: 0.823, speed: 0.068, phase: 0.06, direction: -1.0, scale: 0.90, styleIndex: 0),
        HighwayCarSpec(laneY: 0.823, speed: 0.074, phase: 0.31, direction: -1.0, scale: 0.92, styleIndex: 2),
        HighwayCarSpec(laneY: 0.823, speed: 0.065, phase: 0.58, direction: -1.0, scale: 0.88, styleIndex: 1),
        HighwayCarSpec(laneY: 0.823, speed: 0.078, phase: 0.84, direction: -1.0, scale: 0.90, styleIndex: 3),

        HighwayCarSpec(laneY: 0.838, speed: 0.088, phase: 0.11, direction: 1.0, scale: 1.02, styleIndex: 1),
        HighwayCarSpec(laneY: 0.838, speed: 0.096, phase: 0.37, direction: 1.0, scale: 1.00, styleIndex: 0),
        HighwayCarSpec(laneY: 0.838, speed: 0.084, phase: 0.63, direction: 1.0, scale: 1.04, styleIndex: 3),
        HighwayCarSpec(laneY: 0.838, speed: 0.092, phase: 0.88, direction: 1.0, scale: 0.98, styleIndex: 2)
    ]

    static let stars: [TwinkleStar] = [
        TwinkleStar(nx: 0.142, ny: 0.1858, radius: 1.61, speed: 2.93, phase: 0.64, isFourPoint: true),
        TwinkleStar(nx: 0.2399, ny: 0.2163, radius: 1.67, speed: 2.79, phase: 3.44, isFourPoint: false),
        TwinkleStar(nx: 0.7167, ny: 0.2681, radius: 1.9, speed: 2.41, phase: 1.51, isFourPoint: false),
        TwinkleStar(nx: 0.6074, ny: 0.0643, radius: 1.98, speed: 2.15, phase: 5.12, isFourPoint: false),
        TwinkleStar(nx: 0.6741, ny: 0.2406, radius: 1.25, speed: 1.78, phase: 6.15, isFourPoint: false),
        TwinkleStar(nx: 0.9036, ny: 0.2796, radius: 2.2, speed: 2.28, phase: 0.48, isFourPoint: false),
        TwinkleStar(nx: 0.35, ny: 0.2028, radius: 1.35, speed: 2.17, phase: 5.5, isFourPoint: true),
        TwinkleStar(nx: 0.6917, ny: 0.209, radius: 1.03, speed: 2.65, phase: 2.28, isFourPoint: false),
        TwinkleStar(nx: 0.4269, ny: 0.1536, radius: 1.7, speed: 2.25, phase: 0.73, isFourPoint: false),
        TwinkleStar(nx: 0.506, ny: 0.2625, radius: 1.72, speed: 2.23, phase: 5.76, isFourPoint: false),
        TwinkleStar(nx: 0.2731, ny: 0.1602, radius: 2.11, speed: 2.21, phase: 3.25, isFourPoint: false),
        TwinkleStar(nx: 0.0539, ny: 0.0996, radius: 1.15, speed: 1.39, phase: 4.43, isFourPoint: false),
        TwinkleStar(nx: 0.8636, ny: 0.0618, radius: 1.75, speed: 2.19, phase: 3.03, isFourPoint: true),
        TwinkleStar(nx: 0.2452, ny: 0.3046, radius: 1.75, speed: 2.17, phase: 2.95, isFourPoint: false),
        TwinkleStar(nx: 0.9037, ny: 0.336, radius: 1.65, speed: 2.36, phase: 4.21, isFourPoint: false),
        TwinkleStar(nx: 0.3192, ny: 0.2779, radius: 1.6, speed: 2.21, phase: 5.55, isFourPoint: false),
        TwinkleStar(nx: 0.4371, ny: 0.1213, radius: 1.32, speed: 1.36, phase: 4.12, isFourPoint: false),
        TwinkleStar(nx: 0.5914, ny: 0.1721, radius: 1.63, speed: 2.23, phase: 5.79, isFourPoint: false),
        TwinkleStar(nx: 0.2745, ny: 0.1805, radius: 1.61, speed: 2.87, phase: 5.07, isFourPoint: true),
        TwinkleStar(nx: 0.5544, ny: 0.3113, radius: 2.0, speed: 1.9, phase: 5.76, isFourPoint: false),
        TwinkleStar(nx: 0.1225, ny: 0.2437, radius: 1.94, speed: 2.28, phase: 2.84, isFourPoint: false),
        TwinkleStar(nx: 0.9374, ny: 0.3299, radius: 2.01, speed: 2.21, phase: 0.4, isFourPoint: false),
        TwinkleStar(nx: 0.2805, ny: 0.1845, radius: 1.12, speed: 2.72, phase: 2.58, isFourPoint: false),
        TwinkleStar(nx: 0.4524, ny: 0.0344, radius: 1.0, speed: 2.4, phase: 5.85, isFourPoint: false),
        TwinkleStar(nx: 0.1081, ny: 0.2761, radius: 1.3, speed: 2.48, phase: 4.72, isFourPoint: true),
        TwinkleStar(nx: 0.929, ny: 0.2372, radius: 1.76, speed: 1.59, phase: 1.97, isFourPoint: false),
        TwinkleStar(nx: 0.5781, ny: 0.2686, radius: 2.14, speed: 2.23, phase: 4.52, isFourPoint: false),
        TwinkleStar(nx: 0.1568, ny: 0.0991, radius: 1.71, speed: 3.12, phase: 5.5, isFourPoint: false),
        TwinkleStar(nx: 0.5044, ny: 0.0562, radius: 1.8, speed: 3.08, phase: 4.92, isFourPoint: false),
        TwinkleStar(nx: 0.8901, ny: 0.1249, radius: 1.49, speed: 2.84, phase: 3.27, isFourPoint: false),
        TwinkleStar(nx: 0.2149, ny: 0.0344, radius: 1.13, speed: 2.99, phase: 0.32, isFourPoint: true),
        TwinkleStar(nx: 0.3562, ny: 0.1396, radius: 1.92, speed: 1.35, phase: 3.21, isFourPoint: false),
        TwinkleStar(nx: 0.3381, ny: 0.1241, radius: 1.39, speed: 1.53, phase: 5.96, isFourPoint: false),
        TwinkleStar(nx: 0.5673, ny: 0.2795, radius: 1.18, speed: 2.29, phase: 2.72, isFourPoint: false),
        TwinkleStar(nx: 0.3462, ny: 0.2154, radius: 1.81, speed: 1.43, phase: 2.51, isFourPoint: false),
        TwinkleStar(nx: 0.2138, ny: 0.3157, radius: 1.05, speed: 2.34, phase: 5.27, isFourPoint: false),
        TwinkleStar(nx: 0.4547, ny: 0.264, radius: 1.23, speed: 2.65, phase: 5.51, isFourPoint: true),
        TwinkleStar(nx: 0.1514, ny: 0.1943, radius: 1.94, speed: 2.28, phase: 6.01, isFourPoint: false),
        TwinkleStar(nx: 0.1808, ny: 0.2918, radius: 1.47, speed: 2.11, phase: 2.6, isFourPoint: false),
        TwinkleStar(nx: 0.1039, ny: 0.1245, radius: 1.41, speed: 1.8, phase: 3.12, isFourPoint: false),
        TwinkleStar(nx: 0.7634, ny: 0.1589, radius: 1.56, speed: 1.92, phase: 3.03, isFourPoint: false),
        TwinkleStar(nx: 0.1429, ny: 0.2769, radius: 1.96, speed: 2.85, phase: 5.32, isFourPoint: false)
    ]

    static let streetLamps: [StreetLampGlow] = [
        StreetLampGlow(nx: 0.1044, ny: 0.7396, phase: 0.0),
        StreetLampGlow(nx: 0.2321, ny: 0.744, phase: 0.65),
        StreetLampGlow(nx: 0.2837, ny: 0.7411, phase: 1.3),
        StreetLampGlow(nx: 0.3255, ny: 0.7396, phase: 1.95),
        StreetLampGlow(nx: 0.4224, ny: 0.7426, phase: 2.6),
        StreetLampGlow(nx: 0.5309, ny: 0.7426, phase: 3.25),
        StreetLampGlow(nx: 0.5783, ny: 0.7411, phase: 3.9),
        StreetLampGlow(nx: 0.7706, ny: 0.7411, phase: 4.55),
        StreetLampGlow(nx: 0.9121, ny: 0.7396, phase: 5.2)
    ]

    static let spireBeacons: [SpireBeacon] = [
        SpireBeacon(nx: 0.0584, ny: 0.5119, phase: 0.0),
        SpireBeacon(nx: 0.1346, ny: 0.5134, phase: 0.85),
        SpireBeacon(nx: 0.3379, ny: 0.4896, phase: 1.7),
        SpireBeacon(nx: 0.476, ny: 0.5253, phase: 2.55),
        SpireBeacon(nx: 0.5948, ny: 0.5164, phase: 3.4),
        SpireBeacon(nx: 0.7768, ny: 0.5119, phase: 4.25),
        SpireBeacon(nx: 0.8984, ny: 0.4449, phase: 5.1)
    ]
}
