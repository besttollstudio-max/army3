import Foundation
import UIKit
import CoreGraphics

// MARK: - 100% Original CreateCharScr + CMapRPG Data Models

struct ClassicHairOption: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let partId: Int
}

struct ClassicOutfitOption: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let body: Int
    let leg: Int
    let bag: Int
    let hat: Int
    let hp: Int
    let def: Int
    let atk: Int
    let luck: Int
    let team: Int
}

struct ClassicWeaponOption: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let partId: Int
    let dmg: Int
    let reload: Int
    let bullets: Int
}

struct ClassicLobbyPropPlacement: Codable, Equatable {
    let col: Int
    let row: Int
    let propId: Int
}

struct ClassicLobbyMapData: Codable {
    let cols: Int
    let rows: Int
    let tileSizeX1: Int
    let tiles: [Int]
    let props: [ClassicLobbyPropPlacement]
    let hqLights: [[Int]]
    let hqRadarRect: [Int]
}

struct ClassicPartDef: Codable {
    let type: Int
    /// [iconId, p_dx_x1, p_dy_x1] từ dataPart gốc
    let pi: [[Int]]
}

struct ClassicRigBundle: Codable {
    let version: String
    let zoom: Int
    let baldHeadPartId: Int
    /// CharInfo[30][7][3] trích nguyên bản từ GameLogic.dll ($ias::$Tvd)
    let charInfo: [[[Int]]]
    /// dataImage[iconId] = [bigId, x1, y1, w1, h1]
    let images: [String: [Int]]
    /// dataPart[partId] = { type, pi }
    let parts: [String: ClassicPartDef]
    let hairs: [ClassicHairOption]
    let outfits: [ClassicOutfitOption]
    let weapons: [ClassicWeaponOption]
    let lobbyMap: ClassicLobbyMapData
}

// MARK: - Classic Starter Character Loadout (5 Tóc · 5 Đồ Tân Thủ · 3 Súng Tân Thủ)

struct ArmyClassicLoadout: Equatable {
    var hairIndex: Int   // 0..4: Tóc xanh, Tóc đen, Tóc cam, Tóc lá cây, Tóc xanh dạ
    var outfitIndex: Int // 0..4: SWAT, SAS, SEAL, DELTA, CYBER
    var weaponIndex: Int // 0..2: AT, K98, MG42

    static let defaultStarter = ArmyClassicLoadout(
        hairIndex: 3,    // Tóc lá cây (partId 16)
        outfitIndex: 0,  // SWAT (body 8, leg 7, bag 10)
        weaponIndex: 0   // AT (partId 57)
    )

    func resolvedParts(using data: ClassicRigBundle) -> (hair: Int, body: Int, leg: Int, bag: Int, gun: Int) {
        let h = data.hairs[max(0, min(hairIndex, data.hairs.count - 1))]
        let o = data.outfits[max(0, min(outfitIndex, data.outfits.count - 1))]
        let w = data.weapons[max(0, min(weaponIndex, data.weapons.count - 1))]
        return (h.partId, o.body, o.leg, o.bag, w.partId)
    }

    /// Công thức chỉ số nguyên bản 100% từ CreateCharScr ($kfj::$DDJ + $LQZ + $ZkN + $YDB)
    func computedStats(using data: ClassicRigBundle) -> ArmyClassicStats {
        let o = data.outfits[max(0, min(outfitIndex, data.outfits.count - 1))]
        let w = data.weapons[max(0, min(weaponIndex, data.weapons.count - 1))]
        return ArmyClassicStats(
            hp: o.hp,
            def: o.def,
            atk: o.atk + w.dmg,
            luck: o.luck,
            team: o.team,
            reload: w.reload,
            bullets: w.bullets
        )
    }
}

struct ArmyClassicStats: Equatable {
    let hp: Int
    let def: Int
    let atk: Int
    let luck: Int
    let team: Int
    let reload: Int
    let bullets: Int
}

struct ArmySpriteLayer {
    let image: UIImage
    let dx: CGFloat
    let dy: CGFloat
}

// MARK: - Asset & Sheet Store (Big0..Big4 + Map Sảnh Chính t1 + bgId=18 + Hiệu ứng gốc)

final class ArmyClassicAssetStore {
    static let shared = ArmyClassicAssetStore()

    let data: ClassicRigBundle?
    private let bigSheets: [CGImage?]
    private var iconCache: [Int: UIImage] = [:]
    private var lobbyImageCache: [String: UIImage] = [:]
    private var fxFramesCache: [String: [UIImage]] = [:]
    private var mapT1Tiles: [UIImage] = []
    private let lock = NSLock()

