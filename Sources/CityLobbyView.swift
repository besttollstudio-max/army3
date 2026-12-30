import SwiftUI
import UIKit

/// Sảnh Chính Mobi Army 3 — mặc định Nền Thành Phố Hiện Đại (bgId=34) chuẩn hiệu ứng đầy đủ (chưa có NPC),
/// kèm nút chuyển nhanh Ngày/Chiều/Đêm và Thành Phố/Căn Cứ góc trên phải.
struct CityLobbyView: View {
    let playerName: String
    let loadout: ArmyClassicLoadout
    let onExitToSelect: () -> Void

    @StateObject private var engine: CityLobbyEngine
    @State private var theme: LobbyThemeKind = .city
    @State private var timeOfDay: LobbyTimeOfDay = .day

    init(playerName: String, loadout: ArmyClassicLoadout, onExitToSelect: @escaping () -> Void) {
        self.playerName = playerName
        self.loadout = loadout
        self.onExitToSelect = onExitToSelect
        _engine = StateObject(wrappedValue: CityLobbyEngine(playerName: playerName, loadout: loadout))
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let s = max(size.height / CityLobbyEngine.virtualHeight, 0.01)
            let uiScale = min(max(s, 0.78), 1.32)
            let visibleW = size.width / s
            let halfW = visibleW * 0.5
            let maxCamX = max(halfW, CityLobbyEngine.worldWidth - halfW)
            let clampedCamX = min(max(engine.cameraX, halfW), maxCamX)
            let viewMinX = clampedCamX - halfW
            let floorScreenY = CityLobbyEngine.floorTopY * s

            let leadPad = max(proxy.safeAreaInsets.leading + 10.0, 28.0 * uiScale)
            let trailPad = max(proxy.safeAreaInsets.trailing + 10.0, 28.0 * uiScale)
            let bottomPad = max(proxy.safeAreaInsets.bottom + 8.0, 18.0 * uiScale)
            let topLeadPad = max(proxy.safeAreaInsets.leading + 10.0, 40.0 * uiScale)
            let topTrailPad = max(proxy.safeAreaInsets.trailing + 10.0, 22.0 * uiScale)

            ZStack {
                // 1. Hậu cảnh Sảnh Chính: Thành Phố bgId=34 (đủ hiệu ứng) hoặc Căn Cứ bgId=18
                Group {
                    if theme == .city {
                        ArmyCityLobbyBgView(scrollX: viewMinX, worldScale: s, timeOfDay: timeOfDay)
                    } else {
                        ArmyClassicBaseBgView(scrollX: viewMinX, worldScale: s)
                    }
                }
                .frame(width: size.width, height: floorScreenY + 4.0)
                .clipped()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                // 2. Sàn gạch map1 + 7 đạo cụ thành phố/căn cứ + đèn trạm động + nhân vật 30-frame gốc (chưa có NPC)
                CityLobbyWorldCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    worldScale: s,
                    theme: theme,
                    timeOfDay: timeOfDay
                )
                .allowsHitTesting(false)

                // 3. Thanh trên cùng: nút Quay lại gốc (trái) + nút đổi Thời gian/Bối cảnh tinh gọn (phải)
                VStack {
                    HStack(alignment: .center) {
                        ArmyOriginalBackButton(scale: uiScale) {
                            onExitToSelect()
                        }
                        .padding(.leading, topLeadPad)

                        Spacer()

                        HStack(spacing: 6.0 * uiScale) {
                            if theme == .city {
                                lobbyMiniToggle(
                                    label: timeOfDay.label,
                                    scale: uiScale
                                ) {
                                    timeOfDay = timeOfDay.next
                                }
                            }
                            lobbyMiniToggle(
                                label: theme.rawValue,
                                scale: uiScale
                            ) {
                                theme = (theme == .city) ? .base : .city
                            }
                        }
                        .padding(.trailing, topTrailPad)
                    }
                    .padding(.top, 10.0 * uiScale)

                    Spacer()
                }

                // 4. Nút điều khiển gốc bằng ảnh PNG: move.png (trái/phải) & shot.png/shotB.png (ngắm bắn)
                VStack {
                    Spacer()
                    HStack(alignment: .bottom) {
                        OriginalMovePad(scale: uiScale) { dir in
                            engine.inputMoveDir = dir
                        }

                        Spacer()

                        OriginalShotButton(scale: uiScale) {
                            engine.triggerAimShot()
                        }
                    }
                    .padding(.leading, leadPad)
                    .padding(.trailing, trailPad)
                    .padding(.bottom, bottomPad)
                }
            }
            .frame(width: size.width, height: size.height)
        }
        .ignoresSafeArea(.all)
        .onAppear { engine.start() }
        .onDisappear { engine.stop() }
    }

    @ViewBuilder
    private func lobbyMiniToggle(label: String, scale s: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            action()
        }) {
            Text(label)
                .font(.system(size: 10.5 * s, weight: .bold, design: .rounded))
                .foregroundColor(Color.white)
                .padding(.horizontal, 10.0 * s)
                .padding(.vertical, 5.0 * s)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.45))
                        .overlay(Capsule().stroke(Color.white.opacity(0.35), lineWidth: 1.0))
                )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - World Canvas (Tiles + 7 Props + Animated City/HQ Lights + Character + FX)

