import SwiftUI
import UIKit

/// Màn Sảnh Chính Mobi Army 3:
/// - Chế độ Sảnh Gốc: hậu cảnh parallax 4 lớp giải mã gốc (b183 -> b182 -> b181 -> b180) + mặt gạch t1.png + 4 công trình itemrpg2 + 6 NPC gốc
/// - Chế độ Đêm Thành Phố: giữ nguyên tấm nền TwilightCityBase + hiệu ứng đèn/khinh khí cầu của bạn trên mặt gạch t1.png
struct BrickLobbyView: View {
    let playerName: String
    let loadout: ArmyCharacterLoadout
    let onExitToSelect: () -> Void

    @StateObject private var engine: BrickLobbyEngine

    init(playerName: String, loadout: ArmyCharacterLoadout, onExitToSelect: @escaping () -> Void) {
        self.playerName = playerName
        self.loadout = loadout
        self.onExitToSelect = onExitToSelect
        _engine = StateObject(wrappedValue: BrickLobbyEngine(playerName: playerName, loadout: loadout))
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let s = max(size.height / BrickLobbyEngine.virtualHeight, 0.01)
            let uiScale = min(max(s, 0.78), 1.32)
            let visibleW = size.width / s
            let halfW = visibleW * 0.5
            let maxCamX = max(halfW, BrickLobbyEngine.worldWidth - halfW)
            let clampedCamX = min(max(engine.cameraX, halfW), maxCamX)
            let viewMinX = clampedCamX - halfW
            let camFrac: CGFloat = (maxCamX > halfW)
                ? ((clampedCamX - halfW) / (maxCamX - halfW))
                : 0.5

            let bgRect = computeCityParallaxRect(viewSize: size, cameraProgress: camFrac)
            let floorScreenY = size.height * BrickLobbyEngine.floorTopRatio

            let leadPad = max(proxy.safeAreaInsets.leading + 10.0, 28.0 * uiScale)
            let trailPad = max(proxy.safeAreaInsets.trailing + 10.0, 28.0 * uiScale)
            let bottomPad = max(proxy.safeAreaInsets.bottom + 8.0, 18.0 * uiScale)

            ZStack {
                // 1. Hậu cảnh: Sảnh Gốc (4 lớp parallax b180..b183) HOẶC Đêm Thành Phố (TwilightCityBase)
                if engine.useOriginalLobbyMap {
                    OriginalLobbyParallaxCanvas(
                        viewMinX: viewMinX,
                        worldScale: s
                    )
                    .frame(width: size.width, height: floorScreenY + 4.0)
                    .clipped()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .allowsHitTesting(false)
                } else {
                    ZStack {
                        Image("TwilightCityBase")
                            .resizable()
                            .frame(width: bgRect.width, height: bgRect.height)
                            .position(x: bgRect.midX, y: bgRect.midY)

                        TwilightCityEffectsCanvas(overrideRect: bgRect, showHighwayCars: false)
                    }
                    .frame(width: size.width, height: floorScreenY + 4.0)
                    .clipped()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                    .allowsHitTesting(false)
                }

                // 2. Mặt gạch gốc t1.png + Công trình itemrpg2 + 6 NPC Sảnh Chính + Nhân vật 30-frame gốc
                BrickFloorAndEntitiesCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    worldScale: s
                )
                .allowsHitTesting(false)

                // 3. Thanh trên cùng: Nút quay lại (trái) + 60 FPS / Frame CF (giữa) + Đổi Nền Sảnh (phải)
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

                            Button(action: {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                engine.useOriginalLobbyMap.toggle()
                            }) {
                                HStack(spacing: 4.0 * uiScale) {
                                    Text(engine.useOriginalLobbyMap ? "Sảnh Gốc" : "Đêm Phố")
                                        .font(.system(size: 9.8 * uiScale, weight: .heavy, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.darkText)
                                }
                                .padding(.horizontal, 10.0 * uiScale)
                                .frame(height: 24.0 * uiScale)
                                .background(
                                    RoundedRectangle(cornerRadius: 7.0 * uiScale, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [ArmyUIPalette.goldBtnTop, ArmyUIPalette.goldBtnMid, ArmyUIPalette.goldBtnBottom],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7.0 * uiScale, style: .continuous)
                                        .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.6 * uiScale)
                                )
                                .shadow(color: Color.black.opacity(0.35), radius: 2.5 * uiScale, x: 0.0, y: 1.5 * uiScale)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.leading, max(proxy.safeAreaInsets.leading + 10.0, 44.0 * uiScale))
                        .padding(.trailing, max(proxy.safeAreaInsets.trailing + 10.0, 28.0 * uiScale))

                        Text("60 FPS · CF \(engine.currentCf)")
                            .font(.system(size: 9.2 * uiScale, weight: .bold, design: .monospaced))
                            .foregroundColor(Color.white.opacity(0.92))
                            .shadow(color: Color.black.opacity(0.75), radius: 2.0, x: 0.0, y: 1.0)
                            .allowsHitTesting(false)
                    }
                    .padding(.top, 10.0 * uiScale)

