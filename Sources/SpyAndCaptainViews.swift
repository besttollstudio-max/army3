import SwiftUI
import UIKit

// MARK: - Modal Enums for NPC Gián điệp & NPC Đại úy

enum SpyFeatureModal: Equatable {
    case mysteryBox
    case guaranteedBox
}

enum CaptainFeatureModal: Equatable {
    case dailyQuests
    case luckyWheel
    case passCard
}

// MARK: - Shared Server-Authentic Palette & Small Helpers

private enum SpyCaptainPalette {
    static let headerNavy = Color(red: 0.0 / 255.0, green: 64.0 / 255.0, blue: 114.0 / 255.0)
    static let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    static let panelBg = Color(red: 12.0 / 255.0, green: 42.0 / 255.0, blue: 74.0 / 255.0)
    static let cardBg = Color(red: 177.0 / 255.0, green: 223.0 / 255.0, blue: 242.0 / 255.0)
    static let cardDarkBg = Color(red: 18.0 / 255.0, green: 64.0 / 255.0, blue: 108.0 / 255.0)
    static let goldYellow = Color(red: 1.0, green: 0.86, blue: 0.22)
    static let darkText = Color(red: 14.0 / 255.0, green: 44.0 / 255.0, blue: 78.0 / 255.0)

    static func rarityColor(_ rarity: Int) -> Color {
        switch rarity {
        case 0: return Color(red: 0.72, green: 0.82, blue: 0.90) // Thường
        case 1: return Color(red: 0.34, green: 0.88, blue: 0.56) // Hiếm
        case 2: return Color(red: 0.34, green: 0.74, blue: 1.00) // Rất hiếm
        case 3: return Color(red: 0.86, green: 0.44, blue: 1.00) // Cực hiếm
        default: return Color(red: 1.00, green: 0.80, blue: 0.16) // Đặc biệt (Ô vàng)
        }
    }
}

private struct RewardSpriteThumbnail: View {
    let kind: SpyRewardKind
    let itemId: Int?
    let inventory: PlayerInventoryStore
    let size: CGFloat
    let scale: CGFloat

    var body: some View {
        ZStack {
            if kind == .xu {
                if let img = Army3AssetStore.shared.uiImage(named: "imgMoney.png") {
                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: size * 0.78, height: size * 0.78)
                } else {
                    Circle()
                        .fill(Color.yellow)
                        .frame(width: size * 0.65, height: size * 0.65)
                }
            } else if kind == .ngoc {
                if let img = Army3AssetStore.shared.uiImage(named: "imgDiamond.png") {
                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: size * 0.78, height: size * 0.78)
                } else {
                    Circle()
                        .fill(Color.cyan)
                        .frame(width: size * 0.65, height: size * 0.65)
                }
            } else if let iid = itemId, let def = inventory.itemDef(forId: iid) {
                AuthenticScaledItemIcon(
                    iconId: def.iconId,
                    isGun: def.itype == 5 && !def.isFullBodySkin,
                    scale: scale * 0.92
                )
                .frame(width: size, height: size)
            } else if let img = Army3AssetStore.shared.uiImage(named: "chest.png") {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: size * 0.78, height: size * 0.78)
            }
        }
        .frame(width: size, height: size)
    }
}

private struct ClassicActionPillButton: View {
    let title: String
    let bgColor: Color
    let textColor: Color
    let scale: CGFloat
    let disabled: Bool
    let action: () -> Void

    init(
        title: String,
        bgColor: Color = Color(red: 0.98, green: 0.72, blue: 0.14),
        textColor: Color = Color(red: 0.22, green: 0.08, blue: 0.02),
        scale: CGFloat,
        disabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.bgColor = bgColor
        self.textColor = textColor
        self.scale = scale
        self.disabled = disabled
        self.action = action
    }

    var body: some View {
        Button(action: {
            guard !disabled else { return }
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            action()
        }) {
            Text(title)
                .font(.system(size: 10.5 * scale, weight: .heavy, design: .rounded))
                .foregroundColor(disabled ? Color.white.opacity(0.65) : textColor)
                .padding(.horizontal, 10.0 * scale)
                .padding(.vertical, 5.5 * scale)
                .background(
                    RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                        .fill(disabled ? Color.gray.opacity(0.55) : bgColor)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                        .stroke(Color.black.opacity(0.55), lineWidth: 1.1 * scale)
                )
        }
        .buttonStyle(.plain)
        .disabled(disabled)
    }
}

// MARK: - 1. NPC Gián Điệp: HÒM BÍ ẨN ($Dfr)

