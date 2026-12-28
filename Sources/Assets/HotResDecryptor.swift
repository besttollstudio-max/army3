import Foundation
import CryptoKit
import CommonCrypto

struct HotResManifestFile: Codable, Sendable {
    let p: String
    let m: String
}

struct HotResManifest: Codable, Sendable {
    let files: [HotResManifestFile]
}

enum HotResDecryptor {
    private static let ldyBytes: [UInt8] = {
        let bfx: [UInt8] = [
            0x02, 0xDE, 0x83, 0xB7, 0xBC, 0x6D, 0x31, 0xD6,
            0x61, 0xA1, 0x46, 0x50, 0xF1, 0xA0, 0x1F, 0xCC,
            0x7A, 0x49, 0x30, 0xB6, 0x64, 0x38, 0x04, 0x83,
            0x44, 0xEE, 0x69, 0x18, 0x51, 0x78, 0xA8, 0x57
        ]
        let hdn: [UInt8] = [
            0xC6, 0xA6, 0x9B, 0x84, 0xFE, 0x86, 0x15, 0x40,
            0xA7, 0x86, 0xB5, 0x9D, 0xFA, 0x8A, 0x12, 0xB9,
            0x86, 0xD3, 0x51, 0x0A, 0x87, 0x19, 0xD9, 0x6D,
            0x56, 0x70, 0x93, 0x46, 0xCD, 0x50, 0xE0, 0x7F
        ]
        var out = [UInt8](repeating: 0, count: 32)
        for i in 0..<32 {
            out[i] = hdn[i] ^ bfx[i]
        }
        return out
    }()

    nonisolated static func derive(tag: UInt8, path: String) -> [UInt8] {
        var payload = Data()
        payload.reserveCapacity(33 + path.utf8.count)
        payload.append(contentsOf: ldyBytes)
        payload.append(tag)
        payload.append(contentsOf: path.utf8)
        let digest = SHA256.hash(data: payload)
        return Array(digest)
    }

    nonisolated static func hashPath(_ logicalPath: String) -> String {
        let digest = derive(tag: 0, path: logicalPath)
        let hexChars: [UInt8] = Array("0123456789abcdef".utf8)
        var out = [UInt8]()
        out.reserveCapacity(32)
        for i in 0..<16 {
            let b = digest[i]
            out.append(hexChars[Int(b >> 4)])
            out.append(hexChars[Int(b & 0x0F)])
        }
        return String(bytes: out, encoding: .ascii) ?? ""
    }

    nonisolated static func decrypt(encryptedData: Data, logicalPath: String) -> Data? {
        guard !encryptedData.isEmpty, encryptedData.count % kCCBlockSizeAES128 == 0 else {
            return nil
        }
        let key = derive(tag: 1, path: logicalPath)
        let iv = Array(derive(tag: 2, path: logicalPath).prefix(16))

        let outCapacity = encryptedData.count + kCCBlockSizeAES128
        var outBuffer = [UInt8](repeating: 0, count: outCapacity)
        var numBytesDecrypted: Int = 0

        let status: CCCryptorStatus = encryptedData.withUnsafeBytes { encPtr in
            guard let encBase = encPtr.baseAddress else { return CCCryptorStatus(kCCParamError) }
            return CCCrypt(
                CCOperation(kCCDecrypt),
                CCAlgorithm(kCCAlgorithmAES),
                CCOptions(kCCOptionPKCS7Padding),
                key,
                kCCKeySizeAES256,
                iv,
                encBase,
                encryptedData.count,
                &outBuffer,
                outCapacity,
                &numBytesDecrypted
            )
        }

        guard status == kCCSuccess, numBytesDecrypted >= 8 else { return nil }
        guard outBuffer[0] == 0x89, outBuffer[1] == 0x50, outBuffer[2] == 0x4E, outBuffer[3] == 0x47 else {
            return nil
        }
        return Data(bytes: outBuffer, count: numBytesDecrypted)
    }

    nonisolated static func decryptFile(at url: URL, logicalPath: String) -> Data? {
        guard let raw = try? Data(contentsOf: url) else { return nil }
        return decrypt(encryptedData: raw, logicalPath: logicalPath)
    }

    nonisolated static func loadBundledPaths() -> [String] {
        guard let url = Bundle.main.url(forResource: "hot_paths", withExtension: "txt"),
              let txt = try? String(contentsOf: url, encoding: .utf8) else {
            return []
        }
        return txt.split(whereSeparator: \.isNewline)
            .map { String($0).trimmingCharacters(in: .whitespaces) }
            .filter { !$0.isEmpty }
    }

    nonisolated static func extractDLLCandidatePaths(dllURL: URL) -> [String] {
        guard let data = try? Data(contentsOf: dllURL), data.count > 1024 else { return [] }
        let bytes = [UInt8](data)
        let n = bytes.count
        var rawStrings: Set<String> = []

        var i = 0
        var buf: [UInt8] = []
        buf.reserveCapacity(64)
        while i + 1 < n {
            let lo = bytes[i]
            let hi = bytes[i + 1]
            if hi == 0 && lo >= 32 && lo <= 126 {
                buf.append(lo)
                i += 2
            } else {
                if buf.count >= 2 && buf.count <= 64 {
                    if let s = String(bytes: buf, encoding: .ascii), (s.contains("/") || s.hasSuffix(".png")) {
                        rawStrings.insert(s)
                    }
                }
                buf.removeAll(keepingCapacity: true)
                i += (hi == 0 ? 2 : 1)
            }
        }

        var cands: Set<String> = []
        for s in rawStrings {
            var c = s.trimmingCharacters(in: .whitespacesAndNewlines)
            if c.hasSuffix(".png") { c = String(c.dropLast(4)) }
            while c.hasPrefix("/") { c.removeFirst() }
            if c.isEmpty { continue }
            if c.hasPrefix("x4/") {
                cands.insert(c)
            } else {
                cands.insert("x4/\(c)")
            }
        }
        return Array(cands)
    }

    nonisolated static func normalizeCandidates(from userInput: String) -> [String] {
        var clean = userInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return [] }
        if clean.lowercased().hasSuffix(".png") {
            clean = String(clean.dropLast(4))
        }
        while clean.hasPrefix("/") { clean.removeFirst() }
        if clean.hasPrefix("x4/") {
            return [clean]
        }

        var out: [String] = ["x4/\(clean)"]
        if !clean.contains("/") {
            for folder in ["bg", "boss", "brick", "eff", "effect", "font", "fx58", "fx59", "gui", "gui2", "item", "itemrpg", "itemrpg2", "itemrpg3", "itemrpg4", "map", "mb", "small"] {
                out.append("x4/\(folder)/\(clean)")
            }
        }
        return out
    }
}