                    // Hộp thoại NPC khi bấm Giao tiếp
                    if let npc = engine.activeDialogueNPC {
                        ArmyNPCDialogueBanner(npc: npc, scale: uiScale) {
                            engine.activeDialogueNPC = nil
                        }
                        .padding(.top, 6.0 * uiScale)
                        .transition(.opacity)
                    }

                    Spacer()
                }

                // 4. Nút điều khiển chuẩn Army 3: Trái/Phải (trái) | Nút Thoại NPC (khi lại gần) + Nút Tròn Ngắm/Bắn (phải)
                VStack {
                    Spacer()
                    HStack(alignment: .center) {
                        ArmyBrickDirectionButtons(scale: uiScale) { dir in
                            engine.inputMoveDir = dir
                        }

                        Spacer()

                        HStack(spacing: 12.0 * uiScale) {
                            if let near = engine.nearbyNPC {
                                Button(action: {
                                    let impact = UIImpactFeedbackGenerator(style: .light)
                                    impact.impactOccurred()
                                    engine.toggleDialogueWithNearbyNPC()
                                }) {
                                    Text(near.name)
                                        .font(.system(size: 9.8 * uiScale, weight: .heavy, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.darkText)
                                        .padding(.horizontal, 11.0 * uiScale)
                                        .frame(height: 34.0 * uiScale)
                                        .background(
                                            Capsule()
                                                .fill(
                                                    LinearGradient(
                                                        colors: [ArmyUIPalette.startTop, ArmyUIPalette.startMid, ArmyUIPalette.startBottom],
                                                        startPoint: .top,
                                                        endPoint: .bottom
                                                    )
                                                )
                                        )
                                        .overlay(
                                            Capsule()
                                                .stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.8 * uiScale)
                                        )
                                        .shadow(color: Color.black.opacity(0.42), radius: 3.0 * uiScale, x: 0.0, y: 2.0 * uiScale)
                                }
                                .buttonStyle(.plain)
                            }

                            ArmyBrickRoundActionButton(scale: uiScale) {
                                engine.triggerAimSweep()
                            }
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
        .onAppear {
            engine.start()
        }
        .onDisappear {
            engine.stop()
        }
    }

    private func computeCityParallaxRect(viewSize: CGSize, cameraProgress: CGFloat) -> CGRect {
        let aspect = TwilightCityLayout.imageAspect
        let baseW = max(viewSize.width * 1.18, viewSize.height * aspect * 1.08)
        let baseH = baseW / aspect
        let panSpan = max(0.0, baseW - viewSize.width)
        let originX = -cameraProgress * panSpan
        let floorY = viewSize.height * BrickLobbyEngine.floorTopRatio
        let originY = min(0.0, floorY - baseH * 0.76)
        return CGRect(x: originX, y: originY, width: baseW, height: baseH)
    }
}

// MARK: - Hậu cảnh Parallax 4 lớp gốc giải mã từ x4/bg/b180..b183
private struct OriginalLobbyParallaxCanvas: View {
    let viewMinX: CGFloat
    let worldScale: CGFloat

    var body: some View {
        Canvas { context, size in
            let store = ArmyCharacterAssetStore.shared
            let h = size.height
            let w = size.width

            // Nền trời cơ sở
            let skyGrad = Gradient(colors: [
                Color(red: 36.0 / 255.0, green: 62.0 / 255.0, blue: 104.0 / 255.0),
                Color(red: 78.0 / 255.0, green: 122.0 / 255.0, blue: 168.0 / 255.0),
                Color(red: 132.0 / 255.0, green: 170.0 / 255.0, blue: 204.0 / 255.0)
            ])
            context.fill(
                Path(CGRect(x: 0, y: 0, width: w, height: h)),
                with: .linearGradient(skyGrad, startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: h))
            )

            // Lớp 1: b183 (bầu trời/nền xa nhất - 0.08x)
            if let img = store.lobbyImage(named: "bg_183.png") {
                drawTiledParallax(
                    in: &context,
                    image: img,
                    canvasW: w,
                    bottomY: h,
                    targetH: h,
                    scrollX: viewMinX * worldScale * 0.08
                )
            }
            // Lớp 2: b182 (chân trời xa - 0.16x)
            if let img = store.lobbyImage(named: "bg_182.png") {
                drawTiledParallax(
                    in: &context,
                    image: img,
                    canvasW: w,
                    bottomY: h - h * 0.14,
                    targetH: img.size.height * worldScale * 0.36,
                    scrollX: viewMinX * worldScale * 0.16
                )
            }
            // Lớp 3: b181 (căn cứ trung cảnh - 0.28x)
            if let img = store.lobbyImage(named: "bg_181.png") {
                drawTiledParallax(
                    in: &context,
                    image: img,
                    canvasW: w,
                    bottomY: h,
                    targetH: img.size.height * worldScale * 0.42,
                    scrollX: viewMinX * worldScale * 0.28
                )
            }
            // Lớp 4: b180 (cận cảnh - 0.44x)
            if let img = store.lobbyImage(named: "bg_180.png") {
                drawTiledParallax(
                    in: &context,
                    image: img,
                    canvasW: w,
                    bottomY: h + 2.0,
                    targetH: img.size.height * worldScale * 0.44,
                    scrollX: viewMinX * worldScale * 0.44
                )
            }
        }
    }

    private func drawTiledParallax(
        in context: inout GraphicsContext,
        image: UIImage,
        canvasW: CGFloat,
        bottomY: CGFloat,
        targetH: CGFloat,
        scrollX: CGFloat
    ) {
        guard image.size.height > 0, targetH > 1 else { return }
        let drawW = image.size.width * (targetH / image.size.height)
        guard drawW > 1 else { return }
        let offset = scrollX.truncatingRemainder(dividingBy: drawW)
        var startX = -offset
        if startX > 0 { startX -= drawW }

        let resolved = context.resolve(Image(uiImage: image))
        var x = startX
        while x < canvasW + drawW {
            let rect = CGRect(x: x, y: bottomY - targetH, width: drawW + 0.5, height: targetH)
            context.draw(resolved, in: rect)
            x += drawW
        }
    }
}