struct SpyMysteryBoxView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var isOpening: Bool = false
    @State private var statusText: String = "Mỗi lần mở: 1 hòm + 1 chìa"
    @State private var lastRewards: [SpyRewardEntry] = []
    @State private var selectedPreview: SpyRewardEntry? = nil

    private var boxCount: Int { inventory.quantityOfItemInBag(432) }
    private var keyCount: Int { inventory.quantityOfItemInBag(433) }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let w = min(proxy.size.width * 0.88, 600.0 * s)
            let h = min(proxy.size.height * 0.90, 344.0 * s)

            ZStack {
                Color.black.opacity(0.58)
                    .ignoresSafeArea(.all)
                    .onTapGesture {
                        if !isOpening { onClose() }
                    }

                VStack(spacing: 0.0) {
                    // Header
                    HStack {
                        Text("HÒM BÍ ẨN")
                            .font(.system(size: 13.0 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(SpyCaptainPalette.goldYellow)

                        Spacer()

                        HStack(spacing: 10.0 * s) {
                            Text("Hòm: \(boxCount)")
                                .font(.system(size: 10.5 * s, weight: .bold))
                                .foregroundColor(Color.white)
                            Text("Chìa khóa: \(keyCount)")
                                .font(.system(size: 10.5 * s, weight: .bold))
                                .foregroundColor(SpyCaptainPalette.goldYellow)
                        }

                        ClassicActionPillButton(title: "Đóng", bgColor: Color(red: 0.86, green: 0.28, blue: 0.24), textColor: Color.white, scale: s, disabled: isOpening) {
                            onClose()
                        }
                        .padding(.leading, 8.0 * s)
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 7.0 * s)
                    .background(SpyCaptainPalette.headerNavy)

                    // Status subbar
                    HStack {
                        Text(isOpening ? "Đang mở hòm..." : statusText)
                            .font(.system(size: 10.0 * s, weight: .bold))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Spacer()
                        Text("Xu: \(PlayerInventoryStore.formatCurrency(inventory.xu))  ·  Ngọc: \(PlayerInventoryStore.formatCurrency(inventory.ngoc))")
                            .font(.system(size: 9.8 * s, weight: .bold))
                            .foregroundColor(SpyCaptainPalette.goldYellow)
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 4.5 * s)
                    .background(SpyCaptainPalette.subBarCyan)

                    // Body: Left = Results & Open Buttons, Right = Pool 5 rarities
                    HStack(spacing: 8.0 * s) {
                        VStack(spacing: 8.0 * s) {
                            ZStack {
                                RoundedRectangle(cornerRadius: 8.0 * s, style: .continuous)
                                    .fill(SpyCaptainPalette.cardDarkBg)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8.0 * s, style: .continuous)
                                            .stroke(SpyCaptainPalette.goldYellow.opacity(0.65), lineWidth: 1.4 * s)
                                    )

                                if lastRewards.isEmpty {
                                    VStack(spacing: 6.0 * s) {
                                        RewardSpriteThumbnail(kind: .item, itemId: 432, inventory: inventory, size: 54.0 * s, scale: s)
                                            .scaleEffect(isOpening ? 1.12 : 1.0)
                                            .animation(.easeInOut(duration: 0.22), value: isOpening)
                                        Text(isOpening ? "Đang mở hòm..." : "Có thể nhận Ô vàng - đặc biệt!")
                                            .font(.system(size: 10.0 * s, weight: .bold))
                                            .foregroundColor(SpyCaptainPalette.goldYellow)
                                            .multilineTextAlignment(.center)
                                    }
                                    .padding(8.0 * s)
                                } else {
                                    VStack(spacing: 5.0 * s) {
                                        Text(lastRewards.count == 1 ? "Bạn nhận được:" : "Bạn nhận được (x\(lastRewards.count)):")
                                            .font(.system(size: 10.0 * s, weight: .heavy))
                                            .foregroundColor(SpyCaptainPalette.goldYellow)

                                        ScrollView(.vertical, showsIndicators: false) {
                                            VStack(spacing: 4.0 * s) {
                                                ForEach(lastRewards.indices, id: \.self) { rIdx in
                                                    let rw = lastRewards[rIdx]
                                                    HStack(spacing: 6.0 * s) {
                                                        RewardSpriteThumbnail(kind: rw.kind, itemId: rw.itemId, inventory: inventory, size: 28.0 * s, scale: s * 0.85)
                                                        VStack(alignment: .leading, spacing: 1.0) {
                                                            Text(rw.name)
                                                                .font(.system(size: 9.8 * s, weight: .bold))
                                                                .foregroundColor(SpyCaptainPalette.rarityColor(rw.rarity))
                                                                .lineLimit(1)
                                                            Text(PlayerInventoryStore.rarityTitle(rw.rarity))
                                                                .font(.system(size: 8.4 * s, weight: .semibold))
                                                                .foregroundColor(Color.white.opacity(0.75))
                                                        }
                                                        Spacer()
                                                    }
                                                    .padding(.horizontal, 6.0 * s)
                                                    .padding(.vertical, 3.0 * s)
                                                    .background(
                                                        RoundedRectangle(cornerRadius: 5.0 * s)
                                                            .fill(rw.isGoldSlot ? Color.yellow.opacity(0.20) : Color.black.opacity(0.25))
                                                    )
                                                }
                                            }
                                            .padding(.horizontal, 6.0 * s)
                                        }
                                    }
                                    .padding(.vertical, 6.0 * s)
                                }
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)

                            HStack(spacing: 6.0 * s) {
                                ClassicActionPillButton(title: "Mở hòm", scale: s, disabled: isOpening) {
                                    triggerOpen(count: 1)
                                }
                                ClassicActionPillButton(title: "Mở x5", bgColor: Color(red: 1.0, green: 0.56, blue: 0.14), textColor: Color.white, scale: s, disabled: isOpening) {
                                    triggerOpen(count: 5)
                                }
                            }
                        }
                        .frame(width: w * 0.38)

                        // Right: Pool preview
                        VStack(alignment: .leading, spacing: 5.0 * s) {
                            Text("Có thể nhận được (bấm vào ô để xem):")
                                .font(.system(size: 9.6 * s, weight: .bold))
                                .foregroundColor(Color.white)

                            let cols = Array(repeating: GridItem(.flexible(), spacing: 5.0 * s), count: 4)
                            ScrollView(.vertical, showsIndicators: false) {
                                LazyVGrid(columns: cols, spacing: 5.0 * s) {
                                    ForEach(PlayerInventoryStore.mysteryBoxPool) { entry in
                                        let borderCol = SpyCaptainPalette.rarityColor(entry.rarity)
                                        let isSel = (selectedPreview?.id == entry.id)
                                        VStack(spacing: 2.0 * s) {
                                            RewardSpriteThumbnail(kind: entry.kind, itemId: entry.itemId, inventory: inventory, size: 32.0 * s, scale: s * 0.85)
                                            Text(entry.name)
                                                .font(.system(size: 7.8 * s, weight: .bold))
                                                .foregroundColor(entry.isGoldSlot ? SpyCaptainPalette.goldYellow : Color.white)
                                                .lineLimit(1)
                                        }
                                        .padding(4.0 * s)
                                        .frame(maxWidth: .infinity)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6.0 * s)
                                                .fill(entry.isGoldSlot ? Color(red: 0.45, green: 0.32, blue: 0.04) : SpyCaptainPalette.cardDarkBg)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 6.0 * s)
                                                .stroke(isSel ? Color.white : borderCol, lineWidth: (isSel ? 2.0 : 1.2) * s)
                                        )
                                        .onTapGesture {
                                            selectedPreview = entry
                                        }
                                    }
                                }
                                .padding(.vertical, 2.0 * s)
                            }

                            if let sel = selectedPreview {
                                HStack {
                                    Text("[\(PlayerInventoryStore.rarityTitle(sel.rarity))] \(sel.name)")
                                        .font(.system(size: 9.4 * s, weight: .bold))
                                        .foregroundColor(SpyCaptainPalette.rarityColor(sel.rarity))
                                    Spacer()
                                    if sel.isGoldSlot {
                                        Text("Ô vàng - đặc biệt!")
                                            .font(.system(size: 9.0 * s, weight: .heavy))
                                            .foregroundColor(SpyCaptainPalette.goldYellow)
                                    }
                                }
                                .padding(.horizontal, 7.0 * s)
                                .padding(.vertical, 4.0 * s)
                                .background(RoundedRectangle(cornerRadius: 5.0 * s).fill(Color.black.opacity(0.35)))
                            }
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .padding(9.0 * s)
                    .background(SpyCaptainPalette.panelBg)
                }
                .frame(width: w, height: h)
                .clipShape(RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous)
                        .stroke(SpyCaptainPalette.subBarCyan, lineWidth: 1.8 * s)
                )
                .shadow(color: Color.black.opacity(0.55), radius: 10.0 * s, x: 0.0, y: 4.0 * s)
            }
        }
        .ignoresSafeArea(.all)
    }

    private func triggerOpen(count: Int) {
        isOpening = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
            let res = inventory.openMysteryBox(count: count)
            isOpening = false
            statusText = res.message
            if res.ok {
                lastRewards = res.rewards
            }
        }
    }
}

