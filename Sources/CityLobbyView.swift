import SwiftUI
import UIKit

/// Sảnh Chính Thành Phố Công Nghệ (bgId=31 + tuyết rơi + 8 NPC gốc + nút tròn phải trỏ/mở NPC Quân nhu + Cửa hàng & Hành trang).
struct CityLobbyView: View {
    let playerName: String
    let loadout: ArmyClassicLoadout
    let onExitToSelect: () -> Void

    @StateObject private var engine: CityLobbyEngine
    @StateObject private var inventory: PlayerInventoryStore
    @State private var activeDialogNPC: ClassicLobbyNPCPlacement? = nil
    @State private var activeShopMode: QuartermasterShopMode? = nil
    @State private var activeDoctorTab: DoctorWorkshopTab? = nil
    @State private var activeTechTab: TechMechanicTab? = nil
    @State private var activeSpyFeature: SpyFeatureModal? = nil
    @State private var activeCaptainFeature: CaptainFeatureModal? = nil
    @State private var pendingBattleSetupMode: BattleModeKind? = nil
    @State private var activeBattleRequest: BattleLaunchRequest? = nil
    @State private var showLeftMenu: Bool = false
    @State private var showCharacterProfile: Bool = false

    init(playerName: String, loadout: ArmyClassicLoadout, onExitToSelect: @escaping () -> Void) {
        self.playerName = playerName
        self.loadout = loadout
        self.onExitToSelect = onExitToSelect
        _engine = StateObject(wrappedValue: CityLobbyEngine(playerName: playerName, loadout: loadout))
        _inventory = StateObject(wrappedValue: PlayerInventoryStore(playerName: playerName, initialLoadout: loadout))
    }

    private var isFullPanelOpen: Bool {
        activeShopMode != nil || activeDoctorTab != nil || activeTechTab != nil || activeSpyFeature != nil || activeCaptainFeature != nil || pendingBattleSetupMode != nil || activeBattleRequest != nil || showCharacterProfile || showLeftMenu
    }

