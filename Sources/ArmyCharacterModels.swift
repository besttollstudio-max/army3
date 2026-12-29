import Foundation
import UIKit
import CoreGraphics

// MARK: - Original Mobi Army 3 JSON Data Models (GameLogic.dll + dataPart + dataImage + dataItem)

struct ArmyHairOption: Codable, Identifiable, Equatable {
    let id: Int
    let name: String
    let short: String
    let partId: Int
}

struct ArmyArmorSetOption: Codable, Identifiable, Equatable {
    let id: String
    let line: String
    let tier: Int
    let name: String
    let body: Int
    let leg: Int
    let hat: Int
    let bag: Int
    let hp: Int
    let atk: Int
    let def: Int
    let luck: Int
    let team: Int
}

struct ArmyWeaponOption: Codable, Identifiable, Equatable {
    let id: String
    let name: String
    let partId: Int
    let dmg: Int
    let reload: Int
    let bullets: Int
}

struct ArmyPartDef: Codable {
    let type: Int
    /// Mỗi phần tử là [iconId, p_dx_x1, p_dy_x1] từ dataPart gốc
    let pi: [[Int]]
}

struct ArmyOriginalRigData: Codable {
    let version: String
    let zoom: Int
    let baldHeadPartId: Int
    /// CharInfo[30][7][3] trích nguyên bản từ $ias::$Tvd: [piIdx, c_dx_x1, c_dy_x1]
    let charInfo: [[[Int]]]
    /// dataImage[iconId] = [bigId, x1, y1, w1, h1]
    let images: [String: [Int]]
    /// dataPart[partId] = { type, pi }
    let parts: [String: ArmyPartDef]
    let hairs: [ArmyHairOption]
    let armorSets: [ArmyArmorSetOption]
    let weapons: [ArmyWeaponOption]
}

// MARK: - Modular 6-Slot Equipment Loadout (Chuẩn 6 khe gốc Army 3)

struct ArmyCharacterLoadout: Equatable {
    var hairIndex: Int
    var armorIndex: Int
    var weaponIndex: Int?
    var wearHat: Bool
    var wearBackpack: Bool

    static let defaultStarter = ArmyCharacterLoadout(
        hairIndex: 3,      // Tóc lá cây (partId 16)
        armorIndex: 0,     // SWAT I (body 8, leg 7, hat 9, bag 10)
        weaponIndex: 0,    // AT4 (partId 57)
        wearHat: false,
        wearBackpack: true
    )

    func resolvedPartIds(using rig: ArmyOriginalRigData) -> (hair: Int, body: Int, leg: Int, hat: Int, bag: Int, gun: Int) {
        let hIdx = max(0, min(hairIndex, max(0, rig.hairs.count - 1)))
        let aIdx = max(0, min(armorIndex, max(0, rig.armorSets.count - 1)))
        let hairPid = rig.hairs.isEmpty ? 16 : rig.hairs[hIdx].partId
        let armor = rig.armorSets.isEmpty ? nil : rig.armorSets[aIdx]

        let bodyPid = armor?.body ?? 8
        let legPid = armor?.leg ?? 7
        let hatPid = wearHat ? (armor?.hat ?? -1) : -1
        let bagPid = wearBackpack ? (armor?.bag ?? -1) : -1

        let gunPid: Int
        if let wIdx = weaponIndex, !rig.weapons.isEmpty {
            let safeW = max(0, min(wIdx, rig.weapons.count - 1))
            gunPid = rig.weapons[safeW].partId
        } else {
            gunPid = -1
        }
        return (hairPid, bodyPid, legPid, hatPid, bagPid, gunPid)
    }