// MARK: - Canvas Mặt Gạch t1.png + Đạo Cụ itemrpg2 + 6 NPC + Nhân Vật 30-Frame
private struct BrickFloorAndEntitiesCanvas: View {
    @ObservedObject var engine: BrickLobbyEngine
    let viewMinX: CGFloat
    let worldScale: CGFloat

    var body: some View {
        let _ = engine.frameTick

        Canvas { context, size in
            let visibleW = size.width / max(worldScale, 0.01)
            let floorY = BrickLobbyEngine.floorTopY
            let vh = BrickLobbyEngine.virtualHeight

            context.drawLayer { world in
                world.scaleBy(x: worldScale, y: worldScale)

                // 1. Mặt gạch vuông gốc từ x4/map/t1.png (cuộn đúng 1.0x)
                drawOriginalBrickFloor(in: &world, visibleW: visibleW, viewMinX: viewMinX, floorY: floorY, totalH: vh)

                // 2. Lớp thế giới: Đạo cụ Sảnh Gốc -> 6 NPC -> Bụi bước chân -> Nhân vật chính
                world.drawLayer { scene in
                    scene.translateBy(x: -viewMinX, y: 0.0)
                    let store = ArmyCharacterAssetStore.shared

                    // 2a. Đạo cụ Sảnh Chính gốc (itemrpg2/{7, 9, 10, 27})
                    if engine.useOriginalLobbyMap {
                        for prop in engine.lobbyProps {
                            guard let uiImg = store.lobbyImage(named: prop.imageName) else { continue }
                            let drawW = uiImg.size.width * prop.scale
                            let drawH = uiImg.size.height * prop.scale
                            if prop.x + drawW * 0.6 < viewMinX || prop.x - drawW * 0.6 > viewMinX + visibleW {
                                continue
                            }
                            let resolved = scene.resolve(Image(uiImage: uiImg))
                            let rect = CGRect(
                                x: prop.x - drawW * 0.5,
                                y: floorY - drawH + prop.yOffset,
                                width: drawW,
                                height: drawH
                            )
                            scene.draw(resolved, in: rect)
                        }
                    }

                    let footY = floorY + 1.5

                    // 2b. 6 NPC Sảnh Chính gốc (dựng bằng chính rig 30-frame gốc Big0..Big4)
                    for npc in engine.npcs {
                        if npc.x + 80.0 < viewMinX || npc.x - 80.0 > viewMinX + visibleW {
                            continue
                        }
                        let isNear = (engine.nearbyNPC?.id == npc.id)
                        if isNear {
                            let ringRect = CGRect(x: npc.x - 16.0, y: footY - 4.5, width: 32.0, height: 9.0)
                            scene.stroke(
                                Path(ellipseIn: ringRect),
                                with: .color(Color(red: 255.0 / 255.0, green: 215.0 / 255.0, blue: 64.0 / 255.0).opacity(0.90)),
                                lineWidth: 1.4
                            )
                        }

                        ArmyCharacterRenderer.draw(
                            in: &scene,
                            cf: engine.npcBreathingCf(for: npc),
                            loadout: npc.loadout,
                            footX: npc.x,
                            footY: footY,
                            groundY: footY,
                            scale: BrickLobbyEngine.characterScale,
                            facingRight: engine.npcFacingRight(for: npc),
                            showGroundShadow: true
                        )

                        drawNameplate(
                            in: &scene,
                            name: npc.name,
                            x: npc.x,
                            y: footY - 52.0,
                            color: isNear
                                ? Color(red: 255.0 / 255.0, green: 236.0 / 255.0, blue: 112.0 / 255.0)
                                : Color(red: 255.0 / 255.0, green: 204.0 / 255.0, blue: 82.0 / 255.0)
                        )
                    }

                    // 2c. Bụi bước chân
                    for p in engine.dust {
                        let r = p.radius
                        scene.fill(
                            Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2.0, height: r * 2.0)),
                            with: .color(Color(red: 205.0 / 255.0, green: 215.0 / 255.0, blue: 230.0 / 255.0).opacity(p.opacity))
                        )
                    }

                    // 2d. Nhân vật người chơi
                    ArmyCharacterRenderer.draw(
                        in: &scene,
                        cf: engine.currentCf,
                        loadout: engine.loadout,
                        footX: engine.playerX,
                        footY: footY,
                        groundY: footY,
                        scale: BrickLobbyEngine.characterScale,
                        facingRight: engine.facingRight,
                        showGroundShadow: true
                    )

                    drawNameplate(
                        in: &scene,
                        name: engine.playerName,
                        x: engine.playerX,
                        y: footY - 54.0,
                        color: Color(red: 92.0 / 255.0, green: 232.0 / 255.0, blue: 255.0 / 255.0)
                    )
                }
            }
        }
    }

    private func drawOriginalBrickFloor(
        in context: inout GraphicsContext,
        visibleW: CGFloat,
        viewMinX: CGFloat,
        floorY: CGFloat,
        totalH: CGFloat
    ) {
        let store = ArmyCharacterAssetStore.shared
        let tile = BrickLobbyEngine.brickTileSize
        let startCol = Int(floor(viewMinX / tile)) - 1
        let endCol = Int(ceil((viewMinX + visibleW) / tile)) + 1
        let floorH = max(1.0, totalH - floorY + 12.0)
        let rowCount = Int(ceil(floorH / tile)) + 1

        // Nền lót tối
        context.fill(
            Path(CGRect(x: 0.0, y: floorY, width: visibleW, height: floorH)),
            with: .color(Color(red: 18.0 / 255.0, green: 23.0 / 255.0, blue: 40.0 / 255.0))
        )

        if let tile0 = store.mapTile(index: 0),
           let tile1 = store.mapTile(index: 1),
           let topTile = store.mapTile(index: 2) {
            let r0 = context.resolve(Image(uiImage: tile0))
            let r1 = context.resolve(Image(uiImage: tile1))
            let rTop = context.resolve(Image(uiImage: topTile))

            // Vẽ 4+ hàng gạch gốc t1.png (ô 0 & 1 xen kẽ)
            for row in 0..<rowCount {
                let ty = floorY + CGFloat(row) * tile
                for col in startCol...endCol {
                    let tx = CGFloat(col) * tile - viewMinX
                    let rect = CGRect(x: tx, y: ty, width: tile + 0.4, height: tile + 0.4)
                    if row == 0 {
                        context.draw(rTop, in: CGRect(x: tx, y: ty, width: tile + 0.4, height: 6.5))
                        context.draw(r0, in: CGRect(x: tx, y: ty + 5.5, width: tile + 0.4, height: tile - 5.0))
                    } else {
                        let pick = ((col + row) & 1) == 0 ? r0 : r1
                        context.draw(pick, in: rect)
                    }
                }
            }

            // Phủ lớp bóng chiều sâu nhẹ xuống đáy sàn cho đồng bộ UI nút cam
            let shade = Gradient(colors: [
                Color.clear,
                Color(red: 10.0 / 255.0, green: 14.0 / 255.0, blue: 26.0 / 255.0).opacity(0.45)
            ])
            context.fill(
                Path(CGRect(x: 0.0, y: floorY + tile * 1.2, width: visibleW, height: floorH)),
                with: .linearGradient(shade, startPoint: CGPoint(x: 0, y: floorY + tile * 1.2), endPoint: CGPoint(x: 0, y: totalH))
            )
            return
        }

        // Fallback viền gạch sạch nếu thiếu file
        context.fill(
            Path(CGRect(x: 0.0, y: floorY, width: visibleW, height: 5.0)),
            with: .color(Color(red: 140.0 / 255.0, green: 180.0 / 255.0, blue: 210.0 / 255.0))
        )
    }

    private func drawNameplate(in context: inout GraphicsContext, name: String, x: CGFloat, y: CGFloat, color: Color) {
        let shadowTxt = context.resolve(
            Text(name)
                .font(.system(size: 9.5, weight: .heavy, design: .rounded))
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
                .font(.system(size: 9.5, weight: .heavy, design: .rounded))
                .foregroundColor(color)
        )
        context.draw(mainTxt, at: CGPoint(x: x, y: y), anchor: .center)
    }
}

