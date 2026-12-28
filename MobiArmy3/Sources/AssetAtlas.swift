import SwiftUI
import UIKit

struct PartEntry: Codable, Identifiable {
    let id: Int
    let pi: [[Int]] // [imgId, pdx, pdy]
}

struct AssetManifest: Codable {
    let sprites: [String: [Int]] // imgId -> [bigId, x, y, w, h]
    let charInfo: [[[Int]]]      // 30 frames x 4 slots [head, leg, body, gun] x [piIdx, cdx, cdy]
    let heads: [PartEntry]
    let bodies: [PartEntry]
    let legs: [PartEntry]
    let weapons: [PartEntry]
}

final class SpriteAtlasManager {
    static let shared = SpriteAtlasManager()

    let manifest: AssetManifest
    private var bigCGImages: [Int: CGImage] = [:]
    private var cropCache: [Int: UIImage] = [:]

    private init() {
        if let url = Bundle.main.url(forResource: "game_assets", withExtension: "json"),
           let data = try? Data(contentsOf: url),
           let decoded = try? JSONDecoder().decode(AssetManifest.self, from: data) {
            self.manifest = decoded
        } else {
            self.manifest = AssetManifest(sprites: [:], charInfo: [], heads: [], bodies: [], legs: [], weapons: [])
        }
        for i in 0..<5 {
            if let uiImg = UIImage(named: "Big\(i)"), let cg = uiImg.cgImage {
                bigCGImages[i] = cg
            }
        }
    }

    func spriteImage(for imgId: Int) -> UIImage? {
        if let cached = cropCache[imgId] {
            return cached
        }
        guard let rectArr = manifest.sprites[String(imgId)], rectArr.count == 5 else {
            return nil
        }
        let bigId = rectArr[0]
        let x = rectArr[1]
        let y = rectArr[2]
        let w = rectArr[3]
        let h = rectArr[4]
        guard let bigCG = bigCGImages[bigId] else { return nil }
        let cropRect = CGRect(x: x, y: y, width: w, height: h)
        guard let cropped = bigCG.cropping(to: cropRect) else { return nil }
        let ui = UIImage(cgImage: cropped, scale: 4.0, orientation: .up)
        cropCache[imgId] = ui
        return ui
    }
}
