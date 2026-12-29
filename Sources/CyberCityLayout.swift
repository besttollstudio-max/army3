import SwiftUI

struct TowerBeacon {
    let nx: CGFloat
    let ny: CGFloat
    let phase: Double
    let colorIndex: Int
}

struct HoloBillboard {
    let nx: CGFloat
    let ny: CGFloat
    let nw: CGFloat
    let nh: CGFloat
    let style: Int
    let phase: Double
}

struct SearchlightSpec {
    let originX: CGFloat
    let originY: CGFloat
    let baseAngle: Double
    let sweepRange: Double
    let speed: Double
    let phase: Double
    let widthFactor: CGFloat
    let color: Color
}

struct CyberBlimpSpec {
    let yBase: CGFloat
    let bobAmp: CGFloat
    let bobSpeed: Double
    let speed: Double
    let startOffset: Double
    let direction: CGFloat
    let scale: CGFloat
    let accentColor: Color
    let secondaryColor: Color
    let hasSpotlight: Bool
}

struct FlyingCarSpec {
    let laneY: CGFloat
    let speed: Double
    let phase: Double
    let direction: CGFloat
    let scale: CGFloat
    let hoverAmp: CGFloat
    let trailLength: CGFloat
    let accentColor: Color
    let isNear: Bool
}

struct RainDrop {
    let x: CGFloat
    let yOffset: CGFloat
    let speed: Double
    let length: CGFloat
    let alpha: Double
}

struct NeonMote {
    let x: CGFloat
    let y: CGFloat
    let speed: Double
    let size: CGFloat
    let phase: Double
    let colorIndex: Int
}

enum CyberPalette {
    static let bg = Color(red: 12.0 / 255.0, green: 14.0 / 255.0, blue: 18.0 / 255.0)
    static let cyan = Color(red: 86.0 / 255.0, green: 214.0 / 255.0, blue: 248.0 / 255.0)
    static let magenta = Color(red: 255.0 / 255.0, green: 59.0 / 255.0, blue: 154.0 / 255.0)
    static let amber = Color(red: 248.0 / 255.0, green: 192.0 / 255.0, blue: 64.0 / 255.0)
    static let green = Color(red: 64.0 / 255.0, green: 232.0 / 255.0, blue: 148.0 / 255.0)
    static let red = Color(red: 248.0 / 255.0, green: 82.0 / 255.0, blue: 94.0 / 255.0)

    static func accent(at index: Int) -> Color {
        switch index % 4 {
        case 0: return cyan
        case 1: return magenta
        case 2: return amber
        default: return green
        }
    }
}

enum CyberCityLayout {
    static let imageAspect: CGFloat = 2796.0 / 1290.0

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

    static let searchlights: [SearchlightSpec] = [
        SearchlightSpec(originX: 0.22, originY: 0.92, baseAngle: -0.30, sweepRange: 0.34, speed: 0.28, phase: 0.2, widthFactor: 0.11, color: CyberPalette.cyan),
        SearchlightSpec(originX: 0.48, originY: 0.95, baseAngle: 0.14, sweepRange: 0.40, speed: 0.22, phase: 1.9, widthFactor: 0.13, color: CyberPalette.magenta),
        SearchlightSpec(originX: 0.74, originY: 0.92, baseAngle: 0.26, sweepRange: 0.32, speed: 0.26, phase: 3.6, widthFactor: 0.10, color: CyberPalette.cyan),
        SearchlightSpec(originX: 0.60, originY: 0.96, baseAngle: -0.18, sweepRange: 0.28, speed: 0.19, phase: 5.1, widthFactor: 0.09, color: CyberPalette.amber)
    ]

    static let farBlimps: [CyberBlimpSpec] = [
        CyberBlimpSpec(
            yBase: 0.24, bobAmp: 0.010, bobSpeed: 0.8,
            speed: 0.022, startOffset: 0.18, direction: 1.0,
            scale: 0.58, accentColor: CyberPalette.magenta,
            secondaryColor: CyberPalette.cyan, hasSpotlight: true
        )
    ]