struct CityLobbyWorldCanvas: View {
    @ObservedObject var engine: CityLobbyEngine
    let viewMinX: CGFloat
    let worldScale: CGFloat
    let theme: LobbyThemeKind
    let timeOfDay: LobbyTimeOfDay

    var body: some View {
        let _ = engine.frameTick
        Canvas { context, size in
            let store = Army3AssetStore.shared
            let s = worldScale
            let ts = CityLobbyEngine.tileSize * s
            let originY = CityLobbyEngine.worldOriginY * s
            let floorY = CityLobbyEngine.floorTopY * s
            let suf = (theme == .city) ? timeOfDay.suffix : ""
            let t = engine.elapsedTime

            // 1. Nền đất tối dưới sàn để không bao giờ lộ khoảng hở trên màn hình rộng
            context.fill(
                Path(CGRect(x: 0.0, y: floorY, width: size.width, height: max(0.0, size.height - floorY))),
                with: .color(Color(red: 18.0 / 255.0, green: 22.0 / 255.0, blue: 28.0 / 255.0))
            )

            // 2. Vẽ lưới gạch map1 (map_t3 cho Thành Phố, map_t1 cho Căn Cứ)
            let sheetName = (theme == .city) ? "map_t3\(suf).png" : "map_t1.png"
            let tiles = store.mapTiles(sheetName: sheetName)
            if let map = store.data?.lobbyMap, !tiles.isEmpty {
                let firstCol = max(0, Int(floor(viewMinX / CityLobbyEngine.tileSize)) - 1)
                let lastCol = min(map.cols - 1, Int(ceil((viewMinX + size.width / s) / CityLobbyEngine.tileSize)) + 1)

                for r in 15..<map.rows {
                    let y = originY + CGFloat(r) * ts
                    if y > size.height { break }
                    for c in firstCol...lastCol {
                        let tileId = map.tiles[r * map.cols + c]
                        guard tileId > 0 else { continue }
                        let tileIdx = min(tileId - 1, tiles.count - 1)
                        let x = (CGFloat(c) * CityLobbyEngine.tileSize - viewMinX) * s
                        let rect = CGRect(x: x, y: y, width: ts + 0.6, height: ts + 0.6)
                        context.draw(context.resolve(Image(uiImage: tiles[tileIdx])), in: rect)
                    }
                }

                // 3. Vẽ 7 đạo cụ sảnh (itemrpg4 cho Thành Phố + 27l1..3 đèn động, itemrpg2 cho Căn Cứ + 33 đèn $Zze)
                for prop in map.props {
                    let imgName = (theme == .city)
                        ? "p4_\(prop.propId)\(suf).png"
                        : "p2_\(prop.propId).png"
                    guard let propImg = store.lobbyImage(named: imgName) else { continue }
                    let pw = propImg.size.width * CityLobbyEngine.x4ToVirtual * s
                    let ph = propImg.size.height * CityLobbyEngine.x4ToVirtual * s
                    let centerX = ((CGFloat(prop.col) + 0.5) * CityLobbyEngine.tileSize - viewMinX) * s
                    let px = centerX - pw * 0.5
                    let py = floorY - ph
                    if px + pw < -20.0 || px > size.width + 20.0 { continue }

                    context.draw(context.resolve(Image(uiImage: propImg)), in: CGRect(x: px, y: py, width: pw, height: ph))

                    // Hiệu ứng đèn tòa nhà chính (propId == 27)
                    if prop.propId == 27 {
                        if theme == .city {
                            let boost: Double = (timeOfDay == .night) ? 1.0 : (timeOfDay == .sunset ? 0.85 : 0.45)
                            let lAlphas: [Double] = [
                                (0.45 + 0.55 * (0.5 + 0.5 * Foundation.sin(t * 2.2))) * boost,
                                (0.40 + 0.60 * (0.5 + 0.5 * Foundation.sin(t * 2.8 + 2.0))) * boost,
                                (0.42 + 0.58 * (0.5 + 0.5 * Foundation.sin(t * 1.9 + 4.1))) * boost
                            ]
                            for lIdx in 1...3 {
                                if let lImg = store.lobbyImage(named: "p4_27l\(lIdx).png") {
                                    context.drawLayer { layer in
                                        layer.opacity = lAlphas[lIdx - 1]
                                        layer.draw(layer.resolve(Image(uiImage: lImg)), in: CGRect(x: px, y: py, width: pw, height: ph))
                                    }
                                }
                            }
                        } else {
                            // 33 đèn chớp trạm chỉ huy gốc ($Zze) + radar xanh lá cho Căn Cứ bg18
                            let k = CityLobbyEngine.x1ToVirtual * s
                            for (i, pt) in map.hqLights.enumerated() where pt.count == 2 {
                                let blink = Foundation.sin(t * 3.4 + Double(i) * 0.75) > -0.15
                                if blink {
                                    let lx = px + CGFloat(pt[0]) * k
                                    let ly = py + CGFloat(pt[1]) * k
                                    let col: Color = (i % 3 == 0) ? Color.yellow : (i % 3 == 1 ? Color.cyan : Color.green)
                                    context.fill(Path(CGRect(x: lx, y: ly, width: 2.2 * s, height: 2.2 * s)), with: .color(col.opacity(0.9)))
                                }
                            }
                            if map.hqRadarRect.count == 4 {
                                let rx = px + CGFloat(map.hqRadarRect[0]) * k
                                let ry = py + CGFloat(map.hqRadarRect[1]) * k
                                let rw = CGFloat(map.hqRadarRect[2]) * k
                                let rh = CGFloat(map.hqRadarRect[3]) * k
                                let sweepX = rx + CGFloat(armyWrapUnit(t * 0.85)) * rw
                                context.fill(
                                    Path(CGRect(x: sweepX, y: ry, width: max(1.5, 2.0 * s), height: rh)),
                                    with: .color(Color.green.opacity(0.75))
                                )
                            }
                        }
                    }
                }
            }

            // 4. Bụi chạy & khói đạn gốc (eff_smoke.png — 4 frames dọc)
            let smokeFrames = store.effectFrames(named: "eff_smoke.png", count: 4)
            if !smokeFrames.isEmpty {
                for p in engine.smokes {
                    let frac = min(max(p.age / max(0.01, p.lifetime), 0.0), 0.999)
                    let fIdx = min(smokeFrames.count - 1, Int(frac * Double(smokeFrames.count)))
                    let img = smokeFrames[fIdx]
                    let sw = img.size.width * p.scale * s
                    let sh = img.size.height * p.scale * s
                    let sx = (p.x - viewMinX) * s - sw * 0.5
                    let sy = p.y * s - sh * 0.5
                    context.drawLayer { layer in
                        layer.opacity = max(0.0, 1.0 - frac) * 0.85
                        layer.draw(layer.resolve(Image(uiImage: img)), in: CGRect(x: sx, y: sy, width: sw, height: sh))
                    }
                }
            }

            // 5. Nhân vật của người chơi (30-frame gốc + bóng bong.png)
            let charScreenX = (engine.playerX - viewMinX) * s
            let charScale = CityLobbyEngine.x4ToVirtual * s
            ArmyCharacterRenderer.draw(
                in: &context,
                cf: engine.currentCf,
                loadout: engine.loadout,
                footX: charScreenX,
                footY: floorY,
                groundY: floorY,
                scale: charScale,
                facingRight: engine.facingRight,
                showGroundShadow: true
            )

            // Tên nhân vật trên đầu
            let displayName = engine.playerName.isEmpty ? "Chiến Binh" : engine.playerName
            let nameText = Text(displayName)
                .font(.system(size: 11.0 * s, weight: .heavy, design: .rounded))
                .foregroundColor(Color(red: 1.0, green: 0.95, blue: 0.48))
            let shadowText = Text(displayName)
                .font(.system(size: 11.0 * s, weight: .heavy, design: .rounded))
                .foregroundColor(Color.black.opacity(0.88))
            let namePos = CGPoint(x: charScreenX, y: floorY - 58.0 * s)
            context.draw(context.resolve(shadowText), at: CGPoint(x: namePos.x + 1.0, y: namePos.y + 1.0), anchor: .center)
            context.draw(context.resolve(nameText), at: namePos, anchor: .center)

            // 6. Đạn pháo bay thử (eff_sao.png — 3 frames)
            let starFrames = store.effectFrames(named: "eff_sao.png", count: 3)
            for sh in engine.shells {
                let sx = (sh.x - viewMinX) * s
                let sy = sh.y * s
                if !starFrames.isEmpty {
                    let fIdx = Int(sh.age * 16.0) % starFrames.count
                    let img = starFrames[fIdx]
                    let w = img.size.width * 0.24 * s
                    let h = img.size.height * 0.24 * s
                    context.draw(context.resolve(Image(uiImage: img)), in: CGRect(x: sx - w * 0.5, y: sy - h * 0.5, width: w, height: h))
                } else {
                    context.fill(Path(ellipseIn: CGRect(x: sx - 4.0 * s, y: sy - 4.0 * s, width: 8.0 * s, height: 8.0 * s)), with: .color(.yellow))
                }
            }

            // 7. Vụ nổ đạn gốc (eff_no.png — 5 frames dọc)
            let boomFrames = store.effectFrames(named: "eff_no.png", count: 5)
            if !boomFrames.isEmpty {
                for ex in engine.explosions {
                    let frac = min(max(ex.age / max(0.01, ex.duration), 0.0), 0.999)
                    let fIdx = min(boomFrames.count - 1, Int(frac * Double(boomFrames.count)))
                    let img = boomFrames[fIdx]
                    let ew = img.size.width * ex.scale * s
                    let eh = img.size.height * ex.scale * s
                    let exX = (ex.x - viewMinX) * s - ew * 0.5
                    let exY = ex.y * s - eh * 0.72
                    context.draw(context.resolve(Image(uiImage: img)), in: CGRect(x: exX, y: exY, width: ew, height: eh))
                }
            }
        }
    }
}

