import Foundation
import UIKit
import SwiftUI
import Security
import Combine

// MARK: - Keychain Helper (Lưu token OTA an toàn bằng Security framework, không dùng UserDefaults)
enum LiveKeychainStore {
    private static let service = "com.zerodeploy.armyreborn.ota"

    static func save(_ value: String, account: String) {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            delete(account: account)
            return
        }
        guard let data = trimmed.data(using: .utf8) else { return }
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        let attributes: [String: Any] = [
            kSecValueData as String: data
        ]
        let status = SecItemUpdate(query as CFDictionary, attributes as CFDictionary)
        if status == errSecItemNotFound {
            var addQuery = query
            addQuery[kSecValueData as String] = data
            SecItemAdd(addQuery as CFDictionary, nil)
        }
    }

    static func load(account: String) -> String {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let str = String(data: data, encoding: .utf8) else {
            return ""
        }
        return str
    }

    static func delete(account: String) {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account
        ]
        SecItemDelete(query as CFDictionary)
    }
}

// MARK: - Cấu hình sảnh động (có thể ghi đè nóng qua Documents/LiveAssets/config/lobby_config.json)
struct LiveLobbyPropSpec: Codable, Equatable, Identifiable {
    let id: String
    let image: String      // Tên file trong LiveAssets/props/ (vd: "tree.png" hoặc "tree")
    let x: Double          // Tọa độ X trên thế giới sảnh (0..worldWidth)
    let yOffset: Double?   // Độ lệch Y so với mặt sàn (âm = nâng lên)
    let scale: Double?     // Tỷ lệ vẽ (mặc định 0.5)
    let label: String?     // Nhãn chữ tùy chọn phía trên vật thể
}

struct LiveLobbyNPCSpec: Codable, Equatable, Identifiable {
    let id: String
    let name: String
    let x: Double
    let facingRight: Bool?
    let poseId: String?
    let hairId: String?
    let hatId: String?
    let headBaseId: String?
    let torsoId: String?
    let legsId: String?
    let backpackId: String?
    let weaponId: String?
}

struct LivePresetSpec: Codable, Equatable {
    let title: String
    let hairId: String?
    let hatId: String?
    let headBaseId: String?
    let torsoId: String
    let legsId: String
    let backpackId: String?
    let weaponId: String?
    let ammo: String?
    let hp: String?
    let shield: String?
    let weaponStat: String?
    let star: String?
    let team: String?
    let speed: String?
}

struct LiveLobbyConfig: Codable, Equatable {
    var floorTopRatio: Double
    var brickTileSize: Double
    var worldWidth: Double
    var characterScale: Double
    var runSpeed: Double
    var holsterFrameMs: Double
    var unholsterFrameMs: Double
    var runFrameMs: Double
    var showCityEffects: Bool
    var showHighwayCarsInSelect: Bool
    var props: [LiveLobbyPropSpec]
    var npcs: [LiveLobbyNPCSpec]
    var presets: [LivePresetSpec]?

    static let `default` = LiveLobbyConfig(
        floorTopRatio: 0.70,
        brickTileSize: 28.75,
        worldWidth: 2200.0,
        characterScale: 0.31,
        runSpeed: 330.0,
        holsterFrameMs: 16.0,
        unholsterFrameMs: 18.0,
        runFrameMs: 42.0,
        showCityEffects: true,
        showHighwayCarsInSelect: true,
        props: [],
        npcs: [],
        presets: nil
    )
}

// MARK: - Định dạng file manifest.json cho cập nhật OTA từ GitHub / Render
struct LiveOTAManifest: Codable {
    let version: String?
    let baseUrl: String?
    let files: [LiveOTAFileEntry]
}

struct LiveOTAFileEntry: Codable {
    let path: String   // Đường dẫn tương đối trong LiveAssets/ (vd: "backgrounds/TwilightCityBase.png")
    let url: String?   // URL đầy đủ (nếu bỏ trống sẽ tự ghép baseUrl + "/" + path)
}

