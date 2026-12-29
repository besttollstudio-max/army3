import Foundation
import UIKit
import CoreGraphics

// MARK: - Modular 6-Slot Equipment Loadout (Army 3 Architecture)
/// Tách rời 6 khe trang bị độc lập: Tóc, Nón, Thân/Tay, Chân, Balo, Vũ khí.
/// Dùng chung 1 bộ khung xương 18 tư thế nên đổi bất kỳ khe nào cũng khớp tọa độ ngay lập tức.
struct ArmyCharacterLoadout: Equatable {
    var hairId: String?        // Folder trong hair/<id>/ (4 mảnh H0..H3)
    var hatId: String?         // Folder trong hat/<id>/ (4 mảnh H0..H3, nil = không đội nón)
    var headBaseId: String?    // Folder đầu trọc head_base/<id>/ (dùng tự động khi đội nón)
    var torsoId: String        // Folder trong torso/<id>/ (11 mảnh Arm01_Idle..Arm11_Run4)
    var legsId: String         // Folder trong legs/<id>/ (7 mảnh Leg01_Stand..Leg07_Run4)
    var backpackId: String?    // Folder trong backpack/<id>/ (1 mảnh BP, nil = tháo balo)
    var weaponId: String?      // Folder trong weapon/<id>/ (7 mảnh G_m45..G_p90, nil = tay không)

    static let defaultGreenBandana = ArmyCharacterLoadout(
        hairId: "green_bandana",
        hatId: nil,
        headBaseId: nil,
        torsoId: "khaki_default",
        legsId: "khaki_default",
        backpackId: "olive_khaki",
        weaponId: "grey_3slot"
    )
}

// MARK: - Rig JSON Models (18 Poses • Exact Z-Order & Pixel Offsets)
struct ArmyRigData: Codable {
    let scaleVsSheet: Double
    let canvasWidth: Double
    let canvasHeight: Double
    let anchorX: Double
    let anchorY: Double
    let poses: [ArmyPoseSpec]
    let sequences: ArmyRigSequences
}

struct ArmyRigSequences: Codable {
    let idleLoop: [String]
    let aimSweep: [String]
    let holster: [String]
    let unholster: [String]
    let runLoop: [String]
}

struct ArmyPoseSpec: Codable {
    let poseId: String
    let name: String
    let durationMs: Int
    let layers: [ArmyLayerSpec]
}

struct ArmyLayerSpec: Codable {
    let role: String   // "GUN", "BP", "LEG", "ARM", "HEAD"
    let part: String   // e.g. "H0", "BP", "Arm01_Idle", "Leg01_Stand", "G_m22"
    let dx: Double
    let dy: Double
}

// MARK: - Cached Sprite & Rig Store (2 Tầng: LiveAssets động ưu tiên -> Bundle IPA dự phòng)
final class ArmyCharacterAssetStore {
    static let shared = ArmyCharacterAssetStore()

    private(set) var rig: ArmyRigData?
    private var poseById: [String: ArmyPoseSpec] = [:]
    private var imageCache: [String: UIImage] = [:]
    private let lock = NSLock()

    private init() {
        reloadFromDisk()
    }

    func reloadFromDisk() {
        lock.lock()
        imageCache.removeAll()
        lock.unlock()

        // Tầng 1: ưu tiên Documents/LiveAssets/rig/army3_rig.json
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        let liveRigURL = docs?
            .appendingPathComponent("LiveAssets/rig/army3_rig.json")

        let directBundleRigURL = Bundle.main.resourceURL?
            .appendingPathComponent("CharacterAssets/rig/army3_rig.json")

        let rigURL: URL? = {
            if let u = liveRigURL, FileManager.default.fileExists(atPath: u.path) {
                return u
            }
            if let u = directBundleRigURL, FileManager.default.fileExists(atPath: u.path) {
                return u
            }
            return Bundle.main.url(
                forResource: "army3_rig",
                withExtension: "json",
                subdirectory: "CharacterAssets/rig"
            ) ?? Bundle.main.url(forResource: "army3_rig", withExtension: "json")
        }()

        var loadedRig: ArmyRigData? = nil
        if let url = rigURL, let data = try? Data(contentsOf: url) {
            loadedRig = try? JSONDecoder().decode(ArmyRigData.self, from: data)
        }

        var map: [String: ArmyPoseSpec] = [:]
        if let poses = loadedRig?.poses {
            for p in poses {
                map[p.poseId] = p
            }
        }

        lock.lock()
        self.rig = loadedRig
        self.poseById = map
        lock.unlock()
    }

    func pose(for id: String) -> ArmyPoseSpec? {
        lock.lock()
        let p = poseById[id]
        lock.unlock()
        return p
    }

    /// Trả về danh sách ảnh theo thứ tự vẽ cho 1 role (hỗ trợ HEAD tự động ghép head_base + hat khi có nón).
    func resolveSprites(role: String, part: String, loadout: ArmyCharacterLoadout) -> [UIImage] {
        switch role {
        case "HEAD":
            if let hatId = loadout.hatId {
                var stack: [UIImage] = []
                if let baseId = loadout.headBaseId,
                   let baseImg = loadPartImage(slot: "head_base", setId: baseId, part: part) {
                    stack.append(baseImg)
                }
                if let hatImg = loadPartImage(slot: "hat", setId: hatId, part: part) {
                    stack.append(hatImg)
                }
                if !stack.isEmpty {
                    return stack
                }
            }
            if let hairId = loadout.hairId,
               let hairImg = loadPartImage(slot: "hair", setId: hairId, part: part) {
                return [hairImg]
            }
            return []

        case "ARM":
            if let img = loadPartImage(slot: "torso", setId: loadout.torsoId, part: part) {
                return [img]
            }
            return []

        case "LEG":
            if let img = loadPartImage(slot: "legs", setId: loadout.legsId, part: part) {
                return [img]
            }
            return []

        case "BP":
            guard let bpId = loadout.backpackId,
                  let img = loadPartImage(slot: "backpack", setId: bpId, part: part) else {
                return []
            }
            return [img]

        case "GUN":
            guard let weaponId = loadout.weaponId,
                  let img = loadPartImage(slot: "weapon", setId: weaponId, part: part) else {
                return []
            }
            return [img]

        default:
            return []
        }
    }

