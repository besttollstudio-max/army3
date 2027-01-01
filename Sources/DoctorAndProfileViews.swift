import SwiftUI
import UIKit

// MARK: - 1. Socket Pips Row (Hiển thị 1..4 lỗ khảm & màu ngọc đã đính trên trang bị)

struct SocketPipsRow: View {
    let meta: ItemSocketMeta
    let scale: CGFloat

    private func gemColor(for gemId: Int) -> Color {
        if let def = Army3AssetStore.shared.data?.shopCatalog.first(where: { $0.id == gemId }) {
            if def.isInfinityStone {
                switch def.id {
                case 627: return Color(red: 0.22, green: 0.72, blue: 1.00) // Không Gian
                case 628: return Color(red: 1.00, green: 0.86, blue: 0.22) // Tâm Trí
                case 629: return Color(red: 1.00, green: 0.24, blue: 0.30) // Thực Tại
                case 630: return Color(red: 1.00, green: 0.55, blue: 0.14) // Linh Hồn
                case 631: return Color(red: 0.78, green: 0.32, blue: 1.00) // Quyền Năng
                default:  return Color(red: 0.24, green: 0.92, blue: 0.48) // Thời Gian
                }
            }
            if def.isGalaxyStone { return Color(red: 0.35, green: 0.94, blue: 1.0) }
            if def.isStarStone {
                switch def.id {
                case 470: return Color(red: 1.0, green: 0.92, blue: 0.45)
                case 471: return Color(red: 0.32, green: 0.92, blue: 0.46)
                case 472: return Color(red: 0.30, green: 0.80, blue: 1.0)
                case 473: return Color(red: 1.0, green: 0.42, blue: 0.18)
                default:  return Color(red: 0.92, green: 0.65, blue: 0.25)
                }
            }
            if def.name.contains("Hồng") { return Color(red: 1.0, green: 0.30, blue: 0.36) }
            if def.name.contains("Lam") { return Color(red: 0.24, green: 0.68, blue: 1.0) }
            if def.name.contains("Hoàng") { return Color(red: 1.0, green: 0.84, blue: 0.18) }
            if def.name.contains("Lục") { return Color(red: 0.28, green: 0.88, blue: 0.44) }
            if def.name.contains("Thạch anh") { return Color(red: 0.78, green: 0.40, blue: 1.0) }
        }
        return Color.white
    }

    var body: some View {
        HStack(spacing: 2.0 * scale) {
            if !meta.shortTechBadgeText.isEmpty {
                Text(meta.shortTechBadgeText)
                    .font(.system(size: 6.4 * scale, weight: .heavy))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.24))
                    .padding(.horizontal, 3.0 * scale)
                    .padding(.vertical, 0.8 * scale)
                    .background(RoundedRectangle(cornerRadius: 2.5 * scale).fill(Color.black.opacity(0.45)))
            }
            ForEach(0..<min(6, max(0, meta.holes)), id: \.self) { idx in
                let filled = idx < meta.gemIds.count
                ZStack {
                    if let sockImg = Army3AssetStore.shared.uiImage(named: "socket.png") {
                        Image(uiImage: sockImg)
                            .resizable()
                            .interpolation(.high)
                            .frame(width: 9.0 * scale, height: 9.0 * scale)
                    } else {
                        Circle()
                            .fill(Color.black.opacity(0.65))
                            .frame(width: 8.0 * scale, height: 8.0 * scale)
                    }
                    if filled {
                        Circle()
                            .fill(gemColor(for: meta.gemIds[idx]))
                            .frame(width: 4.8 * scale, height: 4.8 * scale)
                    }
                }
            }
        }
    }
}

// MARK: - 2. Nút Mũi Tên Góc Trên Trái/Phải Chuẩn Video Gốc (LobbyCornerArrowButton)

struct LobbyCornerArrowButton: View {
    let pointsRight: Bool
    let scale: CGFloat
    let onTap: () -> Void

    @State private var isPressed: Bool = false

    var body: some View {
        let s = scale
        let w: CGFloat = 29.0 * s
        let h: CGFloat = 18.5 * s
        let cr: CGFloat = 5.5 * s

        ZStack {
            RoundedRectangle(cornerRadius: cr, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: isPressed
                            ? [Color(red: 0.92, green: 0.62, blue: 0.14), Color(red: 0.74, green: 0.44, blue: 0.08)]
                            : [Color(red: 1.0, green: 0.87, blue: 0.36), Color(red: 0.93, green: 0.69, blue: 0.17)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: cr, style: .continuous)
                        .stroke(Color(red: 0.25, green: 0.12, blue: 0.02), lineWidth: 1.2)
                )
                .frame(width: w, height: h)
                .shadow(color: Color.black.opacity(0.42), radius: 2.0 * s, x: 0.0, y: 1.2 * s)

            Image(systemName: pointsRight ? "arrow.right" : "arrow.left")
                .font(.system(size: 9.8 * s, weight: .heavy))
                .foregroundColor(Color(red: 0.22, green: 0.10, blue: 0.02))
        }
        .scaleEffect(isPressed ? 0.94 : 1.0)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { _ in
                    if !isPressed { isPressed = true }
                }
                .onEnded { value in
                    isPressed = false
                    if abs(value.translation.width) < 34.0 && abs(value.translation.height) < 34.0 {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onTap()
                    }
                }
        )
    }
}

struct LobbyTopLeftControlsView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let scale: CGFloat
    let topLeadPad: CGFloat
    let onOpenLeftMenu: () -> Void

    var body: some View {
        let s = scale
        VStack(alignment: .leading, spacing: 5.0 * s) {
            HStack(spacing: 6.0 * s) {
                LobbyCornerArrowButton(pointsRight: true, scale: s) {
                    onOpenLeftMenu()
                }

                if inventory.isExpBoostActive() {
                    TimelineView(.periodic(from: Date(), by: 30.0)) { timeline in
                        let now = timeline.date.timeIntervalSince1970
                        if let rem = inventory.remainingExpBoostText(at: now) {
                            HStack(spacing: 3.0 * s) {
                                Text("x2 EXP")
                                    .font(.system(size: 7.8 * s, weight: .heavy))
                                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.25))
                                Text(rem)
                                    .font(.system(size: 7.4 * s, weight: .bold))
                                    .foregroundColor(Color.white)
                            }
                            .padding(.horizontal, 5.5 * s)
                            .padding(.vertical, 2.8 * s)
                            .background(
                                RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                                    .fill(Color(red: 0.40, green: 0.20, blue: 0.04).opacity(0.88))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                                            .stroke(Color(red: 1.0, green: 0.82, blue: 0.22).opacity(0.82), lineWidth: 0.9)
                                    )
                            )
                        }
                    }
                }
            }

            if let ageImg = Army3AssetStore.shared.uiImage(named: "12+.png") {
                Image(uiImage: ageImg)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 21.0 * s, height: 21.0 * s)
                    .opacity(0.92)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .padding(.leading, topLeadPad)
        .padding(.top, 9.0 * s)
    }
}

// MARK: - 3. Menu Góc Trái 4 Tab Chuẩn Video Gốc (Trang bị · Ba lô · Rương Đồ · Chức Năng)

enum LobbyLeftMenuTab: String, CaseIterable, Equatable, Identifiable {
    case trangBi = "trangbi"
    case baLo = "balo"
    case ruongDo = "ruongdo"
    case chucNang = "chucnang"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .trangBi: return "Trang\nbị"
        case .baLo: return "Ba lô"
        case .ruongDo: return "Rương\nĐồ"
        case .chucNang: return "Chức\nNăng"
        }
    }
}

