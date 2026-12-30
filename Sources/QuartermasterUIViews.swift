import SwiftUI
import UIKit

enum QuartermasterShopMode: Equatable {
    case quanDung   // Vật Phẩm + Ngọc
    case quanTrang  // Súng + Tóc + Áo + Quần + Nón + Balo
}

// MARK: - 1. Khung Hội Thoại NPC & 6 Ô Menu Vàng Gốc (menu0.png / menu1.png — Chuẩn IMG_9788)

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
            // Bấm vùng trống phía trên để đóng menu NPC
            Color.black.opacity(0.24)
                .ignoresSafeArea(.all)
                .contentShape(Rectangle())
                .onTapGesture { onDismiss() }

            VStack(spacing: 7.0 * s) {
                Spacer()

                // Hộp thoại trắng viền đen + đầu NPC nhô lên mép trên bên trái (chuẩn IMG_9788)
                ZStack(alignment: .bottomLeading) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                            .fill(Color.white)
                        RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                            .stroke(Color(red: 0.12, green: 0.12, blue: 0.15), lineWidth: 1.8 * s)

                        Text(activeSpeech)
                            .font(.system(size: 11.8 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                            .multilineTextAlignment(.center)
                            .padding(.leading, 68.0 * s)
                            .padding(.trailing, 18.0 * s)
                            .padding(.vertical, 10.0 * s)
                    }
                    .frame(width: min(465.0 * s, UIScreen.main.bounds.width * 0.72), height: 48.0 * s)
                    .shadow(color: Color.black.opacity(0.42), radius: 5.0 * s, x: 0.0, y: 2.5 * s)

                    // Chân dung NPC cắt lớn nhô lên bên trái hộp thoại
                    if !npc.isGate, let portrait = Army3AssetStore.shared.npcImage(named: "\(npc.sprite).png") {
                        Image(uiImage: portrait)
                            .resizable()
                            .interpolation(.high)
                            .scaledToFit()
                            .frame(height: 82.0 * s)
                            .clipped()
                            .offset(x: 10.0 * s, y: -22.0 * s)
                            .allowsHitTesting(false)
                    }
                }

                // Hàng 6 ô vuông vàng gốc menu0/menu1 cho NPC Quân nhu (hoặc nút Đóng cho NPC khác)
                if npc.id == 0 {
                    HStack(spacing: 5.5 * s) {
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
                            dialogMessage = "Chức năng Mở rộng hành trang sẽ mở ở bản tiếp theo!"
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
        let side: CGFloat = 68.0 * scale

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
                .font(.system(size: 10.6 * scale, weight: .heavy, design: .rounded))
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

// MARK: - 2. Giao Diện Đôi Cửa Hàng + Hành Trang Chuẩn Gốc 100% (IMG_9789)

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
                ("vatpham", "Vật Phẩm"),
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
            let panelW = min(max(proxy.size.width * 0.355, 224.0 * s), 312.0 * s)

            HStack(spacing: 0.0) {
                // BẢNG TRÁI: CỬA HÀNG QUÂN NHU
                leftShopPanel(width: panelW, scale: s)

                // KHOẢNG GIỮA TRONG SUỐT: nhìn thấy thẳng sảnh thành phố + nhân vật mặc đồ trực tiếp!
                ZStack(alignment: .bottom) {
                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture { onClose() }

                    if let msg = statusBanner {
                        Text(msg)
                            .font(.system(size: 10.5 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.white)
                            .padding(.horizontal, 12.0 * s)
                            .padding(.vertical, 6.0 * s)
                            .background(
                                Capsule()
                                    .fill(Color.black.opacity(0.75))
                                    .overlay(Capsule().stroke(Color.yellow.opacity(0.7), lineWidth: 1.0))
                            )
                            .padding(.bottom, 16.0 * s)
                            .allowsHitTesting(false)
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)

                // BẢNG PHẢI: HÀNH TRANG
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
            // 1. Thanh Tab trên cùng nền xanh đậm + nút tabshop0/tabshop1 gốc
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6.0 * s) {
                    ForEach(tabs, id: \.key) { tab in
                        let isAct = (selectedTabKey == tab.key)
                        ShopTabPillButton(title: tab.label, isSelected: isAct, scale: s) {
                            selectedTabKey = tab.key
                            selectedShopItem = nil
                        }
                    }
                }
                .padding(.horizontal, 8.0 * s)
                .padding(.vertical, 5.0 * s)
            }
            .frame(height: 44.0 * s)
            .background(headerNavy)

            // 2. Thanh phụ xanh cyan: tiêu đề / mô tả món đang chọn + nút Mua
            HStack(spacing: 6.0 * s) {
                if let picked = selectedShopItem {
                    VStack(alignment: .leading, spacing: 1.0 * s) {
                        Text(picked.name)
                            .font(.system(size: 10.2 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Text(picked.desc)
                            .font(.system(size: 8.6 * s, weight: .semibold, design: .rounded))
                            .foregroundColor(Color.white.opacity(0.92))
                            .lineLimit(1)
                    }
                    Spacer(minLength: 4.0 * s)
                    compactActionPill(title: "Mua", isPrimary: true, scale: s) {
                        let msg = inventory.buy(picked)
                        showToast(msg)
                    }
                } else {
                    Text("Chọn một vật phẩm (\(items.count) món)")
                        .font(.system(size: 10.4 * s, weight: .bold, design: .rounded))
                        .foregroundColor(Color.white)
                        .lineLimit(1)
                    Spacer(minLength: 0.0)
                }
            }
            .padding(.horizontal, 10.0 * s)
            .frame(height: 30.0 * s)
            .background(subBarCyan)

            // 3. Danh sách vật phẩm chuẩn thứ tự dataItem gốc
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 0.0) {
                    ForEach(Array(items.enumerated()), id: \.element.id) { idx, item in
                        let isSel = (selectedShopItem?.id == item.id)
                        shopRow(item: item, isSelected: isSel, isEven: idx % 2 == 0, scale: s)
                            .onTapGesture {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                if selectedShopItem?.id == item.id {
                                    // Bấm lần 2 trên món đang chọn -> mua nhanh!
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

            // 4. Thanh tiền Xu / Ngọc dưới đáy chuẩn IMG_9789
            currencyFooterBar(scale: s)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .overlay(
            HStack {
                Spacer()
                Rectangle().fill(headerNavy).frame(width: 2.0)
            }
        )
    }

    @ViewBuilder
    private func shopRow(item: ShopItemDef, isSelected: Bool, isEven: Bool, scale s: CGFloat) -> some View {
        HStack(spacing: 8.0 * s) {
            itemIconBox(iconId: item.iconId, quantity: nil, scale: s)

            Text(item.name)
                .font(.system(size: 10.5 * s, weight: .bold, design: .rounded))
                .foregroundColor(isSelected ? Color(red: 0.25, green: 0.09, blue: 0.0) : nameDarkBlue)
                .lineLimit(1)
                .minimumScaleFactor(0.78)

            Spacer(minLength: 4.0 * s)

            HStack(spacing: 4.0 * s) {
                Text(PlayerInventoryStore.formatCurrency(item.price))
                    .font(.system(size: 10.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.20))
                    .shadow(color: Color.black.opacity(0.82), radius: 0.7, x: 0.0, y: 0.8)
                    .lineLimit(1)

                if let coinImg = Army3AssetStore.shared.uiImage(named: item.isGem ? "imgDiamond.png" : "imgMoney.png") {
                    Image(uiImage: coinImg)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 17.0 * s, height: 17.0 * s)
                }
            }
        }
        .padding(.horizontal, 8.0 * s)
        .frame(height: 34.0 * s)
        .background(isSelected ? rowSelectedBg : (isEven ? rowBgLight : rowBgAlt))
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(rowDivider).frame(height: 0.8)
            }
        )
    }

    // MARK: - Right Bag Panel (Hành trang)
    @ViewBuilder
    private func rightBagPanel(width: CGFloat, scale s: CGFloat) -> some View {
        let equipped = inventory.orderedEquippedItems

        VStack(spacing: 0.0) {
            // 1. Tiêu đề Hành trang + nút Đóng X gọn gàng
            ZStack {
                Text("Hành trang")
                    .font(.system(size: 12.2 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.white)

                HStack {
                    Spacer()
                    Button(action: {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onClose()
                    }) {
                        Text("✕")
                            .font(.system(size: 12.0 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(Color.white)
                            .frame(width: 26.0 * s, height: 26.0 * s)
                            .background(Circle().fill(Color.white.opacity(0.18)))
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, 8.0 * s)
                }
            }
            .frame(height: 44.0 * s)
            .background(headerNavy)

            // 2. Thanh phụ xanh cyan: Chọn một vật phẩm / nút Trang bị / Tháo / Bán
            HStack(spacing: 5.0 * s) {
                if let entry = selectedBagEntry, let def = inventory.itemDef(forId: entry.itemId) {
                    Text(def.name)
                        .font(.system(size: 10.0 * s, weight: .heavy, design: .rounded))
                        .foregroundColor(Color.white)
                        .lineLimit(1)
                    Spacer(minLength: 3.0 * s)
                    if (0...5).contains(def.itype) && def.partId >= 0 {
                        compactActionPill(title: "Trang bị", isPrimary: true, scale: s) {
                            let msg = inventory.equip(entry: entry)
                            selectedBagEntryId = nil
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
                } else if let eqType = selectedEquippedType,
                          let eqId = inventory.equippedByType[eqType],
                          let def = inventory.itemDef(forId: eqId) {
                    Text("Đang mặc: \(def.name)")
                        .font(.system(size: 9.8 * s, weight: .heavy, design: .rounded))
                        .foregroundColor(Color.white)
                        .lineLimit(1)
                    Spacer(minLength: 3.0 * s)
                    if eqType == 3 {
                        compactActionPill(title: "Tháo", isPrimary: false, scale: s) {
                            let msg = inventory.unequipHat()
                            selectedEquippedType = nil
                            showToast(msg)
                        }
                    }
                } else {
                    Text("Chọn một vật phẩm")
                        .font(.system(size: 10.4 * s, weight: .bold, design: .rounded))
                        .foregroundColor(Color.white)
                        .lineLimit(1)
                    Spacer(minLength: 0.0)
                }
            }
            .padding(.horizontal, 10.0 * s)
            .frame(height: 30.0 * s)
            .background(subBarCyan)

            // 3. Danh sách 2 ngăn chuẩn IMG_9789: Đồ đang mặc (tam giác xanh lá) -> Dải ngăn cách -> Đồ trong hành trang
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 0.0) {
                    ForEach(Array(equipped.enumerated()), id: \.element.id) { idx, item in
                        let isSel = (selectedEquippedType == item.itype)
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
                            selectedEquippedType = (selectedEquippedType == item.itype) ? nil : item.itype
                        }
                    }

                    // Dải ngăn cách giữa ô trang bị đang mặc & hành trang (giống hệt khoảng trống trong IMG_9789)
                    Rectangle()
                        .fill(Color(red: 158.0 / 255.0, green: 218.0 / 255.0, blue: 242.0 / 255.0))
                        .frame(height: 12.0 * s)
                        .overlay(
                            VStack {
                                Rectangle().fill(rowDivider).frame(height: 0.8)
                                Spacer()
                                Rectangle().fill(rowDivider).frame(height: 0.8)
                            }
                        )

                    if inventory.bagEntries.isEmpty {
                        Text("Hành trang trống")
                            .font(.system(size: 10.0 * s, weight: .semibold, design: .rounded))
                            .foregroundColor(nameDarkBlue.opacity(0.65))
                            .padding(.vertical, 20.0 * s)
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
                                        // Bấm lần 2 để mặc nhanh luôn!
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

            // 4. Thanh tiền Xu / Ngọc dưới đáy chuẩn IMG_9789
            currencyFooterBar(scale: s)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .overlay(
            HStack {
                Rectangle().fill(headerNavy).frame(width: 2.0)
                Spacer()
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
            HStack(spacing: 8.0 * s) {
                itemIconBox(iconId: item.iconId, quantity: quantity, scale: s)

                Text(item.name)
                    .font(.system(size: 10.5 * s, weight: .bold, design: .rounded))
                    .foregroundColor(isSelected ? Color(red: 0.25, green: 0.09, blue: 0.0) : nameDarkBlue)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)

                Spacer(minLength: 8.0 * s)
            }
            .padding(.horizontal, 8.0 * s)
            .frame(height: 34.0 * s)
            .background(isSelected ? rowSelectedBg : (isEven ? rowBgLight : rowBgAlt))

            // Tam giác xanh lá góc dưới phải đánh dấu đồ đang mặc (y hệt IMG_9789!)
            if isEquipped {
                Canvas { context, size in
                    var tri = Path()
                    tri.move(to: CGPoint(x: size.width, y: 0.0))
                    tri.addLine(to: CGPoint(x: size.width, y: size.height))
                    tri.addLine(to: CGPoint(x: 0.0, y: size.height))
                    tri.closeSubpath()
                    context.fill(tri, with: .color(Color(red: 46.0 / 255.0, green: 214.0 / 255.0, blue: 72.0 / 255.0)))
                }
                .frame(width: 11.0 * s, height: 11.0 * s)
            }
        }
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(rowDivider).frame(height: 0.8)
            }
        )
    }

    @ViewBuilder
    private func itemIconBox(iconId: Int, quantity: Int?, scale s: CGFloat) -> some View {
        ZStack(alignment: .bottomTrailing) {
            if let img = Army3AssetStore.shared.spriteImage(forIconId: iconId) {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 27.0 * s, height: 27.0 * s)
            } else {
                RoundedRectangle(cornerRadius: 4.0 * s)
                    .fill(Color.white.opacity(0.4))
                    .frame(width: 27.0 * s, height: 27.0 * s)
            }

            if let q = quantity {
                Text("\(q)")
                    .font(.system(size: 8.8 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.25))
                    .shadow(color: Color.black, radius: 0.6, x: 0.0, y: 0.6)
                    .offset(x: 2.0 * s, y: 1.0 * s)
            }
        }
        .frame(width: 29.0 * s, height: 29.0 * s)
    }

    @ViewBuilder
    private func currencyFooterBar(scale s: CGFloat) -> some View {
        HStack(spacing: 12.0 * s) {
            HStack(spacing: 5.0 * s) {
                if let xuImg = Army3AssetStore.shared.uiImage(named: "imgMoney.png") {
                    Image(uiImage: xuImg)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 17.0 * s, height: 17.0 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.xu))
                    .font(.system(size: 10.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.22))
                    .lineLimit(1)
            }

            Spacer(minLength: 4.0 * s)

            HStack(spacing: 5.0 * s) {
                if let gemImg = Army3AssetStore.shared.uiImage(named: "imgDiamond.png") {
                    Image(uiImage: gemImg)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 17.0 * s, height: 17.0 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.ngoc))
                    .font(.system(size: 10.6 * s, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 0.72, green: 0.94, blue: 1.0))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 12.0 * s)
        .frame(height: 30.0 * s)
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
                .font(.system(size: 9.6 * s, weight: .heavy, design: .rounded))
                .foregroundColor(isPrimary ? Color(red: 0.24, green: 0.09, blue: 0.0) : Color.white)
                .padding(.horizontal, 9.0 * s)
                .padding(.vertical, 4.0 * s)
                .background(
                    RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                        .fill(isPrimary
                              ? Color(red: 1.0, green: 0.76, blue: 0.18)
                              : Color(red: 0.85, green: 0.30, blue: 0.20))
                        .overlay(
                            RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                                .stroke(Color.black.opacity(0.45), lineWidth: 1.0)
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
        let w: CGFloat = 62.0 * scale
        let h: CGFloat = 34.0 * scale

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
                    RoundedRectangle(cornerRadius: 7.0 * scale)
                        .fill(isSelected ? Color.orange : Color.yellow)
                        .frame(width: w, height: h)
                }

                Text(title)
                    .font(.system(size: 9.8 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(Color(red: 0.22, green: 0.08, blue: 0.01))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.75)
                    .padding(.horizontal, 4.0 * scale)
            }
            .frame(width: w, height: h)
        }
        .buttonStyle(.plain)
    }
}