    func computedStats(using rig: ArmyOriginalRigData) -> ArmyCharacterStats {
        let aIdx = max(0, min(armorIndex, max(0, rig.armorSets.count - 1)))
        let armor = rig.armorSets.isEmpty ? nil : rig.armorSets[aIdx]
        let weapon: ArmyWeaponOption? = {
            guard let wIdx = weaponIndex, !rig.weapons.isEmpty else { return nil }
            return rig.weapons[max(0, min(wIdx, rig.weapons.count - 1))]
        }()

        let hp = armor?.hp ?? 400
        let def = armor?.def ?? 0
        let atk = (weapon?.dmg ?? 0) + (armor?.atk ?? 0)
        let luck = armor?.luck ?? 0
        let team = armor?.team ?? 0
        let reload = weapon?.reload ?? 280
        let bullets = weapon?.bullets ?? 1
        return ArmyCharacterStats(
            hp: hp,
            def: def,
            atk: atk,
            luck: luck,
            team: team,
            reload: reload,
            bullets: bullets
        )
    }
}

struct ArmyCharacterStats: Equatable {
    let hp: Int
    let def: Int
    let atk: Int
    let luck: Int
    let team: Int
    let reload: Int
    let bullets: Int
}

struct ArmyResolvedSpriteLayer {
    let image: UIImage
    let dx: CGFloat
    let dy: CGFloat
}

// MARK: - Cached Sheet Cropper & Lobby Asset Store

final class ArmyCharacterAssetStore {
    static let shared = ArmyCharacterAssetStore()

    let rig: ArmyOriginalRigData?
    private let bigSheets: [CGImage?]
    private var iconCache: [Int: UIImage] = [:]
    private var lobbyCache: [String: UIImage] = [:]
    private var mapT1Tiles: [UIImage] = []
    private let lock = NSLock()

    private init() {
        var loadedRig: ArmyOriginalRigData? = nil
        if let url = Self.resourceURL(subpath: "GameData/army3_original_rig.json"),
           let data = try? Data(contentsOf: url) {
            loadedRig = try? JSONDecoder().decode(ArmyOriginalRigData.self, from: data)
        }
        self.rig = loadedRig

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
        return Bundle.main.url(forResource: name, withExtension: ext, subdirectory: dir.isEmpty ? nil : dir)
            ?? Bundle.main.url(forResource: name, withExtension: ext)
    }

    func lobbyImage(named filename: String) -> UIImage? {
        lock.lock()
        if let cached = lobbyCache[filename] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        guard let url = Self.resourceURL(subpath: "GameData/lobby/\(filename)"),
              let img = UIImage(contentsOfFile: url.path) else {
            return nil
        }

        lock.lock()
        lobbyCache[filename] = img
        lock.unlock()
        return img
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

        guard let rig = rig,
              let rectInfo = rig.images[String(iconId)],
              rectInfo.count == 5 else {
            return nil
        }

        let bid = rectInfo[0]
        let x1 = rectInfo[1]
        let y1 = rectInfo[2]
        let w1 = rectInfo[3]
        let h1 = rectInfo[4]
        let z = rig.zoom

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

    /// Giải lớp vẽ chính xác theo thứ tự Z-Order & công thức tọa độ gốc Mobi Army 3 ($ias::$RLY & $ias::$MWa).
    /// Thứ tự lớp chuẩn từ dưới lên trên: S3 (GUN) -> S5 (BP) -> S0 (HEAD / đầu trọc 59) -> S4 (HAT) -> S1 (LEG) -> S2 (ARM/BODY).
    func resolveLayers(cf: Int, loadout: ArmyCharacterLoadout) -> [ArmyResolvedSpriteLayer] {
        guard let rig = rig, !rig.charInfo.isEmpty else { return [] }
        let safeCf = max(0, min(cf, rig.charInfo.count - 1))
        let frameSlots = rig.charInfo[safeCf]
        let pids = loadout.resolvedPartIds(using: rig)
        let z = CGFloat(rig.zoom)

        // Thứ tự vẽ chuẩn gốc GameLogic.dll ($ias::$RLY)
        var drawPlan: [(slot: Int, partId: Int)] = []
        if pids.gun >= 0 {
            drawPlan.append((3, pids.gun))
        }
        if pids.bag >= 0 {
            drawPlan.append((5, pids.bag))
        }
        if pids.hat >= 0 {
            drawPlan.append((0, rig.baldHeadPartId))
            drawPlan.append((4, pids.hat))
        } else if pids.hair >= 0 {
            drawPlan.append((0, pids.hair))
        }
        if pids.leg >= 0 {
            drawPlan.append((1, pids.leg))
        }
        if pids.body >= 0 {
            drawPlan.append((2, pids.body))
        }

        var result: [ArmyResolvedSpriteLayer] = []
        result.reserveCapacity(drawPlan.count)

        for entry in drawPlan {
            guard entry.slot >= 0, entry.slot < frameSlots.count else { continue }
            let slotMeta = frameSlots[entry.slot]
            guard slotMeta.count == 3 else { continue }
            let piIdx = slotMeta[0]
            let cDx = slotMeta[1]
            let cDy = slotMeta[2]

            guard let part = rig.parts[String(entry.partId)],
                  piIdx >= 0, piIdx < part.pi.count else { continue }
            let piItem = part.pi[piIdx]
            guard piItem.count == 3 else { continue }

            let iconId = piItem[0]
            let pDx = piItem[1]
            let pDy = piItem[2]

            if let img = spriteImage(forIconId: iconId) {
                result.append(
                    ArmyResolvedSpriteLayer(
                        image: img,
                        dx: CGFloat(cDx + pDx) * z,
                        dy: CGFloat(cDy + pDy) * z
                    )
                )
            }
        }
        return result
    }
}

// MARK: - 30-Frame Authentic Animation Sequencer (Idle -> Aim + Recoil -> Holster -> 5-Frame Run -> Unholster)

struct ArmyTimedFrame {
    let cf: Int
    let durationSec: Double
}

struct ArmyPreviewSequencer {
    let frames: [ArmyTimedFrame]
    let totalDuration: Double

