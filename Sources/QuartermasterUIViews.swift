import SwiftUI
import UIKit

enum QuartermasterShopMode: Equatable {
    case quanDung   // Vật Phẩm + Ngọc
    case quanTrang  // Súng + Tóc + Áo + Quần + Nón + Balo
}

// MARK: - 1. Khung Hội Thoại NPC & 6 Ô Menu Vàng Gốc (menu0.png / menu1.png)

struct NPCDialogOverlay: View {
    let npc: ClassicLobbyNPCPlacement
    let scale: CGFloat
    let onOpenShop: (QuartermasterShopMode) -> Void
    let onDismiss: () -> Void

    @State private var dialogMessage: String = ""

    private var activeSpeech: String {
        if !dialogMessage.isEmpty { return dialogMessage }
        if npc.id == 0 {
            return "Đồng chí cần gì không?"
        }
        return "Chào đồng chí! Chức năng của \(npc.name) đang chờ thiết lập."
    }

    var body: some View {
        let s = scale
        ZStack {
            Color.black.opacity(0.24)
                .ignoresSafeArea(.all)
                .contentShape(Rectangle())
                .onTapGesture { onDismiss() }

            VStack(spacing: 7.0 * s) {
                Spacer()

                ZStack(alignment: .bottomLeading) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                            .fill(Color.white)
                        RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                            .stroke(Color(red: 0.12, green: 0.12, blue: 0.15), lineWidth: 1.8 * s)

                        Text(activeSpeech)
                            .font(.system(size: 11.4 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                            .multilineTextAlignment(.center)
                            .padding(.leading, 66.0 * s)
                            .padding(.trailing, 16.0 * s)
                            .padding(.vertical, 9.0 * s)
                    }
                    .frame(width: min(455.0 * s, UIScreen.main.bounds.width * 0.70), height: 46.0 * s)
                    .shadow(color: Color.black.opacity(0.42), radius: 5.0 * s, x: 0.0, y: 2.5 * s)

                    if !npc.isGate, let portrait = Army3AssetStore.shared.npcImage(named: "\(npc.sprite).png") {
                        Image(uiImage: portrait)
                            .resizable()
                            .interpolation(.high)
                            .scaledToFit()
                            .frame(height: 80.0 * s)
                            .clipped()
                            .offset(x: 10.0 * s, y: -20.0 * s)
                            .allowsHitTesting(false)
                    }
                }

                if npc.id == 0 {
                    HStack(spacing: 5.0 * s) {
                        NPCMenuTileButton(title: "Quân dụng", scale: s) {
                            onOpenShop(.quanDung)
                        }
                        NPCMenuTileButton(title: "Quân trang", scale: s) {
                            onOpenShop(.quanTrang)
                        }
                        NPCMenuTileButton(title: "Nâng cấp", scale: s) {
                            dialogMessage = "Chức năng Nâng cấp sẽ mở ở bản tiếp theo nhé đồng chí!"
                        }
                        NPCMenuTileButton(title: "Mở rộng\nhành trang", scale: s) {
                            dialogMessage = "Dùng Túi hành trang trong Hành trang để mở rộng thêm ô!"
                        }
                        NPCMenuTileButton(title: "Bộ sưu tập", scale: s) {
                            dialogMessage = "Chức năng Bộ sưu tập sẽ mở ở bản tiếp theo!"
                        }
                        NPCMenuTileButton(title: "Phá hủy\nvật phẩm", scale: s) {
                            dialogMessage = "Chức năng Phá hủy vật phẩm sẽ mở ở bản tiếp theo!"
                        }
                    }
                } else {
                    NPCMenuTileButton(title: "Đóng", scale: s) {
                        onDismiss()
                    }
                }
            }
            .padding(.bottom, 14.0 * s)
        }
    }
}

struct NPCMenuTileButton: View {
    let title: String
    let scale: CGFloat
    let onTap: () -> Void

    @State private var isPressed: Bool = false