    private var isOverlayOpen: Bool {
        activeDialogNPC != nil || isFullPanelOpen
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

            ZStack {
                // 1. Hậu cảnh Sảnh Tết 2027 (3 khung giờ Sáng / Hoàng hôn / Đêm) hoặc Thành Phố Công Nghệ
                if inventory.isTetLobbyTheme {
                    ArmyTet2027BgView(
                        scrollX: viewMinX,
                        worldScale: s,
                        timeSuffix: inventory.resolvedTetTimeSuffix,
                        lowGraphics: inventory.lowGraphicsMode,
                        showEffects: inventory.effectsEnabled
                    )
                    .frame(width: size.width, height: floorScreenY + 4.0)
                    .clipped()
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                } else {
                    ArmyCyberCityBgView(scrollX: viewMinX, worldScale: s)
                        .frame(width: size.width, height: floorScreenY + 4.0)
                        .clipped()
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                }

                // 2. Sàn gạch + đạo cụ + 8 NPC + nhân vật + Icon Quân hàm (LV) + hiệu ứng hoa đào / tuyết rơi
                CyberLobbyWorldCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    worldScale: s,
                    showEffects: inventory.effectsEnabled,
                    lowGraphics: inventory.lowGraphicsMode,
                    hideIcons: inventory.hideLobbyIcons,
                    isTetTheme: inventory.isTetLobbyTheme,
                    tetTimeSuffix: inventory.resolvedTetTimeSuffix,
                    rankIconId: inventory.currentRankIconId
                )
                .contentShape(Rectangle())
                .onTapGesture { location in
                    guard !isOverlayOpen else { return }
                    handleWorldTap(at: location, viewMinX: viewMinX, worldScale: s, floorScreenY: floorScreenY)
                }

                // 2b. Dải Thông báo độc quyền khi sở hữu Thẻ thông báo độc quyền (501)
                if !isFullPanelOpen && !inventory.exclusiveAnnouncement.isEmpty && inventory.quantityOfItemInBag(501) > 0 {
                    VStack {
                        HStack(spacing: 6.0 * uiScale) {
                            Image(systemName: "megaphone.fill")
                                .font(.system(size: 9.5 * uiScale, weight: .heavy))
                                .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.25))
                            Text("[\(inventory.resolvedPlayerName(fallback: playerName))] \(inventory.exclusiveAnnouncement)")
                                .font(.system(size: 9.5 * uiScale, weight: .heavy, design: .rounded))
                                .foregroundColor(Color(red: 1.0, green: 0.95, blue: 0.65))
                                .lineLimit(1)
                        }
                        .padding(.horizontal, 12.0 * uiScale)
                        .padding(.vertical, 4.0 * uiScale)
                        .background(Capsule().fill(Color.black.opacity(0.62)))
                        .overlay(Capsule().stroke(Color(red: 1.0, green: 0.84, blue: 0.24), lineWidth: 1.1))
                        .padding(.top, 8.0 * uiScale)
                        Spacer()
                    }
                    .allowsHitTesting(false)
                }

                // 3. Nút mũi tên vàng góc trên trái chuẩn video gốc (ẩn khi đang mở bảng)
                if !isFullPanelOpen {
                    LobbyTopLeftControlsView(
                        inventory: inventory,
                        scale: uiScale,
                        topLeadPad: leadPad,
                        onOpenLeftMenu: {
                            engine.inputMoveDir = 0
                            activeDialogNPC = nil
                            withAnimation(.easeOut(duration: 0.16)) {
                                showLeftMenu = true
                            }
                        }
                    )
                }

                // 4. Cụm nút điều khiển sảnh: Trái/Phải (moveB) + Nút tròn phải trỏ & mở NPC (shotB)
                if !isFullPanelOpen {
                    VStack {
                        Spacer()
                        HStack(alignment: .center) {
                            CyberDirectionArrowsPad(scale: uiScale) { dir in
                                if activeDialogNPC != nil && dir != 0 {
                                    activeDialogNPC = nil
                                }
                                engine.inputMoveDir = dir
                            }

                            Spacer()

                            CyberNPCInteractButton(
                                scale: uiScale,
                                hasTarget: engine.targetedNPCId != nil
                            ) {
                                interactWithNearestNPC()
                            }
                        }
                        .padding(.leading, leadPad)
                        .padding(.trailing, trailPad)
                        .padding(.bottom, bottomPad)
                    }
                }

                // 5. Các bảng NPC & Menu tách thành @ViewBuilder riêng (<= 8 nhánh, chuẩn iOS 16)
                npcDialogLayer(uiScale: uiScale)
                npcWorkshopsLayer()
                spyAndCaptainLayer()
                profileAndMenuLayer(trailPad: trailPad)
                battleOverlayLayer()
            }
            .frame(width: size.width, height: size.height)
        }
        .ignoresSafeArea(.all)
        .onAppear {
            engine.loadout = inventory.loadout
            engine.playerName = inventory.resolvedPlayerName(fallback: playerName)
            engine.start()
        }
        .onDisappear { engine.stop() }
        .onChange(of: inventory.customPlayerName) { _ in
            engine.playerName = inventory.resolvedPlayerName(fallback: playerName)
        }
        .onChange(of: inventory.loadout) { newLoadout in
            let switchedSkin = (newLoadout.fullBodySkinId != engine.loadout.fullBodySkinId)
            engine.loadout = newLoadout
            if switchedSkin {
                engine.resetSkinToIdle()
            }
        }
    }


    @ViewBuilder
    private func npcDialogLayer(uiScale: CGFloat) -> some View {
        if let npc = activeDialogNPC, !isFullPanelOpen {
            NPCDialogOverlay(
                npc: npc,
                scale: uiScale,
                onOpenShop: { mode in
                    engine.inputMoveDir = 0
                    activeDialogNPC = nil
                    activeShopMode = mode
                },
                onOpenDoctor: { tab in
                    engine.inputMoveDir = 0
                    activeDialogNPC = nil
                    activeDoctorTab = tab
                },
                onOpenTechWorkshop: { tab in
                    engine.inputMoveDir = 0
                    activeDialogNPC = nil
                    activeTechTab = tab
                },
                onOpenSpyFeature: { modal in
                    engine.inputMoveDir = 0
                    activeDialogNPC = nil
                    activeSpyFeature = modal
                },
                onOpenCaptainFeature: { modal in
                    engine.inputMoveDir = 0
                    activeDialogNPC = nil
                    activeCaptainFeature = modal
                },
                onOpenBattleMode: { mode in
                    engine.inputMoveDir = 0
                    activeDialogNPC = nil
                    if mode == .training {
                        engine.stop()
                        activeBattleRequest = BattleLaunchRequest(mode: .training, mapId: 0, difficulty: .normal)
                    } else {
                        pendingBattleSetupMode = mode
                    }
                },
                onExpandBag: {
                    inventory.expandBagDirectWithGem()
                },
                onDismiss: {
                    activeDialogNPC = nil
                }
            )
            .transition(.opacity)
        }
    }

    @ViewBuilder
    private func npcWorkshopsLayer() -> some View {
        if let shopMode = activeShopMode {
            if shopMode == .nangCap {
                PotentialUpgradePanelView(
                    inventory: inventory,
                    onClose: { activeShopMode = nil }
                )
                .transition(.opacity)
            } else {
                QuartermasterDualShopView(
                    mode: shopMode,
                    inventory: inventory,
                    onClose: { activeShopMode = nil }
                )
                .transition(.opacity)
            }
        }

        if let docTab = activeDoctorTab {
            DoctorWorkshopView(
                initialTab: docTab,
                inventory: inventory,
                onClose: { activeDoctorTab = nil }
            )
            .transition(.opacity)
        }

        if let techTab = activeTechTab {
            TechMechanicWorkshopView(
                initialTab: techTab,
                inventory: inventory,
                onClose: { activeTechTab = nil }
            )
            .transition(.opacity)
        }
    }

    @ViewBuilder
    private func spyAndCaptainLayer() -> some View {
        if let spyModal = activeSpyFeature {
            switch spyModal {
            case .mysteryBox:
                SpyMysteryBoxView(inventory: inventory) {
                    activeSpyFeature = nil
                }
                .transition(.opacity)
            case .guaranteedBox:
                SpyGuaranteedBoxView(inventory: inventory) {
                    activeSpyFeature = nil
                }
                .transition(.opacity)
            }
        }

        if let capModal = activeCaptainFeature {
            switch capModal {
            case .dailyQuests:
                CaptainDailyQuestView(inventory: inventory) {
                    activeCaptainFeature = nil
                }
                .transition(.opacity)
            case .luckyWheel:
                CaptainLuckyWheelView(inventory: inventory) {
                    activeCaptainFeature = nil
                }
                .transition(.opacity)
            case .passCard:
                CaptainPassView(inventory: inventory) {
                    activeCaptainFeature = nil
                }
                .transition(.opacity)
            }
        }
    }

    @ViewBuilder
    private func profileAndMenuLayer(trailPad: CGFloat) -> some View {
        if showCharacterProfile {
            CharacterProfileView(
                playerName: inventory.resolvedPlayerName(fallback: playerName),
                inventory: inventory,
                onOpenPotential: {
                    showCharacterProfile = false
                    activeShopMode = .nangCap
                },
                onClose: { showCharacterProfile = false }
            )
            .transition(.opacity)
        }

        if showLeftMenu {
            LobbyLeftMenuDrawerView(
                inventory: inventory,
                topTrailPad: trailPad,
                onOpenProfile: {
                    showLeftMenu = false
                    showCharacterProfile = true
                },
                onExitToSelect: {
                    showLeftMenu = false
                    onExitToSelect()
                },
                onClose: { showLeftMenu = false }
            )
            .transition(.opacity)
        }
    }

    private func interactWithNearestNPC() {
        engine.inputMoveDir = 0
        if let target = engine.nearestNPC(maxDistance: 135.0) {
            withAnimation(.easeOut(duration: 0.14)) {
                activeDialogNPC = target
            }
        }
    }

    @ViewBuilder
    private func battleOverlayLayer() -> some View {
        if let setupMode = pendingBattleSetupMode {
            BattleMatchSetupModal(
                mode: setupMode,
                onLaunch: { req in
                    pendingBattleSetupMode = nil
                    engine.inputMoveDir = 0
                    engine.stop()
                    activeBattleRequest = req
                },
                onClose: {
                    pendingBattleSetupMode = nil
                }
            )
            .transition(.opacity)
        }

        if let req = activeBattleRequest {
            ArmyBattleView(
                request: req,
                playerName: inventory.resolvedPlayerName(fallback: playerName),
                inventory: inventory,
                onExit: {
                    activeBattleRequest = nil
                    engine.loadout = inventory.loadout
                    engine.start()
                }
            )
            .transition(.opacity)
        }
    }

    private func handleWorldTap(at point: CGPoint, viewMinX: CGFloat, worldScale s: CGFloat, floorScreenY: CGFloat) {
        guard let npcs = Army3AssetStore.shared.data?.lobbyMap.npcs else { return }
        // Chỉ nhận chạm trong vùng chiều cao đứng của NPC
        guard point.y >= floorScreenY - 140.0 * s && point.y <= floorScreenY + 20.0 * s else { return }
        for npc in npcs {
            let npcWorldX = CGFloat(npc.col) * CityLobbyEngine.tileSize
            let npcScreenX = (npcWorldX - viewMinX) * s
            let hitRadius: CGFloat = (npc.isGate ? 42.0 : 32.0) * s
            if abs(point.x - npcScreenX) <= hitRadius {
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
                engine.inputMoveDir = 0
                withAnimation(.easeOut(duration: 0.14)) {
                    activeDialogNPC = npc
                }
                return
            }
        }
    }
}