    private func loadPartImage(slot: String, setId: String, part: String) -> UIImage? {
        let key = "\(slot)/\(setId)/\(part)"
        lock.lock()
        if let cached = imageCache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        // Tầng 1: ưu tiên ảnh mới trong Documents/LiveAssets/<slot>/<setId>/<part>.png
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
        let liveURL = docs?
            .appendingPathComponent("LiveAssets/\(slot)/\(setId)/\(part).png")

        // Tầng 2: ảnh gốc trong Bundle CharacterAssets/<slot>/<setId>/<part>.png
        let subdir = "CharacterAssets/\(slot)/\(setId)"
        let directBundleURL = Bundle.main.resourceURL?
            .appendingPathComponent("\(subdir)/\(part).png")

        let resolvedURL: URL? = {
            if let u = liveURL, FileManager.default.fileExists(atPath: u.path) {
                return u
            }
            if let u = directBundleURL, FileManager.default.fileExists(atPath: u.path) {
                return u
            }
            return Bundle.main.url(forResource: part, withExtension: "png", subdirectory: subdir)
                ?? Bundle.main.url(forResource: part, withExtension: "png")
        }()

        guard let fileURL = resolvedURL, let img = UIImage(contentsOfFile: fileURL.path) else {
            return nil
        }

        lock.lock()
        imageCache[key] = img
        lock.unlock()
        return img
    }
}

// MARK: - Video-Faithful Animation Sequencer (Idle -> Aim Sweep -> Holster -> Run -> Unholster)
struct ArmyTimedFrame {
    let poseId: String
    let durationSec: Double
}

struct ArmyPreviewSequencer {
    let frames: [ArmyTimedFrame]
    let totalDuration: Double

    static let videoShowcase: ArmyPreviewSequencer = {
        var seq: [ArmyTimedFrame] = []

        func appendIdle(cycles: Int) {
            for _ in 0..<cycles {
                seq.append(ArmyTimedFrame(poseId: "P07", durationSec: 0.085))
                seq.append(ArmyTimedFrame(poseId: "P08", durationSec: 0.185))
            }
        }

        func appendAimSweep() {
            let up: [(String, Double)] = [
                ("P00", 0.040), ("P01", 0.040), ("P02", 0.050),
                ("P03", 0.040), ("P04", 0.040), ("P05", 0.040),
                ("P06", 0.055),
                ("P05", 0.040), ("P04", 0.040), ("P03", 0.040),
                ("P02", 0.045), ("P01", 0.040), ("P00", 0.040)
            ]
            for (pid, dt) in up {
                seq.append(ArmyTimedFrame(poseId: pid, durationSec: dt))
            }
        }

        func appendHolsterRunUnholster(runLoops: Int) {
            seq.append(ArmyTimedFrame(poseId: "P09", durationSec: 0.036))
            seq.append(ArmyTimedFrame(poseId: "P10", durationSec: 0.040))
            seq.append(ArmyTimedFrame(poseId: "P11", durationSec: 0.040))
            seq.append(ArmyTimedFrame(poseId: "P12", durationSec: 0.042))
            for _ in 0..<runLoops {
                seq.append(ArmyTimedFrame(poseId: "P13", durationSec: 0.048))
                seq.append(ArmyTimedFrame(poseId: "P14", durationSec: 0.036))
                seq.append(ArmyTimedFrame(poseId: "P15", durationSec: 0.050))
                seq.append(ArmyTimedFrame(poseId: "P16", durationSec: 0.045))
            }
            seq.append(ArmyTimedFrame(poseId: "P12", durationSec: 0.040))
            seq.append(ArmyTimedFrame(poseId: "P11", durationSec: 0.040))
            seq.append(ArmyTimedFrame(poseId: "P10", durationSec: 0.040))
            seq.append(ArmyTimedFrame(poseId: "P09", durationSec: 0.040))
        }

        appendIdle(cycles: 3)
        appendAimSweep()
        appendIdle(cycles: 4)
        appendAimSweep()
        appendIdle(cycles: 4)
        appendHolsterRunUnholster(runLoops: 5)
        appendIdle(cycles: 4)

        return ArmyPreviewSequencer(frames: seq)
    }()

    init(frames: [ArmyTimedFrame]) {
        self.frames = frames
        self.totalDuration = max(0.001, frames.reduce(0.0) { $0 + $1.durationSec })
    }

    func poseId(at elapsedSeconds: Double) -> String {
        let wrapped = elapsedSeconds.truncatingRemainder(dividingBy: totalDuration)
        let t = wrapped < 0.0 ? wrapped + totalDuration : wrapped
        var acc = 0.0
        for f in frames {
            acc += f.durationSec
            if t < acc {
                return f.poseId
            }
        }
        return frames.last?.poseId ?? "P08"
    }
}
