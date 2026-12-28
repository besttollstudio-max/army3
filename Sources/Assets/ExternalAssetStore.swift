import Foundation
import UIKit
import CoreGraphics

@MainActor
final class ExternalAssetStore: ObservableObject {
    @Published var folderName: String = "Chưa nạp thư mục"
    @Published var isConnected: Bool = false
    @Published var isScanning: Bool = false
    @Published var statusLine: String = "Bấm 'NẠP Mobi Army 3' để đọc thẳng thư mục game (tự giải mã AES)"

    @Published var allAssets: [AssetEntry] = []
    @Published var categoryCounts: [AssetCategory: Int] = [:]
    @Published var sequenceGroups: [AssetSequenceGroup] = []
    @Published var parts: [ArmyPartData] = []
    @Published var imageRects: [ArmyBigRect?] = []
    @Published var maps: [ArmyRawMapData] = []

    @Published var hotTotalCount: Int = 0
    @Published var hotDecryptedCount: Int = 0
    @Published var customUnlockedPaths: [String] = []

    private var assetByKey: [String: AssetEntry] = [:]
    private var smallUrlById: [Int: URL] = [:]
    private var bigUrlById: [Int: URL] = [:]
    private var brickEntryById: [Int: AssetEntry] = [:]
    private var bgEntryByStem: [String: AssetEntry] = [:]
    private var filenameEntryMap: [String: AssetEntry] = [:]
    private var lockedHashToURL: [String: URL] = [:]

    private var activeRootURL: URL?
    private var hasSecurityAccess: Bool = false

    private let fullImageCache = NSCache<NSString, UIImage>()
    private let thumbCache = NSCache<NSString, UIImage>()
    private let spriteImageCache = NSCache<NSNumber, UIImage>()
    private let sliceCache = NSCache<NSString, UIImage>()
    private var bigAtlasCG: [Int: CGImage] = [:]

    private let bookmarkKey = "armystudio_folder_bookmark_v1"
    private let customPathsKey = "armystudio_custom_hot_paths_v1"

    init() {
        fullImageCache.countLimit = 220
        thumbCache.countLimit = 450
        spriteImageCache.countLimit = 400
        sliceCache.countLimit = 450
        loadSavedCustomPaths()
    }

    var lockedHotCount: Int {
        max(0, hotTotalCount - hotDecryptedCount)
    }

    var summaryBadgeText: String {
        if isScanning { return "ĐANG QUÉT & GIẢI MÃ..." }
        if !isConnected { return "CHƯA NẠP GAME" }
        if hotTotalCount > 0 {
            return "\(allAssets.count) PNG · AES \(hotDecryptedCount)/\(hotTotalCount) · \(maps.count) MAP"
        }
        return "\(allAssets.count) PNG · \(sequenceGroups.count) CHUỖI · \(parts.count) PART · \(maps.count) MAP"
    }

    private func loadSavedCustomPaths() {
        if let data = KeychainStore.loadData(for: customPathsKey),
           let list = try? JSONDecoder().decode([String].self, from: data) {
            customUnlockedPaths = list
        }
    }

    private func persistCustomPaths() {
        if let data = try? JSONEncoder().encode(customUnlockedPaths) {
            KeychainStore.saveData(data, for: customPathsKey)
        }
    }

