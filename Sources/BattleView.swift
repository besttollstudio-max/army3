import SwiftUI
import UIKit

// MARK: - 1. Bảng Chọn Bản Đồ Chiến Đấu (Giữ tương thích với CityLobbyView cho chế độ 1v1 / 2v2)

struct BattleMatchSetupModal: View {
    let mode: BattleModeKind
    let onLaunch: (BattleLaunchRequest) -> Void
    let onClose: () -> Void

    @State private var selectedMapId: Int = 0
    @State private var selectedDifficulty: BattleDifficulty = .easy

    private let headerNavy = Color(red: 0.0 / 255.0, green: 64.0 / 255.0, blue: 114.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let panelBg = Color(red: 14.0 / 255.0, green: 52.0 / 255.0, blue: 80.0 / 255.0)
    private let cardBg = Color(red: 25.0 / 255.0, green: 74.0 / 255.0, blue: 108.0 / 255.0)
    private let goldYellow = Color(red: 1.0, green: 0.90, blue: 0.25)

    private var availableMaps: [BattleMapDef] {
        let all = Army3AssetStore.shared.battleMaps
        let picked = all.filter { $0.id == 0 }
        if !picked.isEmpty { return picked }
        return Array(all.prefix(1))
    }

    var body: some View {
        let maps = availableMaps
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let w = min(proxy.size.width * 0.76, 440.0 * s)
            let h = min(proxy.size.height * 0.78, 260.0 * s)

            ZStack {
                Color.black.opacity(0.60)
                    .ignoresSafeArea(.all)
                    .onTapGesture { onClose() }

                VStack(spacing: 0.0) {
                    HStack {
                        Text("\(mode.title.uppercased()) · MOBI ARMY 3")
                            .font(.system(size: 12.2 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(goldYellow)
                        Spacer()
                        ClassicDrawerGoldButton(title: "Đóng", width: 52.0 * s, height: 22.0 * s, scale: s) {
                            onClose()
                        }
                    }
                    .padding(.horizontal, 12.0 * s)
                    .frame(height: 35.0 * s)
                    .background(headerNavy)

                    HStack {
                        Text("Chọn bản đồ chiến đấu chuẩn gốc (vật lý gió 2D · phá đất mặt nạ hole)")
                            .font(.system(size: 8.4 * s, weight: .bold))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Spacer()
                    }
                    .padding(.horizontal, 12.0 * s)
                    .frame(height: 22.0 * s)
                    .background(subBarCyan)

                    VStack(spacing: 10.0 * s) {
                        HStack(spacing: 6.0 * s) {
                            Text("Độ khó:")
                                .font(.system(size: 9.4 * s, weight: .heavy))
                                .foregroundColor(goldYellow)
                            ForEach(BattleDifficulty.allCases) { diff in
                                let isSel = (selectedDifficulty == diff)
                                Button(action: { selectedDifficulty = diff }) {
                                    Text(diff.label)
                                        .font(.system(size: 9.0 * s, weight: .heavy))
                                        .foregroundColor(isSel ? Color(red: 0.22, green: 0.08, blue: 0.0) : Color.white)
                                        .padding(.horizontal, 11.0 * s)
                                        .padding(.vertical, 5.0 * s)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6.0 * s)
                                                .fill(isSel ? goldYellow : cardBg)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 6.0 * s)
                                                .stroke(isSel ? Color.white : Color.white.opacity(0.25), lineWidth: 1.0)
                                        )
                                }
                                .buttonStyle(.plain)
                            }
                            Spacer()
                        }

                        HStack(spacing: 10.0 * s) {
                            ForEach(maps) { m in
                                mapCard(map: m, scale: s)
                            }
                        }

                        Spacer(minLength: 2.0)

                        HStack {
                            Spacer()
                            ClassicDrawerGoldButton(title: "Vào trận!", width: 138.0 * s, height: 30.0 * s, scale: s) {
                                onLaunch(BattleLaunchRequest(mode: mode, mapId: selectedMapId, difficulty: selectedDifficulty))
                            }
                            Spacer()
                        }
                    }
                    .padding(12.0 * s)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(panelBg)
                }
                .frame(width: w, height: h)
                .clipShape(RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous)
                        .stroke(subBarCyan, lineWidth: 1.8 * s)
                )
            }
        }
        .ignoresSafeArea(.all)
    }

    @ViewBuilder
    private func mapCard(map: BattleMapDef, scale s: CGFloat) -> some View {
        let isSel = (selectedMapId == map.id)
        let desc = "Cầu băng 3 vòm HD · Tuyết rơi · Phá đất thật"
        Button(action: { selectedMapId = map.id }) {
            VStack(alignment: .leading, spacing: 4.0 * s) {
                HStack {
                    Text(map.name)
                        .font(.system(size: 11.0 * s, weight: .heavy, design: .rounded))
                        .foregroundColor(isSel ? goldYellow : Color.white)
                    Spacer()
                    Text("\(map.width)×\(map.height)")
                        .font(.system(size: 7.8 * s, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.75))
                }
                Text(desc)
                    .font(.system(size: 8.2 * s, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.84))
                    .lineLimit(2)
            }
            .padding(10.0 * s)
            .frame(maxWidth: .infinity, minHeight: 62.0 * s, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 8.0 * s)
                    .fill(isSel ? Color(red: 0.0, green: 0.42, blue: 0.68) : cardBg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8.0 * s)
                    .stroke(isSel ? goldYellow : Color.white.opacity(0.24), lineWidth: isSel ? 1.8 : 0.9)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 2. Màn Luyện Tập & Chiến Đấu Mới Hoàn Toàn Chuẩn Demo Gốc Mobi Army 3

struct ArmyBattleView: View {
    let request: BattleLaunchRequest
    let playerName: String
    @ObservedObject var inventory: PlayerInventoryStore
    let onExit: () -> Void

    @StateObject private var engine: ArmyBattleEngine
    @State private var showExitConfirm: Bool = false
    @State private var showLeftDrawer: Bool = false
    @State private var showFunctionMenu: Bool = false
    @State private var leftDrawerTab: Int = 0 // 0=Ba lô, 1=Chức Năng
    @State private var activeDpadDir: Int = 0 // 0=none, 1=U, 2=D, 3=L, 4=R
    @State private var lastPanTranslation: CGSize = .zero

    init(
        request: BattleLaunchRequest,
        playerName: String,
        inventory: PlayerInventoryStore,
        onExit: @escaping () -> Void
    ) {
        self.request = request
        self.playerName = playerName
        self.inventory = inventory
        self.onExit = onExit
        _engine = StateObject(wrappedValue: ArmyBattleEngine(request: request, playerName: playerName, inventory: inventory))
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let s = min(max(size.height / 390.0, 0.78), 1.32)
            let leadPad = max(proxy.safeAreaInsets.leading + 6.0, 12.0 * s)
            let trailPad = max(proxy.safeAreaInsets.trailing + 6.0, 12.0 * s)
            let bottomSafe = max(proxy.safeAreaInsets.bottom, 0.0)

            let mapW = CGFloat(engine.mapDef.width)
            let mapH = CGFloat(engine.mapDef.height)
            let fitZoom = min(size.width / max(1.0, mapW), size.height / max(1.0, mapH))
            let normalZoom = min(1.08, max(size.height / 425.0, 0.88))
            let zoomedOutZoom = max(fitZoom * 0.96, 0.58)
            let worldScale = engine.cameraZoomedOut ? min(normalZoom * 0.82, zoomedOutZoom) : normalZoom

            let halfVisW = (size.width / worldScale) * 0.5
            let halfVisH = (size.height / worldScale) * 0.5
            let camX = mapW <= halfVisW * 2.0 ? mapW * 0.5 : min(max(engine.cameraX, halfVisW), mapW - halfVisW)
            let camY = mapH <= halfVisH * 2.0 ? mapH * 0.5 : min(max(engine.cameraY, halfVisH), mapH - halfVisH)
            let shakeAmp: CGFloat = (inventory.effectsEnabled && engine.screenShakeTimer > 0.0)
                ? engine.screenShakePower * CGFloat(min(1.0, engine.screenShakeTimer / 0.25))
                : 0.0
            let shakeOx = shakeAmp > 0.01 ? CGFloat(Foundation.sin(engine.elapsedTime * 78.0)) * shakeAmp : 0.0
            let shakeOy = shakeAmp > 0.01 ? CGFloat(Foundation.cos(engine.elapsedTime * 64.0)) * shakeAmp * 0.72 : 0.0
            let viewMinX = camX - halfVisW + shakeOx
            let viewMinY = camY - halfVisH + shakeOy

            ZStack {
                BattleWorldCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    viewMinY: viewMinY,
                    worldScale: worldScale,
                    showEffects: inventory.effectsEnabled
                )

                // Hiệu ứng Bom mù (item 244): che tầm nhìn chiến trường trong 5 lượt nhưng vẫn giữ HUD điều khiển rõ
                if let pFighter = engine.fighters.first(where: { $0.isPlayer }), pFighter.blindTurns > 0 {
                    ZStack {
                        Color.black.opacity(0.76)
                        if let smokeFrames = Optional(Army3AssetStore.shared.battleEffectFrames(named: "eff_blacksmoke.png", count: 4)),
                           !smokeFrames.isEmpty {
                            let fIdx = Int(engine.elapsedTime * 6.0) % smokeFrames.count
                            HStack(spacing: 12.0 * s) {
                                ForEach(0..<4, id: \.self) { k in
                                    Image(uiImage: smokeFrames[(fIdx + k) % smokeFrames.count])
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 110.0 * s, height: 110.0 * s)
                                        .opacity(0.45)
                                }
                            }
                        }
                        VStack {
                            Text("BỊ MÙ · CÒN \(pFighter.blindTurns) LƯỢT")
                                .font(.system(size: 11.0 * s, weight: .heavy, design: .rounded))
                                .foregroundColor(Color(red: 1.0, green: 0.86, blue: 0.36))
                                .padding(.horizontal, 12.0 * s)
                                .padding(.vertical, 4.0 * s)
                                .background(Capsule().fill(Color.black.opacity(0.78)))
                                .overlay(Capsule().stroke(Color.gray.opacity(0.7), lineWidth: 1.0))
                                .padding(.top, 54.0 * s)
                            Spacer()
                        }
                    }
                    .allowsHitTesting(false)
                }

                // Lớp kéo xem map mượt mà (bình thường thả tay ~1.25s tự lia về; chế độ Soi Map đứng yên)
                Color.clear
                    .contentShape(Rectangle())
                    .gesture(
                        DragGesture(minimumDistance: 6.0)
                            .onChanged { value in
                                let dx = (value.translation.width - lastPanTranslation.width) / max(0.25, worldScale)
                                let dy = (value.translation.height - lastPanTranslation.height) / max(0.25, worldScale)
                                lastPanTranslation = value.translation
                                engine.panCameraBy(dx: -dx, dy: -dy)
                            }
                            .onEnded { _ in
                                lastPanTranslation = .zero
                                engine.endCameraPan()
                            }
                    )

                if engine.isFreeCameraMode {
                    VStack {
                        HStack {
                            Spacer()
                            Button(action: { engine.toggleFreeCameraMode() }) {
                                HStack(spacing: 5.0 * s) {
                                    Image(systemName: "camera.viewfinder")
                                        .font(.system(size: 11.5 * s, weight: .bold))
                                    Text("Thoát soi map")
                                        .font(.system(size: 9.8 * s, weight: .heavy, design: .rounded))
                                }
                                .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.56))
                                .padding(.horizontal, 11.0 * s)
                                .padding(.vertical, 6.0 * s)
                                .background(
                                    Capsule()
                                        .fill(Color(red: 0.04, green: 0.14, blue: 0.28).opacity(0.88))
                                )
                                .overlay(
                                    Capsule()
                                        .stroke(Color(red: 0.96, green: 0.78, blue: 0.26), lineWidth: 1.4)
                                )
                                .shadow(color: Color.black.opacity(0.55), radius: 4.0)
                            }
                            .buttonStyle(.plain)
                            .padding(.top, 10.0 * s)
                            .padding(.trailing, trailPad + 8.0 * s)
                        }
                        Spacer()
                    }
                } else {
                    battleTopHUD(scale: s, leadPad: leadPad, trailPad: trailPad)

                    if engine.battleResult == nil {
                        battleControlsOverlay(
                            scale: s,
                            leadPad: leadPad,
                            trailPad: trailPad,
                            bottomSafe: bottomSafe,
                            totalWidth: size.width
                        )
                    }
                }

                if showLeftDrawer {
                    Color.black.opacity(0.28)
                        .ignoresSafeArea(.all)
                        .onTapGesture {
                            withAnimation(.easeOut(duration: 0.15)) { showLeftDrawer = false }
                        }
                        .transition(.opacity)
                        .zIndex(20)

                    battleLeftDrawerOverlay(scale: s, leadPad: leadPad, totalHeight: size.height)
                        .transition(.move(edge: .leading))
                        .zIndex(21)
                }

                if showFunctionMenu {
                    Color.black.opacity(0.01)
                        .ignoresSafeArea(.all)
                        .onTapGesture {
                            withAnimation(.easeOut(duration: 0.14)) { showFunctionMenu = false }
                        }
                        .zIndex(18)

                    battleRightFunctionMenu(scale: s, trailPad: trailPad)
                        .transition(.opacity)
                        .zIndex(19)
                }

                if showExitConfirm {
                    trainingMenuModal(scale: s)
                        .zIndex(30)
                }

                if let res = engine.battleResult {
                    battleResultModal(result: res, scale: s)
                }
            }
            .frame(width: size.width, height: size.height)
        }
        .ignoresSafeArea(.all)
        .onAppear { engine.start() }
        .onDisappear { engine.stop() }
    }

    // MARK: - Top HUD Chuẩn Demo (Góc trái list1 · Giữa bảng gió wind0 + đồng hồ 29 · Góc phải function/chat + danh sách lượt)

    @ViewBuilder
    private func battleTopHUD(scale s: CGFloat, leadPad: CGFloat, trailPad: CGFloat) -> some View {
        let store = Army3AssetStore.shared
        VStack(spacing: 0.0) {
            ZStack(alignment: .top) {
                // Giữa trên: Bảng thông số lực gió (wind0 + wind2 + chấm đỏ wind3 rung nhẹ) & đồng hồ đếm ngược lượt
                battleWindCompassHUD(scale: s)
                    .padding(.top, 0.0)

                // Hai góc trái & phải sát mép trên
                HStack(alignment: .top) {
                    // Góc trên-trái: Nút mở bảng Ba lô / Chức Năng trượt bên trái (chuẩn gốc Mobi Army 3)
                    VStack(alignment: .leading, spacing: 4.0 * s) {
                        Button(action: {
                            showFunctionMenu = false
                            withAnimation(.easeOut(duration: 0.16)) {
                                showLeftDrawer.toggle()
                            }
                        }) {
                            ZStack {
                                if let listImg = store.battleImage(named: "hud_list1.png") {
                                    Image(uiImage: listImg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 46.0 * s, height: 27.0 * s)
                                } else {
                                    RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                                        .fill(Color(red: 0.96, green: 0.72, blue: 0.14))
                                        .frame(width: 40.0 * s, height: 24.0 * s)
                                    Image(systemName: "line.3.horizontal")
                                        .font(.system(size: 12.0 * s, weight: .heavy))
                                        .foregroundColor(Color(red: 0.18, green: 0.10, blue: 0.02))
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.leading, max(2.0, leadPad * 0.25))
                        .padding(.top, 3.0 * s)

                        if engine.showTurnFlagBanner {
                            HStack(spacing: 3.5 * s) {
                                if let turnImg = store.battleImage(named: "hud_turn.png") {
                                    Image(uiImage: turnImg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(height: 13.0 * s)
                                }
                                Text("Đến lượt bạn")
                                    .font(.system(size: 8.8 * s, weight: .heavy))
                                    .foregroundColor(Color(red: 0.14, green: 0.08, blue: 0.0))
                            }
                            .padding(.horizontal, 7.0 * s)
                            .padding(.vertical, 2.5 * s)
                            .background(RoundedRectangle(cornerRadius: 4.0 * s).fill(Color(red: 1.0, green: 0.86, blue: 0.22)))
                            .overlay(RoundedRectangle(cornerRadius: 4.0 * s).stroke(Color(red: 0.45, green: 0.24, blue: 0.02), lineWidth: 1.0))
                            .padding(.leading, leadPad * 0.4)
                        }
                    }

                    Spacer()

                    // Góc trên-phải chuẩn gốc M[1309]: nút Tùy chọn gốc hud_function.png sát mép phải + Bảng lượt CTB gọn bên dưới
                    VStack(alignment: .trailing, spacing: 4.0 * s) {
                        Button(action: {
                            showLeftDrawer = false
                            withAnimation(.easeOut(duration: 0.14)) {
                                showFunctionMenu.toggle()
                            }
                        }) {
                            ZStack {
                                if let fnImg = store.battleImage(named: "hud_function.png") {
                                    Image(uiImage: fnImg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 46.0 * s, height: 27.0 * s)
                                } else {
                                    RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                                        .fill(Color(red: 0.96, green: 0.72, blue: 0.14))
                                        .frame(width: 40.0 * s, height: 24.0 * s)
                                    Image(systemName: "gearshape.fill")
                                        .font(.system(size: 12.0 * s, weight: .heavy))
                                        .foregroundColor(Color(red: 0.18, green: 0.10, blue: 0.02))
                                }
                            }
                        }
                        .buttonStyle(.plain)
                        .padding(.top, 3.0 * s)
                        .padding(.trailing, max(2.0, trailPad * 0.25))

                        // Bảng lượt CTB chuẩn gốc M[1310]: người đang tới lượt luôn cố định dòng đầu + mũi tên xanh turn.png
                        VStack(alignment: .trailing, spacing: 2.5 * s) {
                            let activeId = engine.activeFighter?.id
                            let sortedAlive = engine.fighters.filter { $0.isAlive }.sorted(by: { a, b in
                                if a.id == activeId && b.id != activeId { return true }
                                if b.id == activeId && a.id != activeId { return false }
                                if a.reloadClock != b.reloadClock { return a.reloadClock < b.reloadClock }
                                return a.id < b.id
                            })
                            ForEach(sortedAlive) { f in
                                let isCur = (activeId == f.id)
                                let nameColor: Color = f.team == 0
                                    ? Color(red: 0.30, green: 0.92, blue: 1.0)
                                    : Color(red: 1.0, green: 0.86, blue: 0.24)
                                HStack(spacing: 4.0 * s) {
                                    if isCur, let turnImg = store.battleImage(named: "hud_turn.png") {
                                        Image(uiImage: turnImg)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 9.0 * s, height: 12.0 * s)
                                    }
                                    Text("\(f.name):")
                                        .font(.system(size: 10.2 * s, weight: .heavy, design: .rounded))
                                        .foregroundColor(nameColor)
                                        .lineLimit(1)
                                        .fixedSize(horizontal: true, vertical: false)
                                        .shadow(color: Color.black.opacity(0.95), radius: 1.2, x: 0.8, y: 0.8)
                                    Text("\(f.reloadClock)")
                                        .font(.system(size: 10.2 * s, weight: .heavy, design: .monospaced))
                                        .foregroundColor(Color.white)
                                        .lineLimit(1)
                                        .fixedSize(horizontal: true, vertical: false)
                                        .shadow(color: Color.black.opacity(0.95), radius: 1.2, x: 0.8, y: 0.8)
                                        .frame(minWidth: 26.0 * s, alignment: .trailing)
                                }
                            }
                        }
                        .padding(.trailing, max(4.0, trailPad * 0.5))
                    }
                }
            }

            Spacer()
        }
    }

    @ViewBuilder
    private func battleWindCompassHUD(scale s: CGFloat) -> some View {
        let store = Army3AssetStore.shared
        let compassW = 108.0 * s
        let compassH = 49.0 * s
        // Dao động rung chấm đỏ chuẩn M[1315] (biên độ nhẹ 0..1.4pt khi có gió)
        let tremor = (engine.windPower > 0) ? CGFloat(Foundation.sin(engine.elapsedTime * 11.0)) * 1.1 * s : 0.0
        let dotScale = 1.15 * s
        let dotX = engine.windDotOffsetX * dotScale + tremor * 0.45
        let dotY = engine.windDotOffsetY * dotScale + tremor * 0.45

        VStack(spacing: 1.5 * s) {
            ZStack {
                if let frameImg = store.battleImage(named: "hud_wind0.png") {
                    Image(uiImage: frameImg)
                        .resizable()
                        .scaledToFit()
                        .frame(width: compassW, height: compassH)
                } else {
                    Capsule()
                        .fill(Color(red: 0.05, green: 0.22, blue: 0.40).opacity(0.92))
                        .frame(width: compassW, height: 34.0 * s)
                }

                // Ô trái: Cường độ gió màu vàng (windPower 0..100)
                Text("\(engine.windPower)")
                    .font(.system(size: 10.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(engine.windFreezeTurns > 0 ? Color.cyan : Color(red: 1.0, green: 0.90, blue: 0.16))
                    .shadow(color: Color.black.opacity(0.95), radius: 1.0)
                    .frame(width: 28.0 * s, alignment: .center)
                    .offset(x: -36.0 * s, y: -13.5 * s)

                // Mặt la bàn tròn cam giữa: vòng tâm wind2 + chấm đỏ wind3 chỉ hướng gió
                ZStack {
                    if let centerRing = store.battleImage(named: "hud_wind2.png") {
                        Image(uiImage: centerRing)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 19.0 * s, height: 19.0 * s)
                    }
                    if engine.windPower > 0, let dotImg = store.battleImage(named: "hud_wind3.png") {
                        Image(uiImage: dotImg)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 8.8 * s, height: 8.8 * s)
                            .offset(x: dotX, y: dotY)
                    }
                }
                .offset(y: -1.0 * s)

                // Ô phải: Góc hướng gió màu đỏ (windAngleDeg 0..359)
                Text("\(engine.windAngleDeg)")
                    .font(.system(size: 10.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.26, blue: 0.24))
                    .shadow(color: Color.black.opacity(0.95), radius: 1.0)
                    .frame(width: 28.0 * s, alignment: .center)
                    .offset(x: 36.0 * s, y: -13.5 * s)
            }
            .frame(width: compassW, height: compassH)

            // Đồng hồ đếm ngược lượt màu trắng ngay dưới la bàn (30..0)
            Text("\(engine.turnTimeLeft)")
                .font(.system(size: 11.4 * s, weight: .heavy, design: .rounded))
                .foregroundColor(engine.turnTimeLeft <= 5 ? Color(red: 1.0, green: 0.35, blue: 0.28) : Color.white)
                .shadow(color: Color.black.opacity(0.95), radius: 1.4, x: 0.8, y: 0.8)
        }
    }

    // MARK: - Cụm Nút Điều Khiển + Thanh Đáy Toàn Màn Hình Chuẩn Demo

    @ViewBuilder
    private func battleControlsOverlay(
        scale s: CGFloat,
        leadPad: CGFloat,
        trailPad: CGFloat,
        bottomSafe: CGFloat,
        totalWidth: CGFloat
    ) -> some View {
        let curPlayer = engine.fighters.first(where: { $0.isPlayer })
        let canAct = engine.isPlayerTurnInteractive
        let aimDeg = Int((curPlayer?.aimAngleDeg ?? 45.0).rounded())
        let moveRatio = max(0.0, min(1.0, (curPlayer?.moveLeftPx ?? 0.0) / max(1.0, curPlayer?.maxMovePx ?? 60.0)))
        let powPct = Int((curPlayer?.powMeter ?? 0.0).rounded())
        let powReady = (curPlayer?.powMeter ?? 0.0) >= 100.0 && !engine.powLockedThisTurn
        let powArmed = curPlayer?.powArmed ?? false
        let usesForce2 = curPlayer?.ballistics.usesForce2 ?? false
        let canMidFlightF2 = !engine.projectiles.isEmpty && engine.projectiles.contains(where: { ($0.isChickenPrimary || $0.isAxePrimary) && !$0.spawnedSecondary })

        VStack(spacing: 0.0) {
            Spacer()

            ZStack(alignment: .bottom) {
                // Dải đáy 1 hàng sát mép dưới chuẩn ảnh gốc (Trái: di chuyển vàng · Giữa: góc bắn · Phải: lực bắn 0/30)
                authenticBottomBar(
                    scale: s,
                    totalWidth: totalWidth,
                    bottomSafe: bottomSafe,
                    moveRatio: moveRatio,
                    aimDeg: aimDeg,
                    lastShotPower: curPlayer?.lastShotPower ?? 0.0,
                    chargePower: engine.chargePower
                )

                // Hàng ô Balo chọn nhanh gọn sát thanh đáy (không nhô cao vào vùng giữa màn hình)
                if !engine.itemSlots.isEmpty {
                    battleQuickBaloStrip(scale: s, canAct: canAct)
                        .padding(.bottom, max(21.0 * s, bottomSafe * 0.35 + 20.0 * s))
                }

                // Hai cụm Trái (D-Pad 4 nút có số góc ở giữa) & Phải (Skip + POW gốc + Nút Bắn tròn vàng)
                HStack(alignment: .bottom) {
                    authenticChevronDPad(scale: s, enabled: canAct, aimDeg: aimDeg)
                        .padding(.leading, leadPad + 12.0 * s)
                        .padding(.bottom, max(24.0 * s, bottomSafe * 0.45 + 20.0 * s))

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4.0 * s) {
                        if engine.canTriggerGauntletSnap {
                            Button(action: { engine.triggerGauntletSnap() }) {
                                HStack(spacing: 4.0 * s) {
                                    Image(systemName: "sparkles")
                                        .font(.system(size: 10.0 * s, weight: .heavy))
                                    Text("BÚNG TAY")
                                        .font(.system(size: 8.8 * s, weight: .heavy, design: .rounded))
                                }
                                .foregroundColor(Color(red: 0.16, green: 0.05, blue: 0.0))
                                .padding(.horizontal, 9.0 * s)
                                .padding(.vertical, 4.0 * s)
                                .background(
                                    Capsule()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color(red: 1.0, green: 0.92, blue: 0.34), Color(red: 1.0, green: 0.62, blue: 0.14)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                )
                                .overlay(Capsule().stroke(Color.white.opacity(0.90), lineWidth: 1.2))
                                .shadow(color: Color.yellow.opacity(0.65), radius: 5.0)
                            }
                            .buttonStyle(.plain)
                        }

                        if usesForce2 {
                            HStack(spacing: 4.0 * s) {
                                Button(action: { engine.force2TickValue = max(0, engine.force2TickValue - 1); engine.recomputeAimPreview() }) {
                                    Text("-")
                                        .font(.system(size: 9.0 * s, weight: .heavy))
                                        .foregroundColor(Color.white)
                                        .frame(width: 18.0 * s, height: 18.0 * s)
                                        .background(Circle().fill(Color.black.opacity(0.65)))
                                }
                                .buttonStyle(.plain)
                                Text("L2:\(engine.force2TickValue)/30")
                                    .font(.system(size: 8.2 * s, weight: .heavy, design: .monospaced))
                                    .foregroundColor(engine.isAwaitingForce2 || engine.isChargingForce2 ? Color.cyan : Color.yellow)
                                Button(action: { engine.force2TickValue = min(30, engine.force2TickValue + 1); engine.recomputeAimPreview() }) {
                                    Text("+")
                                        .font(.system(size: 9.0 * s, weight: .heavy))
                                        .foregroundColor(Color.white)
                                        .frame(width: 18.0 * s, height: 18.0 * s)
                                        .background(Circle().fill(Color.black.opacity(0.65)))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 6.0 * s)
                            .padding(.vertical, 2.5 * s)
                            .background(Capsule().fill(Color.black.opacity(0.62)))
                            .overlay(
                                Capsule().stroke((engine.isAwaitingForce2 || engine.isChargingForce2) ? Color.cyan.opacity(0.85) : Color.yellow.opacity(0.45), lineWidth: 1.0)
                            )
                        }

                        rightCombatCluster(
                            scale: s,
                            canAct: canAct,
                            powPct: powPct,
                            powReady: powReady,
                            powArmed: powArmed,
                            canMidFlightF2: canMidFlightF2
                        )
                    }
                    .padding(.trailing, trailPad + 12.0 * s)
                    .padding(.bottom, max(24.0 * s, bottomSafe * 0.45 + 20.0 * s))
                }
            }
        }
    }

    private func applyDpadDirection(_ dir: Int) {
        guard activeDpadDir != dir else { return }
        activeDpadDir = dir
        switch dir {
        case 1:
            engine.moveInputDir = 0
            engine.stepAngle(delta: 1)
            engine.angleInputDir = 1
        case 2:
            engine.moveInputDir = 0
            engine.stepAngle(delta: -1)
            engine.angleInputDir = -1
        case 3:
            engine.angleInputDir = 0
            engine.moveInputDir = -1
        case 4:
            engine.angleInputDir = 0
            engine.moveInputDir = 1
        default:
            engine.moveInputDir = 0
            engine.angleInputDir = 0
        }
    }

    @ViewBuilder
    private func luxuryDpadKey(icon: String, isActive: Bool, w: CGFloat, h: CGFloat, s: CGFloat) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 8.5 * s, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: isActive
                            ? [Color(red: 0.14, green: 0.42, blue: 0.72), Color(red: 0.06, green: 0.22, blue: 0.44)]
                            : [Color(red: 0.05, green: 0.18, blue: 0.34).opacity(0.92), Color(red: 0.02, green: 0.10, blue: 0.22).opacity(0.95)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            RoundedRectangle(cornerRadius: 8.5 * s, style: .continuous)
                .stroke(
                    LinearGradient(
                        colors: isActive
                            ? [Color(red: 1.0, green: 0.94, blue: 0.56), Color(red: 1.0, green: 0.68, blue: 0.16)]
                            : [Color(red: 0.96, green: 0.80, blue: 0.34), Color(red: 0.64, green: 0.44, blue: 0.12)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: isActive ? 2.1 : 1.5
                )
            Image(systemName: icon)
                .font(.system(size: 13.0 * s, weight: .heavy))
                .foregroundColor(isActive ? Color(red: 1.0, green: 0.92, blue: 0.45) : Color(red: 1.0, green: 0.68, blue: 0.18))
                .shadow(color: isActive ? Color.orange.opacity(0.8) : Color.black.opacity(0.6), radius: isActive ? 3.5 : 1.5)
        }
        .frame(width: w, height: h)
        .scaleEffect(isActive ? 0.92 : 1.0)
        .shadow(color: Color.black.opacity(0.45), radius: 3.0, y: 1.5)
    }

    @ViewBuilder
    private func authenticChevronDPad(scale s: CGFloat, enabled: Bool, aimDeg: Int) -> some View {
        let store = Army3AssetStore.shared
        let padSize = 104.0 * s
        let half = padSize * 0.5
        let deadRadius = 11.0 * s
        let activeSpriteName: String = {
            switch activeDpadDir {
            case 1: return "hud_dpad_u.png"
            case 2: return "hud_dpad_d.png"
            case 3: return "hud_dpad_l.png"
            case 4: return "hud_dpad_r.png"
            default: return "hud_dpad.png"
            }
        }()

        ZStack {
            if let dpadImg = store.battleImage(named: activeSpriteName) ?? store.battleImage(named: "hud_dpad.png") {
                Image(uiImage: dpadImg)
                    .resizable()
                    .scaledToFit()
                    .frame(width: padSize, height: padSize)
            } else {
                Circle()
                    .fill(Color(red: 0.05, green: 0.17, blue: 0.34).opacity(0.85))
                    .frame(width: padSize, height: padSize)
            }

            // Số góc bắn chuẩn gốc M[1309] ngay chính tâm D-Pad
            Text("\(aimDeg)")
                .font(.system(size: 11.2 * s, weight: .heavy, design: .rounded))
                .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.30))
                .shadow(color: Color.black.opacity(0.95), radius: 1.5, x: 0.8, y: 0.8)
                .allowsHitTesting(false)
        }
        .frame(width: padSize, height: padSize)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { value in
                    guard enabled else {
                        applyDpadDirection(0)
                        return
                    }
                    let dx = value.location.x - half
                    let dy = value.location.y - half
                    let dist = CGFloat(Foundation.hypot(Double(dx), Double(dy)))
                    if dist < deadRadius {
                        applyDpadDirection(0)
                    } else if abs(dx) >= abs(dy) {
                        applyDpadDirection(dx < 0.0 ? 3 : 4)
                    } else {
                        applyDpadDirection(dy < 0.0 ? 1 : 2)
                    }
                }
                .onEnded { _ in
                    applyDpadDirection(0)
                }
        )
        .onChange(of: enabled) { isNowEnabled in
            if !isNowEnabled {
                applyDpadDirection(0)
            }
        }
        .opacity(enabled ? 1.0 : 0.45)
        .allowsHitTesting(enabled)
    }

    @ViewBuilder
    private func diamondAngleButton(isUp: Bool, scale s: CGFloat, enabled: Bool) -> some View {
        let store = Army3AssetStore.shared
        let btnSize = 36.0 * s

        BattleHoldButton(
            isEnabled: enabled,
            onPress: {
                engine.stepAngle(delta: isUp ? 1 : -1)
                engine.angleInputDir = isUp ? 1 : -1
            },
            onRelease: {
                if (isUp && engine.angleInputDir == 1) || (!isUp && engine.angleInputDir == -1) {
                    engine.angleInputDir = 0
                }
            }
        ) { isDown in
            ZStack {
                if let bgImg = store.battleImage(named: isDown ? "hud_angle1.png" : "hud_angle0.png") {
                    Image(uiImage: bgImg)
                        .resizable()
                        .scaledToFit()
                        .frame(width: btnSize, height: btnSize)
                        .rotationEffect(.degrees(isUp ? 0.0 : 180.0))
                } else {
                    Image(systemName: isUp ? "arrowtriangle.up.fill" : "arrowtriangle.down.fill")
                        .font(.system(size: 13.0 * s, weight: .bold))
                        .foregroundColor(isDown ? Color.cyan : Color.orange)
                }
            }
            .frame(width: btnSize, height: btnSize)
            .scaleEffect(isDown ? 0.92 : 1.0)
            .opacity(enabled ? (isDown ? 1.0 : 0.84) : 0.35)
        }
        .disabled(!enabled)
    }

    @ViewBuilder
    private func rightCombatCluster(
        scale s: CGFloat,
        canAct: Bool,
        powPct: Int,
        powReady: Bool,
        powArmed: Bool,
        canMidFlightF2: Bool
    ) -> some View {
        let store = Army3AssetStore.shared
        let powFrac = max(0.0, min(1.0, CGFloat(powPct) / 100.0))
        let powUsable = canAct && powReady && !powArmed && !engine.usedItemThisTurn && !engine.isAnyChargeInProgress
        let blinkOn = Int(engine.elapsedTime * 8.0) % 2 == 0

        ZStack(alignment: .bottomTrailing) {
            // Nút Bỏ lượt gốc (hud_skip.png)
            Button(action: { engine.skipCurrentTurn() }) {
                ZStack {
                    if let skipImg = store.battleImage(named: "hud_skip.png") {
                        Image(uiImage: skipImg)
                            .resizable()
                            .scaledToFit()
                    } else {
                        Circle()
                            .fill(Color(red: 0.08, green: 0.14, blue: 0.24))
                            .overlay(
                                Image(systemName: "chevron.right.2")
                                    .font(.system(size: 11.5 * s, weight: .heavy))
                                    .foregroundColor(Color(red: 1.0, green: 0.72, blue: 0.20))
                            )
                    }
                }
                .frame(width: 32.0 * s, height: 32.0 * s)
                .shadow(color: Color.black.opacity(0.45), radius: 2.5)
                .opacity((canAct && !engine.isAnyChargeInProgress) ? 0.98 : 0.42)
            }
            .buttonStyle(.plain)
            .disabled(!canAct || engine.isAnyChargeInProgress)
            .offset(x: -50.0 * s, y: -70.0 * s)

            // Nút POW gốc (hud_skill.png -> dâng hud_skill2.png theo % nộ, nhấp nháy đỏ khi đầy 100% chuẩn M[1309])
            let skillSz = 38.0 * s
            BattleHoldButton(
                isEnabled: powUsable,
                onPress: { engine.togglePow() },
                onRelease: {}
            ) { isDown in
                ZStack {
                    if powArmed {
                        Circle()
                            .fill(
                                RadialGradient(
                                    colors: [Color(red: 1.0, green: 0.32, blue: 0.08).opacity(0.62), Color.clear],
                                    center: .center,
                                    startRadius: 2.0 * s,
                                    endRadius: 24.0 * s
                                )
                            )
                            .frame(width: skillSz * 1.25, height: skillSz * 1.25)
                    }
                    if let baseSkill = store.battleImage(named: "hud_skill.png") {
                        Image(uiImage: baseSkill)
                            .resizable()
                            .scaledToFit()
                            .frame(width: skillSz, height: skillSz)
                    }
                    if let redSkill = store.battleImage(named: "hud_skill2.png") {
                        let showFullRed = powArmed || (powReady && blinkOn)
                        let fillFrac: CGFloat = showFullRed ? 1.0 : (powReady ? 0.72 : powFrac)
                        if fillFrac > 0.01 {
                            Image(uiImage: redSkill)
                                .resizable()
                                .scaledToFit()
                                .frame(width: skillSz, height: skillSz)
                                .mask(
                                    VStack(spacing: 0.0) {
                                        Spacer(minLength: 0.0)
                                        Rectangle().frame(height: skillSz * fillFrac)
                                    }
                                    .frame(width: skillSz, height: skillSz)
                                )
                        }
                    }
                    if powArmed {
                        Circle()
                            .stroke(Color(red: 1.0, green: 0.90, blue: 0.30), lineWidth: 2.0 * s)
                            .frame(width: skillSz + 2.0 * s, height: skillSz + 2.0 * s)
                    }
                }
                .frame(width: 46.0 * s, height: 46.0 * s)
                .contentShape(Circle())
                .scaleEffect(isDown ? 0.90 : (powArmed ? 1.06 : 1.0))
                .opacity(canAct ? ((powReady && !engine.usedItemThisTurn) ? 1.0 : 0.72) : 0.45)
            }
            .disabled(!powUsable)
            .offset(x: -70.0 * s, y: -26.0 * s)

            // Nút Bắn gốc (hud_shotB.png — vòng sáng vàng Lực 1 / cyan Lực 2)
            let shotSz = 64.0 * s
            BattleHoldButton(
                isEnabled: (canAct || canMidFlightF2),
                onPress: {
                    if canMidFlightF2 {
                        engine.triggerMidFlightForce2()
                    } else {
                        engine.beginChargeShot()
                    }
                },
                onRelease: {
                    engine.releaseChargeShot()
                }
            ) { isDown in
                ZStack {
                    if let shotImg = store.battleImage(named: "hud_shotB.png") ?? store.battleImage(named: "hud_shot_round.png") {
                        Image(uiImage: shotImg)
                            .resizable()
                            .scaledToFit()
                            .frame(width: shotSz, height: shotSz)
                    } else {
                        Circle()
                            .fill(Color(red: 0.96, green: 0.68, blue: 0.14))
                            .frame(width: shotSz, height: shotSz)
                    }

                    if canMidFlightF2 || engine.isAwaitingForce2 || engine.isChargingForce2 {
                        Circle()
                            .fill(Color.black.opacity(0.45))
                            .frame(width: shotSz * 0.72, height: shotSz * 0.72)
                        Text("LỰC 2")
                            .font(.system(size: 9.8 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(engine.isChargingForce2 ? Color.cyan : Color.white)
                            .shadow(color: .black, radius: 1.5)
                    }

                    if isDown && (engine.isChargingShot || engine.isChargingForce2) {
                        Circle()
                            .stroke(engine.isChargingForce2 ? Color.cyan : Color(red: 1.0, green: 0.94, blue: 0.36), lineWidth: 2.6 * s)
                            .frame(width: shotSz + 2.0 * s, height: shotSz + 2.0 * s)
                    } else if engine.isAwaitingForce2 {
                        Circle()
                            .stroke(Color.cyan.opacity(0.90), lineWidth: 2.2 * s)
                            .frame(width: shotSz + 2.0 * s, height: shotSz + 2.0 * s)
                    }
                }
                .frame(width: shotSz + 4.0 * s, height: shotSz + 4.0 * s)
                .scaleEffect(isDown ? 0.93 : 1.0)
                .shadow(color: Color.black.opacity(0.45), radius: 4.0, y: 1.5)
                .opacity((canAct || canMidFlightF2) ? 1.0 : 0.48)
            }
            .disabled(!canAct && !canMidFlightF2)
        }
        .frame(width: 112.0 * s, height: 104.0 * s, alignment: .bottomTrailing)
    }
    @ViewBuilder
    private func authenticBottomBar(
        scale s: CGFloat,
        totalWidth: CGFloat,
        bottomSafe: CGFloat,
        moveRatio: CGFloat,
        aimDeg: Int,
        lastShotPower: CGFloat,
        chargePower: CGFloat
    ) -> some View {
        let barH = max(18.0 * s, 16.0)
        let trackH = 10.0 * s
        let centerBadgeW = 30.0 * s
        let forceTextW = 34.0 * s
        let horizPad = max(10.0, totalWidth * 0.03)
        let availableTrackTotal = max(120.0 * s, totalWidth - horizPad * 2.0 - centerBadgeW - forceTextW - 22.0 * s)
        let moveTrackW = availableTrackTotal * 0.48
        let powerTrackW = availableTrackTotal * 0.52

        VStack(spacing: 0.0) {
            Rectangle()
                .fill(Color(red: 0.24, green: 0.62, blue: 0.92).opacity(0.60))
                .frame(height: 1.0)

            HStack(spacing: 6.0 * s) {
                // Trái: Thanh thể lực di chuyển màu vàng chuẩn gốc (hud_lineBack + hud_lineColor0)
                ZStack(alignment: .leading) {
                    threeSliceBar(prefix: "hud_lineBack", width: moveTrackW, height: trackH)
                    let fillW = max(0.0, moveTrackW * max(0.0, min(1.0, moveRatio)))
                    if fillW > 1.0 {
                        threeSliceBar(prefix: "hud_lineColor0", width: moveTrackW, height: trackH - 1.5)
                            .frame(width: fillW, alignment: .leading)
                            .clipped()
                    }
                }
                .frame(width: moveTrackW, height: trackH)

                // Giữa: Khung góc ngắm chuẩn gốc (hud_angle_box.png)
                ZStack {
                    if let angBox = Army3AssetStore.shared.battleImage(named: "hud_angle_box.png") {
                        Image(uiImage: angBox)
                            .resizable()
                            .frame(width: centerBadgeW + 2.0 * s, height: trackH + 6.0 * s)
                    } else {
                        RoundedRectangle(cornerRadius: 4.0 * s, style: .continuous)
                            .fill(Color(red: 0.04, green: 0.07, blue: 0.14))
                            .frame(width: centerBadgeW, height: trackH + 4.0 * s)
                    }
                    Text("\(aimDeg)")
                        .font(.system(size: 10.4 * s, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(red: 1.0, green: 0.84, blue: 0.22))
                        .shadow(color: Color.black.opacity(0.95), radius: 1.0)
                }
                .frame(width: centerBadgeW + 2.0 * s, height: trackH + 6.0 * s)

                // Phải: Thanh lực bắn 0/30 chuẩn gốc (hỗ trợ 2 nhịp Lực 1 + Lực 2 cyan + vạch mốc Mod L2 & nhớ lực phát trước)
                let inForce2Stage = engine.isAwaitingForce2 || engine.isChargingForce2
                ZStack(alignment: .leading) {
                    threeSliceBar(prefix: "hud_lineBack", width: powerTrackW, height: trackH)
                    let pFillW = max(0.0, powerTrackW * max(0.0, min(1.0, chargePower)))
                    if pFillW > 1.0 {
                        threeSliceBar(prefix: "hud_lineColor1", width: powerTrackW, height: trackH - 1.5)
                            .frame(width: pFillW, alignment: .leading)
                            .clipped()
                            .opacity(inForce2Stage ? 0.35 : 1.0)
                    }
                    if inForce2Stage {
                        let f2FillW = max(0.0, powerTrackW * max(0.0, min(1.0, engine.chargeForce2Power)))
                        if f2FillW > 1.0 {
                            RoundedRectangle(cornerRadius: 2.0)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.25, green: 0.92, blue: 1.0), Color(red: 0.08, green: 0.58, blue: 0.95)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: f2FillW, height: trackH - 2.0)
                        }
                        if engine.lockedForce1Int > 0 {
                            let l1Frac = CGFloat(engine.lockedForce1Int) / 30.0
                            Rectangle()
                                .fill(Color(red: 1.0, green: 0.88, blue: 0.16))
                                .frame(width: 2.0, height: trackH + 3.0)
                                .offset(x: max(1.0, (powerTrackW - 2.0) * min(1.0, l1Frac)))
                                .allowsHitTesting(false)
                        }
                        if engine.force2TickValue > 0 {
                            let modL2Frac = CGFloat(engine.force2TickValue) / 30.0
                            Rectangle()
                                .fill(Color(red: 1.0, green: 0.36, blue: 0.18))
                                .frame(width: 2.0, height: trackH + 3.0)
                                .offset(x: max(1.0, (powerTrackW - 2.0) * min(1.0, modL2Frac)))
                                .allowsHitTesting(false)
                        }
                    }
                    if lastShotPower > 0.01 && !inForce2Stage {
                        Rectangle()
                            .fill(Color.white.opacity(0.92))
                            .frame(width: 1.6, height: trackH + 2.0)
                            .offset(x: max(1.0, (powerTrackW - 2.0) * min(1.0, lastShotPower)))
                            .allowsHitTesting(false)
                    }
                }
                .frame(width: powerTrackW, height: trackH)

                Text(inForce2Stage ? "L2:\(engine.currentForce2Int)" : "\(engine.currentForceInt)/30")
                    .font(.system(size: 9.2 * s, weight: .heavy, design: .monospaced))
                    .foregroundColor(inForce2Stage ? Color.cyan : Color.white)
                    .shadow(color: Color.black.opacity(0.9), radius: 1.0)
                    .frame(width: forceTextW, alignment: .leading)
            }
            .padding(.horizontal, horizPad)
            .frame(width: totalWidth, height: barH)
            .padding(.bottom, max(0.0, bottomSafe * 0.28))
            .background(
                ZStack {
                    if let barTile = Army3AssetStore.shared.battleImage(named: "hud_bar.png") {
                        Image(uiImage: barTile)
                            .resizable(resizingMode: .tile)
                    } else {
                        Color(red: 0.01, green: 0.14, blue: 0.30).opacity(0.96)
                    }
                }
            )
        }
    }

    /// Hàng ô chọn nhanh Balo đúng theo số ngăn Balo đang mặc (Balo 1 = 2 ô, Balo 2 = 3 ô...)
    @ViewBuilder
    private func battleQuickBaloStrip(scale s: CGFloat, canAct: Bool) -> some View {
        let slotCount = max(2, min(5, engine.maxBaloSlots))
        let boxSz = 26.0 * s

        HStack(spacing: 5.0 * s) {
            ForEach(0..<slotCount, id: \.self) { idx in
                if idx < engine.itemSlots.count,
                   (!engine.itemSlots[idx].used || (!engine.itemSlots[idx].isGun && engine.canGauntletReuseItem)) {
                    let slot = engine.itemSlots[idx]
                    let isReuse = slot.used
                    let powLockedItem = engine.activeFighter?.powArmed ?? false
                    let locked = !canAct || engine.isAnyChargeInProgress || (!slot.isGun && (engine.usedItemThisTurn || powLockedItem))
                    Button(action: {
                        engine.useBaloItem(slotId: slot.id)
                    }) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 3.5 * s)
                                .fill(isReuse ? Color(red: 0.36, green: 0.22, blue: 0.02).opacity(0.84) : Color(red: 0.03, green: 0.14, blue: 0.28).opacity(locked ? 0.42 : 0.74))
                            RoundedRectangle(cornerRadius: 3.5 * s)
                                .stroke(isReuse ? Color(red: 1.0, green: 0.88, blue: 0.24) : (locked ? Color.white.opacity(0.38) : Color.white.opacity(0.90)), lineWidth: isReuse ? 1.5 : 1.1)
                            AuthenticScaledItemIcon(iconId: slot.iconId, isGun: slot.isGun, scale: s * (slot.isGun ? 0.62 : 0.78))
                                .opacity(locked ? 0.42 : (isReuse ? 0.92 : 1.0))
                            if isReuse {
                                Text("↻")
                                    .font(.system(size: 8.5 * s, weight: .heavy))
                                    .foregroundColor(Color.yellow)
                                    .shadow(color: .black, radius: 1.0)
                                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                                    .padding(1.5 * s)
                            }
                        }
                        .frame(width: boxSz, height: boxSz)
                    }
                    .buttonStyle(.plain)
                    .disabled(locked)
                } else {
                    RoundedRectangle(cornerRadius: 3.5 * s)
                        .fill(Color(red: 0.03, green: 0.14, blue: 0.28).opacity(0.32))
                        .overlay(
                            RoundedRectangle(cornerRadius: 3.5 * s)
                                .stroke(Color.white.opacity(0.45), lineWidth: 1.0)
                        )
                        .frame(width: boxSz, height: boxSz)
                }
            }
        }
    }

    /// Bảng trượt bên trái gọn chuẩn gốc Mobi Army 3 (2 tab Ba lô / Chức Năng · Đúng số ô theo cấp Balo · Mỗi lượt dùng 1 item)
    @ViewBuilder
    private func battleLeftDrawerOverlay(scale s: CGFloat, leadPad: CGFloat, totalHeight: CGFloat) -> some View {
        let store = Army3AssetStore.shared
        let drawerW = min(184.0 * s, 206.0)
        let slotCap = max(2, min(5, engine.maxBaloSlots))
        let remainingItems = engine.itemSlots.filter { !$0.used }.count

        HStack(spacing: 0.0) {
            VStack(spacing: 0.0) {
                // Hàng 2 tab: Ba lô | Chức Năng (gọn chuẩn gốc)
                HStack(spacing: 8.0 * s) {
                    drawerTabButton(title: "Ba lô", isSelected: leftDrawerTab == 0, scale: s) {
                        leftDrawerTab = 0
                    }
                    drawerTabButton(title: "Chức\nNăng", isSelected: leftDrawerTab == 1, scale: s) {
                        leftDrawerTab = 1
                    }
                }
                .padding(.vertical, 6.0 * s)
                .padding(.horizontal, 8.0 * s)
                .frame(maxWidth: .infinity)
                .background(Color(red: 0.01, green: 0.25, blue: 0.48))

                // Dải tiêu đề xanh sáng
                Text(leftDrawerTab == 0
                     ? ((engine.activeFighter?.powArmed ?? false) ? "Đã bật POW lượt này" : (engine.usedItemThisTurn ? "Đã dùng item lượt này" : "Chọn vật phẩm (\(remainingItems)/\(slotCap))"))
                     : "Chức năng")
                    .font(.system(size: 9.0 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(engine.usedItemThisTurn && leftDrawerTab == 0 ? Color(red: 1.0, green: 0.92, blue: 0.42) : Color.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 4.5 * s)
                    .background(Color(red: 0.05, green: 0.62, blue: 0.90))

                // Thân danh sách nền xanh dương sáng
                ScrollView(.vertical, showsIndicators: false) {
                    VStack(spacing: 0.0) {
                        if leftDrawerTab == 0 {
                            ForEach(0..<slotCap, id: \.self) { idx in
                                if idx < engine.itemSlots.count,
                                   (!engine.itemSlots[idx].used || (!engine.itemSlots[idx].isGun && engine.canGauntletReuseItem)) {
                                    let slot = engine.itemSlots[idx]
                                    let powLockedItem = engine.activeFighter?.powArmed ?? false
                                    let locked = !engine.isPlayerTurnInteractive || engine.isAnyChargeInProgress || (!slot.isGun && (engine.usedItemThisTurn || powLockedItem))
                                    Button(action: {
                                        engine.useBaloItem(slotId: slot.id)
                                        withAnimation(.easeOut(duration: 0.14)) { showLeftDrawer = false }
                                    }) {
                                        HStack(spacing: 7.0 * s) {
                                            ZStack {
                                                AuthenticScaledItemIcon(iconId: slot.iconId, isGun: slot.isGun, scale: s * (slot.isGun ? 0.72 : 0.78))
                                            }
                                            .frame(width: 36.0 * s, height: 22.0 * s)
                                            .opacity(locked ? 0.45 : 1.0)

                                            VStack(alignment: .leading, spacing: 1.0 * s) {
                                                Text(slot.name)
                                                    .font(.system(size: 9.2 * s, weight: .heavy, design: .rounded))
                                                    .foregroundColor(locked ? Color.black.opacity(0.42) : Color(red: 0.06, green: 0.16, blue: 0.26))
                                                    .lineLimit(1)
                                                if slot.isGun {
                                                    Text("Đổi súng")
                                                        .font(.system(size: 7.2 * s, weight: .bold))
                                                        .foregroundColor(Color(red: 0.02, green: 0.36, blue: 0.62))
                                                } else if slot.used {
                                                    Text("Găng 4 đá · Tái dùng")
                                                        .font(.system(size: 7.2 * s, weight: .heavy))
                                                        .foregroundColor(Color(red: 0.68, green: 0.36, blue: 0.0))
                                                }
                                            }
                                            Spacer()
                                        }
                                        .padding(.horizontal, 8.0 * s)
                                        .padding(.vertical, 6.0 * s)
                                        .background(idx % 2 == 0 ? Color.white.opacity(0.42) : Color.white.opacity(0.24))
                                    }
                                    .buttonStyle(.plain)
                                    .disabled(locked)
                                } else {
                                    HStack(spacing: 10.0 * s) {
                                        RoundedRectangle(cornerRadius: 4.0 * s)
                                            .stroke(Color.white.opacity(0.50), style: StrokeStyle(lineWidth: 1.0, dash: [3.0, 2.0]))
                                            .frame(width: 28.0 * s, height: 24.0 * s)
                                            .padding(.horizontal, 10.0 * s)
                                        Text("Ô Balo trống (\(idx + 1)/\(slotCap))")
                                            .font(.system(size: 9.4 * s, weight: .semibold, design: .rounded))
                                            .foregroundColor(Color(red: 0.06, green: 0.24, blue: 0.38).opacity(0.62))
                                        Spacer()
                                    }
                                    .padding(.horizontal, 10.0 * s)
                                    .padding(.vertical, 8.0 * s)
                                    .background(idx % 2 == 0 ? Color.white.opacity(0.24) : Color.white.opacity(0.14))
                                }

                                Rectangle()
                                    .fill(Color(red: 0.08, green: 0.56, blue: 0.80).opacity(0.55))
                                    .frame(height: 1.0)
                            }
                        } else {
                            // Tab Chức Năng
                            VStack(spacing: 7.0 * s) {
                                drawerActionRow(title: "Bỏ lượt", icon: "forward.end.fill", scale: s) {
                                    engine.skipCurrentTurn()
                                    showLeftDrawer = false
                                }
                                drawerActionRow(title: engine.showAimGuide ? "Tia ngắm: Đang bật" : "Tia ngắm: Đang tắt", icon: "scope", scale: s) {
                                    engine.toggleAimGuide()
                                }
                                drawerActionRow(title: engine.cameraZoomedOut ? "Zoom: Gần lại" : "Zoom: Nhìn rộng", icon: "magnifyingglass", scale: s) {
                                    engine.toggleCameraZoom()
                                }
                                drawerActionRow(title: "Soi bản đồ tự do", icon: "camera.viewfinder", scale: s) {
                                    showLeftDrawer = false
                                    engine.toggleFreeCameraMode()
                                }
                                if engine.mode == .training {
                                    drawerActionRow(title: "Đổi gió ngay", icon: "wind", scale: s) {
                                        engine.rerollWindNow()
                                        showLeftDrawer = false
                                    }
                                    drawerActionRow(title: "Phục hồi cầu băng", icon: "arrow.counterclockwise", scale: s) {
                                        engine.resetTrainingBridge()
                                        showLeftDrawer = false
                                    }
                                    drawerActionRow(title: "Đầy Nộ khí POW", icon: "bolt.fill", scale: s) {
                                        engine.fillTrainingPow()
                                        showLeftDrawer = false
                                    }
                                    drawerActionRow(title: engine.trainingBotPassive ? "Bot: Đứng yên" : "Bot: Phản đòn", icon: "person.fill", scale: s) {
                                        engine.toggleTrainingBotMode()
                                    }
                                }
                                drawerActionRow(title: "Rời trận chiến về sảnh", icon: "rectangle.portrait.and.arrow.right", isDanger: true, scale: s) {
                                    showLeftDrawer = false
                                    showExitConfirm = true
                                }
                            }
                            .padding(10.0 * s)
                        }
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(Color(red: 0.44, green: 0.82, blue: 0.96))

                // Thanh Xu / Ngọc dưới đáy bảng (chuẩn IMG_0214)
                HStack(spacing: 12.0 * s) {
                    HStack(spacing: 4.0 * s) {
                        if let mImg = store.uiImage(named: "imgMoney.png") {
                            Image(uiImage: mImg).resizable().scaledToFit().frame(width: 14.0 * s, height: 14.0 * s)
                        }
                        Text(PlayerInventoryStore.formatCurrency(inventory.xu))
                            .font(.system(size: 9.8 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(red: 1.0, green: 0.88, blue: 0.24))
                    }
                    Spacer()
                    HStack(spacing: 4.0 * s) {
                        if let dImg = store.uiImage(named: "imgDiamond.png") {
                            Image(uiImage: dImg).resizable().scaledToFit().frame(width: 14.0 * s, height: 14.0 * s)
                        }
                        Text(PlayerInventoryStore.formatCurrency(inventory.ngoc))
                            .font(.system(size: 9.8 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(red: 0.72, green: 0.92, blue: 1.0))
                    }
                }
                .padding(.horizontal, 12.0 * s)
                .padding(.vertical, 6.0 * s)
                .background(Color(red: 0.01, green: 0.22, blue: 0.44))
            }
            .frame(width: drawerW, height: totalHeight)
            .padding(.leading, max(0.0, leadPad * 0.25))
            .overlay(
                Rectangle()
                    .fill(Color(red: 0.02, green: 0.36, blue: 0.62))
                    .frame(width: 2.0),
                alignment: .trailing
            )
            .shadow(color: Color.black.opacity(0.55), radius: 8.0, x: 3.0)
            Spacer(minLength: 0.0)
        }
    }

    @ViewBuilder
    private func drawerTabButton(title: String, isSelected: Bool, scale s: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 8.6 * s, weight: .heavy, design: .rounded))
                .multilineTextAlignment(.center)
                .foregroundColor(Color(red: 0.16, green: 0.09, blue: 0.02))
                .frame(maxWidth: .infinity)
                .frame(height: 25.0 * s)
                .background(
                    RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: isSelected
                                    ? [Color(red: 1.0, green: 0.56, blue: 0.18), Color(red: 0.88, green: 0.36, blue: 0.06)]
                                    : [Color(red: 1.0, green: 0.86, blue: 0.34), Color(red: 0.94, green: 0.68, blue: 0.14)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                        .stroke(Color(red: 0.28, green: 0.14, blue: 0.02), lineWidth: 1.3)
                )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func drawerActionRow(title: String, icon: String, isDanger: Bool = false, scale s: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 8.0 * s) {
                Image(systemName: icon)
                    .font(.system(size: 10.5 * s, weight: .bold))
                    .foregroundColor(isDanger ? Color(red: 1.0, green: 0.86, blue: 0.86) : Color(red: 0.16, green: 0.09, blue: 0.02))
                    .frame(width: 16.0 * s)
                Text(title)
                    .font(.system(size: 9.8 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(isDanger ? Color.white : Color(red: 0.16, green: 0.09, blue: 0.02))
                Spacer()
            }
            .padding(.horizontal, 10.0 * s)
            .padding(.vertical, 7.5 * s)
            .background(
                RoundedRectangle(cornerRadius: 6.5 * s, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isDanger
                                ? [Color(red: 0.86, green: 0.22, blue: 0.20), Color(red: 0.64, green: 0.10, blue: 0.10)]
                                : [Color(red: 1.0, green: 0.88, blue: 0.36), Color(red: 0.94, green: 0.66, blue: 0.12)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6.5 * s, style: .continuous)
                    .stroke(Color.black.opacity(0.42), lineWidth: 1.1)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func threeSliceBar(prefix: String, width: CGFloat, height: CGFloat) -> some View {
        let store = Army3AssetStore.shared
        let capW = min(height * 0.55, width * 0.25)
        if let leftImg = store.battleImage(named: "\(prefix)0.png"),
           let midImg = store.battleImage(named: "\(prefix)1.png"),
           let rightImg = store.battleImage(named: "\(prefix)2.png") {
            HStack(spacing: 0.0) {
                Image(uiImage: leftImg).resizable().frame(width: capW, height: height)
                Image(uiImage: midImg).resizable().frame(width: max(0.0, width - capW * 2.0), height: height)
                Image(uiImage: rightImg).resizable().frame(width: capW, height: height)
            }
            .frame(width: width, height: height)
        } else {
            Capsule()
                .fill(prefix.contains("Back") ? Color.black.opacity(0.62) : Color(red: 0.98, green: 0.86, blue: 0.16))
                .frame(width: width, height: height)
        }
    }

    // MARK: - Menu Luyện Tập & Thoát

    /// Menu Tùy chọn góc trên-phải chuẩn gốc M[1282]: bám sát mép phải, nhỏ gọn tuyệt đối không chắn giữa màn hình!
    @ViewBuilder
    private func battleRightFunctionMenu(scale s: CGFloat, trailPad: CGFloat) -> some View {
        VStack(alignment: .trailing, spacing: 0.0) {
            HStack {
                Spacer(minLength: 0.0)
                VStack(spacing: 0.0) {
                    Text("TÙY CHỌN")
                        .font(.system(size: 8.6 * s, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.34))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 4.5 * s)
                        .background(Color(red: 0.02, green: 0.24, blue: 0.46))

                    VStack(spacing: 2.0 * s) {
                        compactFunctionRow(title: "Camera soi map", icon: "camera.viewfinder", scale: s) {
                            showFunctionMenu = false
                            engine.toggleFreeCameraMode()
                        }
                        compactFunctionRow(title: engine.cameraZoomedOut ? "Zoom: Gần lại" : "Zoom: Toàn cảnh", icon: engine.cameraZoomedOut ? "plus.magnifyingglass" : "minus.magnifyingglass", scale: s) {
                            showFunctionMenu = false
                            withAnimation(.easeInOut(duration: 0.18)) { engine.toggleCameraZoom() }
                        }
                        compactFunctionRow(title: engine.showAimGuide ? "Căn góc: Bật" : "Căn góc: Tắt", icon: "scope", scale: s) {
                            engine.toggleAimGuide()
                        }
                        compactFunctionRow(title: "Bỏ lượt", icon: "forward.end.fill", scale: s) {
                            showFunctionMenu = false
                            engine.skipCurrentTurn()
                        }
                        if engine.mode == .training {
                            Rectangle().fill(Color.cyan.opacity(0.28)).frame(height: 1.0).padding(.vertical, 1.5 * s)
                            compactFunctionRow(title: "Đổi gió ngay", icon: "wind", scale: s) {
                                showFunctionMenu = false
                                engine.rerollWindNow()
                            }
                            compactFunctionRow(title: "Phục hồi cầu", icon: "arrow.counterclockwise", scale: s) {
                                showFunctionMenu = false
                                engine.resetTrainingBridge()
                            }
                            compactFunctionRow(title: "Đầy Nộ POW", icon: "bolt.fill", scale: s) {
                                showFunctionMenu = false
                                engine.fillTrainingPow()
                            }
                            compactFunctionRow(title: engine.trainingBotPassive ? "Bot: Đứng yên" : "Bot: Phản đòn", icon: "person.fill", scale: s) {
                                engine.toggleTrainingBotMode()
                            }
                        }
                        Rectangle().fill(Color.cyan.opacity(0.28)).frame(height: 1.0).padding(.vertical, 1.5 * s)
                        compactFunctionRow(title: "Rời trận chiến", icon: "rectangle.portrait.and.arrow.right", isDanger: true, scale: s) {
                            showFunctionMenu = false
                            showExitConfirm = true
                        }
                    }
                    .padding(5.0 * s)
                }
                .frame(width: 136.0 * s)
                .background(Color(red: 0.03, green: 0.16, blue: 0.30).opacity(0.95))
                .clipShape(RoundedRectangle(cornerRadius: 8.0 * s, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 8.0 * s, style: .continuous)
                        .stroke(Color(red: 0.32, green: 0.78, blue: 1.0).opacity(0.85), lineWidth: 1.3)
                )
                .shadow(color: Color.black.opacity(0.55), radius: 6.0, x: -2.0, y: 3.0)
                .padding(.top, 33.0 * s)
                .padding(.trailing, max(4.0, trailPad * 0.3))
            }
            Spacer(minLength: 0.0)
        }
    }

    @ViewBuilder
    private func compactFunctionRow(title: String, icon: String, isDanger: Bool = false, scale s: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6.0 * s) {
                Image(systemName: icon)
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(isDanger ? Color(red: 1.0, green: 0.42, blue: 0.42) : Color(red: 1.0, green: 0.86, blue: 0.28))
                    .frame(width: 13.0 * s)
                Text(title)
                    .font(.system(size: 8.8 * s, weight: .bold, design: .rounded))
                    .foregroundColor(isDanger ? Color(red: 1.0, green: 0.74, blue: 0.74) : Color.white)
                    .lineLimit(1)
                Spacer(minLength: 0.0)
            }
            .padding(.horizontal, 7.0 * s)
            .padding(.vertical, 4.5 * s)
            .background(
                RoundedRectangle(cornerRadius: 5.0 * s, style: .continuous)
                    .fill(isDanger ? Color(red: 0.46, green: 0.10, blue: 0.14).opacity(0.88) : Color(red: 0.06, green: 0.26, blue: 0.46).opacity(0.85))
            )
        }
        .buttonStyle(.plain)
    }

    /// Hộp xác nhận thoát 2 nút cực gọn chuẩn gốc M[1336] (bỏ hẳn bảng 6 nút che giữa màn hình!)
    @ViewBuilder
    private func trainingMenuModal(scale s: CGFloat) -> some View {
        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea(.all)
                .onTapGesture { showExitConfirm = false }

            VStack(spacing: 9.0 * s) {
                Text(engine.mode == .training ? "Rời khu luyện tập về sảnh?" : "Bạn sẽ bị xử thua, muốn rời trận?")
                    .font(.system(size: 10.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.white)
                    .multilineTextAlignment(.center)

                HStack(spacing: 10.0 * s) {
                    ClassicDrawerGoldButton(title: "Đồng ý", width: 84.0 * s, height: 26.0 * s, scale: s) {
                        engine.stop()
                        onExit()
                    }
                    ClassicDrawerGoldButton(title: "Hủy", width: 84.0 * s, height: 26.0 * s, scale: s) {
                        showExitConfirm = false
                    }
                }
            }
            .padding(.horizontal, 14.0 * s)
            .padding(.vertical, 12.0 * s)
            .frame(width: 224.0 * s)
            .background(RoundedRectangle(cornerRadius: 9.0 * s).fill(Color(red: 0.04, green: 0.18, blue: 0.32).opacity(0.96)))
            .overlay(RoundedRectangle(cornerRadius: 9.0 * s).stroke(Color.cyan.opacity(0.9), lineWidth: 1.4))
            .shadow(color: Color.black.opacity(0.6), radius: 8.0)
        }
    }
    @ViewBuilder
    private func battleResultModal(result: BattleResultSummary, scale s: CGFloat) -> some View {
        let store = Army3AssetStore.shared
        let titleText = result.victory ? "THẮNG" : "THUA"

        ZStack {
            Color.black.opacity(0.56).ignoresSafeArea(.all)

            VStack(spacing: 10.0 * s) {
                // Quầng tia sáng xoay liên tục sau chữ THẮNG / THUA (chuẩn ảnh gốc fl.png + w.png/l.png)
                ZStack {
                    TimelineView(.animation) { timeline in
                        let deg = (timeline.date.timeIntervalSinceReferenceDate * 18.0).truncatingRemainder(dividingBy: 360.0)
                        Canvas { ctx, sz in
                            let cx = sz.width * 0.5
                            let cy = sz.height * 0.5
                            let r = min(sz.width, sz.height) * 0.5
                            let rayCount = 14
                            for k in 0..<rayCount {
                                let a0 = (Double(k) * (360.0 / Double(rayCount)) + deg) * Double.pi / 180.0
                                let a1 = a0 + (12.0 * Double.pi / 180.0)
                                var p = Path()
                                p.move(to: CGPoint(x: cx, y: cy))
                                p.addLine(to: CGPoint(x: cx + CGFloat(Foundation.cos(a0)) * r, y: cy + CGFloat(Foundation.sin(a0)) * r))
                                p.addLine(to: CGPoint(x: cx + CGFloat(Foundation.cos(a1)) * r, y: cy + CGFloat(Foundation.sin(a1)) * r))
                                p.closeSubpath()
                                ctx.fill(
                                    p,
                                    with: .radialGradient(
                                        Gradient(colors: [
                                            Color.white.opacity(result.victory ? 0.42 : 0.22),
                                            Color.white.opacity(result.victory ? 0.16 : 0.06),
                                            Color.clear
                                        ]),
                                        center: CGPoint(x: cx, y: cy),
                                        startRadius: 2.0,
                                        endRadius: r
                                    )
                                )
                            }
                        }
                        .frame(width: 170.0 * s, height: 150.0 * s)
                    }

                    // Chữ THẮNG vàng rực viền nâu phát sáng / THUA bạc viền xám (chuẩn w.png / l.png)
                    ZStack {
                        let font = Font.system(size: 38.0 * s, weight: .black, design: .rounded)
                        let outlineCol = result.victory ? Color(red: 0.46, green: 0.18, blue: 0.0) : Color(red: 0.14, green: 0.16, blue: 0.20)
                        ForEach(0..<8, id: \.self) { dir in
                            let ang = Double(dir) * Double.pi / 4.0
                            Text(titleText)
                                .font(font)
                                .foregroundColor(outlineCol)
                                .offset(x: CGFloat(Foundation.cos(ang)) * 2.4 * s, y: CGFloat(Foundation.sin(ang)) * 2.4 * s)
                        }
                        Text(titleText)
                            .font(font)
                            .foregroundStyle(
                                LinearGradient(
                                    colors: result.victory
                                        ? [Color(red: 1.0, green: 0.96, blue: 0.56), Color(red: 1.0, green: 0.72, blue: 0.10), Color(red: 0.94, green: 0.44, blue: 0.04)]
                                        : [Color(red: 0.94, green: 0.96, blue: 0.98), Color(red: 0.68, green: 0.72, blue: 0.78), Color(red: 0.44, green: 0.48, blue: 0.54)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                            .shadow(color: result.victory ? Color(red: 1.0, green: 0.74, blue: 0.12).opacity(0.85) : Color.black.opacity(0.6), radius: 8.0 * s)
                    }
                }
                .frame(height: 82.0 * s)

                // Hộp xanh dương bo góc chuẩn IMG_0212 hiển thị 3 dòng EXP / Xu / Ngọc
                VStack(alignment: .leading, spacing: 9.0 * s) {
                    resultRewardLine(
                        icon: store.uiImage(named: "exp.png"),
                        fallback: "EXP",
                        value: "+\(PlayerInventoryStore.formatCurrency(result.rewardExp))",
                        scale: s
                    )
                    resultRewardLine(
                        icon: store.uiImage(named: "imgMoney.png"),
                        fallback: "XU",
                        value: "+\(PlayerInventoryStore.formatCurrency(result.rewardXu))",
                        scale: s
                    )
                    resultRewardLine(
                        icon: store.uiImage(named: "imgDiamond.png"),
                        fallback: "NGỌC",
                        value: "+\(PlayerInventoryStore.formatCurrency(result.rewardNgoc))",
                        scale: s
                    )
                    if result.leveledUp {
                        Text("THĂNG CẤP: Lv.\(result.newLevel)!")
                            .font(.system(size: 9.8 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(red: 0.64, green: 1.0, blue: 0.66))
                            .shadow(color: .black, radius: 1.2)
                            .frame(maxWidth: .infinity, alignment: .center)
                    }
                }
                .padding(.horizontal, 22.0 * s)
                .padding(.vertical, 14.0 * s)
                .frame(width: 176.0 * s)
                .background(
                    RoundedRectangle(cornerRadius: 11.0 * s, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.09, green: 0.66, blue: 0.94), Color(red: 0.05, green: 0.56, blue: 0.86)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 11.0 * s, style: .continuous)
                        .stroke(Color(red: 0.02, green: 0.34, blue: 0.58), lineWidth: 2.0)
                )
                .shadow(color: Color.black.opacity(0.45), radius: 6.0, y: 3.0)

                // Nút OK vàng bóng chuẩn gốc (btn0)
                Button(action: {
                    engine.stop()
                    onExit()
                }) {
                    Text("OK")
                        .font(.system(size: 12.6 * s, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(red: 0.24, green: 0.12, blue: 0.02))
                        .frame(width: 124.0 * s, height: 32.0 * s)
                        .background(
                            RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 1.0, green: 0.86, blue: 0.34), Color(red: 0.96, green: 0.64, blue: 0.10)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous)
                                .stroke(Color(red: 0.56, green: 0.30, blue: 0.02), lineWidth: 1.8)
                        )
                        .shadow(color: Color.black.opacity(0.45), radius: 4.0, y: 2.0)
                }
                .buttonStyle(.plain)
                .padding(.top, 2.0 * s)
            }
        }
    }

    @ViewBuilder
    private func resultRewardLine(icon: UIImage?, fallback: String, value: String, scale s: CGFloat) -> some View {
        HStack(spacing: 12.0 * s) {
            if let img = icon {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 28.0 * s, height: 22.0 * s)
            } else {
                Text(fallback)
                    .font(.system(size: 9.0 * s, weight: .black))
                    .foregroundColor(Color.white)
                    .frame(width: 28.0 * s)
            }
            Text(value)
                .font(.system(size: 12.6 * s, weight: .heavy, design: .rounded))
                .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.24))
                .shadow(color: Color.black.opacity(0.92), radius: 1.2, x: 1.0, y: 1.0)
            Spacer(minLength: 0.0)
        }
    }
}

// MARK: - 3. Battle World Canvas (Cầu Băng 3 Vòm HD · Mặt Nạ Hole · Cung Quạt Góc Ngắm · Tia Vàng)

private struct BattleWorldCanvas: View {
    @ObservedObject var engine: ArmyBattleEngine
    let viewMinX: CGFloat
    let viewMinY: CGFloat
    let worldScale: CGFloat
    let showEffects: Bool

    var body: some View {
        let _ = engine.frameTick
        Canvas { context, size in
            let store = Army3AssetStore.shared
            let s = worldScale
            let t = engine.elapsedTime
            let nowMs = Int(t * 1000.0)
            let bgId = engine.mapDef.bgId
            let mapW = CGFloat(engine.mapDef.width)
            let mapH = CGFloat(engine.mapDef.height)
            let waterScreenY = (engine.waterY - viewMinY) * s

            // 1. Hậu cảnh núi tuyết & biển băng 5 lớp chuẩn gốc (b64..b60)
            if bgId == 6 {
                let x4Scale = 0.25 * s
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .linearGradient(
                        Gradient(colors: [
                            Color(red: 7.0 / 255.0, green: 86.0 / 255.0, blue: 165.0 / 255.0),
                            Color(red: 126.0 / 255.0, green: 168.0 / 255.0, blue: 210.0 / 255.0),
                            Color(red: 192.0 / 255.0, green: 205.0 / 255.0, blue: 231.0 / 255.0)
                        ]),
                        startPoint: CGPoint(x: 0.0, y: 0.0),
                        endPoint: CGPoint(x: 0.0, y: max(size.height * 0.72, waterScreenY))
                    )
                )

                // Giữ đúng tỉ lệ gốc 1:1 (không phóng to scaleMul > 1.0) để nền núi tuyết & băng sắc nét, không bị hạt
                let crispBgScale = min(0.25 * s, 0.26)
                func tileIceLayer(_ imgName: String, bottomY: CGFloat, parallax: CGFloat, driftX: CGFloat = 0.0) {
                    guard let img = store.battleImage(named: imgName) else { return }
                    let drawW = floor(img.size.width * crispBgScale)
                    let drawH = floor(img.size.height * crispBgScale)
                    guard drawW > 2.0 && drawH > 2.0 else { return }
                    let stepW = max(1.0, drawW - 1.0)
                    let rawOff = (viewMinX * s * parallax + driftX).truncatingRemainder(dividingBy: stepW)
                    let off = rawOff < 0.0 ? rawOff + stepW : rawOff
                    var x = floor(-off)
                    if x > 0.0 { x -= stepW }
                    let topY = floor(bottomY - drawH)
                    let resolved = context.resolve(Image(uiImage: img))
                    while x < size.width + stepW {
                        context.draw(resolved, in: CGRect(x: x, y: topY, width: drawW + 1.0, height: drawH))
                        x += stepW
                    }
                }

                tileIceLayer("bg_6_4.png", bottomY: waterScreenY - 38.0 * s, parallax: 0.06)
                tileIceLayer("bg_6_3.png", bottomY: waterScreenY - 18.0 * s, parallax: 0.14)
                tileIceLayer("bg_6_2.png", bottomY: waterScreenY - 8.0 * s, parallax: 0.24)
                tileIceLayer("bg_6_1.png", bottomY: waterScreenY + 2.0 * s, parallax: 0.36)

                if waterScreenY < size.height {
                    context.fill(
                        Path(CGRect(x: 0.0, y: floor(waterScreenY), width: size.width, height: max(0.0, size.height - floor(waterScreenY)))),
                        with: .color(Color(red: 4.0 / 255.0, green: 62.0 / 255.0, blue: 118.0 / 255.0))
                    )
                    let seaH = floor(124.0 * crispBgScale)
                    tileIceLayer("bg_6_0.png", bottomY: waterScreenY + seaH, parallax: 0.46, driftX: CGFloat(t * 4.0))
                }
            } else {
                context.fill(
                    Path(CGRect(origin: .zero, size: size)),
                    with: .linearGradient(
                        Gradient(colors: [Color(red: 0.10, green: 0.30, blue: 0.56), Color(red: 0.34, green: 0.62, blue: 0.88)]),
                        startPoint: CGPoint(x: 0.0, y: 0.0),
                        endPoint: CGPoint(x: 0.0, y: size.height)
                    )
                )
                if let sky = store.battleImage(named: "bg_\(bgId)_sky.jpg") {
                    context.draw(context.resolve(Image(uiImage: sky)), in: CGRect(origin: .zero, size: size))
                }
                if let mid = store.battleImage(named: "bg_\(bgId)_mid.png") {
                    let drawH = size.height * 0.88
                    let drawW = mid.size.width * (drawH / max(1.0, mid.size.height))
                    let off = (viewMinX * s * 0.22).truncatingRemainder(dividingBy: max(1.0, drawW))
                    var x = -off
                    if x > 0.0 { x -= drawW }
                    let resolved = context.resolve(Image(uiImage: mid))
                    while x < size.width + drawW {
                        context.draw(resolved, in: CGRect(x: x, y: size.height - drawH, width: drawW + 1.0, height: drawH))
                        x += drawW
                    }
                }
                if let near = store.battleImage(named: "bg_\(bgId)_near.png") {
                    let drawH = size.height * 0.72
                    let drawW = near.size.width * (drawH / max(1.0, near.size.height))
                    let off = (viewMinX * s * 0.42).truncatingRemainder(dividingBy: max(1.0, drawW))
                    var x = -off
                    if x > 0.0 { x -= drawW }
                    let resolved = context.resolve(Image(uiImage: near))
                    while x < size.width + drawW {
                        context.draw(resolved, in: CGRect(x: x, y: size.height - drawH + 8.0, width: drawW + 1.0, height: drawH))
                        x += drawW
                    }
                }
            }

            // 2. Địa hình Cầu Băng HD 2x phá đất bằng mặt nạ hole gốc
            if let terrImg = engine.terrain.renderedImage {
                let rect = CGRect(
                    x: -viewMinX * s,
                    y: -viewMinY * s,
                    width: mapW * s,
                    height: mapH * s
                )
                context.draw(context.resolve(Image(uiImage: terrImg)), in: rect)
            }

            // 3. Mặt nước động cho các map khác
            if bgId != 6 && waterScreenY < size.height {
                context.fill(
                    Path(CGRect(x: 0.0, y: waterScreenY, width: size.width, height: max(0.0, size.height - waterScreenY))),
                    with: .color(Color(red: 0.05, green: 0.34, blue: 0.62).opacity(0.66))
                )
                if let waveImg = store.battleImage(named: "hud_water_top.png") {
                    let ww = 48.0 * s
                    let wh = 12.0 * s
                    let drift = CGFloat((t * 18.0).truncatingRemainder(dividingBy: Double(ww)))
                    var wx = -drift
                    let resolved = context.resolve(Image(uiImage: waveImg))
                    while wx < size.width + ww {
                        context.draw(resolved, in: CGRect(x: wx, y: waterScreenY - 4.0 * s, width: ww + 0.5, height: wh))
                        wx += ww
                    }
                }
            }

            // 3b. Tuyết rơi gốc (eff_tuyet1..3)
            if bgId == 6 && showEffects {
                let snowImgs = [
                    store.battleImage(named: "eff_tuyet1.png"),
                    store.battleImage(named: "eff_tuyet2.png"),
                    store.battleImage(named: "eff_tuyet3.png")
                ].compactMap { $0 }
                let flakeCount = 34
                for idx in 0..<flakeCount {
                    let speedY = 22.0 + Double(idx % 5) * 7.5
                    let phaseY = Double((idx * 73) % 100) / 100.0
                    let pyNorm = armyWrapUnit((t * speedY / Double(max(120.0, size.height))) + phaseY)
                    let fy = CGFloat(pyNorm) * (size.height + 24.0) - 12.0
                    let baseX = CGFloat((idx * 139 + 29) % 1000) / 1000.0 * (size.width + 60.0)
                    let windDrift = CGFloat(t * (10.0 + Double(idx % 3) * 5.0)) + CGFloat(Foundation.sin(t * 1.4 + Double(idx))) * 10.0
                    let rawX = (baseX + windDrift - viewMinX * s * 0.20).truncatingRemainder(dividingBy: size.width + 60.0)
                    let fx = (rawX < 0.0 ? rawX + size.width + 60.0 : rawX) - 30.0
                    if !snowImgs.isEmpty {
                        let sImg = snowImgs[idx % snowImgs.count]
                        let sz = max(2.8, min(6.5, sImg.size.width * 0.24 * s))
                        context.drawLayer { layer in
                            layer.opacity = 0.62 + 0.30 * Double(idx % 3) / 2.0
                            layer.draw(layer.resolve(Image(uiImage: sImg)), in: CGRect(x: fx, y: fy, width: sz, height: sz))
                        }
                    } else {
                        let r: CGFloat = (idx % 3 == 0 ? 2.2 : 1.5) * s
                        context.fill(Path(ellipseIn: CGRect(x: fx, y: fy, width: r * 2.0, height: r * 2.0)), with: .color(Color.white.opacity(0.72)))
                    }
                }
            }

            // 4. Cung quạt góc ngắm HD + Mũi tên xanh HD đồng trục tại đúng tâm (x, y - 12) khớp 100% tia ngắm & đạn
            if engine.isPlayerTurnInteractive, let cur = engine.activeFighter, cur.isPlayer {
                let cx = (cur.x - viewMinX) * s
                let cy = (cur.y - 12.0 - viewMinY) * s
                let arcSz = 92.0 * s
                if let arcImg = store.battleImage(named: cur.ballistics.aimCircleSpriteName)
                    ?? store.battleImage(named: "hud_circle.png") {
                    context.drawLayer { layer in
                        layer.opacity = 0.88
                        layer.translateBy(x: cx, y: cy)
                        if !cur.facingRight {
                            layer.scaleBy(x: -1.0, y: 1.0)
                        }
                        layer.draw(layer.resolve(Image(uiImage: arcImg)), in: CGRect(x: -arcSz * 0.5, y: -arcSz * 0.5, width: arcSz, height: arcSz))
                    }
                }
                let arrowName = (engine.isChargingShot || cur.powArmed) ? "hud_arrow_glow.png" : "hud_arrow.png"
                if let arrowImg = store.battleImage(named: arrowName) ?? store.battleImage(named: "hud_arrow.png") {
                    let arrowW = arcSz * 0.56
                    let arrowH = arrowW * (arrowImg.size.height / max(1.0, arrowImg.size.width))
                    let worldAng = Double(cur.worldAimAngleInt)
                    context.drawLayer { layer in
                        layer.opacity = 0.96
                        layer.translateBy(x: cx, y: cy)
                        layer.rotate(by: Angle(degrees: -worldAng))
                        layer.draw(
                            layer.resolve(Image(uiImage: arrowImg)),
                            in: CGRect(x: 0.0, y: -arrowH * 0.5, width: arrowW, height: arrowH)
                        )
                    }
                }
            }

            // 4b. Đường tia ngắm cong mượt 3 lớp phát sáng + hạt sáng chạy dọc đường bay + tâm ngắm chữ thập
            if engine.showAimGuide && !engine.aimPaths.isEmpty {
                for aim in engine.aimPaths {
                    guard aim.points.count >= 2 else { continue }
                    let screenPts: [CGPoint] = aim.points.map { CGPoint(x: ($0.x - viewMinX) * s, y: ($0.y - viewMinY) * s) }
                    var smoothPath = Path()
                    smoothPath.move(to: screenPts[0])
                    if screenPts.count == 2 {
                        smoothPath.addLine(to: screenPts[1])
                    } else {
                        for idx in 1..<(screenPts.count - 1) {
                            let mid = CGPoint(
                                x: (screenPts[idx].x + screenPts[idx + 1].x) * 0.5,
                                y: (screenPts[idx].y + screenPts[idx + 1].y) * 0.5
                            )
                            smoothPath.addQuadCurve(to: mid, control: screenPts[idx])
                        }
                        smoothPath.addLine(to: screenPts[screenPts.count - 1])
                    }

                    let glowColor: Color = aim.isSecondary
                        ? Color(red: 1.0, green: 0.46, blue: 0.08).opacity(0.28)
                        : Color(red: 1.0, green: 0.80, blue: 0.12).opacity(0.32)
                    let midColor: Color = aim.isSecondary
                        ? Color(red: 1.0, green: 0.60, blue: 0.16).opacity(0.92)
                        : Color(red: 1.0, green: 0.92, blue: 0.22).opacity(0.95)
                    let coreColor: Color = aim.isSecondary
                        ? Color(red: 1.0, green: 0.92, blue: 0.68).opacity(0.85)
                        : Color(red: 1.0, green: 0.99, blue: 0.84).opacity(0.92)

                    let dashArr: [CGFloat] = aim.isSecondary ? [4.5 * s, 3.5 * s] : []
                    context.stroke(
                        smoothPath,
                        with: .color(glowColor),
                        style: StrokeStyle(lineWidth: max(3.6, 4.4 * s), lineCap: .round, lineJoin: .round, dash: dashArr)
                    )
                    context.stroke(
                        smoothPath,
                        with: .color(midColor),
                        style: StrokeStyle(lineWidth: max(1.5, 1.85 * s), lineCap: .round, lineJoin: .round, dash: dashArr)
                    )
                    context.stroke(
                        smoothPath,
                        with: .color(coreColor),
                        style: StrokeStyle(lineWidth: max(0.75, 0.85 * s), lineCap: .round, lineJoin: .round, dash: dashArr)
                    )

                    // Hạt sáng trượt nhẹ dọc đường bay tạo cảm giác hướng đạn sống động
                    if !aim.isSecondary && screenPts.count >= 6 {
                        let phase = Int((t * 14.0).truncatingRemainder(dividingBy: 5.0))
                        var idx = max(1, phase)
                        while idx < screenPts.count - 1 {
                            let pt = screenPts[idx]
                            let dotR = 1.65 * s
                            context.fill(
                                Path(ellipseIn: CGRect(x: pt.x - dotR, y: pt.y - dotR, width: dotR * 2.0, height: dotR * 2.0)),
                                with: .color(Color.white.opacity(0.82))
                            )
                            idx += 5
                        }
                    }

                    // Tâm điểm rơi dạng vòng tròn + 4 vạch chữ thập (xanh lá khi khóa mục tiêu, vàng khi chạm đất)
                    if let hp = aim.hitPoint {
                        let hx = (hp.x - viewMinX) * s
                        let hy = (hp.y - viewMinY) * s
                        let isLocked = (aim.hitFighterName != nil)
                        let markCol = isLocked ? Color(red: 0.28, green: 1.0, blue: 0.44) : Color(red: 1.0, green: 0.92, blue: 0.22)
                        let ringR = (isLocked ? 6.4 : 4.8) * s
                        context.fill(
                            Path(ellipseIn: CGRect(x: hx - ringR * 1.4, y: hy - ringR * 1.4, width: ringR * 2.8, height: ringR * 2.8)),
                            with: .color(markCol.opacity(0.22))
                        )
                        context.stroke(
                            Path(ellipseIn: CGRect(x: hx - ringR, y: hy - ringR, width: ringR * 2.0, height: ringR * 2.0)),
                            with: .color(markCol),
                            lineWidth: max(1.3, 1.5 * s)
                        )
                        var cross = Path()
                        let tick = ringR + 2.6 * s
                        let gap = ringR * 0.48
                        cross.move(to: CGPoint(x: hx - tick, y: hy)); cross.addLine(to: CGPoint(x: hx - gap, y: hy))
                        cross.move(to: CGPoint(x: hx + gap, y: hy)); cross.addLine(to: CGPoint(x: hx + tick, y: hy))
                        cross.move(to: CGPoint(x: hx, y: hy - tick)); cross.addLine(to: CGPoint(x: hx, y: hy - gap))
                        cross.move(to: CGPoint(x: hx, y: hy + gap)); cross.addLine(to: CGPoint(x: hx, y: hy + tick))
                        context.stroke(cross, with: .color(markCol), lineWidth: max(1.1, 1.3 * s))
                    }
                }
            }

            // 5. Nhân vật + Cụm Thanh HP gốc 3D (hud_lineHP0/1/2) + HP (XX%) + Quân hàm trái + Tên (chuẩn IMG_0213)
            let charScale = 0.25 * s
            for f in engine.fighters where f.isAlive {
                let shakeX: CGFloat = f.hitShakeTimer > 0.0
                    ? CGFloat(Foundation.sin(t * 72.0)) * 2.4 * s * CGFloat(min(1.0, f.hitShakeTimer / 0.22))
                    : 0.0
                let fx = (f.x - viewMinX) * s + shakeX
                let fy = (f.y - viewMinY) * s
                let isActive = (engine.activeFighter?.id == f.id)

                // Hào quang POW 20 frame sắc nét 2 lớp (normal + plusLighter): rực rỡ khi đầy nộ và BÙNG MẠNH HẦM HỐ khi đã bấm POW!
                if showEffects && (f.powMeter >= 100.0 || f.powArmed) {
                    let powAuraFrames = store.battleEffectFrames(named: "eff_pow_aura_20f.png", count: 20)
                    if !powAuraFrames.isEmpty {
                        let aIdx = Int(t * (f.powArmed ? 24.0 : 20.0)) % powAuraFrames.count
                        let auraSz = (f.powArmed ? 78.0 : 66.0) * s
                        let auraRect = CGRect(
                            x: fx - auraSz * 0.5,
                            y: fy - auraSz * 0.764,
                            width: auraSz,
                            height: auraSz
                        )
                        if f.powArmed {
                            let pulse = 0.72 + 0.28 * Foundation.sin(t * 16.0)
                            let footR = 22.0 * s * CGFloat(0.92 + 0.14 * pulse)
                            context.stroke(
                                Path(ellipseIn: CGRect(x: fx - footR, y: fy - footR * 0.34, width: footR * 2.0, height: footR * 0.68)),
                                with: .color(Color(red: 1.0, green: 0.78, blue: 0.18).opacity(0.85 * pulse)),
                                lineWidth: 2.2 * s
                            )
                        }
                        let resolvedAura = context.resolve(Image(uiImage: powAuraFrames[aIdx]))
                        context.drawLayer { baseA in
                            baseA.opacity = f.powArmed ? 0.92 : 0.72
                            baseA.draw(resolvedAura, in: auraRect)
                        }
                        context.drawLayer { glowA in
                            glowA.blendMode = .plusLighter
                            glowA.opacity = f.powArmed ? 0.96 : 0.76
                            glowA.draw(resolvedAura, in: auraRect)
                        }
                    } else if let fImg = store.battleImage(named: "hud_fire_do\(Int(t * 10.0) % 4).png") {
                        let fw = (f.powArmed ? 28.0 : 22.0) * s
                        let fh = (f.powArmed ? 38.0 : 30.0) * s
                        context.drawLayer { fl in
                            fl.blendMode = .plusLighter
                            fl.opacity = 0.94
                            fl.draw(fl.resolve(Image(uiImage: fImg)), in: CGRect(x: fx - fw * 0.5, y: fy - fh + 2.0 * s, width: fw, height: fh))
                        }
                    }
                }

                context.drawLayer { layer in
                    if f.invisibleTurns > 0 || f.ghostTurns > 0 {
                        layer.opacity = f.isPlayer ? 0.45 : 0.16
                    }
                    ArmyCharacterRenderer.draw(
                        in: &layer,
                        cf: f.displayCf,
                        loadout: f.loadout,
                        footX: fx,
                        footY: fy,
                        groundY: fy,
                        scale: charScale,
                        facingRight: f.facingRight,
                        showGroundShadow: true,
                        elapsedTime: t,
                        skinRow: f.skinRow,
                        skinCol: f.skinCol,
                        showEffects: showEffects
                    )
                }

                // Chớp đỏ gọn lên người bị dính đòn (tạo lực khi trừ máu)
                if f.hitFlashTimer > 0.0 {
                    let flAlpha = min(0.55, f.hitFlashTimer * 2.3)
                    context.fill(
                        Path(ellipseIn: CGRect(x: fx - 14.0 * s, y: fy - 33.0 * s, width: 28.0 * s, height: 32.0 * s)),
                        with: .radialGradient(
                            Gradient(colors: [Color(red: 1.0, green: 0.25, blue: 0.18).opacity(flAlpha), Color.clear]),
                            center: CGPoint(x: fx, y: fy - 17.0 * s),
                            startRadius: 1.0,
                            endRadius: 18.0 * s
                        )
                    )
                }

                // Tên nhân vật (vàng cho mình / xanh ngọc cho đối thủ, viền đen 4 hướng sắc nét)
                let nameY = fy - 42.0 * s
                let nameColor: Color = f.team == 0
                    ? Color(red: 1.0, green: 0.88, blue: 0.22)
                    : Color(red: 0.34, green: 0.94, blue: 1.0)
                drawCrispOutlinedText(in: &context, text: f.name, at: CGPoint(x: fx, y: nameY), size: 8.6 * s, color: nameColor, outlinePx: 0.95)

                // Thanh HP chuẩn gốc 107x40 (hud_lineHP0 khung xám bo tròn + vệt tụt máu + hud_lineHP1 đỏ bóng cắt clip theo %)
                let barW: CGFloat = 31.0 * s
                let barH: CGFloat = barW * (40.0 / 107.0)
                let barX = fx - barW * 0.5
                let barY = nameY - barH - 6.0 * s
                let barRect = CGRect(x: barX, y: barY, width: barW, height: barH)

                if let bgHp = store.battleImage(named: "hud_lineHP0.png") {
                    context.draw(context.resolve(Image(uiImage: bgHp)), in: barRect)
                } else {
                    context.fill(Path(roundedRect: barRect, cornerRadius: barH * 0.35), with: .color(Color.black.opacity(0.75)))
                }

                // Vệt tụt máu vàng trắng mượt khi vừa mất máu
                if f.displayHpRatio > f.hpRatio + 0.005 {
                    let drainW = max(0.0, barW * CGFloat(f.displayHpRatio))
                    context.drawLayer { layer in
                        layer.clip(to: Path(CGRect(x: barX, y: barY, width: drainW, height: barH)))
                        let innerRect = barRect.insetBy(dx: 1.5 * s, dy: 2.2 * s)
                        layer.fill(
                            Path(roundedRect: innerRect, cornerRadius: innerRect.height * 0.42),
                            with: .color(Color(red: 1.0, green: 0.94, blue: 0.62).opacity(0.88))
                        )
                    }
                }

                // Lõi máu đỏ bóng (hoặc tím khi trúng độc) clip ngang giữ nguyên bo tròn gốc
                let fillSprite = f.poisonTurns > 0 ? "hud_lineHP2.png" : "hud_lineHP1.png"
                let fillW = max(0.0, barW * CGFloat(f.hpRatio))
                if fillW > 0.5 {
                    if let fillImg = store.battleImage(named: fillSprite) {
                        context.drawLayer { layer in
                            layer.clip(to: Path(CGRect(x: barX, y: barY, width: fillW, height: barH)))
                            layer.draw(layer.resolve(Image(uiImage: fillImg)), in: barRect)
                        }
                    } else {
                        context.fill(Path(CGRect(x: barX, y: barY, width: fillW, height: barH)), with: .color(Color.red))
                    }
                }

                // Dòng trên thanh máu: HP (XX%) chữ trắng viền đen đậm giống IMG_0213
                let hpPct = Int((f.hpRatio * 100.0).rounded())
                let hpText = "\(f.hp) (\(hpPct)%)"
                drawCrispOutlinedText(in: &context, text: hpText, at: CGPoint(x: fx, y: barY - 6.2 * s), size: 8.2 * s, color: Color.white, outlinePx: 1.0)

                // Icon quân hàm nằm gọn bên trái thanh máu giống IMG_0213
                if let rankImg = store.rankIconImage(forIconId: f.rankIconId, nowMs: nowMs) {
                    let rSz = 11.5 * s
                    context.draw(
                        context.resolve(Image(uiImage: rankImg)),
                        in: CGRect(x: barX - rSz - 2.5 * s, y: barY + (barH - rSz) * 0.5, width: rSz, height: rSz)
                    )
                }

                // Mũi tên xanh nhẹ chỉ lượt đang hành động
                if isActive {
                    let bob = CGFloat(Foundation.sin(t * 7.2)) * 2.0 * s
                    let triY = barY - 14.5 * s + bob
                    var tri = Path()
                    tri.move(to: CGPoint(x: fx - 4.4 * s, y: triY - 5.2 * s))
                    tri.addLine(to: CGPoint(x: fx + 4.4 * s, y: triY - 5.2 * s))
                    tri.addLine(to: CGPoint(x: fx, y: triY))
                    tri.closeSubpath()
                    context.fill(tri, with: .color(Color(red: 0.30, green: 0.78, blue: 1.0)))
                    context.stroke(tri, with: .color(Color.black.opacity(0.90)), lineWidth: 1.0)
                }

                if f.frozenTurns > 0 {
                    let iceRect = CGRect(x: fx - 18.0 * s, y: fy - 38.0 * s, width: 36.0 * s, height: 38.0 * s)
                    if let iceImg = store.battleImage(named: "eff_dongbang.png") {
                        context.drawLayer { layer in
                            layer.opacity = 0.78
                            layer.draw(layer.resolve(Image(uiImage: iceImg)), in: iceRect)
                        }
                    } else {
                        context.fill(Path(roundedRect: iceRect, cornerRadius: 5.0 * s), with: .color(Color.cyan.opacity(0.32)))
                        context.stroke(Path(roundedRect: iceRect, cornerRadius: 5.0 * s), with: .color(Color.white.opacity(0.85)), lineWidth: 1.2)
                    }
                }
                if f.webbedTurns > 0 {
                    let webRect = CGRect(x: fx - 17.0 * s, y: fy - 32.0 * s, width: 34.0 * s, height: 32.0 * s)
                    if let webImg = store.battleImage(named: "hole_mangnhen.png") {
                        context.drawLayer { layer in
                            layer.opacity = 0.88
                            layer.draw(layer.resolve(Image(uiImage: webImg)), in: webRect)
                        }
                    } else {
                        context.stroke(Path(ellipseIn: webRect), with: .color(Color.white.opacity(0.75)), lineWidth: 1.2)
                    }
                }
            }

            // 5b. Vùng Vòi rồng (eff_locxoay 3f), Đám mây Khí độc (eff_khoidoc 5f) & Bom hẹn giờ đang gài trên sân
            if engine.vortexTurnsLeft > 0 {
                let vx = (engine.vortexCenterX - viewMinX) * s
                let vFrames = store.battleEffectFrames(named: "eff_locxoay.png", count: 3)
                if !vFrames.isEmpty {
                    let fIdx = Int(t * 10.0) % vFrames.count
                    let vW = 68.0 * s
                    let vH = size.height * 0.82
                    context.drawLayer { layer in
                        layer.opacity = 0.58
                        layer.draw(layer.resolve(Image(uiImage: vFrames[fIdx])), in: CGRect(x: vx - vW * 0.5, y: size.height - vH, width: vW, height: vH))
                    }
                } else {
                    let vW = 76.0 * s
                    let vRect = CGRect(x: vx - vW * 0.5, y: 0.0, width: vW, height: size.height)
                    context.fill(Path(vRect), with: .color(Color.cyan.opacity(0.14)))
                }
            }
            if !engine.poisonZones.isEmpty {
                let pFrames = store.battleEffectFrames(named: "eff_khoidoc.png", count: 5)
                let pIdx = pFrames.isEmpty ? 0 : (Int(t * 8.0) % pFrames.count)
                for pz in engine.poisonZones {
                    let px = (pz.x - viewMinX) * s
                    let py = (pz.y - viewMinY) * s
                    let pr = pz.radius * s
                    if !pFrames.isEmpty {
                        context.drawLayer { layer in
                            layer.opacity = 0.66
                            layer.draw(layer.resolve(Image(uiImage: pFrames[pIdx])), in: CGRect(x: px - pr, y: py - pr * 0.85, width: pr * 2.0, height: pr * 1.7))
                        }
                    } else {
                        context.fill(Path(ellipseIn: CGRect(x: px - pr, y: py - pr * 0.7, width: pr * 2.0, height: pr * 1.4)), with: .color(Color.green.opacity(0.28)))
                    }
                }
            }
            for tb in engine.timeBombs {
                let bx = (tb.x - viewMinX) * s
                let by = (tb.y - viewMinY) * s
                let bSz = 16.0 * s
                let bombFrames = store.battleEffectFrames(named: "bull_bomb.png", count: 2)
                if let bImg = bombFrames.isEmpty ? store.battleImage(named: "bull_bomb.png") : bombFrames[Int(t * 6.0) % bombFrames.count] {
                    context.draw(context.resolve(Image(uiImage: bImg)), in: CGRect(x: bx - bSz * 0.5, y: by - bSz * 0.8, width: bSz, height: bSz))
                }
                let cdTxt = Text("\(tb.turnsLeft)")
                    .font(.system(size: 9.0 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.yellow)
                context.draw(context.resolve(cdTxt), at: CGPoint(x: bx, y: by - bSz), anchor: .center)
            }

            // 6a. Vệt khói tĩnh lơ lửng ngoài không trung (giữ dày ~0.5s rồi tan dần thành bụi sau ~1.2-1.5s chuẩn gốc Smoke.$IjK)
            if showEffects && !engine.smokePuffs.isEmpty {
                for puff in engine.smokePuffs {
                    let frames = store.battleEffectFrames(named: puff.spriteName, count: puff.frameCount)
                    guard !frames.isEmpty else { continue }
                    let sx = (puff.x - viewMinX) * s
                    let sy = (puff.y - viewMinY) * s
                    let fIdx: Int
                    let alpha: Double
                    let scaleMul: CGFloat
                    if puff.age < puff.holdDuration {
                        // Giai đoạn 1 (~0.10s): khói tròn gọn ngay sau đuôi đạn
                        let holdFrac = min(1.0, max(0.0, puff.age / max(0.01, puff.holdDuration)))
                        fIdx = min(frames.count - 1, puff.startFrame + Int(holdFrac * 1.5))
                        alpha = 0.86
                        scaleMul = 0.84 + CGFloat(holdFrac) * 0.16
                    } else {
                        // Giai đoạn 2 (~0.28s): chạy hết các khung khói vỡ hạt & tan sạch hoàn toàn
                        let fadeFrac = min(1.0, max(0.0, (puff.age - puff.holdDuration) / max(0.01, puff.fadeDuration)))
                        let startDissolve = min(frames.count - 1, max(1, puff.startFrame + 1))
                        let remFrames = max(1, frames.count - startDissolve)
                        fIdx = min(frames.count - 1, startDissolve + Int(fadeFrac * Double(remFrames)))
                        alpha = max(0.0, 0.84 * (1.0 - fadeFrac))
                        scaleMul = 1.0 + CGFloat(fadeFrac) * 0.10
                    }
                    let sz = puff.sizePx * scaleMul * s
                    context.drawLayer { layer in
                        if puff.isAdditive { layer.blendMode = .plusLighter }
                        layer.opacity = alpha
                        layer.draw(
                            layer.resolve(Image(uiImage: frames[fIdx])),
                            in: CGRect(x: sx - sz * 0.5, y: sy - sz * 0.5, width: sz, height: sz)
                        )
                    }
                }
            }

            // 6b. Đạn đang bay + vệt năng lượng sắc nét cho đạn tự làm (AT/K98/MG) & POW uy lực
            for p in engine.projectiles {
                let isCustomAT = p.spriteName.hasPrefix("bull_at")
                let isK98Custom = (p.k98VfxTier > 0)
                let isMgCustom = (p.mgVfxTier > 0)
                let customTierColor: Color = {
                    let tier = isK98Custom ? p.k98VfxTier : (isMgCustom ? p.mgVfxTier : (p.spriteName == "bull_at1.png" ? 1 : (p.spriteName == "bull_at2.png" ? 2 : (p.spriteName == "bull_at3.png" ? 3 : 4))))
                    switch tier {
                    case 1: return Color(red: 1.0, green: 0.72, blue: 0.18)
                    case 2: return Color(red: 0.30, green: 0.88, blue: 1.0)
                    case 3: return Color(red: 0.30, green: 1.0, blue: 0.48)
                    default: return Color(red: 1.0, green: 0.26, blue: 0.34)
                    }
                }()

                if showEffects && p.trail.count >= 2 {
                    if p.isLaserBeam || p.laserInBeamPhase || p.isCaptainShield || p.isDarkOrangeChicken {
                        for (idx, pt) in p.trail.enumerated() {
                            let frac = Double(idx + 1) / Double(p.trail.count)
                            let tx = (pt.x - viewMinX) * s
                            let ty = (pt.y - viewMinY) * s
                            let r = max(1.3, CGFloat(frac) * (p.isLaserBeam || p.laserInBeamPhase ? 3.5 : 2.8) * s)
                            let trailCol: Color = (p.isLaserBeam || p.laserInBeamPhase)
                                ? Color.cyan.opacity(frac * 0.90)
                                : (p.isCaptainShield
                                    ? (idx % 3 == 0
                                        ? Color(red: 0.95, green: 0.22, blue: 0.26).opacity(frac * 0.76)
                                        : Color(red: 0.28, green: 0.72, blue: 1.0).opacity(frac * 0.82))
                                    : Color(red: 1.0, green: 0.52, blue: 0.14).opacity(frac * 0.72))
                            context.fill(
                                Path(ellipseIn: CGRect(x: tx - r, y: ty - r, width: r * 2.0, height: r * 2.0)),
                                with: .color(trailCol)
                            )
                        }
                    } else if isK98Custom || isMgCustom || (isCustomAT && p.isPow) || p.isPow {
                        // Vệt dải năng lượng 2 lớp (viền màu cấp súng + lõi trắng rực) kéo mượt sau đuôi đạn
                        let tailPts = Array(p.trail.suffix(p.isPow ? 12 : 7))
                        let ribbonCol = (isCustomAT || isK98Custom || isMgCustom) ? customTierColor : Color(red: 1.0, green: 0.62, blue: 0.16)
                        if tailPts.count >= 2 {
                            for k in 1..<tailPts.count {
                                let f0 = Double(k) / Double(tailPts.count)
                                let a = CGPoint(x: (tailPts[k - 1].x - viewMinX) * s, y: (tailPts[k - 1].y - viewMinY) * s)
                                let b = CGPoint(x: (tailPts[k].x - viewMinX) * s, y: (tailPts[k].y - viewMinY) * s)
                                var seg = Path()
                                seg.move(to: a)
                                seg.addLine(to: b)
                                let outerW = CGFloat(f0) * (p.isPow ? 7.2 : 3.8) * s
                                let coreW = CGFloat(f0) * (p.isPow ? 2.8 : 1.5) * s
                                context.stroke(seg, with: .color(ribbonCol.opacity(f0 * (p.isPow ? 0.82 : 0.55))), style: StrokeStyle(lineWidth: outerW, lineCap: .round))
                                context.stroke(seg, with: .color(Color.white.opacity(f0 * (p.isPow ? 0.92 : 0.65))), style: StrokeStyle(lineWidth: coreW, lineCap: .round))
                            }
                        }
                    }
                }

                let px = (p.x - viewMinX) * s
                let py = (p.y - viewMinY) * s
                let bulletImg = resolveBulletSprite(p, store: store)
                let rotRad: Double
                if p.spinsInFlight {
                    rotRad = p.isCaptainShield ? (p.age * 36.0) : (p.age * 20.0)
                } else {
                    let dvx = Double(p.laserInBeamPhase ? p.laserBeamStepX : p.vx)
                    let dvy = Double(p.laserInBeamPhase ? -p.laserBeamStepY : p.vy)
                    rotRad = Foundation.atan2(dvy, dvx)
                }

                if let bImg = bulletImg {
                    let rawW = max(1.0, bImg.size.width)
                    let rawH = max(1.0, bImg.size.height)
                    let isK98PowVfx = isK98Custom && p.isPow
                    let imgScale: CGFloat = p.isCaptainShield ? 0.30 : (isCustomAT ? (p.isPow ? 0.42 : 0.32) : (isK98Custom ? (isK98PowVfx ? 0.27 : 0.215) : (isMgCustom ? (p.isPow ? 0.22 : 0.175) : (p.spriteName == "bull_dan.png" ? 0.68 : 0.30))))
                    let maxDim: CGFloat = (p.isLaserBeam || p.laserInBeamPhase) ? 36.0 : (isCustomAT ? (p.isPow ? 26.0 : 20.0) : (isK98Custom ? (isK98PowVfx ? 28.0 : 22.0) : (isMgCustom ? (p.isPow ? 21.0 : 16.5) : (p.isPow ? 32.0 : 28.0))))
                    let minDim: CGFloat = p.isCaptainShield ? 18.0 : (isCustomAT ? (p.isPow ? 24.0 : 18.5) : (isK98Custom ? (isK98PowVfx ? 26.0 : 20.5) : (isMgCustom ? (p.isPow ? 19.5 : 15.5) : (p.spriteName == "bull_dan.png" ? 8.5 : 12.0))))
                    let fitRatio = min(maxDim / max(rawW, rawH), max(imgScale, minDim / max(rawW, rawH)))
                    let bw = rawW * fitRatio * s
                    let bh = rawH * fitRatio * s
                    if p.isCaptainShield {
                        let spinR = max(bw, bh) * 0.56
                        context.stroke(
                            Path(ellipseIn: CGRect(x: px - spinR, y: py - spinR, width: spinR * 2.0, height: spinR * 2.0)),
                            with: .color(Color(red: 0.45, green: 0.84, blue: 1.0).opacity(0.45)),
                            lineWidth: 1.5 * s
                        )
                    }
                    context.drawLayer { layer in
                        layer.translateBy(x: px, y: py)
                        if isMgCustom {
                            // Đạn cầu năng lượng MG42 (1..4): vẽ 2 lớp (normal sắc nét + plusLighter rực sáng) chống mờ trên nền băng sáng!
                            let fIdx = Int(p.age * 20.0) % 20
                            if p.isPow && showEffects {
                                let powFrames = store.battleEffectFrames(named: "eff_mg_pow\(p.mgVfxTier).png", count: 20)
                                if fIdx < powFrames.count {
                                    let pSz = bw * 2.85
                                    let pRect = CGRect(x: -pSz * 0.5, y: -pSz * 0.5, width: pSz, height: pSz)
                                    let resPow = layer.resolve(Image(uiImage: powFrames[fIdx]))
                                    layer.drawLayer { pwBase in
                                        pwBase.opacity = 0.84
                                        pwBase.draw(resPow, in: pRect)
                                    }
                                    layer.drawLayer { pwGlow in
                                        pwGlow.blendMode = .plusLighter
                                        pwGlow.opacity = 0.96
                                        pwGlow.draw(resPow, in: pRect)
                                    }
                                }
                            }
                            layer.draw(layer.resolve(Image(uiImage: bImg)), in: CGRect(x: -bw * 0.5, y: -bh * 0.5, width: bw, height: bh))
                            if showEffects {
                                let pulseFrames = store.battleEffectFrames(named: "eff_mg_pulse\(p.mgVfxTier).png", count: 20)
                                if fIdx < pulseFrames.count {
                                    let ovSz = bw * (p.isPow ? 1.28 : 1.16)
                                    let ovRect = CGRect(x: -ovSz * 0.5, y: -ovSz * 0.5, width: ovSz, height: ovSz)
                                    let resPulse = layer.resolve(Image(uiImage: pulseFrames[fIdx]))
                                    layer.drawLayer { ovBase in
                                        ovBase.opacity = p.isPow ? 0.65 : 0.45
                                        ovBase.draw(resPulse, in: ovRect)
                                    }
                                    layer.drawLayer { ovGlow in
                                        ovGlow.blendMode = .plusLighter
                                        ovGlow.opacity = p.isPow ? 1.0 : 0.90
                                        ovGlow.draw(resPulse, in: ovRect)
                                    }
                                }
                            }
                        } else {
                            layer.rotate(by: Angle(radians: rotRad))
                            if isK98PowVfx && showEffects {
                                // K98 POW (1..4): phóng rõ nét & vẽ double-pass (lớp nền giữ sắc độ + lớp bloom sáng rực) cực kỳ hầm hố!
                                let vfxW = bw * 2.6923
                                let vfxH = bw * 1.6154
                                let vfxRect = CGRect(x: -bw * 1.8077, y: -bw * 0.8077, width: vfxW, height: vfxH)
                                let backFrames = store.battleEffectFrames(named: "eff_k98_back\(p.k98VfxTier).png", count: 20)
                                let fIdx = Int(p.age * 20.0) % 20
                                if fIdx < backFrames.count {
                                    let resBack = layer.resolve(Image(uiImage: backFrames[fIdx]))
                                    layer.drawLayer { bk in
                                        bk.opacity = 1.0
                                        bk.draw(resBack, in: vfxRect)
                                    }
                                    layer.drawLayer { bkGlow in
                                        bkGlow.blendMode = .plusLighter
                                        bkGlow.opacity = 0.52
                                        bkGlow.draw(resBack, in: vfxRect)
                                    }
                                }
                                layer.draw(layer.resolve(Image(uiImage: bImg)), in: CGRect(x: -bw * 0.5, y: -bh * 0.5, width: bw, height: bh))
                                let frontFrames = store.battleEffectFrames(named: "eff_k98_front\(p.k98VfxTier).png", count: 20)
                                if fIdx < frontFrames.count {
                                    let resFront = layer.resolve(Image(uiImage: frontFrames[fIdx]))
                                    layer.drawLayer { frBase in
                                        frBase.opacity = 0.86
                                        frBase.draw(resFront, in: vfxRect)
                                    }
                                    layer.drawLayer { frGlow in
                                        frGlow.blendMode = .plusLighter
                                        frGlow.opacity = 0.96
                                        frGlow.draw(resFront, in: vfxRect)
                                    }
                                }
                            } else {
                                // AT 1..4 & súng thường khi POW: thêm luồng lửa phản lực & vòng xung kích quanh đầu đạn!
                                if p.isPow && showEffects {
                                    let flameLen = bw * (1.25 + 0.25 * CGFloat(Foundation.sin(p.age * 45.0)))
                                    let flameH = bh * 0.95
                                    let auraR = max(bw, bh) * 0.85
                                    layer.fill(
                                        Path(ellipseIn: CGRect(x: -auraR, y: -auraR, width: auraR * 2.0, height: auraR * 2.0)),
                                        with: .radialGradient(
                                            Gradient(colors: [customTierColor.opacity(0.62), Color.clear]),
                                            center: .zero,
                                            startRadius: 1.0,
                                            endRadius: auraR
                                        )
                                    )
                                    var cone = Path()
                                    cone.move(to: CGPoint(x: -bw * 0.30, y: -flameH * 0.44))
                                    cone.addLine(to: CGPoint(x: -bw * 0.30 - flameLen, y: 0.0))
                                    cone.addLine(to: CGPoint(x: -bw * 0.30, y: flameH * 0.44))
                                    cone.closeSubpath()
                                    layer.fill(cone, with: .color(customTierColor.opacity(0.86)))
                                    var innerCone = Path()
                                    innerCone.move(to: CGPoint(x: -bw * 0.30, y: -flameH * 0.20))
                                    innerCone.addLine(to: CGPoint(x: -bw * 0.30 - flameLen * 0.65, y: 0.0))
                                    innerCone.addLine(to: CGPoint(x: -bw * 0.30, y: flameH * 0.20))
                                    innerCone.closeSubpath()
                                    layer.fill(innerCone, with: .color(Color.white.opacity(0.95)))
                                    // Vòng xé gió Mach cone quanh mũi tên lửa POW
                                    let ringX = bw * 0.14
                                    layer.stroke(
                                        Path(ellipseIn: CGRect(x: ringX - bh * 0.28, y: -bh * 0.78, width: bh * 0.56, height: bh * 1.56)),
                                        with: .color(Color.white.opacity(0.85)),
                                        lineWidth: max(1.4, 1.8 * s)
                                    )
                                }
                                layer.draw(layer.resolve(Image(uiImage: bImg)), in: CGRect(x: -bw * 0.5, y: -bh * 0.5, width: bw, height: bh))
                            }
                        }
                    }
                } else {
                    let r = 4.5 * s
                    context.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)), with: .color(Color.yellow))
                }
            }

            // 7. Hiệu ứng nổ sắc nét 2 lớp + Chớp lõi & Sóng xung kích POW uy lực
            for e in engine.explosions {
                let frac = min(0.999, max(0.0, e.age / max(0.01, e.duration)))
                let ex = (e.x - viewMinX) * s
                let ey = (e.y - viewMinY) * s
                let powAccent: Color = {
                    switch e.accentTier {
                    case 1: return Color(red: 1.0, green: 0.76, blue: 0.22)
                    case 2: return Color(red: 0.32, green: 0.90, blue: 1.0)
                    case 3: return Color(red: 0.34, green: 1.0, blue: 0.52)
                    case 4: return Color(red: 1.0, green: 0.28, blue: 0.36)
                    default: return Color(red: 1.0, green: 0.62, blue: 0.18)
                    }
                }()

                if e.isPowBurst && showEffects {
                    let fade = max(0.0, 1.0 - frac)
                    // Chớp sáng trắng-vàng siêu mạnh ở đầu vụ nổ POW
                    if frac < 0.38 {
                        let flashAlpha = (1.0 - frac / 0.38)
                        let flashR = e.radius * CGFloat(1.35 + frac * 2.4) * s
                        context.fill(
                            Path(ellipseIn: CGRect(x: ex - flashR, y: ey - flashR, width: flashR * 2.0, height: flashR * 2.0)),
                            with: .radialGradient(
                                Gradient(colors: [Color.white.opacity(0.95 * flashAlpha), powAccent.opacity(0.65 * flashAlpha), Color.clear]),
                                center: CGPoint(x: ex, y: ey),
                                startRadius: 1.0,
                                endRadius: flashR
                            )
                        )
                    }
                    // 2 vòng sóng xung kích mở rộng
                    let shockR1 = e.radius * CGFloat(0.65 + frac * 2.55) * s
                    let shockR2 = e.radius * CGFloat(0.35 + frac * 1.65) * s
                    context.stroke(
                        Path(ellipseIn: CGRect(x: ex - shockR1, y: ey - shockR1, width: shockR1 * 2.0, height: shockR1 * 2.0)),
                        with: .color(powAccent.opacity(fade * 0.92)),
                        lineWidth: max(1.8, (3.6 - CGFloat(frac) * 2.0) * s)
                    )
                    context.stroke(
                        Path(ellipseIn: CGRect(x: ex - shockR2, y: ey - shockR2, width: shockR2 * 2.0, height: shockR2 * 2.0)),
                        with: .color(Color.white.opacity(fade * 0.88)),
                        lineWidth: max(1.2, (2.2 - CGFloat(frac) * 1.2) * s)
                    )
                    // 8 tia năng lượng bắn tóe dứt khoát
                    for k in 0..<8 {
                        let ang = Double(k) * (Double.pi / 4.0) + 0.25
                        let r0 = e.radius * CGFloat(0.30 + frac * 1.10) * s
                        let r1 = e.radius * CGFloat(0.85 + frac * 2.15) * s
                        var ray = Path()
                        ray.move(to: CGPoint(x: ex + CGFloat(Foundation.cos(ang)) * r0, y: ey + CGFloat(Foundation.sin(ang)) * r0))
                        ray.addLine(to: CGPoint(x: ex + CGFloat(Foundation.cos(ang)) * r1, y: ey + CGFloat(Foundation.sin(ang)) * r1))
                        context.stroke(ray, with: .color(powAccent.opacity(fade * 0.85)), style: StrokeStyle(lineWidth: max(1.4, 2.2 * s), lineCap: .round))
                    }
                }

                let frames = store.battleEffectFrames(named: e.spriteName, count: e.frameCount)
                if !frames.isEmpty {
                    let idx = min(frames.count - 1, Int(frac * Double(frames.count)))
                    let sz = max(e.radius * 2.6, 48.0) * e.visualScale * s
                    let rect = CGRect(x: ex - sz * 0.5, y: ey - sz * 0.5, width: sz, height: sz)
                    let resolvedExp = context.resolve(Image(uiImage: frames[idx]))
                    if e.isAdditive || e.isPowBurst {
                        // Vẽ 2 lớp: lớp nền sắc nét giữ viền & màu + lớp plusLighter phát sáng rực rỡ chống mờ!
                        context.drawLayer { baseL in
                            baseL.opacity = max(0.0, 0.94 * (1.0 - frac * 0.35))
                            baseL.draw(resolvedExp, in: rect)
                        }
                        context.drawLayer { glowL in
                            glowL.blendMode = .plusLighter
                            glowL.opacity = max(0.0, (e.isPowBurst ? 0.95 : 0.78) * (1.0 - frac * 0.22))
                            glowL.draw(resolvedExp, in: rect)
                        }
                    } else {
                        context.drawLayer { layer in
                            layer.opacity = max(0.0, 1.0 - frac * 0.32)
                            layer.draw(resolvedExp, in: rect)
                        }
                    }
                }
                if e.isFeatherBurst, let fImg = store.battleImage(named: "eff_longga.png") {
                    for k in 0..<6 {
                        let ang = Double(k) * (Double.pi / 3.0) + frac * 1.4
                        let dist = CGFloat(frac) * 34.0 * s
                        let fx = ex + CGFloat(Foundation.cos(ang)) * dist
                        let fy = ey + CGFloat(Foundation.sin(ang)) * dist - CGFloat(frac) * 8.0 * s
                        let fsz = 10.0 * s
                        context.drawLayer { layer in
                            layer.opacity = max(0.0, 1.0 - frac)
                            layer.draw(layer.resolve(Image(uiImage: fImg)), in: CGRect(x: fx - fsz * 0.5, y: fy - fsz * 0.5, width: fsz, height: fsz))
                        }
                    }
                }
                if e.isOrangeElectric {
                    let ringR = e.radius * CGFloat(0.6 + frac * 1.3) * s
                    context.stroke(
                        Path(ellipseIn: CGRect(x: ex - ringR, y: ey - ringR, width: ringR * 2.0, height: ringR * 2.0)),
                        with: .color(Color(red: 1.0, green: 0.54, blue: 0.14).opacity(max(0.0, 1.0 - frac))),
                        lineWidth: 2.0 * s
                    )
                }
                if e.isCaptainShockwave {
                    let outerR = e.radius * CGFloat(0.55 + frac * 1.45) * s
                    let innerR = e.radius * CGFloat(0.32 + frac * 1.05) * s
                    let fade = max(0.0, 1.0 - frac)
                    context.stroke(
                        Path(ellipseIn: CGRect(x: ex - outerR, y: ey - outerR, width: outerR * 2.0, height: outerR * 2.0)),
                        with: .color(Color(red: 0.24, green: 0.68, blue: 1.0).opacity(fade * 0.92)),
                        lineWidth: 2.4 * s
                    )
                    context.stroke(
                        Path(ellipseIn: CGRect(x: ex - innerR, y: ey - innerR, width: innerR * 2.0, height: innerR * 2.0)),
                        with: .color(Color(red: 0.96, green: 0.22, blue: 0.26).opacity(fade * 0.85)),
                        lineWidth: 1.6 * s
                    )
                }
            }

            // 7b. Hiệu ứng Icon nổi trên đầu nhân vật khi bật POW hoặc dùng Item Balô rồi mờ tan biến (chuẩn game gốc)
            for ov in engine.overheadIcons {
                let frac = min(1.0, max(0.0, ov.age / max(0.01, ov.duration)))
                let anchorFighter = engine.fighters.first(where: { $0.id == ov.fighterId && $0.isAlive })
                let worldX = anchorFighter?.x ?? ov.x
                let worldY = anchorFighter?.y ?? ov.y
                let ox = (worldX - viewMinX) * s
                let driftY = CGFloat(frac) * 24.0 * s
                let oy = (worldY - viewMinY) * s - 72.0 * s - driftY

                let popScale: CGFloat
                if ov.age < 0.14 {
                    let u = CGFloat(ov.age / 0.14)
                    popScale = 0.45 + u * 0.85
                } else if ov.age < 0.28 {
                    let u = CGFloat((ov.age - 0.14) / 0.14)
                    popScale = 1.30 - u * 0.22
                } else {
                    popScale = 1.08
                }
                let alpha: Double = frac < 0.55 ? 1.0 : max(0.0, 1.0 - (frac - 0.55) / 0.45)

                let iconImg: UIImage?
                if let bName = ov.battleSpriteName {
                    iconImg = store.battleImage(named: bName)
                } else if let sId = ov.shopIconId {
                    iconImg = store.spriteImage(forIconId: sId)
                } else {
                    iconImg = nil
                }

                if let img = iconImg {
                    let baseSz: CGFloat = (ov.isPow ? 30.0 : 25.0) * s * popScale
                    context.drawLayer { layer in
                        layer.opacity = alpha
                        let haloR = baseSz * 0.78
                        let haloCol = ov.isPow
                            ? Color(red: 1.0, green: 0.26, blue: 0.12).opacity(0.65)
                            : Color(red: 0.35, green: 0.88, blue: 1.0).opacity(0.55)
                        layer.fill(
                            Path(ellipseIn: CGRect(x: ox - haloR, y: oy - haloR, width: haloR * 2.0, height: haloR * 2.0)),
                            with: .radialGradient(
                                Gradient(colors: [haloCol, Color.clear]),
                                center: CGPoint(x: ox, y: oy),
                                startRadius: 1.0,
                                endRadius: haloR
                            )
                        )
                        layer.draw(
                            layer.resolve(Image(uiImage: img)),
                            in: CGRect(x: ox - baseSz * 0.5, y: oy - baseSz * 0.5, width: baseSz, height: baseSz)
                        )
                    }
                }
            }

            // 8. Hiệu ứng số sát thương / hồi máu nảy đàn hồi sắc nét (viền đen 8 hướng + hào quang + nhãn CHÍ MẠNG/XUYÊN)
            for ft in engine.floatingTexts {
                let frac = min(1.0, max(0.0, ft.age / max(0.01, ft.duration)))
                let tx = (ft.x - viewMinX) * s
                let ty = (ft.y - viewMinY) * s

                // Nhịp pop-in đàn hồi (0..0.14s phóng to 1.32x -> 0.14..0.28s thu về 1.0x)
                let popScale: CGFloat
                if ft.age < 0.12 {
                    let u = CGFloat(ft.age / 0.12)
                    popScale = 0.50 + u * 0.82
                } else if ft.age < 0.26 {
                    let u = CGFloat((ft.age - 0.12) / 0.14)
                    popScale = 1.32 - u * 0.32
                } else {
                    popScale = 1.0
                }

                // Giữ rõ 100% trong 62% thời gian đầu rồi mới mờ dần ở đoạn cuối
                let alpha: Double = frac < 0.62 ? 1.0 : max(0.0, 1.0 - (frac - 0.62) / 0.38)

                let baseFontSz: CGFloat
                let mainCol: Color
                let glowCol: Color?
                switch ft.style {
                case .crit:
                    baseFontSz = 15.8 * s
                    mainCol = Color(red: 1.0, green: 0.92, blue: 0.18)
                    glowCol = Color(red: 1.0, green: 0.54, blue: 0.08)
                case .pierce:
                    baseFontSz = 14.4 * s
                    mainCol = Color(red: 0.44, green: 0.92, blue: 1.0)
                    glowCol = Color(red: 0.16, green: 0.58, blue: 1.0)
                case .lucky:
                    baseFontSz = 13.4 * s
                    mainCol = Color(red: 0.56, green: 0.96, blue: 1.0)
                    glowCol = Color.cyan
                case .damage:
                    baseFontSz = 13.6 * s
                    mainCol = Color(red: 1.0, green: 0.30, blue: 0.22)
                    glowCol = Color(red: 0.90, green: 0.08, blue: 0.06)
                case .heal:
                    baseFontSz = 12.6 * s
                    mainCol = Color(red: 0.36, green: 1.0, blue: 0.48)
                    glowCol = Color.green
                case .status:
                    baseFontSz = 10.6 * s
                    mainCol = ft.color
                    glowCol = nil
                }

                context.drawLayer { layer in
                    layer.opacity = alpha
                    layer.translateBy(x: tx, y: ty)
                    layer.scaleBy(x: popScale, y: popScale)

                    if let gCol = glowCol {
                        let gw = (ft.style == .crit ? 30.0 : 22.0) * s
                        let gh = (ft.style == .crit ? 14.0 : 11.0) * s
                        layer.fill(
                            Path(ellipseIn: CGRect(x: -gw, y: -gh, width: gw * 2.0, height: gh * 2.0)),
                            with: .radialGradient(
                                Gradient(colors: [gCol.opacity(0.42), Color.clear]),
                                center: .zero,
                                startRadius: 1.0,
                                endRadius: gw
                            )
                        )
                    }

                    if let tag = ft.subTag {
                        drawCrispOutlinedText(
                            in: &layer,
                            text: tag,
                            at: CGPoint(x: 0.0, y: -baseFontSz * 0.78),
                            size: max(7.2 * s, baseFontSz * 0.52),
                            color: ft.style == .crit ? Color(red: 1.0, green: 0.96, blue: 0.62) : mainCol,
                            outlinePx: 1.15
                        )
                    }

                    drawCrispOutlinedText(
                        in: &layer,
                        text: ft.text,
                        at: .zero,
                        size: baseFontSz,
                        color: mainCol,
                        outlinePx: ft.style == .crit ? 1.55 : 1.30
                    )
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func drawCrispOutlinedText(
        in context: inout GraphicsContext,
        text: String,
        at point: CGPoint,
        size fontSize: CGFloat,
        color: Color,
        outlinePx: CGFloat
    ) {
        let outline = context.resolve(
            Text(text)
                .font(.system(size: fontSize, weight: .black, design: .rounded))
                .foregroundColor(Color.black.opacity(0.95))
        )
        let main = context.resolve(
            Text(text)
                .font(.system(size: fontSize, weight: .black, design: .rounded))
                .foregroundColor(color)
        )
        let d = outlinePx
        let diag = outlinePx * 0.72
        context.draw(outline, at: CGPoint(x: point.x - d, y: point.y), anchor: .center)
        context.draw(outline, at: CGPoint(x: point.x + d, y: point.y), anchor: .center)
        context.draw(outline, at: CGPoint(x: point.x, y: point.y - d), anchor: .center)
        context.draw(outline, at: CGPoint(x: point.x, y: point.y + d), anchor: .center)
        context.draw(outline, at: CGPoint(x: point.x - diag, y: point.y - diag), anchor: .center)
        context.draw(outline, at: CGPoint(x: point.x + diag, y: point.y - diag), anchor: .center)
        context.draw(outline, at: CGPoint(x: point.x - diag, y: point.y + diag), anchor: .center)
        context.draw(outline, at: CGPoint(x: point.x + diag, y: point.y + diag), anchor: .center)
        context.draw(main, at: point, anchor: .center)
    }

    private func resolveBulletSprite(_ p: BattleProjectile, store: Army3AssetStore) -> UIImage? {
        if p.style == .goldenMonkey, let ban = store.bananaProjectileAssets(), !ban.spinFrames.isEmpty {
            let idx = Int(p.age * 18.0) % ban.spinFrames.count
            return ban.spinFrames[idx]
        }
        if p.spriteFrames > 1 {
            let frames = store.battleEffectFrames(named: p.spriteName, count: p.spriteFrames)
            if !frames.isEmpty {
                let idx = Int(p.age * 14.0) % frames.count
                return frames[idx]
            }
        }
        return store.battleImage(named: p.spriteName)
    }
}

// MARK: - 4. Hold-to-Act Gesture Helper (iOS 16+)

private struct BattleHoldButton<Content: View>: View {
    let isEnabled: Bool
    let onPress: () -> Void
    let onRelease: () -> Void
    @ViewBuilder let content: (Bool) -> Content

    @State private var isPressed: Bool = false

    var body: some View {
        content(isPressed)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0.0)
                    .onChanged { _ in
                        guard isEnabled else {
                            if isPressed {
                                isPressed = false
                                onRelease()
                            }
                            return
                        }
                        if !isPressed {
                            isPressed = true
                            onPress()
                        }
                    }
                    .onEnded { _ in
                        if isPressed {
                            isPressed = false
                            onRelease()
                        }
                    }
            )
            .onChange(of: isEnabled) { nowEnabled in
                if !nowEnabled && isPressed {
                    isPressed = false
                    onRelease()
                }
            }
    }
}