// MARK: - Authentic Lobby Touch Controls (x4/gui2/move.png & x4/gui2/shot.png)

struct OriginalMovePad: View {
    let scale: CGFloat
    let onDirectionChange: (Int) -> Void

    @State private var activeDir: Int = 0

    var body: some View {
        let w: CGFloat = 116.0 * scale
        let h: CGFloat = 116.0 * (136.0 / 280.0) * scale

        ZStack {
            if let img = Army3AssetStore.shared.uiImage(named: activeDir != 0 ? "moveA.png" : "move.png") {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: w, height: h)
            } else {
                Capsule().fill(Color.blue.opacity(0.6)).frame(width: w, height: h)
            }
        }
        .opacity(activeDir != 0 ? 1.0 : 0.88)
        .scaleEffect(activeDir != 0 ? 0.97 : 1.0)
        .animation(.easeOut(duration: 0.08), value: activeDir)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { value in
                    let dir = value.location.x < w * 0.5 ? -1 : 1
                    if activeDir != dir {
                        activeDir = dir
                        onDirectionChange(dir)
                    }
                }
                .onEnded { _ in
                    activeDir = 0
                    onDirectionChange(0)
                }
        )
    }
}

struct OriginalShotButton: View {
    let scale: CGFloat
    let onTap: () -> Void

    @State private var isPressed: Bool = false

    var body: some View {
        let d: CGFloat = 58.0 * scale

        Group {
            if let img = Army3AssetStore.shared.uiImage(named: isPressed ? "shotB.png" : "shot.png") {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: d, height: d)
            } else {
                Circle().fill(Color.orange).frame(width: d, height: d)
            }
        }
        .scaleEffect(isPressed ? 0.92 : 1.0)
        .animation(.easeOut(duration: 0.08), value: isPressed)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { _ in
                    if !isPressed {
                        isPressed = true
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onTap()
                    }
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
}
