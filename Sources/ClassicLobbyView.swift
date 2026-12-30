import SwiftUI
import UIKit

/// Sảnh Chính gốc 100% Mobi Army 3 (lưới map1 50x20 + 7 đạo cụ itemmap1 + đèn nhấp nháy trạm chỉ huy $Zze + nền bgId=18, sạch gọn chưa có NPC).
struct ClassicLobbyView: View {
    let playerName: String
    let loadout: ArmyClassicLoadout
    let onExitToSelect: () -> Void

    @StateObject private var engine: ClassicLobbyEngine

    init(playerName: String, loadout: ArmyClassicLoadout, onExitToSelect: @escaping () -> Void) {
        self.playerName = playerName
        self.loadout = loadout
        self.onExitToSelect = onExitToSelect
        _engine = StateObject(wrappedValue: ClassicLobbyEngine(playerName: playerName, loadout: loadout))
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let s = max(size.height / ClassicLobbyEngine.virtualHeight, 0.01)
            let uiScale = min(max(s, 0.78), 1.32)
            let visibleW = size.width / s
            let halfW = visibleW * 0.5
            let maxCamX = max(halfW, ClassicLobbyEngine.worldWidth - halfW)
            let clampedCamX = min(max(engine.cameraX, halfW), maxCamX)
            let viewMinX = clampedCamX - halfW
            let floorScreenY = ClassicLobbyEngine.floorTopY * s

            let leadPad = max(proxy.safeAreaInsets.leading + 10.0, 28.0 * uiScale)
            let trailPad = max(proxy.safeAreaInsets.trailing + 10.0, 28.0 * uiScale)
            let bottomPad = max(proxy.safeAreaInsets.bottom + 8.0, 18.0 * uiScale)
            let topLeadPad = max(proxy.safeAreaInsets.leading + 10.0, 44.0 * uiScale)

            ZStack {
                // 1. Hậu cảnh chuẩn gốc bgId=18 (trời b183, mây cl0..2, tiêm kích jet18, chân trời b182, tàu ship18a/b, căn cứ b181 & b180)
                ArmyOriginalCityBgView(scrollX: viewMinX, worldScale: s)
                    .frame(width: size.width, height: floorScreenY + 4.0)
                    .clipped()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)

                // 2. Lưới gạch map1 50x20 + 7 đạo cụ itemmap1 + đèn nhấp nháy trạm chỉ huy + nhân vật 30-frame gốc
                ClassicLobbyWorldCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    worldScale: s
                )
                .allowsHitTesting(false)

                // 3. Thanh trên cùng tối giản: Nút quay lại (trái) + 60 FPS (giữa)
                VStack {
                    ZStack {
                        HStack {
                            Button(action: {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                onExitToSelect()
                            }) {
                                RetroBackArrowIcon(scale: uiScale)
                            }
                            .buttonStyle(ArmyBackButtonStyle(scale: uiScale))
                            Spacer()
                        }
                        .padding(.leading, topLeadPad)

                        Text("60 FPS")
                            .font(.system(size: 9.5 * uiScale, weight: .bold, design: .monospaced))
                            .foregroundColor(Color.white.opacity(0.92))
                            .shadow(color: Color.black.opacity(0.75), radius: 2.0, x: 0.0, y: 1.0)
                            .allowsHitTesting(false)
                    }
                    .padding(.top, 10.0 * uiScale)
                    Spacer()
                }