    static let nearBlimps: [CyberBlimpSpec] = [
        CyberBlimpSpec(
            yBase: 0.33, bobAmp: 0.013, bobSpeed: 0.65,
            speed: 0.034, startOffset: 0.68, direction: -1.0,
            scale: 1.05, accentColor: CyberPalette.cyan,
            secondaryColor: CyberPalette.magenta, hasSpotlight: true
        ),
        CyberBlimpSpec(
            yBase: 0.17, bobAmp: 0.008, bobSpeed: 0.95,
            speed: 0.018, startOffset: 0.42, direction: 1.0,
            scale: 0.44, accentColor: CyberPalette.amber,
            secondaryColor: CyberPalette.cyan, hasSpotlight: false
        )
    ]

    static let farTraffic: [FlyingCarSpec] = [
        FlyingCarSpec(laneY: 0.52, speed: 0.095, phase: 0.05, direction: 1.0, scale: 0.40, hoverAmp: 1.0, trailLength: 42.0, accentColor: CyberPalette.cyan, isNear: false),
        FlyingCarSpec(laneY: 0.535, speed: 0.110, phase: 0.48, direction: 1.0, scale: 0.38, hoverAmp: 1.0, trailLength: 46.0, accentColor: CyberPalette.cyan, isNear: false),
        FlyingCarSpec(laneY: 0.56, speed: 0.088, phase: 0.22, direction: -1.0, scale: 0.42, hoverAmp: 1.0, trailLength: 44.0, accentColor: CyberPalette.magenta, isNear: false),
        FlyingCarSpec(laneY: 0.575, speed: 0.105, phase: 0.74, direction: -1.0, scale: 0.36, hoverAmp: 1.0, trailLength: 38.0, accentColor: CyberPalette.amber, isNear: false),
        FlyingCarSpec(laneY: 0.62, speed: 0.125, phase: 0.16, direction: 1.0, scale: 0.46, hoverAmp: 1.2, trailLength: 52.0, accentColor: CyberPalette.cyan, isNear: false),
        FlyingCarSpec(laneY: 0.635, speed: 0.115, phase: 0.63, direction: 1.0, scale: 0.44, hoverAmp: 1.2, trailLength: 48.0, accentColor: CyberPalette.green, isNear: false),
        FlyingCarSpec(laneY: 0.665, speed: 0.130, phase: 0.35, direction: -1.0, scale: 0.48, hoverAmp: 1.2, trailLength: 54.0, accentColor: CyberPalette.magenta, isNear: false),
        FlyingCarSpec(laneY: 0.68, speed: 0.098, phase: 0.86, direction: -1.0, scale: 0.42, hoverAmp: 1.0, trailLength: 45.0, accentColor: CyberPalette.magenta, isNear: false)
    ]

    static let nearTraffic: [FlyingCarSpec] = [
        FlyingCarSpec(laneY: 0.50, speed: 0.16, phase: 0.12, direction: 1.0, scale: 0.76, hoverAmp: 2.2, trailLength: 88.0, accentColor: CyberPalette.cyan, isNear: true),
        FlyingCarSpec(laneY: 0.55, speed: 0.19, phase: 0.66, direction: -1.0, scale: 0.82, hoverAmp: 2.4, trailLength: 96.0, accentColor: CyberPalette.magenta, isNear: true),
        FlyingCarSpec(laneY: 0.61, speed: 0.145, phase: 0.38, direction: 1.0, scale: 0.88, hoverAmp: 2.6, trailLength: 92.0, accentColor: CyberPalette.amber, isNear: true),
        FlyingCarSpec(laneY: 0.69, speed: 0.22, phase: 0.82, direction: -1.0, scale: 0.96, hoverAmp: 2.8, trailLength: 112.0, accentColor: CyberPalette.cyan, isNear: true),
        FlyingCarSpec(laneY: 0.74, speed: 0.18, phase: 0.24, direction: 1.0, scale: 1.05, hoverAmp: 3.0, trailLength: 120.0, accentColor: CyberPalette.magenta, isNear: true),
        FlyingCarSpec(laneY: 0.81, speed: 0.31, phase: 0.04, direction: 1.0, scale: 1.28, hoverAmp: 3.4, trailLength: 175.0, accentColor: CyberPalette.cyan, isNear: true),
        FlyingCarSpec(laneY: 0.86, speed: 0.28, phase: 0.55, direction: -1.0, scale: 1.38, hoverAmp: 3.6, trailLength: 190.0, accentColor: CyberPalette.magenta, isNear: true)
    ]

