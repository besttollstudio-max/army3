import SwiftUI
import UIKit

// MARK: - 1. Bảng Chọn Bản Đồ & Độ Khó Chiến Đấu (từ NPC Đội trưởng -> Chiến đấu 1v1 / Đấu đội 2v2)

struct BattleMatchSetupModal: View {
    let mode: BattleModeKind
    let onLaunch: (BattleLaunchRequest) -> Void
    let onClose: () -> Void

    @State private var selectedMapId: Int? = nil // nil = Ngẫu nhiên
    @State private var selectedDifficulty: BattleDifficulty = .normal

    private let headerNavy = Color(red: 0.0 / 255.0, green: 64.0 / 255.0, blue: 114.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let panelBg = Color(red: 14.0 / 255.0, green: 52.0 / 255.0, blue: 80.0 / 255.0)
    private let cardBg = Color(red: 25.0 / 255.0, green: 74.0 / 255.0, blue: 108.0 / 255.0)
    private let goldYellow = Color(red: 1.0, green: 0.90, blue: 0.25)

    var body: some View {
        let maps = Army3AssetStore.shared.battleMaps
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let w = min(proxy.size.width * 0.84, 520.0 * s)
            let h = min(proxy.size.height * 0.86, 326.0 * s)

            ZStack {
                Color.black.opacity(0.60)
                    .ignoresSafeArea(.all)
                    .onTapGesture { onClose() }

                VStack(spacing: 0.0) {
                    HStack {
                        Text(mode.title.uppercased())
                            .font(.system(size: 12.5 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(goldYellow)
                        Spacer()
                        ClassicDrawerGoldButton(title: "Đóng", width: 52.0 * s, height: 22.0 * s, scale: s) {
                            onClose()
                        }
                    }
                    .padding(.horizontal, 12.0 * s)
                    .frame(height: 36.0 * s)
                    .background(headerNavy)

                    HStack {
                        Text("Chọn độ khó Bot & bản đồ gốc (phá đất thật · gió đổi từng lượt)")
                            .font(.system(size: 8.8 * s, weight: .bold))
                            .foregroundColor(Color.white)
                        Spacer()
                    }
                    .padding(.horizontal, 12.0 * s)
                    .frame(height: 22.0 * s)
                    .background(subBarCyan)

                    VStack(spacing: 8.0 * s) {
                        // Độ khó
                        HStack(spacing: 6.0 * s) {
                            Text("Độ khó:")
                                .font(.system(size: 9.6 * s, weight: .heavy))
                                .foregroundColor(goldYellow)
                            ForEach(BattleDifficulty.allCases) { diff in
                                let isSel = (selectedDifficulty == diff)
                                Button(action: { selectedDifficulty = diff }) {
                                    Text(diff.label)
                                        .font(.system(size: 9.2 * s, weight: .heavy))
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

                        // Lưới chọn 8 bản đồ gốc + Ngẫu nhiên
                        let cols = Array(repeating: GridItem(.flexible(), spacing: 6.0 * s), count: 3)
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVGrid(columns: cols, spacing: 6.0 * s) {
                                mapCard(id: nil, title: "Ngẫu nhiên", subtitle: "Chọn bất kỳ bản đồ", scale: s)
                                ForEach(maps) { m in
                                    mapCard(id: m.id, title: m.name, subtitle: "\(m.width)×\(m.height)", scale: s)
                                }
                            }
                            .padding(.vertical, 2.0 * s)
                        }

                        HStack {
                            Spacer()
                            ClassicDrawerGoldButton(title: "Vào chiến đấu!", width: 132.0 * s, height: 29.0 * s, scale: s) {
                                onLaunch(BattleLaunchRequest(mode: mode, mapId: selectedMapId, difficulty: selectedDifficulty))
                            }
                            Spacer()
                        }
                    }
                    .padding(10.0 * s)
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
    private func mapCard(id: Int?, title: String, subtitle: String, scale s: CGFloat) -> some View {
        let isSel = (selectedMapId == id)
        Button(action: { selectedMapId = id }) {
            VStack(alignment: .leading, spacing: 2.0 * s) {
                Text(title)
                    .font(.system(size: 9.6 * s, weight: .heavy))
                    .foregroundColor(isSel ? goldYellow : Color.white)
                    .lineLimit(1)
                Text(subtitle)
                    .font(.system(size: 7.8 * s, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.75))
                    .lineLimit(1)
            }
            .padding(.horizontal, 8.0 * s)
            .padding(.vertical, 6.0 * s)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: 6.0 * s)
                    .fill(isSel ? Color(red: 0.0, green: 0.42, blue: 0.68) : cardBg)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6.0 * s)
                    .stroke(isSel ? goldYellow : Color.white.opacity(0.22), lineWidth: isSel ? 1.6 : 0.9)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 2. Màn Chiến Đấu Mobi Army 3 (Phá đất · Gió · Quỹ đạo đạn · Ba lô · POW)

struct ArmyBattleView: View {
    let request: BattleLaunchRequest
    let playerName: String
    @ObservedObject var inventory: PlayerInventoryStore
    let onExit: () -> Void

    @StateObject private var engine: ArmyBattleEngine
    @State private var showExitConfirm: Bool = false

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
            let bottomPad = max(proxy.safeAreaInsets.bottom + 6.0, 10.0 * s)

            // Tỉ lệ zoom thế giới chiến đấu (phóng vừa mắt trên màn ngang iPhone)
            let worldScale = max(size.height / 315.0, 0.95)
            let halfVisW = (size.width / worldScale) * 0.5
            let halfVisH = (size.height / worldScale) * 0.5
            let mapW = CGFloat(engine.mapDef.width)
            let mapH = CGFloat(engine.mapDef.height)
            let camX = mapW <= halfVisW * 2.0 ? mapW * 0.5 : min(max(engine.cameraX, halfVisW), mapW - halfVisW)
            let camY = mapH <= halfVisH * 2.0 ? mapH * 0.5 : min(max(engine.cameraY, halfVisH), mapH - halfVisH)
            let viewMinX = camX - halfVisW
            let viewMinY = camY - halfVisH

            ZStack {
                // 1. Canvas chiến trường (Hậu cảnh + Địa hình phá đất + Nước + Nhân vật + Đạn + Hiệu ứng nổ)
                BattleWorldCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    viewMinY: viewMinY,
                    worldScale: worldScale,
                    showEffects: inventory.effectsEnabled
                )

                // 2. HUD phía trên: Bảng đội · Gió · Lượt · Nút Thoát
                battleTopHUD(scale: s, leadPad: leadPad, trailPad: trailPad)

                // 3. HUD phía dưới: Nút di chuyển/góc · Thanh lực · Ba lô · POW · Bắn
                if engine.battleResult == nil {
                    battleBottomControls(scale: s, leadPad: leadPad, trailPad: trailPad, bottomPad: bottomPad)
                }

                // 4. Hộp thoại xác nhận rời trận
                if showExitConfirm {
                    exitConfirmModal(scale: s)
                }

                // 5. Bảng tổng kết Thắng / Thua + Thưởng Xu / Ngọc / EXP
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

    // MARK: - Top HUD

    @ViewBuilder
    private func battleTopHUD(scale s: CGFloat, leadPad: CGFloat, trailPad: CGFloat) -> some View {
        VStack(spacing: 3.0 * s) {
            HStack(alignment: .top, spacing: 6.0 * s) {
                // Nút thoát góc trên trái
                Button(action: { showExitConfirm = true }) {
                    Text("Thoát")
                        .font(.system(size: 8.6 * s, weight: .heavy))
                        .foregroundColor(Color.white)
                        .padding(.horizontal, 8.0 * s)
                        .padding(.vertical, 4.0 * s)
                        .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(Color(red: 0.78, green: 0.20, blue: 0.16).opacity(0.92)))
                        .overlay(RoundedRectangle(cornerRadius: 5.0 * s).stroke(Color.white.opacity(0.6), lineWidth: 0.8))
                }
                .buttonStyle(.plain)

                // Trạng thái lượt & tên bản đồ
                VStack(alignment: .leading, spacing: 1.0 * s) {
                    Text(engine.turnBannerText)
                        .font(.system(size: 9.2 * s, weight: .heavy))
                        .foregroundColor(engine.isPlayerTurnInteractive ? Color(red: 1.0, green: 0.92, blue: 0.24) : Color(red: 1.0, green: 0.56, blue: 0.42))
                    Text("\(engine.mapDef.name) · Lượt \(engine.turnNumber)")
                        .font(.system(size: 7.4 * s, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.86))
                }
                .padding(.horizontal, 7.0 * s)
                .padding(.vertical, 3.0 * s)
                .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(Color.black.opacity(0.48)))

                Spacer(minLength: 4.0 * s)

                // Đồng hồ Gió gốc (wind0 + hướng gió + sức gió)
                battleWindBadge(scale: s)

                Spacer(minLength: 4.0 * s)

                // Thứ tự nạp đạn góc trên phải (chuẩn $hnk: ai thấp hơn sắp đi lượt)
                HStack(spacing: 4.0 * s) {
                    ForEach(engine.fighters.filter { $0.isAlive }.sorted(by: { $0.reloadClock < $1.reloadClock })) { f in
                        let isCur = (engine.activeFighter?.id == f.id)
                        VStack(spacing: 1.0 * s) {
                            Text(f.name)
                                .font(.system(size: 7.0 * s, weight: .bold))
                                .foregroundColor(f.team == 0 ? Color(red: 0.45, green: 0.94, blue: 1.0) : Color(red: 1.0, green: 0.55, blue: 0.48))
                                .lineLimit(1)
                            Text("\(f.reloadClock)")
                                .font(.system(size: 7.4 * s, weight: .heavy, design: .monospaced))
                                .foregroundColor(isCur ? Color.yellow : Color.white)
                        }
                        .padding(.horizontal, 5.0 * s)
                        .padding(.vertical, 2.5 * s)
                        .background(
                            RoundedRectangle(cornerRadius: 4.5 * s)
                                .fill(isCur ? Color(red: 0.08, green: 0.36, blue: 0.58) : Color.black.opacity(0.50))
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 4.5 * s)
                                .stroke(isCur ? Color.yellow : Color.white.opacity(0.24), lineWidth: isCur ? 1.2 : 0.6)
                        )
                        .frame(maxWidth: 68.0 * s)
                    }
                }
            }
            .padding(.leading, leadPad)
            .padding(.trailing, trailPad)
            .padding(.top, 6.0 * s)

            Spacer()
        }
    }

    @ViewBuilder
    private func battleWindBadge(scale s: CGFloat) -> some View {
        let w = engine.wind
        HStack(spacing: 4.0 * s) {
            if let windImg = Army3AssetStore.shared.battleImage(named: "hud_wind2.png") {
                Image(uiImage: windImg)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 15.0 * s, height: 15.0 * s)
            }
            Text("Gió")
                .font(.system(size: 8.2 * s, weight: .bold))
                .foregroundColor(Color.white.opacity(0.88))
            if w == 0 {
                Text(engine.windFreezeTurns > 0 ? "0 (Ngưng)" : "0")
                    .font(.system(size: 9.2 * s, weight: .heavy))
                    .foregroundColor(Color(red: 0.45, green: 0.96, blue: 1.0))
            } else {
                Text(w > 0 ? "→ \(w)" : "← \(abs(w))")
                    .font(.system(size: 9.6 * s, weight: .heavy))
                    .foregroundColor(Color(red: 1.0, green: 0.88, blue: 0.24))
            }
        }
        .padding(.horizontal, 9.0 * s)
        .padding(.vertical, 4.0 * s)
        .background(Capsule().fill(Color(red: 0.04, green: 0.16, blue: 0.28).opacity(0.88)))
        .overlay(Capsule().stroke(Color(red: 0.35, green: 0.82, blue: 1.0).opacity(0.75), lineWidth: 1.1))
    }

    // MARK: - Bottom Combat Controls

    @ViewBuilder
    private func battleBottomControls(scale s: CGFloat, leadPad: CGFloat, trailPad: CGFloat, bottomPad: CGFloat) -> some View {
        let curPlayer = engine.fighters.first(where: { $0.isPlayer })
        let canAct = engine.isPlayerTurnInteractive
        let aimDeg = Int((curPlayer?.aimAngleDeg ?? 35.0).rounded())
        let moveRatio = max(0.0, min(1.0, (curPlayer?.moveLeftPx ?? 0.0) / max(1.0, curPlayer?.maxMovePx ?? 60.0)))
        let powPct = Int((curPlayer?.powMeter ?? 0.0).rounded())
        let powReady = (curPlayer?.powMeter ?? 0.0) >= 100.0
        let powArmed = curPlayer?.powArmed ?? false

        VStack(spacing: 4.0 * s) {
            Spacer()

            // Dải Ba lô vật phẩm nhanh (ngay phía trên thanh lực)
            if !engine.itemSlots.isEmpty {
                HStack(spacing: 5.0 * s) {
                    ForEach(engine.itemSlots) { slot in
                        Button(action: { engine.useBaloItem(slotId: slot.id) }) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 5.0 * s)
                                    .fill(slot.used ? Color.black.opacity(0.35) : Color(red: 0.08, green: 0.28, blue: 0.46).opacity(0.92))
                                AuthenticScaledItemIcon(iconId: slot.iconId, isGun: false, scale: s * 0.82)
                                    .opacity(slot.used ? 0.28 : 1.0)
                            }
                            .frame(width: 28.0 * s, height: 28.0 * s)
                            .overlay(
                                RoundedRectangle(cornerRadius: 5.0 * s)
                                    .stroke(slot.used ? Color.white.opacity(0.2) : Color(red: 1.0, green: 0.84, blue: 0.26), lineWidth: 1.0)
                            )
                        }
                        .buttonStyle(.plain)
                        .disabled(!canAct || slot.used)
                    }
                }
            }

            HStack(alignment: .bottom, spacing: 8.0 * s) {
                // Cụm trái: D-Pad 4 hướng (Trái/Phải di chuyển · Lên/Xuống chỉnh góc)
                battleDPad(scale: s, enabled: canAct)

                // Cụm giữa: Góc bắn + Thanh thể lực di chuyển + Thanh lực bắn (có vạch nhớ phát trước!)
                VStack(spacing: 3.5 * s) {
                    HStack(spacing: 8.0 * s) {
                        Text("Góc: \(aimDeg)°")
                            .font(.system(size: 9.2 * s, weight: .heavy, design: .monospaced))
                            .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.26))
                        Text("Thể lực: \(Int((curPlayer?.moveLeftPx ?? 0.0).rounded()))px")
                            .font(.system(size: 8.2 * s, weight: .bold))
                            .foregroundColor(Color(red: 0.46, green: 0.96, blue: 0.62))
                        Spacer()
                        Text("Lực: \(Int((engine.chargePower * 100.0).rounded()))%")
                            .font(.system(size: 9.0 * s, weight: .heavy, design: .monospaced))
                            .foregroundColor(Color.white)
                    }

                    // Thanh thể lực di chuyển mảnh
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(Color.black.opacity(0.55))
                            Capsule()
                                .fill(Color(red: 0.24, green: 0.88, blue: 0.46))
                                .frame(width: geo.size.width * moveRatio)
                        }
                    }
                    .frame(height: 5.0 * s)

                    // Thanh lực bắn 0..100% + vạch vàng nhớ lực phát trước
                    GeometryReader { geo in
                        let prevX = geo.size.width * (curPlayer?.lastPowerRatio ?? 0.5)
                        ZStack(alignment: .leading) {
                            RoundedRectangle(cornerRadius: 4.0 * s)
                                .fill(Color.black.opacity(0.68))
                            RoundedRectangle(cornerRadius: 4.0 * s)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.green, Color.yellow, Color.orange, Color.red],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: geo.size.width * engine.chargePower)
                            // Vạch chia 25/50/75%
                            ForEach([0.25, 0.50, 0.75], id: \.self) { mark in
                                Rectangle()
                                    .fill(Color.white.opacity(0.42))
                                    .frame(width: 1.0, height: geo.size.height)
                                    .offset(x: geo.size.width * CGFloat(mark))
                            }
                            // Vạch trắng đánh dấu lực bắn lượt trước
                            Rectangle()
                                .fill(Color.white)
                                .frame(width: 2.0, height: geo.size.height + 3.0)
                                .offset(x: prevX - 1.0)
                        }
                        .overlay(RoundedRectangle(cornerRadius: 4.0 * s).stroke(Color.white.opacity(0.75), lineWidth: 1.0))
                    }
                    .frame(height: 15.0 * s)
                }
                .padding(.horizontal, 8.0 * s)
                .padding(.vertical, 6.0 * s)
                .background(RoundedRectangle(cornerRadius: 7.0 * s).fill(Color(red: 0.04, green: 0.14, blue: 0.24).opacity(0.84)))
                .overlay(RoundedRectangle(cornerRadius: 7.0 * s).stroke(Color.white.opacity(0.26), lineWidth: 0.9))
                .frame(maxWidth: 260.0 * s)

                // Cụm phải: Bỏ lượt + Nút POW + Nút BẮN (giữ để nạp lực, thả để bắn!)
                HStack(spacing: 6.0 * s) {
                    VStack(spacing: 4.0 * s) {
                        Button(action: { engine.togglePow() }) {
                            Text(powArmed ? "POW ON" : "POW \(powPct)%")
                                .font(.system(size: 8.2 * s, weight: .heavy))
                                .foregroundColor(powReady ? Color.white : Color.white.opacity(0.60))
                                .frame(width: 56.0 * s, height: 24.0 * s)
                                .background(
                                    RoundedRectangle(cornerRadius: 6.0 * s)
                                        .fill(powArmed ? Color.red : (powReady ? Color.orange : Color.black.opacity(0.55)))
                                )
                                .overlay(
                                    RoundedRectangle(cornerRadius: 6.0 * s)
                                        .stroke(powReady ? Color.yellow : Color.white.opacity(0.28), lineWidth: 1.1)
                                )
                        }
                        .buttonStyle(.plain)
                        .disabled(!canAct || !powReady)

                        Button(action: { engine.skipCurrentTurn() }) {
                            Text("Bỏ lượt")
                                .font(.system(size: 8.2 * s, weight: .bold))
                                .foregroundColor(Color.white)
                                .frame(width: 56.0 * s, height: 22.0 * s)
                                .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(Color.black.opacity(0.55)))
                                .overlay(RoundedRectangle(cornerRadius: 6.0 * s).stroke(Color.white.opacity(0.32), lineWidth: 0.9))
                        }
                        .buttonStyle(.plain)
                        .disabled(!canAct)
                    }

                    // Nút BẮN giữ-thả chuẩn cảm giác kéo lực Army 3
                    BattleHoldButton(
                        isEnabled: canAct,
                        isPressedVisual: engine.isChargingShot,
                        onPressStart: { engine.beginChargeShot() },
                        onPressEnd: { engine.releaseChargeShot() }
                    ) {
                        ZStack {
                            if let shotImg = Army3AssetStore.shared.battleImage(named: "hud_shot.png") {
                                Image(uiImage: shotImg)
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 58.0 * s, height: 52.0 * s)
                                    .opacity(canAct ? 1.0 : 0.45)
                            } else {
                                Circle()
                                    .fill(canAct ? Color.orange : Color.gray)
                                    .frame(width: 52.0 * s, height: 52.0 * s)
                            }
                            Text(engine.isChargingShot ? "THẢ" : "BẮN")
                                .font(.system(size: 10.2 * s, weight: .black, design: .rounded))
                                .foregroundColor(Color.white)
                                .shadow(color: Color.black, radius: 1.0, x: 0.0, y: 1.0)
                        }
                        .scaleEffect(engine.isChargingShot ? 0.92 : 1.0)
                    }
                }
            }
            .padding(.leading, leadPad)
            .padding(.trailing, trailPad)
            .padding(.bottom, bottomPad)
        }
    }

    @ViewBuilder
    private func battleDPad(scale s: CGFloat, enabled: Bool) -> some View {
        let btnW: CGFloat = 34.0 * s
        let btnH: CGFloat = 26.0 * s
        VStack(spacing: 3.0 * s) {
            BattleHoldButton(
                isEnabled: enabled,
                isPressedVisual: false,
                onPressStart: { engine.angleInputDir = 1 },
                onPressEnd: { if engine.angleInputDir == 1 { engine.angleInputDir = 0 } }
            ) {
                dpadCap(symbol: "▲", w: btnW, h: btnH, scale: s, enabled: enabled)
            }
            HStack(spacing: 4.0 * s) {
                BattleHoldButton(
                    isEnabled: enabled,
                    isPressedVisual: false,
                    onPressStart: { engine.moveInputDir = -1 },
                    onPressEnd: { if engine.moveInputDir == -1 { engine.moveInputDir = 0 } }
                ) {
                    dpadCap(symbol: "◀", w: btnW, h: btnH, scale: s, enabled: enabled)
                }
                BattleHoldButton(
                    isEnabled: enabled,
                    isPressedVisual: false,
                    onPressStart: { engine.angleInputDir = -1 },
                    onPressEnd: { if engine.angleInputDir == -1 { engine.angleInputDir = 0 } }
                ) {
                    dpadCap(symbol: "▼", w: btnW, h: btnH, scale: s, enabled: enabled)
                }
                BattleHoldButton(
                    isEnabled: enabled,
                    isPressedVisual: false,
                    onPressStart: { engine.moveInputDir = 1 },
                    onPressEnd: { if engine.moveInputDir == 1 { engine.moveInputDir = 0 } }
                ) {
                    dpadCap(symbol: "▶", w: btnW, h: btnH, scale: s, enabled: enabled)
                }
            }
        }
    }

    @ViewBuilder
    private func dpadCap(symbol: String, w: CGFloat, h: CGFloat, scale s: CGFloat, enabled: Bool) -> some View {
        Text(symbol)
            .font(.system(size: 11.0 * s, weight: .black))
            .foregroundColor(Color(red: 0.24, green: 0.09, blue: 0.02))
            .frame(width: w, height: h)
            .background(
                RoundedRectangle(cornerRadius: 6.0 * s)
                    .fill(LinearGradient(
                        colors: [Color(red: 1.0, green: 0.80, blue: 0.24), Color(red: 0.94, green: 0.56, blue: 0.12)],
                        startPoint: .top,
                        endPoint: .bottom
                    ))
            )
            .overlay(RoundedRectangle(cornerRadius: 6.0 * s).stroke(Color(red: 0.36, green: 0.16, blue: 0.03), lineWidth: 1.3))
            .opacity(enabled ? 0.95 : 0.42)
    }

    // MARK: - Modals (Exit Confirm & Result Summary)

    @ViewBuilder
    private func exitConfirmModal(scale s: CGFloat) -> some View {
        ZStack {
            Color.black.opacity(0.62).ignoresSafeArea(.all)
            VStack(spacing: 10.0 * s) {
                Text("RỜI TRẬN ĐẤU?")
                    .font(.system(size: 12.0 * s, weight: .heavy))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.24))
                Text("Nếu thoát ngay bây giờ sẽ không nhận được thưởng Xu/EXP trận này.")
                    .font(.system(size: 9.2 * s, weight: .semibold))
                    .foregroundColor(Color.white)
                    .multilineTextAlignment(.center)
                HStack(spacing: 10.0 * s) {
                    ClassicDrawerGoldButton(title: "Ở lại", width: 72.0 * s, height: 26.0 * s, scale: s) {
                        showExitConfirm = false
                    }
                    ClassicDrawerGoldButton(title: "Thoát về sảnh", width: 104.0 * s, height: 26.0 * s, scale: s) {
                        engine.stop()
                        onExit()
                    }
                }
            }
            .padding(14.0 * s)
            .frame(width: 260.0 * s)
            .background(RoundedRectangle(cornerRadius: 10.0 * s).fill(Color(red: 0.06, green: 0.20, blue: 0.34)))
            .overlay(RoundedRectangle(cornerRadius: 10.0 * s).stroke(Color(red: 0.15, green: 0.72, blue: 0.96), lineWidth: 1.6))
        }
    }

    @ViewBuilder
    private func battleResultModal(result: BattleResultSummary, scale s: CGFloat) -> some View {
        ZStack {
            Color.black.opacity(0.66).ignoresSafeArea(.all)
            VStack(spacing: 8.0 * s) {
                Text(result.victory ? "CHIẾN THẮNG!" : "THẤT BẠI")
                    .font(.system(size: 18.0 * s, weight: .black, design: .rounded))
                    .foregroundColor(result.victory ? Color(red: 1.0, green: 0.88, blue: 0.22) : Color(red: 1.0, green: 0.35, blue: 0.30))

                Text("\(result.modeTitle) · \(result.mapName)")
                    .font(.system(size: 9.4 * s, weight: .bold))
                    .foregroundColor(Color.white.opacity(0.90))

                VStack(spacing: 4.0 * s) {
                    resultRow(label: "Hạ gục / Bị hạ", value: "\(result.kills) / \(result.deaths)", color: Color.white, scale: s)
                    resultRow(label: "Tổng sát thương", value: PlayerInventoryStore.formatCurrency(result.damageDealt), color: Color(red: 1.0, green: 0.68, blue: 0.34), scale: s)
                    resultRow(label: "Thưởng Xu", value: "+\(PlayerInventoryStore.formatCurrency(result.rewardXu)) xu", color: Color(red: 1.0, green: 0.90, blue: 0.26), scale: s)
                    resultRow(label: "Thưởng Ngọc", value: "+\(result.rewardNgoc) ngọc", color: Color(red: 0.44, green: 0.96, blue: 1.0), scale: s)
                    resultRow(label: "Kinh nghiệm", value: "+\(PlayerInventoryStore.formatCurrency(result.rewardExp)) EXP", color: Color(red: 0.42, green: 0.96, blue: 0.56), scale: s)
                }
                .padding(8.0 * s)
                .background(RoundedRectangle(cornerRadius: 7.0 * s).fill(Color.black.opacity(0.32)))

                if result.leveledUp {
                    Text("THĂNG CẤP! Đạt Cấp \(result.newLevel) (\(inventory.currentRankName)) · +5 Điểm tiềm năng!")
                        .font(.system(size: 9.2 * s, weight: .heavy))
                        .foregroundColor(Color(red: 0.44, green: 1.0, blue: 0.58))
                        .multilineTextAlignment(.center)
                }

                ClassicDrawerGoldButton(title: "Về Sảnh Chính", width: 126.0 * s, height: 28.0 * s, scale: s) {
                    engine.stop()
                    onExit()
                }
            }
            .padding(14.0 * s)
            .frame(width: 300.0 * s)
            .background(RoundedRectangle(cornerRadius: 11.0 * s).fill(Color(red: 0.05, green: 0.18, blue: 0.32)))
            .overlay(RoundedRectangle(cornerRadius: 11.0 * s).stroke(result.victory ? Color.yellow : Color.red, lineWidth: 1.8))
        }
    }

    @ViewBuilder
    private func resultRow(label: String, value: String, color: Color, scale s: CGFloat) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 9.2 * s, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.84))
            Spacer()
            Text(value)
                .font(.system(size: 9.6 * s, weight: .heavy))
                .foregroundColor(color)
        }
    }
}

