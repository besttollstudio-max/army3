import Foundation
import UIKit
import CoreGraphics

@MainActor
final class ExternalAssetStore: ObservableObject {
    @Published var folderName: String = "Chưa nạp thư mục"
    @Published var isConnected: Bool = false
    @Published var isScanning: Bool = false
    @Published var statusLine: String = "Bấm 'Nạp out_army' để đọc toàn bộ file trong máy"

    @Published var allAssets: [AssetEntry] = []
    @Published var categoryCounts: [AssetCategory: Int] = [:]
    @Published var parts: [ArmyPartData] = []
    @Published var imageRects: [ArmyBigRect?] = []
    @Published var maps: [ArmyRawMapData] = []

    // Fast lookup indexes
    private var assetByKey: [String: AssetEntry] = [:]
    private var smallUrlById: [Int: URL] = [:]
    private var bigUrlById: [Int: URL] = [:]
    private var brickUrlById: [Int: URL] = [:]
    private var bgUrlByStem: [String: URL] = [:]
    private var filenameUrlMap: [String: URL] = [:]

    // Security-scoped active folder URL
    private var activeRootURL: URL?
    private var hasSecurityAccess: Bool = false

    // Memory-safe image caches (NSCache evicts automatically under memory pressure!)
    private let fullImageCache = NSCache<NSString, UIImage>()
    private let thumbCache = NSCache<NSString, UIImage>()
    private let spriteImageCache = NSCache<NSNumber, UIImage>()
    private var bigAtlasCG: [Int: CGImage] = [:]

    private let bookmarkKey = "armystudio_folder_bookmark_v1"

    init() {
        fullImageCache.countLimit = 220
        thumbCache.countLimit = 450
        spriteImageCache.countLimit = 400
    }

    var summaryBadgeText: String {
        if isScanning { return "ĐANG QUÉT FILE..." }
        if !isConnected { return "CHƯA NẠP out_army" }
        return "\(allAssets.count) PNG · \(parts.count) PART · \(maps.count) MAP"
    }

