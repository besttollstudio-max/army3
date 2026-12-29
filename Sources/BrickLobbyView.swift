import SwiftUI
import UIKit

/// Màn Sảnh Chính Mobi Army 3 hoàn chỉnh:
/// - 7 NPC chuẩn hình gốc 4Small9661..4Small9667 (Quân nhu, Tình báo, Đội trưởng, Đại úy, Tiến sĩ, Thủ quỹ, Gián điệp) — mỗi NPC mở bảng tính năng thật!
/// - Map Sảnh Gốc (parallax b180..b183 + mặt gạch t1.png + đạo cụ itemrpg2) kèm nút chuyển sang Đêm Thành Phố (TwilightCityBase).
/// - Nhân vật 30-frame gốc + Tập bắn đạn parabol có hiệu ứng nổ ngay trên sảnh.
struct BrickLobbyView: View {
    let playerName: String
    let loadout: ArmyCharacterLoadout
    let onExitToSelect: () -> Void

    @StateObject private var engine: BrickLobbyEngine
    @State private var showQuickNPCBar: Bool = false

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
            let uiScale = min(max(s, 0.78), 1.30)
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
                // 1. Hậu cảnh: Sảnh Gốc (b180..b183) HOẶC Đêm Phố (TwilightCityBase)
                if engine.useOriginalLobbyMap {
                    OriginalLobbyParallaxCanvas(viewMinX: viewMinX, worldScale: s)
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

                // 2. Mặt gạch gốc t1.png + Đạo cụ itemrpg2 + 7 NPC GỐC + Đạn/Nổ + Nhân vật 30-frame
                BrickFloorAndEntitiesCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    worldScale: s
                )
                .allowsHitTesting(false)

                // 3. Thanh HUD trên cùng: Quay lại | Quân hàm + Xu + Ngọc | Đi nhanh NPC + Sảnh Gốc/Đêm Phố
                VStack(spacing: 5.0 * uiScale) {
                    HStack(spacing: 6.0 * uiScale) {
                        Button(action: {
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            onExitToSelect()
                        }) {
                            RetroBackArrowIcon(scale: uiScale)
                        }
                        .buttonStyle(ArmyBackButtonStyle(scale: uiScale))

                        // Nhãn Quân hàm + Xu + Ngọc gọn đẹp (chạm vào mở nhanh Đại úy / Hành trang)
                        Button(action: {
                            if let major = engine.npcs.first(where: { $0.kind == .major }) {
                                engine.openNPCFeature(major)
                            }
                        }) {
                            HStack(spacing: 6.0 * uiScale) {
                                Text(engine.currentRank.name)
                                    .font(.system(size: 8.8 * uiScale, weight: .heavy, design: .rounded))
                                    .foregroundColor(Color(red: 92.0 / 255.0, green: 232.0 / 255.0, blue: 255.0 / 255.0))
                                Text("·")
                                    .foregroundColor(.white.opacity(0.6))
                                Text("\(engine.gold) Xu")
                                    .font(.system(size: 8.6 * uiScale, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(red: 255.0 / 255.0, green: 220.0 / 255.0, blue: 92.0 / 255.0))
                                Text("·")
                                    .foregroundColor(.white.opacity(0.6))
                                Text("\(engine.gems) Ngọc")
                                    .font(.system(size: 8.6 * uiScale, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(red: 130.0 / 255.0, green: 242.0 / 255.0, blue: 190.0 / 255.0))
                            }
                            .padding(.horizontal, 9.0 * uiScale)
                            .frame(height: 23.0 * uiScale)
                            .background(Capsule().fill(Color.black.opacity(0.52)))
                            .overlay(Capsule().stroke(Color.white.opacity(0.22), lineWidth: 1.0))
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        // Nút mở nhanh danh sách 7 NPC
                        Button(action: {
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            withAnimation(.easeInOut(duration: 0.16)) {
                                showQuickNPCBar.toggle()
                            }
                        }) {
                            Text(showQuickNPCBar ? "Ẩn NPC" : "7 NPC ▾")
                                .font(.system(size: 9.2 * uiScale, weight: .heavy, design: .rounded))
                                .foregroundColor(ArmyUIPalette.darkText)
                                .padding(.horizontal, 9.0 * uiScale)
                                .frame(height: 24.0 * uiScale)
                                .background(
                                    RoundedRectangle(cornerRadius: 7.0 * uiScale, style: .continuous)
                                        .fill(showQuickNPCBar ? ArmyUIPalette.startTop : ArmyUIPalette.goldBtnTop)
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 7.0 * uiScale, style: .continuous)
                                        .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.5 * uiScale)
                                )
                        }
                        .buttonStyle(.plain)

                        Button(action: {
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            engine.useOriginalLobbyMap.toggle()
                        }) {
                            Text(engine.useOriginalLobbyMap ? "Sảnh Gốc" : "Đêm Phố")
                                .font(.system(size: 9.2 * uiScale, weight: .heavy, design: .rounded))
                                .foregroundColor(ArmyUIPalette.darkText)
                                .padding(.horizontal, 9.0 * uiScale)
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
                                        .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.5 * uiScale)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.top, 9.0 * uiScale)
                    .padding(.leading, max(proxy.safeAreaInsets.leading + 10.0, 42.0 * uiScale))
                    .padding(.trailing, max(proxy.safeAreaInsets.trailing + 10.0, 26.0 * uiScale))

                    // Thanh dịch chuyển nhanh tới 7 NPC thật (bật khi bấm "7 NPC")
                    if showQuickNPCBar {
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 5.0 * uiScale) {
                                ForEach(engine.npcs) { npc in
                                    ArmyMiniPillButton(title: npc.name, isLit: engine.nearbyNPC?.id == npc.id, scale: uiScale) {
                                        showQuickNPCBar = false
                                        engine.teleportToNPC(npc)
                                    }
                                }
                            }
                            .padding(.horizontal, max(proxy.safeAreaInsets.leading + 10.0, 42.0 * uiScale))
                        }
                        .transition(.opacity)
                    }