    static let beacons: [TowerBeacon] = [
        TowerBeacon(nx: 0.04256, ny: 0.11705, phase: 0.0, colorIndex: 0),
        TowerBeacon(nx: 0.10479, ny: 0.23023, phase: 0.73, colorIndex: 1),
        TowerBeacon(nx: 0.22818, ny: 0.43566, phase: 1.46, colorIndex: 0),
        TowerBeacon(nx: 0.35443, ny: 0.57364, phase: 2.19, colorIndex: 2),
        TowerBeacon(nx: 0.6334, ny: 0.59535, phase: 2.92, colorIndex: 0),
        TowerBeacon(nx: 0.76824, ny: 0.38372, phase: 3.65, colorIndex: 2),
        TowerBeacon(nx: 0.84728, ny: 0.25039, phase: 4.38, colorIndex: 0),
        TowerBeacon(nx: 0.90343, ny: 0.17132, phase: 5.11, colorIndex: 1)
    ]

    static let billboards: [HoloBillboard] = [
        HoloBillboard(nx: 0.01109, ny: 0.29922, nw: 0.05293, nh: 0.06357, style: 0, phase: 0.0),
        HoloBillboard(nx: 0.08333, ny: 0.37829, nw: 0.05293, nh: 0.06357, style: 1, phase: 1.17),
        HoloBillboard(nx: 0.152, ny: 0.49457, nw: 0.04614, nh: 0.05581, style: 2, phase: 2.34),
        HoloBillboard(nx: 0.27182, ny: 0.69225, nw: 0.04614, nh: 0.05581, style: 3, phase: 3.51),
        HoloBillboard(nx: 0.47318, ny: 0.77597, nw: 0.05293, nh: 0.06357, style: 0, phase: 4.68),
        HoloBillboard(nx: 0.61195, ny: 0.73101, nw: 0.05293, nh: 0.06357, style: 1, phase: 5.85),
        HoloBillboard(nx: 0.74857, ny: 0.55659, nw: 0.04971, nh: 0.05969, style: 2, phase: 7.02),
        HoloBillboard(nx: 0.81581, ny: 0.42093, nw: 0.05293, nh: 0.06357, style: 3, phase: 8.19),
        HoloBillboard(nx: 0.88519, ny: 0.34961, nw: 0.04614, nh: 0.05581, style: 0, phase: 9.36)
    ]