    func restoreSavedFolderIfAvailable() {
        // 1. Try saved security-scoped bookmark from Keychain
        if let bmData = KeychainStore.loadData(for: bookmarkKey) {
            var isStale = false
            if let url = try? URL(
                resolvingBookmarkData: bmData,
                options: [],
                relativeTo: nil,
                bookmarkDataIsStale: &isStale
            ) {
                mountFolder(url: url, saveBookmark: isStale)
                return
            }
        }

        // 2. Auto-detect Documents/out_army (if user copied out_army via Files app!)
        if let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            let candidate = docs.appendingPathComponent("out_army", isDirectory: true)
            if FileManager.default.fileExists(atPath: candidate.path) {
                mountFolder(url: candidate, saveBookmark: false)
            }
        }
    }

    func mountFolder(url: URL, saveBookmark: Bool = true) {
        if hasSecurityAccess, let old = activeRootURL {
            old.stopAccessingSecurityScopedResource()
            hasSecurityAccess = false
        }

        let granted = url.startAccessingSecurityScopedResource()
        activeRootURL = url
        hasSecurityAccess = granted
        folderName = url.lastPathComponent

        if saveBookmark {
            if let bm = try? url.bookmarkData(
                options: .minimalBookmark,
                includingResourceValuesForKeys: nil,
                relativeTo: nil
            ) {
                KeychainStore.saveData(bm, for: bookmarkKey)
            }
        }

        scanCurrentFolder()
    }

    func scanCurrentFolder() {
        guard let root = activeRootURL else { return }
        isScanning = true
        statusLine = "Đang quét toàn bộ ảnh PNG & dữ liệu gốc trong \(root.lastPathComponent)..."

        fullImageCache.removeAllObjects()
        thumbCache.removeAllObjects()
        spriteImageCache.removeAllObjects()
        bigAtlasCG.removeAll()

        Task.detached(priority: .userInitiated) {
            let result = Self.performDirectoryScan(root: root)
            await MainActor.run {
                self.allAssets = result.assets
                self.categoryCounts = result.counts
                self.assetByKey = result.byKey
                self.smallUrlById = result.smallById
                self.bigUrlById = result.bigById
                self.brickUrlById = result.brickById
                self.bgUrlByStem = result.bgByStem
                self.filenameUrlMap = result.byFilename
                self.parts = result.parts
                self.imageRects = result.imageRects
                self.maps = result.maps
                self.isConnected = !result.assets.isEmpty || !result.parts.isEmpty || !result.maps.isEmpty
                self.isScanning = false
                if self.isConnected {
                    self.statusLine = "Đã đọc sạch: \(result.assets.count) ảnh PNG, \(result.parts.count) bộ phận nhân vật, \(result.maps.count) bản đồ!"
                } else {
                    self.statusLine = "Không thấy ảnh PNG hoặc data trong thư mục này — hãy chọn đúng thư mục out_army!"
                }
            }
        }
    }

    // MARK: - Background Scanner (zero UI hitch even on 2,500+ files)
    private struct ScanOutput: Sendable {
        var assets: [AssetEntry]
        var counts: [AssetCategory: Int]
        var byKey: [String: AssetEntry]
        var smallById: [Int: URL]
        var bigById: [Int: URL]
        var brickById: [Int: URL]
        var bgByStem: [String: URL]
        var byFilename: [String: URL]
        var parts: [ArmyPartData]
        var imageRects: [ArmyBigRect?]
        var maps: [ArmyRawMapData]
    }

    nonisolated private static func performDirectoryScan(root: URL) -> ScanOutput {
        let fm = FileManager.default
        let keys: [URLResourceKey] = [.isRegularFileKey, .fileSizeKey]
        let rootPath = root.standardizedFileURL.path

        var assets: [AssetEntry] = []
        var counts: [AssetCategory: Int] = [:]
        var byKey: [String: AssetEntry] = [:]
        var smallById: [Int: URL] = [:]
        var bigById: [Int: URL] = [:]
        var brickById: [Int: URL] = [:]
        var bgByStem: [String: URL] = [:]
        var byFilename: [String: URL] = [:]

        var dataPartURL: URL?
        var dataImageURL: URL?
        var dataMapURL: URL?

        if let enumerator = fm.enumerator(
            at: root,
            includingPropertiesForKeys: keys,
            options: [.skipsHiddenFiles]
        ) {
            for case let fileURL as URL in enumerator {
                guard let vals = try? fileURL.resourceValues(forKeys: Set(keys)),
                      vals.isRegularFile == true else { continue }

                let fileSize = vals.fileSize ?? 0
                let fileName = fileURL.lastPathComponent
                let lowerName = fileName.lowercased()
                let fullPath = fileURL.standardizedFileURL.path
                var relPath = fullPath
                if fullPath.hasPrefix(rootPath) {
                    relPath = String(fullPath.dropFirst(rootPath.count))
                    if relPath.hasPrefix("/") { relPath.removeFirst() }
                }
                let lowerRel = relPath.lowercased()

                // Skip encrypted hot/res/files/*.png if hot_decrypted exists, OR verify PNG magic!
                if lowerName == "datapart" {
                    dataPartURL = fileURL
                    continue
                }
                if lowerName == "dataimage" {
                    dataImageURL = fileURL
                    continue
                }
                if lowerName == "datamap" {
                    dataMapURL = fileURL
                    continue
                }

                // Skip scripts, reports, DLL, JSON
                let ext = fileURL.pathExtension.lowercased()
                if ["py", "txt", "json", "dll", "zip", "md", "yml", "plist", "swift"].contains(ext) {
                    continue
                }

                // Check if valid PNG (either .png in non-encrypted folder, or PNG magic header check)
                let looksEncrypted = lowerRel.contains("hot/res/files/")
                if looksEncrypted {
                    continue
                }
                if ext != "png" {
                    // Check first 8 bytes for PNG signature (supports raw extensionless 4Small*, Big*, b*)
                    guard fileSize >= 24, isPNGFile(url: fileURL) else { continue }
                }

                let stem = ext == "png" ? fileURL.deletingPathExtension().lastPathComponent : fileName
                let cat = classifyCategory(lowerRel: lowerRel, stem: stem)

                let entry = AssetEntry(
                    id: relPath,
                    name: stem,
                    category: cat,
                    url: fileURL,
                    fileSize: fileSize
                )
                assets.append(entry)
                counts[cat, default: 0] += 1
                byKey[relPath] = entry
                byFilename[lowerName] = fileURL
                byFilename[stem.lowercased()] = fileURL

                // Populate specialized fast lookup maps
                let lowerStem = stem.lowercased()
                if lowerStem.hasPrefix("4small"), let sid = Int(lowerStem.dropFirst(6)) {
                    smallById[sid] = fileURL
                } else if lowerStem.hasPrefix("big"), let bid = Int(lowerStem.dropFirst(3)), bid >= 0 && bid < 16 {
                    bigById[bid] = fileURL
                } else if cat == .brick, let brId = Int(stem) {
                    brickById[brId] = fileURL
                } else if cat == .bg {
                    bgByStem[lowerStem] = fileURL
                }
            }
        }

        // Natural sort so brick/1, brick/2, ..., brick/10 appear in clean numeric order!
        assets.sort { a, b in
            if a.category != b.category {
                return a.category.rawValue < b.category.rawValue
            }
            return a.name.localizedStandardCompare(b.name) == .orderedAscending
        }
        counts[.all] = assets.count

        // Parse binary Army 3 data files
        var parts: [ArmyPartData] = []
        if let dpURL = dataPartURL, let raw = try? Data(contentsOf: dpURL) {
            parts = ArmyBinaryParser.parseDataPart(raw)
        }
        var rects: [ArmyBigRect?] = []
        if let diURL = dataImageURL, let raw = try? Data(contentsOf: diURL) {
            rects = ArmyBinaryParser.parseDataImage(raw)
        }
        var maps: [ArmyRawMapData] = []
        if let dmURL = dataMapURL, let raw = try? Data(contentsOf: dmURL) {
            maps = ArmyBinaryParser.parseDataMap(raw)
            // Sort maps so maps with 100% available bricks appear at the top!
            maps.sort { a, b in
                let aReady = !a.bricks.isEmpty && a.bricks.allSatisfy { brickById[$0.id] != nil }
                let bReady = !b.bricks.isEmpty && b.bricks.allSatisfy { brickById[$0.id] != nil }
                if aReady != bReady { return aReady }
                return a.id < b.id
            }
        }

        return ScanOutput(
            assets: assets,
            counts: counts,
            byKey: byKey,
            smallById: smallById,
            bigById: bigById,
            brickById: brickById,
            bgByStem: bgByStem,
            byFilename: byFilename,
            parts: parts,
            imageRects: rects,
            maps: maps
        )
    }

    nonisolated private static func isPNGFile(url: URL) -> Bool {
        guard let fh = try? FileHandle(forReadingFrom: url) else { return false }
        defer { try? fh.close() }
        guard let hdr = try? fh.read(upToCount: 8), hdr.count == 8 else { return false }
        let b = [UInt8](hdr)
        return b[0] == 0x89 && b[1] == 0x50 && b[2] == 0x4E && b[3] == 0x47
            && b[4] == 0x0D && b[5] == 0x0A && b[6] == 0x1A && b[7] == 0x0A
    }

    nonisolated private static func classifyCategory(lowerRel: String, stem: String) -> AssetCategory {
        let lowerStem = stem.lowercased()
        if lowerRel.contains("/4small/") || lowerStem.hasPrefix("4small") { return .small }
        if lowerRel.contains("/big/") || (lowerStem.hasPrefix("big") && lowerStem.count <= 5) { return .big }
        if lowerRel.contains("/brick/") { return .brick }
        if lowerRel.contains("/bg/") || (lowerStem.hasPrefix("b") && lowerStem.dropFirst().allSatisfy({ $0.isNumber })) { return .bg }
        if lowerRel.contains("/gui2/") { return .gui2 }
        if lowerRel.contains("/gui/") { return .gui }
        if lowerRel.contains("/boss/") { return .boss }
        if lowerRel.contains("/item") { return .item }
        if lowerRel.contains("/eff/") || lowerRel.contains("/effect/") || lowerRel.contains("/fx5") { return .eff }
        return .other
    }

    // MARK: - Image Accessors (Full CGImage + Memory-Safe Thumbnails)
    func filteredAssets(category: AssetCategory, search: String) -> [AssetEntry] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return allAssets.filter { entry in
            let catOK = (category == .all) || (entry.category == category)
            if !catOK { return false }
            if q.isEmpty { return true }
            return entry.name.lowercased().contains(q) || entry.id.lowercased().contains(q)
        }
    }

    func assetEntry(for key: String) -> AssetEntry? {
        return assetByKey[key]
    }

    func cgImage(forKey key: String) -> CGImage? {
        guard let entry = assetByKey[key] else { return nil }
        return loadUIImage(url: entry.url, cacheKey: key)?.cgImage
    }

    func brickCGImage(id: Int) -> CGImage? {
        guard let url = brickUrlById[id] else { return nil }
        return loadUIImage(url: url, cacheKey: "brick_\(id)")?.cgImage
    }

    func brickAssetKey(id: Int) -> String? {
        guard let url = brickUrlById[id] else { return nil }
        return allAssets.first(where: { $0.url == url })?.id
    }

    func hasBrick(id: Int) -> Bool {
        return brickUrlById[id] != nil
    }

    func mapBrickCoverage(_ map: ArmyRawMapData) -> (matched: Int, total: Int) {
        let unique = Set(map.bricks.map { $0.id })
        let matched = unique.filter { brickUrlById[$0] != nil }.count
        return (matched, unique.count)
    }

    func bgAssetKeys(for mapType: Int) -> [String] {
        var keys: [String] = []
        let themesToTry = [mapType, fallbackLegacyTheme(for: mapType), 31, 6]
        for th in themesToTry where th >= 0 {
            for layer in (0...3).reversed() {
                let stem = "b\(th)\(layer)"
                if let url = bgUrlByStem[stem],
                   let entry = allAssets.first(where: { $0.url == url }) {
                    keys.append(entry.id)
                }
            }
            if !keys.isEmpty { break }
        }
        return keys
    }

    private func fallbackLegacyTheme(for mapType: Int) -> Int {
        switch mapType {
        case 20, 26: return 2
        case 21: return 7
        case 22: return 6
        case 23: return 15
        case 24: return 16
        case 25: return 8
        case 27: return 14
        case 28: return 11
        case 29: return 1
        default: return 6
        }
    }

    func spriteImage(id: Int) -> CGImage? {
        guard id > 0 else { return nil }
        let numKey = NSNumber(value: id)
        if let cached = spriteImageCache.object(forKey: numKey) {
            return cached.cgImage
        }

        // 1. Standalone 4Small{id}
        if let url = smallUrlById[id], let ui = loadRawUIImage(url: url) {
            spriteImageCache.setObject(ui, forKey: numKey)
            return ui.cgImage
        }

        // 2. Sub-rect crop from Big{big} using dataImage
        if id < imageRects.count, let rect = imageRects[id] {
            let atlas: CGImage?
            if let cachedAtlas = bigAtlasCG[rect.big] {
                atlas = cachedAtlas
            } else if let bigURL = bigUrlById[rect.big], let ui = loadRawUIImage(url: bigURL), let cg = ui.cgImage {
                bigAtlasCG[rect.big] = cg
                atlas = cg
            } else {
                atlas = nil
            }

            if let atlasCG = atlas {
                let scaleX = CGFloat(atlasCG.width) / 256.0
                let scaleY = CGFloat(atlasCG.height) / 256.0
                let cropRect = CGRect(
                    x: CGFloat(rect.x) * scaleX,
                    y: CGFloat(rect.y) * scaleY,
                    width: CGFloat(rect.w) * scaleX,
                    height: CGFloat(rect.h) * scaleY
                ).integral
                let bounds = CGRect(x: 0, y: 0, width: atlasCG.width, height: atlasCG.height)
                let safe = cropRect.intersection(bounds)
                if !safe.isEmpty, let cropped = atlasCG.cropping(to: safe) {
                    let ui = UIImage(cgImage: cropped)
                    spriteImageCache.setObject(ui, forKey: numKey)
                    return cropped
                }
            }
        }
        return nil
    }

    func shadowCGImage() -> CGImage? {
        if let url = filenameUrlMap["bong"] ?? filenameUrlMap["bong.png"] {
            return loadUIImage(url: url, cacheKey: "ui_bong")?.cgImage
        }
        return nil
    }

    func logicalSize(forKey key: String) -> CGSize {
        guard let cg = cgImage(forKey: key) else { return CGSize(width: 64, height: 64) }
        // Army 3 x4 assets scale by /4; keep minimum usable logical size
        return CGSize(
            width: max(12.0, CGFloat(cg.width) / 4.0),
            height: max(12.0, CGFloat(cg.height) / 4.0)
        )
    }

    func thumbnail(for entry: AssetEntry, maxSide: CGFloat = 64) -> UIImage? {
        let ck = entry.id as NSString
        if let cached = thumbCache.object(forKey: ck) {
            return cached
        }
        guard let ui = loadRawUIImage(url: entry.url) else { return nil }
        let sz = ui.size
        let maxDim = max(sz.width, sz.height)
        if maxDim <= maxSide {
            thumbCache.setObject(ui, forKey: ck)
            return ui
        }
        let ratio = maxSide / max(1, maxDim)
        let target = CGSize(width: max(1, sz.width * ratio), height: max(1, sz.height * ratio))
        let renderer = UIGraphicsImageRenderer(size: target)
        let scaled = renderer.image { _ in
            ui.draw(in: CGRect(origin: .zero, size: target))
        }
        thumbCache.setObject(scaled, forKey: ck)
        return scaled
    }

    private func loadUIImage(url: URL, cacheKey: String) -> UIImage? {
        let ck = cacheKey as NSString
        if let cached = fullImageCache.object(forKey: ck) {
            return cached
        }
        guard let ui = loadRawUIImage(url: url) else { return nil }
        fullImageCache.setObject(ui, forKey: ck)
        return ui
    }

    private func loadRawUIImage(url: URL) -> UIImage? {
        guard let data = try? Data(contentsOf: url) else { return nil }
        return UIImage(data: data)
    }

    func partIndices(forType type: Int) -> [Int] {
        var out: [Int] = []
        for (idx, p) in parts.enumerated() where p.type == type {
            if p.frames.contains(where: { $0.id > 0 }) {
                out.append(idx)
            }
        }
        return out
    }
}