                    // Toast thông báo thao tác
                    if let msg = engine.toastMessage {
                        Text(msg)
                            .font(.system(size: 9.6 * uiScale, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.white)
                            .padding(.horizontal, 12.0 * uiScale)
                            .padding(.vertical, 5.0 * uiScale)
                            .background(Capsule().fill(Color.black.opacity(0.72)))
                            .overlay(Capsule().stroke(ArmyUIPalette.goldBtnTop.opacity(0.85), lineWidth: 1.2))
                            .transition(.opacity)
                            .allowsHitTesting(false)
                    }

                    Spacer()
                }

                // 4. Nút điều khiển chuẩn Army 3: Trái/Phải (trái) | Nút mở tính năng NPC + Nút tròn Bắn/Ngắm (phải)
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
                                    let impact = UIImpactFeedbackGenerator(style: .medium)
                                    impact.impactOccurred()
                                    engine.openNPCFeature(near)
                                }) {
                                    VStack(spacing: 0.5 * uiScale) {
                                        Text(near.actionLabel)
                                            .font(.system(size: 10.0 * uiScale, weight: .heavy, design: .rounded))
                                            .foregroundColor(ArmyUIPalette.darkText)
                                        Text(near.name)
                                            .font(.system(size: 7.5 * uiScale, weight: .bold, design: .rounded))
                                            .foregroundColor(ArmyUIPalette.darkText.opacity(0.85))
                                    }
                                    .padding(.horizontal, 12.0 * uiScale)
                                    .frame(height: 38.0 * uiScale)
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
                                            .stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.9 * uiScale)
                                    )
                                    .shadow(color: Color.black.opacity(0.45), radius: 3.5 * uiScale, x: 0.0, y: 2.0 * uiScale)
                                }
                                .buttonStyle(.plain)
                            }

                            ArmyBrickRoundActionButton(scale: uiScale) {
                                engine.triggerAimAndFire()
                            }
                        }
                    }
                    .padding(.leading, leadPad)
                    .padding(.trailing, trailPad)
                    .padding(.bottom, bottomPad)
                }

                // 5. Bảng Tính Năng của NPC khi đang mở
                if let activeNPC = engine.activeFeatureNPC {
                    ArmyNPCFeatureSheet(
                        npc: activeNPC,
                        engine: engine,
                        scale: uiScale
                    ) {
                        engine.activeFeatureNPC = nil
                    }
                    .transition(.opacity)
                }
            }
            .frame(width: size.width, height: size.height)
        }
        .ignoresSafeArea(.all)
        .onAppear { engine.start() }
        .onDisappear { engine.stop() }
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

            let skyGrad = Gradient(colors: [
                Color(red: 36.0 / 255.0, green: 62.0 / 255.0, blue: 104.0 / 255.0),
                Color(red: 78.0 / 255.0, green: 122.0 / 255.0, blue: 168.0 / 255.0),
                Color(red: 132.0 / 255.0, green: 170.0 / 255.0, blue: 204.0 / 255.0)
            ])
            context.fill(
                Path(CGRect(x: 0, y: 0, width: w, height: h)),
                with: .linearGradient(skyGrad, startPoint: CGPoint(x: 0, y: 0), endPoint: CGPoint(x: 0, y: h))
            )

            if let img = store.lobbyImage(named: "bg_183.png") {
                drawTiledParallax(in: &context, image: img, canvasW: w, bottomY: h, targetH: h, scrollX: viewMinX * worldScale * 0.08)
            }
            if let img = store.lobbyImage(named: "bg_182.png") {
                drawTiledParallax(in: &context, image: img, canvasW: w, bottomY: h - h * 0.14, targetH: img.size.height * worldScale * 0.36, scrollX: viewMinX * worldScale * 0.16)
            }
            if let img = store.lobbyImage(named: "bg_181.png") {
                drawTiledParallax(in: &context, image: img, canvasW: w, bottomY: h, targetH: img.size.height * worldScale * 0.42, scrollX: viewMinX * worldScale * 0.28)
            }
            if let img = store.lobbyImage(named: "bg_180.png") {
                drawTiledParallax(in: &context, image: img, canvasW: w, bottomY: h + 2.0, targetH: img.size.height * worldScale * 0.44, scrollX: viewMinX * worldScale * 0.44)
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

// MARK: - Canvas Mặt Gạch t1.png + Đạo Cụ itemrpg2 + 7 NPC GỐC + Đạn/Nổ + Nhân Vật 30-Frame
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

                drawOriginalBrickFloor(in: &world, visibleW: visibleW, viewMinX: viewMinX, floorY: floorY, totalH: vh)

                world.drawLayer { scene in
                    scene.translateBy(x: -viewMinX, y: 0.0)
                    let store = ArmyCharacterAssetStore.shared

                    // 1. Đạo cụ Sảnh Gốc (itemrpg2/{7, 9, 10, 27})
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

                    // 2. 7 NPC Sảnh Chính chuẩn hình ảnh gốc (4Small9661..4Small9667 -> npc_0..npc_6.png)
                    for npc in engine.npcs {
                        if npc.x + 90.0 < viewMinX || npc.x - 90.0 > viewMinX + visibleW {
                            continue
                        }
                        let isNear = (engine.nearbyNPC?.id == npc.id)

                        ArmyOriginalNPCRenderer.draw(
                            in: &scene,
                            spriteName: npc.spriteName,
                            footX: npc.x,
                            footY: footY,
                            scale: npc.scale,
                            facingRight: engine.npcFacingRight(for: npc),
                            isBreathingDown: engine.npcIsBreathingDown(for: npc),
                            isHighlighted: isNear
                        )

                        let npcH: CGFloat = (store.lobbyImage(named: npc.spriteName)?.size.height ?? 172.0) * npc.scale
                        drawNameplate(
                            in: &scene,
                            name: npc.name,
                            x: npc.x,
                            y: footY - npcH - 9.0,
                            color: isNear
                                ? Color(red: 255.0 / 255.0, green: 242.0 / 255.0, blue: 120.0 / 255.0)
                                : Color(red: 255.0 / 255.0, green: 204.0 / 255.0, blue: 82.0 / 255.0)
                        )
                    }

                    // 3. Bụi bước chân
                    for p in engine.dust {
                        let r = p.radius
                        scene.fill(
                            Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2.0, height: r * 2.0)),
                            with: .color(Color(red: 205.0 / 255.0, green: 215.0 / 255.0, blue: 230.0 / 255.0).opacity(p.opacity))
                        )
                    }

                    // 4. Nhân vật người chơi 30-frame gốc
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

                    // 5. Đạn tập bắn parabol & hiệu ứng nổ
                    for sh in engine.shells {
                        let r: CGFloat = 3.2
                        scene.fill(
                            Path(ellipseIn: CGRect(x: sh.x - r * 1.7, y: sh.y - r * 1.7, width: r * 3.4, height: r * 3.4)),
                            with: .color(Color.orange.opacity(0.45))
                        )
                        scene.fill(
                            Path(ellipseIn: CGRect(x: sh.x - r, y: sh.y - r, width: r * 2.0, height: r * 2.0)),
                            with: .color(Color.yellow)
                        )
                    }

                    for ex in engine.explosions {
                        let p = CGFloat(min(1.0, ex.age / max(ex.duration, 0.01)))
                        let rad = 6.0 + p * 24.0
                        let alpha = Double(1.0 - p)
                        scene.fill(
                            Path(ellipseIn: CGRect(x: ex.x - rad, y: ex.y - rad, width: rad * 2.0, height: rad * 2.0)),
                            with: .color(Color.orange.opacity(alpha * 0.55))
                        )
                        let core = rad * 0.55
                        scene.fill(
                            Path(ellipseIn: CGRect(x: ex.x - core, y: ex.y - core, width: core * 2.0, height: core * 2.0)),
                            with: .color(Color.yellow.opacity(alpha * 0.85))
                        )
                    }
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

// MARK: - Nút Tròn Vàng Cam Góc Dưới Phải (Ngắm & Bắn Tập Trên Sảnh)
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
