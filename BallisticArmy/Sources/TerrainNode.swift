import SpriteKit
import UIKit

final class TerrainNode: SKNode {
    let mapWidth: Int
    let mapHeight: Int
    private var heights: [CGFloat]
    private var spriteNode: SKSpriteNode!

    init(width: Int = 1100, height: Int = 460) {
        self.mapWidth = width
        self.mapHeight = height
        self.heights = Array(repeating: 140, count: width)
        super.init()
        generateInitialTerrain()
        rebuildTexture()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func generateInitialTerrain() {
        for x in 0..<mapWidth {
            let fx = CGFloat(x)
            let base: CGFloat = 155.0
            let hill1 = sin(fx * 0.0085) * 44.0
            let hill2 = cos(fx * 0.021) * 20.0
            let ridge = sin(fx * 0.048) * 7.0
            heights[x] = max(65, min(CGFloat(mapHeight) - 120, base + hill1 + hill2 + ridge))
        }
    }

    func surfaceY(at x: CGFloat) -> CGFloat {
        let idx = max(0, min(mapWidth - 1, Int(x.rounded())))
        return heights[idx]
    }

    func isSolid(x: CGFloat, y: CGFloat) -> Bool {
        let ix = Int(x.rounded())
        if ix < 0 || ix >= mapWidth { return false }
        return y <= heights[ix]
    }

    func carveCrater(centerX: CGFloat, centerY: CGFloat, radius: CGFloat) {
        let minX = max(0, Int((centerX - radius).rounded(.down)))
        let maxX = min(mapWidth - 1, Int((centerX + radius).rounded(.up)))
        let r2 = radius * radius

        for x in minX...maxX {
            let dx = CGFloat(x) - centerX
            let dySq = r2 - dx * dx
            if dySq > 0 {
                let bottomY = centerY - sqrt(dySq)
                if heights[x] > bottomY {
                    heights[x] = max(24, min(heights[x], bottomY))
                }
            }
        }
        rebuildTexture()
    }

    private func rebuildTexture() {
        let size = CGSize(width: mapWidth, height: mapHeight)
        let renderer = UIGraphicsImageRenderer(size: size)
        let img = renderer.image { ctx in
            let cg = ctx.cgContext
            cg.clear(CGRect(origin: .zero, size: size))

            // Dirt body path (UIKit origin is top-left, so flip Y)
            let path = CGMutablePath()
            path.move(to: CGPoint(x: 0, y: CGFloat(mapHeight)))
            for x in 0..<mapWidth {
                let y = CGFloat(mapHeight) - heights[x]
                path.addLine(to: CGPoint(x: CGFloat(x), y: y))
            }
            path.addLine(to: CGPoint(x: CGFloat(mapWidth), y: CGFloat(mapHeight)))
            path.closeSubpath()

            // Fill dirt
            cg.addPath(path)
            cg.setFillColor(UIColor(red: 0.36, green: 0.25, blue: 0.16, alpha: 1.0).cgColor)
            cg.fillPath()

            // Darker rock layer below
            let deepPath = CGMutablePath()
            deepPath.move(to: CGPoint(x: 0, y: CGFloat(mapHeight)))
            for x in stride(from: 0, to: mapWidth, by: 4) {
                let y = CGFloat(mapHeight) - max(10, heights[x] - 26)
                deepPath.addLine(to: CGPoint(x: CGFloat(x), y: y))
            }
            deepPath.addLine(to: CGPoint(x: CGFloat(mapWidth), y: CGFloat(mapHeight)))
            deepPath.closeSubpath()
            cg.addPath(deepPath)
            cg.setFillColor(UIColor(red: 0.24, green: 0.17, blue: 0.12, alpha: 1.0).cgColor)
            cg.fillPath()

            // Grass crust stroke
            let grass = CGMutablePath()
            grass.move(to: CGPoint(x: 0, y: CGFloat(mapHeight) - heights[0]))
            for x in 1..<mapWidth {
                grass.addLine(to: CGPoint(x: CGFloat(x), y: CGFloat(mapHeight) - heights[x]))
            }
            cg.addPath(grass)
            cg.setStrokeColor(UIColor(red: 0.32, green: 0.62, blue: 0.22, alpha: 1.0).cgColor)
            cg.setLineWidth(8.0)
            cg.strokePath()

            // Crisp retro outline
            cg.addPath(grass)
            cg.setStrokeColor(UIColor(red: 0.10, green: 0.14, blue: 0.08, alpha: 1.0).cgColor)
            cg.setLineWidth(2.0)
            cg.strokePath()
        }

        let tex = SKTexture(image: img)
        if spriteNode == nil {
            spriteNode = SKSpriteNode(texture: tex)
            spriteNode.anchorPoint = .zero
            spriteNode.position = .zero
            spriteNode.zPosition = 2
            addChild(spriteNode)
        } else {
            spriteNode.texture = tex
        }
    }
}
