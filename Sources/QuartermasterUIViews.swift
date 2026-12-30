import SwiftUI
import UIKit

enum QuartermasterShopMode: Equatable {
    case quanDung   // Vật Phẩm + Ngọc
    case quanTrang  // Súng + Tóc + Áo + Quần + Nón + Balo
    case phaHuy     // Phá hủy vật phẩm trong Hành trang
}

// MARK: - 1. Khung Hội Thoại NPC & 6 Ô Menu Vàng Gốc (menu0.png / menu1.png)

struct NPCDialogOverlay: View {
    let npc: ClassicLobbyNPCPlacement
    let scale: CGFloat
    let onOpenShop: (QuartermasterShopMode) -> Void
    let onExpandBag: () -> String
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
                        RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                            .fill(Color.white)
                        RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                            .stroke(Color(red: 0.12, green: 0.12, blue: 0.15), lineWidth: 1.6 * s)

                        Text(activeSpeech)
                            .font(.system(size: 11.0 * s, weight: .bold))
                            .foregroundColor(Color(red: 0.08, green: 0.08, blue: 0.10))
                            .multilineTextAlignment(.center)
                            .padding(.leading, 64.0 * s)
                            .padding(.trailing, 14.0 * s)
                            .padding(.vertical, 8.0 * s)
                    }
                    .frame(width: min(455.0 * s, UIScreen.main.bounds.width * 0.70), height: 44.0 * s)
                    .shadow(color: Color.black.opacity(0.38), radius: 4.0 * s, x: 0.0, y: 2.0 * s)

                    if !npc.isGate, let portrait = Army3AssetStore.shared.npcImage(named: "\(npc.sprite).png") {
                        Image(uiImage: portrait)
                            .resizable()
                            .interpolation(.high)
                            .scaledToFit()
                            .frame(height: 78.0 * s)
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
                            dialogMessage = onExpandBag()
                        }
                        NPCMenuTileButton(title: "Bộ sưu tập", scale: s) {
                            dialogMessage = "Chức năng Bộ sưu tập sẽ mở ở bản tiếp theo!"
                        }
                        NPCMenuTileButton(title: "Phá hủy\nvật phẩm", scale: s) {
                            onOpenShop(.phaHuy)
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
        let side: CGFloat = 64.0 * scale

        ZStack {
            if let img = Army3AssetStore.shared.uiImage(named: isPressed ? "menu1.png" : "menu0.png") {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: side, height: side)
            } else {
                RoundedRectangle(cornerRadius: 6.0 * scale)
                    .fill(isPressed ? Color.orange : Color.yellow)
                    .frame(width: side, height: side)
            }

            Text(title)
                .font(.system(size: 10.0 * scale, weight: .bold))
                .foregroundColor(Color(red: 0.22, green: 0.08, blue: 0.01))
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 4.0 * scale)
        }
        .frame(width: side, height: side)
        .scaleEffect(isPressed ? 0.94 : 1.0)
        .shadow(color: Color.black.opacity(0.35), radius: 2.0 * scale, x: 0.0, y: 1.5 * scale)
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

// MARK: - 2. Icon Đúng Tỉ Lệ Gốc (Ngọc nhỏ gọn quét sáng chéo · Súng dài rõ nét · Đá thiên hà 8 frame)

struct AuthenticScaledItemIcon: View {
    let iconId: Int
    let isGun: Bool
    let scale: CGFloat

    private var isGemShimmer: Bool { (7600...7649).contains(iconId) }
    private var isGalaxyAnim: Bool { Army3AssetStore.shared.isAnimatedGalaxyStone(iconId) }

    /// Tính kích thước hiển thị chuẩn theo đúng pixel x4 thật của ảnh gốc (không ép vuông!)
    private func fittedSize(for img: UIImage) -> CGSize {
        let pxW = max(1.0, img.size.width)
        let pxH = max(1.0, img.size.height)
        // Hệ số 0.265 biến 48px Ngọc -> ~12.7pt, 80px Vật phẩm -> ~21pt, 192x48 Súng -> ~51x12.7pt
        var w = pxW * 0.265 * scale
        var h = pxH * 0.265 * scale

        let maxW: CGFloat = (isGun ? 52.0 : 24.5) * scale
        let maxH: CGFloat = (isGun ? 21.5 : 22.5) * scale
        let ratio = min(1.0, min(maxW / max(1.0, w), maxH / max(1.0, h)))
        w *= ratio
        h *= ratio
        return CGSize(width: max(4.0, w), height: max(4.0, h))
    }