struct LobbyLeftMenuDrawerView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let topTrailPad: CGFloat
    let onOpenProfile: () -> Void
    let onExitToSelect: () -> Void
    let onClose: () -> Void

    @State private var activeTab: LobbyLeftMenuTab = .trangBi
    @State private var expandedEquippedSlot: Int? = nil
    @State private var expandedBagSlotIndex: Int? = nil
    @State private var expandedBaloSlotId: UUID? = nil
    @State private var expandedChestSlotIndex: Int? = nil
    @State private var selectedFunctionIndex: Int? = nil
    @State private var showZonePicker: Bool = false
    @State private var showFunctionSubBar: Bool = false
    @State private var classicAlertMessage: String? = nil
    @State private var pendingConfirm: PendingConfirmModal? = nil
    @State private var isPresented: Bool = false
    @State private var isClosing: Bool = false

    private let headerNavy = Color(red: 0.0 / 255.0, green: 64.0 / 255.0, blue: 114.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let equippedRowBg = Color(red: 217.0 / 255.0, green: 236.0 / 255.0, blue: 255.0 / 255.0)
    private let rowBg = Color(red: 177.0 / 255.0, green: 223.0 / 255.0, blue: 242.0 / 255.0)
    private let rowSelectedBg = Color(red: 0.0 / 255.0, green: 96.0 / 255.0, blue: 149.0 / 255.0)
    private let baloMarkedBg = Color(red: 255.0 / 255.0, green: 170.0 / 255.0, blue: 51.0 / 255.0)
    private let detailDrawerBg = Color(red: 16.0 / 255.0, green: 92.0 / 255.0, blue: 138.0 / 255.0)
    private let rowDivider = Color(red: 122.0 / 255.0, green: 186.0 / 255.0, blue: 214.0 / 255.0)
    private let nameTextBlue = Color(red: 14.0 / 255.0, green: 62.0 / 255.0, blue: 102.0 / 255.0)
    private let equipGreen = Color(red: 58.0 / 255.0, green: 218.0 / 255.0, blue: 72.0 / 255.0)
    private let priceYellow = Color(red: 1.0, green: 0.92, blue: 0.22)

    private static let sampleZoneCounts: [Int] = [1, 8, 4, 5, 5, 1, 0, 0, 0, 0]

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let panelW = min(max(proxy.size.width * 0.295, 206.0 * s), 250.0 * s)

            HStack(spacing: 0.0) {
                leftPanel(width: panelW, scale: s)
                    .offset(x: isPresented ? 0.0 : -(panelW + 16.0))
                    .animation(.easeOut(duration: 0.22), value: isPresented)

                ZStack {
                    Color.black.opacity(isPresented ? 0.14 : 0.0)
                        .contentShape(Rectangle())
                        .animation(.easeOut(duration: 0.20), value: isPresented)
                        .onTapGesture {
                            if showFunctionSubBar {
                                withAnimation(.easeOut(duration: 0.18)) {
                                    showFunctionSubBar = false
                                }
                            } else {
                                dismissAnimated()
                            }
                        }

                    // Nút mũi tên vàng đóng menu ở góc trên phải (chuẩn video 00:04..00:32)
                    VStack {
                        HStack {
                            Spacer()
                            LobbyCornerArrowButton(pointsRight: false, scale: s) {
                                dismissAnimated()
                            }
                            .opacity(isPresented ? 1.0 : 0.0)
                            .animation(.easeOut(duration: 0.18), value: isPresented)
                            .padding(.trailing, topTrailPad)
                            .padding(.top, 9.0 * s)
                        }
                        Spacer()
                    }

                    // Hàng 5 nút vàng Chức năng ở đáy khi bấm dòng "Chức năng" (chuẩn video 00:32)
                    if showFunctionSubBar && activeTab == .chucNang && !showZonePicker {
                        VStack {
                            Spacer()
                            HStack(spacing: 5.0 * s) {
                                NPCMenuTileButton(
                                    title: inventory.lowGraphicsMode ? "Đồ họa\ncao" : "Đồ họa\nthấp",
                                    scale: s
                                ) {
                                    _ = inventory.toggleLowGraphics()
                                }
                                NPCMenuTileButton(
                                    title: inventory.soundEnabled ? "Tắt âm\nthanh" : "Bật âm\nthanh",
                                    scale: s
                                ) {
                                    _ = inventory.toggleSound()
                                }
                                NPCMenuTileButton(
                                    title: inventory.effectsEnabled ? "Tắt hiệu\nứng" : "Bật hiệu\nứng",
                                    scale: s
                                ) {
                                    _ = inventory.toggleEffects()
                                }
                                NPCMenuTileButton(title: "Lời mời\nPK", scale: s) {
                                    classicAlertMessage = inventory.togglePKInvites()
                                }
                                NPCMenuTileButton(title: inventory.lobbyThemeShortLabel, scale: s) {
                                    classicAlertMessage = inventory.cycleLobbyTheme()
                                }
                            }
                            .padding(.bottom, 12.0 * s)
                            .padding(.horizontal, 8.0 * s)
                        }
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .onAppear {
                DispatchQueue.main.async {
                    isPresented = true
                }
            }
            .overlay(
                ZStack {
                    if let confirmModal = pendingConfirm {
                        ArmyClassicConfirmDialog(
                            message: confirmModal.message,
                            confirmTitle: confirmModal.confirmTitle,
                            cancelTitle: confirmModal.cancelTitle,
                            isDanger: confirmModal.isDanger,
                            scale: s,
                            onConfirm: {
                                pendingConfirm = nil
                                confirmModal.onConfirm()
                            },
                            onCancel: {
                                pendingConfirm = nil
                            }
                        )
                    }
                    if let alertMsg = classicAlertMessage {
                        ArmyClassicAlertDialog(message: alertMsg, scale: s) {
                            classicAlertMessage = nil
                        }
                    }
                }
            )
        }
        .ignoresSafeArea(.all)
    }

    private func dismissAnimated(_ completion: (() -> Void)? = nil) {
        guard !isClosing else { return }
        isClosing = true
        showFunctionSubBar = false
        isPresented = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
            if let done = completion {
                done()
            } else {
                onClose()
            }
        }
    }

    // MARK: - Left 4-Tab Panel

    @ViewBuilder
    private func leftPanel(width: CGFloat, scale s: CGFloat) -> some View {
        VStack(spacing: 0.0) {
            if showZonePicker {
                zonePickerHeader(scale: s)
            } else {
                fourTabHeader(scale: s)
            }

            subHeaderBar(scale: s)

            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 0.0) {
                    if showZonePicker {
                        zonePickerRows(scale: s)
                    } else {
                        switch activeTab {
                        case .trangBi:
                            trangBiRows(scale: s)
                        case .baLo:
                            baLoRows(scale: s)
                        case .ruongDo:
                            ruongDoRows(scale: s)
                        case .chucNang:
                            chucNangRows(scale: s)
                        }
                    }
                }
            }
            .background(rowBg)

            footerBar(scale: s)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .overlay(
            HStack {
                Spacer()
                Rectangle().fill(headerNavy).frame(width: 1.5)
            }
        )
    }

    @ViewBuilder
    private func fourTabHeader(scale s: CGFloat) -> some View {
        HStack(spacing: 3.5 * s) {
            ForEach(LobbyLeftMenuTab.allCases) { tab in
                let isSel = (activeTab == tab)
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    activeTab = tab
                    expandedEquippedSlot = nil
                    expandedBagSlotIndex = nil
                    expandedBaloSlotId = nil
                    expandedChestSlotIndex = nil
                    selectedFunctionIndex = nil
                    showZonePicker = false
                    showFunctionSubBar = false
                }) {
                    ZStack {
                        if let tabImg = Army3AssetStore.shared.uiImage(named: isSel ? "tabshop1.png" : "tabshop0.png") {
                            Image(uiImage: tabImg)
                                .resizable()
                                .interpolation(.high)
                                .opacity(isSel ? 1.0 : 0.78)
                        } else {
                            RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                                .fill(isSel
                                      ? Color(red: 1.0, green: 0.68, blue: 0.14)
                                      : Color(red: 0.85, green: 0.67, blue: 0.25))
                        }

                        Text(tab.label)
                            .font(.system(size: 8.6 * s, weight: .heavy))
                            .foregroundColor(Color(red: 0.22, green: 0.08, blue: 0.01))
                            .multilineTextAlignment(.center)
                            .lineLimit(2)
                            .minimumScaleFactor(0.75)
                            .padding(.horizontal, 2.0 * s)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 29.5 * s)
                    .overlay(
                        RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                            .stroke(isSel ? Color.white.opacity(0.85) : Color.black.opacity(0.35), lineWidth: isSel ? 1.1 : 0.7)
                    )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 4.5 * s)
        .frame(height: 36.0 * s)
        .background(headerNavy)
    }

    @ViewBuilder
    private func zonePickerHeader(scale s: CGFloat) -> some View {
        ZStack {
            Text("Khu vực \(inventory.currentZone)")
                .font(.system(size: 10.6 * s, weight: .bold))
                .foregroundColor(Color.white)

            HStack {
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    showZonePicker = false
                }) {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 10.5 * s, weight: .bold))
                        .foregroundColor(Color.white.opacity(0.9))
                        .padding(.horizontal, 8.0 * s)
                        .padding(.vertical, 5.0 * s)
                }
                .buttonStyle(.plain)
                Spacer()
            }
        }
        .frame(height: 36.0 * s)
        .background(headerNavy)
    }

    @ViewBuilder
    private func subHeaderBar(scale s: CGFloat) -> some View {
        let subtitle: String = {
            if showZonePicker { return "Chọn khu vực" }
            switch activeTab {
            case .trangBi: return "Hành trang (\(inventory.bagEntries.count)/\(inventory.bagCapacity))"
            case .baLo: return "Ba lô chiến đấu (\(inventory.combatBaloSlots.count)/\(inventory.maxCombatBaloSlots))"
            case .ruongDo: return "Rương Đồ (\(inventory.chestEntries.count)/\(PlayerInventoryStore.chestCapacity))"
            case .chucNang: return "Khu vực \(inventory.currentZone)"
            }
        }()

        ZStack {
            Text(subtitle)
                .font(.system(size: 8.8 * s, weight: .semibold))
                .foregroundColor(Color.white)
                .lineLimit(1)

            if let ageImg = Army3AssetStore.shared.uiImage(named: "12+.png") {
                HStack {
                    Image(uiImage: ageImg)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 16.0 * s, height: 16.0 * s)
                        .padding(.leading, 5.0 * s)
                    Spacer()
                }
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: 22.0 * s)
        .background(subBarCyan)
    }

    // MARK: - Tab 1: Trang bị (7 ô trang bị + Hành trang)

    @ViewBuilder
    private func trangBiRows(scale s: CGFloat) -> some View {
        let slots = inventory.allEquippedSlots

        ForEach(slots) { slot in
            let isExp = (expandedEquippedSlot == slot.id)
            if let item = slot.item {
                itemRowView(item: item, quantity: nil, meta: slot.socketMeta, isEquipped: true, isInBalo: false, isSelected: isExp, scale: s)
                    .onTapGesture {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        withAnimation(.easeOut(duration: 0.16)) {
                            expandedBagSlotIndex = nil
                            expandedEquippedSlot = isExp ? nil : slot.id
                        }
                    }
                if isExp {
                    equippedDrawer(slot: slot, item: item, scale: s)
                }
            } else {
                emptyRow(isEquippedSlot: true, scale: s)
            }
        }

        ForEach(0..<inventory.bagCapacity, id: \.self) { slotIdx in
            if let entry = inventory.bagEntry(at: slotIdx),
               let item = inventory.itemDef(forId: entry.itemId) {
                let isExp = (expandedBagSlotIndex == slotIdx)
                let inBalo = inventory.isEntryInBalo(entry.id)
                itemRowView(item: item, quantity: entry.quantity > 1 ? entry.quantity : nil, meta: entry.socketMeta, isEquipped: false, isInBalo: inBalo, isSelected: isExp, scale: s)
                    .onTapGesture {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        withAnimation(.easeOut(duration: 0.16)) {
                            expandedEquippedSlot = nil
                            expandedBagSlotIndex = isExp ? nil : slotIdx
                        }
                    }
                if isExp {
                    bagDrawer(entry: entry, item: item, scale: s)
                }
            } else {
                emptyRow(isEquippedSlot: false, scale: s)
            }
        }
    }

    // MARK: - Tab 2: Ba lô (Ngăn chiến đấu 1 ngăn = 1 vật phẩm, chuẩn video 00:06)

    @ViewBuilder
    private func baLoRows(scale s: CGFloat) -> some View {
        let maxSlots = inventory.maxCombatBaloSlots
        let displayRows = max(maxSlots, 10)

        ForEach(0..<displayRows, id: \.self) { idx in
            if idx < inventory.combatBaloSlots.count,
               let item = inventory.itemDef(forId: inventory.combatBaloSlots[idx].itemId) {
                let slot = inventory.combatBaloSlots[idx]
                let isExp = (expandedBaloSlotId == slot.id)
                itemRowView(item: item, quantity: nil, meta: .empty, isEquipped: false, isInBalo: false, isSelected: isExp, scale: s)
                    .onTapGesture {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        withAnimation(.easeOut(duration: 0.16)) {
                            expandedBaloSlotId = isExp ? nil : slot.id
                        }
                    }
                if isExp {
                    baloSlotDrawer(slot: slot, item: item, scale: s)
                }
            } else if idx < maxSlots {
                HStack(spacing: 5.5 * s) {
                    Text("Ô balô trống (\(idx + 1)/\(maxSlots))")
                        .font(.system(size: 8.4 * s, weight: .regular))
                        .foregroundColor(nameTextBlue.opacity(0.42))
                    Spacer()
                }
                .padding(.horizontal, 8.0 * s)
                .frame(height: 26.5 * s)
                .background(rowBg)
                .overlay(VStack { Spacer(); Rectangle().fill(rowDivider).frame(height: 0.65) })
            } else {
                emptyRow(scale: s)
            }
        }
    }

    @ViewBuilder
    private func baloSlotDrawer(slot: CombatBaloSlot, item: ShopItemDef, scale s: CGFloat) -> some View {
        VStack(spacing: 4.0 * s) {
            if !item.statSummaryLines.isEmpty {
                VStack(alignment: .leading, spacing: 2.0 * s) {
                    ForEach(item.statSummaryLines, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 9.5 * s, weight: .semibold))
                            .foregroundColor(Color.white)
                            .shadow(color: Color.black.opacity(0.50), radius: 0.4, x: 0.0, y: 0.5)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                Rectangle().fill(Color.white.opacity(0.42)).frame(height: 0.7)
            }

            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 9.2 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.28))
                    .shadow(color: Color.black.opacity(0.45), radius: 0.4, x: 0.0, y: 0.5)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            ClassicDrawerGoldButton(title: "Lấy ra", width: 68.0 * s, height: 24.0 * s, scale: s) {
                _ = inventory.unpackFromCombatBalo(slotId: slot.id)
                expandedBaloSlotId = nil
            }
        }
        .padding(.horizontal, 7.0 * s)
        .padding(.vertical, 6.0 * s)
        .background(detailDrawerBg)
    }

    // MARK: - Tab 3: Rương Đồ (50 ô lưu trữ bền vững, chuẩn video 00:10)

    @ViewBuilder
    private func ruongDoRows(scale s: CGFloat) -> some View {
        ForEach(0..<PlayerInventoryStore.chestCapacity, id: \.self) { idx in
            if idx < inventory.chestEntries.count,
               let item = inventory.itemDef(forId: inventory.chestEntries[idx].itemId) {
                let entry = inventory.chestEntries[idx]
                let isExp = (expandedChestSlotIndex == idx)
                itemRowView(item: item, quantity: entry.quantity > 1 ? entry.quantity : nil, meta: entry.socketMeta, isEquipped: false, isInBalo: false, isSelected: isExp, scale: s)
                    .onTapGesture {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        withAnimation(.easeOut(duration: 0.16)) {
                            expandedChestSlotIndex = isExp ? nil : idx
                        }
                    }
                if isExp {
                    chestDrawer(entry: entry, item: item, scale: s)
                }
            } else {
                emptyRow(scale: s)
            }
        }
    }

    @ViewBuilder
    private func chestDrawer(entry: BagItemEntry, item: ShopItemDef, scale s: CGFloat) -> some View {
        let meetsLv = inventory.meetsLevelRequirement(for: item)
        let gemNames = entry.socketedGemIds.compactMap { inventory.itemDef(forId: $0)?.name }
        VStack(spacing: 4.0 * s) {
            VStack(alignment: .leading, spacing: 2.0 * s) {
                ForEach(inventory.comparedStatLines(for: item, meta: entry.socketMeta, compareWithEquipped: true)) { statLine in
                    Text(statLine.text)
                        .font(.system(size: 9.5 * s, weight: statLine.tone == .neutral ? .semibold : .bold))
                        .foregroundColor(statCompareColor(for: statLine.tone))
                        .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
                }
                Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                    .font(.system(size: 9.3 * s, weight: meetsLv ? .semibold : .bold))
                    .foregroundColor(meetsLv ? Color.white : Color(red: 1.0, green: 0.26, blue: 0.22))
                    .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
                ForEach(entry.socketMeta.techSummaryLines, id: \.self) { tLine in
                    Text(tLine)
                        .font(.system(size: 8.8 * s, weight: .bold))
                        .foregroundColor(Color(red: 0.42, green: 0.96, blue: 0.58))
                }
                if entry.holes > 0 {
                    Text("Lỗ khảm: \(entry.socketedGemIds.count)/\(entry.holes)")
                        .font(.system(size: 8.9 * s, weight: .semibold))
                        .foregroundColor(Color(red: 0.56, green: 0.95, blue: 1.0))
                    if !gemNames.isEmpty {
                        Text(gemNames.joined(separator: " · "))
                            .font(.system(size: 8.6 * s, weight: .medium))
                            .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.45))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle().fill(Color.white.opacity(0.42)).frame(height: 0.7)

            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 9.2 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.28))
                    .shadow(color: Color.black.opacity(0.45), radius: 0.4, x: 0.0, y: 0.5)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 6.0 * s) {
                Spacer(minLength: 0.0)
                ClassicDrawerGoldButton(title: "Lấy ra", width: 62.0 * s, height: 24.0 * s, scale: s) {
                    let msg = inventory.withdrawFromChest(entry: entry)
                    expandedChestSlotIndex = nil
                    if msg.contains("đầy") { classicAlertMessage = msg }
                }
                ClassicDrawerGoldButton(title: "Bán", width: 54.0 * s, height: 24.0 * s, scale: s) {
                    pendingConfirm = PendingConfirmModal(
                        message: "Bạn có chắc muốn bán \(item.name) không?",
                        confirmTitle: "Đồng ý",
                        cancelTitle: "Hủy bỏ",
                        isDanger: false,
                        onConfirm: {
                            let msg = inventory.sellFromChest(entry: entry)
                            if inventory.chestEntries.first(where: { $0.id == entry.id }) == nil {
                                expandedChestSlotIndex = nil
                            }
                            classicAlertMessage = msg
                        }
                    )
                }
                Spacer(minLength: 0.0)
            }
        }
        .padding(.horizontal, 7.0 * s)
        .padding(.vertical, 6.0 * s)
        .background(detailDrawerBg)
    }

    // MARK: - Tab 4: Chức Năng (8 dòng gốc chuẩn video 00:18..00:32)

    @ViewBuilder
    private func chucNangRows(scale s: CGFloat) -> some View {
        let labels: [String] = [
            "Tin nhắn",
            "Thông tin",
            inventory.hideLobbyIcons ? "Bật icon" : "Tắt icon",
            inventory.showHatOverHair ? "Hiện tóc" : "Hiện nón",
            "Đổi khu vực",
            "Chức năng",
            "Đăng xuất",
            "Thoát"
        ]

        ForEach(0..<labels.count, id: \.self) { idx in
            let isDisabledRow = (idx == 4)
            let isSel = !isDisabledRow && ((selectedFunctionIndex == idx) || (idx == 5 && showFunctionSubBar))
            Button(action: {
                guard !isDisabledRow else { return }
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
                selectedFunctionIndex = idx
                handleFunctionTap(index: idx)
            }) {
                HStack {
                    Spacer()
                    Text(labels[idx])
                        .font(.system(size: 9.6 * s, weight: .bold))
                        .foregroundColor(isDisabledRow ? nameTextBlue.opacity(0.42) : (isSel ? Color.white : nameTextBlue))
                    Spacer()
                }
                .frame(height: 29.0 * s)
                .background(isSel ? rowSelectedBg : rowBg)
                .overlay(VStack { Spacer(); Rectangle().fill(rowDivider).frame(height: 0.7) })
            }
            .buttonStyle(.plain)
            .disabled(isDisabledRow)
        }
    }

    private func handleFunctionTap(index: Int) {
        if index != 5 {
            showFunctionSubBar = false
        }
        switch index {
        case 0:
            classicAlertMessage = "Không có tin nhắn mới."
        case 1:
            dismissAnimated { onOpenProfile() }
        case 2:
            _ = inventory.toggleHideLobbyIcons()
        case 3:
            _ = inventory.toggleShowHatOverHair()
        case 4:
            break
        case 5:
            withAnimation(.easeOut(duration: 0.18)) {
                showFunctionSubBar.toggle()
            }
        case 6, 7:
            pendingConfirm = PendingConfirmModal(
                message: "Bạn có muốn thoát ra không ?",
                confirmTitle: "Có",
                cancelTitle: "Không",
                isDanger: false,
                onConfirm: {
                    onExitToSelect()
                }
            )
        default:
            break
        }
    }

    // MARK: - Đổi Khu Vực 0..9 (chuẩn video 00:28)

    @ViewBuilder
    private func zonePickerRows(scale s: CGFloat) -> some View {
        ForEach(0..<10, id: \.self) { zIdx in
            let isCurrent = (inventory.currentZone == zIdx)
            let count = (zIdx < Self.sampleZoneCounts.count) ? (isCurrent ? max(1, Self.sampleZoneCounts[zIdx]) : Self.sampleZoneCounts[zIdx]) : 0
            Button(action: {
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
                _ = inventory.setZone(zIdx)
                showZonePicker = false
            }) {
                HStack(spacing: 10.0 * s) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 3.0 * s, style: .continuous)
                            .fill(isCurrent
                                  ? Color(red: 0.72, green: 0.16, blue: 0.12)
                                  : Color(red: 0.24, green: 0.76, blue: 0.22))
                            .overlay(
                                RoundedRectangle(cornerRadius: 3.0 * s, style: .continuous)
                                    .stroke(Color.black.opacity(0.45), lineWidth: 0.8)
                            )
                            .frame(width: 24.0 * s, height: 19.0 * s)

                        Text("\(zIdx)")
                            .font(.system(size: 9.0 * s, weight: .heavy))
                            .foregroundColor(Color.white)
                    }

                    Text("\(count)/24")
                        .font(.system(size: 9.4 * s, weight: .semibold))
                        .foregroundColor(isCurrent ? Color.white : nameTextBlue)

                    Spacer()
                }
                .padding(.horizontal, 8.0 * s)
                .frame(height: 27.5 * s)
                .background(isCurrent ? rowSelectedBg : rowBg)
                .overlay(VStack { Spacer(); Rectangle().fill(rowDivider).frame(height: 0.7) })
            }
            .buttonStyle(.plain)
        }
    }

    // MARK: - Shared Row & Drawers

    @ViewBuilder
    private func itemRowView(item: ShopItemDef, quantity: Int?, meta: ItemSocketMeta, isEquipped: Bool, isInBalo: Bool, isSelected: Bool, scale s: CGFloat) -> some View {
        let isGun = (item.itype == 5 && !item.isFullBodySkin)
        let iconColW: CGFloat = (isGun ? 50.0 : 25.0) * s
        let bgColor: Color = {
            if isSelected { return rowSelectedBg }
            if isEquipped { return equippedRowBg }
            if isInBalo { return baloMarkedBg }
            return rowBg
        }()
        let textColor: Color = isSelected ? Color.white : (isInBalo ? Color(red: 0.24, green: 0.10, blue: 0.02) : nameTextBlue)
        ZStack(alignment: .bottomTrailing) {
            HStack(spacing: 5.5 * s) {
                ZStack(alignment: .bottomTrailing) {
                    AuthenticScaledItemIcon(iconId: item.iconId, isGun: isGun, scale: s, gauntletMask: meta.infinityStoneBitmask)
                        .frame(width: iconColW, height: 23.0 * s)
                    if let q = quantity {
                        Text("\(q)")
                            .font(.system(size: 7.6 * s, weight: .heavy))
                            .foregroundColor(Color.white)
                            .shadow(color: Color.black, radius: 0.3, x: 0.8, y: 0.8)
                            .shadow(color: Color.black, radius: 0.3, x: -0.6, y: -0.6)
                            .offset(x: 2.0 * s, y: 1.0 * s)
                    }
                }
                .frame(width: iconColW, height: 23.0 * s)

                Text(item.name)
                    .font(.system(size: 9.9 * s, weight: (isSelected || isInBalo) ? .bold : .semibold))
                    .foregroundColor(textColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 4.0 * s)

                if meta.hasAnyBadge {
                    SocketPipsRow(meta: meta, scale: s)
                        .padding(.trailing, isEquipped ? 7.0 * s : 2.0 * s)
                }
            }
            .padding(.horizontal, 5.5 * s)
            .frame(height: 26.5 * s)
            .background(bgColor)

            if isEquipped {
                Canvas { context, size in
                    var tri = Path()
                    tri.move(to: CGPoint(x: size.width, y: 0.0))
                    tri.addLine(to: CGPoint(x: size.width, y: size.height))
                    tri.addLine(to: CGPoint(x: 0.0, y: size.height))
                    tri.closeSubpath()
                    context.fill(tri, with: .color(equipGreen))
                }
                .frame(width: 9.5 * s, height: 9.5 * s)
            }
        }
        .overlay(VStack { Spacer(); Rectangle().fill(rowDivider).frame(height: 0.65) })
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func equippedDrawer(slot: EquippedSlotDisplay, item: ShopItemDef, scale s: CGFloat) -> some View {
        let canUnequip = (slot.id == 0 || slot.id == 4 || slot.id == 6)
        let meetsLv = inventory.meetsLevelRequirement(for: item)
        let gemNames = slot.socketMeta.gemIds.compactMap { inventory.itemDef(forId: $0)?.name }
        VStack(spacing: 4.0 * s) {
            VStack(alignment: .leading, spacing: 2.0 * s) {
                ForEach(item.effectiveStatLines(meta: slot.socketMeta), id: \.self) { line in
                    Text(line)
                        .font(.system(size: 9.5 * s, weight: .semibold))
                        .foregroundColor(Color.white)
                        .shadow(color: Color.black.opacity(0.50), radius: 0.4, x: 0.0, y: 0.5)
                }
                Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                    .font(.system(size: 9.3 * s, weight: meetsLv ? .semibold : .bold))
                    .foregroundColor(meetsLv ? Color.white : Color(red: 1.0, green: 0.26, blue: 0.22))
                    .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
                ForEach(slot.socketMeta.techSummaryLines, id: \.self) { tLine in
                    Text(tLine)
                        .font(.system(size: 8.8 * s, weight: .bold))
                        .foregroundColor(Color(red: 0.42, green: 0.96, blue: 0.58))
                }
                if slot.socketMeta.holes > 0 {
                    Text("Lỗ khảm: \(slot.socketMeta.gemIds.count)/\(slot.socketMeta.holes)")
                        .font(.system(size: 8.9 * s, weight: .semibold))
                        .foregroundColor(Color(red: 0.56, green: 0.95, blue: 1.0))
                    if !gemNames.isEmpty {
                        Text(gemNames.joined(separator: " · "))
                            .font(.system(size: 8.6 * s, weight: .medium))
                            .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.45))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle().fill(Color.white.opacity(0.42)).frame(height: 0.7)

            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 9.2 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.28))
                    .shadow(color: Color.black.opacity(0.45), radius: 0.4, x: 0.0, y: 0.5)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if canUnequip {
                ClassicDrawerGoldButton(title: "Tháo ra", width: 64.0 * s, height: 24.0 * s, scale: s) {
                    let msg: String
                    if slot.id == 0 {
                        msg = inventory.unequipHair()
                    } else if slot.id == 4 {
                        msg = inventory.unequipBag()
                    } else {
                        msg = inventory.unequipAccessorySlot()
                    }
                    expandedEquippedSlot = nil
                    if msg.contains("đầy") { classicAlertMessage = msg }
                }
            }
        }
        .padding(.horizontal, 7.0 * s)
        .padding(.vertical, 6.0 * s)
        .background(detailDrawerBg)
    }

    @ViewBuilder
    private func bagDrawer(entry: BagItemEntry, item: ShopItemDef, scale s: CGFloat) -> some View {
        let meetsLv = inventory.meetsLevelRequirement(for: item)
        let gemNames = entry.socketedGemIds.compactMap { inventory.itemDef(forId: $0)?.name }
        VStack(spacing: 4.0 * s) {
            VStack(alignment: .leading, spacing: 2.0 * s) {
                ForEach(inventory.comparedStatLines(for: item, meta: entry.socketMeta, compareWithEquipped: true)) { statLine in
                    Text(statLine.text)
                        .font(.system(size: 9.5 * s, weight: statLine.tone == .neutral ? .semibold : .bold))
                        .foregroundColor(statCompareColor(for: statLine.tone))
                        .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
                }
                Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                    .font(.system(size: 9.3 * s, weight: meetsLv ? .semibold : .bold))
                    .foregroundColor(meetsLv ? Color.white : Color(red: 1.0, green: 0.26, blue: 0.22))
                    .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
                ForEach(entry.socketMeta.techSummaryLines, id: \.self) { tLine in
                    Text(tLine)
                        .font(.system(size: 8.8 * s, weight: .bold))
                        .foregroundColor(Color(red: 0.42, green: 0.96, blue: 0.58))
                }
                if entry.holes > 0 {
                    Text("Lỗ khảm: \(entry.socketedGemIds.count)/\(entry.holes)")
                        .font(.system(size: 8.9 * s, weight: .semibold))
                        .foregroundColor(Color(red: 0.56, green: 0.95, blue: 1.0))
                    if !gemNames.isEmpty {
                        Text(gemNames.joined(separator: " · "))
                            .font(.system(size: 8.6 * s, weight: .medium))
                            .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.45))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle().fill(Color.white.opacity(0.42)).frame(height: 0.7)

            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 9.2 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.28))
                    .shadow(color: Color.black.opacity(0.45), radius: 0.4, x: 0.0, y: 0.5)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            let inBalo = inventory.isEntryInBalo(entry.id)
            let canPackBalo = inventory.canPackIntoBalo(entry: entry)

            VStack(spacing: 4.0 * s) {
                HStack(spacing: 4.5 * s) {
                    Spacer(minLength: 0.0)
                    if item.isSocketableEquipment {
                        ClassicDrawerGoldButton(title: "Trang bị", width: 54.0 * s, height: 24.0 * s, scale: s) {
                            if !inventory.meetsLevelRequirement(for: item) {
                                classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để trang bị \(item.name)."
                                return
                            }
                            _ = inventory.equip(entry: entry)
                            expandedBagSlotIndex = nil
                        }
                        if item.itype == 5 && !item.isFullBodySkin {
                            if inBalo {
                                ClassicDrawerGoldButton(title: "Bỏ balô", width: 52.0 * s, height: 24.0 * s, scale: s) {
                                    _ = inventory.unpackEntryFromCombatBalo(entryId: entry.id)
                                }
                            } else if canPackBalo {
                                ClassicDrawerGoldButton(title: "Cất balô", width: 54.0 * s, height: 24.0 * s, scale: s) {
                                    let res = inventory.packIntoCombatBalo(entry: entry)
                                    if !res.ok { classicAlertMessage = res.message }
                                }
                            }
                        }
                    } else if item.isLobbyConsumable {
                        ClassicDrawerGoldButton(title: "Sử dụng", width: 58.0 * s, height: 24.0 * s, scale: s) {
                            if !inventory.meetsLevelRequirement(for: item) {
                                classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để dùng \(item.name)."
                                return
                            }
                            let msg = inventory.useItem(entry: entry)
                            if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                                expandedBagSlotIndex = nil
                            }
                            if !msg.isEmpty { classicAlertMessage = msg }
                        }
                    } else if item.isPackableBattleItem {
                        if canPackBalo {
                            ClassicDrawerGoldButton(title: "Cất balô", width: 56.0 * s, height: 24.0 * s, scale: s) {
                                let res = inventory.packIntoCombatBalo(entry: entry)
                                if !res.ok { classicAlertMessage = res.message }
                            }
                        }
                        if inBalo {
                            ClassicDrawerGoldButton(title: "Bỏ balô", width: 54.0 * s, height: 24.0 * s, scale: s) {
                                _ = inventory.unpackEntryFromCombatBalo(entryId: entry.id)
                            }
                        }
                    }
                    ClassicDrawerGoldButton(title: "Cất rương", width: 56.0 * s, height: 24.0 * s, scale: s) {
                        let msg = inventory.storeInChest(entry: entry)
                        if msg.contains("balô") || msg.contains("đầy") {
                            classicAlertMessage = msg
                        } else {
                            expandedBagSlotIndex = nil
                        }
                    }
                    ClassicDrawerGoldButton(title: "Bán", width: 42.0 * s, height: 24.0 * s, scale: s) {
                        if inventory.isEntryInBalo(entry.id) {
                            classicAlertMessage = "Vật phẩm đã cất vào balô, bỏ ra khỏi balô rồi mới bán được."
                            return
                        }
                        if !entry.socketedGemIds.isEmpty {
                            classicAlertMessage = "Cần tháo ngọc ở NPC Tiến sĩ trước khi bán \(item.name)."
                            return
                        }
                        pendingConfirm = PendingConfirmModal(
                            message: "Bạn có chắc muốn bán \(item.name) không?",
                            confirmTitle: "Đồng ý",
                            cancelTitle: "Hủy bỏ",
                            isDanger: false,
                            onConfirm: {
                                let msg = inventory.sell(entry: entry)
                                if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                                    expandedBagSlotIndex = nil
                                }
                                classicAlertMessage = msg
                            }
                        )
                    }
                    Spacer(minLength: 0.0)
                }
            }
        }
        .padding(.horizontal, 6.0 * s)
        .padding(.vertical, 6.0 * s)
        .background(detailDrawerBg)
    }

    @ViewBuilder
    private func emptyRow(isEquippedSlot: Bool = false, scale s: CGFloat) -> some View {
        Rectangle()
            .fill(isEquippedSlot ? equippedRowBg : rowBg)
            .frame(height: 26.5 * s)
            .overlay(VStack { Spacer(); Rectangle().fill(rowDivider).frame(height: 0.65) })
    }

    @ViewBuilder
    private func footerBar(scale s: CGFloat) -> some View {
        HStack(spacing: 8.0 * s) {
            HStack(spacing: 4.0 * s) {
                if let xuImg = Army3AssetStore.shared.uiImage(named: "imgMoney.png") {
                    Image(uiImage: xuImg).resizable().scaledToFit().frame(width: 14.0 * s, height: 14.0 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.xu))
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(priceYellow)
            }
            Spacer()
            HStack(spacing: 4.0 * s) {
                if let gemImg = Army3AssetStore.shared.uiImage(named: "imgDiamond.png") {
                    Image(uiImage: gemImg).resizable().scaledToFit().frame(width: 14.0 * s, height: 14.0 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.ngoc))
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(Color(red: 0.72, green: 0.94, blue: 1.0))
            }
        }
        .padding(.horizontal, 9.0 * s)
        .frame(height: 24.0 * s)
        .background(headerNavy)
    }

}