// MARK: - 2. NPC Gián Điệp: HÒM ĐẢM BẢO ($BQU)

struct SpyGuaranteedBoxView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var isSpinning: Bool = false
    @State private var highlightIndex: Int? = nil
    @State private var statusText: String = "Mỗi lượt ra 1 món chưa nhận, quay đủ 12 lượt là nhận hết."
    @State private var selectedEntry: SpyRewardEntry? = nil

    private var pool: [SpyRewardEntry] { PlayerInventoryStore.guaranteedBoxPool }
    private var remainingCount: Int { pool.filter { !inventory.guaranteedClaimedIds.contains($0.id) }.count }
    private var ticketCount: Int { inventory.quantityOfItemInBag(468) }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let w = min(proxy.size.width * 0.88, 600.0 * s)
            let h = min(proxy.size.height * 0.90, 344.0 * s)

            ZStack {
                Color.black.opacity(0.58)
                    .ignoresSafeArea(.all)
                    .onTapGesture {
                        if !isSpinning { onClose() }
                    }

                VStack(spacing: 0.0) {
                    HStack {
                        Text("HÒM ĐẢM BẢO · Vòng \(inventory.guaranteedRound)")
                            .font(.system(size: 12.5 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(SpyCaptainPalette.goldYellow)
                        Spacer()
                        Text("Còn \(remainingCount)/\(pool.count) món  ·  Vé: \(ticketCount)")
                            .font(.system(size: 10.0 * s, weight: .bold))
                            .foregroundColor(Color.white)
                        ClassicActionPillButton(title: "Đóng", bgColor: Color(red: 0.86, green: 0.28, blue: 0.24), textColor: Color.white, scale: s, disabled: isSpinning) {
                            onClose()
                        }
                        .padding(.leading, 8.0 * s)
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 7.0 * s)
                    .background(SpyCaptainPalette.headerNavy)

                    HStack {
                        Text(isSpinning ? "Đang quay..." : statusText)
                            .font(.system(size: 9.8 * s, weight: .bold))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Spacer()
                        Text("Xu: \(PlayerInventoryStore.formatCurrency(inventory.xu))  ·  Ngọc: \(PlayerInventoryStore.formatCurrency(inventory.ngoc))")
                            .font(.system(size: 9.6 * s, weight: .bold))
                            .foregroundColor(SpyCaptainPalette.goldYellow)
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 4.5 * s)
                    .background(SpyCaptainPalette.subBarCyan)

                    VStack(spacing: 7.0 * s) {
                        let cols = Array(repeating: GridItem(.flexible(), spacing: 6.0 * s), count: 4)
                        LazyVGrid(columns: cols, spacing: 6.0 * s) {
                            ForEach(pool.indices, id: \.self) { idx in
                                let entry = pool[idx]
                                let claimed = inventory.guaranteedClaimedIds.contains(entry.id)
                                let lit = (highlightIndex == idx)
                                let nameColor: Color = claimed ? Color.white.opacity(0.45) : (entry.isGoldSlot ? SpyCaptainPalette.goldYellow : Color.white)
                                let fillColor: Color = lit ? Color.orange.opacity(0.45) : (entry.isGoldSlot ? Color(red: 0.42, green: 0.30, blue: 0.04) : SpyCaptainPalette.cardDarkBg)
                                let strokeColor: Color = lit ? Color.white : (claimed ? Color.gray.opacity(0.5) : SpyCaptainPalette.rarityColor(entry.rarity))
                                let strokeW: CGFloat = (lit ? 2.2 : 1.2) * s
                                ZStack(alignment: .topTrailing) {
                                    VStack(spacing: 2.0 * s) {
                                        RewardSpriteThumbnail(kind: entry.kind, itemId: entry.itemId, inventory: inventory, size: 34.0 * s, scale: s * 0.88)
                                            .opacity(claimed ? 0.35 : 1.0)
                                        Text(entry.name)
                                            .font(.system(size: 8.2 * s, weight: .bold))
                                            .foregroundColor(nameColor)
                                            .lineLimit(1)
                                    }
                                    .padding(5.0 * s)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6.0 * s)
                                            .fill(fillColor)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6.0 * s)
                                            .stroke(strokeColor, lineWidth: strokeW)
                                    )

                                    if claimed {
                                        Text("Đã nhận")
                                            .font(.system(size: 7.2 * s, weight: .heavy))
                                            .foregroundColor(Color.white)
                                            .padding(.horizontal, 4.0 * s)
                                            .padding(.vertical, 1.5 * s)
                                            .background(Capsule().fill(Color.green.opacity(0.85)))
                                            .padding(3.0 * s)
                                    }
                                }
                                .onTapGesture {
                                    selectedEntry = entry
                                }
                            }
                        }

                        if let sel = selectedEntry {
                            Text("Ô chọn: \(sel.name) (\(PlayerInventoryStore.rarityTitle(sel.rarity)))")
                                .font(.system(size: 9.4 * s, weight: .bold))
                                .foregroundColor(SpyCaptainPalette.goldYellow)
                                .lineLimit(1)
                        }

                        HStack(spacing: 8.0 * s) {
                            if remainingCount == 0 {
                                ClassicActionPillButton(title: "Mở vòng mới (Vòng \(inventory.guaranteedRound + 1))", bgColor: Color(red: 0.22, green: 0.78, blue: 0.44), textColor: Color.white, scale: s) {
                                    inventory.resetGuaranteedBoxRound()
                                    statusText = "Đã mở vòng mới #\(inventory.guaranteedRound)!"
                                    highlightIndex = nil
                                }
                            } else {
                                let xuCost = inventory.guaranteedSpinCost(currency: .xu)
                                let gemCost = inventory.guaranteedSpinCost(currency: .ngoc)
                                let tkCost = inventory.guaranteedSpinCost(currency: .ticket)
                                ClassicActionPillButton(title: "Quay \(PlayerInventoryStore.formatCurrency(xuCost)) xu", scale: s, disabled: isSpinning) {
                                    runSpin(currency: .xu)
                                }
                                ClassicActionPillButton(title: "Quay \(gemCost) ngọc", bgColor: Color(red: 0.14, green: 0.76, blue: 0.92), textColor: Color(red: 0.02, green: 0.12, blue: 0.22), scale: s, disabled: isSpinning) {
                                    runSpin(currency: .ngoc)
                                }
                                ClassicActionPillButton(title: "Quay \(tkCost) vé", bgColor: Color(red: 0.96, green: 0.48, blue: 0.16), textColor: Color.white, scale: s, disabled: isSpinning) {
                                    runSpin(currency: .ticket)
                                }
                            }
                        }
                    }
                    .padding(10.0 * s)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(SpyCaptainPalette.panelBg)
                }
                .frame(width: w, height: h)
                .clipShape(RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous)
                        .stroke(SpyCaptainPalette.subBarCyan, lineWidth: 1.8 * s)
                )
            }
        }
        .ignoresSafeArea(.all)
    }

    private func runSpin(currency: PlayerInventoryStore.GuaranteedPayCurrency) {
        let cost = inventory.guaranteedSpinCost(currency: currency)
        if currency == .xu && inventory.xu < cost { statusText = "Bạn không đủ \(PlayerInventoryStore.formatCurrency(cost)) xu."; return }
        if currency == .ngoc && inventory.ngoc < cost { statusText = "Bạn không đủ \(cost) ngọc."; return }
        if currency == .ticket && ticketCount < cost { statusText = "Bạn không đủ \(cost) vé quân nhu."; return }

        isSpinning = true
        statusText = "Đang quay..."
        for step in 0..<8 {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(step) * 0.065) {
                highlightIndex = (step * 3 + Int.random(in: 0..<pool.count)) % pool.count
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.56) {
            let res = inventory.spinGuaranteedBox(currency: currency)
            isSpinning = false
            statusText = res.message
            if let rw = res.reward, let idx = pool.firstIndex(where: { $0.id == rw.id }) {
                highlightIndex = idx
                selectedEntry = rw
            }
        }
    }
}