    var body: some View {
        let side: CGFloat = 65.0 * scale

        ZStack {
            if let img = Army3AssetStore.shared.uiImage(named: isPressed ? "menu1.png" : "menu0.png") {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: side, height: side)
            } else {
                RoundedRectangle(cornerRadius: 8.0 * scale)
                    .fill(isPressed ? Color.orange : Color.yellow)
                    .frame(width: side, height: side)
            }

            Text(title)
                .font(.system(size: 10.2 * scale, weight: .heavy, design: .rounded))
                .foregroundColor(Color(red: 0.22, green: 0.08, blue: 0.01))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 4.0 * scale)
        }
        .frame(width: side, height: side)
        .scaleEffect(isPressed ? 0.94 : 1.0)
        .shadow(color: Color.black.opacity(0.38), radius: 2.5 * scale, x: 0.0, y: 2.0 * scale)
        .animation(.easeOut(duration: 0.08), value: isPressed)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { _ in
                    if !isPressed { isPressed = true }
                }
                .onEnded { value in
                    isPressed = false
                    if abs(value.translation.width) < 36.0 && abs(value.translation.height) < 36.0 {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onTap()
                    }
                }
        )
    }
}

// MARK: - 2. Icon Hiệu Ứng Ngọc Quét Sáng ($Hdm::$Ras/$pft) & Đá Thiên Hà 8 Frame ($Hdm::$Kkp)

struct AnimatedItemIconView: View {
    let iconId: Int
    let size: CGFloat

    private var isGemShimmer: Bool { (7600...7649).contains(iconId) }
    private var isGalaxyAnim: Bool { Army3AssetStore.shared.isAnimatedGalaxyStone(iconId) }

    var body: some View {
        if isGemShimmer {
            if let img = Army3AssetStore.shared.spriteImage(forIconId: iconId) {
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    let nowMs = Int(timeline.date.timeIntervalSinceReferenceDate * 1000.0)
                    let rawPhase = (nowMs + (iconId - 7600) * 137) % 2600
                    let phase = rawPhase < 0 ? rawPhase + 2600 : rawPhase
                    let active = phase < 700
                    let progress = CGFloat(phase) / 700.0

                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: size, height: size)
                        .overlay(
                            Group {
                                if active {
                                    LinearGradient(
                                        colors: [Color.clear, Color.white.opacity(0.82), Color.clear],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    .frame(width: size * 0.52, height: size * 2.2)
                                    .rotationEffect(Angle(degrees: 35.0))
                                    .offset(
                                        x: (-size * 0.95) + progress * (size * 1.90),
                                        y: (-size * 0.95) + progress * (size * 1.90)
                                    )
                                    .blendMode(.screen)
                                }
                            }
                        )
                        .mask(
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFit()
                                .frame(width: size, height: size)
                        )
                }
            } else {
                fallbackBox
            }
        } else if isGalaxyAnim {
            TimelineView(.periodic(from: Date(), by: 0.12)) { timeline in
                let nowMs = Int(timeline.date.timeIntervalSinceReferenceDate * 1000.0)
                let frameId = Army3AssetStore.shared.animatedIconId(for: iconId, nowMs: nowMs)
                if let img = Army3AssetStore.shared.spriteImage(forIconId: frameId)
                    ?? Army3AssetStore.shared.spriteImage(forIconId: iconId) {
                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: size, height: size)
                } else {
                    fallbackBox
                }
            }
        } else {
            if let img = Army3AssetStore.shared.spriteImage(forIconId: iconId) {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: size, height: size)
            } else {
                fallbackBox
            }
        }
    }

    private var fallbackBox: some View {
        RoundedRectangle(cornerRadius: 3.5)
            .fill(Color.white.opacity(0.35))
            .frame(width: size, height: size)
    }
}

// MARK: - 3. Giao Diện Đôi Cửa Hàng + Hành Trang Chuẩn Tỉ Lệ Gốc (10 dòng, đủ 6 ô trang bị gồm Nón)