// MARK: - World Canvas (map_t2 + itemrpg3 + 8 Official NPCs with Target Pointer + Player + Snowfall)

struct CyberLobbyWorldCanvas: View {
    @ObservedObject var engine: CityLobbyEngine
    let viewMinX: CGFloat
    let worldScale: CGFloat
    let showEffects: Bool
    let lowGraphics: Bool
    let hideIcons: Bool
    let isTetTheme: Bool
    let tetTimeSuffix: String
    let rankIconId: Int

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
            let nowMs = Int(t * 1000.0)

            // 1. Nền dưới sàn (đá ấm cho Sảnh Tết, xanh đậm cho Thành phố Công Nghệ)
            let floorBaseCol = isTetTheme
                ? (tetTimeSuffix == "_n"
                    ? Color(red: 44.0 / 255.0, green: 36.0 / 255.0, blue: 32.0 / 255.0)
                    : Color(red: 98.0 / 255.0, green: 82.0 / 255.0, blue: 64.0 / 255.0))
                : Color(red: 24.0 / 255.0, green: 32.0 / 255.0, blue: 54.0 / 255.0)
            context.fill(
                Path(CGRect(x: 0.0, y: floorY, width: size.width, height: max(0.0, size.height - floorY))),
                with: .color(floorBaseCol)
            )