    private init() {
        var loaded: ClassicRigBundle? = nil
        if let url = Self.resourceURL(subpath: "GameData/army3_classic_data.json"),
           let raw = try? Data(contentsOf: url) {
            loaded = try? JSONDecoder().decode(ClassicRigBundle.self, from: raw)
        }
        self.data = loaded

        var sheets: [CGImage?] = []
        for idx in 0..<5 {
            if let url = Self.resourceURL(subpath: "GameData/sheets/Big\(idx).png"),
               let ui = UIImage(contentsOfFile: url.path),
               let cg = ui.cgImage {
                sheets.append(cg)
            } else {
                sheets.append(nil)
            }
        }
        self.bigSheets = sheets

        // Cắt sẵn 9 ô gạch 96x96 từ map_t1.png gốc (96x864)
        if let url = Self.resourceURL(subpath: "GameData/lobby/map_t1.png"),
           let ui = UIImage(contentsOfFile: url.path),
           let cg = ui.cgImage {
            let tileSize = cg.width
            let count = cg.height / max(1, tileSize)
            var tiles: [UIImage] = []
            for i in 0..<count {
                let rect = CGRect(x: 0, y: i * tileSize, width: tileSize, height: tileSize)
                if let sub = cg.cropping(to: rect) {
                    tiles.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
                }
            }
            self.mapT1Tiles = tiles
        }
    }

    private static func resourceURL(subpath: String) -> URL? {
        if let direct = Bundle.main.resourceURL?.appendingPathComponent(subpath),
           FileManager.default.fileExists(atPath: direct.path) {
            return direct
        }
        let ns = subpath as NSString
        let ext = ns.pathExtension
        let name = (ns.lastPathComponent as NSString).deletingPathExtension
        let dir = ns.deletingLastPathComponent
        let subdir: String? = dir.isEmpty ? nil : dir
        return Bundle.main.url(forResource: name, withExtension: ext, subdirectory: subdir)
            ?? Bundle.main.url(forResource: name, withExtension: ext)
    }

    func lobbyImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = lobbyImageCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let url = Self.resourceURL(subpath: "GameData/lobby/\(filename)"),
              let img = UIImage(contentsOfFile: url.path) else {
            return nil
        }

        lock.lock()
        lobbyImageCache[filename] = img
        lock.unlock()
        return img
    }

    func effectFrames(named filename: String, count: Int) -> [UIImage] {
        let key = "\(filename)_\(count)"
        lock.lock()
        if let cached = fxFramesCache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let img = lobbyImage(named: filename),
              let cg = img.cgImage,
              count > 0 else {
            return []
        }

        let fw = cg.width
        let fh = cg.height / count
        guard fw > 0, fh > 0 else { return [] }

        var frames: [UIImage] = []
        frames.reserveCapacity(count)
        for i in 0..<count {
            let rect = CGRect(x: 0, y: i * fh, width: fw, height: fh)
            if let sub = cg.cropping(to: rect) {
                frames.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
            }
        }

        lock.lock()
        fxFramesCache[key] = frames
        lock.unlock()
        return frames
    }

    func mapTile(index: Int) -> UIImage? {
        guard index >= 0 && index < mapT1Tiles.count else { return nil }
        return mapT1Tiles[index]
    }

    func spriteImage(forIconId iconId: Int) -> UIImage? {
        lock.lock()
        if let cached = iconCache[iconId] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let data = data,
              let rectInfo = data.images[String(iconId)],
              rectInfo.count == 5 else {
            return nil
        }

        let bid = rectInfo[0]
        let x1 = rectInfo[1]
        let y1 = rectInfo[2]
        let w1 = rectInfo[3]
        let h1 = rectInfo[4]
        let z = data.zoom

        guard bid >= 0, bid < bigSheets.count, let sheet = bigSheets[bid] else {
            return nil
        }
        let cropRect = CGRect(x: x1 * z, y: y1 * z, width: w1 * z, height: h1 * z)
        guard cropRect.maxX <= CGFloat(sheet.width),
              cropRect.maxY <= CGFloat(sheet.height),
              let cropped = sheet.cropping(to: cropRect) else {
            return nil
        }

        let img = UIImage(cgImage: cropped, scale: 1.0, orientation: .up)
        lock.lock()
        iconCache[iconId] = img
        lock.unlock()
        return img
    }

    /// Giải lớp vẽ chuẩn 100% Z-Order & tọa độ gốc Mobi Army 3 ($ias::$RLY + $ias::$MWa):
    /// S3 (Súng) -> S5 (Balo) -> S0 (Tóc) -> S1 (Quần) -> S2 (Áo/Tay).
    func resolveLayers(cf: Int, loadout: ArmyClassicLoadout) -> [ArmySpriteLayer] {
        guard let data = data, !data.charInfo.isEmpty else { return [] }
        let safeCf = max(0, min(cf, data.charInfo.count - 1))
        let frameSlots = data.charInfo[safeCf]
        let pids = loadout.resolvedParts(using: data)
        let z = CGFloat(data.zoom)

        let drawPlan: [(slot: Int, partId: Int)] = [
            (3, pids.gun),
            (5, pids.bag),
            (0, pids.hair),
            (1, pids.leg),
            (2, pids.body)
        ]

        var layers: [ArmySpriteLayer] = []
        layers.reserveCapacity(drawPlan.count)

        for entry in drawPlan {
            guard entry.slot >= 0, entry.slot < frameSlots.count else { continue }
            let slotMeta = frameSlots[entry.slot]
            guard slotMeta.count == 3 else { continue }
            let piIdx = slotMeta[0]
            let cDx = slotMeta[1]
            let cDy = slotMeta[2]

            guard let part = data.parts[String(entry.partId)],
                  piIdx >= 0, piIdx < part.pi.count else { continue }
            let piItem = part.pi[piIdx]
            guard piItem.count == 3 else { continue }

            let iconId = piItem[0]
            let pDx = piItem[1]
            let pDy = piItem[2]

            if let img = spriteImage(forIconId: iconId) {
                layers.append(
                    ArmySpriteLayer(
                        image: img,
                        dx: CGFloat(cDx + pDx) * z,
                        dy: CGFloat(cDy + pDy) * z
                    )
                )
            }
        }
        return layers
    }
}