struct QuartermasterDualShopView: View {
    let mode: QuartermasterShopMode
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var selectedTabKey: String
    @State private var selectedShopItem: ShopItemDef? = nil
    @State private var selectedBagEntryId: UUID? = nil
    @State private var selectedEquippedType: Int? = nil
    @State private var statusBanner: String? = nil

    private let headerNavy = Color(red: 6.0 / 255.0, green: 56.0 / 255.0, blue: 96.0 / 255.0)
    private let subBarCyan = Color(red: 12.0 / 255.0, green: 162.0 / 255.0, blue: 222.0 / 255.0)
    private let rowBgLight = Color(red: 201.0 / 255.0, green: 237.0 / 255.0, blue: 251.0 / 255.0)
    private let rowBgAlt = Color(red: 186.0 / 255.0, green: 229.0 / 255.0, blue: 247.0 / 255.0)
    private let rowSelectedBg = Color(red: 255.0 / 255.0, green: 206.0 / 255.0, blue: 112.0 / 255.0)
    private let rowDivider = Color(red: 126.0 / 255.0, green: 196.0 / 255.0, blue: 224.0 / 255.0)
    private let nameDarkBlue = Color(red: 14.0 / 255.0, green: 72.0 / 255.0, blue: 116.0 / 255.0)

    init(mode: QuartermasterShopMode, inventory: PlayerInventoryStore, onClose: @escaping () -> Void) {
        self.mode = mode
        self.inventory = inventory
        self.onClose = onClose
        _selectedTabKey = State(initialValue: mode == .quanDung ? "vatpham" : "sung")
    }

    private var tabs: [(key: String, label: String)] {
        switch mode {
        case .quanDung:
            return [
                ("vatpham", "Vật\nPhẩm"),
                ("ngoc", "Ngọc")
            ]
        case .quanTrang:
            return [
                ("sung", "Súng"),
                ("toc", "Tóc"),
                ("ao", "Áo"),
                ("quan", "Quần"),
                ("non", "Nón"),
                ("balo", "Balo")
            ]
        }
    }

    private var currentTabItems: [ShopItemDef] {
        let all = Army3AssetStore.shared.data?.shopCatalog ?? []
        return all.filter { $0.category == selectedTabKey }
    }

    private var selectedBagEntry: BagItemEntry? {
        guard let id = selectedBagEntryId else { return nil }
        return inventory.bagEntries.first(where: { $0.id == id })
    }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            // Chuẩn tỉ lệ gốc IMG_9789: mỗi bảng gọn ~28% màn hình, chừa khoảng giữa rộng nhìn rõ NPC & nhân vật
            let panelW = min(max(proxy.size.width * 0.282, 202.0 * s), 242.0 * s)