    var body: some View {
        if isGemShimmer {
            if let img = Army3AssetStore.shared.spriteImage(forIconId: iconId) {
                let sz = fittedSize(for: img)
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    let nowMs = Int(timeline.date.timeIntervalSinceReferenceDate * 1000.0)
                    let rawPhase = (nowMs + (iconId - 7600) * 137) % 2600
                    let phase = rawPhase < 0 ? rawPhase + 2600 : rawPhase
                    let active = phase < 700
                    let progress = CGFloat(phase) / 700.0

                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: sz.width, height: sz.height)
                        .overlay(
                            Group {
                                if active {
                                    LinearGradient(
                                        colors: [Color.clear, Color.white.opacity(0.82), Color.clear],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                    .frame(width: sz.width * 0.45, height: sz.height * 2.2)
                                    .rotationEffect(Angle(degrees: 35.0))
                                    .offset(
                                        x: (-sz.width * 0.95) + progress * (sz.width * 1.90),
                                        y: (-sz.height * 0.95) + progress * (sz.height * 1.90)
                                    )
                                    .blendMode(.screen)
                                }
                            }
                        )
                        .mask(
                            Image(uiImage: img)
                                .resizable()
                                .frame(width: sz.width, height: sz.height)
                        )
                }
            } else {
                Color.clear.frame(width: 14.0 * scale, height: 14.0 * scale)
            }
        } else if isGalaxyAnim {
            TimelineView(.periodic(from: Date(), by: 0.12)) { timeline in
                let nowMs = Int(timeline.date.timeIntervalSinceReferenceDate * 1000.0)
                let frameId = Army3AssetStore.shared.animatedIconId(for: iconId, nowMs: nowMs)
                if let img = Army3AssetStore.shared.spriteImage(forIconId: frameId)
                    ?? Army3AssetStore.shared.spriteImage(forIconId: iconId) {
                    let sz = fittedSize(for: img)
                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: sz.width, height: sz.height)
                } else {
                    Color.clear.frame(width: 16.0 * scale, height: 16.0 * scale)
                }
            }
        } else {
            if let img = Army3AssetStore.shared.spriteImage(forIconId: iconId) {
                let sz = fittedSize(for: img)
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: sz.width, height: sz.height)
            } else {
                Color.clear.frame(width: 16.0 * scale, height: 16.0 * scale)
            }
        }
    }
}

// MARK: - 3. Giao Diện Đôi Cửa Hàng + Hành Trang Chuẩn Bản Gốc (Font thanh · Accordion xổ dọc · 7 ô mặc + 20 ô hành trang)

struct QuartermasterDualShopView: View {
    let mode: QuartermasterShopMode
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var selectedTabKey: String
    @State private var currentPage: Int = 1
    @State private var expandedShopItemId: Int? = nil
    @State private var bulkQtyPickerOpen: Bool = false
    @State private var selectedBulkQty: Int = 5

    @State private var expandedEquippedSlot: Int? = nil
    @State private var expandedBagSlotIndex: Int? = nil
    @State private var statusBanner: String? = nil

    private let itemsPerPage = 20

    private let headerNavy = Color(red: 5.0 / 255.0, green: 51.0 / 255.0, blue: 86.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let rowBg = Color(red: 196.0 / 255.0, green: 235.0 / 255.0, blue: 250.0 / 255.0)
    private let rowSelectedBg = Color(red: 8.0 / 255.0, green: 108.0 / 255.0, blue: 174.0 / 255.0)
    private let detailDrawerBg = Color(red: 5.0 / 255.0, green: 42.0 / 255.0, blue: 72.0 / 255.0)
    private let rowDivider = Color(red: 142.0 / 255.0, green: 204.0 / 255.0, blue: 229.0 / 255.0)
    private let nameTextBlue = Color(red: 14.0 / 255.0, green: 62.0 / 255.0, blue: 102.0 / 255.0)
    private let equipGreen = Color(red: 58.0 / 255.0, green: 218.0 / 255.0, blue: 72.0 / 255.0)
    private let priceYellow = Color(red: 1.0, green: 0.92, blue: 0.22)

    init(mode: QuartermasterShopMode, inventory: PlayerInventoryStore, onClose: @escaping () -> Void) {
        self.mode = mode
        self.inventory = inventory
        self.onClose = onClose
        _selectedTabKey = State(initialValue: mode == .quanTrang ? "sung" : "vatpham")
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
        case .phaHuy:
            return [
                ("phahuy", "Phá\nhủy")
            ]
        }
    }

