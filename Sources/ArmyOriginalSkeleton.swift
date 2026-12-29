import Foundation
import UIKit
import CoreGraphics
import SwiftUI

// MARK: - Loadout chuẩn gốc Mobi Army 3 (6 khe partId tự hút khít khung xương CF[30][7][3])
struct ArmyOriginalLoadout: Equatable {
    var hairPartId: Int        // dataPart type 0 (4 góc đầu)
    var hatPartId: Int?        // dataPart type 4 (2 góc nón, nil = không đội nón)
    var torsoPartId: Int       // dataPart type 1 (10 dáng thân/tay)
    var legsPartId: Int        // dataPart type 2 (10 dáng chân)
    var backpackPartId: Int?   // dataPart type 5 (1 mảnh balo, nil = tháo balo)
    var weaponPartId: Int?     // dataPart type 3 (7 góc súng, nil = tay không)

    /// Mặc định: Tóc lá cây + bộ SAS I + RPG-7 (khớp nhân vật chuẩn)
    static let defaultStarter = ArmyOriginalLoadout(
        hairPartId: 16,
        hatPartId: nil,
        torsoPartId: 2,
        legsPartId: 1,
        backpackPartId: 4,
        weaponPartId: 5
    )

    /// 3 bộ chọn nhanh cho 3 nút Tóc cam / SWAT / AT ở màn chọn nhân vật
    static let presetTocCam = ArmyOriginalLoadout(
        hairPartId: 11,
        hatPartId: nil,
        torsoPartId: 2,
        legsPartId: 1,
        backpackPartId: 4,
        weaponPartId: 5
    )

    static let presetSWAT = ArmyOriginalLoadout(
        hairPartId: 6,
        hatPartId: 9,
        torsoPartId: 8,
        legsPartId: 7,
        backpackPartId: 10,
        weaponPartId: 27
    )

    static let presetAT = ArmyOriginalLoadout(
        hairPartId: 0,
        hatPartId: 3,
        torsoPartId: 2,
        legsPartId: 1,
        backpackPartId: 4,
        weaponPartId: 57
    )
}

// MARK: - Catalog JSON Models (Big0..Big4 + dataImage + dataPart + CF[30][7][3])
struct ArmyCatalogItem: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let partId: Int
}

struct ArmyCatalogPart: Codable {
    let type: Int
    let pi: [[Int]] // [imgId, dx, dy]
}

struct ArmyCatalogItemsBySlot: Codable {
    let hair: [ArmyCatalogItem]
    let hat: [ArmyCatalogItem]
    let torso: [ArmyCatalogItem]
    let legs: [ArmyCatalogItem]
    let backpack: [ArmyCatalogItem]
    let weapon: [ArmyCatalogItem]
}

struct ArmyCatalogData: Codable {
    let zoom: Int
    let cf: [[[Int]]]              // 30 frames x 7 slots x [piIdx, dx, dy]
    let images: [String: [Int]]    // imgId -> [bigIdx, x, y, w, h]
    let parts: [String: ArmyCatalogPart]
    let items: ArmyCatalogItemsBySlot
}

// MARK: - Original Atlas & Skeleton Asset Store
final class ArmyOriginalAssetStore {
    static let shared = ArmyOriginalAssetStore()

    private(set) var catalog: ArmyCatalogData?
    private var atlasCGImages: [Int: CGImage] = [:]
    private var sliceCache: [Int: UIImage] = [:]
    private let lock = NSLock()

    private init() {
        reload()
    }

