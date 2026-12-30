import SwiftUI
import UIKit

/// Sảnh Chính Thành Phố chuẩn 100% Mobi Army 3 (bgId=34 + map_t3 + 7 đạo cụ + đủ 7 NPC Thành Phố & Cổng Khu Công Nghệ, chưa gắn chức năng bấm, nút điều khiển SwiftUI mượt không lỗi).
struct CityLobbyView: View {
    let playerName: String
    let loadout: ArmyClassicLoadout
    let onExitToSelect: () -> Void

    @StateObject private var engine: CityLobbyEngine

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
            let topLeadPad = max(proxy.safeAreaInsets.leading + 10.0, 44.0 * uiScale)

            ZStack {
                // 1. Hậu cảnh Sảnh Thành Phố gốc bgId=34 đầy đủ hiệu ứng
                ArmyCityLobbyBgView(scrollX: viewMinX, worldScale: s)
                    .frame(width: size.width, height: floorScreenY + 4.0)
                    .clipped()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                // 2. Sàn gạch map_t3 + 7 đạo cụ itemrpg4 + đủ 8 NPC Sảnh Chính + nhân vật 30-frame gốc
                CityLobbyWorldCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    worldScale: s
                )
                .allowsHitTesting(false)

                // 3. Góc trên trái: chỉ giữ nút Quay lại gọn gàng (không nút đổi ngày đêm thừa)
                VStack {
                    HStack {
                        Button(action: {
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            onExitToSelect()
                        }) {
                            RetroBackArrowIcon(scale: uiScale)
                        }
                        .buttonStyle(ArmyBackButtonStyle(scale: uiScale))
                        .padding(.leading, topLeadPad)

                        Spacer()
                    }
                    .padding(.top, 10.0 * uiScale)

                    Spacer()
                }