// MARK: - 4. Bảng THÔNG TIN CÁ NHÂN 2 Cột Chuẩn 100% Video Gốc (00:16)

struct CharacterProfileView: View {
    let playerName: String
    @ObservedObject var inventory: PlayerInventoryStore
    let onOpenPotential: () -> Void
    let onClose: () -> Void

    @State private var isPresented: Bool = false
    @State private var isClosing: Bool = false

    private let outerBg = Color(red: 29.0 / 255.0, green: 71.0 / 255.0, blue: 103.0 / 255.0)
    private let topBarBg = Color(red: 36.0 / 255.0, green: 84.0 / 255.0, blue: 120.0 / 255.0)
    private let cardBg = Color(red: 43.0 / 255.0, green: 83.0 / 255.0, blue: 115.0 / 255.0)
    private let cardHeaderBg = Color(red: 33.0 / 255.0, green: 69.0 / 255.0, blue: 99.0 / 255.0)
    private let cardBorder = Color(red: 82.0 / 255.0, green: 148.0 / 255.0, blue: 192.0 / 255.0).opacity(0.60)
    private let rowSeparator = Color.white.opacity(0.11)
    private let labelCyan = Color(red: 192.0 / 255.0, green: 230.0 / 255.0, blue: 248.0 / 255.0)
    private let valueGold = Color(red: 1.0, green: 0.85, blue: 0.24)
    private let bonusAmber = Color(red: 0.98, green: 0.72, blue: 0.20)

