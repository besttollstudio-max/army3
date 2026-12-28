import Foundation
import CoreGraphics
import UIKit

final class TerrainBuffer {
    let width: Int
    let height: Int
    private var pixels: [UInt8]   // RGBA8888, row-major top-to-bottom
    private var cachedImage: CGImage?
    private var dirty: Bool = true
    let styleIndex: Int

    init(width: Int, height: Int, styleIndex: Int) {
        self.width = max(400, width)
        self.height = max(300, height)
        self.styleIndex = styleIndex
        self.pixels = [UInt8](repeating: 0, count: self.width * self.height * 4)
    }

    func loadOriginalMap(_ mapData: ArmyRawMapData, loader: ArmyAssetLoader) {
        clear()
        let bytesPerRow = width * 4
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue

        pixels.withUnsafeMutableBytes { rawBuf in
            guard let ptr = rawBuf.baseAddress else { return }
            guard let ctx = CGContext(
                data: ptr,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: bytesPerRow,
                space: colorSpace,
                bitmapInfo: bitmapInfo
            ) else { return }

            // Flip Y so y=0 is TOP of map (matching Army 3 coordinate system)
            ctx.translateBy(x: 0, y: CGFloat(height))
            ctx.scaleBy(x: 1, y: -1)
            ctx.interpolationQuality = .none

            var drewAny = false
            for brick in mapData.bricks {
                if let img = loader.brickImage(id: brick.id) {
                    // Decrypted brick PNGs are x4 resolution; logical size in dataMap is / 4
                    let logicalW = max(12, CGFloat(img.width) / 4.0)
                    let logicalH = max(12, CGFloat(img.height) / 4.0)
                    ctx.saveGState()
                    ctx.translateBy(x: CGFloat(brick.x), y: CGFloat(brick.y) + logicalH)
                    ctx.scaleBy(x: 1, y: -1)
                    ctx.draw(img, in: CGRect(x: 0, y: 0, width: logicalW, height: logicalH))
                    ctx.restoreGState()
                    drewAny = true
                } else {
                    // Fallback brick slab at exact map coordinate
                    ctx.setFillColor(UIColor(red: 0.25, green: 0.28, blue: 0.34, alpha: 1.0).cgColor)
                    ctx.fill(CGRect(x: CGFloat(brick.x), y: CGFloat(brick.y), width: 120, height: 28))
                    ctx.setFillColor(UIColor(red: 0.35, green: 0.42, blue: 0.50, alpha: 1.0).cgColor)
                    ctx.fill(CGRect(x: CGFloat(brick.x), y: CGFloat(brick.y), width: 120, height: 5))
                    drewAny = true
                }
            }

            if !drewAny {
                ctx.setFillColor(UIColor(red: 0.24, green: 0.29, blue: 0.35, alpha: 1.0).cgColor)
                ctx.fill(CGRect(x: 40, y: CGFloat(height - 140), width: CGFloat(width - 80), height: 140))
            }
        }
        dirty = true
    }