            // 2. Sàn gạch (map_t4 chuẩn Sảnh Tết hoặc map_t2 Thành phố Công Nghệ)
            let tiles = isTetTheme ? store.tetMapTiles(suffix: tetTimeSuffix) : store.mapTiles(sheetName: "map_t2.png")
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

                // 3. Đạo cụ dọc sảnh (chậu đào/mai/quất Tết itemrpg5 hoặc trụ công nghệ itemrpg3)
                for prop in map.props {
                    let propImg: UIImage? = isTetTheme
                        ? (store.tetImage(named: "p5_\(prop.propId)\(tetTimeSuffix).png") ?? store.tetImage(named: "p5_\(prop.propId).png"))
                        : store.lobbyImage(named: "p3_\(prop.propId).png")
                    guard let propImg = propImg else { continue }
                    let pw = propImg.size.width * x4Scale
                    let ph = propImg.size.height * x4Scale
                    let centerX = ((CGFloat(prop.col) + 0.5) * CityLobbyEngine.tileSize - viewMinX) * s
                    let px = centerX - pw * 0.5
                    let py = floorY - ph
                    if px + pw < -24.0 || px > size.width + 24.0 { continue }
                    context.draw(context.resolve(Image(uiImage: propImg)), in: CGRect(x: px, y: py, width: pw, height: ph))
                }

