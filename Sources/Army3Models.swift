import Foundation
import UIKit
import CoreGraphics

// MARK: - Authentic Mobi Army 3 Data Models (CreateCharScr + CMapRPG + Full Lobby NPCs)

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

struct ClassicLobbyNPCPlacement: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let col: Double
    let sprite: String
    let isGate: Bool
    let facingRight: Bool
}

struct ClassicLobbyMapData: Codable {
    let cols: Int
    let rows: Int
    let tileSizeX1: Int
    let tiles: [Int]
    let props: [ClassicLobbyPropPlacement]
    let npcs: [ClassicLobbyNPCPlacement]
    let hqLights: [[Int]]
    let hqRadarRect: [Int]
}

struct ClassicPartDef: Codable {
    let type: Int
    let pi: [[Int]]
}

struct ClassicRigBundle: Codable {
    let version: String
    let zoom: Int
    let baldHeadPartId: Int
    let charInfo: [[[Int]]]
    let images: [String: [Int]]
    let parts: [String: ClassicPartDef]
    let hairs: [ClassicHairOption]
    let outfits: [ClassicOutfitOption]
    let weapons: [ClassicWeaponOption]
    let lobbyMap: ClassicLobbyMapData
}

struct ArmyClassicLoadout: Equatable {
    var hairIndex: Int
    var outfitIndex: Int
    var weaponIndex: Int

    static let defaultStarter = ArmyClassicLoadout(
        hairIndex: 3,    // Tóc lá cây
        outfitIndex: 0,  // SWAT
        weaponIndex: 0   // AT
    )

    func resolvedParts(using data: ClassicRigBundle) -> (hair: Int, body: Int, leg: Int, bag: Int, gun: Int) {
        let h = data.hairs[max(0, min(hairIndex, data.hairs.count - 1))]
        let o = data.outfits[max(0, min(outfitIndex, data.outfits.count - 1))]
        let w = data.weapons[max(0, min(weaponIndex, data.weapons.count - 1))]
        return (h.partId, o.body, o.leg, o.bag, w.partId)
    }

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

// MARK: - Packaged Binary Asset Store (pack_core.bin + pack_cyber.bin)

final class Army3AssetStore {
    static let shared = Army3AssetStore()

    let data: ClassicRigBundle?
    private let packedAssets: [String: Data]
    private let bigSheets: [CGImage?]
    private var iconCache: [Int: UIImage] = [:]
    private var uiImageCache: [String: UIImage] = [:]
    private var lobbyImageCache: [String: UIImage] = [:]
    private var npcImageCache: [String: UIImage] = [:]
    private var npcSplitCache: [String: (upper: UIImage, lower: UIImage, splitY: Int)] = [:]
    private var fxFramesCache: [String: [UIImage]] = [:]
    private var tileSheetCache: [String: [UIImage]] = [:]
    private let lock = NSLock()

    private init() {
        var loaded: ClassicRigBundle? = nil
        if let url = Self.resourceURL(subpath: "GameData/army3_data.json"),
           let raw = try? Data(contentsOf: url) {
            loaded = try? JSONDecoder().decode(ClassicRigBundle.self, from: raw)
        }
        self.data = loaded

        var index: [String: Data] = [:]
        Self.loadPack(named: "pack_core.bin", into: &index)
        Self.loadPack(named: "pack_cyber.bin", into: &index)
        self.packedAssets = index

        var sheets: [CGImage?] = []
        for idx in 0..<5 {
            if let raw = index["sheets/Big\(idx).png"],
               let ui = UIImage(data: raw),
               let cg = ui.cgImage {
                sheets.append(cg)
            } else {
                sheets.append(nil)
            }
        }
        self.bigSheets = sheets
    }

    private static func readUInt32LE(_ data: Data, at offset: Int) -> UInt32 {
        let b0 = UInt32(data[offset])
        let b1 = UInt32(data[offset + 1]) << 8
        let b2 = UInt32(data[offset + 2]) << 16
        let b3 = UInt32(data[offset + 3]) << 24
        return b0 | b1 | b2 | b3
    }