// MARK: - 30-Frame Authentic Preview Animation Sequencer (Idle -> Aim 7 Angles + Recoil -> Holster -> 5-Frame Run -> Unholster)

struct ArmyTimedFrame {
    let cf: Int
    let durationSec: Double
}

struct ArmyPreviewSequencer {
    let frames: [ArmyTimedFrame]
    let totalDuration: Double

    static let classicShowcase: ArmyPreviewSequencer = {
        var seq: [ArmyTimedFrame] = []
        func addIdle(_ cycles: Int) {
            for _ in 0..<cycles {
                seq.append(ArmyTimedFrame(cf: 0, durationSec: 0.16))
                seq.append(ArmyTimedFrame(cf: 1, durationSec: 0.20))
            }
        }
        addIdle(3)
        // Quét 7 góc ngắm gốc: -45(17) -> -22(16) -> 0(11) -> +22(12) -> +45(13) -> +68(14) -> +90(15)
        for cf in [17, 16, 11, 12, 13, 14, 15] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.055))
        }
        seq.append(ArmyTimedFrame(cf: 27, durationSec: 0.070))
        seq.append(ArmyTimedFrame(cf: 15, durationSec: 0.050))
        seq.append(ArmyTimedFrame(cf: 13, durationSec: 0.050))
        seq.append(ArmyTimedFrame(cf: 25, durationSec: 0.070))
        seq.append(ArmyTimedFrame(cf: 11, durationSec: 0.055))
        seq.append(ArmyTimedFrame(cf: 23, durationSec: 0.070))
        addIdle(3)
        // Cất súng -> Chạy 5 pha chuẩn gốc (2..6) -> Rút súng
        for cf in [10, 9, 8, 7] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.045))
        }
        for _ in 0..<4 {
            for cf in [2, 3, 4, 5, 6] {
                seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.052))
            }
        }
        for cf in [7, 8, 9, 10] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.045))
        }
        addIdle(2)
        return ArmyPreviewSequencer(frames: seq)
    }()

    init(frames: [ArmyTimedFrame]) {
        self.frames = frames
        self.totalDuration = max(0.001, frames.reduce(0.0) { $0 + $1.durationSec })
    }

    func cf(at elapsedSeconds: Double) -> Int {
        let wrapped = elapsedSeconds.truncatingRemainder(dividingBy: totalDuration)
        let t = wrapped < 0.0 ? wrapped + totalDuration : wrapped
        var acc = 0.0
        for f in frames {
            acc += f.durationSec
            if t < acc { return f.cf }
        }
        return frames.last?.cf ?? 0
    }
}
