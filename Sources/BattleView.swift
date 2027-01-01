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
    @State private var showBaloTray: Bool = false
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
            let normalZoom = max(size.height / 315.0, 1.02)
            let worldScale = engine.cameraZoomedOut ? max(fitZoom, 0.56) : normalZoom

            let halfVisW = (size.width / worldScale) * 0.5
            let halfVisH = (size.height / worldScale) * 0.5
            let camX = mapW <= halfVisW * 2.0 ? mapW * 0.5 : min(max(engine.cameraX, halfVisW), mapW - halfVisW)
            let camY = mapH <= halfVisH * 2.0 ? mapH * 0.5 : min(max(engine.cameraY, halfVisH), mapH - halfVisH)
            let viewMinX = camX - halfVisW
            let viewMinY = camY - halfVisH

            ZStack {
                BattleWorldCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    viewMinY: viewMinY,
                    worldScale: worldScale,
                    showEffects: inventory.effectsEnabled
                )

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

                if showExitConfirm {
                    trainingMenuModal(scale: s)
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
                    // Góc trên-trái: Nút khung xanh vát góc list1.png (mở menu Luyện tập / Thoát)
                    VStack(alignment: .leading, spacing: 4.0 * s) {
                        Button(action: { showExitConfirm = true }) {
                            ZStack {
                                if let listImg = store.battleImage(named: "hud_list1.png") {
                                    Image(uiImage: listImg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 44.0 * s, height: 26.0 * s)
                                } else {
                                    RoundedRectangle(cornerRadius: 6.0 * s)
                                        .fill(Color(red: 0.06, green: 0.34, blue: 0.62))
                                        .frame(width: 44.0 * s, height: 26.0 * s)
                                }
                            }
                        }
                        .buttonStyle(.plain)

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

                    // Góc trên-phải: Nút Soi Map Camera + Nút Chat/Balo + Bảng thứ tự lượt CTB
                    VStack(alignment: .trailing, spacing: 5.0 * s) {
                        HStack(spacing: 5.0 * s) {
                            Button(action: { engine.toggleFreeCameraMode() }) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 7.0 * s, style: .continuous)
                                        .fill(
                                            LinearGradient(
                                                colors: [Color(red: 0.06, green: 0.24, blue: 0.44), Color(red: 0.02, green: 0.12, blue: 0.26)],
                                                startPoint: .top,
                                                endPoint: .bottom
                                            )
                                        )
                                        .frame(width: 32.0 * s, height: 25.0 * s)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 7.0 * s, style: .continuous)
                                                .stroke(Color(red: 0.94, green: 0.76, blue: 0.26), lineWidth: 1.2)
                                        )
                                    Image(systemName: "camera.viewfinder")
                                        .font(.system(size: 12.5 * s, weight: .bold))
                                        .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.48))
                                }
                            }
                            .buttonStyle(.plain)

                            Button(action: {
                                withAnimation(.easeOut(duration: 0.16)) {
                                    showBaloTray.toggle()
                                }
                            }) {
                                ZStack {
                                    if let fnImg = store.battleImage(named: "hud_function.png") {
                                        Image(uiImage: fnImg)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 44.0 * s, height: 26.0 * s)
                                    } else {
                                        RoundedRectangle(cornerRadius: 6.0 * s)
                                            .fill(Color(red: 0.06, green: 0.34, blue: 0.62))
                                            .frame(width: 44.0 * s, height: 26.0 * s)
                                    }
                                    if let chatImg = store.battleImage(named: "hud_iconchat.png") {
                                        Image(uiImage: chatImg)
                                            .resizable()
                                            .scaledToFit()
                                            .frame(width: 19.0 * s, height: 16.0 * s)
                                            .offset(x: 2.0 * s, y: -1.0 * s)
                                    }
                                }
                            }
                            .buttonStyle(.plain)
                        }

                        // Bảng lượt CTB chuẩn hình demo (mũi tên xanh turn.png + tên + đồng hồ nạp)
                        VStack(alignment: .trailing, spacing: 2.5 * s) {
                            let sortedAlive = engine.fighters.filter { $0.isAlive }.sorted(by: { $0.reloadClock < $1.reloadClock })
                            ForEach(sortedAlive) { f in
                                let isCur = (engine.activeFighter?.id == f.id)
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
                                        .shadow(color: Color.black.opacity(0.95), radius: 1.2, x: 0.8, y: 0.8)
                                    Text("\(f.reloadClock)")
                                        .font(.system(size: 10.2 * s, weight: .heavy, design: .monospaced))
                                        .foregroundColor(Color.white)
                                        .shadow(color: Color.black.opacity(0.95), radius: 1.2, x: 0.8, y: 0.8)
                                        .frame(minWidth: 16.0 * s, alignment: .trailing)
                                }
                            }
                        }
                        .padding(.trailing, max(4.0, trailPad * 0.5))
                    }
                }
            }

            // Khay Ba lô vật phẩm gọn gàng khi bấm nút góc trên-phải
            if showBaloTray {
                HStack(spacing: 6.0 * s) {
                    Spacer()
                    ForEach(engine.itemSlots) { slot in
                        Button(action: {
                            engine.useBaloItem(slotId: slot.id)
                        }) {
                            ZStack {
                                if let boxImg = store.battleImage(named: "hud_box0.png") {
                                    Image(uiImage: boxImg)
                                        .resizable()
                                        .scaledToFit()
                                        .opacity(slot.used ? 0.35 : 0.96)
                                } else {
                                    RoundedRectangle(cornerRadius: 5.0 * s)
                                        .fill(Color(red: 0.06, green: 0.28, blue: 0.48))
                                }
                                AuthenticScaledItemIcon(iconId: slot.iconId, isGun: false, scale: s * 0.82)
                                    .opacity(slot.used ? 0.25 : 1.0)
                            }
                            .frame(width: 30.0 * s, height: 30.0 * s)
                        }
                        .buttonStyle(.plain)
                        .disabled(!engine.isPlayerTurnInteractive || slot.used)
                    }

                    Button(action: { engine.toggleAimGuide() }) {
                        Text(engine.showAimGuide ? "Tia: Bật" : "Tia: Tắt")
                            .font(.system(size: 8.2 * s, weight: .heavy))
                            .foregroundColor(engine.showAimGuide ? Color(red: 0.16, green: 0.08, blue: 0.0) : Color.white)
                            .padding(.horizontal, 8.0 * s)
                            .padding(.vertical, 5.0 * s)
                            .background(Capsule().fill(engine.showAimGuide ? Color(red: 1.0, green: 0.88, blue: 0.22) : Color.black.opacity(0.65)))
                    }
                    .buttonStyle(.plain)

                    Button(action: { engine.toggleCameraZoom() }) {
                        Text(engine.cameraZoomedOut ? "Zoom: Xa" : "Zoom: Gần")
                            .font(.system(size: 8.2 * s, weight: .heavy))
                            .foregroundColor(Color.white)
                            .padding(.horizontal, 8.0 * s)
                            .padding(.vertical, 5.0 * s)
                            .background(Capsule().fill(Color(red: 0.08, green: 0.40, blue: 0.68)))
                    }
                    .buttonStyle(.plain)
                    Spacer()
                }
                .padding(.vertical, 5.0 * s)
                .background(Color.black.opacity(0.38))
                .transition(.opacity)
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
        let powReady = (curPlayer?.powMeter ?? 0.0) >= 100.0
        let powArmed = curPlayer?.powArmed ?? false
        let usesForce2 = curPlayer?.ballistics.usesForce2 ?? false
        let canMidFlightF2 = !engine.projectiles.isEmpty && engine.projectiles.contains(where: { ($0.isChickenPrimary || $0.isAxePrimary) && !$0.spawnedSecondary })

        VStack(spacing: 0.0) {
            Spacer()

            ZStack(alignment: .bottom) {
                // Giữa đáy: Khung vát chéo 2 tầng sang trọng (DI CHUYỂN xanh ngọc · LỰC BẮN vàng cam · Vòng tròn Góc vàng)
                authenticBottomBar(
                    scale: s,
                    totalWidth: totalWidth,
                    bottomSafe: bottomSafe,
                    moveRatio: moveRatio,
                    aimDeg: aimDeg,
                    lastShotPower: curPlayer?.lastShotPower ?? 0.0,
                    chargePower: engine.chargePower
                )
                .padding(.bottom, max(4.0 * s, bottomSafe * 0.35))

                // Hai cụm Trái (D-Pad 4 nút viền vàng) & Phải (Skip + POW hiệu ứng tích nộ + Nút Bắn tròn vàng bóng)
                HStack(alignment: .bottom) {
                    authenticChevronDPad(scale: s, enabled: canAct)
                        .padding(.leading, leadPad + 14.0 * s)
                        .padding(.bottom, max(12.0 * s, bottomSafe * 0.45 + 6.0 * s))

                    Spacer()

                    VStack(alignment: .trailing, spacing: 4.0 * s) {
                        if usesForce2 {
                            HStack(spacing: 4.0 * s) {
                                Button(action: { engine.force2TickValue = max(4, engine.force2TickValue - 1); engine.recomputeAimPreview() }) {
                                    Text("-")
                                        .font(.system(size: 9.0 * s, weight: .heavy))
                                        .foregroundColor(Color.white)
                                        .frame(width: 18.0 * s, height: 18.0 * s)
                                        .background(Circle().fill(Color.black.opacity(0.65)))
                                }
                                .buttonStyle(.plain)
                                Text("L2:\(engine.force2TickValue)")
                                    .font(.system(size: 8.4 * s, weight: .heavy, design: .monospaced))
                                    .foregroundColor(Color.yellow)
                                Button(action: { engine.force2TickValue = min(26, engine.force2TickValue + 1); engine.recomputeAimPreview() }) {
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
                            .background(Capsule().fill(Color.black.opacity(0.55)))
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
                    .padding(.trailing, trailPad + 14.0 * s)
                    .padding(.bottom, max(12.0 * s, bottomSafe * 0.45 + 6.0 * s))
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
    private func authenticChevronDPad(scale s: CGFloat, enabled: Bool) -> some View {
        let padSize = 104.0 * s
        let half = padSize * 0.5
        let deadRadius = 6.5 * s
        let keyLong = 36.0 * s
        let keyShort = 28.0 * s

        ZStack {
            luxuryDpadKey(icon: "chevron.up", isActive: activeDpadDir == 1, w: keyLong, h: keyShort, s: s)
                .offset(y: -33.0 * s)
            luxuryDpadKey(icon: "chevron.down", isActive: activeDpadDir == 2, w: keyLong, h: keyShort, s: s)
                .offset(y: 33.0 * s)
            luxuryDpadKey(icon: "chevron.left", isActive: activeDpadDir == 3, w: keyShort, h: keyLong, s: s)
                .offset(x: -33.0 * s)
            luxuryDpadKey(icon: "chevron.right", isActive: activeDpadDir == 4, w: keyShort, h: keyLong, s: s)
                .offset(x: 33.0 * s)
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
        let fireFrameIdx = Int(engine.elapsedTime * 12.0) % 4
        let flameName = powArmed ? "hud_fire_do\(fireFrameIdx).png" : "hud_fire\(fireFrameIdx).png"
        let powFrac = max(0.0, min(1.0, CGFloat(powPct) / 100.0))

        ZStack(alignment: .bottomTrailing) {
            // Nút Bỏ lượt (>>) viền vàng đồng bộ
            Button(action: { engine.skipCurrentTurn() }) {
                ZStack {
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.06, green: 0.20, blue: 0.36), Color(red: 0.02, green: 0.10, blue: 0.22)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color(red: 0.98, green: 0.82, blue: 0.36), Color(red: 0.66, green: 0.44, blue: 0.12)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.6
                        )
                    Image(systemName: "chevron.right.2")
                        .font(.system(size: 11.5 * s, weight: .heavy))
                        .foregroundColor(Color(red: 1.0, green: 0.72, blue: 0.20))
                }
                .frame(width: 30.0 * s, height: 30.0 * s)
                .shadow(color: Color.black.opacity(0.45), radius: 3.0)
                .opacity(canAct ? 0.98 : 0.42)
            }
            .buttonStyle(.plain)
            .disabled(!canAct)
            .offset(x: -56.0 * s, y: -74.0 * s)

            // Nút POW (⚡) tự đổi hiệu ứng theo % nộ: tích vòng sáng 0-99% -> bừng lửa vàng 100% -> lửa đỏ + sét đỏ khi bật POW
            Button(action: { engine.togglePow() }) {
                ZStack {
                    if (powReady || powArmed), let flameImg = store.battleImage(named: flameName) {
                        Image(uiImage: flameImg)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 48.0 * s, height: 48.0 * s)
                            .offset(y: -6.0 * s)
                            .opacity(0.96)
                    }
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: powArmed
                                    ? [Color(red: 0.45, green: 0.08, blue: 0.06), Color(red: 0.22, green: 0.02, blue: 0.02)]
                                    : [Color(red: 0.06, green: 0.20, blue: 0.36), Color(red: 0.02, green: 0.10, blue: 0.22)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(width: 32.0 * s, height: 32.0 * s)

                    // Vòng sáng tích nộ 0..100%
                    Circle()
                        .stroke(Color.white.opacity(0.16), lineWidth: 2.2 * s)
                        .frame(width: 32.0 * s, height: 32.0 * s)
                    Circle()
                        .trim(from: 0.0, to: powFrac)
                        .stroke(
                            powArmed
                                ? Color(red: 1.0, green: 0.24, blue: 0.18)
                                : (powReady ? Color(red: 1.0, green: 0.90, blue: 0.26) : Color(red: 0.30, green: 0.88, blue: 1.0)),
                            style: StrokeStyle(lineWidth: 2.4 * s, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90.0))
                        .frame(width: 32.0 * s, height: 32.0 * s)

                    Image(systemName: "bolt.fill")
                        .font(.system(size: 13.5 * s, weight: .heavy))
                        .foregroundColor(
                            powArmed
                                ? Color(red: 1.0, green: 0.30, blue: 0.22)
                                : (powReady ? Color(red: 1.0, green: 0.92, blue: 0.32) : Color(red: 1.0, green: 0.72, blue: 0.22).opacity(0.55 + 0.45 * Double(powFrac)))
                        )
                        .shadow(color: (powReady || powArmed) ? (powArmed ? Color.red : Color.yellow) : Color.clear, radius: 4.0)
                }
                .frame(width: 38.0 * s, height: 38.0 * s)
                .shadow(color: Color.black.opacity(0.45), radius: 3.0)
            }
            .buttonStyle(.plain)
            .disabled(!canAct || !powReady)
            .offset(x: -76.0 * s, y: -34.0 * s)

            // Nút Bắn tròn vàng bóng sang trọng có ngôi sao thoi phát sáng ở tâm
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
                    Circle()
                        .fill(Color(red: 0.04, green: 0.14, blue: 0.28).opacity(0.85))
                        .frame(width: 68.0 * s, height: 68.0 * s)
                    Circle()
                        .stroke(
                            LinearGradient(
                                colors: [Color(red: 0.98, green: 0.84, blue: 0.38), Color(red: 0.56, green: 0.38, blue: 0.10)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 2.0 * s
                        )
                        .frame(width: 68.0 * s, height: 68.0 * s)

                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [
                                    Color(red: 1.0, green: 0.88, blue: 0.32),
                                    Color(red: 0.98, green: 0.68, blue: 0.12),
                                    Color(red: 0.84, green: 0.46, blue: 0.04)
                                ],
                                center: UnitPoint(x: 0.38, y: 0.32),
                                startRadius: 2.0 * s,
                                endRadius: 32.0 * s
                            )
                        )
                        .frame(width: 58.0 * s, height: 58.0 * s)
                        .overlay(
                            Circle()
                                .stroke(Color(red: 1.0, green: 0.95, blue: 0.66).opacity(0.85), lineWidth: 1.4)
                        )

                    if canMidFlightF2 {
                        Text("LỰC 2")
                            .font(.system(size: 9.8 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.white)
                            .shadow(color: .black, radius: 1.5)
                    } else {
                        Image(systemName: "sparkle")
                            .font(.system(size: 28.0 * s, weight: .bold))
                            .foregroundColor(Color(red: 1.0, green: 0.96, blue: 0.72).opacity(isDown ? 1.0 : 0.88))
                            .shadow(color: Color.white.opacity(0.75), radius: isDown ? 5.0 : 2.5)
                    }

                    if isDown && engine.isChargingShot {
                        Circle()
                            .stroke(Color(red: 1.0, green: 0.96, blue: 0.52), lineWidth: 2.6 * s)
                            .frame(width: 64.0 * s, height: 64.0 * s)
                    }
                }
                .frame(width: 68.0 * s, height: 68.0 * s)
                .scaleEffect(isDown ? 0.93 : 1.0)
                .shadow(color: Color.black.opacity(0.50), radius: 5.0, y: 2.0)
                .opacity((canAct || canMidFlightF2) ? 1.0 : 0.48)
            }
            .disabled(!canAct && !canMidFlightF2)
        }
        .frame(width: 112.0 * s, height: 106.0 * s, alignment: .bottomTrailing)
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
        let panelW = min(max(260.0 * s, totalWidth * 0.48), 420.0 * s)
        let topBarH = 10.5 * s
        let botBarH = 13.5 * s
        let angleSz = 42.0 * s

        HStack(alignment: .bottom, spacing: -8.0 * s) {
            VStack(spacing: 4.5 * s) {
                // Tầng trên: Icon giày + DI CHUYỂN + Thanh thể lực xanh ngọc phát sáng
                HStack(spacing: 6.0 * s) {
                    Image(systemName: "figure.walk")
                        .font(.system(size: 10.0 * s, weight: .heavy))
                        .foregroundColor(Color(red: 0.36, green: 0.96, blue: 0.62))
                    Text("DI CHUYỂN")
                        .font(.system(size: 8.2 * s, weight: .heavy, design: .rounded))
                        .foregroundColor(Color(red: 0.80, green: 0.92, blue: 1.0))

                    GeometryReader { g in
                        let w = g.size.width
                        let fillW = max(0.0, (w - 2.0) * moveRatio)
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color(red: 0.02, green: 0.09, blue: 0.18))
                                .overlay(Capsule().stroke(Color(red: 0.24, green: 0.56, blue: 0.78).opacity(0.65), lineWidth: 1.0))
                            if fillW > 1.0 {
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [
                                                Color(red: 0.14, green: 0.78, blue: 0.42),
                                                Color(red: 0.32, green: 0.96, blue: 0.58),
                                                Color(red: 0.76, green: 1.0, blue: 0.86)
                                            ],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: fillW, height: topBarH - 2.0)
                                    .padding(.leading, 1.0)
                                    .shadow(color: Color(red: 0.28, green: 0.96, blue: 0.56).opacity(0.65), radius: 3.0)
                            }
                        }
                    }
                    .frame(height: topBarH)
                }
                .padding(.horizontal, 10.0 * s)
                .padding(.vertical, 4.0 * s)
                .background(
                    RoundedRectangle(cornerRadius: 7.0 * s, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color(red: 0.06, green: 0.20, blue: 0.36).opacity(0.94), Color(red: 0.02, green: 0.10, blue: 0.22).opacity(0.96)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 7.0 * s, style: .continuous)
                        .stroke(Color(red: 0.30, green: 0.66, blue: 0.92).opacity(0.70), lineWidth: 1.1)
                )

                // Tầng dưới: Thanh lực bắn vàng cam phát sáng (không kẻ vạch 10/20/30, giữ vạch mảnh nhớ lực phát trước)
                GeometryReader { g in
                    let w = g.size.width
                    let fillW = max(0.0, (w - 3.0) * chargePower)
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(red: 0.06, green: 0.08, blue: 0.14))
                            .overlay(
                                Capsule()
                                    .stroke(
                                        LinearGradient(
                                            colors: [Color(red: 0.96, green: 0.78, blue: 0.28), Color(red: 0.58, green: 0.40, blue: 0.12)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        ),
                                        lineWidth: 1.4
                                    )
                            )

                        if fillW > 1.0 {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            Color(red: 0.88, green: 0.44, blue: 0.06),
                                            Color(red: 1.0, green: 0.76, blue: 0.14),
                                            Color(red: 1.0, green: 0.96, blue: 0.62)
                                        ],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: fillW, height: botBarH - 3.0)
                                .padding(.leading, 1.5)
                                .shadow(color: Color(red: 1.0, green: 0.76, blue: 0.18).opacity(0.75), radius: 4.0)
                        }

                        if lastShotPower > 0.01 {
                            Rectangle()
                                .fill(Color(red: 1.0, green: 0.30, blue: 0.24))
                                .frame(width: 2.0, height: botBarH)
                                .offset(x: max(1.5, (w - 3.0) * lastShotPower))
                                .allowsHitTesting(false)
                        }
                    }
                }
                .frame(height: botBarH)
                .padding(.horizontal, 6.0 * s)
                .padding(.vertical, 3.5 * s)
                .background(
                    RoundedRectangle(cornerRadius: 8.0 * s, style: .continuous)
                        .fill(Color(red: 0.03, green: 0.11, blue: 0.22).opacity(0.94))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8.0 * s, style: .continuous)
                        .stroke(Color(red: 0.92, green: 0.74, blue: 0.24).opacity(0.85), lineWidth: 1.3)
                )
            }
            .frame(width: panelW)

            // Vòng tròn viền vàng phát sáng hiển thị số góc bắn (vd: 89)
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [Color(red: 0.16, green: 0.14, blue: 0.10), Color(red: 0.04, green: 0.08, blue: 0.16)],
                            center: .center,
                            startRadius: 2.0 * s,
                            endRadius: angleSz * 0.5
                        )
                    )
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [Color(red: 1.0, green: 0.92, blue: 0.48), Color(red: 0.92, green: 0.62, blue: 0.12)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2.6 * s
                    )
                Text("\(aimDeg)")
                    .font(.system(size: 14.5 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.42))
                    .shadow(color: Color.orange.opacity(0.75), radius: 3.0)
            }
            .frame(width: angleSz, height: angleSz)
            .shadow(color: Color(red: 1.0, green: 0.74, blue: 0.18).opacity(0.55), radius: 6.0)
            .zIndex(2)
        }
        .shadow(color: Color.black.opacity(0.55), radius: 5.0, y: 2.0)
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

    @ViewBuilder
    private func trainingMenuModal(scale s: CGFloat) -> some View {
        ZStack {
            Color.black.opacity(0.62)
                .ignoresSafeArea(.all)
                .onTapGesture { showExitConfirm = false }

            VStack(spacing: 8.0 * s) {
                Text(engine.mode == .training ? "KHU LUYỆN TẬP · CẦU BĂNG" : "TẠM DỪNG TRẬN ĐẤU")
                    .font(.system(size: 12.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.88, blue: 0.22))

                if engine.mode == .training {
                    VStack(spacing: 6.0 * s) {
                        HStack(spacing: 8.0 * s) {
                            ClassicDrawerGoldButton(title: "Đổi gió ngay", width: 112.0 * s, height: 26.0 * s, scale: s) {
                                engine.rerollWindNow()
                                showExitConfirm = false
                            }
                            ClassicDrawerGoldButton(title: "Phục hồi cầu", width: 112.0 * s, height: 26.0 * s, scale: s) {
                                engine.resetTrainingBridge()
                                showExitConfirm = false
                            }
                        }
                        HStack(spacing: 8.0 * s) {
                            ClassicDrawerGoldButton(title: "Đầy Nộ POW", width: 112.0 * s, height: 26.0 * s, scale: s) {
                                engine.fillTrainingPow()
                                showExitConfirm = false
                            }
                            ClassicDrawerGoldButton(
                                title: engine.trainingBotPassive ? "Bot: Đứng yên" : "Bot: Phản đòn",
                                width: 112.0 * s,
                                height: 26.0 * s,
                                scale: s
                            ) {
                                engine.toggleTrainingBotMode()
                            }
                        }
                    }
                } else {
                    Text("Bạn có chắc muốn quay về sảnh chính không?")
                        .font(.system(size: 9.4 * s, weight: .semibold))
                        .foregroundColor(Color.white)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 12.0 * s) {
                    ClassicDrawerGoldButton(title: "Tiếp tục", width: 96.0 * s, height: 28.0 * s, scale: s) {
                        showExitConfirm = false
                    }
                    ClassicDrawerGoldButton(title: "Về sảnh", width: 96.0 * s, height: 28.0 * s, scale: s) {
                        engine.stop()
                        onExit()
                    }
                }
                .padding(.top, 2.0 * s)
            }
            .padding(16.0 * s)
            .frame(width: 274.0 * s)
            .background(RoundedRectangle(cornerRadius: 10.0 * s).fill(Color(red: 0.05, green: 0.18, blue: 0.30)))
            .overlay(RoundedRectangle(cornerRadius: 10.0 * s).stroke(Color.cyan, lineWidth: 1.6))
        }
    }

    @ViewBuilder
    private func battleResultModal(result: BattleResultSummary, scale s: CGFloat) -> some View {
        ZStack {
            Color.black.opacity(0.68).ignoresSafeArea(.all)
            VStack(spacing: 8.0 * s) {
                Text(result.victory ? "CHIẾN THẮNG!" : "THẤT BẠI")
                    .font(.system(size: 18.0 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(result.victory ? Color(red: 1.0, green: 0.88, blue: 0.22) : Color(red: 1.0, green: 0.38, blue: 0.34))

                Text("\(result.mapName) · \(result.turnsPlayed) lượt")
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(Color.white.opacity(0.85))

                VStack(spacing: 4.0 * s) {
                    resultRow(label: "Sát thương gây ra", value: "\(result.damageDealt)", color: Color.orange, scale: s)
                    resultRow(label: "Hạ gục / Bị hạ", value: "\(result.kills) / \(result.deaths)", color: Color.white, scale: s)
                    resultRow(label: "Thưởng Xu", value: "+\(PlayerInventoryStore.formatCurrency(result.rewardXu))", color: Color.yellow, scale: s)
                    if result.rewardNgoc > 0 {
                        resultRow(label: "Thưởng Ngọc", value: "+\(result.rewardNgoc)", color: Color.cyan, scale: s)
                    }
                    resultRow(label: "Kinh nghiệm", value: "+\(result.rewardExp) EXP", color: Color.green, scale: s)
                    if result.leveledUp {
                        Text("THĂNG QUÂN HÀM: Cấp \(result.newLevel)!")
                            .font(.system(size: 10.0 * s, weight: .heavy))
                            .foregroundColor(Color(red: 0.45, green: 1.0, blue: 0.58))
                            .padding(.top, 2.0 * s)
                    }
                }
                .padding(10.0 * s)
                .background(RoundedRectangle(cornerRadius: 7.0 * s).fill(Color.black.opacity(0.32)))

                ClassicDrawerGoldButton(title: "Về sảnh chính", width: 128.0 * s, height: 30.0 * s, scale: s) {
                    engine.stop()
                    onExit()
                }
                .padding(.top, 4.0 * s)
            }
            .padding(16.0 * s)
            .frame(width: 280.0 * s)
            .background(RoundedRectangle(cornerRadius: 12.0 * s).fill(Color(red: 0.05, green: 0.19, blue: 0.32)))
            .overlay(RoundedRectangle(cornerRadius: 12.0 * s).stroke(result.victory ? Color.yellow : Color.red, lineWidth: 2.0))
        }
    }

    @ViewBuilder
    private func resultRow(label: String, value: String, color: Color, scale s: CGFloat) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 9.0 * s, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.84))
            Spacer()
            Text(value)
                .font(.system(size: 9.6 * s, weight: .heavy, design: .monospaced))
                .foregroundColor(color)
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

                func tileIceLayer(_ imgName: String, bottomY: CGFloat, parallax: CGFloat, scaleMul: CGFloat = 1.0, driftX: CGFloat = 0.0) {
                    guard let img = store.battleImage(named: imgName) else { return }
                    let drawW = img.size.width * x4Scale * scaleMul
                    let drawH = img.size.height * x4Scale * scaleMul
                    guard drawW > 2.0 && drawH > 2.0 else { return }
                    let stepW = max(1.0, drawW - 0.8)
                    let rawOff = (viewMinX * s * parallax + driftX).truncatingRemainder(dividingBy: stepW)
                    let off = rawOff < 0.0 ? rawOff + stepW : rawOff
                    var x = -off
                    if x > 0.0 { x -= stepW }
                    let resolved = context.resolve(Image(uiImage: img))
                    while x < size.width + stepW {
                        context.draw(resolved, in: CGRect(x: x, y: bottomY - drawH, width: drawW + 0.8, height: drawH))
                        x += stepW
                    }
                }

                tileIceLayer("bg_6_4.png", bottomY: waterScreenY - 46.0 * s, parallax: 0.06, scaleMul: 1.18)
                tileIceLayer("bg_6_3.png", bottomY: waterScreenY - 20.0 * s, parallax: 0.14, scaleMul: 1.08)
                tileIceLayer("bg_6_2.png", bottomY: waterScreenY - 10.0 * s, parallax: 0.24, scaleMul: 1.05)
                tileIceLayer("bg_6_1.png", bottomY: waterScreenY + 3.0 * s, parallax: 0.36, scaleMul: 1.00)

                if waterScreenY < size.height {
                    context.fill(
                        Path(CGRect(x: 0.0, y: waterScreenY, width: size.width, height: max(0.0, size.height - waterScreenY))),
                        with: .color(Color(red: 4.0 / 255.0, green: 62.0 / 255.0, blue: 118.0 / 255.0))
                    )
                    let seaH = 31.0 * s * 1.18
                    tileIceLayer("bg_6_0.png", bottomY: waterScreenY + seaH, parallax: 0.46, scaleMul: 1.18, driftX: CGFloat(t * 4.0))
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

            // 4b. Đường tia ngắm màu vàng chuẩn demo
            if engine.showAimGuide && !engine.aimPaths.isEmpty {
                for aim in engine.aimPaths {
                    guard aim.points.count >= 2 else { continue }
                    let lineColor: Color = aim.isSecondary
                        ? Color(red: 1.0, green: 0.58, blue: 0.14).opacity(0.90)
                        : Color(red: 1.0, green: 0.94, blue: 0.20).opacity(0.95)

                    var path = Path()
                    for (idx, pt) in aim.points.enumerated() {
                        let sx = (pt.x - viewMinX) * s
                        let sy = (pt.y - viewMinY) * s
                        if idx == 0 { path.move(to: CGPoint(x: sx, y: sy)) }
                        else { path.addLine(to: CGPoint(x: sx, y: sy)) }
                    }
                    context.stroke(
                        path,
                        with: .color(lineColor),
                        style: StrokeStyle(lineWidth: max(1.4, 1.85 * s), lineCap: .round, dash: aim.isSecondary ? [4.0, 3.0] : [])
                    )

                    if let hp = aim.hitPoint {
                        let hx = (hp.x - viewMinX) * s
                        let hy = (hp.y - viewMinY) * s
                        let boxSz = 7.5 * s
                        let hitRect = CGRect(x: hx - boxSz * 0.5, y: hy - boxSz * 0.5, width: boxSz, height: boxSz)
                        let markCol = (aim.hitFighterName != nil) ? Color(red: 0.30, green: 1.0, blue: 0.42) : Color(red: 1.0, green: 0.92, blue: 0.20)
                        context.stroke(Path(hitRect), with: .color(markCol), lineWidth: max(1.3, 1.6 * s))
                    }
                }
            }

            // 5. Nhân vật + Danh hiệu + Tam giác lượt + Quân hàm + HP + Tên (đúng bố cục demo)
            let charScale = 0.25 * s
            for f in engine.fighters where f.isAlive {
                let fx = (f.x - viewMinX) * s
                let fy = (f.y - viewMinY) * s
                let isActive = (engine.activeFighter?.id == f.id)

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

                // Tên nhân vật ngay trên đầu
                let nameY = fy - 42.0 * s
                let nameColor: Color = f.team == 0
                    ? Color(red: 0.30, green: 0.94, blue: 1.0)
                    : Color(red: 1.0, green: 0.84, blue: 0.26)
                let nameText = Text(f.name)
                    .font(.system(size: 8.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(nameColor)
                let nameShadow = Text(f.name)
                    .font(.system(size: 8.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.black.opacity(0.95))
                context.draw(context.resolve(nameShadow), at: CGPoint(x: fx + 0.8, y: nameY + 0.8), anchor: .center)
                context.draw(context.resolve(nameText), at: CGPoint(x: fx, y: nameY), anchor: .center)

                // Thanh HP chuẩn gốc + Số HP (vd 11.152) + Icon quân hàm bên trái
                let barW: CGFloat = 34.0 * s
                let barH: CGFloat = 4.4 * s
                let barY = nameY - 12.0 * s
                context.fill(
                    Path(CGRect(x: fx - barW * 0.5, y: barY, width: barW, height: barH)),
                    with: .color(Color.black.opacity(0.78))
                )
                let hpSpriteName: String = f.hpRatio > 0.55 ? "hud_lineHP2.png" : (f.hpRatio > 0.25 ? "hud_lineHP1.png" : "hud_lineHP0.png")
                let fillRect = CGRect(x: fx - barW * 0.5 + 0.6, y: barY + 0.6, width: max(0.0, (barW - 1.2) * CGFloat(f.hpRatio)), height: barH - 1.2)
                if let hpImg = store.battleImage(named: hpSpriteName), fillRect.width > 0.5 {
                    context.draw(context.resolve(Image(uiImage: hpImg)), in: fillRect)
                } else {
                    let hpCol = (f.team == 0) ? Color(red: 0.20, green: 0.92, blue: 0.36) : Color(red: 0.96, green: 0.24, blue: 0.22)
                    context.fill(Path(fillRect), with: .color(hpCol))
                }

                let hpFormatted = PlayerInventoryStore.formatCurrency(f.hp)
                let hpLabel = Text(hpFormatted)
                    .font(.system(size: 7.4 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.80, blue: 0.42))
                let hpShadow = Text(hpFormatted)
                    .font(.system(size: 7.4 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.black.opacity(0.95))
                context.draw(context.resolve(hpShadow), at: CGPoint(x: fx + 0.7, y: barY - 5.5 * s + 0.7), anchor: .center)
                context.draw(context.resolve(hpLabel), at: CGPoint(x: fx, y: barY - 5.5 * s), anchor: .center)

                if let rankImg = store.rankIconImage(forIconId: f.rankIconId, nowMs: nowMs) {
                    let rSz = 12.0 * s
                    context.draw(context.resolve(Image(uiImage: rankImg)), in: CGRect(x: fx - barW * 0.5 - rSz - 2.0 * s, y: barY - rSz * 0.65, width: rSz, height: rSz))
                }

                // Danh hiệu CHIẾN BINH + tam giác xanh chỉ lượt trên người đang giữ lượt
                if isActive {
                    let bob = CGFloat(Foundation.sin(t * 7.2)) * 2.2 * s
                    let triY = barY - 14.0 * s + bob
                    var tri = Path()
                    tri.move(to: CGPoint(x: fx - 4.8 * s, y: triY - 5.6 * s))
                    tri.addLine(to: CGPoint(x: fx + 4.8 * s, y: triY - 5.6 * s))
                    tri.addLine(to: CGPoint(x: fx, y: triY))
                    tri.closeSubpath()
                    context.fill(tri, with: .color(Color(red: 0.30, green: 0.68, blue: 1.0)))
                    context.stroke(tri, with: .color(Color.black.opacity(0.88)), lineWidth: 1.0)

                    if f.isPlayer {
                        let badgeW = 48.0 * s
                        let badgeH = 11.5 * s
                        let badgeRect = CGRect(x: fx - badgeW * 0.5, y: triY - 19.0 * s, width: badgeW, height: badgeH)
                        context.fill(Path(roundedRect: badgeRect, cornerRadius: 3.0 * s), with: .color(Color.black.opacity(0.75)))
                        context.stroke(Path(roundedRect: badgeRect, cornerRadius: 3.0 * s), with: .color(Color(red: 1.0, green: 0.84, blue: 0.28)), lineWidth: 1.0)
                        let titleTxt = Text("CHIẾN BINH")
                            .font(.system(size: 6.4 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(red: 1.0, green: 0.96, blue: 0.78))
                        context.draw(context.resolve(titleTxt), at: CGPoint(x: fx, y: badgeRect.midY), anchor: .center)
                    }
                }

                if f.frozenTurns > 0 {
                    let iceRect = CGRect(x: fx - 14.0 * s, y: fy - 34.0 * s, width: 28.0 * s, height: 34.0 * s)
                    context.fill(Path(roundedRect: iceRect, cornerRadius: 5.0 * s), with: .color(Color.cyan.opacity(0.32)))
                    context.stroke(Path(roundedRect: iceRect, cornerRadius: 5.0 * s), with: .color(Color.white.opacity(0.85)), lineWidth: 1.2)
                }
            }

            // 6. Đạn đang bay + vệt khói
            for p in engine.projectiles {
                if p.trail.count >= 2 {
                    for (idx, pt) in p.trail.enumerated() {
                        let frac = Double(idx + 1) / Double(p.trail.count)
                        let r = max(1.2, CGFloat(frac) * (p.isLaserBeam || p.laserInBeamPhase ? 3.2 : 2.8) * s)
                        let tx = (pt.x - viewMinX) * s
                        let ty = (pt.y - viewMinY) * s
                        let trailCol: Color = (p.isLaserBeam || p.laserInBeamPhase)
                            ? Color.cyan.opacity(frac * 0.85)
                            : (p.isCaptainShield
                                ? (idx % 3 == 0
                                    ? Color(red: 0.95, green: 0.22, blue: 0.26).opacity(frac * 0.72)
                                    : Color(red: 0.28, green: 0.72, blue: 1.0).opacity(frac * 0.78))
                                : (p.isDarkOrangeChicken
                                    ? Color(red: 1.0, green: 0.52, blue: 0.14).opacity(frac * 0.65)
                                    : Color.white.opacity(frac * 0.45)))
                        context.fill(
                            Path(ellipseIn: CGRect(x: tx - r, y: ty - r, width: r * 2.0, height: r * 2.0)),
                            with: .color(trailCol)
                        )
                    }
                }

                let px = (p.x - viewMinX) * s
                let py = (p.y - viewMinY) * s
                let bulletImg = resolveBulletSprite(p, store: store)
                let rotRad: Double
                if p.spinsInFlight {
                    rotRad = p.isCaptainShield ? (p.age * 24.0) : (p.age * 14.0)
                } else {
                    let dvx = Double(p.laserInBeamPhase ? p.laserBeamStepX : p.vx)
                    let dvy = Double(p.laserInBeamPhase ? -p.laserBeamStepY : p.vy)
                    rotRad = Foundation.atan2(dvy, dvx)
                }

                if let bImg = bulletImg {
                    let imgScale: CGFloat = p.isCaptainShield ? 0.30 : 0.28
                    let bw = max(p.isCaptainShield ? 18.0 : 10.0, min(28.0, bImg.size.width * imgScale)) * s
                    let bh = max(p.isCaptainShield ? 17.0 : 10.0, min(28.0, bImg.size.height * imgScale)) * s
                    context.drawLayer { layer in
                        layer.translateBy(x: px, y: py)
                        layer.rotate(by: Angle(radians: rotRad))
                        layer.draw(layer.resolve(Image(uiImage: bImg)), in: CGRect(x: -bw * 0.5, y: -bh * 0.5, width: bw, height: bh))
                    }
                } else {
                    let r = 4.5 * s
                    context.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)), with: .color(Color.yellow))
                }
            }

            // 7. Hiệu ứng nổ
            for e in engine.explosions {
                let frac = min(0.999, max(0.0, e.age / max(0.01, e.duration)))
                let ex = (e.x - viewMinX) * s
                let ey = (e.y - viewMinY) * s
                let frames = store.battleEffectFrames(named: e.spriteName, count: e.frameCount)
                if !frames.isEmpty {
                    let idx = min(frames.count - 1, Int(frac * Double(frames.count)))
                    let sz = max(e.radius * 2.6, 46.0) * s
                    context.drawLayer { layer in
                        layer.opacity = max(0.0, 1.0 - frac * 0.35)
                        layer.draw(layer.resolve(Image(uiImage: frames[idx])), in: CGRect(x: ex - sz * 0.5, y: ey - sz * 0.5, width: sz, height: sz))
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

            // 8. Chữ sát thương / hồi máu bay lên
            for ft in engine.floatingTexts {
                let frac = min(1.0, max(0.0, ft.age / ft.duration))
                let tx = (ft.x - viewMinX) * s
                let ty = (ft.y - viewMinY) * s
                let txt = Text(ft.text)
                    .font(.system(size: 11.2 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(ft.color)
                let sh = Text(ft.text)
                    .font(.system(size: 11.2 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.black.opacity(0.92))
                context.drawLayer { layer in
                    layer.opacity = max(0.0, 1.0 - frac)
                    layer.draw(layer.resolve(sh), at: CGPoint(x: tx + 1.0, y: ty + 1.0), anchor: .center)
                    layer.draw(layer.resolve(txt), at: CGPoint(x: tx, y: ty), anchor: .center)
                }
            }
        }
        .allowsHitTesting(false)
    }

    private func resolveBulletSprite(_ p: BattleProjectile, store: Army3AssetStore) -> UIImage? {
        if p.style == .goldenMonkey, let ban = store.bananaProjectileAssets(), !ban.spinFrames.isEmpty {
            let idx = Int(p.age * 18.0) % ban.spinFrames.count
            return ban.spinFrames[idx]
        }
        return store.battleImage(named: p.spriteName)
    }
}

// MARK: - 4. Hold-to-Act Gesture Helper (iOS 16+)

private struct BattleHoldButton<Content: View>: View {
    let isEnabled: Bool
    let onPress: () -> Void
    let onRelease: () -> Void
    let content: (Bool) -> Content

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