    private static func loadPack(named filename: String, into dict: inout [String: Data]) {
        guard let url = Self.resourceURL(subpath: "GameData/\(filename)"),
              let raw = try? Data(contentsOf: url),
              raw.count >= 8 else {
            return
        }
        guard raw[0] == 0x41, raw[1] == 0x33, raw[2] == 0x50, raw[3] == 0x4B else {
            return
        }
        let count = Int(readUInt32LE(raw, at: 4))
        var offset = 8
        for _ in 0..<count {
            guard offset + 4 <= raw.count else { break }
            let nameLen = Int(readUInt32LE(raw, at: offset))
            offset += 4
            guard offset + nameLen + 4 <= raw.count else { break }
            let nameData = raw.subdata(in: offset..<(offset + nameLen))
            offset += nameLen
            let dataLen = Int(readUInt32LE(raw, at: offset))
            offset += 4
            guard offset + dataLen <= raw.count else { break }
            if let key = String(data: nameData, encoding: .utf8) {
                dict[key] = raw.subdata(in: offset..<(offset + dataLen))
            }
            offset += dataLen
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

    func uiImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = uiImageCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets["ui/\(filename)"],
              let img = UIImage(data: raw) else {
            return nil
        }

        lock.lock()
        uiImageCache[filename] = img
        lock.unlock()
        return img
    }

    func lobbyImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = lobbyImageCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets["lobby/\(filename)"],
              let img = UIImage(data: raw) else {
            return nil
        }

        lock.lock()
        lobbyImageCache[filename] = img
        lock.unlock()
        return img
    }

    func npcImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = npcImageCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let raw = packedAssets["npc/\(filename)"],
              let img = UIImage(data: raw) else {
            return nil
        }

        lock.lock()
        npcImageCache[filename] = img
        lock.unlock()
        return img
    }

    /// Tách thân trên (70%) và chân dưới (30%) để chạy nhịp thở chuẩn $eCH.$CSU::$ikt (chân đứng yên, thân nhún nhẹ 600ms).
    func npcSplitSprite(named filename: String) -> (upper: UIImage, lower: UIImage, splitY: Int)? {
        lock.lock()
        if let cached = npcSplitCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let img = npcImage(named: filename),
              let cg = img.cgImage else {
            return nil
        }
        let w = cg.width
        let h = cg.height
        let splitY = max(1, min(h - 1, (h * 7) / 10))
        guard let upCg = cg.cropping(to: CGRect(x: 0, y: 0, width: w, height: splitY)),
              let lowCg = cg.cropping(to: CGRect(x: 0, y: splitY, width: w, height: h - splitY)) else {
            return nil
        }
        let pair = (
            upper: UIImage(cgImage: upCg, scale: 1.0, orientation: .up),
            lower: UIImage(cgImage: lowCg, scale: 1.0, orientation: .up),
            splitY: splitY
        )

        lock.lock()
        npcSplitCache[filename] = pair
        lock.unlock()
        return pair
    }

    func mapTiles(sheetName: String) -> [UIImage] {
        lock.lock()
        if let cached = tileSheetCache[sheetName] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let ui = lobbyImage(named: sheetName),
              let cg = ui.cgImage else {
            return []
        }

        let tileSize = cg.width
        let count = cg.height / max(1, tileSize)
        var tiles: [UIImage] = []
        tiles.reserveCapacity(count)
        for i in 0..<count {
            let rect = CGRect(x: 0, y: i * tileSize, width: tileSize, height: tileSize)
            if let sub = cg.cropping(to: rect) {
                tiles.append(UIImage(cgImage: sub, scale: 1.0, orientation: .up))
            }
        }

        lock.lock()
        tileSheetCache[sheetName] = tiles
        lock.unlock()
        return tiles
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

    /// Z-Order chuẩn 100% Mobi Army 3 ($ias::$RLY): S3 (Súng) -> S5 (Balo) -> S0 (Tóc) -> S1 (Quần) -> S2 (Áo/Tay)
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

// MARK: - Authentic 30-Frame Preview Animation Sequencer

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
        for cf in [10, 7] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.025))
        }
        for _ in 0..<4 {
            for cf in [2, 3, 4, 5, 6] {
                seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.052))
            }
        }
        for cf in [7, 10] {
            seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.025))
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
