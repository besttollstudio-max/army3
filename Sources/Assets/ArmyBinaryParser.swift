import Foundation

enum ArmyBinaryParser {
    private static func readInt16BE(_ data: Data, at pos: Int) -> Int16 {
        let b0 = UInt16(data[pos])
        let b1 = UInt16(data[pos + 1])
        return Int16(bitPattern: (b0 << 8) | b1)
    }

    private static func readUInt16BE(_ data: Data, at pos: Int) -> UInt16 {
        let b0 = UInt16(data[pos])
        let b1 = UInt16(data[pos + 1])
        return (b0 << 8) | b1
    }

    private static func readInt8(_ data: Data, at pos: Int) -> Int8 {
        return Int8(bitPattern: data[pos])
    }

    // MARK: - dataPart (563 character parts with exact TeaMobi type frame lengths)
    static func parseDataPart(_ raw: Data) -> [ArmyPartData] {
        guard raw.count >= 2 else { return [] }
        let s = raw.startIndex
        let count = Int(readInt16BE(raw, at: s))
        guard count > 0 && count <= 5000 else { return [] }

        let candidates: [[Int: Int]] = [
            [0: 4, 1: 10, 2: 10, 3: 7, 4: 2, 5: 1],
            [0: 4, 1: 8,  2: 2,  3: 1],
            [0: 4, 1: 10, 2: 2,  3: 1],
            [0: 4, 1: 11, 2: 2,  3: 1]
        ]

        for table in candidates {
            if let parsed = tryParseDataPart(raw, count: count, frameCounts: table) {
                return parsed
            }
        }
        return []
    }

    private static func tryParseDataPart(_ raw: Data, count: Int, frameCounts: [Int: Int]) -> [ArmyPartData]? {
        var pos = raw.startIndex + 2
        let end = raw.startIndex + raw.count
        var out: [ArmyPartData] = []
        out.reserveCapacity(count)

        for _ in 0..<count {
            guard pos < end else { return nil }
            let pType = Int(readInt8(raw, at: pos))
            pos += 1
            guard let nFrames = frameCounts[pType] else { return nil }
            guard pos + nFrames * 4 <= end else { return nil }
            var frames: [ArmyPartFrame] = []
            frames.reserveCapacity(nFrames)
            for _ in 0..<nFrames {
                let imgId = Int(readInt16BE(raw, at: pos))
                let dx = Int(readInt8(raw, at: pos + 2))
                let dy = Int(readInt8(raw, at: pos + 3))
                pos += 4
                frames.append(ArmyPartFrame(id: imgId, dx: dx, dy: dy))
            }
            out.append(ArmyPartData(type: pType, frames: frames))
        }
        return pos == end ? out : nil
    }

    // MARK: - dataImage (2,089 sub-rects inside Big0..Big4 atlases)
    static func parseDataImage(_ raw: Data) -> [ArmyBigRect?] {
        guard raw.count >= 2 else { return [] }
        let s = raw.startIndex
        let end = s + raw.count
        let count = Int(readInt16BE(raw, at: s))
        guard count > 0 && count <= 20000 else { return [] }

        var pos = s + 2
        var out: [ArmyBigRect?] = []
        out.reserveCapacity(count)

        for _ in 0..<count {
            guard pos + 9 <= end else { break }
            let bigId = Int(raw[pos])
            let x = Int(readInt16BE(raw, at: pos + 1))
            let y = Int(readInt16BE(raw, at: pos + 3))
            let w = Int(readInt16BE(raw, at: pos + 5))
            let h = Int(readInt16BE(raw, at: pos + 7))
            pos += 9
            if x >= 0 && x < 256 && y >= 0 && y < 256 && w > 0 && w < 256 && h > 0 && h < 256 {
                out.append(ArmyBigRect(big: bigId, x: x, y: y, w: w, h: h))
            } else {
                out.append(nil)
            }
        }
        return out
    }

    // MARK: - dataMap (54 original Army 3 maps with dimensions, names & bricks)
    static func parseDataMap(_ raw: Data) -> [ArmyRawMapData] {
        guard raw.count >= 1 else { return [] }
        let s = raw.startIndex
        let end = s + raw.count
        let num = Int(raw[s])
        var pos = s + 1
        var maps: [ArmyRawMapData] = []
        maps.reserveCapacity(num)

        for _ in 0..<num {
            guard pos + 3 <= end else { break }
            let mapId = Int(readInt8(raw, at: pos))
            let dataLen = Int(readUInt16BE(raw, at: pos + 1))
            pos += 3
            guard pos + dataLen <= end else { break }
            let mStart = pos
            pos += dataLen

            var name = "Map \(mapId)"
            if pos + 2 <= end {
                let slen = Int(readUInt16BE(raw, at: pos))
                pos += 2
                if pos + slen <= end {
                    let sub = raw.subdata(in: pos..<(pos + slen))
                    if let decoded = String(data: sub, encoding: .utf8), !decoded.isEmpty {
                        name = decoded
                    }
                    pos += slen
                }
            }

            var bgId = -1
            var mapType = 0
            if pos + 3 <= end {
                bgId = Int(readInt16BE(raw, at: pos))
                mapType = Int(readInt8(raw, at: pos + 2))
                pos += 3
            }

            var mw = 900
            var mh = 640
            var bricks: [ArmyMapBrick] = []
            if dataLen >= 5 {
                let w0 = Int(readUInt16BE(raw, at: mStart))
                let h0 = Int(readUInt16BE(raw, at: mStart + 2))
                if w0 >= 200 && w0 <= 4000 && h0 >= 150 && h0 <= 2400 {
                    mw = w0
                    mh = h0
                }
                let nBricks = Int(raw[mStart + 4])
                var bp = mStart + 5
                let mEnd = mStart + dataLen
                bricks.reserveCapacity(nBricks)
                for _ in 0..<nBricks {
                    guard bp + 5 <= mEnd else { break }
                    let bid = Int(raw[bp])
                    let bx = Int(readInt16BE(raw, at: bp + 1))
                    let by = Int(readInt16BE(raw, at: bp + 3))
                    bp += 5
                    bricks.append(ArmyMapBrick(id: bid, x: bx, y: by))
                }
            }

            maps.append(ArmyRawMapData(
                id: mapId,
                name: name,
                bg: bgId,
                mapType: mapType,
                w: mw,
                h: mh,
                bricks: bricks
            ))
        }
        return maps
    }
}