            HStack(spacing: 0.0) {
                leftShopPanel(width: panelW, scale: s)

                ZStack(alignment: .bottom) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { onClose() }

                    if let msg = statusBanner {
                        Text(msg)
                            .font(.system(size: 10.0 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.white)
                            .padding(.horizontal, 11.0 * s)
                            .padding(.vertical, 5.5 * s)
                            .background(
                                Capsule()
                                    .fill(Color.black.opacity(0.76))
                                    .overlay(Capsule().stroke(Color.yellow.opacity(0.72), lineWidth: 1.0))
                            )
                            .padding(.bottom, 14.0 * s)
                            .allowsHitTesting(false)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                rightBagPanel(width: panelW, scale: s)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
    }

    // MARK: - Left Shop Panel
    @ViewBuilder
    private func leftShopPanel(width: CGFloat, scale s: CGFloat) -> some View {
        let items = currentTabItems

        VStack(spacing: 0.0) {
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 5.0 * s) {
                    ForEach(tabs, id: \.key) { tab in
                        let isAct = (selectedTabKey == tab.key)
                        ShopTabPillButton(title: tab.label, isSelected: isAct, scale: s) {
                            selectedTabKey = tab.key
                            selectedShopItem = nil
                        }
                    }
                }
                .padding(.horizontal, 6.0 * s)
                .padding(.vertical, 4.0 * s)
            }
            .frame(height: 36.0 * s)
            .background(headerNavy)

            HStack(spacing: 5.0 * s) {
                if let picked = selectedShopItem {
                    VStack(alignment: .leading, spacing: 0.5 * s) {
                        Text(picked.name)
                            .font(.system(size: 9.2 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Text(picked.desc)
                            .font(.system(size: 7.8 * s, weight: .semibold, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.92))
                            .lineLimit(1)
                    }
                    Spacer(minLength: 3.0 * s)
                    compactActionPill(title: "Mua", isPrimary: true, scale: s) {
                        let msg = inventory.buy(picked)
                        showToast(msg)
                    }
                } else {
                    Text("Chọn một vật phẩm (\(items.count))")
                        .font(.system(size: 9.4 * s, weight: .bold, design: .rounded))
                        .foregroundColor(Color.white)
                        .lineLimit(1)
                    Spacer(minLength: 0.0)
                }
            }
            .padding(.horizontal, 8.0 * s)
            .frame(height: 24.0 * s)
            .background(subBarCyan)

            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 0.0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                        let isSel = (selectedShopItem?.id == item.id)
                        shopRow(item: item, isSelected: isSel, isEven: idx % 2 == 0, scale: s)
                            .onTapGesture {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                if selectedShopItem?.id == item.id {
                                    let msg = inventory.buy(item)
                                    showToast(msg)
                                } else {
                                    selectedShopItem = item
                                }
                            }
                    }
                }
            }
            .background(rowBgLight)

            currencyFooterBar(scale: s)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .overlay(
            HStack {
                Spacer()
                Rectangle().fill(headerNavy).frame(width: 1.8)
            }
        )
    }