// MARK: - 3. NPC Đại Úy: NHIỆM VỤ HẰNG NGÀY ($yqN)

struct CaptainDailyQuestView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var statusText: String = "Hoàn thành nhiệm vụ để nhận thưởng EXP quân hàm & vật phẩm."

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let w = min(proxy.size.width * 0.86, 580.0 * s)
            let h = min(proxy.size.height * 0.88, 340.0 * s)

            ZStack {
                Color.black.opacity(0.58)
                    .ignoresSafeArea(.all)
                    .onTapGesture { onClose() }

                VStack(spacing: 0.0) {
                    HStack {
                        Text("NHIỆM VỤ HẰNG NGÀY")
                            .font(.system(size: 13.0 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(SpyCaptainPalette.goldYellow)
                        Spacer()
                        Text("\(inventory.currentRankName) (Cấp \(inventory.playerLevel) · \(inventory.currentExpPercent)%)")
                            .font(.system(size: 10.0 * s, weight: .bold))
                            .foregroundColor(Color.white)
                        ClassicActionPillButton(title: "Đóng", bgColor: Color(red: 0.86, green: 0.28, blue: 0.24), textColor: Color.white, scale: s) {
                            onClose()
                        }
                        .padding(.leading, 8.0 * s)
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 7.0 * s)
                    .background(SpyCaptainPalette.headerNavy)

                    HStack {
                        Text(statusText)
                            .font(.system(size: 9.6 * s, weight: .bold))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Spacer()
                        ClassicActionPillButton(title: "Tập luyện (\(inventory.remainingDailyDrills)/\(PlayerInventoryStore.maxDailyDrills))", bgColor: Color(red: 0.22, green: 0.78, blue: 0.44), textColor: Color.white, scale: s * 0.90, disabled: inventory.remainingDailyDrills <= 0) {
                            statusText = inventory.completeTrainingDrill()
                        }
                        ClassicActionPillButton(title: "Làm mới ngày", bgColor: Color(red: 0.25, green: 0.45, blue: 0.72), textColor: Color.white, scale: s * 0.90) {
                            statusText = inventory.resetDailyQuests()
                        }
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 4.5 * s)
                    .background(SpyCaptainPalette.subBarCyan)

                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(spacing: 6.0 * s) {
                            ForEach(inventory.dailyQuests) { q in
                                HStack(spacing: 8.0 * s) {
                                    RewardSpriteThumbnail(
                                        kind: q.rewardItemId != nil ? .item : .xu,
                                        itemId: q.rewardItemId,
                                        inventory: inventory,
                                        size: 36.0 * s,
                                        scale: s * 0.88
                                    )
                                    .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(SpyCaptainPalette.headerNavy.opacity(0.65)))

                                    VStack(alignment: .leading, spacing: 2.5 * s) {
                                        HStack {
                                            Text(q.title)
                                                .font(.system(size: 10.6 * s, weight: .heavy))
                                                .foregroundColor(SpyCaptainPalette.goldYellow)
                                            Spacer()
                                            Text("\(q.progress)/\(q.target)")
                                                .font(.system(size: 10.0 * s, weight: .heavy))
                                                .foregroundColor(q.isCompleted ? Color.green : Color.white)
                                        }
                                        Text(q.detail)
                                            .font(.system(size: 9.0 * s, weight: .medium))
                                            .foregroundColor(Color.white.opacity(0.85))
                                        let rewardItemName: String = q.rewardItemId.flatMap { inventory.itemDef(forId: $0)?.name } ?? ""
                                        let itemPart = rewardItemName.isEmpty ? "" : " · \(rewardItemName) x\(q.rewardItemQty)"
                                        Text("Thưởng: +\(PlayerInventoryStore.formatCurrency(q.rewardXu)) xu · +\(q.rewardNgoc) ngọc · +\(q.rewardExp) EXP\(itemPart)")
                                            .font(.system(size: 8.8 * s, weight: .bold))
                                            .foregroundColor(Color(red: 0.62, green: 0.94, blue: 1.0))
                                            .lineLimit(1)
                                    }

                                    if q.claimed {
                                        Text("Đã nhận")
                                            .font(.system(size: 9.5 * s, weight: .heavy))
                                            .foregroundColor(Color.white.opacity(0.70))
                                            .padding(.horizontal, 8.0 * s)
                                            .padding(.vertical, 5.0 * s)
                                            .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(Color.gray.opacity(0.45)))
                                    } else {
                                        ClassicActionPillButton(title: "Nhận", scale: s, disabled: !q.isCompleted) {
                                            let res = inventory.claimDailyQuest(id: q.id)
                                            statusText = res.message
                                        }
                                    }
                                }
                                .padding(7.5 * s)
                                .background(
                                    RoundedRectangle(cornerRadius: 7.0 * s)
                                        .fill(SpyCaptainPalette.cardDarkBg)
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 7.0 * s)
                                                .stroke(q.isCompleted && !q.claimed ? SpyCaptainPalette.goldYellow : Color.white.opacity(0.18), lineWidth: 1.2 * s)
                                        )
                                )
                            }
                        }
                        .padding(10.0 * s)
                    }
                    .background(SpyCaptainPalette.panelBg)
                }
                .frame(width: w, height: h)
                .clipShape(RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous)
                        .stroke(SpyCaptainPalette.subBarCyan, lineWidth: 1.8 * s)
                )
            }
        }
        .ignoresSafeArea(.all)
    }
}