    private var displayName: String {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Chiến Binh" : trimmed
    }

    private func formatPercent(_ val: Double) -> String {
        let rounded = (val * 10.0).rounded() / 10.0
        if abs(rounded - rounded.rounded()) < 0.05 {
            return "\(Int(rounded.rounded()))%"
        }
        return String(format: "%.1f%%", rounded)
    }

    var body: some View {
        let summary = inventory.computedCombatSummary()

        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let leadPad = max(proxy.safeAreaInsets.leading + 8.0, 18.0 * s)
            let trailPad = max(proxy.safeAreaInsets.trailing + 8.0, 18.0 * s)

            VStack(spacing: 0.0) {
                // 1. Thanh tiêu đề trên cùng: 12+ (trái) · THÔNG TIN CÁ NHÂN (giữa) · Nút X vàng (phải)
                ZStack {
                    Text("THÔNG TIN CÁ NHÂN")
                        .font(.system(size: 13.5 * s, weight: .bold))
                        .foregroundColor(Color(red: 0.84, green: 0.92, blue: 0.98))

                    HStack {
                        if let ageImg = Army3AssetStore.shared.uiImage(named: "12+.png") {
                            Image(uiImage: ageImg)
                                .resizable()
                                .interpolation(.high)
                                .scaledToFit()
                                .frame(width: 22.0 * s, height: 22.0 * s)
                        }
                        Spacer()
                        ClassicDrawerGoldButton(title: "X", width: 24.0 * s, height: 24.0 * s, scale: s) {
                            dismissAnimated { onClose() }
                        }
                    }
                    .padding(.leading, leadPad)
                    .padding(.trailing, trailPad)
                }
                .frame(height: 36.0 * s)
                .background(topBarBg)
                .overlay(
                    VStack {
                        Spacer()
                        Rectangle().fill(Color.white.opacity(0.18)).frame(height: 1.0)
                    }
                )

                // 2. Nội dung 2 cột bằng nhau chuẩn video gốc (00:16)
                ScrollView(.vertical, showsIndicators: false) {
                    HStack(alignment: .top, spacing: 10.0 * s) {
                        leftOverviewCard(summary: summary, scale: s)
                        rightStatsCard(summary: summary, scale: s)
                    }
                    .padding(.leading, leadPad)
                    .padding(.trailing, trailPad)
                    .padding(.vertical, 10.0 * s)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(outerBg)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .background(outerBg)
            .scaleEffect(isPresented ? 1.0 : 0.94)
            .opacity(isPresented ? 1.0 : 0.0)
            .animation(.easeOut(duration: 0.20), value: isPresented)
            .onAppear {
                DispatchQueue.main.async {
                    isPresented = true
                }
            }
        }
        .ignoresSafeArea(.all)
    }

    private func dismissAnimated(_ completion: @escaping () -> Void) {
        guard !isClosing else { return }
        isClosing = true
        isPresented = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.18) {
            completion()
        }
    }

    // MARK: - Cột Trái (Tên · Quân hàm · Lv/EXP · 7 dòng chỉ số chiến đấu)