    @ViewBuilder
    private func shopRow(item: ShopItemDef, isSelected: Bool, isEven: Bool, scale s: CGFloat) -> some View {
        HStack(spacing: 6.5 * s) {
            itemIconBox(iconId: item.iconId, quantity: nil, scale: s)

            Text(item.name)
                .font(.system(size: 9.5 * s, weight: .bold, design: .rounded))
                .foregroundColor(isSelected ? Color(red: 0.25, green: 0.09, blue: 0.0) : nameDarkBlue)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 3.0 * s)

            HStack(spacing: 3.0 * s) {
                Text(PlayerInventoryStore.formatCurrency(item.price))
                    .font(.system(size: 9.4 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.20))
                    .shadow(color: Color.black.opacity(0.82), radius: 0.6, x: 0.0, y: 0.7)
                    .lineLimit(1)

                if let coinImg = Army3AssetStore.shared.uiImage(named: item.isGem ? "imgDiamond.png" : "imgMoney.png") {
                    Image(uiImage: coinImg)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 14.5 * s, height: 14.5 * s)
                }
            }
        }
        .padding(.horizontal, 6.5 * s)
        .frame(height: 27.5 * s)
        .background(isSelected ? rowSelectedBg : (isEven ? rowBgLight : rowBgAlt))
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(rowDivider).frame(height: 0.7)
            }
        )
    }

    // MARK: - Right Bag Panel (Hành trang)
    @ViewBuilder
    private func rightBagPanel(width: CGFloat, scale s: CGFloat) -> some View {
        let slots = inventory.allEquippedSlots

        VStack(spacing: 0.0) {
            ZStack {
                Text("Hành trang (\(inventory.bagEntries.count)/\(inventory.bagCapacity))")
                    .font(.system(size: 10.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.white)
                    .lineLimit(1)

                HStack {
                    Spacer()
                    Button(action: {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onClose()
                    }) {
                        Text("✕")
                            .font(.system(size: 10.8 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.white)
                            .frame(width: 22.0 * s, height: 22.0 * s)
                            .background(Circle().fill(Color.white.opacity(0.18)))
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, 6.0 * s)
                }
            }
            .frame(height: 36.0 * s)
            .background(headerNavy)

            HStack(spacing: 4.0 * s) {
                if let entry = selectedBagEntry, let def = inventory.itemDef(forId: entry.itemId) {
                    VStack(alignment: .leading, spacing: 0.5 * s) {
                        Text(def.name)
                            .font(.system(size: 9.0 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Text(def.desc)
                            .font(.system(size: 7.5 * s, weight: .semibold, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.90))
                            .lineLimit(1)
                    }
                    Spacer(minLength: 2.0 * s)
                    if (0...5).contains(def.itype) && def.partId >= 0 {
                        compactActionPill(title: "Mặc", isPrimary: true, scale: s) {
                            let msg = inventory.equip(entry: entry)
                            selectedBagEntryId = nil
                            showToast(msg)
                        }
                    } else if def.id == 477 {
                        compactActionPill(title: "Dùng", isPrimary: true, scale: s) {
                            let msg = inventory.useItem(entry: entry)
                            if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                                selectedBagEntryId = nil
                            }
                            showToast(msg)
                        }
                    }
                    compactActionPill(title: "Bán", isPrimary: false, scale: s) {
                        let msg = inventory.sell(entry: entry)
                        if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                            selectedBagEntryId = nil
                        }
                        showToast(msg)
                    }
                } else if let eqType = selectedEquippedType {
                    if let eqId = inventory.equippedByType[eqType], let def = inventory.itemDef(forId: eqId) {
                        VStack(alignment: .leading, spacing: 0.5 * s) {
                            Text(def.name)
                                .font(.system(size: 9.0 * s, weight: .heavy, design: .rounded))
                                .foregroundColor(Color.white)
                                .lineLimit(1)
                            Text(def.desc)
                                .font(.system(size: 7.5 * s, weight: .semibold, design: .rounded))
                                .foregroundColor(Color.white.opacity(0.90))
                                .lineLimit(1)
                        }
                        Spacer(minLength: 2.0 * s)
                        if eqType == 3 {
                            compactActionPill(title: "Tháo", isPrimary: false, scale: s) {
                                let msg = inventory.unequipHat()
                                selectedEquippedType = nil
                                showToast(msg)
                            }
                        }
                    } else {
                        Text("Ô Nón trống · Chọn Nón bên dưới để đội")
                            .font(.system(size: 8.6 * s, weight: .bold, design: .rounded))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Spacer(minLength: 0.0)
                    }
                } else {
                    Text("Chọn một vật phẩm")
                        .font(.system(size: 9.4 * s, weight: .bold, design: .rounded))
                        .foregroundColor(Color.white)
                        .lineLimit(1)
                    Spacer(minLength: 0.0)
                }
            }
            .padding(.horizontal, 8.0 * s)
            .frame(height: 24.0 * s)
            .background(subBarCyan)

            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 0.0) {
                    // Luôn hiện đủ 6 ô trang bị: Tóc, Quần, Áo, Nón, Balo, Súng
                    ForEach(Array(slots.enumerated()), id: \.element.id) { idx, slot in
                        let isSel = (selectedEquippedType == slot.id)
                        if let item = slot.item {
                            bagRow(
                                item: item,
                                quantity: nil,
                                isEquipped: true,
                                isSelected: isSel,
                                isEven: idx % 2 == 0,
                                scale: s
                            )
                            .onTapGesture {
                                selectedBagEntryId = nil
                                selectedEquippedType = (selectedEquippedType == slot.id) ? nil : slot.id
                            }
                        } else {
                            emptyEquipSlotRow(
                                label: slot.label,
                                isSelected: isSel,
                                isEven: idx % 2 == 0,
                                scale: s
                            )
                            .onTapGesture {
                                selectedBagEntryId = nil
                                selectedEquippedType = (selectedEquippedType == slot.id) ? nil : slot.id
                            }
                        }
                    }

                    Rectangle()
                        .fill(Color(red: 158.0 / 255.0, green: 218.0 / 255.0, blue: 242.0 / 255.0))
                        .frame(height: 8.0 * s)
                        .overlay(
                            VStack {
                                Rectangle().fill(rowDivider).frame(height: 0.7)
                                Spacer()
                                Rectangle().fill(rowDivider).frame(height: 0.7)
                            }
                        )

                    if inventory.bagEntries.isEmpty {
                        Text("Hành trang trống")
                            .font(.system(size: 9.2 * s, weight: .semibold, design: .rounded))
                            .foregroundColor(nameDarkBlue.opacity(0.65))
                            .padding(.vertical, 16.0 * s)
                    } else {
                        ForEach(Array(inventory.bagEntries.enumerated()), id: \.element.id) { idx, entry in
                            if let item = inventory.itemDef(forId: entry.itemId) {
                                let isSel = (selectedBagEntryId == entry.id)
                                bagRow(
                                    item: item,
                                    quantity: entry.quantity > 1 ? entry.quantity : nil,
                                    isEquipped: false,
                                    isSelected: isSel,
                                    isEven: idx % 2 == 0,
                                    scale: s
                                )
                                .onTapGesture {
                                    let impact = UIImpactFeedbackGenerator(style: .light)
                                    impact.impactOccurred()
                                    selectedEquippedType = nil
                                    if selectedBagEntryId == entry.id && (0...5).contains(item.itype) && item.partId >= 0 {
                                        let msg = inventory.equip(entry: entry)
                                        selectedBagEntryId = nil
                                        showToast(msg)
                                    } else {
                                        selectedBagEntryId = entry.id
                                    }
                                }
                            }
                        }
                    }
                }
            }
            .background(rowBgLight)

            currencyFooterBar(scale: s)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .overlay(
            HStack {
                Rectangle().fill(headerNavy).frame(width: 1.8)
                Spacer()
            }
        )
    }

    @ViewBuilder
    private func emptyEquipSlotRow(
        label: String,
        isSelected: Bool,
        isEven: Bool,
        scale s: CGFloat
    ) -> some View {
        HStack(spacing: 6.5 * s) {
            RoundedRectangle(cornerRadius: 4.0 * s, style: .continuous)
                .strokeBorder(nameDarkBlue.opacity(0.35), style: StrokeStyle(lineWidth: 1.0, dash: [3.0, 2.0]))
                .frame(width: 21.5 * s, height: 21.5 * s)
                .frame(width: 23.5 * s, height: 23.5 * s)

            Text("\(label) (Chưa đội)")
                .font(.system(size: 9.2 * s, weight: .semibold, design: .rounded))
                .foregroundColor(nameDarkBlue.opacity(0.58))
                .lineLimit(1)

            Spacer(minLength: 6.0 * s)
        }
        .padding(.horizontal, 6.5 * s)
        .frame(height: 27.5 * s)
        .background(isSelected ? rowSelectedBg : (isEven ? rowBgLight : rowBgAlt))
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(rowDivider).frame(height: 0.7)
            }
        )
    }

    @ViewBuilder
    private func bagRow(
        item: ShopItemDef,
        quantity: Int?,
        isEquipped: Bool,
        isSelected: Bool,
        isEven: Bool,
        scale s: CGFloat
    ) -> some View {
        ZStack(alignment: .bottomTrailing) {
            HStack(spacing: 6.5 * s) {
                itemIconBox(iconId: item.iconId, quantity: quantity, scale: s)

                Text(item.name)
                    .font(.system(size: 9.5 * s, weight: .bold, design: .rounded))
                    .foregroundColor(isSelected ? Color(red: 0.25, green: 0.09, blue: 0.0) : nameDarkBlue)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 6.0 * s)
            }
            .padding(.horizontal, 6.5 * s)
            .frame(height: 27.5 * s)
            .background(isSelected ? rowSelectedBg : (isEven ? rowBgLight : rowBgAlt))

            if isEquipped {
                Canvas { context, size in
                    var tri = Path()
                    tri.move(to: CGPoint(x: size.width, y: 0.0))
                    tri.addLine(to: CGPoint(x: size.width, y: size.height))
                    tri.addLine(to: CGPoint(x: 0.0, y: size.height))
                    tri.closeSubpath()
                    context.fill(tri, with: .color(Color(red: 46.0 / 255.0, green: 214.0 / 255.0, blue: 72.0 / 255.0)))
                }
                .frame(width: 9.5 * s, height: 9.5 * s)
            }
        }
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(rowDivider).frame(height: 0.7)
            }
        )
    }

    @ViewBuilder
    private func itemIconBox(iconId: Int, quantity: Int?, scale s: CGFloat) -> some View {
        ZStack(alignment: .bottomTrailing) {
            AnimatedItemIconView(iconId: iconId, size: 21.5 * s)

            if let q = quantity {
                Text("\(q)")
                    .font(.system(size: 8.0 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.25))
                    .shadow(color: Color.black, radius: 0.5, x: 0.0, y: 0.5)
                    .offset(x: 1.5 * s, y: 1.0 * s)
            }
        }
        .frame(width: 23.5 * s, height: 23.5 * s)
    }

    @ViewBuilder
    private func currencyFooterBar(scale s: CGFloat) -> some View {
        HStack(spacing: 8.0 * s) {
            HStack(spacing: 4.0 * s) {
                if let xuImg = Army3AssetStore.shared.uiImage(named: "imgMoney.png") {
                    Image(uiImage: xuImg)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 14.5 * s, height: 14.5 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.xu))
                    .font(.system(size: 9.5 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.22))
                    .lineLimit(1)
            }

            Spacer(minLength: 4.0 * s)

            HStack(spacing: 4.0 * s) {
                if let gemImg = Army3AssetStore.shared.uiImage(named: "imgDiamond.png") {
                    Image(uiImage: gemImg)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 14.5 * s, height: 14.5 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.ngoc))
                    .font(.system(size: 9.5 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 0.72, green: 0.94, blue: 1.0))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 10.0 * s)
        .frame(height: 25.0 * s)
        .background(headerNavy)
    }

    @ViewBuilder
    private func compactActionPill(title: String, isPrimary: Bool, scale s: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            action()
        }) {
            Text(title)
                .font(.system(size: 8.6 * s, weight: .heavy, design: .rounded))
                .foregroundColor(isPrimary ? Color(red: 0.24, green: 0.09, blue: 0.0) : Color.white)
                .padding(.horizontal, 7.5 * s)
                .padding(.vertical, 3.0 * s)
                .background(
                    RoundedRectangle(cornerRadius: 5.0 * s, style: .continuous)
                        .fill(isPrimary
                              ? Color(red: 1.0, green: 0.76, blue: 0.18)
                              : Color(red: 0.85, green: 0.30, blue: 0.20))
                        .overlay(
                            RoundedRectangle(cornerRadius: 5.0 * s, style: .continuous)
                                .stroke(Color.black.opacity(0.45), lineWidth: 0.9)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    private func showToast(_ msg: String) {
        statusBanner = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 1.8) {
            if statusBanner == msg {
                statusBanner = nil
            }
        }
    }
}

struct ShopTabPillButton: View {
    let title: String
    let isSelected: Bool
    let scale: CGFloat
    let onTap: () -> Void

    var body: some View {
        let w: CGFloat = 54.0 * scale
        let h: CGFloat = 28.0 * scale

        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            onTap()
        }) {
            ZStack {
                if let img = Army3AssetStore.shared.uiImage(named: isSelected ? "tabshop1.png" : "tabshop0.png") {
                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: w, height: h)
                } else {
                    RoundedRectangle(cornerRadius: 6.0 * scale)
                        .fill(isSelected ? Color.orange : Color.yellow)
                        .frame(width: w, height: h)
                }

                Text(title)
                    .font(.system(size: 8.8 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 0.22, green: 0.08, blue: 0.01))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
                    .padding(.horizontal, 3.0 * scale)
            }
            .frame(width: w, height: h)
        }
        .buttonStyle(.plain)
    }
}