// MARK: - Hộp thoại NPC phong cách mật ong Army 3
private struct ArmyNPCDialogueBanner: View {
    let npc: ArmyLobbyNPC
    let scale: CGFloat
    let onClose: () -> Void

    var body: some View {
        let corner = 10.0 * scale
        HStack(spacing: 10.0 * scale) {
            VStack(alignment: .leading, spacing: 2.5 * scale) {
                HStack(spacing: 5.0 * scale) {
                    Text(npc.name)
                        .font(.system(size: 10.8 * scale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                    Text("· \(npc.roleTitle)")
                        .font(.system(size: 9.2 * scale, weight: .bold, design: .rounded))
                        .foregroundColor(ArmyUIPalette.placeholderText)
                }
                Text(npc.greeting)
                    .font(.system(size: 9.8 * scale, weight: .semibold, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .lineLimit(2)
            }

            Button(action: onClose) {
                Text("Đóng")
                    .font(.system(size: 9.5 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .padding(.horizontal, 9.0 * scale)
                    .padding(.vertical, 5.0 * scale)
                    .background(
                        RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                            .fill(ArmyUIPalette.startMid)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                            .stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.4 * scale)
                    )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 12.0 * scale)
        .padding(.vertical, 7.5 * scale)
        .background(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [ArmyUIPalette.panelTop, ArmyUIPalette.panelMid, ArmyUIPalette.panelBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.8 * scale)
        )
        .shadow(color: Color.black.opacity(0.42), radius: 5.0 * scale, x: 0.0, y: 3.0 * scale)
        .frame(maxWidth: 370.0 * scale)
    }
}

// MARK: - 2 Nút Mũi Tên Trái / Phải Bo Tròn Vàng Cam
private struct RoundedTriangleShape: Shape {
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

private struct ArmyBrickDirectionButtons: View {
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
        let shape = RoundedTriangleShape(pointsRight: pointsRight)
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

// MARK: - Nút Tròn Vàng Cam Góc Dưới Phải (Bấm Quét 7 Góc Ngắm + Giật Bắn)
private struct ArmyBrickRoundActionButton: View {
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