    func reload() {
        lock.lock()
        atlasCGImages.removeAll()
        sliceCache.removeAll()
        lock.unlock()

        // Ưu tiên LiveAssets/config/army3_catalog.json -> fallback OriginalData/army3_catalog.json
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        let liveURL = docs?.appendingPathComponent("LiveAssets/config/army3_catalog.json")
        let bundleURL = Bundle.main.resourceURL?.appendingPathComponent("OriginalData/army3_catalog.json")
            ?? Bundle.main.url(forResource: "army3_catalog", withExtension: "json", subdirectory: "OriginalData")
            ?? Bundle.main.url(forResource: "army3_catalog", withExtension: "json")

        let url: URL? = {
            if let u = liveURL, FileManager.default.fileExists(atPath: u.path) { return u }
            return bundleURL
        }()

        var loaded: ArmyCatalogData? = nil
        if let u = url, let data = try? Data(contentsOf: u) {
            loaded = try? JSONDecoder().decode(ArmyCatalogData.self, from: data)
        }
        lock.lock()
        self.catalog = loaded
        lock.unlock()
    }

    private func loadAtlas(index: Int) -> CGImage? {
        if let existing = atlasCGImages[index] {
            return existing
        }
        let filename = "Big\(index).png"
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        let liveURL = docs?.appendingPathComponent("LiveAssets/backgrounds/\(filename)")
        let bundleURL = Bundle.main.resourceURL?.appendingPathComponent("OriginalData/\(filename)")
            ?? Bundle.main.url(forResource: "Big\(index)", withExtension: "png", subdirectory: "OriginalData")

        let url: URL? = {
            if let u = liveURL, FileManager.default.fileExists(atPath: u.path) { return u }
            return bundleURL
        }()

        guard let u = url, let uiImg = UIImage(contentsOfFile: u.path), let cg = uiImg.cgImage else {
            return nil
        }
        atlasCGImages[index] = cg
        return cg
    }

    func spriteImage(forImageId imgId: Int) -> UIImage? {
        lock.lock()
        if let cached = sliceCache[imgId] {
            lock.unlock()
            return cached
        }
        guard let cat = catalog,
              let rectInfo = cat.images[String(imgId)],
              rectInfo.count == 5 else {
            lock.unlock()
            return nil
        }
        let bigIdx = rectInfo[0]
        let z = cat.zoom
        let cropRect = CGRect(
            x: rectInfo[1] * z,
            y: rectInfo[2] * z,
            width: rectInfo[3] * z,
            height: rectInfo[4] * z
        )
        guard let atlas = loadAtlas(index: bigIdx),
              let cropped = atlas.cropping(to: cropRect) else {
            lock.unlock()
            return nil
        }
        let img = UIImage(cgImage: cropped)
        sliceCache[imgId] = img
        lock.unlock()
        return img
    }

    func part(forId partId: Int) -> ArmyCatalogPart? {
        catalog?.parts[String(partId)]
    }

    func items(forSlot slot: String) -> [ArmyCatalogItem] {
        guard let items = catalog?.items else { return [] }
        switch slot {
        case "hair": return items.hair
        case "hat": return items.hat
        case "torso": return items.torso
        case "legs": return items.legs
        case "backpack": return items.backpack
        case "weapon": return items.weapon
        default: return []
        }
    }
}