    static let rainDrops: [RainDrop] = [
        RainDrop(x: 0.0371, yOffset: 0.2531, speed: 0.732, length: 20.0, alpha: 0.165),
        RainDrop(x: 0.513, yOffset: 0.7126, speed: 0.896, length: 20.6, alpha: 0.155),
        RainDrop(x: 0.7585, yOffset: 0.9808, speed: 0.596, length: 20.2, alpha: 0.09),
        RainDrop(x: 0.4441, yOffset: 0.7692, speed: 0.755, length: 22.3, alpha: 0.135),
        RainDrop(x: 0.8012, yOffset: 0.2473, speed: 0.891, length: 16.3, alpha: 0.103),
        RainDrop(x: 0.635, yOffset: 0.5269, speed: 0.71, length: 14.4, alpha: 0.149),
        RainDrop(x: 0.1245, yOffset: 0.3962, speed: 0.768, length: 19.2, alpha: 0.08),
        RainDrop(x: 0.9204, yOffset: 0.6319, speed: 0.453, length: 18.8, alpha: 0.181),
        RainDrop(x: 0.2787, yOffset: 0.4265, speed: 0.625, length: 20.0, alpha: 0.207),
        RainDrop(x: 0.2381, yOffset: 0.5166, speed: 0.801, length: 16.1, alpha: 0.082),
        RainDrop(x: 0.7334, yOffset: 0.2894, speed: 0.913, length: 12.8, alpha: 0.19),
        RainDrop(x: 0.8721, yOffset: 0.4398, speed: 0.908, length: 14.7, alpha: 0.188),
        RainDrop(x: 0.6437, yOffset: 0.0272, speed: 0.712, length: 14.0, alpha: 0.216),
        RainDrop(x: 0.3553, yOffset: 0.3784, speed: 0.897, length: 23.5, alpha: 0.215),
        RainDrop(x: 0.7435, yOffset: 0.2566, speed: 0.656, length: 19.2, alpha: 0.139),
        RainDrop(x: 0.9658, yOffset: 0.7342, speed: 0.535, length: 25.6, alpha: 0.109),
        RainDrop(x: 0.9758, yOffset: 0.1637, speed: 0.455, length: 18.7, alpha: 0.132),
        RainDrop(x: 0.2342, yOffset: 0.7117, speed: 0.48, length: 21.3, alpha: 0.094),
        RainDrop(x: 0.1105, yOffset: 0.8203, speed: 0.533, length: 18.7, alpha: 0.199),
        RainDrop(x: 0.3347, yOffset: 0.2325, speed: 0.57, length: 21.9, alpha: 0.15),
        RainDrop(x: 0.7122, yOffset: 0.726, speed: 0.724, length: 19.4, alpha: 0.108),
        RainDrop(x: 0.7935, yOffset: 0.5267, speed: 0.943, length: 24.2, alpha: 0.118),
        RainDrop(x: 0.588, yOffset: 0.5184, speed: 0.5, length: 20.6, alpha: 0.114),
        RainDrop(x: 0.2556, yOffset: 0.1361, speed: 0.774, length: 18.7, alpha: 0.139),
        RainDrop(x: 0.2965, yOffset: 0.3769, speed: 0.878, length: 25.8, alpha: 0.151),
        RainDrop(x: 0.26, yOffset: 0.6298, speed: 0.539, length: 12.4, alpha: 0.198),
        RainDrop(x: 0.2253, yOffset: 0.4622, speed: 0.823, length: 13.8, alpha: 0.098),
        RainDrop(x: 0.621, yOffset: 0.3475, speed: 0.948, length: 24.5, alpha: 0.137),
        RainDrop(x: 0.4392, yOffset: 0.4303, speed: 0.731, length: 22.0, alpha: 0.146),
        RainDrop(x: 0.2446, yOffset: 0.0128, speed: 0.897, length: 25.6, alpha: 0.125),
        RainDrop(x: 0.1744, yOffset: 0.2897, speed: 0.584, length: 24.8, alpha: 0.148),
        RainDrop(x: 0.5578, yOffset: 0.8366, speed: 0.904, length: 21.9, alpha: 0.205),
        RainDrop(x: 0.109, yOffset: 0.2066, speed: 0.649, length: 13.4, alpha: 0.183),
        RainDrop(x: 0.0198, yOffset: 0.753, speed: 0.881, length: 14.8, alpha: 0.145),
        RainDrop(x: 0.8382, yOffset: 0.6227, speed: 0.706, length: 14.7, alpha: 0.157),
        RainDrop(x: 0.007, yOffset: 0.9272, speed: 0.743, length: 15.8, alpha: 0.217),
        RainDrop(x: 0.9439, yOffset: 0.3793, speed: 0.751, length: 12.4, alpha: 0.188),
        RainDrop(x: 0.7701, yOffset: 0.88, speed: 0.666, length: 18.1, alpha: 0.135),
        RainDrop(x: 0.4159, yOffset: 0.8155, speed: 0.661, length: 17.8, alpha: 0.124),
        RainDrop(x: 0.5808, yOffset: 0.7429, speed: 0.891, length: 25.8, alpha: 0.213),
        RainDrop(x: 0.4318, yOffset: 0.3158, speed: 0.5, length: 24.6, alpha: 0.129),
        RainDrop(x: 0.8233, yOffset: 0.3052, speed: 0.81, length: 19.9, alpha: 0.13),
        RainDrop(x: 0.041, yOffset: 0.721, speed: 0.493, length: 24.4, alpha: 0.168),
        RainDrop(x: 0.7154, yOffset: 0.7277, speed: 0.755, length: 25.8, alpha: 0.095),
        RainDrop(x: 0.9484, yOffset: 0.4766, speed: 0.74, length: 19.4, alpha: 0.201),
        RainDrop(x: 0.3511, yOffset: 0.8466, speed: 0.655, length: 23.9, alpha: 0.122),
        RainDrop(x: 0.2475, yOffset: 0.7912, speed: 0.513, length: 21.3, alpha: 0.15),
        RainDrop(x: 0.0524, yOffset: 0.6657, speed: 0.763, length: 15.7, alpha: 0.11),
        RainDrop(x: 0.2775, yOffset: 0.8725, speed: 0.721, length: 19.2, alpha: 0.169),
        RainDrop(x: 0.4393, yOffset: 0.6676, speed: 0.658, length: 12.0, alpha: 0.148),
        RainDrop(x: 0.7127, yOffset: 0.9986, speed: 0.61, length: 19.1, alpha: 0.178),
        RainDrop(x: 0.4255, yOffset: 0.3452, speed: 0.563, length: 19.2, alpha: 0.086),
        RainDrop(x: 0.8279, yOffset: 0.5264, speed: 0.892, length: 16.8, alpha: 0.175),
        RainDrop(x: 0.5647, yOffset: 0.2253, speed: 0.932, length: 23.1, alpha: 0.131),
        RainDrop(x: 0.5134, yOffset: 0.3388, speed: 0.677, length: 25.3, alpha: 0.14),
        RainDrop(x: 0.6131, yOffset: 0.5333, speed: 0.633, length: 23.9, alpha: 0.192),
        RainDrop(x: 0.8098, yOffset: 0.9802, speed: 0.826, length: 22.6, alpha: 0.125),
        RainDrop(x: 0.6822, yOffset: 0.8028, speed: 0.518, length: 20.1, alpha: 0.205),
        RainDrop(x: 0.3166, yOffset: 0.635, speed: 0.757, length: 15.5, alpha: 0.192),
        RainDrop(x: 0.1877, yOffset: 0.5411, speed: 0.817, length: 17.2, alpha: 0.116),
        RainDrop(x: 0.0569, yOffset: 0.2904, speed: 0.894, length: 22.5, alpha: 0.111),
        RainDrop(x: 0.7207, yOffset: 0.2972, speed: 0.647, length: 17.6, alpha: 0.194),
        RainDrop(x: 0.8195, yOffset: 0.3326, speed: 0.585, length: 24.6, alpha: 0.161),
        RainDrop(x: 0.6724, yOffset: 0.2764, speed: 0.829, length: 17.8, alpha: 0.147),
        RainDrop(x: 0.1057, yOffset: 0.8044, speed: 0.83, length: 16.1, alpha: 0.092)
    ]