// MARK: - 4. NPC Đại Úy: VÒNG QUAY MAY MẮN ($lJP)

struct CaptainLuckyWheelView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var useGem: Bool = false
    @State private var isSpinning: Bool = false
    @State private var pointerIndex: Int = 0
    @State private var statusText: String = "Chọn Xu hoặc Ngọc rồi bấm Quay 1 lần / Quay 10 lần."
    @State private var recentResults: [WheelRewardSlot] = []

    private var slots: [WheelRewardSlot] { PlayerInventoryStore.luckyWheelSlots }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let w = min(proxy.size.width * 0.88, 600.0 * s)
            let h = min(proxy.size.height * 0.90, 344.0 * s)

            ZStack {
                Color.black.opacity(0.58)
                    .ignoresSafeArea(.all)
                    .onTapGesture {
                        if !isSpinning { onClose() }
                    }

                VStack(spacing: 0.0) {
                    HStack {
                        Text("VÒNG QUAY MAY MẮN")
                            .font(.system(size: 13.0 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(SpyCaptainPalette.goldYellow)
                        Spacer()
                        Text("Xu: \(PlayerInventoryStore.formatCurrency(inventory.xu))   Ngọc: \(PlayerInventoryStore.formatCurrency(inventory.ngoc))")
                            .font(.system(size: 10.0 * s, weight: .bold))
                            .foregroundColor(Color.white)
                        ClassicActionPillButton(title: "Đóng", bgColor: Color(red: 0.86, green: 0.28, blue: 0.24), textColor: Color.white, scale: s, disabled: isSpinning) {
                            onClose()
                        }
                        .padding(.leading, 8.0 * s)
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 7.0 * s)
                    .background(SpyCaptainPalette.headerNavy)

                    HStack {
                        Text(isSpinning ? "Đang quay..." : statusText)
                            .font(.system(size: 9.8 * s, weight: .bold))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Spacer()
                        HStack(spacing: 4.0 * s) {
                            ClassicActionPillButton(
                                title: "Quay bằng Xu",
                                bgColor: !useGem ? SpyCaptainPalette.goldYellow : Color.white.opacity(0.22),
                                textColor: !useGem ? SpyCaptainPalette.darkText : Color.white,
                                scale: s * 0.86,
                                disabled: isSpinning
                            ) { useGem = false }
                            ClassicActionPillButton(
                                title: "Quay bằng Ngọc",
                                bgColor: useGem ? Color(red: 0.26, green: 0.88, blue: 1.0) : Color.white.opacity(0.22),
                                textColor: useGem ? SpyCaptainPalette.darkText : Color.white,
                                scale: s * 0.86,
                                disabled: isSpinning
                            ) { useGem = true }
                        }
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 4.5 * s)
                    .background(SpyCaptainPalette.subBarCyan)

                    HStack(spacing: 10.0 * s) {
                        // Left: 12-slot ring grid
                        VStack(spacing: 6.0 * s) {
                            let cols = Array(repeating: GridItem(.flexible(), spacing: 5.0 * s), count: 4)
                            LazyVGrid(columns: cols, spacing: 5.0 * s) {
                                ForEach(slots) { slot in
                                    let isLit = (pointerIndex == slot.id)
                                    let slotFill: Color = isLit ? Color.orange.opacity(0.60) : (slot.isJackpot ? Color(red: 0.44, green: 0.30, blue: 0.04) : SpyCaptainPalette.cardDarkBg)
                                    let slotStroke: Color = isLit ? Color.white : (slot.isJackpot ? SpyCaptainPalette.goldYellow : Color.white.opacity(0.22))
                                    let slotStrokeW: CGFloat = (isLit ? 2.2 : 1.1) * s
                                    VStack(spacing: 2.0 * s) {
                                        RewardSpriteThumbnail(kind: slot.kind, itemId: slot.itemId, inventory: inventory, size: 32.0 * s, scale: s * 0.85)
                                        Text(slot.label)
                                            .font(.system(size: 7.8 * s, weight: .bold))
                                            .foregroundColor(slot.isJackpot ? SpyCaptainPalette.goldYellow : Color.white)
                                            .lineLimit(1)
                                    }
                                    .padding(4.0 * s)
                                    .frame(maxWidth: .infinity)
                                    .background(
                                        RoundedRectangle(cornerRadius: 6.0 * s)
                                            .fill(slotFill)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6.0 * s)
                                            .stroke(slotStroke, lineWidth: slotStrokeW)
                                    )
                                }
                            }

                            HStack(spacing: 8.0 * s) {
                                let c1 = PlayerInventoryStore.luckyWheelCost(times: 1, useGem: useGem)
                                let c10 = PlayerInventoryStore.luckyWheelCost(times: 10, useGem: useGem)
                                let unit = useGem ? "ngọc" : "xu"
                                ClassicActionPillButton(title: "Quay 1 lần: \(PlayerInventoryStore.formatCurrency(c1)) \(unit)", scale: s, disabled: isSpinning) {
                                    startWheelSpin(times: 1)
                                }
                                ClassicActionPillButton(title: "Quay 10 lần: \(PlayerInventoryStore.formatCurrency(c10)) \(unit)", bgColor: Color(red: 1.0, green: 0.52, blue: 0.12), textColor: Color.white, scale: s, disabled: isSpinning) {
                                    startWheelSpin(times: 10)
                                }
                            }
                        }
                        .frame(maxWidth: .infinity)

                        // Right: recent spin results
                        VStack(alignment: .leading, spacing: 5.0 * s) {
                            Text("Kết quả quay:")
                                .font(.system(size: 10.0 * s, weight: .heavy))
                                .foregroundColor(SpyCaptainPalette.goldYellow)

                            if recentResults.isEmpty {
                                Spacer()
                                Text("Chưa có lượt quay nào.\nMỗi lượt quay nhận thêm +40 EXP quân hàm!")
                                    .font(.system(size: 9.2 * s, weight: .semibold))
                                    .foregroundColor(Color.white.opacity(0.75))
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: .infinity)
                                Spacer()
                            } else {
                                ScrollView(.vertical, showsIndicators: false) {
                                    VStack(spacing: 4.0 * s) {
                                        ForEach(recentResults.indices, id: \.self) { idx in
                                            let r = recentResults[idx]
                                            HStack(spacing: 5.0 * s) {
                                                Text("#\(idx + 1)")
                                                    .font(.system(size: 8.5 * s, weight: .bold))
                                                    .foregroundColor(Color.white.opacity(0.6))
                                                RewardSpriteThumbnail(kind: r.kind, itemId: r.itemId, inventory: inventory, size: 22.0 * s, scale: s * 0.72)
                                                Text(r.label)
                                                    .font(.system(size: 9.2 * s, weight: .bold))
                                                    .foregroundColor(r.isJackpot ? SpyCaptainPalette.goldYellow : Color.white)
                                                    .lineLimit(1)
                                                Spacer()
                                            }
                                            .padding(.horizontal, 5.0 * s)
                                            .padding(.vertical, 2.5 * s)
                                            .background(RoundedRectangle(cornerRadius: 4.5 * s).fill(Color.black.opacity(0.28)))
                                        }
                                    }
                                }
                            }
                        }
                        .padding(7.0 * s)
                        .frame(width: w * 0.32)
                        .background(RoundedRectangle(cornerRadius: 8.0 * s).fill(SpyCaptainPalette.cardDarkBg))
                    }
                    .padding(10.0 * s)
                    .background(SpyCaptainPalette.panelBg)
                }
                .frame(width: w, height: h)
                .clipShape(RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous)
                        .stroke(SpyCaptainPalette.subBarCyan, lineWidth: 1.8 * s)
                )
            }
        }
        .ignoresSafeArea(.all)
    }

    private func startWheelSpin(times: Int) {
        let cost = PlayerInventoryStore.luckyWheelCost(times: times, useGem: useGem)
        if useGem && inventory.ngoc < cost { statusText = "Bạn không đủ \(cost) ngọc."; return }
        if !useGem && inventory.xu < cost { statusText = "Bạn không đủ \(PlayerInventoryStore.formatCurrency(cost)) xu."; return }

        isSpinning = true
        statusText = "Đang quay..."
        let totalSteps = 12
        for step in 0..<totalSteps {
            DispatchQueue.main.asyncAfter(deadline: .now() + Double(step) * 0.055) {
                pointerIndex = (pointerIndex + 1) % max(1, slots.count)
            }
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Double(totalSteps) * 0.055 + 0.04) {
            let res = inventory.spinLuckyWheel(times: times, useGem: useGem)
            isSpinning = false
            statusText = res.message
            if res.ok {
                recentResults = res.results
                if let last = res.results.last {
                    pointerIndex = last.id
                }
            }
        }
    }
}

