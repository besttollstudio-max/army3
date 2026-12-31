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

// MARK: - 2. Thanh Menu & Thông Tin Sảnh Chính (Lobby Top HUD + Quick Menu Tiles)

struct LobbyTopHUDView: View {
    let playerName: String
    @ObservedObject var inventory: PlayerInventoryStore
    let scale: CGFloat
    let topLeadPad: CGFloat
    let topTrailPad: CGFloat
    let onBack: () -> Void
    let onOpenProfile: () -> Void
    let onToggleMenu: () -> Void

    private var displayName: String {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Chiến Binh" : trimmed
    }

    var body: some View {
        let s = scale
        VStack {
            HStack(alignment: .center, spacing: 8.0 * s) {
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    onBack()
                }) {
                    RetroBackArrowIcon(scale: s)
                }
                .buttonStyle(ArmyBackButtonStyle(scale: s))

                // Thẻ thông tin nhân vật gọn trên góc trái (chạm mở THÔNG TIN CÁ NHÂN)
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    onOpenProfile()
                }) {
                    HStack(spacing: 6.5 * s) {
                        if let rankImg = Army3AssetStore.shared.spriteImage(forIconId: 1300) {
                            Image(uiImage: rankImg)
                                .resizable()
                                .interpolation(.high)
                                .scaledToFit()
                                .frame(width: 19.0 * s, height: 19.0 * s)
                        }

                        VStack(alignment: .leading, spacing: 1.0 * s) {
                            HStack(spacing: 5.0 * s) {
                                Text(displayName)
                                    .font(.system(size: 9.8 * s, weight: .bold))
                                    .foregroundColor(Color.white)
                                    .lineLimit(1)
                                Text("Tân binh")
                                    .font(.system(size: 8.0 * s, weight: .semibold))
                                    .foregroundColor(Color(red: 0.56, green: 0.94, blue: 1.0))
                                    .lineLimit(1)
                            }
                            HStack(spacing: 8.0 * s) {
                                HStack(spacing: 2.5 * s) {
                                    if let xuImg = Army3AssetStore.shared.uiImage(named: "imgMoney.png") {
                                        Image(uiImage: xuImg)
                                            .resizable()
                                            .interpolation(.high)
                                            .scaledToFit()
                                            .frame(width: 10.5 * s, height: 10.5 * s)
                                    }
                                    Text(PlayerInventoryStore.formatCurrency(inventory.xu))
                                        .font(.system(size: 8.2 * s, weight: .bold))
                                        .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.25))
                                        .lineLimit(1)
                                }
                                HStack(spacing: 2.5 * s) {
                                    if let gemImg = Army3AssetStore.shared.uiImage(named: "imgDiamond.png") {
                                        Image(uiImage: gemImg)
                                            .resizable()
                                            .interpolation(.high)
                                            .scaledToFit()
                                            .frame(width: 10.5 * s, height: 10.5 * s)
                                    }
                                    Text(PlayerInventoryStore.formatCurrency(inventory.ngoc))
                                        .font(.system(size: 8.2 * s, weight: .bold))
                                        .foregroundColor(Color(red: 0.72, green: 0.94, blue: 1.0))
                                        .lineLimit(1)
                                }
                            }
                        }
                    }
                    .padding(.horizontal, 8.0 * s)
                    .padding(.vertical, 4.0 * s)
                    .background(
                        RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                            .fill(Color(red: 5.0 / 255.0, green: 42.0 / 255.0, blue: 74.0 / 255.0).opacity(0.86))
                            .overlay(
                                RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                                    .stroke(Color(red: 86.0 / 255.0, green: 214.0 / 255.0, blue: 248.0 / 255.0).opacity(0.65), lineWidth: 1.0)
                            )
                    )
                }
                .buttonStyle(.plain)

                if inventory.isExpBoostActive() {
                    TimelineView(.periodic(from: Date(), by: 30.0)) { timeline in
                        let now = timeline.date.timeIntervalSince1970
                        if let rem = inventory.remainingExpBoostText(at: now) {
                            HStack(spacing: 3.5 * s) {
                                Text("x2 EXP")
                                    .font(.system(size: 8.2 * s, weight: .heavy))
                                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.25))
                                Text(rem)
                                    .font(.system(size: 7.8 * s, weight: .bold))
                                    .foregroundColor(Color.white)
                            }
                            .padding(.horizontal, 6.5 * s)
                            .padding(.vertical, 3.5 * s)
                            .background(
                                RoundedRectangle(cornerRadius: 5.0 * s, style: .continuous)
                                    .fill(Color(red: 0.42, green: 0.22, blue: 0.04).opacity(0.90))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5.0 * s, style: .continuous)
                                            .stroke(Color(red: 1.0, green: 0.82, blue: 0.22).opacity(0.85), lineWidth: 1.0)
                                    )
                            )
                        }
                    }
                }

                Spacer()

                // Nút Menu góc trên phải (dùng iconmenu.png / tabshop0.png chuẩn gốc)
                Button(action: {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    onToggleMenu()
                }) {
                    ZStack {
                        if let bgImg = Army3AssetStore.shared.uiImage(named: "tabshop0.png") {
                            Image(uiImage: bgImg)
                                .resizable()
                                .interpolation(.high)
                                .frame(width: 66.0 * s, height: 26.5 * s)
                        } else {
                            RoundedRectangle(cornerRadius: 6.0 * s)
                                .fill(Color(red: 0.95, green: 0.72, blue: 0.16))
                                .frame(width: 66.0 * s, height: 26.5 * s)
                        }

                        HStack(spacing: 4.0 * s) {
                            if let mIcon = Army3AssetStore.shared.uiImage(named: "iconmenu.png") {
                                Image(uiImage: mIcon)
                                    .resizable()
                                    .interpolation(.high)
                                    .scaledToFit()
                                    .frame(width: 14.0 * s, height: 10.0 * s)
                            }
                            Text("Menu")
                                .font(.system(size: 9.8 * s, weight: .bold))
                                .foregroundColor(Color(red: 0.22, green: 0.08, blue: 0.01))
                        }
                    }
                    .frame(width: 66.0 * s, height: 26.5 * s)
                    .shadow(color: Color.black.opacity(0.38), radius: 2.5 * s, x: 0.0, y: 1.5 * s)
                }
                .buttonStyle(.plain)
            }
            .padding(.leading, topLeadPad)
            .padding(.trailing, topTrailPad)
            .padding(.top, 9.0 * s)

            Spacer()
        }
    }
}