// MARK: - 3. Battle World Canvas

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
            let mapW = CGFloat(engine.mapDef.width)
            let mapH = CGFloat(engine.mapDef.height)
            let bgId = engine.mapDef.bgId
            let t = engine.elapsedTime
            let nowMs = Int(t * 1000.0)

            // 1. Hậu cảnh chiến đấu gốc (sky + mid + near)
            if let sky = store.battleImage(named: "bg_\(bgId)_sky.jpg") {
                context.draw(context.resolve(Image(uiImage: sky)), in: CGRect(x: 0.0, y: 0.0, width: size.width, height: size.height))
            } else {
                context.fill(Path(CGRect(origin: .zero, size: size)), with: .color(Color(red: 0.16, green: 0.36, blue: 0.56)))
            }
            if let mid = store.battleImage(named: "bg_\(bgId)_mid.png") {
                let drawH = size.height * 0.58
                let drawW = mid.size.width * (drawH / max(1.0, mid.size.height))
                var bx = -(viewMinX * 0.18 * s).truncatingRemainder(dividingBy: max(1.0, drawW))
                if bx > 0 { bx -= drawW }
                while bx < size.width + drawW {
                    context.draw(context.resolve(Image(uiImage: mid)), in: CGRect(x: bx, y: size.height - drawH, width: drawW + 1.0, height: drawH))
                    bx += drawW
                }
            }
            if let near = store.battleImage(named: "bg_\(bgId)_near.png") {
                let drawH = size.height * 0.40
                let drawW = near.size.width * (drawH / max(1.0, near.size.height))
                var bx = -(viewMinX * 0.34 * s).truncatingRemainder(dividingBy: max(1.0, drawW))
                if bx > 0 { bx -= drawW }
                while bx < size.width + drawW {
                    context.draw(context.resolve(Image(uiImage: near)), in: CGRect(x: bx, y: size.height - drawH, width: drawW + 1.0, height: drawH))
                    bx += drawW
                }
            }

            // 2. Địa hình phá đất thật (renderedImage của BattleTerrainBuffer)
            if let terrainImg = engine.terrain.renderedImage {
                let rect = CGRect(x: -viewMinX * s, y: -viewMinY * s, width: mapW * s, height: mapH * s)
                context.draw(context.resolve(Image(uiImage: terrainImg)), in: rect)
            }

            // 3. Mặt nước đáy bản đồ
            let waterScreenY = (engine.waterY - viewMinY) * s
            if waterScreenY < size.height + 20.0 {
                context.fill(
                    Path(CGRect(x: 0.0, y: waterScreenY, width: size.width, height: max(0.0, size.height - waterScreenY + 20.0))),
                    with: .color(Color(red: 0.06, green: 0.44, blue: 0.72).opacity(0.62))
                )
            }

            // 4. Vẽ toàn bộ nhân vật (người chơi + bot) + thanh máu + tên + icon quân hàm + vòng ngắm góc
            let x4Scale = 0.25 * s // charInfo là x4 -> 0.25 đưa về đúng 1:1 với bản đồ x1
            for f in engine.fighters where f.isAlive {
                let sx = (f.x - viewMinX) * s
                let sy = (f.y - viewMinY) * s
                let isActive = (engine.activeFighter?.id == f.id)

                // Lửa POW (/eff/lua.png) khi đang bật POW
                if f.powArmed && showEffects {
                    let fireFrames = store.battleEffectFrames(named: "eff_lua.png", count: 4)
                    if !fireFrames.isEmpty {
                        let fImg = fireFrames[Int(t * 10.0) % fireFrames.count]
                        let fw = 44.0 * s
                        let fh = 52.0 * s
                        context.draw(context.resolve(Image(uiImage: fImg)), in: CGRect(x: sx - fw * 0.5, y: sy - fh + 4.0 * s, width: fw, height: fh))
                    }
                }

                // Vòng ngắm góc bắn khi đến lượt người chơi
                if isActive && f.isPlayer && engine.isPlayerTurnInteractive {
                    let dir: CGFloat = f.facingRight ? 1.0 : -1.0
                    let rad = Double(f.aimAngleDeg) * Double.pi / 180.0
                    let cx = sx
                    let cy = sy - 20.0 * s
                    let rDial = 30.0 * s
                    context.stroke(
                        Path(ellipseIn: CGRect(x: cx - rDial, y: cy - rDial, width: rDial * 2.0, height: rDial * 2.0)),
                        with: .color(Color.white.opacity(0.28)),
                        lineWidth: 1.0
                    )
                    var aimLine = Path()
                    aimLine.move(to: CGPoint(x: cx, y: cy))
                    aimLine.addLine(to: CGPoint(
                        x: cx + dir * rDial * 1.45 * CGFloat(Foundation.cos(rad)),
                        y: cy - rDial * 1.45 * CGFloat(Foundation.sin(rad))
                    ))
                    context.stroke(aimLine, with: .color(Color(red: 1.0, green: 0.90, blue: 0.22).opacity(0.92)), lineWidth: 2.0)
                }

                context.drawLayer { charLayer in
                    if f.invisibleTurns > 0 {
                        charLayer.opacity = f.isPlayer ? 0.42 : 0.12
                    }
                    ArmyCharacterRenderer.draw(
                        in: &charLayer,
                        cf: f.displayCf,
                        loadout: f.loadout,
                        footX: sx,
                        footY: sy,
                        groundY: sy,
                        scale: x4Scale,
                        facingRight: f.facingRight,
                        showGroundShadow: true,
                        elapsedTime: t,
                        showEffects: showEffects
                    )
                }

                // Mũi tên trỏ lượt đang bắn
                if isActive {
                    ArmyNPCRenderer.drawTargetArrow(in: &context, centerX: sx, topY: sy - 58.0 * s, worldScale: s * 0.72, elapsedTime: t)
                }

                // Thanh HP dưới chân + tên + icon quân hàm
                let barW: CGFloat = 34.0 * s
                let barH: CGFloat = 4.2 * s
                let hpFrac = CGFloat(f.hp) / CGFloat(max(1, f.maxHP))
                let barRect = CGRect(x: sx - barW * 0.5, y: sy + 3.0 * s, width: barW, height: barH)
                context.fill(Path(barRect), with: .color(Color.black.opacity(0.72)))
                context.fill(
                    Path(CGRect(x: barRect.minX, y: barRect.minY, width: barW * hpFrac, height: barH)),
                    with: .color(f.team == 0 ? Color(red: 0.26, green: 0.92, blue: 0.42) : Color(red: 1.0, green: 0.30, blue: 0.26))
                )
                context.stroke(Path(barRect), with: .color(Color.white.opacity(0.65)), lineWidth: 0.6)

                let nameTxt = Text(f.name)
                    .font(.system(size: 7.8 * s, weight: .heavy))
                    .foregroundColor(f.team == 0 ? Color(red: 0.48, green: 0.96, blue: 1.0) : Color(red: 1.0, green: 0.66, blue: 0.54))
                let namePos = CGPoint(x: sx, y: sy + 13.0 * s)
                context.draw(context.resolve(nameTxt), at: namePos, anchor: .center)

                if let rImg = store.rankIconImage(forIconId: f.rankIconId, nowMs: nowMs) {
                    let rSz: CGFloat = 11.0 * s
                    context.draw(context.resolve(Image(uiImage: rImg)), in: CGRect(x: sx - rSz * 0.5, y: sy - 54.0 * s, width: rSz, height: rSz))
                }
            }

            // 5. Đạn bay & vệt quỹ đạo
            for p in engine.projectiles {
                let px = (p.x - viewMinX) * s
                let py = (p.y - viewMinY) * s

                // Vệt khói / sét đuôi đạn
                for (tIdx, pt) in p.trail.enumerated() {
                    let frac = Double(tIdx + 1) / Double(max(1, p.trail.count))
                    let tx = (pt.x - viewMinX) * s
                    let ty = (pt.y - viewMinY) * s
                    let r = (1.5 + CGFloat(frac) * 2.4) * s
                    let col: Color = p.isDarkOrangeChicken
                        ? Color(red: 1.0, green: 0.52, blue: 0.14)
                        : (p.style == .goldenMonkey ? Color(red: 0.72, green: 0.36, blue: 1.0) : (p.isPow ? Color.orange : Color.white))
                    context.fill(
                        Path(ellipseIn: CGRect(x: tx - r, y: ty - r, width: r * 2.0, height: r * 2.0)),
                        with: .color(col.opacity(frac * 0.52))
                    )
                }

                // Sprite đạn gốc (riêng Khỉ Vàng v2 dùng bananaProjectileAssets)
                let bulletImg: UIImage? = {
                    if p.style == .goldenMonkey, let ba = store.bananaProjectileAssets(), !ba.spinFrames.isEmpty {
                        return ba.spinFrames[Int(p.age * 16.0) % ba.spinFrames.count]
                    }
                    return store.battleImage(named: p.spriteName)
                }()

                if let bImg = bulletImg {
                    let bw = min(24.0 * s, max(11.0 * s, bImg.size.width * 0.28 * s))
                    let bh = bw * (bImg.size.height / max(1.0, bImg.size.width))
                    context.drawLayer { bLayer in
                        bLayer.translateBy(x: px, y: py)
                        bLayer.rotate(by: Angle(degrees: p.rotationDeg))
                        bLayer.draw(bLayer.resolve(Image(uiImage: bImg)), in: CGRect(x: -bw * 0.5, y: -bh * 0.5, width: bw, height: bh))
                    }
                } else {
                    let r = 4.0 * s
                    context.fill(Path(ellipseIn: CGRect(x: px - r, y: py - r, width: r * 2.0, height: r * 2.0)), with: .color(Color.yellow))
                }
            }

            // 6. Hiệu ứng nổ, lông gà, sét tím, bọt nước
            for e in engine.explosions {
                let ex = (e.x - viewMinX) * s
                let ey = (e.y - viewMinY) * s
                let u = min(0.999, e.age / max(0.01, e.duration))
                let frames = store.battleEffectFrames(named: e.spriteName, count: e.frameCount)
                if !frames.isEmpty {
                    let fImg = frames[min(frames.count - 1, Int(u * Double(frames.count)))]
                    let sz = e.radius * s * (0.85 + 0.35 * CGFloat(u))
                    context.drawLayer { eLayer in
                        eLayer.opacity = max(0.0, 1.0 - u * 0.45)
                        eLayer.draw(eLayer.resolve(Image(uiImage: fImg)), in: CGRect(x: ex - sz * 0.5, y: ey - sz * 0.5, width: sz, height: sz))
                    }
                }
                if e.isFeatherBurst, let fImg = store.battleImage(named: "eff_longga.png") {
                    for k in 0..<5 {
                        let ang = Double(k) * 1.25 + 0.3
                        let dist = CGFloat(u) * 28.0 * s
                        let fx = ex + CGFloat(Foundation.cos(ang)) * dist
                        let fy = ey + CGFloat(Foundation.sin(ang)) * dist - 8.0 * s
                        context.drawLayer { fl in
                            fl.opacity = 1.0 - u
                            fl.draw(fl.resolve(Image(uiImage: fImg)), in: CGRect(x: fx - 6.0 * s, y: fy - 6.0 * s, width: 12.0 * s, height: 12.0 * s))
                        }
                    }
                }
            }

            // 7. Chữ sát thương / LUCKY! / CHÍ MẠNG! bay lên
            for ft in engine.floatingTexts {
                let fx = (ft.x - viewMinX) * s
                let fy = (ft.y - viewMinY) * s
                let alpha = max(0.0, 1.0 - ft.age / max(0.01, ft.duration))
                let txt = Text(ft.text)
                    .font(.system(size: 10.5 * s, weight: .black, design: .rounded))
                    .foregroundColor(ft.color)
                let sh = Text(ft.text)
                    .font(.system(size: 10.5 * s, weight: .black, design: .rounded))
                    .foregroundColor(Color.black.opacity(0.90))
                context.drawLayer { fl in
                    fl.opacity = alpha
                    fl.draw(fl.resolve(sh), at: CGPoint(x: fx + 1.0, y: fy + 1.0), anchor: .center)
                    fl.draw(fl.resolve(txt), at: CGPoint(x: fx, y: fy), anchor: .center)
                }
            }
        }
    }
}

// MARK: - 4. Touch-Hold Button (iOS 16 compatible, zero gesture lag)

private struct BattleHoldButton<Content: View>: View {
    let isEnabled: Bool
    let isPressedVisual: Bool
    let onPressStart: () -> Void
    let onPressEnd: () -> Void
    let content: () -> Content

    @State private var isHolding: Bool = false

    var body: some View {
        content()
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0.0)
                    .onChanged { _ in
                        guard isEnabled, !isHolding else { return }
                        isHolding = true
                        onPressStart()
                    }
                    .onEnded { _ in
                        guard isHolding else { return }
                        isHolding = false
                        onPressEnd()
                    }
            )
            .onChange(of: isEnabled) { nowEnabled in
                if !nowEnabled && isHolding {
                    isHolding = false
                    onPressEnd()
                }
            }
    }
}
