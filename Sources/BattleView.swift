import SwiftUI
import UIKit

// MARK: - 1. Bảng Chọn Bản Đồ Luyện Tập (2 map thường chuẩn gốc: Cây cầu băng & Hang đá 2)

struct BattleMatchSetupModal: View {
    let mode: BattleModeKind
    let onLaunch: (BattleLaunchRequest) -> Void
    let onClose: () -> Void

    @State private var selectedMapId: Int = 11 // Mặc định Cây cầu băng (#11)
    @State private var selectedDifficulty: BattleDifficulty = .easy

    private let headerNavy = Color(red: 0.0 / 255.0, green: 64.0 / 255.0, blue: 114.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let panelBg = Color(red: 14.0 / 255.0, green: 52.0 / 255.0, blue: 80.0 / 255.0)
    private let cardBg = Color(red: 25.0 / 255.0, green: 74.0 / 255.0, blue: 108.0 / 255.0)
    private let goldYellow = Color(red: 1.0, green: 0.90, blue: 0.25)

    private var trainingMaps: [BattleMapDef] {
        let all = Army3AssetStore.shared.battleMaps
        let picked = all.filter { $0.id == 11 || $0.id == 37 }
        if !picked.isEmpty { return picked }
        return Array(all.prefix(2))
    }

    var body: some View {
        let maps = trainingMaps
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
                        Text("LUYỆN TẬP · MOBI ARMY 3")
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
                        Text("Chọn 1 trong 2 bản đồ chiến đấu chuẩn gốc (vật lý gió 2D · tia ngắm đạn rơi)")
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
                            Text("Phiến quân:")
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
                            ClassicDrawerGoldButton(title: "Vào luyện tập!", width: 138.0 * s, height: 30.0 * s, scale: s) {
                                onLaunch(BattleLaunchRequest(mode: .training, mapId: selectedMapId, difficulty: selectedDifficulty))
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
        let desc = (map.id == 11) ? "Bản đồ tuyết · Cầu băng 2 tầng" : "Bản đồ đá cổ · Địa hình hang sâu"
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

// MARK: - 2. Màn Chiến Đấu & Luyện Tập Mobi Army 3 Chuẩn HUD Gốc

struct ArmyBattleView: View {
    let request: BattleLaunchRequest
    let playerName: String
    @ObservedObject var inventory: PlayerInventoryStore
    let onExit: () -> Void

    @StateObject private var engine: ArmyBattleEngine
    @State private var showExitConfirm: Bool = false
    @State private var activeDpadDir: Int = 0 // 0=none, 1=U, 2=D, 3=L, 4=R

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
            let s = min(max(size.height / 390.0, 0.78), 1.30)
            let leadPad = max(proxy.safeAreaInsets.leading + 8.0, 14.0 * s)
            let trailPad = max(proxy.safeAreaInsets.trailing + 8.0, 14.0 * s)
            let bottomPad = max(proxy.safeAreaInsets.bottom + 4.0, 8.0 * s)

            let mapW = CGFloat(engine.mapDef.width)
            let mapH = CGFloat(engine.mapDef.height)
            let fitZoom = min(size.width / max(1.0, mapW), size.height / max(1.0, mapH))
            let normalZoom = max(size.height / 305.0, 0.98)
            let worldScale = engine.cameraZoomedOut ? max(fitZoom, 0.58) : normalZoom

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

                battleTopHUD(scale: s, leadPad: leadPad, trailPad: trailPad)

                if engine.battleResult == nil {
                    battleBottomControls(scale: s, leadPad: leadPad, trailPad: trailPad, bottomPad: bottomPad)
                }

                if showExitConfirm {
                    exitConfirmModal(scale: s)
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

    // MARK: - Top HUD Chuẩn Gốc (12+ · Cờ Đến lượt bạn · La bàn gió 2D · Camera/Menu · Bảng CTB)

    @ViewBuilder
    private func battleTopHUD(scale s: CGFloat, leadPad: CGFloat, trailPad: CGFloat) -> some View {
        let store = Army3AssetStore.shared
        VStack(spacing: 0.0) {
            HStack(alignment: .top, spacing: 6.0 * s) {
                // Trái: Nhãn 12+ + Cờ vàng "Đến lượt bạn"
                VStack(alignment: .leading, spacing: 4.0 * s) {
                    if let badge12 = store.battleImage(named: "hud_12plus.png") {
                        Image(uiImage: badge12)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 22.0 * s, height: 22.0 * s)
                    }
                    if engine.showTurnFlagBanner {
                        HStack(spacing: 4.0 * s) {
                            if let turnImg = store.battleImage(named: "hud_turn.png") {
                                Image(uiImage: turnImg)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(height: 15.0 * s)
                            }
                            Text("Đến lượt bạn")
                                .font(.system(size: 9.6 * s, weight: .heavy))
                                .foregroundColor(Color(red: 0.14, green: 0.08, blue: 0.0))
                        }
                        .padding(.horizontal, 8.0 * s)
                        .padding(.vertical, 3.0 * s)
                        .background(
                            RoundedRectangle(cornerRadius: 4.0 * s)
                                .fill(Color(red: 1.0, green: 0.86, blue: 0.22))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 4.0 * s)
                                .stroke(Color(red: 0.48, green: 0.26, blue: 0.02), lineWidth: 1.1)
                        )
                        .transition(.opacity)
                    }
                }
                .frame(minWidth: 96.0 * s, alignment: .leading)

                Spacer(minLength: 4.0 * s)

                // Giữa: La bàn gió 2D chuẩn gốc (wind0 + mũi tên wind2 xoay + góc gió / lực gió)
                battleWindCompass(scale: s)

                Spacer(minLength: 4.0 * s)

                // Phải: Nút Camera + Nút Menu + Danh sách CTB nạp đạn
                VStack(alignment: .trailing, spacing: 4.0 * s) {
                    HStack(spacing: 5.0 * s) {
                        Button(action: { engine.toggleCameraZoom() }) {
                            ZStack {
                                if let camImg = store.battleImage(named: "hud_iconcam.png") {
                                    Image(uiImage: camImg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 24.0 * s, height: 20.0 * s)
                                } else {
                                    Image(systemName: engine.cameraZoomedOut ? "minus.magnifyingglass" : "plus.magnifyingglass")
                                        .font(.system(size: 11.0 * s, weight: .bold))
                                        .foregroundColor(Color.white)
                                }
                            }
                            .padding(3.5 * s)
                            .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(engine.cameraZoomedOut ? Color.cyan.opacity(0.45) : Color.black.opacity(0.45)))
                            .overlay(RoundedRectangle(cornerRadius: 5.0 * s).stroke(Color.white.opacity(0.4), lineWidth: 0.8))
                        }
                        .buttonStyle(.plain)

                        Button(action: { showExitConfirm = true }) {
                            ZStack {
                                if let menuImg = store.battleImage(named: "hud_iconmenu.png") {
                                    Image(uiImage: menuImg)
                                        .resizable()
                                        .scaledToFit()
                                        .frame(width: 20.0 * s, height: 18.0 * s)
                                } else {
                                    Image(systemName: "line.3.horizontal")
                                        .font(.system(size: 11.0 * s, weight: .bold))
                                        .foregroundColor(Color.white)
                                }
                            }
                            .padding(4.5 * s)
                            .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(Color.black.opacity(0.50)))
                            .overlay(RoundedRectangle(cornerRadius: 5.0 * s).stroke(Color.white.opacity(0.4), lineWidth: 0.8))
                        }
                        .buttonStyle(.plain)
                    }

                    // Hàng chờ CTB nạp đạn giống hệt góc phải video gốc
                    VStack(alignment: .trailing, spacing: 2.0 * s) {
                        let sortedAlive = engine.fighters.filter { $0.isAlive }.sorted(by: { $0.reloadClock < $1.reloadClock })
                        ForEach(sortedAlive) { f in
                            let isCur = (engine.activeFighter?.id == f.id)
                            HStack(spacing: 4.0 * s) {
                                Text(isCur ? "▸ \(f.name):" : "\(f.name):")
                                    .font(.system(size: 8.6 * s, weight: .heavy))
                                    .foregroundColor(f.team == 0 ? Color(red: 0.56, green: 0.96, blue: 1.0) : Color(red: 1.0, green: 0.52, blue: 0.44))
                                Text("\(f.reloadClock)")
                                    .font(.system(size: 8.8 * s, weight: .heavy, design: .monospaced))
                                    .foregroundColor(isCur ? Color.yellow : Color.white)
                            }
                            .padding(.horizontal, 6.0 * s)
                            .padding(.vertical, 1.8 * s)
                            .background(RoundedRectangle(cornerRadius: 4.0 * s).fill(Color.black.opacity(isCur ? 0.65 : 0.42)))
                        }
                    }
                }
                .frame(minWidth: 96.0 * s, alignment: .trailing)
            }
            .padding(.leading, leadPad)
            .padding(.trailing, trailPad)
            .padding(.top, 5.0 * s)

            Spacer()
        }
    }

    @ViewBuilder
    private func battleWindCompass(scale s: CGFloat) -> some View {
        let store = Army3AssetStore.shared
        let compassW = 104.0 * s
        let compassH = 44.0 * s
        ZStack {
            if let frameImg = store.battleImage(named: "hud_wind0.png") {
                Image(uiImage: frameImg)
                    .resizable()
                    .scaledToFit()
                    .frame(width: compassW, height: compassH)
            } else {
                Capsule()
                    .fill(Color(red: 0.04, green: 0.16, blue: 0.28).opacity(0.88))
                    .frame(width: compassW, height: 32.0 * s)
            }

            HStack(spacing: 0.0) {
                Text("\(engine.windPower)")
                    .font(.system(size: 10.2 * s, weight: .heavy, design: .monospaced))
                    .foregroundColor(engine.windFreezeTurns > 0 ? Color.cyan : Color(red: 1.0, green: 0.90, blue: 0.25))
                    .frame(width: 32.0 * s, alignment: .center)

                ZStack {
                    if let arrowImg = store.battleImage(named: "hud_wind2.png") {
                        Image(uiImage: arrowImg)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 18.0 * s, height: 18.0 * s)
                            .rotationEffect(.degrees(Double(-engine.windAngleDeg)))
                            .opacity(engine.windPower == 0 ? 0.30 : 1.0)
                    } else if let dotImg = store.battleImage(named: "hud_wind3.png") {
                        Image(uiImage: dotImg)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 10.0 * s, height: 10.0 * s)
                    }
                }
                .frame(width: 32.0 * s, height: 32.0 * s)

                Text("\(engine.windAngleDeg)°")
                    .font(.system(size: 9.2 * s, weight: .heavy, design: .monospaced))
                    .foregroundColor(Color.white)
                    .frame(width: 34.0 * s, alignment: .center)
            }
            .offset(y: -1.5 * s)
        }
    }

    // MARK: - Bottom Combat Controls Chuẩn Video Gốc

    @ViewBuilder
    private func battleBottomControls(scale s: CGFloat, leadPad: CGFloat, trailPad: CGFloat, bottomPad: CGFloat) -> some View {
        let store = Army3AssetStore.shared
        let curPlayer = engine.fighters.first(where: { $0.isPlayer })
        let canAct = engine.isPlayerTurnInteractive
        let aimDeg = Int((curPlayer?.aimAngleDeg ?? 35.0).rounded())
        let moveRatio = max(0.0, min(1.0, (curPlayer?.moveLeftPx ?? 0.0) / max(1.0, curPlayer?.maxMovePx ?? 60.0)))
        let powPct = Int((curPlayer?.powMeter ?? 0.0).rounded())
        let powReady = (curPlayer?.powMeter ?? 0.0) >= 100.0
        let powArmed = curPlayer?.powArmed ?? false
        let usesForce2 = curPlayer?.ballistics.usesForce2 ?? false
        let canMidFlightF2 = !engine.projectiles.isEmpty && engine.projectiles.contains(where: { ($0.isChickenPrimary || $0.isAxePrimary) && !$0.spawnedSecondary })

        VStack(spacing: 4.0 * s) {
            Spacer()

            HStack(alignment: .bottom, spacing: 8.0 * s) {
                // Cụm trái: D-Pad 4 hướng gốc (hud_dpad) với số góc bắn ngay chính giữa tâm!
                authenticBattleDPad(scale: s, aimDeg: aimDeg, enabled: canAct)

                // Cụm giữa: Dải vật phẩm + nút Tia ngắm / Lực 2 + Thanh thể lực + Thanh lực 30 vạch
                VStack(spacing: 4.0 * s) {
                    HStack(spacing: 5.0 * s) {
                        // Ô Ba lô vật phẩm dùng hud_box0.png gốc
                        ForEach(engine.itemSlots) { slot in
                            Button(action: { engine.useBaloItem(slotId: slot.id) }) {
                                ZStack {
                                    if let boxImg = store.battleImage(named: "hud_box0.png") {
                                        Image(uiImage: boxImg)
                                            .resizable()
                                            .scaledToFit()
                                            .opacity(slot.used ? 0.35 : 0.95)
                                    } else {
                                        RoundedRectangle(cornerRadius: 5.0 * s)
                                            .fill(Color(red: 0.08, green: 0.28, blue: 0.46).opacity(0.90))
                                    }
                                    AuthenticScaledItemIcon(iconId: slot.iconId, isGun: false, scale: s * 0.78)
                                        .opacity(slot.used ? 0.25 : 1.0)
                                }
                                .frame(width: 29.0 * s, height: 29.0 * s)
                            }
                            .buttonStyle(.plain)
                            .disabled(!canAct || slot.used)
                        }

                        // Nút bật/tắt Tia ngắm quỹ đạo (tính từ công thức chuẩn gốc)
                        Button(action: { engine.toggleAimGuide() }) {
                            Text(engine.showAimGuide ? "Tia: Bật" : "Tia: Tắt")
                                .font(.system(size: 8.0 * s, weight: .heavy))
                                .foregroundColor(engine.showAimGuide ? Color(red: 0.16, green: 0.08, blue: 0.0) : Color.white)
                                .padding(.horizontal, 7.0 * s)
                                .padding(.vertical, 4.0 * s)
                                .background(
                                    Capsule().fill(engine.showAimGuide ? Color(red: 1.0, green: 0.88, blue: 0.22) : Color.black.opacity(0.52))
                                )
                                .overlay(Capsule().stroke(Color.white.opacity(0.45), lineWidth: 0.8))
                        }
                        .buttonStyle(.plain)

                        // Chỉnh nhanh Lực 2 nếu đang cầm Súng Gà / Rìu
                        if usesForce2 {
                            HStack(spacing: 3.0 * s) {
                                Button(action: { engine.force2TickValue = max(4, engine.force2TickValue - 1); engine.recomputeAimPreview() }) {
                                    Text("-")
                                        .font(.system(size: 9.0 * s, weight: .heavy))
                                        .foregroundColor(Color.white)
                                        .frame(width: 17.0 * s, height: 17.0 * s)
                                        .background(Circle().fill(Color.black.opacity(0.6)))
                                }
                                .buttonStyle(.plain)
                                Text("L2:\(engine.force2TickValue)")
                                    .font(.system(size: 8.0 * s, weight: .heavy, design: .monospaced))
                                    .foregroundColor(Color.yellow)
                                Button(action: { engine.force2TickValue = min(26, engine.force2TickValue + 1); engine.recomputeAimPreview() }) {
                                    Text("+")
                                        .font(.system(size: 9.0 * s, weight: .heavy))
                                        .foregroundColor(Color.white)
                                        .frame(width: 17.0 * s, height: 17.0 * s)
                                        .background(Circle().fill(Color.black.opacity(0.6)))
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 5.0 * s)
                            .padding(.vertical, 2.0 * s)
                            .background(Capsule().fill(Color.black.opacity(0.45)))
                        }

                        if !engine.aimHitLabel.isEmpty && engine.showAimGuide {
                            Text(engine.aimHitLabel)
                                .font(.system(size: 8.2 * s, weight: .heavy))
                                .foregroundColor(Color(red: 0.45, green: 1.0, blue: 0.52))
                                .padding(.horizontal, 6.0 * s)
                                .padding(.vertical, 3.0 * s)
                                .background(Capsule().fill(Color.black.opacity(0.60)))
                        }
                    }

                    // Thanh thể lực di chuyển
                    GeometryReader { g in
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 3.0 * s)
                                .fill(Color.black.opacity(0.62))
                            RoundedRectangle(cornerRadius: 2.5 * s)
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.24, green: 0.90, blue: 0.42), Color(red: 0.10, green: 0.65, blue: 0.28)],
                                        startPoint: .top, endPoint: .bottom
                                    )
                                )
                                .frame(width: max(0.0, (g.size.width - 2.0) * moveRatio))
                                .padding(1.0)
                        }
                        .overlay(RoundedRectangle(cornerRadius: 3.0 * s).stroke(Color.white.opacity(0.45), lineWidth: 0.8))
                    }
                    .frame(height: 6.5 * s)

                    // Thanh lực 30 vạch chuẩn gốc (kèm vạch nhớ phát trước + số 0/30)
                    HStack(spacing: 5.0 * s) {
                        ZStack {
                            if let angImg = store.battleImage(named: "hud_angle0.png") {
                                Image(uiImage: angImg)
                                    .resizable()
                                    .scaledToFit()
                            } else {
                                Circle().fill(Color.black.opacity(0.65))
                            }
                            Text("\(aimDeg)°")
                                .font(.system(size: 8.4 * s, weight: .heavy, design: .monospaced))
                                .foregroundColor(Color.yellow)
                        }
                        .frame(width: 24.0 * s, height: 24.0 * s)

                        GeometryReader { g in
                            let bw = g.size.width
                            let bh = g.size.height
                            let fillW = max(0.0, (bw - 2.0) * engine.chargePower)
                            let lastP = curPlayer?.lastShotPower ?? 0.0
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 4.5 * s)
                                    .fill(Color(red: 0.08, green: 0.10, blue: 0.14).opacity(0.86))

                                RoundedRectangle(cornerRadius: 3.5 * s)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(red: 1.0, green: 0.90, blue: 0.18), Color(red: 1.0, green: 0.44, blue: 0.08), Color(red: 0.92, green: 0.12, blue: 0.10)],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: fillW)
                                    .padding(1.0)

                                // 3 vạch chia chuẩn 10 / 20 / 30 lực
                                HStack(spacing: 0.0) {
                                    ForEach(1..<3, id: \.self) { _ in
                                        Spacer()
                                        Rectangle()
                                            .fill(Color.white.opacity(0.45))
                                            .frame(width: 1.0, height: bh)
                                    }
                                    Spacer()
                                }

                                // Vạch nhớ lực phát bắn trước màu trắng-vàng nổi bật
                                if lastP > 0.01 {
                                    Rectangle()
                                        .fill(Color.white)
                                        .frame(width: 2.4, height: bh + 2.0)
                                        .offset(x: max(0.0, (bw - 3.0) * lastP))
                                }

                                HStack {
                                    Spacer()
                                    let shownForce = engine.isChargingShot ? engine.currentForceInt : (curPlayer?.lastShotForceInt ?? 0)
                                    Text("\(shownForce)/30")
                                        .font(.system(size: 8.6 * s, weight: .heavy, design: .monospaced))
                                        .foregroundColor(Color.white)
                                        .shadow(color: .black, radius: 1.2)
                                        .padding(.trailing, 5.0 * s)
                                }
                            }
                            .overlay(
                                RoundedRectangle(cornerRadius: 4.5 * s)
                                    .stroke(Color(red: 0.95, green: 0.80, blue: 0.30), lineWidth: 1.2)
                            )
                        }
                        .frame(height: 18.0 * s)
                    }
                }
                .frame(maxWidth: 320.0 * s)

                // Cụm phải: POW + Skip + Nút Bắn tròn vàng gốc (hud_shotB)
                VStack(alignment: .trailing, spacing: 5.0 * s) {
                    HStack(spacing: 6.0 * s) {
                        Button(action: { engine.togglePow() }) {
                            ZStack {
                                if let skillImg = store.battleImage(named: powArmed ? "hud_skill2.png" : "hud_skill.png") {
                                    Image(uiImage: skillImg)
                                        .resizable()
                                        .scaledToFit()
                                        .opacity(powReady ? 1.0 : 0.48)
                                } else {
                                    Circle().fill(powArmed ? Color.orange : Color.black.opacity(0.6))
                                }
                                Text(powReady ? "POW" : "\(powPct)%")
                                    .font(.system(size: 7.4 * s, weight: .heavy))
                                    .foregroundColor(Color.white)
                                    .shadow(color: .black, radius: 1.0)
                            }
                            .frame(width: 31.0 * s, height: 31.0 * s)
                            .overlay(
                                Circle().stroke(powArmed ? Color.yellow : Color.clear, lineWidth: 1.8)
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(!canAct || !powReady)

                        Button(action: { engine.skipCurrentTurn() }) {
                            ZStack {
                                if let skipImg = store.battleImage(named: "hud_skip.png") {
                                    Image(uiImage: skipImg)
                                        .resizable()
                                        .scaledToFit()
                                } else {
                                    Circle().fill(Color.black.opacity(0.6))
                                    Text("Bỏ").font(.system(size: 8.0 * s, weight: .bold)).foregroundColor(.white)
                                }
                            }
                            .frame(width: 31.0 * s, height: 31.0 * s)
                            .opacity(canAct ? 1.0 : 0.45)
                        }
                        .buttonStyle(.plain)
                        .disabled(!canAct)
                    }

                    // Nút Bắn tròn vàng gốc (giữ kéo lực -> thả bắn; bấm khi đạn Gà/Rìu đang bay -> kích Lực 2!)
                    BattleHoldButton(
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
                            if let shotImg = store.battleImage(named: isDown ? "hud_shot.png" : "hud_shotB.png")
                                ?? store.battleImage(named: "hud_shotB.png")
                                ?? store.battleImage(named: "hud_shot.png") {
                                Image(uiImage: shotImg)
                                    .resizable()
                                    .scaledToFit()
                            } else {
                                Circle().fill(Color.orange)
                            }
                            if canMidFlightF2 {
                                Text("LỰC 2")
                                    .font(.system(size: 9.2 * s, weight: .heavy))
                                    .foregroundColor(Color.white)
                                    .shadow(color: .black, radius: 1.5)
                            }
                        }
                        .frame(width: 66.0 * s, height: 66.0 * s)
                        .scaleEffect(isDown ? 0.93 : 1.0)
                        .opacity((canAct || canMidFlightF2) ? 1.0 : 0.48)
                    }
                    .disabled(!canAct && !canMidFlightF2)
                }
            }
            .padding(.leading, leadPad)
            .padding(.trailing, trailPad)
            .padding(.bottom, bottomPad)
        }
    }

    @ViewBuilder
    private func authenticBattleDPad(scale s: CGFloat, aimDeg: Int, enabled: Bool) -> some View {
        let store = Army3AssetStore.shared
        let padSize = 104.0 * s
        let hitBtn = 34.0 * s
        let dpadImgName: String = {
            switch activeDpadDir {
            case 1: return "hud_dpad_u.png"
            case 2: return "hud_dpad_d.png"
            case 3: return "hud_dpad_l.png"
            case 4: return "hud_dpad_r.png"
            default: return "hud_dpad.png"
            }
        }()

        ZStack {
            if let img = store.battleImage(named: dpadImgName) ?? store.battleImage(named: "hud_dpad.png") {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(width: padSize, height: padSize)
            } else {
                Circle()
                    .fill(Color.black.opacity(0.45))
                    .frame(width: padSize, height: padSize)
            }

            // Số góc bắn nằm ngay chính giữa tâm D-Pad chuẩn 100% video gốc!
            Text("\(aimDeg)")
                .font(.system(size: 13.0 * s, weight: .heavy, design: .rounded))
                .foregroundColor(Color.white)
                .shadow(color: Color.black.opacity(0.95), radius: 1.5)
                .allowsHitTesting(false)

            // 4 vùng chạm độc lập (Lên/Xuống chỉnh góc · Trái/Phải đi bộ)
            VStack(spacing: 0.0) {
                BattleHoldButton(
                    onPress: { activeDpadDir = 1; engine.stepAngle(delta: 1); engine.angleInputDir = 1 },
                    onRelease: { if activeDpadDir == 1 { activeDpadDir = 0 }; engine.angleInputDir = 0 }
                ) { _ in
                    Color.clear.frame(width: hitBtn, height: hitBtn)
                }

                HStack(spacing: hitBtn * 0.9) {
                    BattleHoldButton(
                        onPress: { activeDpadDir = 3; engine.moveInputDir = -1 },
                        onRelease: { if activeDpadDir == 3 { activeDpadDir = 0 }; engine.moveInputDir = 0 }
                    ) { _ in
                        Color.clear.frame(width: hitBtn, height: hitBtn)
                    }

                    BattleHoldButton(
                        onPress: { activeDpadDir = 4; engine.moveInputDir = 1 },
                        onRelease: { if activeDpadDir == 4 { activeDpadDir = 0 }; engine.moveInputDir = 0 }
                    ) { _ in
                        Color.clear.frame(width: hitBtn, height: hitBtn)
                    }
                }

                BattleHoldButton(
                    onPress: { activeDpadDir = 2; engine.stepAngle(delta: -1); engine.angleInputDir = -1 },
                    onRelease: { if activeDpadDir == 2 { activeDpadDir = 0 }; engine.angleInputDir = 0 }
                ) { _ in
                    Color.clear.frame(width: hitBtn, height: hitBtn)
                }
            }
        }
        .frame(width: padSize, height: padSize)
        .opacity(enabled ? 1.0 : 0.45)
        .allowsHitTesting(enabled)
    }

    // MARK: - Exit Confirm & Result Modals

    @ViewBuilder
    private func exitConfirmModal(scale s: CGFloat) -> some View {
        ZStack {
            Color.black.opacity(0.62).ignoresSafeArea(.all)
            VStack(spacing: 10.0 * s) {
                Text("Rời khu luyện tập?")
                    .font(.system(size: 13.0 * s, weight: .heavy))
                    .foregroundColor(Color.yellow)
                Text("Bạn có chắc muốn quay về sảnh chính không?")
                    .font(.system(size: 9.4 * s, weight: .semibold))
                    .foregroundColor(Color.white)
                    .multilineTextAlignment(.center)
                HStack(spacing: 12.0 * s) {
                    ClassicDrawerGoldButton(title: "Tiếp tục", width: 88.0 * s, height: 28.0 * s, scale: s) {
                        showExitConfirm = false
                    }
                    ClassicDrawerGoldButton(title: "Về sảnh", width: 88.0 * s, height: 28.0 * s, scale: s) {
                        engine.stop()
                        onExit()
                    }
                }
            }
            .padding(16.0 * s)
            .frame(width: 260.0 * s)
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

// MARK: - 3. Battle World Canvas (Hậu cảnh · Địa hình · Tia ngắm vàng · Nhân vật · Đạn · Nổ)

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
            let bgId = engine.mapDef.bgId
            let mapW = CGFloat(engine.mapDef.width)
            let mapH = CGFloat(engine.mapDef.height)

            // 1. Hậu cảnh bản đồ chuẩn gốc (5 lớp nguyên bản b64..b60 + tuyết rơi cho Cầu băng bgId = 6)
            let waterScreenY = (engine.waterY - viewMinY) * s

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

                // Tầng 1: Trời tuyết & mây mù xa (b64)
                tileIceLayer("bg_6_4.png", bottomY: waterScreenY - 58.0 * s, parallax: 0.06, scaleMul: 1.55)
                // Tầng 2: Dãy đỉnh núi tuyết xa (b63)
                tileIceLayer("bg_6_3.png", bottomY: waterScreenY - 22.0 * s, parallax: 0.14, scaleMul: 1.25)
                // Tầng 3: Rặng núi băng trung cảnh (b62)
                tileIceLayer("bg_6_2.png", bottomY: waterScreenY - 12.0 * s, parallax: 0.24, scaleMul: 1.18)
                // Tầng 4: Tảng đá băng nhọn sát mặt nước (b61)
                tileIceLayer("bg_6_1.png", bottomY: waterScreenY + 3.0 * s, parallax: 0.36, scaleMul: 1.04)

                // Tầng 5: Biển băng xanh thẫm + tảng băng trôi nổi (b60)
                if waterScreenY < size.height {
                    context.fill(
                        Path(CGRect(x: 0.0, y: waterScreenY, width: size.width, height: max(0.0, size.height - waterScreenY))),
                        with: .color(Color(red: 0.0 / 255.0, green: 66.0 / 255.0, blue: 120.0 / 255.0))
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

            // 2. Địa hình phá đất thật (2x sắc nét)
            if let terrImg = engine.terrain.renderedImage {
                let rect = CGRect(
                    x: -viewMinX * s,
                    y: -viewMinY * s,
                    width: mapW * s,
                    height: mapH * s
                )
                context.draw(context.resolve(Image(uiImage: terrImg)), in: rect)
            }

            // 3. Mặt nước gốc đáy map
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

            // 3b. Tuyết rơi gốc (eff_tuyet1..3) trên bản đồ Cầu băng bgId = 6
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

            // 4. Đường chỉ vàng tính quỹ đạo đạn rơi (từ công thức chuẩn gốc & mod ipa.zip!)
            if engine.showAimGuide && !engine.aimPaths.isEmpty {
                for aim in engine.aimPaths {
                    guard aim.points.count >= 2 else { continue }
                    let lineColor: Color = aim.isSecondary
                        ? Color(red: 1.0, green: 0.58, blue: 0.14).opacity(0.88)
                        : Color(red: 1.0, green: 0.94, blue: 0.24).opacity(0.92)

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
                        style: StrokeStyle(lineWidth: max(1.4, 1.8 * s), lineCap: .round, dash: aim.isSecondary ? [4.0, 3.0] : [])
                    )

                    if let hp = aim.hitPoint {
                        let hx = (hp.x - viewMinX) * s
                        let hy = (hp.y - viewMinY) * s
                        let boxSz = 8.0 * s
                        let hitRect = CGRect(x: hx - boxSz * 0.5, y: hy - boxSz * 0.5, width: boxSz, height: boxSz)
                        let markCol = (aim.hitFighterName != nil) ? Color(red: 0.30, green: 1.0, blue: 0.42) : Color(red: 1.0, green: 0.92, blue: 0.20)
                        context.stroke(Path(hitRect), with: .color(markCol), lineWidth: max(1.4, 1.8 * s))
                        context.fill(Path(ellipseIn: CGRect(x: hx - 2.0 * s, y: hy - 2.0 * s, width: 4.0 * s, height: 4.0 * s)), with: .color(markCol))
                    }
                }
            }

            // 5. Nhân vật & Thanh máu chuẩn gốc (HP% + lineHP + tên + mũi tên lượt)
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

                // Thanh HP chuẩn gốc + % máu + tên nhân vật trên đầu
                let barW: CGFloat = 34.0 * s
                let barH: CGFloat = 4.6 * s
                let barY = fy - 42.0 * s
                context.fill(
                    Path(CGRect(x: fx - barW * 0.5, y: barY, width: barW, height: barH)),
                    with: .color(Color.black.opacity(0.75))
                )
                let hpCol = (f.team == 0) ? Color(red: 0.20, green: 0.92, blue: 0.36) : Color(red: 0.96, green: 0.24, blue: 0.22)
                context.fill(
                    Path(CGRect(x: fx - barW * 0.5 + 0.8, y: barY + 0.8, width: max(0.0, (barW - 1.6) * CGFloat(f.hpRatio)), height: barH - 1.6)),
                    with: .color(hpCol)
                )

                let pctInt = max(0, min(100, Int((f.hpRatio * 100.0).rounded())))
                let pctText = Text("\(pctInt)%")
                    .font(.system(size: 7.4 * s, weight: .heavy, design: .monospaced))
                    .foregroundColor(Color.white)
                context.draw(context.resolve(pctText), at: CGPoint(x: fx, y: barY - 6.0 * s), anchor: .center)

                let nameText = Text(f.name)
                    .font(.system(size: 8.4 * s, weight: .heavy))
                    .foregroundColor(f.team == 0 ? Color(red: 0.56, green: 0.96, blue: 1.0) : Color(red: 1.0, green: 0.56, blue: 0.48))
                let nameShadow = Text(f.name)
                    .font(.system(size: 8.4 * s, weight: .heavy))
                    .foregroundColor(Color.black.opacity(0.92))
                context.draw(context.resolve(nameShadow), at: CGPoint(x: fx + 0.9, y: fy + 9.0 * s), anchor: .center)
                context.draw(context.resolve(nameText), at: CGPoint(x: fx, y: fy + 8.2 * s), anchor: .center)

                // Mũi tên vàng nhấp nhô trên đầu người đang giữ lượt
                if isActive {
                    let bob = CGFloat(Foundation.sin(t * 7.5)) * 2.5 * s
                    let ay = barY - 15.0 * s + bob
                    var tri = Path()
                    tri.move(to: CGPoint(x: fx - 5.0 * s, y: ay - 6.0 * s))
                    tri.addLine(to: CGPoint(x: fx + 5.0 * s, y: ay - 6.0 * s))
                    tri.addLine(to: CGPoint(x: fx, y: ay))
                    tri.closeSubpath()
                    context.fill(tri, with: .color(Color.yellow))
                    context.stroke(tri, with: .color(Color.black.opacity(0.85)), lineWidth: 1.0)
                }

                // Khối băng khi bị đóng băng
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
                            : (p.isDarkOrangeChicken
                                ? Color(red: 1.0, green: 0.52, blue: 0.14).opacity(frac * 0.65)
                                : Color.white.opacity(frac * 0.45))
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
                    rotRad = p.age * 14.0
                } else {
                    let dvx = Double(p.laserInBeamPhase ? p.laserBeamStepX : p.vx)
                    let dvy = Double(p.laserInBeamPhase ? -p.laserBeamStepY : p.vy)
                    rotRad = Foundation.atan2(dvy, dvx)
                }

                if let bImg = bulletImg {
                    let bw = max(10.0, min(28.0, bImg.size.width * 0.28)) * s
                    let bh = max(10.0, min(28.0, bImg.size.height * 0.28)) * s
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

            // 7. Hiệu ứng nổ & lông gà / sét cam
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
    }
}