// MARK: - Original Skeleton Renderer (Công thức chuẩn GameLogic.dll: (CF.dx + part.dx) * zoom)
enum ArmyOriginalRenderer {
    /// Vẽ nhân vật tại tọa độ bàn chân (footX, footY) theo đúng frameIndex (0..29) của ma trận CF[30][7][3].
    /// `scale` = tỷ lệ nhân trên hệ ảnh 4x (ví dụ 0.31 ở sảnh gạch -> cao ~42pt chuẩn video gốc).
    static func draw(
        in context: inout GraphicsContext,
        frameIndex: Int,
        loadout: ArmyOriginalLoadout,
        footX: CGFloat,
        footY: CGFloat,
        groundY: CGFloat,
        scale: CGFloat,
        facingRight: Bool,
        showGroundShadow: Bool = true
    ) {
        let store = ArmyOriginalAssetStore.shared
        guard let cat = store.catalog,
              !cat.cf.isEmpty else {
            return
        }
        let fIdx = min(max(frameIndex, 0), cat.cf.count - 1)
        let frame = cat.cf[fIdx]
        let z = CGFloat(cat.zoom) // 4.0

        // 1. Bóng đổ elip dưới chân
        if showGroundShadow {
            let shadowRx: CGFloat = 42.0 * scale
            let shadowRy: CGFloat = 11.0 * scale
            let shadowCx = footX
            let shadowCy = groundY - 3.5 * scale
            let shadowRect = CGRect(
                x: shadowCx - shadowRx,
                y: shadowCy - shadowRy,
                width: shadowRx * 2.0,
                height: shadowRy * 2.0
            )
            let grad = Gradient(stops: [
                .init(color: Color.black.opacity(0.40), location: 0.0),
                .init(color: Color.black.opacity(0.24), location: 0.65),
                .init(color: Color.clear, location: 1.0)
            ])
            context.fill(
                Path(ellipseIn: shadowRect),
                with: .radialGradient(
                    grad,
                    center: CGPoint(x: shadowCx, y: shadowCy),
                    startRadius: 1.0,
                    endRadius: max(2.0, shadowRx)
                )
            )
        }

        // 2. Xác định thứ tự Z-order chuẩn:
        //    - Khi chạy / cất súng ra sau lưng (frame 2..9): Súng vẽ sau cùng phía lưng (3 -> 5 -> 1 -> 2 -> 0 -> 4)
        //    - Khi đứng / ngắm bắn (frame 0..1, 10..29): Súng vẽ trước thân/tay (5 -> 1 -> 2 -> 0 -> 4 -> 3)
        let isGunOnBack = (fIdx >= 2 && fIdx <= 9)
        let drawOrder: [Int] = isGunOnBack ? [3, 5, 1, 2, 0, 4] : [5, 1, 2, 0, 4, 3]

        context.drawLayer { layer in
            layer.translateBy(x: footX, y: footY)
            layer.scaleBy(x: (facingRight ? 1.0 : -1.0) * scale, y: scale)

            for slot in drawOrder {
                guard slot < frame.count else { continue }
                let partId: Int?
                switch slot {
                case 0: partId = loadout.hairPartId
                case 1: partId = loadout.legsPartId
                case 2: partId = loadout.torsoPartId
                case 3: partId = loadout.weaponPartId
                case 4: partId = loadout.hatPartId
                case 5: partId = loadout.backpackPartId
                default: partId = nil
                }
                guard let pid = partId,
                      let part = store.part(forId: pid),
                      !part.pi.isEmpty else {
                    continue
                }

                let cell = frame[slot]
                let piIdx = min(max(cell[0], 0), part.pi.count - 1)
                let pi = part.pi[piIdx]
                let imgId = pi[0]
                let totalDx = CGFloat(cell[1] + pi[1]) * z
                let totalDy = CGFloat(cell[2] + pi[2]) * z

                guard let uiImg = store.spriteImage(forImageId: imgId) else { continue }
                let resolved = layer.resolve(Image(uiImage: uiImg))
                let drawRect = CGRect(
                    x: totalDx,
                    y: totalDy,
                    width: uiImg.size.width,
                    height: uiImg.size.height
                )
                layer.draw(resolved, in: drawRect)
            }
        }
    }
}

// MARK: - Sequencer 30-frame gốc cho khung xem trước chọn nhân vật
struct ArmyOriginalTimedFrame {
    let frameIndex: Int
    let durationSec: Double
}

struct ArmyOriginalSequencer {
    let frames: [ArmyOriginalTimedFrame]
    let totalDuration: Double