    private var allItemsInCurrentTab: [ShopItemDef] {
        guard mode != .phaHuy else { return [] }
        let all = Army3AssetStore.shared.data?.shopCatalog ?? []
        return all.filter {
            $0.category == selectedTabKey && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id)
        }
    }

    private var totalPages: Int {
        max(1, (allItemsInCurrentTab.count + itemsPerPage - 1) / itemsPerPage)
    }

    private var pagedShopItems: [ShopItemDef] {
        let all = allItemsInCurrentTab
        let safePage = max(1, min(currentPage, totalPages))
        let start = (safePage - 1) * itemsPerPage
        let end = min(all.count, start + itemsPerPage)
        guard start < end else { return [] }
        return Array(all[start..<end])
    }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let panelW = min(max(proxy.size.width * 0.276, 198.0 * s), 238.0 * s)

            HStack(spacing: 0.0) {
                leftShopPanel(width: panelW, scale: s)

                ZStack(alignment: .bottom) {
                    Color.clear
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

                rightBagPanel(width: panelW, scale: s)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
    }

    // MARK: - Left Shop Panel (Chuẩn bản gốc + Accordion xổ dọc + Phân trang)
    @ViewBuilder
    private func leftShopPanel(width: CGFloat, scale s: CGFloat) -> some View {
        let items = pagedShopItems
        let safePage = max(1, min(currentPage, totalPages))

        VStack(spacing: 0.0) {
            // 1. Header tabs
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6.0 * s) {
                    ForEach(tabs, id: \.key) { tab in
                        let isAct = (selectedTabKey == tab.key)
                        ShopTabPillButton(title: tab.label, isSelected: isAct, scale: s) {
                            selectedTabKey = tab.key
                            currentPage = 1
                            expandedShopItemId = nil
                            bulkQtyPickerOpen = false
                        }
                    }
                }
                .padding(.horizontal, 8.0 * s)
                .padding(.vertical, 3.5 * s)
            }
            .frame(height: 35.0 * s)
            .background(headerNavy)

            // 2. Thanh phụ cyan có logo 12+ và tiêu đề (Trang X/Y)
            HStack(spacing: 5.0 * s) {
                if let badge12 = Army3AssetStore.shared.uiImage(named: "12+.png") {
                    Image(uiImage: badge12)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 15.0 * s, height: 15.0 * s)
                }

                if mode == .phaHuy {
                    Text("Chọn món bên Hành trang để phá hủy")
                        .font(.system(size: 8.8 * s, weight: .semibold))
                        .foregroundColor(Color.white)
                        .lineLimit(1)
                } else {
                    Text("Chọn một vật phẩm (Trang \(safePage)/\(totalPages))")
                        .font(.system(size: 9.0 * s, weight: .semibold))
                        .foregroundColor(Color.white)
                        .lineLimit(1)
                }
                Spacer(minLength: 0.0)
            }
            .padding(.horizontal, 6.0 * s)
            .frame(height: 22.0 * s)
            .background(subBarCyan)

            // 3. Danh sách vật phẩm + khung chi tiết xổ dọc ngay bên dưới món chọn
            if mode == .phaHuy {
                VStack(spacing: 8.0 * s) {
                    Spacer()
                    Text("Phá hủy vật phẩm")
                        .font(.system(size: 10.5 * s, weight: .bold))
                        .foregroundColor(nameTextBlue)
                    Text("Chọn vật phẩm trong Hành trang bên phải rồi bấm Phá hủy để dọn trống ô chứa.")
                        .font(.system(size: 8.8 * s, weight: .regular))
                        .foregroundColor(nameTextBlue.opacity(0.85))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 14.0 * s)
                    Spacer()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background(rowBg)
            } else {
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVStack(spacing: 0.0) {
                        ForEach(items) { item in
                            let isExpanded = (expandedShopItemId == item.id)
                            shopRow(item: item, isSelected: isExpanded, scale: s)
                                .onTapGesture {
                                    let impact = UIImpactFeedbackGenerator(style: .light)
                                    impact.impactOccurred()
                                    if expandedShopItemId == item.id {
                                        expandedShopItemId = nil
                                        bulkQtyPickerOpen = false
                                    } else {
                                        expandedShopItemId = item.id
                                        bulkQtyPickerOpen = false
                                        selectedBulkQty = 5
                                    }
                                }

                            if isExpanded {
                                shopInlineDetailDrawer(item: item, scale: s)
                            }
                        }

                        // Thanh phân trang cuối danh sách chuẩn gốc: "Kéo lên để cập nhật thêm" / chuyển trang
                        if totalPages > 1 {
                            Button(action: {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                expandedShopItemId = nil
                                bulkQtyPickerOpen = false
                                currentPage = (safePage < totalPages) ? (safePage + 1) : 1
                            }) {
                                HStack(spacing: 4.0 * s) {
                                    Spacer()
                                    Text(safePage < totalPages
                                         ? "Kéo lên để cập nhật thêm (Trang \(safePage + 1)/\(totalPages))"
                                         : "Quay lại Trang 1/\(totalPages)")
                                        .font(.system(size: 8.6 * s, weight: .medium))
                                        .foregroundColor(nameTextBlue)
                                    Spacer()
                                }
                                .frame(height: 26.0 * s)
                                .background(rowBg.opacity(0.95))
                                .overlay(
                                    VStack {
                                        Spacer()
                                        Rectangle().fill(rowDivider).frame(height: 0.6)
                                    }
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .background(rowBg)
            }

            // 4. Thanh tiền Xu / Ngọc dưới đáy
            currencyFooterBar(scale: s)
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
    private func shopRow(item: ShopItemDef, isSelected: Bool, scale s: CGFloat) -> some View {
        let isGun = (item.itype == 5)
        let iconColW: CGFloat = (isGun ? 54.0 : 25.0) * s

        HStack(spacing: 5.5 * s) {
            ZStack {
                AuthenticScaledItemIcon(iconId: item.iconId, isGun: isGun, scale: s)
            }
            .frame(width: iconColW, height: 23.0 * s)

            Text(item.name)
                .font(.system(size: 9.2 * s, weight: isSelected ? .semibold : .medium))
                .foregroundColor(isSelected ? Color.white : nameTextBlue)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 2.0 * s)

            // Hiển thị 1 giá hoặc 2 giá song song (Xu + Ngọc như Ngọc V trong video gốc!)
            HStack(spacing: 4.5 * s) {
                priceTagView(amount: item.price, isGem: item.isGem, scale: s)
                if let gemAlt = item.altGemPrice {
                    priceTagView(amount: gemAlt, isGem: true, scale: s)
                }
            }
        }
        .padding(.horizontal, 5.5 * s)
        .frame(height: 26.5 * s)
        .background(isSelected ? rowSelectedBg : rowBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(isSelected ? Color.white.opacity(0.22) : rowDivider).frame(height: 0.65)
            }
        )
    }

    @ViewBuilder
    private func shopInlineDetailDrawer(item: ShopItemDef, scale s: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 3.5 * s) {
            // Dòng chỉ số (nếu có)
            ForEach(item.statSummaryLines, id: \.self) { line in
                Text(line)
                    .font(.system(size: 8.6 * s, weight: .semibold))
                    .foregroundColor(Color(red: 0.50, green: 0.96, blue: 0.62))
            }

            // Cấp độ yêu cầu
            Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                .font(.system(size: 8.4 * s, weight: .medium))
                .foregroundColor(Color(red: 1.0, green: 0.86, blue: 0.36))

            // Mô tả chi tiết
            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 8.3 * s, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.92))
                    .fixedSize(horizontal: false, vertical: true)
            }

            // Thanh chọn số lượng khi bấm "Mua nhiều"
            if bulkQtyPickerOpen {
                HStack(spacing: 4.0 * s) {
                    Text("SL:")
                        .font(.system(size: 8.2 * s, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.85))
                    ForEach([2, 5, 10, 20], id: \.self) { qty in
                        Button(action: { selectedBulkQty = qty }) {
                            Text("x\(qty)")
                                .font(.system(size: 8.0 * s, weight: .semibold))
                                .foregroundColor(selectedBulkQty == qty ? Color(red: 0.16, green: 0.06, blue: 0.0) : Color.white)
                                .padding(.horizontal, 5.5 * s)
                                .padding(.vertical, 2.0 * s)
                                .background(
                                    RoundedRectangle(cornerRadius: 3.0 * s)
                                        .fill(selectedBulkQty == qty ? Color(red: 1.0, green: 0.78, blue: 0.20) : Color.white.opacity(0.14))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    Spacer(minLength: 2.0 * s)
                    sharpActionButton(title: "Xác nhận", isAccent: true, scale: s) {
                        let msg = inventory.buy(item, quantity: selectedBulkQty, useAltGem: false)
                        bulkQtyPickerOpen = false
                        showToast(msg)
                    }
                }
                .padding(.top, 2.0 * s)
            }

            // Hàng nút Mua chuẩn bản gốc (1 giá: Mua + Mua nhiều | 2 giá: Mua vàng + Mua ngọc + Mua nhiều)
            HStack(spacing: 5.0 * s) {
                Spacer(minLength: 0.0)
                if item.altGemPrice != nil {
                    sharpActionButton(title: "Mua vàng", isAccent: true, scale: s) {
                        showToast(inventory.buy(item, quantity: 1, useAltGem: false))
                    }
                    sharpActionButton(title: "Mua ngọc", isAccent: true, scale: s) {
                        showToast(inventory.buy(item, quantity: 1, useAltGem: true))
                    }
                } else {
                    sharpActionButton(title: "Mua", isAccent: true, scale: s) {
                        showToast(inventory.buy(item, quantity: 1, useAltGem: false))
                    }
                }
                sharpActionButton(title: "Mua nhiều", isAccent: false, scale: s) {
                    bulkQtyPickerOpen.toggle()
                }
            }
            .padding(.top, 2.5 * s)
        }
        .padding(.horizontal, 8.0 * s)
        .padding(.vertical, 6.5 * s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(detailDrawerBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(Color.white.opacity(0.25)).frame(height: 0.8)
            }
        )
    }

    // MARK: - Right Bag Panel (7 ô trang bị + 20 ô hành trang trống sẵn chuẩn gốc)
    @ViewBuilder
    private func rightBagPanel(width: CGFloat, scale s: CGFloat) -> some View {
        let slots = inventory.allEquippedSlots

        VStack(spacing: 0.0) {
            // 1. Tiêu đề Hành trang phẳng gọn (không có nút tròn hoạt hình)
            ZStack {
                Text("Hành trang")
                    .font(.system(size: 10.6 * s, weight: .bold))
                    .foregroundColor(Color.white)

                HStack {
                    Spacer()
                    Button(action: {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onClose()
                    }) {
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

            // 2. Thanh phụ cyan chuẩn gốc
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

            // 3. Danh sách cố định: 7 ô trang bị trên người + bagCapacity (mặc định 20) ô hành trang
            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 0.0) {
                    // 7 ô trang bị (0: Tóc, 1: Quần, 2: Áo, 3: Nón, 4: Balo, 5: Súng, 6: Huy chương)
                    ForEach(slots) { slot in
                        let isExp = (expandedEquippedSlot == slot.id)
                        if let item = slot.item {
                            bagRow(
                                item: item,
                                quantity: nil,
                                isEquipped: true,
                                isSelected: isExp,
                                scale: s
                            )
                            .onTapGesture {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                expandedBagSlotIndex = nil
                                expandedEquippedSlot = (expandedEquippedSlot == slot.id) ? nil : slot.id
                            }

                            if isExp {
                                equippedInlineDetailDrawer(slot: slot, item: item, scale: s)
                            }
                        } else {
                            emptySlotRow(scale: s)
                        }
                    }

                    // Cố định đúng bagCapacity (mặc định 20) ô hành trang — ô trống vẫn hiện sẵn ngay từ đầu!
                    ForEach(0..<inventory.bagCapacity, id: \.self) { slotIdx in
                        if let entry = inventory.bagEntry(at: slotIdx),
                           let item = inventory.itemDef(forId: entry.itemId) {
                            let isExp = (expandedBagSlotIndex == slotIdx)
                            bagRow(
                                item: item,
                                quantity: entry.quantity > 1 ? entry.quantity : nil,
                                isEquipped: false,
                                isSelected: isExp,
                                scale: s
                            )
                            .onTapGesture {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                expandedEquippedSlot = nil
                                expandedBagSlotIndex = (expandedBagSlotIndex == slotIdx) ? nil : slotIdx
                            }

                            if isExp {
                                bagInlineDetailDrawer(entry: entry, item: item, scale: s)
                            }
                        } else {
                            emptySlotRow(scale: s)
                        }
                    }
                }
            }
            .background(rowBg)

            // 4. Thanh tiền Xu / Ngọc dưới đáy
            currencyFooterBar(scale: s)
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
    private func equippedInlineDetailDrawer(slot: EquippedSlotDisplay, item: ShopItemDef, scale s: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 3.5 * s) {
            ForEach(item.statSummaryLines, id: \.self) { line in
                Text(line)
                    .font(.system(size: 8.5 * s, weight: .semibold))
                    .foregroundColor(Color(red: 0.50, green: 0.96, blue: 0.62))
            }
            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 8.2 * s, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.90))
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 5.0 * s) {
                if slot.id == 0 {
                    // Chuẩn gốc: chỉ Tóc mới có nút Tháo ra để lộ Nón!
                    Text("Tháo tóc để hiển thị nón")
                        .font(.system(size: 7.8 * s, weight: .regular))
                        .foregroundColor(Color.white.opacity(0.70))
                        .lineLimit(1)
                    Spacer(minLength: 4.0 * s)
                    sharpActionButton(title: "Tháo ra", isAccent: false, scale: s) {
                        let msg = inventory.unequipHair()
                        expandedEquippedSlot = nil
                        showToast(msg)
                    }
                } else {
                    // Quần / Áo / Nón / Balo / Súng đang mặc trên người không tự tháo ra được, chỉ đổi đồ khác
                    Text("Đang trang bị · Chọn món khác bên dưới để đổi")
                        .font(.system(size: 7.8 * s, weight: .regular))
                        .foregroundColor(Color.white.opacity(0.75))
                        .fixedSize(horizontal: false, vertical: true)
                    Spacer(minLength: 0.0)
                }
            }
            .padding(.top, 2.0 * s)
        }
        .padding(.horizontal, 8.0 * s)
        .padding(.vertical, 6.0 * s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(detailDrawerBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(Color.white.opacity(0.25)).frame(height: 0.8)
            }
        )
    }

    @ViewBuilder
    private func bagInlineDetailDrawer(entry: BagItemEntry, item: ShopItemDef, scale s: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 3.5 * s) {
            ForEach(item.statSummaryLines, id: \.self) { line in
                Text(line)
                    .font(.system(size: 8.5 * s, weight: .semibold))
                    .foregroundColor(Color(red: 0.50, green: 0.96, blue: 0.62))
            }
            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 8.2 * s, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.90))
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 5.0 * s) {
                Spacer(minLength: 0.0)
                if mode == .phaHuy {
                    sharpActionButton(title: "Phá hủy", isAccent: false, isDanger: true, scale: s) {
                        let msg = inventory.destroy(entry: entry)
                        expandedBagSlotIndex = nil
                        showToast(msg)
                    }
                } else {
                    if (0...5).contains(item.itype) && item.partId >= 0 {
                        sharpActionButton(title: "Trang bị", isAccent: true, scale: s) {
                            let msg = inventory.equip(entry: entry)
                            expandedBagSlotIndex = nil
                            showToast(msg)
                        }
                    } else if item.id == 477 {
                        sharpActionButton(title: "Sử dụng", isAccent: true, scale: s) {
                            let msg = inventory.useItem(entry: entry)
                            if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                                expandedBagSlotIndex = nil
                            }
                            showToast(msg)
                        }
                    }
                    sharpActionButton(title: "Bán", isAccent: false, scale: s) {
                        let msg = inventory.sell(entry: entry)
                        if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                            expandedBagSlotIndex = nil
                        }
                        showToast(msg)
                    }
                }
            }
            .padding(.top, 2.0 * s)
        }
        .padding(.horizontal, 8.0 * s)
        .padding(.vertical, 6.0 * s)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(detailDrawerBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(Color.white.opacity(0.25)).frame(height: 0.8)
            }
        )
    }

    @ViewBuilder
    private func emptySlotRow(scale s: CGFloat) -> some View {
        Rectangle()
            .fill(rowBg)
            .frame(height: 26.5 * s)
            .overlay(
                VStack {
                    Spacer()
                    Rectangle().fill(rowDivider).frame(height: 0.65)
                }
            )
    }

    @ViewBuilder
    private func bagRow(
        item: ShopItemDef,
        quantity: Int?,
        isEquipped: Bool,
        isSelected: Bool,
        scale s: CGFloat
    ) -> some View {
        let isGun = (item.itype == 5)
        let iconColW: CGFloat = (isGun ? 50.0 : 25.0) * s

        ZStack(alignment: .bottomTrailing) {
            HStack(spacing: 5.5 * s) {
                ZStack(alignment: .bottomTrailing) {
                    AuthenticScaledItemIcon(iconId: item.iconId, isGun: isGun, scale: s)
                        .frame(width: iconColW, height: 23.0 * s)

                    if let q = quantity {
                        Text("\(q)")
                            .font(.system(size: 7.8 * s, weight: .bold))
                            .foregroundColor(priceYellow)
                            .shadow(color: Color.black, radius: 0.4, x: 0.5, y: 0.5)
                            .offset(x: 1.0 * s, y: 0.5 * s)
                    }
                }
                .frame(width: iconColW, height: 23.0 * s)

                Text(item.name)
                    .font(.system(size: 9.2 * s, weight: isSelected ? .semibold : .medium))
                    .foregroundColor(isSelected ? Color.white : nameTextBlue)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)

                Spacer(minLength: 6.0 * s)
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
                Rectangle().fill(isSelected ? Color.white.opacity(0.22) : rowDivider).frame(height: 0.65)
            }
        )
    }

    @ViewBuilder
    private func priceTagView(amount: Int, isGem: Bool, scale s: CGFloat) -> some View {
        HStack(spacing: 2.5 * s) {
            Text(PlayerInventoryStore.formatCurrency(amount))
                .font(.system(size: 8.8 * s, weight: .bold))
                .foregroundColor(priceYellow)
                .shadow(color: Color.black.opacity(0.88), radius: 0.4, x: 0.6, y: 0.6)
                .lineLimit(1)

            if let coinImg = Army3AssetStore.shared.uiImage(named: isGem ? "imgDiamond.png" : "imgMoney.png") {
                Image(uiImage: coinImg)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 13.5 * s, height: 13.5 * s)
            }
        }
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
                        .frame(width: 14.0 * s, height: 14.0 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.xu))
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(priceYellow)
                    .lineLimit(1)
            }

            Spacer(minLength: 4.0 * s)

            HStack(spacing: 4.0 * s) {
                if let gemImg = Army3AssetStore.shared.uiImage(named: "imgDiamond.png") {
                    Image(uiImage: gemImg)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 14.0 * s, height: 14.0 * s)
                }
                Text(PlayerInventoryStore.formatCurrency(inventory.ngoc))
                    .font(.system(size: 9.2 * s, weight: .bold))
                    .foregroundColor(Color(red: 0.72, green: 0.94, blue: 1.0))
                    .lineLimit(1)
            }
        }
        .padding(.horizontal, 9.0 * s)
        .frame(height: 24.0 * s)
        .background(headerNavy)
    }

    @ViewBuilder
    private func sharpActionButton(
        title: String,
        isAccent: Bool,
        isDanger: Bool = false,
        scale s: CGFloat,
        action: @escaping () -> Void
    ) -> some View {
        let fillCol: Color = isDanger
            ? Color(red: 0.78, green: 0.22, blue: 0.16)
            : (isAccent ? Color(red: 0.96, green: 0.72, blue: 0.14) : Color(red: 0.10, green: 0.56, blue: 0.84))
        let txtCol: Color = isAccent ? Color(red: 0.20, green: 0.08, blue: 0.0) : Color.white

        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            action()
        }) {
            Text(title)
                .font(.system(size: 8.2 * s, weight: .bold))
                .foregroundColor(txtCol)
                .padding(.horizontal, 7.5 * s)
                .padding(.vertical, 3.2 * s)
                .background(
                    RoundedRectangle(cornerRadius: 3.5 * s, style: .continuous)
                        .fill(fillCol)
                        .overlay(
                            RoundedRectangle(cornerRadius: 3.5 * s, style: .continuous)
                                .stroke(Color.white.opacity(0.32), lineWidth: 0.7)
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
        let w: CGFloat = 52.0 * scale
        let h: CGFloat = 27.0 * scale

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
                    RoundedRectangle(cornerRadius: 5.0 * scale)
                        .fill(isSelected ? Color.orange : Color.yellow)
                        .frame(width: w, height: h)
                }

                Text(title)
                    .font(.system(size: 8.4 * scale, weight: .bold))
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