                // 4. Cụm nút điều khiển chuẩn Army 3: Trái/Phải (góc dưới trái) + Nút tròn ngắm/bắn (góc dưới phải)
                VStack {
                    Spacer()
                    HStack(alignment: .center) {
                        ClassicDirectionButtons(scale: uiScale) { dir in
                            engine.inputMoveDir = dir
                        }

                        Spacer()

                        ClassicRoundActionButton(scale: uiScale) {
                            engine.triggerAimAndFire()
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

// MARK: - Canvas Lưới Gạch map1 (50x20) + Đạo Cụ itemmap1 + Đèn Trạm Chỉ Huy + Nhân Vật 30F
private struct ClassicLobbyWorldCanvas: View {
    @ObservedObject var engine: ClassicLobbyEngine
    let viewMinX: CGFloat
    let worldScale: CGFloat

    var body: some View {
        let _ = engine.frameTick

        Canvas { context, size in
            let store = ArmyClassicAssetStore.shared
            let visibleW = size.width / max(worldScale, 0.01)
            let tile = ClassicLobbyEngine.tileSize
            let floorY = ClassicLobbyEngine.floorTopY
            let originY = ClassicLobbyEngine.worldOriginY
            let vh = ClassicLobbyEngine.virtualHeight

            context.drawLayer { world in
                world.scaleBy(x: worldScale, y: worldScale)

                // 1. Vẽ chính xác lưới 50x20 từ res/rpg/map1 ($eCH.$uuQ::$Oui)
                drawExactMap1Grid(
                    in: &world,
                    store: store,
                    visibleW: visibleW,
                    viewMinX: viewMinX,
                    originY: originY,
                    floorY: floorY,
                    tile: tile,
                    totalH: vh
                )

                // 2. Vẽ các đối tượng theo tọa độ thế giới
                world.drawLayer { scene in
                    scene.translateBy(x: -viewMinX, y: 0.0)

                    // 2a. Vẽ chính xác 7 đạo cụ từ res/rpg/itemmap1 ($eCH.$uuQ::$vZo)
                    if let mapData = store.data?.lobbyMap {
                        let pxScale = ClassicLobbyEngine.x4ToVirtual
                        for prop in mapData.props {
                            let fname = "prop_\(prop.propId).png"
                            guard let uiImg = store.lobbyImage(named: fname) else { continue }
                            let drawW = uiImg.size.width * pxScale
                            let drawH = uiImg.size.height * pxScale

                            // Đúng công thức CMapRPG::$vZo:
                            // x = col * 24 (x1), y = row * 24 + 24 + 2 (x1), anchor = BOTTOM | HCENTER
                            let anchorX = CGFloat(prop.col) * tile
                            let anchorY = originY + CGFloat(prop.row + 1) * tile + 2.0 * ClassicLobbyEngine.x1ToVirtual

                            if anchorX + drawW * 0.6 < viewMinX || anchorX - drawW * 0.6 > viewMinX + visibleW {
                                continue
                            }

                            let leftX = anchorX - drawW * 0.5
                            let topY = anchorY - drawH
                            let resolved = scene.resolve(Image(uiImage: uiImg))
                            scene.draw(resolved, in: CGRect(x: leftX, y: topY, width: drawW, height: drawH))

                            // Đèn nhấp nháy trên Trạm Chỉ Huy (prop 27) đúng công thức CMapRPG::$pqg ($Zze & $vkD)
                            if prop.propId == 27 {
                                drawHQBlinkingLights(
                                    in: &scene,
                                    mapData: mapData,
                                    leftX: leftX,
                                    topY: topY,
                                    pxScale: pxScale,
                                    time: engine.elapsedTime
                                )
                            }
                        }
                    }

                    // 2b. Khói bước chân & đuôi đạn (eff_smoke.png 4 frame)
                    let smokeFrames = store.effectFrames(named: "eff_smoke.png", count: 4)
                    if !smokeFrames.isEmpty {
                        for p in engine.smokes {
                            let prog = max(0.0, min(0.99, p.age / max(p.lifetime, 0.01)))
                            let img = smokeFrames[min(smokeFrames.count - 1, Int(prog * Double(smokeFrames.count)))]
                            let w = img.size.width * p.scale
                            let h = img.size.height * p.scale
                            scene.drawLayer { sl in
                                sl.opacity = (1.0 - prog) * 0.78
                                let res = sl.resolve(Image(uiImage: img))
                                sl.draw(res, in: CGRect(x: p.x - w * 0.5, y: p.y - h * 0.5, width: w, height: h))
                            }
                        }
                    }

                    // 2c. Nhân vật chính 30-frame gốc đứng đúng trên mặt sàn (row 15)
                    let footY = floorY + 1.5
                    ArmyCharacterRenderer.draw(
                        in: &scene,
                        cf: engine.currentCf,
                        loadout: engine.loadout,
                        footX: engine.playerX,
                        footY: footY,
                        groundY: footY,
                        scale: ClassicLobbyEngine.x4ToVirtual,
                        facingRight: engine.facingRight,
                        showGroundShadow: true
                    )

                    drawPlayerNameplate(
                        in: &scene,
                        name: engine.playerName,
                        x: engine.playerX,
                        y: footY - 52.0
                    )

                    // 2d. Đạn tập bắn & vụ nổ thật (eff_sao.png + eff_no.png)
                    let saoFrames = store.effectFrames(named: "eff_sao.png", count: 3)
                    for sh in engine.shells {
                        if !saoFrames.isEmpty {
                            let img = saoFrames[Int(sh.age * 18.0) % saoFrames.count]
                            let d: CGFloat = 15.0
                            let res = scene.resolve(Image(uiImage: img))
                            scene.draw(res, in: CGRect(x: sh.x - d * 0.5, y: sh.y - d * 0.5, width: d, height: d))
                        }
                    }

                    let boomFrames = store.effectFrames(named: "eff_no.png", count: 5)
                    for ex in engine.explosions {
                        let prog = max(0.0, min(0.99, ex.age / max(ex.duration, 0.01)))
                        if !boomFrames.isEmpty {
                            let img = boomFrames[min(boomFrames.count - 1, Int(prog * Double(boomFrames.count)))]
                            let w = img.size.width * ex.scale
                            let h = img.size.height * ex.scale
                            let res = scene.resolve(Image(uiImage: img))
                            scene.draw(res, in: CGRect(x: ex.x - w * 0.5, y: ex.y - h * 0.72, width: w, height: h))
                        }
                    }
                }
            }
        }
    }

    private func drawExactMap1Grid(
        in context: inout GraphicsContext,
        store: ArmyClassicAssetStore,
        visibleW: CGFloat,
        viewMinX: CGFloat,
        originY: CGFloat,
        floorY: CGFloat,
        tile: CGFloat,
        totalH: CGFloat
    ) {
        // Nền lót tối dưới đáy sàn
        context.fill(
            Path(CGRect(x: 0.0, y: floorY, width: visibleW, height: max(1.0, totalH - floorY + 12.0))),
            with: .color(Color(red: 14.0 / 255.0, green: 18.0 / 255.0, blue: 28.0 / 255.0))
        )

        guard let mapData = store.data?.lobbyMap else { return }
        let cols = mapData.cols
        let rows = mapData.rows
        let tiles = mapData.tiles

        let startCol = max(0, Int(Foundation.floor(Double(viewMinX / tile))) - 1)
        let endCol = min(cols - 1, Int(Foundation.ceil(Double((viewMinX + visibleW) / tile))) + 1)
        guard startCol <= endCol else { return }

        // Vẽ hàng 15..19 từ chính mảng byte map1 (tileIdx = byte - 1 trong map_t1.png!)
        for row in ClassicLobbyEngine.floorRow..<rows {
            let ty = originY + CGFloat(row) * tile
            for col in startCol...endCol {
                let idx = row * cols + col
                guard idx >= 0 && idx < tiles.count else { continue }
                let rawVal = tiles[idx]
                if rawVal <= 0 { continue }
                let tileIdx = rawVal - 1
                if let uiTile = store.mapTile(index: tileIdx) {
                    let tx = CGFloat(col) * tile - viewMinX
                    let res = context.resolve(Image(uiImage: uiTile))
                    context.draw(res, in: CGRect(x: tx, y: ty, width: tile + 0.5, height: tile + 0.5))
                }
            }
        }

        // Bóng dịu phần chân đáy để nổi bật nút điều khiển
        let shade = Gradient(colors: [
            Color.clear,
            Color(red: 6.0 / 255.0, green: 10.0 / 255.0, blue: 18.0 / 255.0).opacity(0.38)
        ])
        context.fill(
            Path(CGRect(x: 0.0, y: floorY + tile * 1.4, width: visibleW, height: max(1.0, totalH - floorY))),
            with: .linearGradient(shade, startPoint: CGPoint(x: 0, y: floorY + tile * 1.4), endPoint: CGPoint(x: 0, y: totalH))
        )
    }

    private func drawHQBlinkingLights(
        in context: inout GraphicsContext,
        mapData: ClassicLobbyMapData,
        leftX: CGFloat,
        topY: CGFloat,
        pxScale: CGFloat,
        time: Double
    ) {
        context.drawLayer { layer in
            layer.blendMode = .plusLighter
            for (i, pt) in mapData.hqLights.enumerated() where pt.count == 2 {
                let pulse = 0.5 + 0.5 * Foundation.sin(time * 3.2 + Double(i) * 0.7)
                if pulse > 0.35 {
                    let lx = leftX + CGFloat(pt[0]) * 4.0 * pxScale
                    let ly = topY + CGFloat(pt[1]) * 4.0 * pxScale
                    let side = 4.0 * pxScale
                    let alpha = (pulse - 0.35) / 0.65 * 0.55
                    layer.fill(
                        Path(CGRect(x: lx, y: ly, width: side, height: side)),
                        with: .color(Color(red: 130.0 / 255.0, green: 245.0 / 255.0, blue: 255.0 / 255.0).opacity(alpha))
                    )
                }
            }
            if mapData.hqRadarRect.count == 4 {
                let r = mapData.hqRadarRect
                let pulse = 0.5 + 0.5 * Foundation.sin(time * 1.8)
                let rx = leftX + CGFloat(r[0]) * 4.0 * pxScale
                let ry = topY + CGFloat(r[1]) * 4.0 * pxScale
                let rw = CGFloat(r[2]) * 4.0 * pxScale
                let rh = CGFloat(r[3]) * 4.0 * pxScale
                layer.fill(
                    Path(CGRect(x: rx, y: ry, width: rw, height: rh)),
                    with: .color(Color(red: 255.0 / 255.0, green: 220.0 / 255.0, blue: 120.0 / 255.0).opacity(0.28 * pulse))
                )
            }
        }
    }

    private func drawPlayerNameplate(in context: inout GraphicsContext, name: String, x: CGFloat, y: CGFloat) {
        let shadowTxt = context.resolve(
            Text(name)
                .font(.system(size: 9.8, weight: .heavy, design: .rounded))
                .foregroundColor(Color(red: 10.0 / 255.0, green: 16.0 / 255.0, blue: 28.0 / 255.0))
        )
        let offsets: [CGFloat] = [-1.0, 1.0, 0.0]
        for ox in offsets {
            for oy in offsets {
                if ox == 0.0 && oy == 0.0 { continue }
                context.draw(shadowTxt, at: CGPoint(x: x + ox, y: y + oy), anchor: .center)
            }
        }
        let mainTxt = context.resolve(
            Text(name)
                .font(.system(size: 9.8, weight: .heavy, design: .rounded))
                .foregroundColor(Color(red: 92.0 / 255.0, green: 232.0 / 255.0, blue: 255.0 / 255.0))
        )
        context.draw(mainTxt, at: CGPoint(x: x, y: y), anchor: .center)
    }
}

// MARK: - 2 Nút Mũi Tên Trái / Phải Vàng Cam Chuẩn Army 3
private struct ClassicRoundedTriangle: Shape {
    let pointsRight: Bool

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let r = min(w, h) * 0.22
        let p1: CGPoint
        let p2: CGPoint
        let p3: CGPoint

        if pointsRight {
            p1 = CGPoint(x: rect.minX + w * 0.14, y: rect.minY + h * 0.10)
            p2 = CGPoint(x: rect.maxX - w * 0.10, y: rect.midY)
            p3 = CGPoint(x: rect.minX + w * 0.14, y: rect.maxY - h * 0.10)
        } else {
            p1 = CGPoint(x: rect.maxX - w * 0.14, y: rect.minY + h * 0.10)
            p2 = CGPoint(x: rect.minX + w * 0.10, y: rect.midY)
            p3 = CGPoint(x: rect.maxX - w * 0.14, y: rect.maxY - h * 0.10)
        }

        var path = Path()
        let mid12 = CGPoint(x: (p1.x + p2.x) * 0.5, y: (p1.y + p2.y) * 0.5)
        path.move(to: mid12)
        path.addArc(tangent1End: p2, tangent2End: p3, radius: r)
        path.addArc(tangent1End: p3, tangent2End: p1, radius: r)
        path.addArc(tangent1End: p1, tangent2End: p2, radius: r)
        path.closeSubpath()
        return path
    }
}

private struct ClassicDirectionButtons: View {
    let scale: CGFloat
    let onDirChanged: (Int) -> Void

    @State private var activeDir: Int = 0

    var body: some View {
        let btnW: CGFloat = 44.0 * scale
        let btnH: CGFloat = 48.0 * scale
        let gap: CGFloat = 18.0 * scale
        let totalW = btnW * 2.0 + gap

        HStack(spacing: gap) {
            arrowButton(pointsRight: false, isLit: activeDir == -1, w: btnW, h: btnH)
            arrowButton(pointsRight: true, isLit: activeDir == 1, w: btnW, h: btnH)
        }
        .frame(width: totalW, height: btnH)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { val in
                    let newDir = val.location.x < (totalW * 0.5) ? -1 : 1
                    if newDir != activeDir {
                        activeDir = newDir
                        onDirChanged(newDir)
                    }
                }
                .onEnded { _ in
                    activeDir = 0
                    onDirChanged(0)
                }
        )
    }

    private func arrowButton(pointsRight: Bool, isLit: Bool, w: CGFloat, h: CGFloat) -> some View {
        let shape = ClassicRoundedTriangle(pointsRight: pointsRight)
        return ZStack {
            shape
                .fill(
                    LinearGradient(
                        colors: isLit
                            ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedBottom]
                            : [Color(red: 255.0 / 255.0, green: 204.0 / 255.0, blue: 54.0 / 255.0),
                               Color(red: 242.0 / 255.0, green: 148.0 / 255.0, blue: 24.0 / 255.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            shape
                .stroke(
                    isLit ? ArmyUIPalette.orangeBtnBorder : Color(red: 120.0 / 255.0, green: 62.0 / 255.0, blue: 10.0 / 255.0),
                    lineWidth: 2.2 * scale
                )
        }
        .frame(width: w, height: h)
        .scaleEffect(isLit ? 0.92 : 1.0)
        .shadow(color: Color.black.opacity(0.45), radius: 3.5 * scale, x: 0.0, y: 2.0 * scale)
        .animation(.easeOut(duration: 0.08), value: isLit)
    }
}

// MARK: - Nút Tròn Vàng Cam Góc Dưới Phải
private struct ClassicRoundActionButton: View {
    let scale: CGFloat
    let onTap: () -> Void

    @State private var isPressed: Bool = false

    var body: some View {
        let d: CGFloat = 46.0 * scale

        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: isPressed
                            ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedBottom]
                            : [Color(red: 255.0 / 255.0, green: 204.0 / 255.0, blue: 54.0 / 255.0),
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
}