    @ViewBuilder
    private func leftOverviewCard(summary: CharacterCombatSummary, scale s: CGFloat) -> some View {
        VStack(spacing: 0.0) {
            // Tên nhân vật màu vàng & Quân hàm màu trắng căn giữa
            VStack(spacing: 2.0 * s) {
                Text(displayName)
                    .font(.system(size: 11.4 * s, weight: .bold))
                    .foregroundColor(valueGold)
                    .lineLimit(1)
                Text(summary.rankName)
                    .font(.system(size: 9.6 * s, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.92))
                    .lineLimit(1)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 6.5 * s)
            .background(cardHeaderBg)
            .overlay(VStack { Spacer(); Rectangle().fill(rowSeparator).frame(height: 0.8) })

            // Thanh Lv & tiến độ EXP màu xanh dương (0% để trống hẳn chuẩn $qQd::$wMF, chỉ tô xanh khi > 0%)
            VStack(alignment: .leading, spacing: 3.5 * s) {
                Text("Lv: \(inventory.playerLevel) (\(summary.expPercent)%)")
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(Color.white)

                GeometryReader { barGeo in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color(red: 18.0 / 255.0, green: 36.0 / 255.0, blue: 56.0 / 255.0))
                            .overlay(
                                Capsule().stroke(Color.white.opacity(0.22), lineWidth: 0.7)
                            )
                        if summary.expPercent > 0 {
                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(red: 0.25, green: 0.78, blue: 1.0), Color(red: 0.08, green: 0.54, blue: 0.90)],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(width: max(4.0 * s, barGeo.size.width * CGFloat(summary.expPercent) / 100.0))
                        }
                    }
                }
                .frame(height: 7.0 * s)
            }
            .padding(.horizontal, 10.0 * s)
            .padding(.vertical, 6.0 * s)
            .overlay(VStack { Spacer(); Rectangle().fill(rowSeparator).frame(height: 0.8) })

            // Dòng 1: Sức mạnh + KDA
            HStack(spacing: 5.0 * s) {
                profileRowGlyph(imageName: nil, systemName: "bolt.circle.fill", tint: Color(red: 0.44, green: 0.88, blue: 1.0), scale: s)
                Text("Sức mạnh")
                    .font(.system(size: 9.2 * s, weight: .medium))
                    .foregroundColor(labelCyan)
                Spacer(minLength: 4.0 * s)
                Text("\(summary.powerScore)")
                    .font(.system(size: 9.6 * s, weight: .bold))
                    .foregroundColor(valueGold)
                Image(systemName: "shield.lefthalf.filled")
                    .font(.system(size: 9.0 * s, weight: .bold))
                    .foregroundColor(Color(red: 0.96, green: 0.74, blue: 0.26))
                Text("KDA")
                    .font(.system(size: 8.6 * s, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.84))
                Text(summary.kdaText)
                    .font(.system(size: 9.4 * s, weight: .bold))
                    .foregroundColor(valueGold)
            }
            .padding(.horizontal, 10.0 * s)
            .frame(height: 25.0 * s)
            .overlay(VStack { Spacer(); Rectangle().fill(rowSeparator).frame(height: 0.7) })

            // Dòng 2..7 chuẩn thứ tự video 00:16
            leftStatRow(
                imageName: "stat_0.png",
                systemName: "heart.fill",
                tint: Color(red: 1.0, green: 0.35, blue: 0.38),
                label: "Máu",
                value: PlayerInventoryStore.formatCurrency(summary.maxHP),
                scale: s
            )
            leftStatRow(
                imageName: "stat_2.png",
                systemName: "scope",
                tint: Color(red: 1.0, green: 0.52, blue: 0.28),
                label: "Sát thương",
                value: summary.bullets > 1 ? "\(summary.damage) (×\(summary.bullets))" : "\(summary.damage)",
                scale: s
            )
            leftStatRow(
                imageName: "stat_1.png",
                systemName: "shield.fill",
                tint: Color(red: 0.35, green: 0.80, blue: 1.0),
                label: "Giảm sát thương",
                value: summary.defReductionPct >= 50.0 ? "50% (tối đa)" : formatPercent(summary.defReductionPct),
                scale: s
            )
            leftStatRow(
                imageName: "stat_5.png",
                systemName: "hare.fill",
                tint: Color(red: 0.48, green: 0.92, blue: 0.62),
                label: "Nạp đạn / Di chuyển",
                value: "\(summary.reloadTime) / \(summary.movePx)",
                scale: s
            )
            leftStatRow(
                imageName: "stat_3.png",
                systemName: "sparkles",
                tint: valueGold,
                label: "Tỉ lệ may mắn",
                value: summary.luckPct >= 75.0 ? "75% (tối đa)" : "\(Int(summary.luckPct.rounded()))%",
                scale: s
            )
            leftStatRow(
                imageName: nil,
                systemName: "trophy.fill",
                tint: Color(red: 1.0, green: 0.82, blue: 0.24),
                label: "Tổng trận / Thắng",
                value: "\(summary.totalMatches) / \(summary.totalWins)",
                scale: s,
                showDivider: (inventory.potentialPoints > 0 || summary.gauntletEquipped || summary.piercePct > 0 || summary.lifestealPct > 0 || summary.regenPct > 0)
            )

            // Dòng phụ gọn gàng nếu còn Điểm tiềm năng hoặc đang đeo Găng vô cực / Đá thiên hà
            if inventory.potentialPoints > 0 {
                HStack(spacing: 6.0 * s) {
                    Text("Điểm tiềm năng: \(inventory.potentialPoints)")
                        .font(.system(size: 8.6 * s, weight: .semibold))
                        .foregroundColor(valueGold)
                    Spacer()
                    ClassicDrawerGoldButton(title: "Cộng", width: 44.0 * s, height: 19.0 * s, scale: s) {
                        dismissAnimated { onOpenPotential() }
                    }
                }
                .padding(.horizontal, 10.0 * s)
                .frame(height: 25.0 * s)
                .overlay(VStack { Spacer(); Rectangle().fill(rowSeparator).frame(height: 0.7) })
            }

            if summary.gauntletEquipped {
                HStack(spacing: 5.0 * s) {
                    AuthenticScaledItemIcon(iconId: 9940, isGun: false, scale: s * 0.72, gauntletMask: summary.gauntletBitmask)
                    Text("Găng vô cực (\(summary.gauntletStoneCount)/6)")
                        .font(.system(size: 8.4 * s, weight: .bold))
                        .foregroundColor(valueGold)
                    Spacer()
                    Text("\(summary.gauntletStoneCount >= 2 ? "2✓" : "2○") \(summary.gauntletStoneCount >= 4 ? "4✓" : "4○") \(summary.gauntletStoneCount >= 6 ? "6✓" : "6○")")
                        .font(.system(size: 8.2 * s, weight: .bold))
                        .foregroundColor(summary.gauntletStoneCount >= 2 ? Color(red: 0.45, green: 0.96, blue: 0.56) : Color.white.opacity(0.45))
                }
                .padding(.horizontal, 10.0 * s)
                .frame(height: 24.0 * s)
            }
        }
        .frame(maxWidth: .infinity)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                .stroke(cardBorder, lineWidth: 1.0)
        )
    }

    // MARK: - Cột Phải (Bảng Chỉ số: Gốc · Tăng thêm + Exp cộng thêm trận)

    @ViewBuilder
    private func rightStatsCard(summary: CharacterCombatSummary, scale s: CGFloat) -> some View {
        VStack(spacing: 0.0) {
            Text("Chỉ số")
                .font(.system(size: 10.8 * s, weight: .bold))
                .foregroundColor(Color.white)
                .frame(maxWidth: .infinity)
                .frame(height: 28.0 * s)
                .background(cardHeaderBg)
                .overlay(VStack { Spacer(); Rectangle().fill(rowSeparator).frame(height: 0.8) })

            HStack(spacing: 4.0 * s) {
                Spacer()
                Text("Gốc")
                    .font(.system(size: 8.8 * s, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.84))
                    .frame(width: 56.0 * s, alignment: .trailing)
                Text("Tăng thêm")
                    .font(.system(size: 8.8 * s, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.84))
                    .frame(width: 68.0 * s, alignment: .trailing)
            }
            .padding(.horizontal, 10.0 * s)
            .frame(height: 23.0 * s)
            .background(cardHeaderBg.opacity(0.55))
            .overlay(VStack { Spacer(); Rectangle().fill(rowSeparator).frame(height: 0.8) })

            ForEach(summary.rows) { row in
                let rawSum = row.baseValue + row.bonusFlat
                HStack(spacing: 5.0 * s) {
                    profileRowGlyph(imageName: row.iconFilename, systemName: "circle.fill", tint: labelCyan, scale: s)
                    Text(row.name)
                        .font(.system(size: 9.2 * s, weight: .medium))
                        .foregroundColor(labelCyan)
                        .lineLimit(1)
                    Spacer(minLength: 4.0 * s)
                    Text(PlayerInventoryStore.formatCurrency(rawSum))
                        .font(.system(size: 9.4 * s, weight: .bold))
                        .foregroundColor(Color.white)
                        .frame(width: 56.0 * s, alignment: .trailing)
                    Text(row.bonusPct > 0 ? "+\(row.bonusPct)%" : "0%")
                        .font(.system(size: 9.4 * s, weight: .bold))
                        .foregroundColor(row.bonusPct > 0 ? bonusAmber : Color.white.opacity(0.75))
                        .frame(width: 68.0 * s, alignment: .trailing)
                }
                .padding(.horizontal, 10.0 * s)
                .frame(height: 26.5 * s)
                .overlay(VStack { Spacer(); Rectangle().fill(rowSeparator).frame(height: 0.7) })
            }

            // Dòng 7: Exp cộng thêm (trận) dùng exp.png chuẩn video 00:16
            HStack(spacing: 5.0 * s) {
                profileRowGlyph(imageName: "exp.png", systemName: "star.fill", tint: valueGold, scale: s)
                Text("Exp cộng thêm (trận)")
                    .font(.system(size: 9.0 * s, weight: .medium))
                    .foregroundColor(labelCyan)
                    .lineLimit(1)
                Spacer(minLength: 4.0 * s)
                Text(summary.expBonusPct > 0 ? "+\(summary.expBonusPct)%" : "0%")
                    .font(.system(size: 9.4 * s, weight: .bold))
                    .foregroundColor(summary.expBonusPct > 0 ? valueGold : Color.white.opacity(0.75))
                    .frame(width: 68.0 * s, alignment: .trailing)
            }
            .padding(.horizontal, 10.0 * s)
            .frame(height: 26.5 * s)

            if summary.luckOverflow > 0 {
                Text("May mắn thừa \(PlayerInventoryStore.formatCurrency(summary.luckOverflow)) điểm gốc")
                    .font(.system(size: 8.2 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.56, blue: 0.30))
                    .frame(maxWidth: .infinity)
                    .frame(height: 20.0 * s)
                    .overlay(VStack { Rectangle().fill(rowSeparator).frame(height: 0.7); Spacer() })
            }

            if summary.defOverflow > 0 {
                Text("Phòng thủ thừa \(PlayerInventoryStore.formatCurrency(summary.defOverflow)) điểm gốc")
                    .font(.system(size: 8.2 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.56, blue: 0.30))
                    .frame(maxWidth: .infinity)
                    .frame(height: 20.0 * s)
                    .overlay(VStack { Rectangle().fill(rowSeparator).frame(height: 0.7); Spacer() })
            }

            if summary.piercePct > 0 || summary.lifestealPct > 0 || summary.regenPct > 0 {
                let extras: [String] = [
                    summary.piercePct > 0 ? "Xuyên giáp +\(summary.piercePct)%" : nil,
                    summary.lifestealPct > 0 ? "Hút máu +\(summary.lifestealPct)%" : nil,
                    summary.regenPct > 0 ? "Hồi ST +\(summary.regenPct)%" : nil
                ].compactMap { $0 }

                HStack {
                    Text(extras.joined(separator: " · "))
                        .font(.system(size: 8.1 * s, weight: .semibold))
                        .foregroundColor(Color(red: 0.48, green: 0.96, blue: 1.0))
                        .lineLimit(1)
                    Spacer()
                }
                .padding(.horizontal, 10.0 * s)
                .frame(height: 22.0 * s)
                .overlay(VStack { Rectangle().fill(rowSeparator).frame(height: 0.7); Spacer() })
            }
        }
        .frame(maxWidth: .infinity)
        .background(cardBg)
        .clipShape(RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                .stroke(cardBorder, lineWidth: 1.0)
        )
    }

    @ViewBuilder
    private func leftStatRow(
        imageName: String?,
        systemName: String,
        tint: Color,
        label: String,
        value: String,
        scale s: CGFloat,
        showDivider: Bool = true
    ) -> some View {
        HStack(spacing: 5.0 * s) {
            profileRowGlyph(imageName: imageName, systemName: systemName, tint: tint, scale: s)
            Text(label)
                .font(.system(size: 9.2 * s, weight: .medium))
                .foregroundColor(labelCyan)
                .lineLimit(1)
            Spacer(minLength: 4.0 * s)
            Text(value)
                .font(.system(size: 9.6 * s, weight: .bold))
                .foregroundColor(valueGold)
                .lineLimit(1)
        }
        .padding(.horizontal, 10.0 * s)
        .frame(height: 25.0 * s)
        .overlay(
            Group {
                if showDivider {
                    VStack { Spacer(); Rectangle().fill(rowSeparator).frame(height: 0.7) }
                }
            }
        )
    }

    @ViewBuilder
    private func profileRowGlyph(imageName: String?, systemName: String, tint: Color, scale s: CGFloat) -> some View {
        if let name = imageName, let img = Army3AssetStore.shared.uiImage(named: name) {
            Image(uiImage: img)
                .resizable()
                .interpolation(.high)
                .scaledToFit()
                .frame(width: 13.5 * s, height: 13.5 * s)
        } else {
            Image(systemName: systemName)
                .font(.system(size: 11.0 * s, weight: .bold))
                .foregroundColor(tint)
                .frame(width: 13.5 * s, height: 13.5 * s)
        }
    }
}

// MARK: - 5. Xưởng NPC Tiến Sĩ Chuẩn Gốc (4 Tab: Đục lỗ · Đính ngọc · Nhập ngọc · Tháo ngọc)