// MARK: - 5. NPC Đại Úy: THẺ PASS TUẦN / THÁNG ($aGS)

struct CaptainPassView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var showSeasonTab: Bool = false
    @State private var statusText: String = "Làm nhiệm vụ nhận EXP Pass, lên cấp nhận quà từng mốc."

    private var pass: CaptainPassState { inventory.passState }

    private var filteredQuests: [CaptainPassQuest] {
        pass.quests.filter { $0.isSeason == showSeasonTab }
    }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let w = min(proxy.size.width * 0.88, 600.0 * s)
            let h = min(proxy.size.height * 0.90, 344.0 * s)

            ZStack {
                Color.black.opacity(0.58)
                    .ignoresSafeArea(.all)
                    .onTapGesture { onClose() }

                VStack(spacing: 0.0) {
                    HStack {
                        Text(pass.isActive ? "\(pass.activePlanName) - PASS" : "THẺ PASS CHIẾN BINH")
                            .font(.system(size: 12.5 * s, weight: .heavy, design: .rounded))
                            .foregroundColor(SpyCaptainPalette.goldYellow)
                        Spacer()
                        Text("Cấp \(pass.currentLevel) / 10  (\(pass.expInCurrentLevel)/100 exp)")
                            .font(.system(size: 10.0 * s, weight: .bold))
                            .foregroundColor(Color.white)
                        ClassicActionPillButton(title: "Đóng", bgColor: Color(red: 0.86, green: 0.28, blue: 0.24), textColor: Color.white, scale: s) {
                            onClose()
                        }
                        .padding(.leading, 8.0 * s)
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 7.0 * s)
                    .background(SpyCaptainPalette.headerNavy)

                    HStack {
                        Text(statusText)
                            .font(.system(size: 9.6 * s, weight: .bold))
                            .foregroundColor(Color.white)
                            .lineLimit(1)
                        Spacer()
                        if !pass.isActive {
                            ClassicActionPillButton(title: "Thẻ tuần (350 ngọc)", scale: s * 0.88) {
                                statusText = inventory.activatePass(isMonthly: false).message
                            }
                            ClassicActionPillButton(title: "Thẻ tháng (950 ngọc)", bgColor: Color(red: 1.0, green: 0.50, blue: 0.14), textColor: Color.white, scale: s * 0.88) {
                                statusText = inventory.activatePass(isMonthly: true).message
                            }
                        }
                    }
                    .padding(.horizontal, 12.0 * s)
                    .padding(.vertical, 4.5 * s)
                    .background(SpyCaptainPalette.subBarCyan)

                    VStack(spacing: 8.0 * s) {
                        // Top strip: 10 tier rewards
                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 6.0 * s) {
                                ForEach(PlayerInventoryStore.passTierRewards) { tier in
                                    let unlocked = pass.isActive && pass.currentLevel >= tier.id
                                    let claimed = pass.claimedTiers.contains(tier.id)
                                    VStack(spacing: 3.0 * s) {
                                        Text("Cấp \(tier.id)")
                                            .font(.system(size: 8.8 * s, weight: .heavy))
                                            .foregroundColor(unlocked ? SpyCaptainPalette.goldYellow : Color.white.opacity(0.6))
                                        RewardSpriteThumbnail(kind: tier.kind, itemId: tier.itemId, inventory: inventory, size: 32.0 * s, scale: s * 0.85)
                                            .opacity(claimed ? 0.40 : 1.0)
                                        Text(tier.title)
                                            .font(.system(size: 7.8 * s, weight: .bold))
                                            .foregroundColor(Color.white)
                                            .lineLimit(1)
                                        if claimed {
                                            Text("Đã nhận")
                                                .font(.system(size: 7.8 * s, weight: .bold))
                                                .foregroundColor(Color.green)
                                        } else if unlocked {
                                            ClassicActionPillButton(title: "Nhận", scale: s * 0.78) {
                                                statusText = inventory.claimPassTier(level: tier.id).message
                                            }
                                        } else {
                                            Text("Khóa")
                                                .font(.system(size: 7.8 * s, weight: .bold))
                                                .foregroundColor(Color.white.opacity(0.5))
                                        }
                                    }
                                    .padding(6.0 * s)
                                    .frame(width: 82.0 * s)
                                    .background(
                                        RoundedRectangle(cornerRadius: 7.0 * s)
                                            .fill(SpyCaptainPalette.cardDarkBg)
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 7.0 * s)
                                                    .stroke(unlocked && !claimed ? SpyCaptainPalette.goldYellow : Color.white.opacity(0.18), lineWidth: 1.2 * s)
                                            )
                                    )
                                }
                            }
                        }

                        // Quest tabs: Nhiệm vụ ngày / Nhiệm vụ cả kỳ
                        HStack(spacing: 6.0 * s) {
                            ClassicActionPillButton(
                                title: "Nhiệm vụ ngày",
                                bgColor: !showSeasonTab ? SpyCaptainPalette.goldYellow : Color.white.opacity(0.20),
                                textColor: !showSeasonTab ? SpyCaptainPalette.darkText : Color.white,
                                scale: s * 0.88
                            ) { showSeasonTab = false }

                            ClassicActionPillButton(
                                title: "Nhiệm vụ cả kỳ",
                                bgColor: showSeasonTab ? SpyCaptainPalette.goldYellow : Color.white.opacity(0.20),
                                textColor: showSeasonTab ? SpyCaptainPalette.darkText : Color.white,
                                scale: s * 0.88
                            ) { showSeasonTab = true }

                            Spacer()
                            Text("Ngọc hiện có: \(PlayerInventoryStore.formatCurrency(inventory.ngoc))")
                                .font(.system(size: 9.4 * s, weight: .bold))
                                .foregroundColor(SpyCaptainPalette.goldYellow)
                        }

                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(spacing: 5.0 * s) {
                                ForEach(filteredQuests) { q in
                                    HStack {
                                        VStack(alignment: .leading, spacing: 2.0) {
                                            Text(q.title)
                                                .font(.system(size: 10.0 * s, weight: .bold))
                                                .foregroundColor(Color.white)
                                            Text("Tiến độ: \(q.progress)/\(q.target)  ·  +\(q.passExpReward) EXP Pass")
                                                .font(.system(size: 8.8 * s, weight: .semibold))
                                                .foregroundColor(Color(red: 0.62, green: 0.94, blue: 1.0))
                                        }
                                        Spacer()
                                        if q.claimed {
                                            Text("Đã nhận")
                                                .font(.system(size: 9.0 * s, weight: .bold))
                                                .foregroundColor(Color.green)
                                        } else {
                                            ClassicActionPillButton(title: "Nhận", scale: s * 0.88, disabled: !pass.isActive || !q.isCompleted) {
                                                statusText = inventory.claimPassQuest(id: q.id).message
                                            }
                                        }
                                    }
                                    .padding(.horizontal, 9.0 * s)
                                    .padding(.vertical, 6.0 * s)
                                    .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(SpyCaptainPalette.cardDarkBg))
                                }
                            }
                        }
                    }
                    .padding(10.0 * s)
                    .background(SpyCaptainPalette.panelBg)
                }
                .frame(width: w, height: h)
                .clipShape(RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous))
                .overlay(
                    RoundedRectangle(cornerRadius: 10.0 * s, style: .continuous)
                        .stroke(SpyCaptainPalette.subBarCyan, lineWidth: 1.8 * s)
                )
            }
        }
        .ignoresSafeArea(.all)
    }
}