    func generateProcedural(styleIndex: Int) {
        clear()
        let bytesPerRow = width * 4
        let topColors: [(UInt8, UInt8, UInt8)] = [
            (92, 118, 138),   // 0: Steel bridge
            (196, 158, 92),   // 1: Sand dunes
            (72, 128, 96),    // 2: Night base
            (108, 146, 86),   // 3: Rock island
            (74, 158, 122)    // 4: Empty training ground
        ]
        let bodyColors: [(UInt8, UInt8, UInt8)] = [
            (46, 54, 66),
            (126, 94, 54),
            (38, 46, 56),
            (66, 72, 82),
            (40, 48, 60)
        ]
        let deepColors: [(UInt8, UInt8, UInt8)] = [
            (28, 32, 40),
            (84, 60, 36),
            (22, 26, 34),
            (40, 44, 52),
            (24, 28, 36)
        ]
        let s = max(0, min(4, styleIndex))
        let topC = topColors[s]
        let bodyC = bodyColors[s]
        let deepC = deepColors[s]

        for x in 0..<width {
            let nx = Double(x) / Double(width)
            let surfY: Int
            switch s {
            case 0: // Cầu Thép - two raised towers + flat steel deck + center gap dip
                let deck = 420.0 + sin(nx * .pi * 2.0) * 18.0
                if nx < 0.22 || nx > 0.78 {
                    surfY = Int(deck - 42.0)
                } else {
                    surfY = Int(deck + cos(nx * .pi * 6.0) * 12.0)
                }
            case 1: // Đồi Cát - rolling dunes
                surfY = Int(415.0 + sin(nx * .pi * 2.6 + 0.5) * 62.0 + cos(nx * .pi * 6.5) * 14.0)
            case 2: // Căn Cứ Đêm - stepped bunker platforms
                let step = Int(nx * 5.0)
                let heights = [410, 365, 435, 355, 415]
                surfY = heights[min(4, step)] + Int(sin(nx * .pi * 20.0) * 4.0)
            case 3: // Đảo Đá - two islands with chasm in middle
                if nx > 0.44 && nx < 0.56 {
                    surfY = height + 40 // open water pit
                } else {
                    surfY = Int(400.0 + sin(nx * .pi * 3.8) * 54.0 + cos(nx * .pi * 9.0) * 10.0)
                }
            default: // Sân Tập Trống - super clean flat range
                surfY = 440
            }

            if surfY >= height { continue }
            let startY = max(0, surfY)
            for y in startY..<height {
                let d = y - startY
                let offset = y * bytesPerRow + x * 4
                let checker = ((x / 8) + (y / 8)) % 2 == 0
                let jitter: Int = checker ? 6 : -5
                let base: (UInt8, UInt8, UInt8)
                if d < 10 {
                    base = topC
                } else if d < 64 {
                    base = bodyC
                } else {
                    base = deepC
                }
                pixels[offset] = UInt8(max(0, min(255, Int(base.0) + jitter)))
                pixels[offset + 1] = UInt8(max(0, min(255, Int(base.1) + jitter)))
                pixels[offset + 2] = UInt8(max(0, min(255, Int(base.2) + jitter)))
                pixels[offset + 3] = 255
            }
        }

        // Add floating steel platform on Cầu Thép & Căn Cứ Đêm for tactical high-ground
        if s == 0 || s == 2 {
            fillPlatform(x: width / 2 - 90, y: 278, w: 180, h: 24, top: topC, body: bodyC)
        }
        // Add target range pillar on Sân Tập Trống so players can test craters & jump onto ledge
        if s == 4 {
            fillPlatform(x: 490, y: 376, w: 150, h: 20, top: topC, body: bodyC)
            fillPlatform(x: 700, y: 318, w: 96, h: 122, top: (248, 192, 64), body: (68, 56, 38))
        }
        dirty = true
    }

    private func fillPlatform(x: Int, y: Int, w: Int, h: Int, top: (UInt8, UInt8, UInt8), body: (UInt8, UInt8, UInt8)) {
        let bytesPerRow = width * 4
        for py in max(0, y)..<min(height, y + h) {
            for px in max(0, x)..<min(width, x + w) {
                let off = py * bytesPerRow + px * 4
                let c = (py - y < 5) ? top : body
                pixels[off] = c.0
                pixels[off + 1] = c.1
                pixels[off + 2] = c.2
                pixels[off + 3] = 255
            }
        }
    }

    func clear() {
        for i in stride(from: 0, to: pixels.count, by: 1) {
            pixels[i] = 0
        }
        dirty = true
    }

    func isSolid(x: Int, y: Int) -> Bool {
        if x < 0 || x >= width || y < 0 || y >= height { return false }
        let idx = (y * width + x) * 4 + 3
        return pixels[idx] > 110
    }

    func findSpawnY(aroundX x: Int, fallbackY: Int) -> Double {
        let cx = max(0, min(width - 1, x))
        for y in 20..<height {
            if isSolid(x: cx, y: y) {
                return Double(y)
            }
        }
        return Double(fallbackY)
    }

    func carveCrater(cx: Int, cy: Int, radius: Int) {
        let r = max(8, radius)
        let scorchR = r + 6
        let minX = max(0, cx - scorchR)
        let maxX = min(width - 1, cx + scorchR)
        let minY = max(0, cy - scorchR)
        let maxY = min(height - 1, cy + scorchR)
        let r2 = r * r
        let sr2 = scorchR * scorchR
        let bytesPerRow = width * 4

        for y in minY...maxY {
            let dy = y - cy
            for x in minX...maxX {
                let dx = x - cx
                let dist2 = dx * dx + dy * dy
                let off = y * bytesPerRow + x * 4
                if dist2 <= r2 {
                    pixels[off] = 0
                    pixels[off + 1] = 0
                    pixels[off + 2] = 0
                    pixels[off + 3] = 0
                } else if dist2 <= sr2 && pixels[off + 3] > 110 {
                    // Scorched dark rim like Mobi Army crater
                    pixels[off] = UInt8(Double(pixels[off]) * 0.45)
                    pixels[off + 1] = UInt8(Double(pixels[off + 1]) * 0.42)
                    pixels[off + 2] = UInt8(Double(pixels[off + 2]) * 0.40)
                }
            }
        }
        dirty = true
    }

    func makeCGImage() -> CGImage? {
        if !dirty, let cached = cachedImage {
            return cached
        }
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        let data = Data(pixels)
        guard let provider = CGDataProvider(data: data as CFData) else { return nil }
        let cg = CGImage(
            width: width,
            height: height,
            bitsPerComponent: 8,
            bitsPerPixel: 32,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGBitmapInfo(rawValue: bitmapInfo),
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        )
        cachedImage = cg
        dirty = false
        return cg
    }
}