struct DoctorWorkshopView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    @State private var activeTab: DoctorWorkshopTab
    let onClose: () -> Void

    // Các ô nguyên liệu trên bàn chế tác bên trái
    @State private var selectedEquip: EquipmentRef? = nil
    @State private var selectedHammerId: UUID? = nil
    @State private var selectedSocketGemId: UUID? = nil

    // Tab Nhập ngọc (Ghép 5 viên cùng loại, cùng cấp)
    @State private var selectedMergeGemId: UUID? = nil
    @State private var selectedLuckStoneId: UUID? = nil
    @State private var selectedInsuranceId: UUID? = nil

    @State private var hammerAnimToggle: Bool = false
    @State private var classicAlertMessage: String? = nil
    @State private var isPresented: Bool = false
    @State private var isClosing: Bool = false

    private let headerNavy = Color(red: 0.0 / 255.0, green: 64.0 / 255.0, blue: 114.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let equippedRowBg = Color(red: 217.0 / 255.0, green: 236.0 / 255.0, blue: 255.0 / 255.0)
    private let rowBg = Color(red: 177.0 / 255.0, green: 223.0 / 255.0, blue: 242.0 / 255.0)
    private let rowSelectedBg = Color(red: 0.0 / 255.0, green: 96.0 / 255.0, blue: 149.0 / 255.0)
    private let baloMarkedBg = Color(red: 255.0 / 255.0, green: 170.0 / 255.0, blue: 51.0 / 255.0)
    private let workshopBg = Color(red: 14.0 / 255.0, green: 52.0 / 255.0, blue: 80.0 / 255.0)
    private let slotCardBg = Color(red: 27.0 / 255.0, green: 79.0 / 255.0, blue: 114.0 / 255.0)
    private let rowDivider = Color(red: 122.0 / 255.0, green: 186.0 / 255.0, blue: 214.0 / 255.0)
    private let nameTextBlue = Color(red: 14.0 / 255.0, green: 62.0 / 255.0, blue: 102.0 / 255.0)
    private let equipGreen = Color(red: 58.0 / 255.0, green: 218.0 / 255.0, blue: 72.0 / 255.0)
    private let priceYellow = Color(red: 1.0, green: 0.92, blue: 0.22)

    init(initialTab: DoctorWorkshopTab, inventory: PlayerInventoryStore, onClose: @escaping () -> Void) {
        self.inventory = inventory
        self.onClose = onClose
        _activeTab = State(initialValue: initialTab)
    }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let leftW = min(max(proxy.size.width * 0.34, 240.0 * s), 300.0 * s)
            let rightW = min(max(proxy.size.width * 0.285, 200.0 * s), 246.0 * s)

            HStack(spacing: 0.0) {
                leftWorkshopPanel(width: leftW, scale: s)
                    .offset(x: isPresented ? 0.0 : -(leftW + 16.0))
                    .animation(.easeOut(duration: 0.22), value: isPresented)

                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismissAnimated()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                rightInventoryPickerPanel(width: rightW, scale: s)
                    .offset(x: isPresented ? 0.0 : (rightW + 16.0))
                    .animation(.easeOut(duration: 0.22), value: isPresented)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .onAppear {
                DispatchQueue.main.async {
                    isPresented = true
                }
            }
            .overlay(
                Group {
                    if let alertMsg = classicAlertMessage {
                        ArmyClassicAlertDialog(message: alertMsg, scale: s) {
                            classicAlertMessage = nil
                        }
                    }
                }
            )
        }
        .ignoresSafeArea(.all)
    }

    private func dismissAnimated() {
        guard !isClosing else { return }
        isClosing = true
        isPresented = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
            onClose()
        }
    }

    // MARK: - Left Workshop Panel
    @ViewBuilder
    private func leftWorkshopPanel(width: CGFloat, scale s: CGFloat) -> some View {
        VStack(spacing: 0.0) {
            // 1. 4 Tab Tiến sĩ chuẩn gốc
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5.0 * s) {
                    ForEach(DoctorWorkshopTab.allCases) { tab in
                        ShopTabPillButton(title: tab.tabLabel, isSelected: activeTab == tab, scale: s) {
                            activeTab = tab
                            clearSelectionsForTabSwitch()
                        }
                    }
                }
                .padding(.horizontal, 6.0 * s)
                .padding(.vertical, 3.5 * s)
            }
            .frame(height: 35.0 * s)
            .background(headerNavy)

            // 2. Thanh phụ cyan
            HStack(spacing: 5.0 * s) {
                if let badge12 = Army3AssetStore.shared.uiImage(named: "12+.png") {
                    Image(uiImage: badge12).resizable().scaledToFit().frame(width: 15.0 * s, height: 15.0 * s)
                }
                Text(activeTab.headerTitle)
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(Color.white)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 6.0 * s)
            .frame(height: 22.0 * s)
            .background(subBarCyan)

            // 3. Nội dung từng tab
            ScrollView(.vertical, showsIndicators: true) {
                VStack(spacing: 8.0 * s) {
                    switch activeTab {
                    case .ducLo:
                        ducLoContent(scale: s)
                    case .dinhNgoc:
                        dinhNgocContent(scale: s)
                    case .nhapNgoc:
                        nhapNgocContent(scale: s)
                    case .thaoNgoc:
                        thaoNgocContent(scale: s)
                    case .ghepGang:
                        ghepGangContent(scale: s)
                    }
                }
                .padding(8.5 * s)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(workshopBg)

            // 4. Footer Xu/Ngọc
            footerCurrency(scale: s)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .overlay(HStack { Spacer(); Rectangle().fill(headerNavy).frame(width: 1.5) })
    }

    // --- Helper hiển thị 4 lỗ (đồ thường) hoặc 6 lỗ (Găng vô cực) gọn gàng ---
    @ViewBuilder
    private func socketGridView(meta: ItemSocketMeta, maxHoles: Int, scale s: CGFloat) -> some View {
        if maxHoles == 6 {
            VStack(spacing: 5.0 * s) {
                HStack(spacing: 8.0 * s) {
                    ForEach(0..<3, id: \.self) { idx in
                        socketDetailCell(meta: meta, index: idx, scale: s)
                    }
                }
                HStack(spacing: 8.0 * s) {
                    ForEach(3..<6, id: \.self) { idx in
                        socketDetailCell(meta: meta, index: idx, scale: s)
                    }
                }
            }
        } else {
            HStack(spacing: 6.0 * s) {
                ForEach(0..<4, id: \.self) { idx in
                    socketDetailCell(meta: meta, index: idx, scale: s)
                }
            }
        }
    }

    // --- Tab 1: ĐỤC LỖ (4 lỗ đồ thường & 6 lỗ Găng vô cực) ---
    @ViewBuilder
    private func ducLoContent(scale s: CGFloat) -> some View {
        let eqDef = selectedEquip.flatMap { inventory.itemDef(for: $0) }
        let eqMeta = selectedEquip.map { inventory.socketMeta(for: $0) } ?? .empty
        let isGauntlet = eqDef?.isInfinityGauntlet ?? false
        let maxHoles = eqDef?.maxSocketHoles ?? 4
        let hammerEntry = selectedHammerId.flatMap { hid in inventory.bagEntries.first(where: { $0.id == hid }) }
        let hammerDef = hammerEntry.flatMap { inventory.itemDef(forId: $0.itemId) }

        HStack(spacing: 8.0 * s) {
            workshopSlotBox(
                title: "Ô trang bị",
                item: eqDef,
                badge: eqDef != nil ? "\(eqMeta.holes)/\(maxHoles) lỗ" : nil,
                gauntletMask: eqMeta.infinityStoneBitmask,
                scale: s
            ) {
                selectedEquip = nil
            }

            if let buaImg = Army3AssetStore.shared.uiImage(named: hammerAnimToggle ? "bua1.png" : "bua0.png") {
                Image(uiImage: buaImg)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 24.0 * s, height: 24.0 * s)
            } else {
                Text("+")
                    .font(.system(size: 13.0 * s, weight: .bold))
                    .foregroundColor(Color.white)
            }

            workshopSlotBox(
                title: "Ô búa",
                item: hammerDef,
                badge: hammerEntry != nil ? "x\(hammerEntry!.quantity)" : nil,
                scale: s
            ) {
                selectedHammerId = nil
            }
        }

        if eqDef != nil {
            VStack(spacing: 4.5 * s) {
                socketGridView(meta: eqMeta, maxHoles: maxHoles, scale: s)

                if eqMeta.holes < maxHoles {
                    let rate = inventory.punchHoleRate(currentHoles: eqMeta.holes, isGauntlet: isGauntlet)
                    let xuCost = inventory.punchHoleXuCost(currentHoles: eqMeta.holes, isGauntlet: isGauntlet)
                    let reqName = (isGauntlet || eqMeta.holes >= 3) ? "Búa hợp kim" : "Búa chuyên dụng"
                    let costTail = xuCost > 0 ? " + \(PlayerInventoryStore.formatCurrency(xuCost)) xu" : ""
                    Text("Đục lỗ \(eqMeta.holes + 1)/\(maxHoles): tỉ lệ \(rate)% · Cần 1 \(reqName)\(costTail)")
                        .font(.system(size: 8.2 * s, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.36))
                        .multilineTextAlignment(.center)
                } else {
                    Text("\(isGauntlet ? "Găng vô cực" : "Trang bị") đã đạt tối đa \(maxHoles) lỗ.")
                        .font(.system(size: 8.5 * s, weight: .semibold))
                        .foregroundColor(Color(red: 0.48, green: 0.96, blue: 0.58))
                }
            }
            .padding(6.0 * s)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(slotCardBg))
        }

        if let eq = selectedEquip, let hid = selectedHammerId, eqMeta.holes < maxHoles {
            ClassicDrawerGoldButton(title: "Đục lỗ", width: 84.0 * s, height: 27.0 * s, scale: s) {
                hammerAnimToggle.toggle()
                let res = inventory.punchHole(target: eq, hammerEntryId: hid)
                if inventory.bagEntries.first(where: { $0.id == hid }) == nil {
                    selectedHammerId = nil
                }
                showResult(res.message, ok: res.ok)
            }
        }

        guideBox(
            lines: [
                "- Đồ thường: Lỗ 1–3 dùng Búa chuyên dụng (90%/65%/40%); Lỗ 4 dùng Búa hợp kim (30%).",
                "- Găng vô cực (6 lỗ): Cả 6 lỗ dùng 1 Búa hợp kim + Xu (100k → 1.2M xu), tỉ lệ 55% → 40% → 28% → 18% → 12% → 7%.",
                "- Đục lỗ không dùng Đá may mắn · Thất bại mất búa + xu, không tụt lỗ cũ."
            ],
            scale: s
        )
    }

    // --- Tab 2: ĐÍNH NGỌC (Ngọc thường / Đá sao / Đá thiên hà / 6 Đá vô cực) ---
    @ViewBuilder
    private func dinhNgocContent(scale s: CGFloat) -> some View {
        let eqDef = selectedEquip.flatMap { inventory.itemDef(for: $0) }
        let eqMeta = selectedEquip.map { inventory.socketMeta(for: $0) } ?? .empty
        let isGauntlet = eqDef?.isInfinityGauntlet ?? false
        let maxHoles = eqDef?.maxSocketHoles ?? 4
        let gemEntry = selectedSocketGemId.flatMap { gid in inventory.bagEntries.first(where: { $0.id == gid }) }
        let gemDef = gemEntry.flatMap { inventory.itemDef(forId: $0.itemId) }

        HStack(spacing: 8.0 * s) {
            workshopSlotBox(
                title: "Ô trang bị",
                item: eqDef,
                badge: eqDef != nil ? "\(eqMeta.gemIds.count)/\(eqMeta.holes) lỗ" : nil,
                gauntletMask: eqMeta.infinityStoneBitmask,
                scale: s
            ) {
                selectedEquip = nil
            }

            Text("+")
                .font(.system(size: 14.0 * s, weight: .bold))
                .foregroundColor(Color(red: 0.56, green: 0.94, blue: 1.0))

            workshopSlotBox(
                title: isGauntlet ? "Đá vô cực" : "Ô ngọc",
                item: gemDef,
                badge: gemEntry != nil ? "x\(gemEntry!.quantity)" : nil,
                scale: s
            ) {
                selectedSocketGemId = nil
            }
        }

        if eqDef != nil {
            VStack(spacing: 4.5 * s) {
                socketGridView(meta: eqMeta, maxHoles: maxHoles, scale: s)
                if isGauntlet {
                    let c = eqMeta.distinctInfinityStoneCount
                    Text("Mốc Găng vô cực: \(c >= 2 ? "✓" : "○") 2 đá  ·  \(c >= 4 ? "✓" : "○") 4 đá  ·  \(c >= 6 ? "✓" : "○") 6 đá")
                        .font(.system(size: 7.9 * s, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.88, blue: 0.34))
                }
            }
            .padding(6.0 * s)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(slotCardBg))
        }

        if let eq = selectedEquip, let gDef = gemDef {
            let check = inventory.canSocket(gemItem: gDef, into: eq)
            Text(check.reason)
                .font(.system(size: 8.3 * s, weight: .semibold))
                .foregroundColor(check.ok ? Color(red: 0.48, green: 0.96, blue: 0.58) : Color(red: 1.0, green: 0.55, blue: 0.48))
                .multilineTextAlignment(.center)

            if check.ok, let gid = selectedSocketGemId {
                ClassicDrawerGoldButton(title: "Đính ngọc", width: 86.0 * s, height: 27.0 * s, scale: s) {
                    let res = inventory.socketGem(target: eq, gemEntryId: gid)
                    if inventory.bagEntries.first(where: { $0.id == gid }) == nil {
                        selectedSocketGemId = nil
                    }
                    showResult(res.message, ok: res.ok)
                }
            }
        }

        guideBox(
            lines: [
                "- Đính luôn thành công 100%, trừ 1 viên ngọc/đá.",
                "- Đồ thường: Lỗ 1–3 ngọc thường; Lỗ 4 Đá sao hoặc Đá thiên hà đúng lớp đồ.",
                "- Găng vô cực: Mỗi lỗ khảm 1 Đá vô cực khác loại (đủ 2 / 4 / 6 viên mở nội tại đặc biệt)."
            ],
            scale: s
        )
    }

    // --- Tab 3: NHẬP NGỌC (GHÉP NGỌC — ĐÁ MAY MẮN NHÂN THEO TỈ LỆ GỐC) ---
    @ViewBuilder
    private func nhapNgocContent(scale s: CGFloat) -> some View {
        let gemEntry = selectedMergeGemId.flatMap { gid in inventory.bagEntries.first(where: { $0.id == gid }) }
        let gemDef = gemEntry.flatMap { inventory.itemDef(forId: $0.itemId) }
        let luckEntry = selectedLuckStoneId.flatMap { lid in inventory.bagEntries.first(where: { $0.id == lid }) }
        let luckDef = luckEntry.flatMap { inventory.itemDef(forId: $0.itemId) }
        let insEntry = selectedInsuranceId.flatMap { iid in inventory.bagEntries.first(where: { $0.id == iid }) }
        let insDef = insEntry.flatMap { inventory.itemDef(forId: $0.itemId) }

        HStack(spacing: 6.0 * s) {
            workshopSlotBox(
                title: "5 viên ngọc",
                item: gemDef,
                badge: gemEntry != nil ? "x\(gemEntry!.quantity)" : nil,
                scale: s
            ) {
                selectedMergeGemId = nil
            }
            workshopSlotBox(
                title: "Đá may mắn",
                item: luckDef,
                badge: luckDef != nil ? "×\(String(format: "%.1f", 1.0 + Double(luckDef!.luckStoneBonusPct) / 100.0))" : nil,
                scale: s
            ) {
                selectedLuckStoneId = nil
            }
            workshopSlotBox(
                title: "Bảo hiểm",
                item: insDef,
                badge: insEntry != nil ? "x\(insEntry!.quantity)" : nil,
                scale: s
            ) {
                selectedInsuranceId = nil
            }
        }

        if let gDef = gemDef, let gEntry = gemEntry {
            let info = inventory.mergeGemInfo(gemItem: gDef, luckStoneItemId: luckDef?.id)
            VStack(spacing: 3.5 * s) {
                if let next = info.nextItem {
                    let finalStr = PlayerInventoryStore.formatRatePct(info.finalRate)
                    let baseStr = PlayerInventoryStore.formatRatePct(info.baseRate)
                    let multStr = String(format: "%.1f", 1.0 + Double(info.luckPct) / 100.0)
                    let feeStr = PlayerInventoryStore.formatCurrency(info.xuCost)
                    let maxTurns = gEntry.quantity / 5
                    Text("5× \(gDef.name)  →  1× \(next.name)")
                        .font(.system(size: 8.6 * s, weight: .bold))
                        .foregroundColor(Color(red: 0.56, green: 0.96, blue: 1.0))
                        .multilineTextAlignment(.center)
                    Text("Tỉ lệ thành công: \(finalStr)" + (info.luckPct > 0 ? " (gốc \(baseStr) × \(multStr))" : ""))
                        .font(.system(size: 8.4 * s, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.35))
                    Text("Phí: \(feeStr) xu / lượt  ·  Ghép tối đa \(maxTurns) lượt")
                        .font(.system(size: 7.9 * s, weight: .semibold))
                        .foregroundColor(inventory.xu >= info.xuCost ? Color.white.opacity(0.90) : Color(red: 1.0, green: 0.48, blue: 0.44))
                } else {
                    Text("\(gDef.name) đã đạt cấp tối đa, không ghép tiếp được.")
                        .font(.system(size: 8.4 * s, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.60, blue: 0.50))
                }
            }
            .padding(6.0 * s)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(slotCardBg))

            if info.nextItem != nil && gEntry.quantity >= 5, let gid = selectedMergeGemId {
                let maxTurns = gEntry.quantity / 5
                HStack(spacing: 8.0 * s) {
                    ClassicDrawerGoldButton(title: "Ghép 1", width: 78.0 * s, height: 27.0 * s, scale: s) {
                        let res = inventory.mergeGems(
                            gemEntryId: gid,
                            luckStoneEntryId: selectedLuckStoneId,
                            insuranceEntryId: selectedInsuranceId
                        )
                        if inventory.bagEntries.first(where: { $0.id == gid }) == nil {
                            selectedMergeGemId = nil
                        }
                        if let lid = selectedLuckStoneId, inventory.bagEntries.first(where: { $0.id == lid }) == nil {
                            selectedLuckStoneId = nil
                        }
                        if let iid = selectedInsuranceId, inventory.bagEntries.first(where: { $0.id == iid }) == nil {
                            selectedInsuranceId = nil
                        }
                        showResult(res.message, ok: res.ok)
                    }
                    if maxTurns >= 2 {
                        ClassicDrawerGoldButton(title: "Ghép tối đa", width: 92.0 * s, height: 27.0 * s, scale: s) {
                            let res = inventory.mergeGemsMax(
                                gemEntryId: gid,
                                luckStoneEntryId: selectedLuckStoneId,
                                insuranceEntryId: selectedInsuranceId
                            )
                            if inventory.bagEntries.first(where: { $0.id == gid }) == nil {
                                selectedMergeGemId = nil
                            }
                            if let lid = selectedLuckStoneId, inventory.bagEntries.first(where: { $0.id == lid }) == nil {
                                selectedLuckStoneId = nil
                            }
                            if let iid = selectedInsuranceId, inventory.bagEntries.first(where: { $0.id == iid }) == nil {
                                selectedInsuranceId = nil
                            }
                            showResult(res.message, ok: res.ok)
                        }
                    }
                }
            } else if info.nextItem != nil && gEntry.quantity < 5 {
                Text("Cần thêm \(5 - gEntry.quantity) viên \(gDef.name) để ghép.")
                    .font(.system(size: 8.2 * s, weight: .medium))
                    .foregroundColor(Color(red: 1.0, green: 0.68, blue: 0.42))
            }
        }

        guideBox(
            lines: [
                "- Mỗi lượt cần 5 viên cùng loại, cùng cấp + phí xu theo cấp (tối đa cấp XI).",
                "- Đá may mắn nhân theo tỉ lệ gốc: ×1.2 (+20%), ×1.3 (+30%), ×1.4 (+40%).",
                "- Ghép tối đa tự dừng khi hết xu, hết ngọc hoặc hết Đá may mắn / Bảo hiểm đã bỏ."
            ],
            scale: s
        )
    }

    // --- Tab 4: THÁO NGỌC & HỦY LỖ ---
    @ViewBuilder
    private func thaoNgocContent(scale s: CGFloat) -> some View {
        let eqDef = selectedEquip.flatMap { inventory.itemDef(for: $0) }
        let eqMeta = selectedEquip.map { inventory.socketMeta(for: $0) } ?? .empty
        let maxHoles = eqDef?.maxSocketHoles ?? 4

        workshopSlotBox(
            title: "Ô trang bị muốn tháo ngọc",
            item: eqDef,
            badge: eqDef != nil ? "\(eqMeta.gemIds.count)/\(eqMeta.holes) ngọc" : nil,
            gauntletMask: eqMeta.infinityStoneBitmask,
            scale: s
        ) {
            selectedEquip = nil
        }

        if let eq = selectedEquip, let def = eqDef {
            VStack(spacing: 5.0 * s) {
                socketGridView(meta: eqMeta, maxHoles: maxHoles, scale: s)
                if eqMeta.gemIds.isEmpty {
                    Text(eqMeta.holes > 0
                         ? "\(def.name): \(eqMeta.holes) lỗ trống · Có thể bấm Hủy lỗ."
                         : "\(def.name) chưa có lỗ nào.")
                        .font(.system(size: 8.3 * s, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.88))
                        .multilineTextAlignment(.center)
                } else {
                    let gNames = eqMeta.gemIds.compactMap { inventory.itemDef(forId: $0)?.name }.joined(separator: ", ")
                    Text("Đang đính: \(gNames)")
                        .font(.system(size: 8.2 * s, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.45))
                        .multilineTextAlignment(.center)
                }
            }
            .padding(6.5 * s)
            .frame(maxWidth: .infinity)
            .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(slotCardBg))

            HStack(spacing: 8.0 * s) {
                if !eqMeta.gemIds.isEmpty {
                    ClassicDrawerGoldButton(title: "Tháo ngọc", width: 82.0 * s, height: 26.5 * s, scale: s) {
                        let res = inventory.removeGems(target: eq)
                        showResult(res.message, ok: res.ok)
                    }
                } else if eqMeta.holes > 0 {
                    ClassicDrawerGoldButton(title: "Hủy lỗ", width: 76.0 * s, height: 26.5 * s, scale: s, isDanger: true) {
                        let res = inventory.clearEmptyHoles(target: eq)
                        showResult(res.message, ok: res.ok)
                    }
                }
            }
        }

        guideBox(
            lines: [
                "- Chọn trang bị, vũ khí hoặc Găng vô cực có lỗ ở Hành trang bên phải.",
                "- Tháo ngọc: trả toàn bộ ngọc/đá về hành trang, giữ nguyên các lỗ để đính lại.",
                "- Hủy lỗ: xóa sạch lỗ trống sau khi đã tháo hết ngọc."
            ],
            scale: s
        )
    }

    // --- Tab 5: GHÉP GĂNG VÔ CỰC (Rèn phôi 0/6 lỗ — có Đá may mắn nhân tỉ lệ gốc & Bảo hiểm) ---
    @ViewBuilder
    private func ghepGangContent(scale s: CGFloat) -> some View {
        let luckEntry = selectedLuckStoneId.flatMap { lid in inventory.bagEntries.first(where: { $0.id == lid }) }
        let luckDef = luckEntry.flatMap { inventory.itemDef(forId: $0.itemId) }
        let insEntry = selectedInsuranceId.flatMap { iid in inventory.bagEntries.first(where: { $0.id == iid }) }
        let insDef = insEntry.flatMap { inventory.itemDef(forId: $0.itemId) }

        let ownedHammers = inventory.quantityOfItemInBag(469)
        let hasXu = inventory.xu >= PlayerInventoryStore.gauntletCraftXuCost
        let hasGem = inventory.ngoc >= PlayerInventoryStore.gauntletCraftGemCost
        let hasHammers = ownedHammers >= PlayerInventoryStore.gauntletCraftHammerCount
        let hasSpace = inventory.bagEntries.count < inventory.bagCapacity
        let canCraft = hasXu && hasGem && hasHammers && hasSpace

        let rateInfo = inventory.gauntletCraftRateInfo(luckStoneItemId: luckDef?.id)
        let finalStr = PlayerInventoryStore.formatRatePct(rateInfo.finalRate)
        let baseStr = PlayerInventoryStore.formatRatePct(rateInfo.baseRate)
        let multStr = String(format: "%.1f", 1.0 + Double(rateInfo.luckPct) / 100.0)

        // Thẻ xem trước Găng vô cực + yêu cầu nguyên liệu
        HStack(spacing: 8.0 * s) {
            ZStack {
                RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                    .fill(slotCardBg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                            .stroke(Color(red: 1.0, green: 0.82, blue: 0.25).opacity(0.85), lineWidth: 1.2)
                    )
                    .frame(width: 54.0 * s, height: 54.0 * s)

                AuthenticScaledItemIcon(iconId: 9940, isGun: false, scale: s * 1.65, gauntletMask: 0)
            }

            VStack(alignment: .leading, spacing: 2.5 * s) {
                Text("Găng vô cực (Phôi 0/6 lỗ)")
                    .font(.system(size: 9.0 * s, weight: .bold))
                    .foregroundColor(Color(red: 1.0, green: 0.88, blue: 0.34))

                Text("• Xu: \(PlayerInventoryStore.formatCurrency(PlayerInventoryStore.gauntletCraftXuCost))")
                    .font(.system(size: 7.9 * s, weight: .semibold))
                    .foregroundColor(hasXu ? Color(red: 0.48, green: 0.96, blue: 0.58) : Color(red: 1.0, green: 0.48, blue: 0.44))
                Text("• Ngọc: \(PlayerInventoryStore.gauntletCraftGemCost)")
                    .font(.system(size: 7.9 * s, weight: .semibold))
                    .foregroundColor(hasGem ? Color(red: 0.48, green: 0.96, blue: 0.58) : Color(red: 1.0, green: 0.48, blue: 0.44))
                Text("• Búa hợp kim: \(ownedHammers)/\(PlayerInventoryStore.gauntletCraftHammerCount)")
                    .font(.system(size: 7.9 * s, weight: .semibold))
                    .foregroundColor(hasHammers ? Color(red: 0.48, green: 0.96, blue: 0.58) : Color(red: 1.0, green: 0.48, blue: 0.44))
            }
            Spacer(minLength: 0.0)
        }
        .padding(6.5 * s)
        .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(slotCardBg))

        // 2 ô phụ trợ tùy chọn: Đá may mắn & Bảo hiểm
        HStack(spacing: 10.0 * s) {
            workshopSlotBox(
                title: "Đá may mắn",
                item: luckDef,
                badge: luckDef != nil ? "×\(String(format: "%.1f", 1.0 + Double(luckDef!.luckStoneBonusPct) / 100.0))" : nil,
                scale: s
            ) {
                selectedLuckStoneId = nil
            }
            workshopSlotBox(
                title: "Bảo hiểm",
                item: insDef,
                badge: insEntry != nil ? "x\(insEntry!.quantity)" : nil,
                scale: s
            ) {
                selectedInsuranceId = nil
            }
        }

        // Bảng tỉ lệ thực
        VStack(spacing: 3.0 * s) {
            Text("Tỉ lệ thành công: \(finalStr)" + (rateInfo.luckPct > 0 ? " (gốc \(baseStr) × \(multStr))" : ""))
                .font(.system(size: 8.6 * s, weight: .bold))
                .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.35))
            Text(insDef != nil
                 ? "Có Bảo hiểm: trượt chỉ mất 500.000 xu công rèn (giữ nguyên Ngọc & Búa)."
                 : "Không Bảo hiểm: trượt mất 500.000 xu, 150 ngọc & 3 Búa hợp kim.")
                .font(.system(size: 7.7 * s, weight: .medium))
                .foregroundColor(insDef != nil ? Color(red: 0.52, green: 0.96, blue: 0.85) : Color(red: 1.0, green: 0.68, blue: 0.52))
                .multilineTextAlignment(.center)
        }
        .padding(6.0 * s)
        .frame(maxWidth: .infinity)
        .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(slotCardBg))

        if canCraft {
            ClassicDrawerGoldButton(title: "Ghép Găng", width: 92.0 * s, height: 27.5 * s, scale: s) {
                let res = inventory.craftInfinityGauntlet(
                    luckStoneEntryId: selectedLuckStoneId,
                    insuranceEntryId: selectedInsuranceId
                )
                if let lid = selectedLuckStoneId, inventory.bagEntries.first(where: { $0.id == lid }) == nil {
                    selectedLuckStoneId = nil
                }
                if let iid = selectedInsuranceId, inventory.bagEntries.first(where: { $0.id == iid }) == nil {
                    selectedInsuranceId = nil
                }
                showResult(res.message, ok: res.ok)
            }
        } else {
            Text(!hasSpace ? "Hành trang cần ít nhất 1 ô trống." : "Thiếu nguyên liệu (mua Búa hợp kim & Đá ở Cửa hàng Tiến sĩ).")
                .font(.system(size: 8.0 * s, weight: .semibold))
                .foregroundColor(Color(red: 1.0, green: 0.62, blue: 0.45))
                .multilineTextAlignment(.center)
        }

        guideBox(
            lines: [
                "- Ghép xong nhận Găng vô cực (0/6 lỗ) trong Hành trang, mặc vào ô số 7.",
                "- Đục đủ 6 lỗ ở tab Đục lỗ, sau đó khảm 6 Đá vô cực khác loại ở tab Đính ngọc.",
                "- 2 đá: -10% chỉ số địch · 4 đá: +50 POW, dùng lại 1 item · 6 đá: Búng tay kết liễu <15% HP."
            ],
            scale: s
        )
    }

    // MARK: - Right Inventory Picker Panel (Tự điền vào đúng ô bên trái khi bấm)
    @ViewBuilder
    private func rightInventoryPickerPanel(width: CGFloat, scale s: CGFloat) -> some View {
        let slots = inventory.allEquippedSlots

        VStack(spacing: 0.0) {
            ZStack {
                Text("Hành trang")
                    .font(.system(size: 10.6 * s, weight: .bold))
                    .foregroundColor(Color.white)
                HStack {
                    Spacer()
                    Button(action: { dismissAnimated() }) {
                        Text("✕")
                            .font(.system(size: 11.0 * s, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.85))
                            .padding(.horizontal, 8.0 * s)
                            .padding(.vertical, 4.0 * s)
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(height: 35.0 * s)
            .background(headerNavy)

            HStack {
                Spacer()
                Text("Chạm món để bỏ vào ô bên trái")
                    .font(.system(size: 8.6 * s, weight: .semibold))
                    .foregroundColor(Color.white)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 6.0 * s)
            .frame(height: 22.0 * s)
            .background(subBarCyan)

            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 0.0) {
                    // 7 ô đang mặc
                    ForEach(slots) { slot in
                        if let item = slot.item {
                            let ref = EquipmentRef.equipped(slot: slot.id)
                            let isChosen = (selectedEquip == ref)
                            let eligible = isEquippedEligibleForCurrentTab(item: item, meta: slot.socketMeta)
                            pickerRow(
                                item: item,
                                quantity: nil,
                                meta: slot.socketMeta,
                                isEquipped: true,
                                isInBalo: false,
                                isChosen: isChosen,
                                isDimmed: !eligible,
                                scale: s
                            )
                            .onTapGesture {
                                handleEquippedTap(ref: ref, item: item, meta: slot.socketMeta)
                            }
                        } else {
                            emptyPickerRow(isEquippedSlot: true, scale: s)
                        }
                    }

                    // 20+ ô hành trang
                    ForEach(0..<inventory.bagCapacity, id: \.self) { idx in
                        if let entry = inventory.bagEntry(at: idx),
                           let item = inventory.itemDef(forId: entry.itemId) {
                            let isChosen = isBagEntryChosen(entry: entry)
                            let eligible = isBagItemEligibleForCurrentTab(entry: entry, item: item)
                            let inBalo = inventory.isEntryInBalo(entry.id)
                            pickerRow(
                                item: item,
                                quantity: entry.quantity > 1 ? entry.quantity : nil,
                                meta: entry.socketMeta,
                                isEquipped: false,
                                isInBalo: inBalo,
                                isChosen: isChosen,
                                isDimmed: !eligible,
                                scale: s
                            )
                            .onTapGesture {
                                handleBagTap(entry: entry, item: item)
                            }
                        } else {
                            emptyPickerRow(isEquippedSlot: false, scale: s)
                        }
                    }
                }
            }
            .background(rowBg)

            footerCurrency(scale: s)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .overlay(HStack { Rectangle().fill(headerNavy).frame(width: 1.5); Spacer() })
    }

    // MARK: - Workshop Helpers

    private func isEquippedEligibleForCurrentTab(item: ShopItemDef, meta: ItemSocketMeta) -> Bool {
        guard item.isSocketableEquipment else { return false }
        switch activeTab {
        case .ducLo: return meta.holes < item.maxSocketHoles
        case .dinhNgoc: return meta.emptyHoleCount > 0
        case .nhapNgoc: return false
        case .thaoNgoc: return meta.holes > 0
        case .ghepGang: return false
        }
    }

    private func isBagItemEligibleForCurrentTab(entry: BagItemEntry, item: ShopItemDef) -> Bool {
        switch activeTab {
        case .ducLo:
            return (item.isSocketableEquipment && entry.holes < item.maxSocketHoles) || item.isHammer
        case .dinhNgoc:
            return (item.isSocketableEquipment && entry.socketMeta.emptyHoleCount > 0) || item.isRegularGem || item.isStarStone || item.isGalaxyStone || item.isInfinityStone
        case .nhapNgoc:
            return item.isRegularGem || item.isGalaxyStone || item.isLuckStone || item.isInsurance
        case .thaoNgoc:
            return item.isSocketableEquipment && entry.holes > 0
        case .ghepGang:
            return item.isLuckStone || item.isInsurance
        }
    }

    private func isBagEntryChosen(entry: BagItemEntry) -> Bool {
        if selectedEquip == .bag(entryId: entry.id) { return true }
        if selectedHammerId == entry.id { return true }
        if selectedSocketGemId == entry.id { return true }
        if selectedMergeGemId == entry.id { return true }
        if selectedLuckStoneId == entry.id { return true }
        if selectedInsuranceId == entry.id { return true }
        return false
    }

    private func handleEquippedTap(ref: EquipmentRef, item: ShopItemDef, meta: ItemSocketMeta) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        switch activeTab {
        case .ducLo:
            if item.isSocketableEquipment {
                selectedEquip = ref
            }
        case .dinhNgoc:
            if item.isSocketableEquipment {
                if meta.emptyHoleCount > 0 {
                    selectedEquip = ref
                } else {
                    showResult("\(item.name) chưa có lỗ trống (sang tab Đục lỗ trước).", ok: false)
                }
            }
        case .nhapNgoc:
            showResult("Tab Nhập ngọc chỉ chọn Ngọc, Đá may mắn hoặc Bảo hiểm.", ok: false)
        case .thaoNgoc:
            if item.isSocketableEquipment {
                if meta.holes > 0 {
                    selectedEquip = ref
                } else {
                    showResult("\(item.name) chưa đục lỗ nào.", ok: false)
                }
            }
        case .ghepGang:
            showResult("Tab Ghép Găng vô cực chỉ chọn Đá may mắn hoặc Bảo hiểm ở Hành trang.", ok: false)
        }
    }

    private func handleBagTap(entry: BagItemEntry, item: ShopItemDef) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        switch activeTab {
        case .ducLo:
            if item.isSocketableEquipment {
                selectedEquip = .bag(entryId: entry.id)
            } else if item.isHammer {
                selectedHammerId = entry.id
            } else {
                showResult("Chỉ chọn trang bị, vũ khí, Găng vô cực hoặc Búa chuyên dụng / Búa hợp kim.", ok: false)
            }
        case .dinhNgoc:
            if item.isSocketableEquipment {
                if entry.socketMeta.emptyHoleCount > 0 {
                    selectedEquip = .bag(entryId: entry.id)
                } else {
                    showResult("\(item.name) chưa có lỗ trống (sang tab Đục lỗ trước).", ok: false)
                }
            } else if item.isRegularGem || item.isStarStone || item.isGalaxyStone || item.isInfinityStone {
                selectedSocketGemId = entry.id
            } else {
                showResult("Chọn trang bị/Găng có lỗ trống và viên ngọc hoặc Đá vô cực muốn đính.", ok: false)
            }
        case .nhapNgoc:
            if item.isRegularGem || item.isGalaxyStone {
                selectedMergeGemId = entry.id
            } else if item.isLuckStone {
                selectedLuckStoneId = entry.id
            } else if item.isInsurance {
                selectedInsuranceId = entry.id
            } else {
                showResult("Chọn Ngọc, Đá thiên hà, Đá may mắn hoặc Bảo hiểm.", ok: false)
            }
        case .thaoNgoc:
            if item.isSocketableEquipment {
                if entry.holes > 0 {
                    selectedEquip = .bag(entryId: entry.id)
                } else {
                    showResult("\(item.name) chưa đục lỗ nào.", ok: false)
                }
            } else {
                showResult("Chọn trang bị hoặc Găng vô cực đã có lỗ.", ok: false)
            }
        case .ghepGang:
            if item.isLuckStone {
                selectedLuckStoneId = entry.id
            } else if item.isInsurance {
                selectedInsuranceId = entry.id
            } else {
                showResult("Chỉ cần chọn Đá may mắn hoặc Bảo hiểm (Xu, Ngọc & Búa hợp kim tự tính từ túi).", ok: false)
            }
        }
    }

    private func clearSelectionsForTabSwitch() {
        selectedEquip = nil
        selectedHammerId = nil
        selectedSocketGemId = nil
        selectedMergeGemId = nil
        selectedLuckStoneId = nil
        selectedInsuranceId = nil
        classicAlertMessage = nil
    }

    @ViewBuilder
    private func workshopSlotBox(
        title: String,
        item: ShopItemDef?,
        badge: String?,
        gauntletMask: Int = 0,
        scale s: CGFloat,
        onClear: @escaping () -> Void
    ) -> some View {
        Button(action: {
            if item != nil { onClear() }
        }) {
            VStack(spacing: 3.0 * s) {
                ZStack(alignment: .bottomTrailing) {
                    RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                        .fill(slotCardBg)
                        .overlay(
                            RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                                .stroke(item != nil
                                        ? Color(red: 0.45, green: 0.92, blue: 1.0)
                                        : Color.white.opacity(0.28), lineWidth: 1.1)
                        )
                        .frame(width: 64.0 * s, height: 46.0 * s)

                    if let it = item {
                        AuthenticScaledItemIcon(iconId: it.iconId, isGun: (it.itype == 5 && !it.isFullBodySkin), scale: s * 0.95, gauntletMask: gauntletMask)
                            .frame(width: 60.0 * s, height: 42.0 * s)
                    } else {
                        Text("+")
                            .font(.system(size: 16.0 * s, weight: .bold))
                            .foregroundColor(Color.white.opacity(0.32))
                            .frame(width: 64.0 * s, height: 46.0 * s)
                    }

                    if let b = badge {
                        Text(b)
                            .font(.system(size: 7.4 * s, weight: .bold))
                            .foregroundColor(priceYellow)
                            .padding(.horizontal, 3.0 * s)
                            .padding(.vertical, 1.0 * s)
                            .background(Color.black.opacity(0.68))
                            .clipShape(RoundedRectangle(cornerRadius: 2.5 * s, style: .continuous))
                            .padding(2.0 * s)
                    }
                }

                Text(item?.name ?? title)
                    .font(.system(size: 7.8 * s, weight: .semibold))
                    .foregroundColor(item != nil ? Color.white : Color.white.opacity(0.68))
                    .lineLimit(1)
                    .frame(width: 72.0 * s)
            }
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func socketDetailCell(meta: ItemSocketMeta, index: Int, scale s: CGFloat) -> some View {
        let unlocked = index < meta.holes
        let gemId = index < meta.gemIds.count ? meta.gemIds[index] : nil
        let gemDef = gemId.flatMap { inventory.itemDef(forId: $0) }

        VStack(spacing: 2.0 * s) {
            ZStack {
                if let sockImg = Army3AssetStore.shared.uiImage(named: "socket.png") {
                    Image(uiImage: sockImg)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: 24.0 * s, height: 24.0 * s)
                        .opacity(unlocked ? 1.0 : 0.28)
                } else {
                    Circle()
                        .stroke(unlocked ? Color.cyan : Color.gray, lineWidth: 1.2)
                        .frame(width: 22.0 * s, height: 22.0 * s)
                }

                if let g = gemDef {
                    AuthenticScaledItemIcon(iconId: g.iconId, isGun: false, scale: s * 0.92)
                } else if !unlocked {
                    Text("🔒")
                        .font(.system(size: 8.5 * s))
                        .opacity(0.65)
                }
            }
            Text("Lỗ \(index + 1)")
                .font(.system(size: 7.2 * s, weight: .medium))
                .foregroundColor(unlocked ? Color.white.opacity(0.90) : Color.white.opacity(0.42))
        }
    }

    @ViewBuilder
    private func guideBox(lines: [String], scale s: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 2.5 * s) {
            ForEach(lines, id: \.self) { line in
                Text(line)
                    .font(.system(size: 7.8 * s, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.84))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding(7.0 * s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(Color.black.opacity(0.24)))
    }

    @ViewBuilder
    private func pickerRow(
        item: ShopItemDef,
        quantity: Int?,
        meta: ItemSocketMeta,
        isEquipped: Bool,
        isInBalo: Bool,
        isChosen: Bool,
        isDimmed: Bool,
        scale s: CGFloat
    ) -> some View {
        let isGun = (item.itype == 5 && !item.isFullBodySkin)
        let iconColW: CGFloat = (isGun ? 46.0 : 24.0) * s
        let bgColor: Color = {
            if isChosen { return rowSelectedBg }
            if isEquipped { return equippedRowBg }
            if isInBalo { return baloMarkedBg }
            return rowBg
        }()
        let textColor: Color = isChosen ? Color.white : (isInBalo ? Color(red: 0.24, green: 0.10, blue: 0.02) : nameTextBlue)

        ZStack(alignment: .bottomTrailing) {
            HStack(spacing: 5.0 * s) {
                ZStack(alignment: .bottomTrailing) {
                    AuthenticScaledItemIcon(iconId: item.iconId, isGun: isGun, scale: s, gauntletMask: meta.infinityStoneBitmask)
                        .frame(width: iconColW, height: 22.0 * s)
                    if let q = quantity {
                        Text("\(q)")
                            .font(.system(size: 7.6 * s, weight: .bold))
                            .foregroundColor(priceYellow)
                            .shadow(color: Color.black, radius: 0.4, x: 0.5, y: 0.5)
                    }
                }
                .frame(width: iconColW, height: 22.0 * s)

                Text(item.name)
                    .font(.system(size: 9.0 * s, weight: isChosen ? .bold : .medium))
                    .foregroundColor(textColor)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 3.0 * s)

                if meta.holes > 0 {
                    SocketPipsRow(meta: meta, scale: s)
                        .padding(.trailing, isEquipped ? 7.0 * s : 2.0 * s)
                }
            }
            .padding(.horizontal, 5.5 * s)
            .frame(height: 26.0 * s)
            .background(bgColor)
            .opacity(isDimmed && !isChosen ? 0.48 : 1.0)

            if isEquipped {
                Canvas { context, size in
                    var tri = Path()
                    tri.move(to: CGPoint(x: size.width, y: 0.0))
                    tri.addLine(to: CGPoint(x: size.width, y: size.height))
                    tri.addLine(to: CGPoint(x: 0.0, y: size.height))
                    tri.closeSubpath()
                    context.fill(tri, with: .color(equipGreen))
                }
                .frame(width: 9.0 * s, height: 9.0 * s)
            }
        }
        .overlay(VStack { Spacer(); Rectangle().fill(rowDivider).frame(height: 0.65) })
    }

    @ViewBuilder
    private func emptyPickerRow(isEquippedSlot: Bool = false, scale s: CGFloat) -> some View {
        Rectangle()
            .fill(isEquippedSlot ? equippedRowBg : rowBg)
            .frame(height: 26.0 * s)
            .overlay(VStack { Spacer(); Rectangle().fill(rowDivider).frame(height: 0.65) })
    }

    @ViewBuilder
    private func footerCurrency(scale s: CGFloat) -> some View {
        HStack(spacing: 8.0 * s) {
            HStack(spacing: 4.0 * s) {
                if let xuImg = Army3AssetStore.shared.uiImage(named: "imgMoney.png") {
                    Image(uiImage: xuImg).resizable().scaledToFit().frame(width: 14.0 * s, height: 14.0 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.xu))
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(priceYellow)
            }
            Spacer()
            HStack(spacing: 4.0 * s) {
                if let gemImg = Army3AssetStore.shared.uiImage(named: "imgDiamond.png") {
                    Image(uiImage: gemImg).resizable().scaledToFit().frame(width: 14.0 * s, height: 14.0 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.ngoc))
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(Color(red: 0.72, green: 0.94, blue: 1.0))
            }
        }
        .padding(.horizontal, 9.0 * s)
        .frame(height: 24.0 * s)
        .background(headerNavy)
    }

    private func showResult(_ text: String, ok: Bool) {
        classicAlertMessage = text
    }
}