// MARK: - Trình Quản Lý Tài Nguyên Động 2 Tầng (Documents/LiveAssets ưu tiên -> Bundle gốc dự phòng)
final class LiveAssetManager: ObservableObject {
    static let shared = LiveAssetManager()

    static let manifestURLKey = "live_ota_manifest_url"
    static let otaTokenAccount = "ota_bearer_token"

    @Published var revision: UInt64 = 1
    @Published var config: LiveLobbyConfig = .default
    @Published var overrideFileCount: Int = 0
    @Published var lastStatusText: String = "Sẵn sàng nạp tài nguyên động"
    @Published var isSyncingOTA: Bool = false
    @Published var otaProgress: Double = 0.0
    @Published var otaVersionLabel: String = "Bản gốc trong IPA"

    let liveRootURL: URL

    private var uiImageCache: [String: UIImage] = [:]
    private let cacheLock = NSLock()

    static let standardSubdirs: [String] = [
        "backgrounds",
        "ui",
        "props",
        "hair",
        "hat",
        "head_base",
        "torso",
        "legs",
        "backpack",
        "weapon",
        "rig",
        "config"
    ]

    private init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSTemporaryDirectory())
        self.liveRootURL = docs.appendingPathComponent("LiveAssets", isDirectory: true)
        ensureDirectoryTree()
        reloadAll(silent: true)
    }

    func ensureDirectoryTree() {
        let fm = FileManager.default
        try? fm.createDirectory(at: liveRootURL, withIntermediateDirectories: true)
        for sub in Self.standardSubdirs {
            let dir = liveRootURL.appendingPathComponent(sub, isDirectory: true)
            try? fm.createDirectory(at: dir, withIntermediateDirectories: true)
        }

        // Tạo file hướng dẫn gọn ngay trong thư mục Files để người dùng nhớ tên file khi thả vào
        let readmeURL = liveRootURL.appendingPathComponent("HUONG_DAN_CAP_NHAT.txt")
        if !fm.fileExists(atPath: readmeURL.path) {
            let guide = """
            ARMYREBORN - THU MUC CAP NHAT DONG (KHONG CAN DUC LAI IPA)
            ==========================================================
            Tha file moi vao dung thu muc ben duoi, quay lai game la tu nap ngay:

            1. backgrounds/
               - TwilightCityBase.png  (Anh nen thanh pho)
               - BlimpSprite.png       (Anh khinh khi cau)
               - FloorTile.png         (Anh 1 o gach vuong cho san sanh)
               - FloorTrim.png         (Anh vien mep tren cua san gach)

            2. ui/
               - StatIconHeart.png, StatIconShield.png, StatIconWeapon.png
               - StatIconStar.png, StatIconTeam.png, StatIconHourglass.png

            3. Do nhan vat 6 khe (dat ten thu muc con tuy y, vd: hair/toc_cam/H0.png):
               - hair/<ten>/        : H0.png, H1.png, H2.png, H3.png
               - hat/<ten>/         : H0.png, H1.png, H2.png, H3.png
               - head_base/<ten>/   : H0.png, H1.png, H2.png, H3.png
               - torso/<ten>/       : Arm01_Idle.png .. Arm11_Run4.png
               - legs/<ten>/        : Leg01_Stand.png .. Leg07_Run4.png
               - backpack/<ten>/    : BP.png
               - weapon/<ten>/      : G_m45.png, G_m22.png, G_0.png, G_p22.png, G_p45.png, G_p68.png, G_p90.png

            4. props/               : Anh vat the trang tri sanh (cay thong, cua hang...)
            5. rig/army3_rig.json   : File toa do & Z-order 18 tu the
            6. config/lobby_config.json : File chinh toc do chay, ty le, danh sach props/NPC
            """
            try? guide.write(to: readmeURL, atomically: true, encoding: .utf8)
        }
    }

    /// Nạp lại toàn bộ ảnh, rig JSON và lobby_config.json từ Documents/LiveAssets/
    func reloadAll(silent: Bool = false) {
        ensureDirectoryTree()
        cacheLock.lock()
        uiImageCache.removeAll()
        cacheLock.unlock()

        // 1. Nạp lobby_config.json nếu có trong LiveAssets/config/
        let cfgURL = liveRootURL.appendingPathComponent("config/lobby_config.json")
        if FileManager.default.fileExists(atPath: cfgURL.path),
           let data = try? Data(contentsOf: cfgURL),
           let decoded = try? JSONDecoder().decode(LiveLobbyConfig.self, from: data) {
            self.config = decoded
        } else {
            self.config = .default
        }

        // 2. Nạp lại rig & cache nhân vật
        ArmyCharacterAssetStore.shared.reloadFromDisk()
        ArmyOriginalAssetStore.shared.reload()

        // 3. Đếm số file ghi đè đang có (không tính file README)
        let count = countOverrideFiles()
        self.overrideFileCount = count
        self.revision &+= 1
        if !silent {
            self.lastStatusText = count > 0
                ? "Đã nạp nóng \(count) file từ LiveAssets"
                : "Đang dùng tài nguyên gốc trong IPA"
        }
    }

    /// Tải ảnh theo ưu tiên: Documents/LiveAssets/<category>/<name>.png -> Assets.xcassets (fallbackAsset)
    func loadImage(named name: String, category: String, fallbackAsset: String? = nil) -> UIImage? {
        let cleanName = stripImageExtension(name)
        let cacheKey = "\(category)/\(cleanName)"

        cacheLock.lock()
        if let cached = uiImageCache[cacheKey] {
            cacheLock.unlock()
            return cached
        }
        cacheLock.unlock()

        // Tầng 1: Kiểm tra Documents/LiveAssets/<category>/ (hỗ trợ .png, .jpg, .jpeg, .webp)
        let exts = ["png", "PNG", "jpg", "jpeg"]
        for ext in exts {
            let candidate = liveRootURL
                .appendingPathComponent(category, isDirectory: true)
                .appendingPathComponent("\(cleanName).\(ext)")
            if FileManager.default.fileExists(atPath: candidate.path),
               let img = UIImage(contentsOfFile: candidate.path) {
                cacheLock.lock()
                uiImageCache[cacheKey] = img
                cacheLock.unlock()
                return img
            }
        }

        // Tầng 2: Dự phòng ảnh đóng sẵn trong Assets.xcassets
        if let asset = fallbackAsset, let bundled = UIImage(named: asset) {
            cacheLock.lock()
            uiImageCache[cacheKey] = bundled
            cacheLock.unlock()
            return bundled
        }
        return nil
    }

    /// Kiểm tra file live cho 1 đường dẫn tương đối trong LiveAssets/
    func liveFileURL(relativePath: String) -> URL? {
        let u = liveRootURL.appendingPathComponent(relativePath)
        return FileManager.default.fileExists(atPath: u.path) ? u : nil
    }

    /// Quét toàn bộ mã bộ đồ (setId) có sẵn trong cả Bundle lẫn LiveAssets cho từng khe (hair, hat, torso, legs, backpack, weapon)
    func availableSets(forSlot slot: String) -> [String] {
        var found = Set<String>()
        let fm = FileManager.default

        // 1. Trong Bundle gốc CharacterAssets/<slot>/
        if let bundleSlot = Bundle.main.resourceURL?
            .appendingPathComponent("CharacterAssets", isDirectory: true)
            .appendingPathComponent(slot, isDirectory: true),
           let items = try? fm.contentsOfDirectory(atPath: bundleSlot.path) {
            for item in items where !item.hasPrefix(".") {
                var isDir: ObjCBool = false
                let full = bundleSlot.appendingPathComponent(item)
                if fm.fileExists(atPath: full.path, isDirectory: &isDir), isDir.boolValue {
                    found.insert(item)
                }
            }
        }

        // 2. Trong Documents/LiveAssets/<slot>/
        let liveSlot = liveRootURL.appendingPathComponent(slot, isDirectory: true)
        if let items = try? fm.contentsOfDirectory(atPath: liveSlot.path) {
            for item in items where !item.hasPrefix(".") {
                var isDir: ObjCBool = false
                let full = liveSlot.appendingPathComponent(item)
                if fm.fileExists(atPath: full.path, isDirectory: &isDir), isDir.boolValue {
                    found.insert(item)
                }
            }
        }

        return Array(found).sorted()
    }

    /// Nhập trực tiếp file PNG/JPG/JSON được chọn từ iOS Files Picker vào thư mục đích
    func importFiles(urls: [URL], targetSlot: String, customSubfolder: String, renameSingleTo: String? = nil) -> Int {
        ensureDirectoryTree()
        let fm = FileManager.default
        var destDir = liveRootURL.appendingPathComponent(targetSlot, isDirectory: true)
        let subClean = customSubfolder.trimmingCharacters(in: .whitespacesAndNewlines)
        if !subClean.isEmpty {
            destDir = destDir.appendingPathComponent(subClean, isDirectory: true)
        }
        try? fm.createDirectory(at: destDir, withIntermediateDirectories: true)

        var imported = 0
        for srcURL in urls {
            let accessed = srcURL.startAccessingSecurityScopedResource()
            defer {
                if accessed { srcURL.stopAccessingSecurityScopedResource() }
            }
            let fileName: String
            if urls.count == 1, let forced = renameSingleTo, !forced.isEmpty {
                fileName = forced
            } else {
                fileName = srcURL.lastPathComponent
            }
            let dstURL = destDir.appendingPathComponent(fileName)
            do {
                if fm.fileExists(atPath: dstURL.path) {
                    try fm.removeItem(at: dstURL)
                }
                try fm.copyItem(at: srcURL, to: dstURL)
                imported += 1
            } catch {
                continue
            }
        }

        if imported > 0 {
            reloadAll(silent: true)
            lastStatusText = "Đã nhập \(imported) file vào \(targetSlot)\(subClean.isEmpty ? "" : "/\(subClean)")"
        } else {
            lastStatusText = "Không nhập được file nào"
        }
        return imported
    }

    /// Ghi cấu hình live đang chỉnh ra Documents/LiveAssets/config/lobby_config.json
    func saveCurrentConfigToDisk() {
        ensureDirectoryTree()
        let dst = liveRootURL.appendingPathComponent("config/lobby_config.json")
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(config) {
            try? data.write(to: dst, options: .atomic)
            reloadAll(silent: true)
            lastStatusText = "Đã lưu config/lobby_config.json"
        }
    }

    /// Xóa toàn bộ bản ghi đè trong Documents/LiveAssets để quay về đồ gốc trong IPA
    func resetAllOverrides() {
        let fm = FileManager.default
        if fm.fileExists(atPath: liveRootURL.path) {
            try? fm.removeItem(at: liveRootURL)
        }
        ensureDirectoryTree()
        otaVersionLabel = "Bản gốc trong IPA"
        reloadAll(silent: true)
        lastStatusText = "Đã xóa bản ghi đè • quay về tài nguyên gốc"
    }

    // MARK: - Cập nhật OTA qua manifest.json (GitHub Raw / Render)
    @MainActor
    func syncFromOTA(manifestURLString: String, bearerToken: String) async {
        let trimmed = manifestURLString.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let manifestURL = URL(string: trimmed),
              manifestURL.scheme == "https" || manifestURL.scheme == "http" else {
            lastStatusText = "URL manifest không hợp lệ"
            return
        }

        // Lưu URL (không nhạy cảm) & lưu token bí mật bằng Keychain
        UserDefaults.standard.set(trimmed, forKey: Self.manifestURLKey)
        LiveKeychainStore.save(bearerToken, account: Self.otaTokenAccount)

        isSyncingOTA = true
        otaProgress = 0.05
        lastStatusText = "Đang tải manifest.json..."

        defer {
            isSyncingOTA = false
        }

        do {
            var req = URLRequest(url: manifestURL)
            req.cachePolicy = .reloadIgnoringLocalCacheData
            req.timeoutInterval = 20.0
            let tokenClean = bearerToken.trimmingCharacters(in: .whitespacesAndNewlines)
            if !tokenClean.isEmpty {
                req.setValue("Bearer \(tokenClean)", forHTTPHeaderField: "Authorization")
            }

            let (manifestData, manifestResp) = try await URLSession.shared.data(for: req)
            if let http = manifestResp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                lastStatusText = "Lỗi tải manifest (HTTP \(http.statusCode))"
                return
            }

            let manifest = try JSONDecoder().decode(LiveOTAManifest.self, from: manifestData)
            guard !manifest.files.isEmpty else {
                lastStatusText = "Manifest rỗng (0 file)"
                return
            }

            ensureDirectoryTree()
            let fm = FileManager.default
            var okCount = 0
            let total = manifest.files.count

            for (idx, entry) in manifest.files.enumerated() {
                // Chặn path traversal "../"
                let safeRel = entry.path
                    .trimmingCharacters(in: CharacterSet(charactersIn: "/"))
                    .replacingOccurrences(of: "..", with: "")
                guard !safeRel.isEmpty else { continue }

                let fileURLStr: String
                if let explicit = entry.url, !explicit.isEmpty {
                    fileURLStr = explicit
                } else if let base = manifest.baseUrl, !base.isEmpty {
                    let cleanBase = base.hasSuffix("/") ? String(base.dropLast()) : base
                    fileURLStr = "\(cleanBase)/\(safeRel)"
                } else {
                    continue
                }

                guard let remoteURL = URL(string: fileURLStr) else { continue }
                var fReq = URLRequest(url: remoteURL)
                fReq.cachePolicy = .reloadIgnoringLocalCacheData
                fReq.timeoutInterval = 25.0
                if !tokenClean.isEmpty {
                    fReq.setValue("Bearer \(tokenClean)", forHTTPHeaderField: "Authorization")
                }

                let (fData, fResp) = try await URLSession.shared.data(for: fReq)
                if let http = fResp as? HTTPURLResponse, !(200...299).contains(http.statusCode) {
                    continue
                }

                let dstURL = liveRootURL.appendingPathComponent(safeRel)
                let parent = dstURL.deletingLastPathComponent()
                try? fm.createDirectory(at: parent, withIntermediateDirectories: true)
                try fData.write(to: dstURL, options: .atomic)
                okCount += 1
                otaProgress = 0.1 + 0.9 * (Double(idx + 1) / Double(total))
                lastStatusText = "Đang tải \(okCount)/\(total): \(dstURL.lastPathComponent)"
            }

            otaVersionLabel = manifest.version ?? "OTA (\(okCount) file)"
            reloadAll(silent: true)
            lastStatusText = "Cập nhật OTA xong: \(okCount)/\(total) file"
        } catch {
            lastStatusText = "Lỗi OTA: \(error.localizedDescription)"
        }
    }

    private func stripImageExtension(_ name: String) -> String {
        let lower = name.lowercased()
        for ext in [".png", ".jpg", ".jpeg"] {
            if lower.hasSuffix(ext) {
                return String(name.dropLast(ext.count))
            }
        }
        return name
    }

    private func countOverrideFiles() -> Int {
        let fm = FileManager.default
        guard let enumerator = fm.enumerator(at: liveRootURL, includingPropertiesForKeys: [.isRegularFileKey]) else {
            return 0
        }
        var count = 0
        for case let fileURL as URL in enumerator {
            if fileURL.lastPathComponent == "HUONG_DAN_CAP_NHAT.txt" || fileURL.lastPathComponent.hasPrefix(".") {
                continue
            }
            if let vals = try? fileURL.resourceValues(forKeys: [.isRegularFileKey]), vals.isRegularFile == true {
                count += 1
            }
        }
        return count
    }
}
