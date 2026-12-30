import SwiftUI
import UIKit

/// Sảnh Chính Thành Phố Công Nghệ chuẩn 100% clip (bgId=31 + tuyết rơi + sàn map_t2 + 7 đạo cụ itemrpg3 + đủ 8 NPC gốc chưa gắn chức năng + nút vàng tròn bo mượt moveB/shotB).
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

            let leadPad = max(proxy.safeAreaInsets.leading + 12.0, 26.0 * uiScale)
            let trailPad = max(proxy.safeAreaInsets.trailing + 12.0, 26.0 * uiScale)
            let bottomPad = max(proxy.safeAreaInsets.bottom + 8.0, 16.0 * uiScale)
            let topLeadPad = max(proxy.safeAreaInsets.leading + 10.0, 42.0 * uiScale)

            ZStack {
                // 1. Hậu cảnh Thành Phố Công Nghệ Đêm bgId=31 (b310..313 + khinh khí cầu + 10 xe bay + 4 hologram)
                ArmyCyberCityBgView(scrollX: viewMinX, worldScale: s)
                    .frame(width: size.width, height: floorScreenY + 4.0)
                    .clipped()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                // 2. Sàn gạch xanh xám map_t2 + đạo cụ itemrpg3 + 8 NPC gốc + nhân vật 30-frame + tuyết rơi toàn sảnh
                CyberLobbyWorldCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    worldScale: s
                )
                .allowsHitTesting(false)

                // 3. Góc trên trái: chỉ giữ nút Quay lại gọn sạch (không thêm nút thừa)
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

                // 4. Bộ nút điều khiển chuẩn clip (cặp mũi tên vàng bo tròn moveB_left/right + nút tròn vàng shotB, mượt tuyệt đối không chớp)
                VStack {
                    Spacer()
                    HStack(alignment: .center) {
                        CyberDirectionArrowsPad(scale: uiScale) { dir in
                            engine.inputMoveDir = dir
                        }

                        Spacer()

                        CyberRoundShotButton(scale: uiScale) {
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

// MARK: - World Canvas (map_t2 + itemrpg3 + 8 Official NPCs + Player + FX + Snowfall)

struct CyberLobbyWorldCanvas: View {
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

            // 1. Nền tối xanh đậm dưới sàn
            context.fill(
                Path(CGRect(x: 0.0, y: floorY, width: size.width, height: max(0.0, size.height - floorY))),
                with: .color(Color(red: 24.0 / 255.0, green: 32.0 / 255.0, blue: 54.0 / 255.0))
            )

            // 2. Sàn gạch lưới xanh xám map_t2.png chuẩn clip (hàng 15 viền sáng, hàng 16..19 lưới xanh đậm nối liền)
            let tiles = store.mapTiles(sheetName: "map_t2.png")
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

                // 3. 7 đạo cụ công nghệ itemrpg3 (cột đèn mảnh, mái che, trạm công nghệ)
                for prop in map.props {
                    guard let propImg = store.lobbyImage(named: "p3_\(prop.propId).png") else { continue }
                    let pw = propImg.size.width * x4Scale
                    let ph = propImg.size.height * x4Scale
                    let centerX = ((CGFloat(prop.col) + 0.5) * CityLobbyEngine.tileSize - viewMinX) * s
                    let px = centerX - pw * 0.5
                    let py = floorY - ph
                    if px + pw < -24.0 || px > size.width + 24.0 { continue }
                    context.draw(context.resolve(Image(uiImage: propImg)), in: CGRect(x: px, y: py, width: pw, height: ph))
                }

                // 4. Toàn bộ 8 NPC Sảnh Chính gốc (chưa gắn chức năng, thuần đứng thở & mở cổng khi lại gần)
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

            // 6. Nhân vật người chơi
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

            // Tên nhân vật người chơi (xanh cyan sáng viền đen giống tên nhân vật trong clip)
            let displayName = engine.playerName.isEmpty ? "Chiến Binh" : engine.playerName
            let pShadow = Text(displayName)
                .font(.system(size: 10.8 * s, weight: .heavy, design: .rounded))
                .foregroundColor(Color.black.opacity(0.92))
            let pMain = Text(displayName)
                .font(.system(size: 10.8 * s, weight: .heavy, design: .rounded))
                .foregroundColor(Color(red: 0.45, green: 0.95, blue: 1.0))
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

            // 9. Hiệu ứng tuyết rơi phủ toàn sảnh (kết hợp hạt tuyết gốc tuyet.png/tuyet2/tuyet3 + bông tuyết 6 cánh xoay chậm giống clip!)
            drawLobbySnowfall(in: &context, store: store, size: size, s: s, t: t, scrollX: viewMinX)
        }
    }

    private func drawLobbySnowfall(
        in context: inout GraphicsContext,
        store: Army3AssetStore,
        size: CGSize,
        s: CGFloat,
        t: Double,
        scrollX: CGFloat
    ) {
        let w = size.width
        let h = size.height
        let snowFrames = store.effectFrames(named: "tuyet.png", count: 3)
        let dot2 = store.lobbyImage(named: "tuyet2.png")
        let dot3 = store.lobbyImage(named: "tuyet3.png")

        // A. 32 hạt tuyết nhỏ & vừa từ ảnh gốc tuyet.png / tuyet2 / tuyet3
        for i in 0..<32 {
            let seed = Double(i) * 1.6180339
            let speedY = 0.065 + Double(i % 5) * 0.018
            let py = CGFloat(armyWrapUnit(t * speedY + seed * 0.37)) * (h + 24.0 * s) - 12.0 * s
            let driftX = CGFloat(Foundation.sin(t * (0.9 + Double(i % 4) * 0.25) + seed * 3.0)) * 18.0 * s
            let baseX = CGFloat(armyWrapUnit(seed * 0.71 - t * 0.012)) * (w + 60.0 * s) - 30.0 * s
            let px = baseX + driftX - (scrollX * s * 0.08).truncatingRemainder(dividingBy: max(1.0, w))
            let wrappedPx = ((px.truncatingRemainder(dividingBy: w)) + w).truncatingRemainder(dividingBy: w)

            let img: UIImage? = {
                if i % 3 == 0, !snowFrames.isEmpty {
                    return snowFrames[i % snowFrames.count]
                } else if i % 3 == 1 {
                    return dot3 ?? dot2
                } else {
                    return dot2 ?? dot3
                }
            }()

            if let snowImg = img {
                let sz = (5.0 + CGFloat(i % 4) * 2.4) * s
                context.drawLayer { layer in
                    layer.opacity = 0.55 + Double(i % 3) * 0.14
                    layer.draw(layer.resolve(Image(uiImage: snowImg)), in: CGRect(x: wrappedPx - sz * 0.5, y: py - sz * 0.5, width: sz, height: sz))
                }
            }
        }

        // B. 10 bông tuyết pha lê 6 cánh lớn xoay chậm giống hệt trong clip!
        for i in 0..<10 {
            let seed = Double(i) * 2.317 + 0.5
            let speedY = 0.048 + Double(i % 3) * 0.014
            let py = CGFloat(armyWrapUnit(t * speedY + seed * 0.41)) * (h + 40.0 * s) - 20.0 * s
            let baseX = CGFloat(armyWrapUnit(seed * 0.63 - t * 0.008)) * (w + 80.0 * s) - 40.0 * s
            let sway = CGFloat(Foundation.sin(t * 0.85 + seed * 2.0)) * 22.0 * s
            let px = ((baseX + sway).truncatingRemainder(dividingBy: w) + w).truncatingRemainder(dividingBy: w)
            let radius = (7.5 + CGFloat(i % 4) * 3.0) * s
            let angle = t * (i % 2 == 0 ? 0.55 : -0.48) + seed
            let alpha = 0.52 + 0.30 * (0.5 + 0.5 * Foundation.sin(t * 2.2 + seed))

            context.drawLayer { layer in
                layer.opacity = alpha
                layer.translateBy(x: px, y: py)
                layer.rotate(by: Angle(radians: angle))
                var flake = Path()
                for arm in 0..<6 {
                    let a = Double(arm) * Double.pi / 3.0
                    let ca = CGFloat(Foundation.cos(a))
                    let sa = CGFloat(Foundation.sin(a))
                    flake.move(to: .zero)
                    flake.addLine(to: CGPoint(x: ca * radius, y: sa * radius))
                    // Nhánh phụ chữ V trên mỗi cánh bông tuyết
                    let bDist = radius * 0.58
                    let bLen = radius * 0.30
                    let bx = ca * bDist
                    let by = sa * bDist
                    let a1 = a + 0.58
                    let a2 = a - 0.58
                    flake.move(to: CGPoint(x: bx, y: by))
                    flake.addLine(to: CGPoint(x: bx + CGFloat(Foundation.cos(a1)) * bLen, y: by + CGFloat(Foundation.sin(a1)) * bLen))
                    flake.move(to: CGPoint(x: bx, y: by))
                    flake.addLine(to: CGPoint(x: bx + CGFloat(Foundation.cos(a2)) * bLen, y: by + CGFloat(Foundation.sin(a2)) * bLen))
                }
                layer.stroke(flake, with: .color(Color(red: 0.90, green: 0.96, blue: 1.0)), lineWidth: max(1.0, 1.25 * s))
            }
        }
    }
}

// MARK: - Authentic Clip Controls (moveB_left / moveB_right & shotB — Zero Flicker, Smooth Press Glow)

struct CyberDirectionArrowsPad: View {
    let scale: CGFloat
    let onDirectionChange: (Int) -> Void

    @State private var activeDir: Int = 0

    var body: some View {
        let arrowW: CGFloat = 41.0 * scale
        let arrowH: CGFloat = 56.0 * scale
        let gap: CGFloat = 22.0 * scale
        let totalW = arrowW * 2.0 + gap

        HStack(spacing: gap) {
            arrowItem(name: "moveB_left.png", isPressed: activeDir == -1, w: arrowW, h: arrowH)
            arrowItem(name: "moveB_right.png", isPressed: activeDir == 1, w: arrowW, h: arrowH)
        }
        .frame(width: totalW, height: arrowH)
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
    private func arrowItem(name: String, isPressed: Bool, w: CGFloat, h: CGFloat) -> some View {
        Group {
            if let img = Army3AssetStore.shared.uiImage(named: name) {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: w, height: h)
            } else {
                RoundedRectangle(cornerRadius: 8.0 * scale)
                    .fill(Color.orange)
                    .frame(width: w, height: h)
            }
        }
        .opacity(isPressed ? 1.0 : 0.78)
        .scaleEffect(isPressed ? 0.92 : 1.0)
        .shadow(
            color: isPressed
                ? Color(red: 1.0, green: 0.78, blue: 0.25).opacity(0.55)
                : Color.black.opacity(0.45),
            radius: (isPressed ? 5.0 : 3.0) * scale,
            x: 0.0,
            y: 2.0 * scale
        )
        .animation(.easeOut(duration: 0.08), value: isPressed)
    }
}

struct CyberRoundShotButton: View {
    let scale: CGFloat
    let onTap: () -> Void

    @State private var isPressed: Bool = false

    var body: some View {
        let d: CGFloat = 54.0 * scale

        Group {
            if let img = Army3AssetStore.shared.uiImage(named: "shotB.png") {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: d, height: d)
            } else {
                Circle()
                    .fill(Color.orange)
                    .frame(width: d, height: d)
            }
        }
        .opacity(isPressed ? 1.0 : 0.80)
        .scaleEffect(isPressed ? 0.91 : 1.0)
        .shadow(
            color: isPressed
                ? Color(red: 1.0, green: 0.78, blue: 0.25).opacity(0.55)
                : Color.black.opacity(0.45),
            radius: (isPressed ? 5.0 : 3.0) * scale,
            x: 0.0,
            y: 2.0 * scale
        )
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