    static let original30FrameShowcase: ArmyPreviewSequencer = {
        var seq: [ArmyTimedFrame] = []

        func appendIdle(cycles: Int) {
            for _ in 0..<cycles {
                seq.append(ArmyTimedFrame(cf: 0, durationSec: 0.16))
                seq.append(ArmyTimedFrame(cf: 1, durationSec: 0.20))
            }
        }

        func appendAimAndShoot() {
            // Quét 7 góc ngắm gốc: -45(17) -> -22(16) -> 0(11) -> +22(12) -> +45(13) -> +68(14) -> +90(15)
            let sweepUp = [17, 16, 11, 12, 13, 14, 15]
            for cf in sweepUp {
                seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.055))
            }
            // Giật lùi bắn ở góc +90° (27) và +45° (25)
            seq.append(ArmyTimedFrame(cf: 27, durationSec: 0.070))
            seq.append(ArmyTimedFrame(cf: 15, durationSec: 0.055))
            seq.append(ArmyTimedFrame(cf: 14, durationSec: 0.045))
            seq.append(ArmyTimedFrame(cf: 13, durationSec: 0.055))
            seq.append(ArmyTimedFrame(cf: 25, durationSec: 0.075))
            seq.append(ArmyTimedFrame(cf: 13, durationSec: 0.050))
            seq.append(ArmyTimedFrame(cf: 12, durationSec: 0.045))
            seq.append(ArmyTimedFrame(cf: 11, durationSec: 0.060))
            seq.append(ArmyTimedFrame(cf: 23, durationSec: 0.075))
            seq.append(ArmyTimedFrame(cf: 11, durationSec: 0.060))
        }

        func appendHolsterRunUnholster(runLoops: Int) {
            // Cất súng chuẩn gốc: 10 -> 9 -> 8 -> 7
            for cf in [10, 9, 8, 7] {
                seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.045))
            }
            // Chạy 5 pha chuẩn gốc: 2 -> 3 -> 4 -> 5 -> 6
            for _ in 0..<runLoops {
                for cf in [2, 3, 4, 5, 6] {
                    seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.052))
                }
            }
            // Rút súng chuẩn gốc: 7 -> 8 -> 9 -> 10
            for cf in [7, 8, 9, 10] {
                seq.append(ArmyTimedFrame(cf: cf, durationSec: 0.045))
            }
        }

        appendIdle(cycles: 3)
        appendAimAndShoot()
        appendIdle(cycles: 3)
        appendHolsterRunUnholster(runLoops: 4)
        appendIdle(cycles: 3)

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
            if t < acc {
                return f.cf
            }
        }
        return frames.last?.cf ?? 0
    }
}