    static let videoShowcase: ArmyOriginalSequencer = {
        var seq: [ArmyOriginalTimedFrame] = []

        func appendIdle(cycles: Int) {
            for _ in 0..<cycles {
                seq.append(ArmyOriginalTimedFrame(frameIndex: 0, durationSec: 0.170))
                seq.append(ArmyOriginalTimedFrame(frameIndex: 1, durationSec: 0.110))
            }
        }

        func appendAimSweep() {
            // Quét từ -45° (17) -> -22° (16) -> 0° (11) -> +22° (12) -> +45° (13) -> +68° (14) -> +90° (15) rồi về
            let sweep: [(Int, Double)] = [
                (17, 0.045), (16, 0.045), (11, 0.055),
                (12, 0.045), (13, 0.045), (14, 0.045), (15, 0.070),
                (14, 0.045), (13, 0.045), (12, 0.045), (11, 0.050),
                (16, 0.045), (17, 0.045)
            ]
            for (fi, dt) in sweep {
                seq.append(ArmyOriginalTimedFrame(frameIndex: fi, durationSec: dt))
            }
        }

        func appendRun(loops: Int) {
            seq.append(ArmyOriginalTimedFrame(frameIndex: 10, durationSec: 0.030))
            seq.append(ArmyOriginalTimedFrame(frameIndex: 9, durationSec: 0.030))
            seq.append(ArmyOriginalTimedFrame(frameIndex: 8, durationSec: 0.030))
            seq.append(ArmyOriginalTimedFrame(frameIndex: 7, durationSec: 0.030))
            for _ in 0..<loops {
                seq.append(ArmyOriginalTimedFrame(frameIndex: 2, durationSec: 0.045))
                seq.append(ArmyOriginalTimedFrame(frameIndex: 3, durationSec: 0.040))
                seq.append(ArmyOriginalTimedFrame(frameIndex: 4, durationSec: 0.045))
                seq.append(ArmyOriginalTimedFrame(frameIndex: 5, durationSec: 0.040))
                seq.append(ArmyOriginalTimedFrame(frameIndex: 6, durationSec: 0.045))
            }
            seq.append(ArmyOriginalTimedFrame(frameIndex: 7, durationSec: 0.030))
            seq.append(ArmyOriginalTimedFrame(frameIndex: 8, durationSec: 0.030))
            seq.append(ArmyOriginalTimedFrame(frameIndex: 9, durationSec: 0.030))
            seq.append(ArmyOriginalTimedFrame(frameIndex: 10, durationSec: 0.030))
        }

        appendIdle(cycles: 3)
        appendAimSweep()
        appendIdle(cycles: 3)
        appendRun(loops: 4)
        appendIdle(cycles: 3)

        return ArmyOriginalSequencer(frames: seq)
    }()

    init(frames: [ArmyOriginalTimedFrame]) {
        self.frames = frames
        self.totalDuration = max(0.001, frames.reduce(0.0) { $0 + $1.durationSec })
    }

    func frameIndex(at elapsedSeconds: Double) -> Int {
        let wrapped = elapsedSeconds.truncatingRemainder(dividingBy: totalDuration)
        let t = wrapped < 0.0 ? wrapped + totalDuration : wrapped
        var acc = 0.0
        for f in frames {
            acc += f.durationSec
            if t < acc {
                return f.frameIndex
            }
        }
        return frames.last?.frameIndex ?? 0
    }
}

/// Khung xem trước nhân vật dùng bộ khung xương gốc CF[30][7][3] (thay bất kỳ đồ nào cũng tự hút khít 100%)
struct ArmyOriginalPreviewView: View {
    let loadout: ArmyOriginalLoadout
    var facingRight: Bool = true
    var sequencer: ArmyOriginalSequencer = .videoShowcase
    var showGroundShadow: Bool = true

    @State private var startTime: Double = Date().timeIntervalSinceReferenceDate

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = max(0.0, timeline.date.timeIntervalSinceReferenceDate - startTime)
            let fIdx = sequencer.frameIndex(at: elapsed)

            Canvas { context, size in
                let fitScale = min(size.width, size.height) / 225.0
                let footX = size.width * 0.48
                let footY = size.height * 0.87

                ArmyOriginalRenderer.draw(
                    in: &context,
                    frameIndex: fIdx,
                    loadout: loadout,
                    footX: footX,
                    footY: footY,
                    groundY: footY,
                    scale: fitScale,
                    facingRight: facingRight,
                    showGroundShadow: showGroundShadow
                )
            }
        }
        .allowsHitTesting(false)
    }
}
