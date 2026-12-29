import SwiftUI
import UIKit

/// Màn Sảnh Chính Mobi Army 3 Full Shop & Đồ Họa Chuẩn Gốc:
/// - Đã sửa sàn gạch map_t1 (hàng 0 = tile 0 có viền sàn kim loại sẵn, hàng 1+ = tile 1 gạch nền phẳng).
/// - Đã sửa nền parallax b180..b183 khớp sát chân trời (không còn dải lơ lửng).
/// - Đã sửa hướng mặt gốc của cả 7 NPC + hiệu ứng nổ (eff_no 5F), khói (eff_smoke 4F), lóe đạn (eff_sao 3F), hào quang (setaura_*).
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
            let topLeadPad = max(proxy.safeAreaInsets.leading + 10.0, 42.0 * uiScale)
            let topTrailPad = max(proxy.safeAreaInsets.trailing + 10.0, 26.0 * uiScale)

            ZStack {
                lobbyBackgroundLayer(size: size, bgRect: bgRect, floorScreenY: floorScreenY, viewMinX: viewMinX, worldScale: s)

                BrickFloorAndEntitiesCanvas(engine: engine, viewMinX: viewMinX, worldScale: s)
                    .allowsHitTesting(false)

                lobbyTopHudLayer(uiScale: uiScale, topLeadPad: topLeadPad, topTrailPad: topTrailPad)

                lobbyBottomControlsLayer(uiScale: uiScale, leadPad: leadPad, trailPad: trailPad, bottomPad: bottomPad)

                if let activeNPC = engine.activeFeatureNPC {
                    ArmyNPCFeatureSheet(npc: activeNPC, engine: engine, scale: uiScale) {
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

    @ViewBuilder
    private func lobbyBackgroundLayer(
        size: CGSize,
        bgRect: CGRect,
        floorScreenY: CGFloat,
        viewMinX: CGFloat,
        worldScale: CGFloat
    ) -> some View {
        if engine.useOriginalLobbyMap {
            OriginalLobbyParallaxCanvas(viewMinX: viewMinX, worldScale: worldScale)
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
    }

    @ViewBuilder
    private func lobbyTopHudLayer(uiScale: CGFloat, topLeadPad: CGFloat, topTrailPad: CGFloat) -> some View {
        let store = ArmyCharacterAssetStore.shared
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

                // HUD Quân hàm + Xu + Ngọc dùng icon thật giải mã (ui_gold, ui_gem)
                Button(action: {
                    if let major = engine.npcs.first(where: { $0.kind == .major }) {
                        engine.openNPCFeature(major)
                    }
                }) {
                    HStack(spacing: 5.0 * uiScale) {
                        Text(engine.currentRank.name)
                            .font(.system(size: 8.6 * uiScale, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(red: 92.0 / 255.0, green: 232.0 / 255.0, blue: 255.0 / 255.0))
                        Text("·")
                            .foregroundColor(.white.opacity(0.5))
                        if let gImg = store.effectImage(named: "ui_gold.png") {
                            Image(uiImage: gImg).resizable().scaledToFit().frame(width: 11.0 * uiScale, height: 11.0 * uiScale)
                        }
                        Text("\(engine.gold)")
                            .font(.system(size: 8.5 * uiScale, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(red: 255.0 / 255.0, green: 220.0 / 255.0, blue: 92.0 / 255.0))
                        Text("·")
                            .foregroundColor(.white.opacity(0.5))
                        if let dImg = store.effectImage(named: "ui_gem.png") {
                            Image(uiImage: dImg).resizable().scaledToFit().frame(width: 11.0 * uiScale, height: 11.0 * uiScale)
                        }
                        Text("\(engine.gems)")
                            .font(.system(size: 8.5 * uiScale, weight: .bold, design: .monospaced))
                            .foregroundColor(Color(red: 130.0 / 255.0, green: 242.0 / 255.0, blue: 190.0 / 255.0))
                    }
                    .padding(.horizontal, 9.0 * uiScale)
                    .frame(height: 23.0 * uiScale)
                    .background(Capsule().fill(Color.black.opacity(0.54)))
                    .overlay(Capsule().stroke(Color.white.opacity(0.24), lineWidth: 1.0))
                }
                .buttonStyle(.plain)

                Spacer()

                // Nút mở nhanh Full Shop (Quân nhu) từ bất kỳ vị trí nào trên sảnh
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    if let qm = engine.npcs.first(where: { $0.kind == .quartermaster }) {
                        engine.openNPCFeature(qm)
                    }
                }) {
                    Text("Full Shop")
                        .font(.system(size: 9.0 * uiScale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .padding(.horizontal, 9.0 * uiScale)
                        .frame(height: 24.0 * uiScale)
                        .background(RoundedRectangle(cornerRadius: 7.0 * uiScale, style: .continuous).fill(ArmyUIPalette.startTop))
                        .overlay(RoundedRectangle(cornerRadius: 7.0 * uiScale, style: .continuous).stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.5 * uiScale))
                }
                .buttonStyle(.plain)

                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    withAnimation(.easeInOut(duration: 0.16)) {
                        showQuickNPCBar.toggle()
                    }
                }) {
                    Text(showQuickNPCBar ? "Ẩn NPC" : "7 NPC ▾")
                        .font(.system(size: 9.0 * uiScale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .padding(.horizontal, 8.5 * uiScale)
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
                        .font(.system(size: 9.0 * uiScale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .padding(.horizontal, 8.5 * uiScale)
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
            .padding(.leading, topLeadPad)
            .padding(.trailing, topTrailPad)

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
                    .padding(.horizontal, topLeadPad)
                }
                .transition(.opacity)
            }

            if let msg = engine.toastMessage {
                Text(msg)
                    .font(.system(size: 9.4 * uiScale, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.white)
                    .padding(.horizontal, 12.0 * uiScale)
                    .padding(.vertical, 5.0 * uiScale)
                    .background(Capsule().fill(Color.black.opacity(0.74)))
                    .overlay(Capsule().stroke(ArmyUIPalette.goldBtnTop.opacity(0.85), lineWidth: 1.2))
                    .transition(.opacity)
                    .allowsHitTesting(false)
            }

            Spacer()
        }
    }

    @ViewBuilder
    private func lobbyBottomControlsLayer(
        uiScale: CGFloat,
        leadPad: CGFloat,
        trailPad: CGFloat,
        bottomPad: CGFloat
    ) -> some View {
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

// MARK: - Hậu cảnh Parallax 4 lớp gốc (đã căn sát chân trời, loại bỏ dải lơ lửng)
private struct OriginalLobbyParallaxCanvas: View {
    let viewMinX: CGFloat
    let worldScale: CGFloat

    var body: some View {
        Canvas { context, size in
            let store = ArmyCharacterAssetStore.shared
            let h = size.height
            let w = size.width

            // 1. Bầu trời gốc b183 phủ trọn chiều cao khung nền
            if let img = store.lobbyImage(named: "bg_183.png") {
                drawTiledParallax(in: &context, image: img, canvasW: w, bottomY: h, targetH: h, scrollX: viewMinX * worldScale * 0.06)
            } else {
                let skyGrad = Gradient(colors: [
                    Color(red: 116.0 / 255.0, green: 153.0 / 255.0, blue: 205.0 / 255.0),
                    Color(red: 199.0 / 255.0, green: 224.0 / 255.0, blue: 244.0 / 255.0)
                ])
                context.fill(Path(CGRect(x: 0, y: 0, width: w, height: h)), with: .linearGradient(skyGrad, startPoint: .zero, endPoint: CGPoint(x: 0, y: h)))
            }

            // 2. Đường chân trời xa b182 đặt bám sát mặt sàn (bottomY = h - 22*worldScale, không lơ lửng)
            if let img = store.lobbyImage(named: "bg_182.png") {
                drawTiledParallax(
                    in: &context,
                    image: img,
                    canvasW: w,
                    bottomY: h - 18.0 * worldScale,
                    targetH: img.size.height * worldScale * 0.48,
                    scrollX: viewMinX * worldScale * 0.14
                )
            }

            // 3. Căn cứ trung cảnh b181 bám sát mặt sàn
            if let img = store.lobbyImage(named: "bg_181.png") {
                drawTiledParallax(
                    in: &context,
                    image: img,
                    canvasW: w,
                    bottomY: h + 1.0,
                    targetH: img.size.height * worldScale * 0.46,
                    scrollX: viewMinX * worldScale * 0.26
                )
            }

            // 4. Tường thành / căn cứ cận cảnh b180 bám sát mép sàn gạch
            if let img = store.lobbyImage(named: "bg_180.png") {
                drawTiledParallax(
                    in: &context,
                    image: img,
                    canvasW: w,
                    bottomY: h + 2.0,
                    targetH: img.size.height * worldScale * 0.46,
                    scrollX: viewMinX * worldScale * 0.42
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

// MARK: - Canvas Mặt Gạch t1.png Chuẩn Gốc + 7 NPC Chuẩn Hướng + Hiệu Ứng Khói/Nổ/Sao Thật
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

                    // 1. Đạo cụ Sảnh Chính gốc (itemrpg2/{7, 9, 10, 27})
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

                    // 2. 7 NPC Sảnh Chính chuẩn hình & đúng hướng mặt gốc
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
                            nativeFacesRight: npc.nativeFacesRight,
                            wantFaceRight: engine.npcWantFaceRight(for: npc),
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

                    // 3. Khói bước chân & đuôi đạn dùng ảnh gốc eff_smoke.png (4 frame)
                    let smokeFrames = store.effectFrames(named: "eff_smoke.png", frameCount: 4)
                    if !smokeFrames.isEmpty {
                        for p in engine.dust {
                            let prog = max(0.0, min(0.99, p.age / max(p.lifetime, 0.01)))
                            let fIdx = min(smokeFrames.count - 1, Int(prog * Double(smokeFrames.count)))
                            let img = smokeFrames[fIdx]
                            let w = img.size.width * p.scale
                            let h = img.size.height * p.scale
                            scene.drawLayer { sl in
                                sl.opacity = (1.0 - prog) * 0.78
                                let resolved = sl.resolve(Image(uiImage: img))
                                sl.draw(resolved, in: CGRect(x: p.x - w * 0.5, y: p.y - h * 0.5, width: w, height: h))
                            }
                        }
                    }

                    // 4. Nhân vật người chơi 30-frame + Hào quang thật 2 lớp
                    ArmyCharacterRenderer.draw(
                        in: &scene,
                        cf: engine.currentCf,
                        loadout: engine.loadout,
                        footX: engine.playerX,
                        footY: footY,
                        groundY: footY,
                        scale: BrickLobbyEngine.characterScale,
                        facingRight: engine.facingRight,
                        showGroundShadow: true,
                        elapsedTime: engine.elapsedTime
                    )

                    drawNameplate(
                        in: &scene,
                        name: engine.playerName,
                        x: engine.playerX,
                        y: footY - 56.0,
                        color: Color(red: 92.0 / 255.0, green: 232.0 / 255.0, blue: 255.0 / 255.0)
                    )

                    // 5. Tia lóe nòng súng & viên đạn dùng ảnh sao gốc eff_sao.png (3 frame)
                    let saoFrames = store.effectFrames(named: "eff_sao.png", frameCount: 3)
                    for fl in engine.muzzleFlashes {
                        let prog = max(0.0, min(0.99, fl.age / max(fl.duration, 0.01)))
                        if !saoFrames.isEmpty {
                            let img = saoFrames[min(saoFrames.count - 1, Int(prog * Double(saoFrames.count)))]
                            let d = 24.0 * CGFloat(1.0 - prog * 0.3)
                            scene.drawLayer { ml in
                                ml.blendMode = .plusLighter
                                ml.opacity = 1.0 - prog
                                let resolved = ml.resolve(Image(uiImage: img))
                                ml.draw(resolved, in: CGRect(x: fl.x - d * 0.5, y: fl.y - d * 0.5, width: d, height: d))
                            }
                        }
                    }

                    for sh in engine.shells {
                        if !saoFrames.isEmpty {
                            let img = saoFrames[Int(sh.age * 18.0) % saoFrames.count]
                            let d: CGFloat = 15.0
                            let resolved = scene.resolve(Image(uiImage: img))
                            scene.draw(resolved, in: CGRect(x: sh.x - d * 0.5, y: sh.y - d * 0.5, width: d, height: d))
                        } else {
                            let r: CGFloat = 3.2
                            scene.fill(Path(ellipseIn: CGRect(x: sh.x - r, y: sh.y - r, width: r * 2.0, height: r * 2.0)), with: .color(.yellow))
                        }
                    }

                    // 6. Vụ nổ thật 5-frame giải mã từ x4/eff/no.png (128x128 mỗi frame!)
                    let boomFrames = store.effectFrames(named: "eff_no.png", frameCount: 5)
                    for ex in engine.explosions {
                        let prog = max(0.0, min(0.99, ex.age / max(ex.duration, 0.01)))
                        if !boomFrames.isEmpty {
                            let fIdx = min(boomFrames.count - 1, Int(prog * Double(boomFrames.count)))
                            let img = boomFrames[fIdx]
                            let w = img.size.width * ex.scale
                            let h = img.size.height * ex.scale
                            let resolved = scene.resolve(Image(uiImage: img))
                            scene.draw(resolved, in: CGRect(x: ex.x - w * 0.5, y: ex.y - h * 0.72, width: w, height: h))
                        }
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
        let startCol = Int(Foundation.floor(Double(viewMinX / tile))) - 1
        let endCol = Int(Foundation.ceil(Double((viewMinX + visibleW) / tile))) + 1
        let floorH = max(1.0, totalH - floorY + 12.0)
        let rowCount = Int(Foundation.ceil(Double(floorH / tile))) + 1

        context.fill(
            Path(CGRect(x: 0.0, y: floorY, width: visibleW, height: floorH)),
            with: .color(Color(red: 22.0 / 255.0, green: 28.0 / 255.0, blue: 42.0 / 255.0))
        )

        // Chuẩn map_t1.png gốc:
        // - Hàng 0 dùng tile 0 (có sẵn viền sàn mặt trên nguyên bản, không bị bóp méo)
        // - Hàng 1..N dùng tile 1 (gạch thép xám xanh đồng nhất phía dưới, không bị caro loang lổ)
        if let topSurfaceTile = store.mapTile(index: 0),
           let bodyWallTile = store.mapTile(index: 1) {
            let rTop = context.resolve(Image(uiImage: topSurfaceTile))
            let rBody = context.resolve(Image(uiImage: bodyWallTile))

            for row in 0..<rowCount {
                let ty = floorY + CGFloat(row) * tile
                let chosen = (row == 0) ? rTop : rBody
                for col in startCol...endCol {
                    let tx = CGFloat(col) * tile - viewMinX
                    let rect = CGRect(x: tx, y: ty, width: tile + 0.5, height: tile + 0.5)
                    context.draw(chosen, in: rect)
                }
            }

            // Phủ bóng dịu dần xuống đáy màn hình để nổi bật cụm nút điều khiển
            let shade = Gradient(colors: [
                Color.clear,
                Color(red: 8.0 / 255.0, green: 12.0 / 255.0, blue: 22.0 / 255.0).opacity(0.42)
            ])
            context.fill(
                Path(CGRect(x: 0.0, y: floorY + tile * 1.1, width: visibleW, height: floorH)),
                with: .linearGradient(shade, startPoint: CGPoint(x: 0, y: floorY + tile * 1.1), endPoint: CGPoint(x: 0, y: totalH))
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

// MARK: - Nút Tròn Vàng Cam Góc Dưới Phải (Ngắm & Bắn Nổ Thật Trên Sảnh)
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