    func restoreSavedFolderIfAvailable() {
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

        if let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first {
            for folderCandidate in ["Mobi Army 3", "out_army"] {
                let candidate = docs.appendingPathComponent(folderCandidate, isDirectory: true)
                if FileManager.default.fileExists(atPath: candidate.path) {
                    mountFolder(url: candidate, saveBookmark: false)
                    return
                }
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
        statusLine = "Đang quét & giải mã trực tiếp \(root.lastPathComponent)..."

        fullImageCache.removeAllObjects()
        thumbCache.removeAllObjects()
        spriteImageCache.removeAllObjects()
        sliceCache.removeAllObjects()
        bigAtlasCG.removeAll()

        let extraSavedPaths = customUnlockedPaths

        Task.detached(priority: .userInitiated) {
            let bundledPaths = HotResDecryptor.loadBundledPaths()
            let seedPaths = bundledPaths + extraSavedPaths
            let result = Self.performDirectoryScan(root: root, seedPaths: seedPaths)
            await MainActor.run {
                self.allAssets = result.entries
                self.categoryCounts = result.counts
                self.sequenceGroups = result.sequenceGroups
                self.assetByKey = result.byKey
                self.smallUrlById = result.smallById
                self.bigUrlById = result.bigById
                self.brickEntryById = result.brickById
                self.bgEntryByStem = result.bgByStem
                self.filenameEntryMap = result.byFilename
                self.lockedHashToURL = result.lockedHashToURL
                self.hotTotalCount = result.hotTotalCount
                self.hotDecryptedCount = result.hotDecryptedCount
                self.parts = result.parts
                self.imageRects = result.imageRects
                self.maps = result.maps
                self.isConnected = !result.entries.isEmpty || !result.parts.isEmpty || !result.maps.isEmpty
                self.isScanning = false
                if self.isConnected {
                    if result.hotTotalCount > 0 {
                        self.statusLine = "Đọc thẳng xong: \(result.entries.count) PNG (giải mã AES \(result.hotDecryptedCount)/\(result.hotTotalCount)), \(result.parts.count) part, \(result.maps.count) map!"
                    } else {
                        self.statusLine = "Đã đọc: \(result.entries.count) PNG, \(result.sequenceGroups.count) chuỗi, \(result.parts.count) part, \(result.maps.count) map!"
                    }
                } else {
                    self.statusLine = "Không thấy ảnh hoặc data — hãy chọn thư mục 'Mobi Army 3' hoặc 'out_army'!"
                }
            }
        }
    }

    func tryUnlockCustomPath(_ input: String) -> (unlocked: Bool, message: String) {
        let candidates = HotResDecryptor.normalizeCandidates(from: input)
        guard !candidates.isEmpty else {
            return (false, "Hãy nhập tên file (ví dụ: boss/robot_arm hoặc item/s1)")
        }
        guard !lockedHashToURL.isEmpty else {
            return (false, "Không có file mã hóa đang khóa nào trong thư mục hiện tại.")
        }

        for cand in candidates {
            let hp = HotResDecryptor.hashPath(cand)
            if let fileURL = lockedHashToURL[hp] {
                guard let plain = HotResDecryptor.decryptFile(at: fileURL, logicalPath: cand) else {
                    continue
                }
                lockedHashToURL.removeValue(forKey: hp)
                if !customUnlockedPaths.contains(cand) {
                    customUnlockedPaths.append(cand)
                    persistCustomPaths()
                }

                let relPath = "\(cand).png"
                let stem = (cand as NSString).lastPathComponent
                let cat = Self.classifyCategory(lowerRel: "/\(relPath.lowercased())", stem: stem)
                let entry = AssetEntry(
                    id: relPath,
                    name: stem,
                    category: cat,
                    url: fileURL,
                    fileSize: plain.count,
                    encryptedPath: cand
                )

                allAssets.append(entry)
                allAssets.sort { a, b in
                    if a.category != b.category { return a.category.rawValue < b.category.rawValue }
                    return a.name.localizedStandardCompare(b.name) == .orderedAscending
                }
                categoryCounts[cat, default: 0] += 1
                categoryCounts[.all] = allAssets.count
                assetByKey[relPath] = entry
                filenameEntryMap[stem.lowercased()] = entry
                filenameEntryMap["\(stem.lowercased()).png"] = entry
                if cat == .brick, let brId = Int(stem) {
                    brickEntryById[brId] = entry
                } else if cat == .bg {
                    bgEntryByStem[stem.lowercased()] = entry
                }
                hotDecryptedCount += 1
                sequenceGroups = Self.buildSequenceGroups(from: allAssets)
                if let ui = UIImage(data: plain) {
                    fullImageCache.setObject(ui, forKey: relPath as NSString)
                }
                return (true, "MỞ KHÓA THÀNH CÔNG: \(cand).png (\(plain.count / 1024) KB)!")
            }
        }
        return (false, "Chưa khớp mã SHA-256 trong x4.json — thử tên hoặc thư mục khác.")
    }

    private struct ScanOutput: Sendable {
        var entries: [AssetEntry]
        var counts: [AssetCategory: Int]
        var sequenceGroups: [AssetSequenceGroup]
        var byKey: [String: AssetEntry]
        var smallById: [Int: URL]
        var bigById: [Int: URL]
        var brickById: [Int: AssetEntry]
        var bgByStem: [String: AssetEntry]
        var byFilename: [String: AssetEntry]
        var lockedHashToURL: [String: URL]
        var hotTotalCount: Int
        var hotDecryptedCount: Int
        var parts: [ArmyPartData]
        var imageRects: [ArmyBigRect?]
        var maps: [ArmyRawMapData]
    }

    nonisolated private static func performDirectoryScan(root: URL, seedPaths: [String]) -> ScanOutput {
        let fm = FileManager.default
        let keys: [URLResourceKey] = [.isRegularFileKey, .fileSizeKey]
        let rootPath = root.standardizedFileURL.path

        var entries: [AssetEntry] = []
        var counts: [AssetCategory: Int] = [:]
        var byKey: [String: AssetEntry] = [:]
        var smallById: [Int: URL] = [:]
        var bigById: [Int: URL] = [:]
        var brickById: [Int: AssetEntry] = [:]
        var bgByStem: [String: AssetEntry] = [:]
        var byFilename: [String: AssetEntry] = [:]
        var plainLogicalPaths: Set<String> = []

        var dataPartURL: URL?
        var dataImageURL: URL?
        var dataMapURL: URL?
        var x4JsonURL: URL?
        var dllURL: URL?
        var encryptedMToURL: [String: (url: URL, size: Int)] = [:]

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

                if lowerName == "datapart" { dataPartURL = fileURL; continue }
                if lowerName == "dataimage" { dataImageURL = fileURL; continue }
                if lowerName == "datamap" { dataMapURL = fileURL; continue }
                if lowerName == "x4.json" { x4JsonURL = fileURL; continue }
                if lowerName == "gamelogic.dll" { dllURL = fileURL; continue }

                if lowerRel.contains("hot/res/files/") {
                    if lowerName.hasSuffix(".png") {
                        let mHash = String(fileName.dropLast(4))
                        encryptedMToURL[mHash] = (url: fileURL, size: fileSize)
                    }
                    continue
                }

                let ext = fileURL.pathExtension.lowercased()
                if ["py", "txt", "json", "dll", "zip", "md", "yml", "plist", "swift", "log"].contains(ext) {
                    continue
                }
                if ext != "png" {
                    guard fileSize >= 24, isPNGFile(url: fileURL) else { continue }
                }

                let stem = ext == "png" ? fileURL.deletingPathExtension().lastPathComponent : fileName
                let cat = classifyCategory(lowerRel: "/\(lowerRel)", stem: stem)

                let entry = AssetEntry(
                    id: relPath,
                    name: stem,
                    category: cat,
                    url: fileURL,
                    fileSize: fileSize,
                    encryptedPath: nil
                )
                entries.append(entry)
                counts[cat, default: 0] += 1
                byKey[relPath] = entry
                byFilename[lowerName] = entry
                byFilename[stem.lowercased()] = entry

                if let range = lowerRel.range(of: "x4/") {
                    var x4Logical = String(relPath[range.lowerBound...])
                    if x4Logical.lowercased().hasSuffix(".png") {
                        x4Logical = String(x4Logical.dropLast(4))
                    }
                    plainLogicalPaths.insert(x4Logical)
                }

                let lowerStem = stem.lowercased()
                if lowerStem.hasPrefix("4small"), let sid = Int(lowerStem.dropFirst(6)) {
                    smallById[sid] = fileURL
                } else if lowerStem.hasPrefix("big"), let bid = Int(lowerStem.dropFirst(3)), bid >= 0 && bid < 16 {
                    bigById[bid] = fileURL
                } else if cat == .brick, let brId = Int(stem) {
                    brickById[brId] = entry
                } else if cat == .bg {
                    bgByStem[lowerStem] = entry
                }
            }
        }

        var hotTotal = 0
        var hotDecrypted = 0
        var lockedHashToURL: [String: URL] = [:]

        if let x4URL = x4JsonURL,
           let x4Data = try? Data(contentsOf: x4URL),
           let manifest = try? JSONDecoder().decode(HotResManifest.self, from: x4Data),
           !encryptedMToURL.isEmpty {
            hotTotal = manifest.files.count

            var pHashToInfo: [String: (url: URL, size: Int)] = [:]
            pHashToInfo.reserveCapacity(manifest.files.count)
            for mf in manifest.files {
                if let info = encryptedMToURL[mf.m] {
                    pHashToInfo[mf.p] = info
                }
            }

            var candidateSet = Set(seedPaths)
            if let dll = dllURL {
                for dyn in HotResDecryptor.extractDLLCandidatePaths(dllURL: dll) {
                    candidateSet.insert(dyn)
                }
            }

            var matchedHashes: Set<String> = []
            for logicalPath in candidateSet {
                let hp = HotResDecryptor.hashPath(logicalPath)
                guard !matchedHashes.contains(hp), let encInfo = pHashToInfo[hp] else {
                    continue
                }
                matchedHashes.insert(hp)
                hotDecrypted += 1

                if plainLogicalPaths.contains(logicalPath) {
                    continue
                }

                let relPath = "\(logicalPath).png"
                let stem = (logicalPath as NSString).lastPathComponent
                let cat = classifyCategory(lowerRel: "/\(relPath.lowercased())", stem: stem)

                let entry = AssetEntry(
                    id: relPath,
                    name: stem,
                    category: cat,
                    url: encInfo.url,
                    fileSize: encInfo.size,
                    encryptedPath: logicalPath
                )
                entries.append(entry)
                counts[cat, default: 0] += 1
                byKey[relPath] = entry
                byFilename[stem.lowercased()] = entry
                byFilename["\(stem.lowercased()).png"] = entry

                if cat == .brick, let brId = Int(stem) {
                    brickById[brId] = entry
                } else if cat == .bg {
                    bgByStem[stem.lowercased()] = entry
                }
            }

            for (hp, info) in pHashToInfo where !matchedHashes.contains(hp) {
                lockedHashToURL[hp] = info.url
            }
        }

        entries.sort { a, b in
            if a.category != b.category {
                return a.category.rawValue < b.category.rawValue
            }
            return a.name.localizedStandardCompare(b.name) == .orderedAscending
        }
        counts[.all] = entries.count

        let sequenceGroups = buildSequenceGroups(from: entries)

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
            maps.sort { a, b in
                let aReady = !a.bricks.isEmpty && a.bricks.allSatisfy { brickById[$0.id] != nil }
                let bReady = !b.bricks.isEmpty && b.bricks.allSatisfy { brickById[$0.id] != nil }
                if aReady != bReady { return aReady }
                return a.id < b.id
            }
        }

