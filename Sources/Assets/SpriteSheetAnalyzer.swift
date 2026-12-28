import Foundation
import CoreGraphics

enum SpriteSheetAnalyzer {
    // MARK: - Auto-detect Sprite Sheet rows/cols via alpha-channel projection
    static func detectGrid(image: CGImage) -> SpriteSheetConfig {
        let imgW = image.width
        let imgH = image.height
        guard imgW >= 24 && imgH >= 24 else {
            return SpriteSheetConfig(enabled: false, columns: 1, rows: 1, frameCount: 1)
        }

        // Downscale into compact RGBA8888 buffer (max 384px side) for fast scanning
        let maxSide = 384.0
        let scale = min(1.0, maxSide / Double(max(imgW, imgH)))
        let sw = max(16, Int((Double(imgW) * scale).rounded()))
        let sh = max(16, Int((Double(imgH) * scale).rounded()))

        var pixels = [UInt8](repeating: 0, count: sw * sh * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()
        let bitmapInfo = CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue

        let drewOK = pixels.withUnsafeMutableBytes { rawBuf -> Bool in
            guard let ptr = rawBuf.baseAddress,
                  let ctx = CGContext(
                    data: ptr,
                    width: sw,
                    height: sh,
                    bitsPerComponent: 8,
                    bytesPerRow: sw * 4,
                    space: colorSpace,
                    bitmapInfo: bitmapInfo
                  ) else {
                return false
            }
            ctx.interpolationQuality = .low
            ctx.draw(image, in: CGRect(x: 0, y: 0, width: sw, height: sh))
            return true
        }

        guard drewOK else {
            return fallbackByAspectRatio(width: imgW, height: imgH)
        }

        // Compute row & col opaque pixel density (alpha > 20)
        var rowDensity = [Double](repeating: 0, count: sh)
        var colDensity = [Double](repeating: 0, count: sw)
        var totalOpaque = 0

        for y in 0..<sh {
            let rowOff = y * sw * 4
            var rCount = 0
            for x in 0..<sw {
                let a = pixels[rowOff + x * 4 + 3]
                if a > 20 {
                    rCount += 1
                    colDensity[x] += 1
                    totalOpaque += 1
                }
            }
            rowDensity[y] = Double(rCount) / Double(sw)
        }
        for x in 0..<sw {
            colDensity[x] /= Double(sh)
        }

        // Fully opaque (no transparent gaps) -> aspect ratio heuristic
        let fillRatio = Double(totalOpaque) / Double(sw * sh)
        if fillRatio > 0.96 {
            return fallbackByAspectRatio(width: imgW, height: imgH)
        }

        // Count distinct contiguous horizontal & vertical content islands (runs)
        let hBands = countContentBands(density: rowDensity, threshold: 0.015, minBandLen: max(4, sh / 24))
        let vBands = countContentBands(density: colDensity, threshold: 0.015, minBandLen: max(4, sw / 24))

        if (hBands >= 2 && hBands <= 16) || (vBands >= 2 && vBands <= 16) {
            let rows = (hBands >= 2 && hBands <= 16) ? hBands : 1
            let cols = (vBands >= 2 && vBands <= 16) ? vBands : 1
            let cw = Double(imgW) / Double(cols)
            let ch = Double(imgH) / Double(rows)
            let cellAspect = cw / max(1.0, ch)
            if cw >= 12 && ch >= 12 && cellAspect >= 0.30 && cellAspect <= 3.3 {
                let nonEmpty = countNonEmptyCells(pixels: pixels, sw: sw, sh: sh, cols: cols, rows: rows)
                if nonEmpty >= 2 {
                    return SpriteSheetConfig(
                        enabled: true,
                        columns: cols,
                        rows: rows,
                        frameCount: nonEmpty,
                        fps: 8.0,
                        loop: true,
                        pingPong: false,
                        previewFrame: 0,
                        animateInEditor: true
                    )
                }
            }
        }

        // Candidate grid scoring (checks clean cut lines + square-ish cells)
        var bestScore = -1.0
        var bestCols = 1
        var bestRows = 1
        var bestFrames = 1

        let aspect = Double(imgH) / Double(max(1, imgW))
        let maxR = min(12, max(2, Int((aspect * 2.2).rounded(.up))))
        let maxC = min(12, max(2, Int(((1.0 / max(0.1, aspect)) * 2.2).rounded(.up))))

        for r in 1...maxR {
            for c in 1...maxC {
                if r == 1 && c == 1 { continue }
                let cw = Double(imgW) / Double(c)
                let ch = Double(imgH) / Double(r)
                if cw < 14 || ch < 14 { continue }
                let cellAspect = cw / max(1.0, ch)
                if cellAspect < 0.42 || cellAspect > 2.35 { continue }

                // Score how empty the interior grid cut lines are
                var linePenalty = 0.0
                var cuts = 0
                if r > 1 {
                    for i in 1..<r {
                        let py = min(sh - 1, max(0, Int((Double(i) * Double(sh) / Double(r)).rounded())))
                        linePenalty += rowDensity[py]
                        cuts += 1
                    }
                }
                if c > 1 {
                    for i in 1..<c {
                        let px = min(sw - 1, max(0, Int((Double(i) * Double(sw) / Double(c)).rounded())))
                        linePenalty += colDensity[px]
                        cuts += 1
                    }
                }
                let avgCutDensity = cuts > 0 ? (linePenalty / Double(cuts)) : 1.0
                let squareness = 1.0 - min(1.0, abs(log(cellAspect)))
                let stripBonus = (r == 1 || c == 1) ? 0.12 : 0.0
                let score = (1.0 - avgCutDensity * 2.2) * 0.72 + squareness * 0.28 + stripBonus

                if score > bestScore {
                    let nonEmpty = countNonEmptyCells(pixels: pixels, sw: sw, sh: sh, cols: c, rows: r)
                    if nonEmpty >= 2 {
                        bestScore = score
                        bestCols = c
                        bestRows = r
                        bestFrames = nonEmpty
                    }
                }
            }
        }

        if bestScore > 0.35 && (bestCols > 1 || bestRows > 1) {
            return SpriteSheetConfig(
                enabled: true,
                columns: bestCols,
                rows: bestRows,
                frameCount: bestFrames,
                fps: 8.0,
                loop: true,
                pingPong: false,
                previewFrame: 0,
                animateInEditor: true
            )
        }

        return fallbackByAspectRatio(width: imgW, height: imgH)
    }

    private static func fallbackByAspectRatio(width: Int, height: Int) -> SpriteSheetConfig {
        let ratio = Double(height) / Double(max(1, width))
        if ratio >= 1.75 {
            let rows = max(2, min(12, Int(ratio.rounded())))
            return SpriteSheetConfig(enabled: true, columns: 1, rows: rows, frameCount: rows, fps: 8.0, loop: true, pingPong: false, previewFrame: 0, animateInEditor: true)
        }
        let invRatio = Double(width) / Double(max(1, height))
        if invRatio >= 1.75 {
            let cols = max(2, min(12, Int(invRatio.rounded())))
            return SpriteSheetConfig(enabled: true, columns: cols, rows: 1, frameCount: cols, fps: 8.0, loop: true, pingPong: false, previewFrame: 0, animateInEditor: true)
        }
        return SpriteSheetConfig(enabled: false, columns: 1, rows: 1, frameCount: 1, fps: 8.0, loop: true, pingPong: false, previewFrame: 0, animateInEditor: true)
    }

    private static func countContentBands(density: [Double], threshold: Double, minBandLen: Int) -> Int {
        var bands = 0
        var inBand = false
        var len = 0
        for d in density {
            if d > threshold {
                if !inBand { inBand = true; len = 1 } else { len += 1 }
            } else if inBand {
                if len >= minBandLen { bands += 1 }
                inBand = false
                len = 0
            }
        }
        if inBand && len >= minBandLen { bands += 1 }
        return bands
    }

    private static func countNonEmptyCells(pixels: [UInt8], sw: Int, sh: Int, cols: Int, rows: Int) -> Int {
        var count = 0
        for r in 0..<rows {
            let y0 = r * sh / rows
            let y1 = max(y0 + 1, (r + 1) * sh / rows)
            for c in 0..<cols {
                let x0 = c * sw / cols
                let x1 = max(x0 + 1, (c + 1) * sw / cols)
                var hit = 0
                for y in y0..<y1 {
                    let rowOff = y * sw * 4
                    for x in x0..<x1 {
                        if pixels[rowOff + x * 4 + 3] > 20 {
                            hit += 1
                            if hit >= 4 { break }
                        }
                    }
                    if hit >= 4 { break }
                }
                if hit >= 4 { count += 1 }
            }
        }
        return count
    }

    // MARK: - Safe Row-Major Frame Slicing
    static func cropFrame(from image: CGImage, cols: Int, rows: Int, frameIndex: Int) -> CGImage? {
        let cCount = max(1, cols)
        let rCount = max(1, rows)
        let total = cCount * rCount
        let safeIdx = max(0, min(total - 1, frameIndex))
        let col = safeIdx % cCount
        let row = safeIdx / cCount

        let iw = image.width
        let ih = image.height
        let x0 = (col * iw) / cCount
        let x1 = ((col + 1) * iw) / cCount
        let y0 = (row * ih) / rCount
        let y1 = ((row + 1) * ih) / rCount

        let rect = CGRect(x: x0, y: y0, width: max(1, x1 - x0), height: max(1, y1 - y0))
        let bounds = CGRect(x: 0, y: 0, width: iw, height: ih)
        let safe = rect.intersection(bounds)
        guard !safe.isEmpty else { return nil }
        return image.cropping(to: safe)
    }

    // MARK: - Same-Name Sequence Parser (pure Swift, zero regex edge cases)
    nonisolated static func sequenceKey(for stem: String) -> (prefix: String, index: Int)? {
        let chars = Array(stem)
        guard chars.count >= 2 else { return nil }

        // Walk backward over trailing ASCII digits
        var digitStart = chars.count
        while digitStart > 0 {
            let ch = chars[digitStart - 1]
            if ch >= "0" && ch <= "9" {
                digitStart -= 1
            } else {
                break
            }
        }
        guard digitStart < chars.count && digitStart > 0 else { return nil }

        let numStr = String(chars[digitStart..<chars.count])
        guard let idx = Int(numStr) else { return nil }

        var prefixEnd = digitStart
        // Trim trailing '_' or '-' separator cleanly
        while prefixEnd > 0 && (chars[prefixEnd - 1] == "_" || chars[prefixEnd - 1] == "-") {
            prefixEnd -= 1
        }
        let prefix = String(chars[0..<prefixEnd])
        let lowerPrefix = prefix.lowercased()

        // Exclude single-char prefixes (e.g. bg/b310, b00..b03) and ID-table prefixes
        guard prefix.count >= 2 else { return nil }
        if lowerPrefix == "4small" || lowerPrefix == "small" || lowerPrefix == "big" {
            return nil
        }
        return (prefix, idx)
    }
}