struct LobbyQuickMenuOverlay: View {
    let scale: CGFloat
    let onOpenBag: () -> Void
    let onOpenProfile: () -> Void
    let onOpenPotential: () -> Void
    let onDismiss: () -> Void

    var body: some View {
        let s = scale
        ZStack {
            Color.black.opacity(0.28)
                .ignoresSafeArea(.all)
                .contentShape(Rectangle())
                .onTapGesture { onDismiss() }

            VStack {
                Spacer()
                HStack(spacing: 6.0 * s) {
                    NPCMenuTileButton(title: "Hành\ntrang", scale: s) {
                        onOpenBag()
                    }
                    NPCMenuTileButton(title: "Thông tin\ncá nhân", scale: s) {
                        onOpenProfile()
                    }
                    NPCMenuTileButton(title: "Tiềm\nnăng", scale: s) {
                        onOpenPotential()
                    }
                    NPCMenuTileButton(title: "Đóng", scale: s) {
                        onDismiss()
                    }
                }
                .padding(.bottom, 16.0 * s)
            }
        }
    }
}

// MARK: - 3. Hành Trang Mở Nhanh Ngoài Sảnh (StandaloneBagOverlayView)

struct StandaloneBagOverlayView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var expandedEquippedSlot: Int? = nil
    @State private var expandedBagSlotIndex: Int? = nil
    @State private var statusBanner: String? = nil

    private let headerNavy = Color(red: 5.0 / 255.0, green: 51.0 / 255.0, blue: 86.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let rowBg = Color(red: 196.0 / 255.0, green: 235.0 / 255.0, blue: 250.0 / 255.0)
    private let rowSelectedBg = Color(red: 43.0 / 255.0, green: 123.0 / 255.0, blue: 181.0 / 255.0)
    private let detailDrawerBg = Color(red: 76.0 / 255.0, green: 117.0 / 255.0, blue: 150.0 / 255.0)
    private let rowDivider = Color(red: 142.0 / 255.0, green: 204.0 / 255.0, blue: 229.0 / 255.0)
    private let nameTextBlue = Color(red: 14.0 / 255.0, green: 62.0 / 255.0, blue: 102.0 / 255.0)
    private let equipGreen = Color(red: 58.0 / 255.0, green: 218.0 / 255.0, blue: 72.0 / 255.0)
    private let priceYellow = Color(red: 1.0, green: 0.92, blue: 0.22)

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let panelW = min(max(proxy.size.width * 0.295, 206.0 * s), 252.0 * s)

            HStack(spacing: 0.0) {
                ZStack(alignment: .bottom) {
                    Color.black.opacity(0.18)
                        .contentShape(Rectangle())
                        .onTapGesture { onClose() }

                    if let msg = statusBanner {
                        Text(msg)
                            .font(.system(size: 9.6 * s, weight: .semibold))
                            .foregroundColor(Color.white)
                            .padding(.horizontal, 10.0 * s)
                            .padding(.vertical, 5.0 * s)
                            .background(
                                RoundedRectangle(cornerRadius: 4.0 * s, style: .continuous)
                                    .fill(Color.black.opacity(0.78))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 4.0 * s, style: .continuous)
                                            .stroke(Color.yellow.opacity(0.65), lineWidth: 0.8)
                                    )
                            )
                            .padding(.bottom, 12.0 * s)
                            .allowsHitTesting(false)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                bagPanel(width: panelW, scale: s)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
    }

    @ViewBuilder
    private func bagPanel(width: CGFloat, scale s: CGFloat) -> some View {
        let slots = inventory.allEquippedSlots

        VStack(spacing: 0.0) {
            ZStack {
                Text("Hành trang")
                    .font(.system(size: 10.6 * s, weight: .bold))
                    .foregroundColor(Color.white)

                HStack {
                    Spacer()
                    Button(action: { onClose() }) {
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
                Text("Chọn một vật phẩm (\(inventory.bagEntries.count)/\(inventory.bagCapacity))")
                    .font(.system(size: 9.0 * s, weight: .semibold))
                    .foregroundColor(Color.white)
                    .lineLimit(1)
                Spacer()
            }
            .padding(.horizontal, 6.0 * s)
            .frame(height: 22.0 * s)
            .background(subBarCyan)

            CombatBaloLoadoutStrip(inventory: inventory, scale: s) { msg in
                showToast(msg)
            }

            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 0.0) {
                    ForEach(slots) { slot in
                        let isExp = (expandedEquippedSlot == slot.id)
                        if let item = slot.item {
                            rowView(item: item, quantity: nil, meta: slot.socketMeta, isEquipped: true, isSelected: isExp, scale: s)
                                .onTapGesture {
                                    expandedBagSlotIndex = nil
                                    expandedEquippedSlot = isExp ? nil : slot.id
                                }
                            if isExp {
                                equippedDrawer(slot: slot, item: item, scale: s)
                            }
                        } else {
                            emptyRow(scale: s)
                        }
                    }

                    ForEach(0..<inventory.bagCapacity, id: \.self) { slotIdx in
                        if let entry = inventory.bagEntry(at: slotIdx),
                           let item = inventory.itemDef(forId: entry.itemId) {
                            let isExp = (expandedBagSlotIndex == slotIdx)
                            rowView(item: item, quantity: entry.quantity > 1 ? entry.quantity : nil, meta: entry.socketMeta, isEquipped: false, isSelected: isExp, scale: s)
                                .onTapGesture {
                                    expandedEquippedSlot = nil
                                    expandedBagSlotIndex = isExp ? nil : slotIdx
                                }
                            if isExp {
                                bagDrawer(entry: entry, item: item, scale: s)
                            }
                        } else {
                            emptyRow(scale: s)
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
                Rectangle().fill(headerNavy).frame(width: 1.5)
                Spacer()
            }
        )
    }

    @ViewBuilder
    private func rowView(item: ShopItemDef, quantity: Int?, meta: ItemSocketMeta, isEquipped: Bool, isSelected: Bool, scale s: CGFloat) -> some View {
        let isGun = (item.itype == 5 && !item.isFullBodySkin)
        let iconColW: CGFloat = (isGun ? 50.0 : 25.0) * s
        ZStack(alignment: .bottomTrailing) {
            HStack(spacing: 5.5 * s) {
                ZStack(alignment: .bottomTrailing) {
                    AuthenticScaledItemIcon(iconId: item.iconId, isGun: isGun, scale: s, gauntletMask: meta.infinityStoneBitmask)
                        .frame(width: iconColW, height: 23.0 * s)
                    if let q = quantity {
                        Text("\(q)")
                            .font(.system(size: 7.8 * s, weight: .bold))
                            .foregroundColor(priceYellow)
                            .shadow(color: Color.black, radius: 0.4, x: 0.5, y: 0.5)
                    }
                }
                .frame(width: iconColW, height: 23.0 * s)

                Text(item.name)
                    .font(.system(size: 9.2 * s, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? Color.white : nameTextBlue)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 4.0 * s)

                if meta.holes > 0 {
                    SocketPipsRow(meta: meta, scale: s)
                        .padding(.trailing, isEquipped ? 7.0 * s : 2.0 * s)
                }
            }
            .padding(.horizontal, 5.5 * s)
            .frame(height: 26.5 * s)
            .background(isSelected ? rowSelectedBg : rowBg)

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
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(isSelected ? Color.white.opacity(0.28) : rowDivider).frame(height: 0.65)
            }
        )
    }

    @ViewBuilder
    private func equippedDrawer(slot: EquippedSlotDisplay, item: ShopItemDef, scale s: CGFloat) -> some View {
        let canUnequip = (slot.id == 0 || slot.id == 4 || slot.id == 6)
        let gemNames = slot.socketMeta.gemIds.compactMap { inventory.itemDef(forId: $0)?.name }
        VStack(spacing: 4.0 * s) {
            VStack(alignment: .leading, spacing: 1.5 * s) {
                ForEach(item.statSummaryLines, id: \.self) { line in
                    Text(line)
                        .font(.system(size: 8.4 * s, weight: .medium))
                        .foregroundColor(Color(red: 0.90, green: 0.95, blue: 1.0))
                }
                if slot.socketMeta.holes > 0 {
                    Text("Lỗ khảm: \(slot.socketMeta.gemIds.count)/\(slot.socketMeta.holes)")
                        .font(.system(size: 8.1 * s, weight: .semibold))
                        .foregroundColor(Color(red: 0.56, green: 0.95, blue: 1.0))
                    if !gemNames.isEmpty {
                        Text(gemNames.joined(separator: " · "))
                            .font(.system(size: 7.8 * s, weight: .medium))
                            .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.45))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle().fill(Color.white.opacity(0.42)).frame(height: 0.7)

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
                    showToast(msg)
                }
            } else {
                Text("Đang trang bị · Chọn món khác bên dưới để đổi")
                    .font(.system(size: 7.8 * s))
                    .foregroundColor(Color.white.opacity(0.84))
            }
        }
        .padding(.horizontal, 7.0 * s)
        .padding(.vertical, 6.0 * s)
        .background(detailDrawerBg)
    }

    @ViewBuilder
    private func bagDrawer(entry: BagItemEntry, item: ShopItemDef, scale s: CGFloat) -> some View {
        let gemNames = entry.socketedGemIds.compactMap { inventory.itemDef(forId: $0)?.name }
        VStack(spacing: 4.0 * s) {
            VStack(alignment: .leading, spacing: 1.5 * s) {
                ForEach(item.statSummaryLines, id: \.self) { line in
                    Text(line)
                        .font(.system(size: 8.4 * s, weight: .medium))
                        .foregroundColor(Color(red: 0.90, green: 0.95, blue: 1.0))
                }
                if entry.holes > 0 {
                    Text("Lỗ khảm: \(entry.socketedGemIds.count)/\(entry.holes)")
                        .font(.system(size: 8.1 * s, weight: .semibold))
                        .foregroundColor(Color(red: 0.56, green: 0.95, blue: 1.0))
                    if !gemNames.isEmpty {
                        Text(gemNames.joined(separator: " · "))
                            .font(.system(size: 7.8 * s, weight: .medium))
                            .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.45))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)

            Rectangle().fill(Color.white.opacity(0.42)).frame(height: 0.7)

            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 8.2 * s))
                    .foregroundColor(Color.white)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 6.0 * s) {
                Spacer(minLength: 0.0)
                if item.isSocketableEquipment {
                    ClassicDrawerGoldButton(title: "Trang bị", width: 62.0 * s, height: 24.0 * s, scale: s) {
                        let msg = inventory.equip(entry: entry)
                        expandedBagSlotIndex = nil
                        showToast(msg)
                    }
                } else if item.isLobbyConsumable {
                    ClassicDrawerGoldButton(title: "Sử dụng", width: 62.0 * s, height: 24.0 * s, scale: s) {
                        let msg = inventory.useItem(entry: entry)
                        if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                            expandedBagSlotIndex = nil
                        }
                        showToast(msg)
                    }
                } else if item.isPackableBattleItem {
                    ClassicDrawerGoldButton(title: "Cất balô", width: 62.0 * s, height: 24.0 * s, scale: s) {
                        let msg = inventory.packIntoCombatBalo(entry: entry)
                        if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                            expandedBagSlotIndex = nil
                        }
                        showToast(msg)
                    }
                }
                ClassicDrawerGoldButton(title: "Bán", width: 54.0 * s, height: 24.0 * s, scale: s) {
                    let msg = inventory.sell(entry: entry)
                    if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                        expandedBagSlotIndex = nil
                    }
                    showToast(msg)
                }
                Spacer(minLength: 0.0)
            }
        }
        .padding(.horizontal, 7.0 * s)
        .padding(.vertical, 6.0 * s)
        .background(detailDrawerBg)
    }

    @ViewBuilder
    private func emptyRow(scale s: CGFloat) -> some View {
        Rectangle()
            .fill(rowBg)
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

    private func showToast(_ msg: String) {
        statusBanner = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            if statusBanner == msg { statusBanner = nil }
        }
    }
}