                // 4. Toàn bộ 8 NPC Sảnh Chính gốc + mũi tên vàng trỏ mục tiêu trên NPC gần nhất
                for npc in map.npcs {
                    let npcWorldX = CGFloat(npc.col) * CityLobbyEngine.tileSize
                    let npcScreenX = (npcWorldX - viewMinX) * s
                    if npcScreenX < -120.0 * s || npcScreenX > size.width + 120.0 * s { continue }
                    let isTargeted = (engine.targetedNPCId == npc.id)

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
                            isPlayerNear: isNear,
                            isTargeted: isTargeted,
                            showLabel: !hideIcons
                        )
                    } else {
                        ArmyNPCRenderer.drawNPC(
                            in: &context,
                            npc: npc,
                            footX: npcScreenX,
                            floorY: floorY,
                            x4Scale: x4Scale,
                            worldScale: s,
                            elapsedTime: t,
                            isTargeted: isTargeted,
                            showLabel: !hideIcons
                        )
                    }
                }
            }

            // 5. Bụi chân lúc chạy gốc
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

            // 6. Nhân vật người chơi (cập nhật trực tiếp đồ vừa trang bị từ Hành trang!)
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
                showGroundShadow: true,
                elapsedTime: t,
                skinRow: engine.fullBodySkinRow,
                skinCol: engine.fullBodySkinCol,
                showEffects: showEffects
            )

            if !hideIcons {
                let displayName = engine.playerName.isEmpty ? "Chiến Binh" : engine.playerName
                let pShadow = Text(displayName)
                    .font(.system(size: 10.8 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.black.opacity(0.92))
                let pMain = Text(displayName)
                    .font(.system(size: 10.8 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 0.45, green: 0.95, blue: 1.0))
                let nameOffsetY: CGFloat = (engine.loadout.fullBodySkinId != nil || engine.loadout.skinPartsOverride != nil) ? 65.0 : 58.0
                let namePos = CGPoint(x: charScreenX, y: floorY - nameOffsetY * s)
                let rs = context.resolve(pShadow)
                context.draw(rs, at: CGPoint(x: namePos.x - 1.0, y: namePos.y), anchor: .center)
                context.draw(rs, at: CGPoint(x: namePos.x + 1.0, y: namePos.y), anchor: .center)
                context.draw(rs, at: CGPoint(x: namePos.x, y: namePos.y - 1.0), anchor: .center)
                context.draw(rs, at: CGPoint(x: namePos.x, y: namePos.y + 1.0), anchor: .center)
                context.draw(context.resolve(pMain), at: namePos, anchor: .center)

                // Icon quân hàm (LV) chuẩn gốc nằm ngay trên tên nhân vật (hỗ trợ 20 frame động cho cấp cao!)
                if let rankImg = store.rankIconImage(forIconId: rankIconId, nowMs: nowMs) {
                    let isBigAnimated = (rankIconId == 7130 || rankIconId == 7150 || rankIconId == 7170)
                    let rSz: CGFloat = (isBigAnimated ? 21.0 : 15.0) * s
                    let rRect = CGRect(x: namePos.x - rSz * 0.5, y: namePos.y - 8.5 * s - rSz, width: rSz, height: rSz)
                    context.draw(context.resolve(Image(uiImage: rankImg)), in: rRect)
                }
            }

            // 7. Hiệu ứng sảnh: Cánh hoa đào bay (Sảnh Tết) hoặc Tuyết rơi (Sảnh Công Nghệ)
            if showEffects {
                if isTetTheme {
                    drawTetPeachPetals(in: &context, store: store, size: size, s: s, t: t, scrollX: viewMinX, count: lowGraphics ? 10 : 24)
                } else {
                    drawLobbySnowfall(in: &context, store: store, size: size, s: s, t: t, scrollX: viewMinX, count: lowGraphics ? 12 : 32)
                }
            }
        }
    }

    private func drawTetPeachPetals(
        in context: inout GraphicsContext,
        store: Army3AssetStore,
        size: CGSize,
        s: CGFloat,
        t: Double,
        scrollX: CGFloat,
        count: Int
    ) {
        let petalImg = store.tetImage(named: "fw37_p.png")
        let spanW = size.width + 60.0 * s
        let spanH = size.height + 40.0 * s
        for i in 0..<count {
            let seed = Double(i)
            let speedY = 14.0 + Double((i * 11) % 16)
            let driftX = -16.0 - Double((i * 7) % 14)
            let baseX = Double((i * 113 + 29) % 1000) / 1000.0 * Double(spanW)
            let baseY = Double((i * 71 + 19) % 1000) / 1000.0 * Double(spanH)
            let sway = Foundation.sin(t * (1.4 + Double(i % 4) * 0.3) + seed) * 14.0
            let rawX = baseX + t * driftX + sway - Double(scrollX * s) * 0.25
            let rawY = baseY + t * speedY
            let x = CGFloat(((rawX.truncatingRemainder(dividingBy: Double(spanW))) + Double(spanW)).truncatingRemainder(dividingBy: Double(spanW))) - 30.0 * s
            let y = CGFloat(((rawY.truncatingRemainder(dividingBy: Double(spanH))) + Double(spanH)).truncatingRemainder(dividingBy: Double(spanH))) - 20.0 * s
            let sz = CGFloat(6.0 + Double(i % 4) * 1.4) * s
            let rot = Angle(degrees: t * (45.0 + Double(i % 5) * 14.0) + seed * 40.0)
            context.drawLayer { layer in
                layer.opacity = 0.85
                layer.translateBy(x: x, y: y)
                layer.rotate(by: rot)
                if let img = petalImg {
                    layer.draw(layer.resolve(Image(uiImage: img)), in: CGRect(x: -sz * 0.5, y: -sz * 0.5, width: sz, height: sz))
                } else {
                    layer.fill(Path(ellipseIn: CGRect(x: -sz * 0.4, y: -sz * 0.25, width: sz * 0.8, height: sz * 0.5)), with: .color(Color(red: 1.0, green: 0.68, blue: 0.80)))
                }
            }
        }
    }

    private func drawLobbySnowfall(
        in context: inout GraphicsContext,
        store: Army3AssetStore,
        size: CGSize,
        s: CGFloat,
        t: Double,
        scrollX: CGFloat,
        count: Int = 32
    ) {
        let w = size.width
        let h = size.height
        let snowFrames = store.effectFrames(named: "tuyet.png", count: 3)
        let dot2 = store.lobbyImage(named: "tuyet2.png")
        let dot3 = store.lobbyImage(named: "tuyet3.png")

        for i in 0..<count {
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
                    let bDist = radius * 0.58
                    let bLen = radius * 0.30
                    let bx = ca * bDist
                    let by = sa * bDist
                    flake.move(to: CGPoint(x: bx, y: by))
                    flake.addLine(to: CGPoint(x: bx + CGFloat(Foundation.cos(a + 0.58)) * bLen, y: by + CGFloat(Foundation.sin(a + 0.58)) * bLen))
                    flake.move(to: CGPoint(x: bx, y: by))
                    flake.addLine(to: CGPoint(x: bx + CGFloat(Foundation.cos(a - 0.58)) * bLen, y: by + CGFloat(Foundation.sin(a - 0.58)) * bLen))
                }
                layer.stroke(flake, with: .color(Color(red: 0.90, green: 0.96, blue: 1.0)), lineWidth: max(1.0, 1.25 * s))
            }
        }
    }
}

// MARK: - Authentic Clip Controls (moveB_left / moveB_right + shotB NPC Interact Button)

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

struct CyberNPCInteractButton: View {
    let scale: CGFloat
    let hasTarget: Bool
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
        .opacity(isPressed ? 1.0 : (hasTarget ? 0.94 : 0.62))
        .scaleEffect(isPressed ? 0.91 : (hasTarget ? 1.03 : 1.0))
        .shadow(
            color: (isPressed || hasTarget)
                ? Color(red: 1.0, green: 0.78, blue: 0.25).opacity(isPressed ? 0.65 : 0.42)
                : Color.black.opacity(0.40),
            radius: (isPressed ? 6.0 : 3.5) * scale,
            x: 0.0,
            y: 2.0 * scale
        )
        .animation(.easeOut(duration: 0.10), value: isPressed)
        .animation(.easeOut(duration: 0.16), value: hasTarget)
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