                // 4. Cụm nút điều khiển SwiftUI mượt như bản cũ: Trái/Phải + Nút tròn ngắm bắn
                VStack {
                    Spacer()
                    HStack(alignment: .center) {
                        ClassicDirectionButtons(scale: uiScale) { dir in
                            engine.inputMoveDir = dir
                        }

                        Spacer()

                        ClassicRoundFireButton(scale: uiScale) {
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
}

// MARK: - World Canvas (map_t3 + 7 City Props + Full 8 Lobby NPCs + Player + FX)

struct CityLobbyWorldCanvas: View {
    @ObservedObject var engine: CityLobbyEngine
    let viewMinX: CGFloat
    let worldScale: CGFloat

    var body: some View {
        let _ = engine.frameTick
        Canvas { context, size in
            let store = Army3AssetStore.shared
            let s = worldScale
            let ts = CityLobbyEngine.tileSize * s
            let originY = CityLobbyEngine.worldOriginY * s
            let floorY = CityLobbyEngine.floorTopY * s
            let x4Scale = CityLobbyEngine.x4ToVirtual * s
            let t = engine.elapsedTime

            // 1. Nền đất tối dưới sàn
            context.fill(
                Path(CGRect(x: 0.0, y: floorY, width: size.width, height: max(0.0, size.height - floorY))),
                with: .color(Color(red: 22.0 / 255.0, green: 26.0 / 255.0, blue: 32.0 / 255.0))
            )

            // 2. Sàn gạch thành phố map_t3.png (50×20)
            let tiles = store.mapTiles(sheetName: "map_t3.png")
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

                // 3. 7 đạo cụ thành phố itemrpg4 + 3 lớp đèn tòa nhà chính 27l1..3
                for prop in map.props {
                    guard let propImg = store.lobbyImage(named: "p4_\(prop.propId).png") else { continue }
                    let pw = propImg.size.width * x4Scale
                    let ph = propImg.size.height * x4Scale
                    let centerX = ((CGFloat(prop.col) + 0.5) * CityLobbyEngine.tileSize - viewMinX) * s
                    let px = centerX - pw * 0.5
                    let py = floorY - ph
                    if px + pw < -24.0 || px > size.width + 24.0 { continue }

                    context.draw(context.resolve(Image(uiImage: propImg)), in: CGRect(x: px, y: py, width: pw, height: ph))

                    if prop.propId == 27 {
                        let lAlphas: [Double] = [
                            (0.45 + 0.55 * (0.5 + 0.5 * Foundation.sin(t * 2.2))) * 0.52,
                            (0.40 + 0.60 * (0.5 + 0.5 * Foundation.sin(t * 2.8 + 2.0))) * 0.52,
                            (0.42 + 0.58 * (0.5 + 0.5 * Foundation.sin(t * 1.9 + 4.1))) * 0.52
                        ]
                        for lIdx in 1...3 {
                            if let lImg = store.lobbyImage(named: "p4_27l\(lIdx).png") {
                                context.drawLayer { layer in
                                    layer.opacity = lAlphas[lIdx - 1]
                                    layer.draw(layer.resolve(Image(uiImage: lImg)), in: CGRect(x: px, y: py, width: pw, height: ph))
                                }
                            }
                        }
                    }
                }

                // 4. Toàn bộ 8 NPC Sảnh Chính gốc (Cổng Khu công nghệ + Quân nhu, Tình báo, Đội trưởng, Đại úy, Tiến sĩ, Thủ quỹ, Gián điệp)
                for npc in map.npcs {
                    let npcWorldX = CGFloat(npc.col) * CityLobbyEngine.tileSize
                    let npcScreenX = (npcWorldX - viewMinX) * s
                    if npcScreenX < -120.0 * s || npcScreenX > size.width + 120.0 * s { continue }

                    if npc.isGate {
                        let isNear = abs(engine.playerX - npcWorldX) < 96.0
                        ArmyNPCRenderer.drawTechGate(
                            in: &context,
                            npc: npc,
                            footX: npcScreenX,
                            floorY: floorY,
                            x4Scale: x4Scale,
                            worldScale: s,
                            elapsedTime: t,
                            isPlayerNear: isNear
                        )
                    } else {
                        ArmyNPCRenderer.drawNPC(
                            in: &context,
                            npc: npc,
                            footX: npcScreenX,
                            floorY: floorY,
                            x4Scale: x4Scale,
                            worldScale: s,
                            elapsedTime: t
                        )
                    }
                }
            }

            // 5. Bụi chạy & khói đạn gốc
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

            // 6. Nhân vật người chơi (vẽ đè trước NPC khi chạy ngang qua)
            let charScreenX = (engine.playerX - viewMinX) * s
            ArmyCharacterRenderer.draw(
                in: &context,
                cf: engine.currentCf,
                loadout: engine.loadout,
                footX: charScreenX,
                footY: floorY,
                groundY: floorY,
                scale: x4Scale,
                facingRight: engine.facingRight,
                showGroundShadow: true
            )

            // Tên nhân vật người chơi (trắng sáng viền đen nổi bật khác màu vàng của NPC)
            let displayName = engine.playerName.isEmpty ? "Chiến Binh" : engine.playerName
            let pShadow = Text(displayName)
                .font(.system(size: 11.0 * s, weight: .heavy, design: .rounded))
                .foregroundColor(Color.black.opacity(0.92))
            let pMain = Text(displayName)
                .font(.system(size: 11.0 * s, weight: .heavy, design: .rounded))
                .foregroundColor(Color.white)
            let namePos = CGPoint(x: charScreenX, y: floorY - 58.0 * s)
            let rs = context.resolve(pShadow)
            context.draw(rs, at: CGPoint(x: namePos.x - 1.0, y: namePos.y), anchor: .center)
            context.draw(rs, at: CGPoint(x: namePos.x + 1.0, y: namePos.y), anchor: .center)
            context.draw(rs, at: CGPoint(x: namePos.x, y: namePos.y - 1.0), anchor: .center)
            context.draw(rs, at: CGPoint(x: namePos.x, y: namePos.y + 1.0), anchor: .center)
            context.draw(context.resolve(pMain), at: namePos, anchor: .center)

            // 7. Đạn pháo bay thử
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

            // 8. Vụ nổ đạn gốc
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

// MARK: - Smooth SwiftUI Gold/Orange Lobby Controls (Zero Flickering, Zero Missing Frames)

struct ClassicDirectionButtons: View {
    let scale: CGFloat
    let onDirectionChange: (Int) -> Void

    @State private var activeDir: Int = 0

    var body: some View {
        let btnW: CGFloat = 52.0 * scale
        let btnH: CGFloat = 46.0 * scale
        let gap: CGFloat = 10.0 * scale
        let totalW = btnW * 2.0 + gap

        HStack(spacing: gap) {
            dirCap(isLeft: true, isPressed: activeDir == -1, w: btnW, h: btnH)
            dirCap(isLeft: false, isPressed: activeDir == 1, w: btnW, h: btnH)
        }
        .frame(width: totalW, height: btnH)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { value in
                    let dir = value.location.x < totalW * 0.5 ? -1 : 1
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

    @ViewBuilder
    private func dirCap(isLeft: Bool, isPressed: Bool, w: CGFloat, h: CGFloat) -> some View {
        let corner = 10.0 * scale
        ZStack {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: isPressed
                            ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedMid, ArmyUIPalette.orangePressedBottom]
                            : [ArmyUIPalette.goldBtnTop, ArmyUIPalette.goldBtnMid, ArmyUIPalette.goldBtnBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            RoundedRectangle(cornerRadius: corner - 1.5 * scale, style: .continuous)
                .stroke(
                    isPressed ? ArmyUIPalette.startTopRim.opacity(0.45) : ArmyUIPalette.goldBtnTopRim.opacity(0.85),
                    lineWidth: 1.5 * scale
                )
                .padding(1.8 * scale)

            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(isPressed ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder, lineWidth: 2.0 * scale)

            Canvas { context, size in
                let cw = size.width
                let ch = size.height
                var tri = Path()
                if isLeft {
                    tri.move(to: CGPoint(x: cw * 0.28, y: ch * 0.50))
                    tri.addLine(to: CGPoint(x: cw * 0.68, y: ch * 0.22))
                    tri.addLine(to: CGPoint(x: cw * 0.68, y: ch * 0.78))
                } else {
                    tri.move(to: CGPoint(x: cw * 0.72, y: ch * 0.50))
                    tri.addLine(to: CGPoint(x: cw * 0.32, y: ch * 0.22))
                    tri.addLine(to: CGPoint(x: cw * 0.32, y: ch * 0.78))
                }
                tri.closeSubpath()
                context.fill(tri, with: .color(ArmyUIPalette.darkText))
            }
            .frame(width: 24.0 * scale, height: 22.0 * scale)
        }
        .frame(width: w, height: h)
        .scaleEffect(isPressed ? 0.94 : 1.0)
        .shadow(color: Color.black.opacity(0.42), radius: 3.0 * scale, x: 0.0, y: 2.0 * scale)
        .animation(.easeOut(duration: 0.08), value: isPressed)
    }
}

struct ClassicRoundFireButton: View {
    let scale: CGFloat
    let onTap: () -> Void

    @State private var isPressed: Bool = false

    var body: some View {
        let d: CGFloat = 56.0 * scale

        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: isPressed
                            ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedBottom]
                            : [Color(red: 255.0 / 255.0, green: 204.0 / 255.0, blue: 62.0 / 255.0),
                               Color(red: 242.0 / 255.0, green: 148.0 / 255.0, blue: 24.0 / 255.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Circle()
                .stroke(
                    Color(red: 255.0 / 255.0, green: 228.0 / 255.0, blue: 120.0 / 255.0).opacity(isPressed ? 0.35 : 0.85),
                    lineWidth: 2.0 * scale
                )
                .padding(3.5 * scale)

            // Biểu tượng tâm ngắm tinh gọn
            Canvas { context, size in
                let cx = size.width * 0.5
                let cy = size.height * 0.5
                let r = min(cw(size), ch(size)) * 0.28
                let col = ArmyUIPalette.darkText
                context.stroke(Path(ellipseIn: CGRect(x: cx - r, y: cy - r, width: r * 2.0, height: r * 2.0)), with: .color(col), lineWidth: 2.2 * scale)
                var cross = Path()
                cross.move(to: CGPoint(x: cx - r * 1.45, y: cy))
                cross.addLine(to: CGPoint(x: cx + r * 1.45, y: cy))
                cross.move(to: CGPoint(x: cx, y: cy - r * 1.45))
                cross.addLine(to: CGPoint(x: cx, y: cy + r * 1.45))
                context.stroke(cross, with: .color(col), lineWidth: 2.0 * scale)
            }

            Circle()
                .stroke(
                    isPressed ? ArmyUIPalette.orangeBtnBorder : Color(red: 120.0 / 255.0, green: 62.0 / 255.0, blue: 10.0 / 255.0),
                    lineWidth: 2.2 * scale
                )
        }
        .frame(width: d, height: d)
        .scaleEffect(isPressed ? 0.92 : 1.0)
        .shadow(color: Color.black.opacity(0.45), radius: 3.5 * scale, x: 0.0, y: 2.0 * scale)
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

    private func cw(_ size: CGSize) -> CGFloat { size.width }
    private func ch(_ size: CGSize) -> CGFloat { size.height }
}