        return ScanOutput(
            entries: entries,
            counts: counts,
            sequenceGroups: sequenceGroups,
            byKey: byKey,
            smallById: smallById,
            bigById: bigById,
            brickById: brickById,
            bgByStem: bgByStem,
            byFilename: byFilename,
            lockedHashToURL: lockedHashToURL,
            hotTotalCount: hotTotal,
            hotDecryptedCount: hotDecrypted,
            parts: parts,
            imageRects: rects,
            maps: maps
        )
    }

    nonisolated private static func buildSequenceGroups(from entries: [AssetEntry]) -> [AssetSequenceGroup] {
        var buckets: [String: (display: String, category: AssetCategory, items: [(index: Int, entry: AssetEntry)])] = [:]

        for entry in entries {
            if entry.category == .small || entry.category == .big || entry.category == .brick {
                continue
            }
            guard let parsed = SpriteSheetAnalyzer.sequenceKey(for: entry.name) else {
                continue
            }
            if entry.category == .bg {
                let lowerP = parsed.prefix.lowercased()
                if lowerP.hasPrefix("b") && lowerP.dropFirst().allSatisfy({ $0.isNumber }) {
                    continue
                }
            }

            let folder = (entry.id as NSString).deletingLastPathComponent
            let bucketKey = "\(folder)|\(parsed.prefix.lowercased())"
            if buckets[bucketKey] == nil {
                buckets[bucketKey] = (display: parsed.prefix, category: entry.category, items: [])
            }
            buckets[bucketKey]?.items.append((index: parsed.index, entry: entry))
        }

        var groups: [AssetSequenceGroup] = []
        for (key, val) in buckets where val.items.count >= 2 {
            let sortedEntries = val.items
                .sorted { a, b in
                    if a.index != b.index { return a.index < b.index }
                    return a.entry.name < b.entry.name
                }
                .map { $0.entry }
            groups.append(AssetSequenceGroup(
                id: key,
                displayName: val.display,
                category: val.category,
                entries: sortedEntries
            ))
        }

        let priority: [AssetCategory: Int] = [
            .eff: 0, .boss: 1, .item: 2, .bg: 3, .gui2: 4, .gui: 5, .other: 6
        ]
        groups.sort { a, b in
            let pa = priority[a.category] ?? 9
            let pb = priority[b.category] ?? 9
            if pa != pb { return pa < pb }
            return a.displayName.localizedStandardCompare(b.displayName) == .orderedAscending
        }
        return groups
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

    func filteredAssets(category: AssetCategory, search: String) -> [AssetEntry] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        return allAssets.filter { entry in
            let catOK = (category == .all) || (entry.category == category)
            if !catOK { return false }
            if q.isEmpty { return true }
            return entry.name.lowercased().contains(q) || entry.id.lowercased().contains(q)
        }
    }

    func filteredSequenceGroups(search: String) -> [AssetSequenceGroup] {
        let q = search.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !q.isEmpty else { return sequenceGroups }
        return sequenceGroups.filter {
            $0.displayName.lowercased().contains(q) || $0.category.rawValue.lowercased().contains(q)
        }
    }

    func siblingSequenceEntries(for assetKey: String) -> [AssetEntry] {
        guard let entry = assetByKey[assetKey],
              let parsed = SpriteSheetAnalyzer.sequenceKey(for: entry.name) else {
            return []
        }
        let folder = (entry.id as NSString).deletingLastPathComponent
        let targetPrefix = parsed.prefix.lowercased()

        let matched = allAssets.compactMap { cand -> (Int, AssetEntry)? in
            let candFolder = (cand.id as NSString).deletingLastPathComponent
            guard candFolder == folder,
                  let cp = SpriteSheetAnalyzer.sequenceKey(for: cand.name),
                  cp.prefix.lowercased() == targetPrefix else {
                return nil
            }
            return (cp.index, cand)
        }
        return matched.sorted { $0.0 < $1.0 }.map { $0.1 }
    }

    func assetsInSameCategory(as assetKey: String?, limit: Int = 50) -> [AssetEntry] {
        guard let key = assetKey, let base = assetByKey[key] else {
            return Array(allAssets.prefix(limit))
        }
        let baseFolder = (base.id as NSString).deletingLastPathComponent
        let sameFolder = allAssets.filter { ($0.id as NSString).deletingLastPathComponent == baseFolder }
        if !sameFolder.isEmpty {
            return Array(sameFolder.prefix(limit))
        }
        let sameCat = allAssets.filter { $0.category == base.category }
        return Array(sameCat.prefix(limit))
    }

    func assetEntry(for key: String) -> AssetEntry? {
        return assetByKey[key]
    }

    func cgImage(forKey key: String) -> CGImage? {
        guard let entry = assetByKey[key] else { return nil }
        return loadUIImage(entry: entry, cacheKey: key)?.cgImage
    }

    func brickCGImage(id: Int) -> CGImage? {
        guard let entry = brickEntryById[id] else { return nil }
        return loadUIImage(entry: entry, cacheKey: "brick_\(id)")?.cgImage
    }

    func brickAssetKey(id: Int) -> String? {
        return brickEntryById[id]?.id
    }

    func hasBrick(id: Int) -> Bool {
        return brickEntryById[id] != nil
    }

    func mapBrickCoverage(_ map: ArmyRawMapData) -> (matched: Int, total: Int) {
        let unique = Set(map.bricks.map { $0.id })
        let matched = unique.filter { brickEntryById[$0] != nil }.count
        return (matched, unique.count)
    }

    func bgAssetKeys(for mapType: Int) -> [String] {
        var keys: [String] = []
        let themesToTry = [mapType, fallbackLegacyTheme(for: mapType), 31, 6]
        for th in themesToTry where th >= 0 {
            for layer in (0...3).reversed() {
                let stem = "b\(th)\(layer)"
                if let entry = bgEntryByStem[stem] {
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

        if let url = smallUrlById[id], let ui = loadPlainUIImage(url: url) {
            spriteImageCache.setObject(ui, forKey: numKey)
            return ui.cgImage
        }

        if id < imageRects.count, let rect = imageRects[id] {
            let atlas: CGImage?
            if let cachedAtlas = bigAtlasCG[rect.big] {
                atlas = cachedAtlas
            } else if let bigURL = bigUrlById[rect.big], let ui = loadPlainUIImage(url: bigURL), let cg = ui.cgImage {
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

    func resolveNodeBaseCGImage(node: SceneNode) -> CGImage? {
        if let key = node.assetKey {
            return cgImage(forKey: key)
        } else if let brId = node.brickId {
            return brickCGImage(id: brId)
        } else if let spId = node.spriteId {
            return spriteImage(id: spId)
        }
        return nil
    }

    func spriteSheetSlice(for node: SceneNode, cols: Int, rows: Int, frameIndex: Int) -> CGImage? {
        let baseToken: String
        if let key = node.assetKey { baseToken = key }
        else if let brId = node.brickId { baseToken = "brick_\(brId)" }
        else if let spId = node.spriteId { baseToken = "sprite_\(spId)" }
        else { return nil }

        let cacheKey = "\(baseToken)|\(cols)|\(rows)|\(frameIndex)" as NSString
        if let cached = sliceCache.object(forKey: cacheKey) {
            return cached.cgImage
        }
        guard let fullCG = resolveNodeBaseCGImage(node: node),
              let cropped = SpriteSheetAnalyzer.cropFrame(from: fullCG, cols: cols, rows: rows, frameIndex: frameIndex) else {
            return nil
        }
        sliceCache.setObject(UIImage(cgImage: cropped), forKey: cacheKey)
        return cropped
    }

    func autoDetectSpriteSheet(for node: SceneNode) -> SpriteSheetConfig? {
        guard let fullCG = resolveNodeBaseCGImage(node: node) else { return nil }
        return SpriteSheetAnalyzer.detectGrid(image: fullCG)
    }

    func shadowCGImage() -> CGImage? {
        if let entry = filenameEntryMap["bong"] ?? filenameEntryMap["bong.png"] {
            return loadUIImage(entry: entry, cacheKey: "ui_bong")?.cgImage
        }
        return nil
    }

    func logicalSize(forKey key: String) -> CGSize {
        guard let cg = cgImage(forKey: key) else { return CGSize(width: 64, height: 64) }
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
        guard let ui = decodeUIImage(for: entry) else { return nil }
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

    private func loadUIImage(entry: AssetEntry, cacheKey: String) -> UIImage? {
        let ck = cacheKey as NSString
        if let cached = fullImageCache.object(forKey: ck) {
            return cached
        }
        guard let ui = decodeUIImage(for: entry) else { return nil }
        fullImageCache.setObject(ui, forKey: ck)
        return ui
    }

    private func decodeUIImage(for entry: AssetEntry) -> UIImage? {
        if let encPath = entry.encryptedPath {
            guard let plain = HotResDecryptor.decryptFile(at: entry.url, logicalPath: encPath) else {
                return nil
            }
            return UIImage(data: plain)
        }
        return loadPlainUIImage(url: entry.url)
    }

    private func loadPlainUIImage(url: URL) -> UIImage? {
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