    static let neonMotes: [NeonMote] = [
        NeonMote(x: 0.2383, y: 0.8315, speed: 0.0151, size: 2.77, phase: 4.45, colorIndex: 0),
        NeonMote(x: 0.2176, y: 0.4376, speed: 0.0324, size: 2.77, phase: 5.51, colorIndex: 1),
        NeonMote(x: 0.1822, y: 0.2824, speed: 0.0216, size: 3.06, phase: 0.12, colorIndex: 2),
        NeonMote(x: 0.2108, y: 0.8103, speed: 0.0277, size: 3.46, phase: 4.67, colorIndex: 3),
        NeonMote(x: 0.689, y: 0.3329, speed: 0.0355, size: 3.17, phase: 4.6, colorIndex: 0),
        NeonMote(x: 0.1964, y: 0.3133, speed: 0.0348, size: 3.56, phase: 5.8, colorIndex: 1),
        NeonMote(x: 0.9659, y: 0.4509, speed: 0.02, size: 3.58, phase: 3.02, colorIndex: 2),
        NeonMote(x: 0.5888, y: 0.6363, speed: 0.0229, size: 1.62, phase: 2.79, colorIndex: 3),
        NeonMote(x: 0.2532, y: 0.2464, speed: 0.027, size: 3.31, phase: 2.86, colorIndex: 0),
        NeonMote(x: 0.2324, y: 0.8037, speed: 0.0238, size: 2.08, phase: 2.82, colorIndex: 1),
        NeonMote(x: 0.0469, y: 0.305, speed: 0.0276, size: 3.14, phase: 4.28, colorIndex: 2),
        NeonMote(x: 0.2818, y: 0.7349, speed: 0.0209, size: 2.87, phase: 5.74, colorIndex: 3),
        NeonMote(x: 0.4038, y: 0.4535, speed: 0.0185, size: 1.85, phase: 1.7, colorIndex: 0),
        NeonMote(x: 0.2488, y: 0.6931, speed: 0.0182, size: 2.08, phase: 0.61, colorIndex: 1),
        NeonMote(x: 0.3447, y: 0.45, speed: 0.0312, size: 3.15, phase: 0.11, colorIndex: 2),
        NeonMote(x: 0.1423, y: 0.744, speed: 0.0195, size: 3.59, phase: 3.49, colorIndex: 3),
        NeonMote(x: 0.8899, y: 0.555, speed: 0.0206, size: 3.29, phase: 3.96, colorIndex: 0),
        NeonMote(x: 0.3445, y: 0.9026, speed: 0.0201, size: 3.19, phase: 1.73, colorIndex: 1),
        NeonMote(x: 0.345, y: 0.7724, speed: 0.0217, size: 1.91, phase: 0.88, colorIndex: 2),
        NeonMote(x: 0.3747, y: 0.686, speed: 0.0323, size: 2.21, phase: 0.45, colorIndex: 3),
        NeonMote(x: 0.3534, y: 0.2026, speed: 0.0268, size: 3.18, phase: 2.93, colorIndex: 0),
        NeonMote(x: 0.6469, y: 0.4909, speed: 0.0265, size: 3.51, phase: 2.52, colorIndex: 1),
        NeonMote(x: 0.2711, y: 0.8102, speed: 0.0254, size: 2.02, phase: 5.56, colorIndex: 2),
        NeonMote(x: 0.4106, y: 0.2759, speed: 0.0344, size: 3.33, phase: 2.57, colorIndex: 3),
        NeonMote(x: 0.8127, y: 0.4332, speed: 0.025, size: 2.2, phase: 5.97, colorIndex: 0),
        NeonMote(x: 0.6194, y: 0.862, speed: 0.0352, size: 1.99, phase: 4.88, colorIndex: 1),
        NeonMote(x: 0.1728, y: 0.4044, speed: 0.0277, size: 3.11, phase: 4.4, colorIndex: 2),
        NeonMote(x: 0.295, y: 0.5361, speed: 0.0199, size: 3.46, phase: 3.84, colorIndex: 3),
        NeonMote(x: 0.8468, y: 0.4416, speed: 0.0149, size: 3.51, phase: 5.11, colorIndex: 0),
        NeonMote(x: 0.8778, y: 0.2016, speed: 0.0257, size: 1.94, phase: 1.12, colorIndex: 1),
        NeonMote(x: 0.6805, y: 0.216, speed: 0.0196, size: 3.31, phase: 3.42, colorIndex: 2),
        NeonMote(x: 0.4492, y: 0.8575, speed: 0.0301, size: 3.1, phase: 4.45, colorIndex: 3),
        NeonMote(x: 0.2285, y: 0.2217, speed: 0.017, size: 2.44, phase: 5.4, colorIndex: 0),
        NeonMote(x: 0.3429, y: 0.4158, speed: 0.016, size: 1.6, phase: 5.9, colorIndex: 1),
        NeonMote(x: 0.6776, y: 0.3058, speed: 0.0266, size: 3.4, phase: 0.66, colorIndex: 2),
        NeonMote(x: 0.6234, y: 0.5427, speed: 0.0138, size: 2.7, phase: 0.46, colorIndex: 3),
        NeonMote(x: 0.2512, y: 0.748, speed: 0.0247, size: 2.84, phase: 3.03, colorIndex: 0),
        NeonMote(x: 0.2824, y: 0.5418, speed: 0.0252, size: 2.72, phase: 1.83, colorIndex: 1)
    ]
}