// MARK: - 4. Bảng THÔNG TIN CÁ NHÂN Chuẩn $hsr::$cgo (Chỉ số Gốc / Tăng thêm + Chỉ số chiến đấu)

struct CharacterProfileView: View {
    let playerName: String
    @ObservedObject var inventory: PlayerInventoryStore
    let onOpenPotential: () -> Void
    let onClose: () -> Void

    private let headerNavy = Color(red: 5.0 / 255.0, green: 51.0 / 255.0, blue: 86.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let panelBg = Color(red: 12.0 / 255.0, green: 36.0 / 255.0, blue: 62.0 / 255.0)
    private let cardBg = Color(red: 20.0 / 255.0, green: 56.0 / 255.0, blue: 88.0 / 255.0)
    private let lineBorder = Color(red: 86.0 / 255.0, green: 184.0 / 255.0, blue: 224.0 / 255.0).opacity(0.45)

    private var displayName: String {
        let trimmed = playerName.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? "Chiến Binh" : trimmed
    }

    var body: some View {
        let summary = inventory.computedCombatSummary()

        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let boxW = min(proxy.size.width * 0.84, 540.0 * s)
            let boxH = min(proxy.size.height * 0.88, 336.0 * s)

            ZStack {
                Color.black.opacity(0.45)
                    .ignoresSafeArea(.all)
                    .contentShape(Rectangle())
                    .onTapGesture { onClose() }

                VStack(spacing: 0.0) {
                    // Header
                    ZStack {
                        HStack(spacing: 6.0 * s) {
                            if let rankImg = Army3AssetStore.shared.spriteImage(forIconId: summary.rankIconId) {
                                Image(uiImage: rankImg)
                                    .resizable()
                                    .interpolation(.high)
                                    .scaledToFit()
                                    .frame(width: 18.0 * s, height: 18.0 * s)
                            }
                            Text("THÔNG TIN CÁ NHÂN")
                                .font(.system(size: 11.2 * s, weight: .bold))
                                .foregroundColor(Color.white)
                        }

                        HStack {
                            Spacer()
                            Button(action: { onClose() }) {
                                Text("✕")
                                    .font(.system(size: 11.5 * s, weight: .bold))
                                    .foregroundColor(Color.white.opacity(0.88))
                                    .padding(.horizontal, 10.0 * s)
                                    .padding(.vertical, 5.0 * s)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .frame(height: 32.0 * s)
                    .background(headerNavy)

                    Rectangle().fill(subBarCyan).frame(height: 2.0)

                    // Nội dung 2 cột
                    HStack(alignment: .top, spacing: 8.0 * s) {
                        // Cột trái: Nhân vật + Quân hàm + Điểm tiềm năng + Trang bị đang mặc
                        VStack(spacing: 6.0 * s) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 6.0 * s)
                                    .fill(
                                        RadialGradient(
                                            colors: [ArmyUIPalette.tealCenter, ArmyUIPalette.tealEdge],
                                            center: .center,
                                            startRadius: 4.0 * s,
                                            endRadius: 62.0 * s
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6.0 * s)
                                            .stroke(ArmyUIPalette.tealInnerRim.opacity(0.8), lineWidth: 1.2 * s)
                                    )
                                ArmyCharacterPreviewView(loadout: inventory.loadout)
                                    .padding(4.0 * s)
                            }
                            .frame(width: 96.0 * s, height: 92.0 * s)

                            Text(displayName)
                                .font(.system(size: 10.6 * s, weight: .bold))
                                .foregroundColor(Color.white)
                                .lineLimit(1)

                            Text("Quân hàm: \(summary.rankName)")
                                .font(.system(size: 8.6 * s, weight: .semibold))
                                .foregroundColor(Color(red: 0.56, green: 0.94, blue: 1.0))

                            HStack(spacing: 4.0 * s) {
                                Text("Tiềm năng: \(inventory.potentialPoints)")
                                    .font(.system(size: 8.4 * s, weight: .semibold))
                                    .foregroundColor(Color(red: 1.0, green: 0.88, blue: 0.30))
                                if inventory.potentialPoints > 0 {
                                    ClassicDrawerGoldButton(title: "Cộng", width: 42.0 * s, height: 19.0 * s, scale: s) {
                                        onOpenPotential()
                                    }
                                }
                            }

                            // Lưới nhỏ 7 món trang bị đang mặc & số lỗ (kể cả Găng vô cực ô 7)
                            VStack(spacing: 2.2 * s) {
                                ForEach(inventory.allEquippedSlots) { slot in
                                    HStack(spacing: 4.0 * s) {
                                        Text(slot.id == 6 ? "Ô 7" : slot.label)
                                            .font(.system(size: 7.4 * s, weight: .semibold))
                                            .foregroundColor(slot.id == 6 && slot.item != nil ? Color(red: 1.0, green: 0.86, blue: 0.28) : Color.white.opacity(0.68))
                                            .frame(width: 26.0 * s, alignment: .leading)
                                        Text(slot.item?.name ?? "Trống")
                                            .font(.system(size: 7.8 * s, weight: .medium))
                                            .foregroundColor(slot.item != nil ? Color.white : Color.white.opacity(0.45))
                                            .lineLimit(1)
                                        Spacer(minLength: 2.0 * s)
                                        if slot.socketMeta.holes > 0 {
                                            SocketPipsRow(meta: slot.socketMeta, scale: s * 0.86)
                                        }
                                    }
                                }
                            }
                            .padding(5.5 * s)
                            .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(cardBg))
                            .overlay(RoundedRectangle(cornerRadius: 5.0 * s).stroke(lineBorder, lineWidth: 0.8))
                        }
                        .frame(width: boxW * 0.37)

                        // Cột phải: Bảng Chỉ số (Gốc / Tăng thêm) + Chỉ số chiến đấu thực tế ($hsr::$cgo)
                        ScrollView(.vertical, showsIndicators: true) {
                            VStack(alignment: .leading, spacing: 7.0 * s) {
                                // Khối 1: Bảng 6 chỉ số
                                VStack(spacing: 0.0) {
                                    HStack {
                                        Text("Chỉ số")
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        Text("Gốc")
                                            .frame(width: 48.0 * s, alignment: .trailing)
                                        Text("Tăng thêm")
                                            .frame(width: 78.0 * s, alignment: .trailing)
                                    }
                                    .font(.system(size: 8.6 * s, weight: .bold))
                                    .foregroundColor(Color(red: 0.62, green: 0.94, blue: 1.0))
                                    .padding(.horizontal, 7.0 * s)
                                    .padding(.vertical, 4.5 * s)
                                    .background(headerNavy)

                                    ForEach(summary.rows) { row in
                                        HStack(spacing: 4.0 * s) {
                                            if let iconImg = Army3AssetStore.shared.uiImage(named: row.iconFilename) {
                                                Image(uiImage: iconImg)
                                                    .resizable()
                                                    .interpolation(.high)
                                                    .scaledToFit()
                                                    .frame(width: 14.0 * s, height: 14.0 * s)
                                            }
                                            Text(row.name)
                                                .font(.system(size: 8.8 * s, weight: .medium))
                                                .foregroundColor(Color.white)
                                            Spacer(minLength: 2.0 * s)
                                            Text("\(row.baseValue)")
                                                .font(.system(size: 8.8 * s, weight: .semibold))
                                                .foregroundColor(Color.white.opacity(0.90))
                                                .frame(width: 46.0 * s, alignment: .trailing)
                                            Text(formatBonus(flat: row.bonusFlat, pct: row.bonusPct))
                                                .font(.system(size: 8.6 * s, weight: .bold))
                                                .foregroundColor((row.bonusFlat > 0 || row.bonusPct > 0)
                                                                 ? Color(red: 0.42, green: 0.96, blue: 0.56)
                                                                 : Color.white.opacity(0.45))
                                                .frame(width: 78.0 * s, alignment: .trailing)
                                        }
                                        .padding(.horizontal, 7.0 * s)
                                        .padding(.vertical, 3.6 * s)
                                        .overlay(
                                            VStack {
                                                Spacer()
                                                Rectangle().fill(Color.white.opacity(0.10)).frame(height: 0.6)
                                            }
                                        )
                                    }
                                }
                                .background(cardBg)
                                .clipShape(RoundedRectangle(cornerRadius: 5.0 * s))
                                .overlay(RoundedRectangle(cornerRadius: 5.0 * s).stroke(lineBorder, lineWidth: 0.8))

                                // Khối 2: Chỉ số chiến đấu thực tế ($hsr::$cgo)
                                VStack(alignment: .leading, spacing: 3.5 * s) {
                                    Text("Chỉ số chiến đấu")
                                        .font(.system(size: 8.8 * s, weight: .bold))
                                        .foregroundColor(Color(red: 1.0, green: 0.88, blue: 0.34))

                                    combatLine("Máu", value: "\(summary.maxHP)", valueColor: Color(red: 0.44, green: 0.96, blue: 0.56), scale: s)
                                    combatLine("Sát thương", value: "\(summary.damage) (Số đạn: \(summary.bullets))", valueColor: Color(red: 1.0, green: 0.66, blue: 0.40), scale: s)
                                    combatLine(
                                        "Giảm sát thương nhận",
                                        value: String(format: "%.1f%%", summary.defReductionPct) + (summary.defOverflow > 0 ? " (50% max, thừa \(summary.defOverflow))" : ""),
                                        valueColor: Color(red: 0.56, green: 0.92, blue: 1.0),
                                        scale: s
                                    )
                                    combatLine(
                                        "Tỉ lệ may mắn",
                                        value: String(format: "%.1f%%", summary.luckPct) + (summary.luckOverflow > 0 ? " (75% max, thừa \(summary.luckOverflow))" : ""),
                                        valueColor: Color(red: 1.0, green: 0.90, blue: 0.38),
                                        scale: s
                                    )
                                    combatLine(
                                        "Nạp đạn",
                                        value: "\(summary.reloadTime)" + (summary.reloadReducePct > 0 ? " (-\(summary.reloadReducePct)%)" : ""),
                                        valueColor: Color.white,
                                        scale: s
                                    )
                                    combatLine("Di chuyển", value: "\(summary.movePx) px", valueColor: Color.white, scale: s)

                                    if summary.piercePct > 0 || summary.lifestealPct > 0 || summary.regenPct > 0 {
                                        Rectangle().fill(Color.white.opacity(0.18)).frame(height: 0.7).padding(.vertical, 1.5 * s)
                                        if summary.piercePct > 0 {
                                            combatLine("Xuyên giáp (Đá Phá Quân)", value: "+\(summary.piercePct)%", valueColor: Color(red: 0.46, green: 0.96, blue: 1.0), scale: s)
                                        }
                                        if summary.lifestealPct > 0 {
                                            combatLine("Hút máu (Đá Huyết Nguyệt)", value: "+\(summary.lifestealPct)%", valueColor: Color(red: 1.0, green: 0.45, blue: 0.55), scale: s)
                                        }
                                        if summary.regenPct > 0 {
                                            combatLine("Hồi sát thương (Đá Phượng Hoàng)", value: "+\(summary.regenPct)%", valueColor: Color(red: 0.50, green: 0.98, blue: 0.62), scale: s)
                                        }
                                    }

                                    if summary.gauntletEquipped {
                                        Rectangle().fill(Color.white.opacity(0.18)).frame(height: 0.7).padding(.vertical, 1.5 * s)
                                        HStack(spacing: 5.0 * s) {
                                            AuthenticScaledItemIcon(iconId: 9940, isGun: false, scale: s * 0.75, gauntletMask: summary.gauntletBitmask)
                                            Text("Găng vô cực (\(summary.gauntletStoneCount)/6 đá)")
                                                .font(.system(size: 8.5 * s, weight: .bold))
                                                .foregroundColor(Color(red: 1.0, green: 0.86, blue: 0.30))
                                        }
                                        combatLine(
                                            "Mốc 2 đá: -10% chỉ số đối thủ",
                                            value: summary.gauntletStoneCount >= 2 ? "ĐÃ MỞ" : "Chưa mở",
                                            valueColor: summary.gauntletStoneCount >= 2 ? Color(red: 0.44, green: 0.96, blue: 0.56) : Color.white.opacity(0.42),
                                            scale: s
                                        )
                                        combatLine(
                                            "Mốc 4 đá: +50 POW, tái dùng 1 item",
                                            value: summary.gauntletStoneCount >= 4 ? "ĐÃ MỞ" : "Chưa mở",
                                            valueColor: summary.gauntletStoneCount >= 4 ? Color(red: 0.44, green: 0.96, blue: 0.56) : Color.white.opacity(0.42),
                                            scale: s
                                        )
                                        combatLine(
                                            "Mốc 6 đá: Búng tay kết liễu <15% HP",
                                            value: summary.gauntletStoneCount >= 6 ? "ĐÃ MỞ" : "Chưa mở",
                                            valueColor: summary.gauntletStoneCount >= 6 ? Color(red: 1.0, green: 0.84, blue: 0.24) : Color.white.opacity(0.42),
                                            scale: s
                                        )
                                    }

                                    Rectangle().fill(Color.white.opacity(0.18)).frame(height: 0.7).padding(.vertical, 1.5 * s)
                                    combatLine(
                                        "Balo chiến đấu",
                                        value: "\(inventory.combatBaloSlots.count)/\(inventory.maxCombatBaloSlots) ngăn đã lắp",
                                        valueColor: Color(red: 0.56, green: 0.94, blue: 1.0),
                                        scale: s
                                    )
                                    if let expRem = inventory.remainingExpBoostText() {
                                        combatLine(
                                            "Buff x2 kinh nghiệm",
                                            value: "Còn \(expRem)",
                                            valueColor: Color(red: 1.0, green: 0.90, blue: 0.28),
                                            scale: s
                                        )
                                    }
                                }
                                .padding(7.5 * s)
                                .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(cardBg))
                                .overlay(RoundedRectangle(cornerRadius: 5.0 * s).stroke(lineBorder, lineWidth: 0.8))
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(8.0 * s)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(panelBg)
                }
                .frame(width: boxW, height: boxH)
                .clipShape(RoundedRectangle(cornerRadius: 7.0 * s, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 7.0 * s, style: .continuous)
                        .stroke(Color(red: 90.0 / 255.0, green: 210.0 / 255.0, blue: 245.0 / 255.0).opacity(0.82), lineWidth: 1.5)
                )
                .shadow(color: Color.black.opacity(0.55), radius: 10.0 * s, x: 0.0, y: 4.0 * s)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
    }

    private func formatBonus(flat: Int, pct: Int) -> String {
        if flat == 0 && pct == 0 { return "+0" }
        if flat > 0 && pct > 0 { return "+\(flat) (+\(pct)%)" }
        if flat > 0 { return "+\(flat)" }
        return "+\(pct)%"
    }

    @ViewBuilder
    private func combatLine(_ label: String, value: String, valueColor: Color, scale s: CGFloat) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 8.5 * s, weight: .medium))
                .foregroundColor(Color.white.opacity(0.85))
            Spacer(minLength: 4.0 * s)
            Text(value)
                .font(.system(size: 8.6 * s, weight: .bold))
                .foregroundColor(valueColor)
                .lineLimit(1)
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
    @State private var resultBanner: (text: String, ok: Bool)? = nil

    private let headerNavy = Color(red: 5.0 / 255.0, green: 51.0 / 255.0, blue: 86.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let rowBg = Color(red: 196.0 / 255.0, green: 235.0 / 255.0, blue: 250.0 / 255.0)
    private let rowSelectedBg = Color(red: 43.0 / 255.0, green: 123.0 / 255.0, blue: 181.0 / 255.0)
    private let workshopBg = Color(red: 12.0 / 255.0, green: 42.0 / 255.0, blue: 68.0 / 255.0)
    private let slotCardBg = Color(red: 22.0 / 255.0, green: 62.0 / 255.0, blue: 96.0 / 255.0)
    private let rowDivider = Color(red: 142.0 / 255.0, green: 204.0 / 255.0, blue: 229.0 / 255.0)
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

                ZStack(alignment: .bottom) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { onClose() }

                    if let banner = resultBanner {
                        Text(banner.text)
                            .font(.system(size: 9.6 * s, weight: .bold))
                            .foregroundColor(Color.white)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12.0 * s)
                            .padding(.vertical, 6.0 * s)
                            .background(
                                RoundedRectangle(cornerRadius: 5.0 * s, style: .continuous)
                                    .fill(banner.ok
                                          ? Color(red: 0.08, green: 0.44, blue: 0.22).opacity(0.92)
                                          : Color(red: 0.54, green: 0.14, blue: 0.12).opacity(0.92))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 5.0 * s, style: .continuous)
                                            .stroke(banner.ok ? Color.green.opacity(0.75) : Color.yellow.opacity(0.70), lineWidth: 1.0)
                                    )
                            )
                            .padding(.horizontal, 10.0 * s)
                            .padding(.bottom, 14.0 * s)
                            .allowsHitTesting(false)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                rightInventoryPickerPanel(width: rightW, scale: s)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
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
                    Text("5× \(gDef.name)  →  1× \(next.name)")
                        .font(.system(size: 8.6 * s, weight: .bold))
                        .foregroundColor(Color(red: 0.56, green: 0.96, blue: 1.0))
                        .multilineTextAlignment(.center)
                    let finalStr = PlayerInventoryStore.formatRatePct(info.finalRate)
                    let baseStr = PlayerInventoryStore.formatRatePct(info.baseRate)
                    let multStr = String(format: "%.1f", 1.0 + Double(info.luckPct) / 100.0)
                    Text("Tỉ lệ thành công: \(finalStr)" + (info.luckPct > 0 ? " (gốc \(baseStr) × \(multStr))" : ""))
                        .font(.system(size: 8.4 * s, weight: .semibold))
                        .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.35))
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
                ClassicDrawerGoldButton(title: "Ghép ngọc", width: 88.0 * s, height: 27.0 * s, scale: s) {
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
            } else if info.nextItem != nil && gEntry.quantity < 5 {
                Text("Cần thêm \(5 - gEntry.quantity) viên \(gDef.name) để ghép.")
                    .font(.system(size: 8.2 * s, weight: .medium))
                    .foregroundColor(Color(red: 1.0, green: 0.68, blue: 0.42))
            }
        }

        guideBox(
            lines: [
                "- Mỗi lượt ghép cần 5 viên ngọc cùng loại, cùng cấp -> 1 viên cấp cao hơn (tối đa cấp XI).",
                "- Đá may mắn tăng nhân theo tỉ lệ gốc: ×1.2 (+20%), ×1.3 (+30%), ×1.4 (+40%).",
                "- Thất bại mất 1 viên (bỏ Bảo hiểm vào sẽ giữ lại toàn bộ ngọc)."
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
                    Button(action: { onClose() }) {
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
                                isChosen: isChosen,
                                isDimmed: !eligible,
                                scale: s
                            )
                            .onTapGesture {
                                handleEquippedTap(ref: ref, item: item, meta: slot.socketMeta)
                            }
                        } else {
                            emptyPickerRow(scale: s)
                        }
                    }

                    // 20+ ô hành trang
                    ForEach(0..<inventory.bagCapacity, id: \.self) { idx in
                        if let entry = inventory.bagEntry(at: idx),
                           let item = inventory.itemDef(forId: entry.itemId) {
                            let isChosen = isBagEntryChosen(entry: entry)
                            let eligible = isBagItemEligibleForCurrentTab(entry: entry, item: item)
                            pickerRow(
                                item: item,
                                quantity: entry.quantity > 1 ? entry.quantity : nil,
                                meta: entry.socketMeta,
                                isEquipped: false,
                                isChosen: isChosen,
                                isDimmed: !eligible,
                                scale: s
                            )
                            .onTapGesture {
                                handleBagTap(entry: entry, item: item)
                            }
                        } else {
                            emptyPickerRow(scale: s)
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
        resultBanner = nil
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
        isChosen: Bool,
        isDimmed: Bool,
        scale s: CGFloat
    ) -> some View {
        let isGun = (item.itype == 5 && !item.isFullBodySkin)
        let iconColW: CGFloat = (isGun ? 46.0 : 24.0) * s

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
                    .foregroundColor(isChosen ? Color.white : nameTextBlue)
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
            .background(isChosen ? rowSelectedBg : rowBg)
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
    private func emptyPickerRow(scale s: CGFloat) -> some View {
        Rectangle()
            .fill(rowBg)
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
        resultBanner = (text, ok)
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.4) {
            if resultBanner?.text == text {
                resultBanner = nil
            }
        }
    }
}
