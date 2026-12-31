import Foundation
import SwiftUI
import UIKit

enum DoctorWorkshopTab: String, CaseIterable, Equatable, Identifiable {
    case ducLo = "duclo"
    case dinhNgoc = "dinhngoc"
    case nhapNgoc = "nhapngoc"
    case thaoNgoc = "thaongoc"
    case ghepGang = "ghepgang"

    var id: String { rawValue }

    var tabLabel: String {
        switch self {
        case .ducLo: return "Đục lỗ"
        case .dinhNgoc: return "Đính\nngọc"
        case .nhapNgoc: return "Nhập\nngọc"
        case .thaoNgoc: return "Tháo\nngọc"
        case .ghepGang: return "Găng\nvô cực"
        }
    }

    var headerTitle: String {
        switch self {
        case .ducLo: return "ĐỤC LỖ VẬT PHẨM"
        case .dinhNgoc: return "ĐÍNH NGỌC"
        case .nhapNgoc: return "NHẬP NGỌC"
        case .thaoNgoc: return "THÁO NGỌC"
        case .ghepGang: return "GHÉP GĂNG VÔ CỰC"
        }
    }
}

enum QuartermasterShopMode: Equatable {
    case quanDung    // Vật Phẩm + Ngọc
    case quanTrang   // Súng + Tóc + Áo + Quần + Nón + Balo
    case tienSiShop  // Cửa hàng NPC Tiến sĩ (Búa, Đá may mắn, Bảo hiểm, Đá thiên hà)
    case nangCap     // Cộng điểm Tiềm năng (6 chỉ số gốc)
    case phaHuy      // Phá hủy vật phẩm trong Hành trang
}

// MARK: - Scroll Overscroll Preference Keys (iOS 16 compatible)

private struct ShopScrollBottomKey: PreferenceKey {
    static var defaultValue: CGFloat = 9999.0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

private struct ShopScrollTopKey: PreferenceKey {
    static var defaultValue: CGFloat = 0.0
    static func reduce(value: inout CGFloat, nextValue: () -> CGFloat) {
        value = nextValue()
    }
}

// MARK: - 1. Khung Hội Thoại NPC & 6 Ô Menu Vàng Gốc (menu0.png / menu1.png)

struct NPCDialogOverlay: View {
    let npc: ClassicLobbyNPCPlacement
    let scale: CGFloat
    let onOpenShop: (QuartermasterShopMode) -> Void
    let onOpenDoctor: (DoctorWorkshopTab) -> Void
    let onExpandBag: () -> String
    let onDismiss: () -> Void

    @State private var dialogMessage: String = ""

    private var activeSpeech: String {
        if !dialogMessage.isEmpty { return dialogMessage }
        if npc.id == 0 {
            return "Đồng chí cần gì không?"
        }
        if npc.id == 4 {
            return "Trang bị cần đục lỗ hay khảm ngọc gì không?"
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
                            onOpenShop(.nangCap)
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
                } else if npc.id == 4 {
                    HStack(spacing: 5.0 * s) {
                        NPCMenuTileButton(title: "Cửa hàng", scale: s) {
                            onOpenShop(.tienSiShop)
                        }
                        NPCMenuTileButton(title: "Đục lỗ", scale: s) {
                            onOpenDoctor(.ducLo)
                        }
                        NPCMenuTileButton(title: "Đính ngọc", scale: s) {
                            onOpenDoctor(.dinhNgoc)
                        }
                        NPCMenuTileButton(title: "Nhập ngọc", scale: s) {
                            onOpenDoctor(.nhapNgoc)
                        }
                        NPCMenuTileButton(title: "Tháo ngọc", scale: s) {
                            onOpenDoctor(.thaoNgoc)
                        }
                        NPCMenuTileButton(title: "Ghép Găng\nvô cực", scale: s) {
                            onOpenDoctor(.ghepGang)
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
    var gauntletMask: Int = 0

    private var isGemShimmer: Bool { (7600...7649).contains(iconId) || (7880...7884).contains(iconId) }
    private var isGalaxyAnim: Bool { Army3AssetStore.shared.isAnimatedGalaxyStone(iconId) }
    private var isGauntletIcon: Bool { iconId == 9940 }

    /// 6 vị trí lỗ đá & màu sắc chuẩn bit 0..5 (627..632) trên nền găng 96×96
    private static let gauntletStoneNodes: [(bit: Int, nx: CGFloat, ny: CGFloat, radius: CGFloat, color: Color)] = [
        (0, 0.61, 0.25, 0.082, Color(red: 0.22, green: 0.72, blue: 1.00)), // 627: Không Gian (Xanh dương)
        (1, 0.59, 0.43, 0.112, Color(red: 1.00, green: 0.86, blue: 0.22)), // 628: Tâm Trí (Vàng - viên lớn giữa mu bàn tay)
        (2, 0.69, 0.29, 0.082, Color(red: 1.00, green: 0.24, blue: 0.30)), // 629: Thực Tại (Đỏ)
        (3, 0.76, 0.35, 0.082, Color(red: 1.00, green: 0.55, blue: 0.14)), // 630: Linh Hồn (Cam)
        (4, 0.81, 0.42, 0.080, Color(red: 0.78, green: 0.32, blue: 1.00)), // 631: Quyền Năng (Tím)
        (5, 0.47, 0.39, 0.084, Color(red: 0.24, green: 0.92, blue: 0.48))  // 632: Thời Gian (Xanh lá - ngón cái)
    ]

    private func fittedSize(for img: UIImage) -> CGSize {
        let pxW = max(1.0, img.size.width)
        let pxH = max(1.0, img.size.height)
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
        } else if let img = Army3AssetStore.shared.spriteImage(forIconId: iconId),
                  let glowImg = Army3AssetStore.shared.itemGlowImage(forIconId: iconId) {
            let sz = fittedSize(for: img)
            TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
                let t = timeline.date.timeIntervalSinceReferenceDate
                let ph = t.truncatingRemainder(dividingBy: 2.15)
                let pulse: Double = (ph >= 0.88 && ph < 0.94) ? 0.58 : ((ph >= 0.98 && ph < 1.05) ? 0.74 : ((ph >= 1.56 && ph < 1.61) ? 0.42 : 0.08))
                ZStack {
                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: sz.width, height: sz.height)
                    Image(uiImage: glowImg)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: sz.width, height: sz.height)
                        .blendMode(.plusLighter)
                        .opacity(pulse)
                }
            }
        } else if isGauntletIcon, let img = Army3AssetStore.shared.spriteImage(forIconId: iconId) {
            let sz = fittedSize(for: img)
            let mask = gauntletMask
            if mask > 0 {
                TimelineView(.animation(minimumInterval: 1.0 / 24.0)) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    ZStack {
                        Image(uiImage: img)
                            .resizable()
                            .interpolation(.high)
                            .frame(width: sz.width, height: sz.height)

                        Canvas { ctx, cSize in
                            let side = min(cSize.width, cSize.height)
                            for node in Self.gauntletStoneNodes where (mask & (1 << node.bit)) != 0 {
                                let pulse = 0.76 + 0.24 * (0.5 + 0.5 * Foundation.sin(t * 5.2 + Double(node.bit) * 1.05))
                                let cx = node.nx * cSize.width
                                let cy = node.ny * cSize.height
                                let r = max(1.6, node.radius * side)
                                let haloR = r * 2.15
                                let haloRect = CGRect(x: cx - haloR, y: cy - haloR, width: haloR * 2.0, height: haloR * 2.0)
                                ctx.fill(
                                    Path(ellipseIn: haloRect),
                                    with: .radialGradient(
                                        Gradient(colors: [node.color.opacity(0.95 * pulse), node.color.opacity(0.0)]),
                                        center: CGPoint(x: cx, y: cy),
                                        startRadius: r * 0.2,
                                        endRadius: haloR
                                    )
                                )
                                let gemRect = CGRect(x: cx - r, y: cy - r, width: r * 2.0, height: r * 2.0)
                                ctx.fill(Path(ellipseIn: gemRect), with: .color(node.color))
                                let coreR = r * 0.45
                                ctx.fill(
                                    Path(ellipseIn: CGRect(x: cx - coreR, y: cy - coreR, width: coreR * 2.0, height: coreR * 2.0)),
                                    with: .color(Color.white.opacity(0.92 * pulse))
                                )
                            }
                        }
                        .frame(width: sz.width, height: sz.height)
                        .blendMode(.plusLighter)
                    }
                    .frame(width: sz.width, height: sz.height)
                }
            } else {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: sz.width, height: sz.height)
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

// MARK: - 2b. Thanh Ngăn Balo Chiến Đấu (Đúng số ngăn theo Balo đang mặc: 2..6 ô)

struct CombatBaloLoadoutStrip: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let scale: CGFloat
    let onFeedback: (String) -> Void

    var body: some View {
        let s = scale
        let maxSlots = inventory.maxCombatBaloSlots
        let filledCount = inventory.combatBaloSlots.count

        VStack(alignment: .leading, spacing: 3.5 * s) {
            HStack(spacing: 4.0 * s) {
                Text("Balo chiến đấu (\(filledCount)/\(maxSlots) ngăn)")
                    .font(.system(size: 8.1 * s, weight: .bold))
                    .foregroundColor(Color(red: 0.62, green: 0.94, blue: 1.0))
                Spacer(minLength: 2.0 * s)
                if filledCount > 0 {
                    Text("Chạm ô để rút")
                        .font(.system(size: 7.2 * s, weight: .medium))
                        .foregroundColor(Color.white.opacity(0.68))
                }
            }

            HStack(spacing: 4.0 * s) {
                ForEach(0..<maxSlots, id: \.self) { idx in
                    let slot: CombatBaloSlot? = idx < inventory.combatBaloSlots.count ? inventory.combatBaloSlots[idx] : nil
                    let item = slot.flatMap { inventory.itemDef(forId: $0.itemId) }
                    Button(action: {
                        if let sl = slot {
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            onFeedback(inventory.unpackFromCombatBalo(slotId: sl.id))
                        }
                    }) {
                        ZStack(alignment: .bottomTrailing) {
                            RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                                .fill(Color(red: 14.0 / 255.0, green: 42.0 / 255.0, blue: 68.0 / 255.0))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                                        .stroke(
                                            item != nil
                                                ? Color(red: 0.44, green: 0.92, blue: 1.0).opacity(0.85)
                                                : Color.white.opacity(0.22),
                                            lineWidth: 0.9
                                        )
                                )
                                .frame(width: 28.0 * s, height: 26.0 * s)

                            if let it = item {
                                AuthenticScaledItemIcon(iconId: it.iconId, isGun: false, scale: s * 0.94)
                                    .frame(width: 26.0 * s, height: 24.0 * s)
                            } else {
                                Text("\(idx + 1)")
                                    .font(.system(size: 7.5 * s, weight: .semibold))
                                    .foregroundColor(Color.white.opacity(0.28))
                                    .frame(width: 28.0 * s, height: 26.0 * s)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                Spacer(minLength: 0.0)
            }
        }
        .padding(.horizontal, 6.0 * s)
        .padding(.vertical, 5.0 * s)
        .background(Color(red: 10.0 / 255.0, green: 36.0 / 255.0, blue: 62.0 / 255.0))
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0).opacity(0.7)).frame(height: 0.9)
            }
        )
    }
}

// MARK: - 2c. Hộp Thoại Thông Báo Gốc Màu Kem + Nút OK (Cần đạt cấp X để mua/dùng...)

struct ArmyClassicAlertDialog: View {
    let message: String
    let scale: CGFloat
    let onDismiss: () -> Void

    var body: some View {
        let s = scale
        let boxW = min(max(340.0 * s, 260.0), 480.0 * s)
        let boxH = max(86.0 * s, 76.0)
        let btnW = 84.0 * s
        let btnH = 28.0 * s

        ZStack {
            Color.black.opacity(0.28)
                .ignoresSafeArea(.all)
                .contentShape(Rectangle())
                .onTapGesture {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    onDismiss()
                }

            ZStack(alignment: .bottom) {
                VStack(spacing: 0.0) {
                    Spacer(minLength: 8.0 * s)
                    Text(message)
                        .font(.system(size: 11.2 * s, weight: .bold))
                        .foregroundColor(Color(red: 42.0 / 255.0, green: 22.0 / 255.0, blue: 8.0 / 255.0))
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 18.0 * s)
                    Spacer(minLength: 18.0 * s)
                }
                .frame(width: boxW, height: boxH)
                .background(
                    RoundedRectangle(cornerRadius: 8.5 * s, style: .continuous)
                        .fill(Color(red: 247.0 / 255.0, green: 218.0 / 255.0, blue: 179.0 / 255.0))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8.5 * s, style: .continuous)
                                .stroke(Color(red: 94.0 / 255.0, green: 58.0 / 255.0, blue: 28.0 / 255.0), lineWidth: 1.4)
                        )
                )
                .shadow(color: Color.black.opacity(0.42), radius: 8.0 * s, x: 0.0, y: 3.0 * s)

                ClassicDrawerGoldButton(title: "OK", width: btnW, height: btnH, scale: s) {
                    onDismiss()
                }
                .overlay(
                    RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                        .stroke(Color(red: 76.0 / 255.0, green: 42.0 / 255.0, blue: 14.0 / 255.0), lineWidth: 1.2)
                        .allowsHitTesting(false)
                )
                .offset(y: btnH * 0.48)
            }
            .padding(.bottom, btnH * 0.5)
        }
        .ignoresSafeArea(.all)
    }
}

// MARK: - 3. Nút Vàng Gốc tabshop0/tabshop1 Dùng Trong Khung Xổ Dọc (Mua / Mua vàng / Mua ngọc / Mua nhiều / Tháo ra)

struct ClassicDrawerGoldButton: View {
    let title: String
    let width: CGFloat
    let height: CGFloat
    let scale: CGFloat
    let isDanger: Bool
    let onTap: () -> Void

    @State private var isPressed: Bool = false

    init(title: String, width: CGFloat, height: CGFloat, scale: CGFloat, isDanger: Bool = false, onTap: @escaping () -> Void) {
        self.title = title
        self.width = width
        self.height = height
        self.scale = scale
        self.isDanger = isDanger
        self.onTap = onTap
    }

    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .medium)
            impact.impactOccurred()
            onTap()
        }) {
            ZStack {
                if isDanger {
                    RoundedRectangle(cornerRadius: 5.0 * scale, style: .continuous)
                        .fill(Color(red: 0.80, green: 0.22, blue: 0.16))
                        .overlay(
                            RoundedRectangle(cornerRadius: 5.0 * scale, style: .continuous)
                                .stroke(Color(red: 0.42, green: 0.08, blue: 0.06), lineWidth: 1.0)
                        )
                } else if let img = Army3AssetStore.shared.uiImage(named: isPressed ? "tabshop1.png" : "tabshop0.png") {
                    Image(uiImage: img)
                        .resizable()
                        .interpolation(.high)
                        .frame(width: width, height: height)
                } else {
                    RoundedRectangle(cornerRadius: 5.0 * scale, style: .continuous)
                        .fill(Color(red: 0.96, green: 0.72, blue: 0.18))
                }

                Text(title)
                    .font(.system(size: 8.4 * scale, weight: .bold))
                    .foregroundColor(isDanger ? Color.white : Color(red: 0.22, green: 0.08, blue: 0.01))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.72)
                    .padding(.horizontal, 3.0 * scale)
            }
            .frame(width: width, height: height)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - 4. Giao Diện Đôi Cửa Hàng + Hành Trang Chuẩn Bản Gốc (Pull-Up Load Trang · Drawer Xám Xanh · Tháo Tóc & Balo)

struct QuartermasterDualShopView: View {
    let mode: QuartermasterShopMode
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var selectedTabKey: String
    @State private var currentPage: Int = 1
    @State private var isPageTurnLocked: Bool = false
    @State private var pageEnteredAt: Double = Date().timeIntervalSinceReferenceDate
    @State private var lastTopMinY: CGFloat = 0.0
    @State private var pullNextArmed: Bool = false
    @State private var pullPrevArmed: Bool = false
    @State private var expandedShopItemId: Int? = nil
    @State private var bulkQtyPickerOpen: Bool = false
    @State private var selectedBulkQty: Int = 5

    @State private var expandedEquippedSlot: Int? = nil
    @State private var expandedBagSlotIndex: Int? = nil
    @State private var statusBanner: String? = nil
    @State private var classicAlertMessage: String? = nil

    private let itemsPerPage = 20

    private let headerNavy = Color(red: 5.0 / 255.0, green: 51.0 / 255.0, blue: 86.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let rowBg = Color(red: 196.0 / 255.0, green: 235.0 / 255.0, blue: 250.0 / 255.0)
    private let rowSelectedBg = Color(red: 43.0 / 255.0, green: 123.0 / 255.0, blue: 181.0 / 255.0)
    private let detailDrawerBg = Color(red: 76.0 / 255.0, green: 117.0 / 255.0, blue: 150.0 / 255.0)
    private let rowDivider = Color(red: 142.0 / 255.0, green: 204.0 / 255.0, blue: 229.0 / 255.0)
    private let nameTextBlue = Color(red: 14.0 / 255.0, green: 62.0 / 255.0, blue: 102.0 / 255.0)
    private let equipGreen = Color(red: 58.0 / 255.0, green: 218.0 / 255.0, blue: 72.0 / 255.0)
    private let priceYellow = Color(red: 1.0, green: 0.92, blue: 0.22)

    init(mode: QuartermasterShopMode, inventory: PlayerInventoryStore, onClose: @escaping () -> Void) {
        self.mode = mode
        self.inventory = inventory
        self.onClose = onClose
        let initKey: String
        switch mode {
        case .quanTrang: initKey = "sung"
        case .tienSiShop: initKey = "tiensi"
        case .phaHuy: initKey = "phahuy"
        default: initKey = "vatpham"
        }
        _selectedTabKey = State(initialValue: initKey)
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
                ("skin", "Skin"),
                ("toc", "Tóc"),
                ("ao", "Áo"),
                ("quan", "Quần"),
                ("non", "Nón"),
                ("balo", "Balo")
            ]
        case .tienSiShop:
            return [
                ("tiensi", "Tiến sĩ")
            ]
        case .nangCap:
            return []
        case .phaHuy:
            return [
                ("phahuy", "Phá\nhủy")
            ]
        }
    }

    private var allItemsInCurrentTab: [ShopItemDef] {
        guard mode != .phaHuy && mode != .nangCap else { return [] }
        let all = Army3AssetStore.shared.data?.shopCatalog ?? []
        if mode == .tienSiShop {
            // Cửa hàng NPC Tiến sĩ: Búa, Đá may mắn, Bảo hiểm, 5 Đá sao, Đá thiên hà V-VI, 6 Đá vô cực
            return all.filter {
                $0.isHammer || $0.isLuckStone || $0.isInsurance || $0.isStarStone || $0.isGalaxyStone || $0.isInfinityStone
            }
        }
        if selectedTabKey == "skin" {
            return all.filter {
                $0.isFullBodySkin && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id)
            }
        }
        if selectedTabKey == "sung" {
            return all.filter {
                $0.category == "sung" && !$0.isFullBodySkin && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id)
            }
        }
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

    // MARK: - Left Shop Panel (Kéo lên tự load trang + Khung xổ dọc chuẩn gốc)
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
                            pullNextArmed = false
                            pullPrevArmed = false
                            lastTopMinY = 0.0
                            pageEnteredAt = Date().timeIntervalSinceReferenceDate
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

            // 3. Danh sách vật phẩm + Pull-up/Pull-down tự động chuyển trang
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
                GeometryReader { scrollGeo in
                    let viewportH = scrollGeo.size.height
                    ScrollView(.vertical, showsIndicators: true) {
                        // Dùng VStack thường (tối đa 20 món/trang) để đo tọa độ chính xác 100%, không bị LazyVStack báo sai đáy gây nhảy nhiều trang
                        VStack(spacing: 0.0) {
                            Color.clear
                                .frame(height: 1.0)
                                .background(
                                    GeometryReader { g in
                                        Color.clear.preference(
                                            key: ShopScrollTopKey.self,
                                            value: g.frame(in: .named("shopScroll")).minY
                                        )
                                    }
                                )

                            if safePage > 1 {
                                Button(action: {
                                    switchShopPage(to: safePage - 1)
                                }) {
                                    HStack {
                                        Spacer()
                                        Text("◀ Quay lại Trang \(safePage - 1)/\(totalPages)")
                                            .font(.system(size: 8.3 * s, weight: .semibold))
                                            .foregroundColor(nameTextBlue.opacity(0.88))
                                        Spacer()
                                    }
                                    .frame(height: 24.0 * s)
                                    .background(rowBg)
                                    .overlay(
                                        VStack {
                                            Spacer()
                                            Rectangle().fill(rowDivider).frame(height: 0.6)
                                        }
                                    )
                                }
                                .buttonStyle(.plain)
                                .disabled(isPageTurnLocked)
                            }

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

                            // Dòng "Kéo lên để cập nhật thêm" — mỗi lần chạm hoặc kéo chỉ đổi ĐÚNG 1 trang
                            if safePage < totalPages {
                                Button(action: {
                                    switchShopPage(to: safePage + 1)
                                }) {
                                    HStack {
                                        Spacer()
                                        Text("Kéo lên để cập nhật thêm")
                                            .font(.system(size: 8.8 * s, weight: .medium))
                                            .foregroundColor(nameTextBlue)
                                        Spacer()
                                    }
                                    .frame(height: 28.0 * s)
                                    .background(rowBg)
                                    .overlay(
                                        VStack {
                                            Spacer()
                                            Rectangle().fill(rowDivider).frame(height: 0.6)
                                        }
                                    )
                                }
                                .buttonStyle(.plain)
                                .disabled(isPageTurnLocked)
                                .background(
                                    GeometryReader { g in
                                        Color.clear.preference(
                                            key: ShopScrollBottomKey.self,
                                            value: g.frame(in: .named("shopScroll")).maxY
                                        )
                                    }
                                )
                            }
                        }
                    }
                    // Reset mới hoàn toàn ScrollView mỗi khi đổi trang để triệt tiêu quán tính kéo cũ & đứng gọn tại đỉnh trang mới
                    .id("\(selectedTabKey)_\(safePage)")
                    .coordinateSpace(name: "shopScroll")
                    .onPreferenceChange(ShopScrollTopKey.self) { topMinY in
                        lastTopMinY = topMinY
                        let elapsed = Date().timeIntervalSinceReferenceDate - pageEnteredAt
                        guard !isPageTurnLocked, safePage > 1, elapsed > 0.65 else { return }
                        if abs(topMinY) <= 8.0 {
                            pullPrevArmed = true
                        } else if pullPrevArmed && topMinY > 56.0 {
                            pullPrevArmed = false
                            switchShopPage(to: safePage - 1)
                        }
                    }
                    .onPreferenceChange(ShopScrollBottomKey.self) { bottomMaxY in
                        let elapsed = Date().timeIntervalSinceReferenceDate - pageEnteredAt
                        guard !isPageTurnLocked, safePage < totalPages, viewportH > 60.0, elapsed > 0.65 else { return }
                        // Chỉ kích hoạt kéo lên khi trang thật sự dài hơn khung (đã cuộn xuống) và người dùng đã dừng ở vùng đáy rồi mới kéo quá 46pt
                        if lastTopMinY < -18.0 && bottomMaxY >= viewportH - 10.0 && bottomMaxY <= viewportH + 40.0 {
                            pullNextArmed = true
                        } else if pullNextArmed && lastTopMinY < -24.0 && bottomMaxY < viewportH - 46.0 {
                            pullNextArmed = false
                            switchShopPage(to: safePage + 1)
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

    private func switchShopPage(to targetPage: Int) {
        guard !isPageTurnLocked else { return }
        let clamped = max(1, min(targetPage, totalPages))
        guard clamped != currentPage else { return }
        isPageTurnLocked = true
        pullNextArmed = false
        pullPrevArmed = false
        lastTopMinY = 0.0
        pageEnteredAt = Date().timeIntervalSinceReferenceDate
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        expandedShopItemId = nil
        bulkQtyPickerOpen = false
        currentPage = clamped
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.65) {
            isPageTurnLocked = false
        }
    }

    @ViewBuilder
    private func shopRow(item: ShopItemDef, isSelected: Bool, scale s: CGFloat) -> some View {
        let isGun = (item.itype == 5 && !item.isFullBodySkin)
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

            // Chuẩn gốc video 00:20–00:24: trên dòng chính hiện giá Xu (giá Ngọc thứ 2 nằm trong khung xổ dọc!)
            priceTagView(amount: item.price, isGem: item.isGem, scale: s)
        }
        .padding(.horizontal, 5.5 * s)
        .frame(height: 26.5 * s)
        .background(isSelected ? rowSelectedBg : rowBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(isSelected ? Color.white.opacity(0.28) : rowDivider).frame(height: 0.65)
            }
        )
    }

    /// Khung xổ dọc chuẩn 100% video gốc (00:06, 00:14, 00:16, 00:22, 00:24):
    /// Nền xanh xám #4C7596 · Chỉ số + Cấp độ yêu cầu (trái) · Giá Ngọc thứ 2 (phải) · Đường kẻ trắng · Mô tả căn giữa · Nút vàng tabshop0 căn giữa
    private func triggerShopBuy(item: ShopItemDef, quantity: Int, useAltGem: Bool) {
        if !inventory.meetsLevelRequirement(for: item) {
            classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để mua \(item.name)."
            return
        }
        showToast(inventory.buy(item, quantity: quantity, useAltGem: useAltGem))
    }

    @ViewBuilder
    private func shopInlineDetailDrawer(item: ShopItemDef, scale s: CGFloat) -> some View {
        let hasDual = (item.altGemPrice != nil)
        let meetsLv = inventory.meetsLevelRequirement(for: item)
        let btnW: CGFloat = (hasDual ? 55.0 : 62.0) * s
        let btnH: CGFloat = 25.5 * s

        VStack(spacing: 4.5 * s) {
            // 1. Phần trên: chỉ số & cấp độ yêu cầu (trắng khi đủ cấp, đỏ khi thiếu cấp) + giá ngọc phụ
            HStack(alignment: .top, spacing: 6.0 * s) {
                VStack(alignment: .leading, spacing: 1.8 * s) {
                    ForEach(item.statSummaryLines, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 8.6 * s, weight: .medium))
                            .foregroundColor(Color.white)
                    }
                    Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                        .font(.system(size: 8.6 * s, weight: meetsLv ? .regular : .bold))
                        .foregroundColor(meetsLv ? Color.white : Color(red: 1.0, green: 0.22, blue: 0.20))
                        .shadow(color: meetsLv ? Color.clear : Color.black.opacity(0.45), radius: 0.6, x: 0.0, y: 0.6)
                }
                Spacer(minLength: 4.0 * s)
                if let gemAlt = item.altGemPrice {
                    priceTagView(amount: gemAlt, isGem: true, scale: s)
                }
            }

            // 2. Đường kẻ ngang mảnh màu trắng chuẩn gốc
            Rectangle()
                .fill(Color.white.opacity(0.45))
                .frame(height: 0.75)

            // 3. Mô tả căn giữa màu vàng sáng chuẩn gốc
            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 8.5 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.26))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4.0 * s)
            }

            // 4. Chọn nhanh số lượng khi bấm "Mua nhiều"
            if bulkQtyPickerOpen {
                let bQty = max(1, item.shopBundleQuantity)
                let totalRecv = selectedBulkQty * bQty
                let okTitle = bQty > 1 ? "Nhận \(totalRecv)" : "OK"
                let okWidth: CGFloat = (bQty > 1 ? 48.0 : 32.0) * s
                HStack(spacing: 4.0 * s) {
                    Text("SL:")
                        .font(.system(size: 8.0 * s, weight: .semibold))
                        .foregroundColor(Color.white)
                    ForEach([2, 5, 10, 20], id: \.self) { qty in
                        Button(action: { selectedBulkQty = qty }) {
                            Text("x\(qty)")
                                .font(.system(size: 8.0 * s, weight: .bold))
                                .foregroundColor(selectedBulkQty == qty ? Color(red: 0.22, green: 0.08, blue: 0.0) : Color.white)
                                .padding(.horizontal, 5.0 * s)
                                .padding(.vertical, 2.0 * s)
                                .background(
                                    RoundedRectangle(cornerRadius: 3.0 * s)
                                        .fill(selectedBulkQty == qty ? Color(red: 1.0, green: 0.80, blue: 0.22) : Color.black.opacity(0.25))
                                )
                        }
                        .buttonStyle(.plain)
                    }
                    ClassicDrawerGoldButton(title: okTitle, width: okWidth, height: 19.0 * s, scale: s) {
                        bulkQtyPickerOpen = false
                        triggerShopBuy(item: item, quantity: selectedBulkQty, useAltGem: false)
                    }
                }
                .padding(.top, 1.0 * s)
            }

            // 5. Hàng nút vàng tabshop0 căn giữa chuẩn gốc
            HStack(spacing: 6.0 * s) {
                Spacer(minLength: 0.0)
                if hasDual {
                    ClassicDrawerGoldButton(title: "Mua vàng", width: btnW, height: btnH, scale: s) {
                        triggerShopBuy(item: item, quantity: 1, useAltGem: false)
                    }
                    ClassicDrawerGoldButton(title: "Mua ngọc", width: btnW, height: btnH, scale: s) {
                        triggerShopBuy(item: item, quantity: 1, useAltGem: true)
                    }
                    ClassicDrawerGoldButton(title: "Mua\nnhiều", width: btnW, height: btnH, scale: s) {
                        if !inventory.meetsLevelRequirement(for: item) {
                            classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để mua \(item.name)."
                        } else {
                            bulkQtyPickerOpen.toggle()
                        }
                    }
                } else {
                    ClassicDrawerGoldButton(title: "Mua", width: btnW, height: btnH, scale: s) {
                        triggerShopBuy(item: item, quantity: 1, useAltGem: false)
                    }
                    ClassicDrawerGoldButton(title: "Mua\nnhiều", width: btnW, height: btnH, scale: s) {
                        if !inventory.meetsLevelRequirement(for: item) {
                            classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để mua \(item.name)."
                        } else {
                            bulkQtyPickerOpen.toggle()
                        }
                    }
                }
                Spacer(minLength: 0.0)
            }
            .padding(.top, 1.5 * s)
        }
        .padding(.horizontal, 7.0 * s)
        .padding(.vertical, 6.5 * s)
        .frame(maxWidth: .infinity)
        .background(detailDrawerBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(Color.white.opacity(0.32)).frame(height: 0.8)
            }
        )
    }

    // MARK: - Right Bag Panel (7 ô mặc + 20 ô hành trang cố định · Tháo được Tóc & Balo)
    @ViewBuilder
    private func rightBagPanel(width: CGFloat, scale s: CGFloat) -> some View {
        let slots = inventory.allEquippedSlots

        VStack(spacing: 0.0) {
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

            ScrollView(.vertical, showsIndicators: true) {
                LazyVStack(spacing: 0.0) {
                    // 7 ô trang bị trên người (0: Tóc, 1: Quần, 2: Áo, 3: Nón, 4: Balo, 5: Súng, 6: Huy chương)
                    ForEach(slots) { slot in
                        let isExp = (expandedEquippedSlot == slot.id)
                        if let item = slot.item {
                            bagRow(
                                item: item,
                                quantity: nil,
                                socketMeta: slot.socketMeta,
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

                    // Cố định đúng bagCapacity (mặc định 20) ô hành trang trống sẵn
                    ForEach(0..<inventory.bagCapacity, id: \.self) { slotIdx in
                        if let entry = inventory.bagEntry(at: slotIdx),
                           let item = inventory.itemDef(forId: entry.itemId) {
                            let isExp = (expandedBagSlotIndex == slotIdx)
                            bagRow(
                                item: item,
                                quantity: entry.quantity > 1 ? entry.quantity : nil,
                                socketMeta: entry.socketMeta,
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
        let canUnequip = (slot.id == 0 || slot.id == 4 || slot.id == 6) // Tháo được Tóc (0), Balo (4) và ô 7 (Găng vô cực)
        let meetsLv = inventory.meetsLevelRequirement(for: item)

        VStack(spacing: 4.5 * s) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 1.8 * s) {
                    ForEach(item.statSummaryLines, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 8.5 * s, weight: .medium))
                            .foregroundColor(Color.white)
                    }
                    Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                        .font(.system(size: 8.4 * s, weight: meetsLv ? .regular : .bold))
                        .foregroundColor(meetsLv ? Color.white : Color(red: 1.0, green: 0.22, blue: 0.20))
                        .shadow(color: meetsLv ? Color.clear : Color.black.opacity(0.45), radius: 0.6, x: 0.0, y: 0.6)
                    if slot.socketMeta.holes > 0 {
                        socketSummaryBadge(meta: slot.socketMeta, scale: s)
                    }
                }
                Spacer(minLength: 0.0)
            }

            Rectangle()
                .fill(Color.white.opacity(0.45))
                .frame(height: 0.75)

            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 8.4 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.26))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if canUnequip {
                HStack {
                    Spacer()
                    ClassicDrawerGoldButton(title: "Tháo ra", width: 64.0 * s, height: 24.5 * s, scale: s) {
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
                    Spacer()
                }
                .padding(.top, 1.0 * s)
            } else {
                Text("Đang trang bị · Chọn món khác bên dưới để đổi")
                    .font(.system(size: 7.9 * s, weight: .regular))
                    .foregroundColor(Color.white.opacity(0.82))
                    .multilineTextAlignment(.center)
            }
        }
        .padding(.horizontal, 7.0 * s)
        .padding(.vertical, 6.5 * s)
        .frame(maxWidth: .infinity)
        .background(detailDrawerBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(Color.white.opacity(0.32)).frame(height: 0.8)
            }
        )
    }

    @ViewBuilder
    private func bagInlineDetailDrawer(entry: BagItemEntry, item: ShopItemDef, scale s: CGFloat) -> some View {
        let meetsLv = inventory.meetsLevelRequirement(for: item)

        VStack(spacing: 4.5 * s) {
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 1.8 * s) {
                    ForEach(item.statSummaryLines, id: \.self) { line in
                        Text(line)
                            .font(.system(size: 8.5 * s, weight: .medium))
                            .foregroundColor(Color.white)
                    }
                    Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                        .font(.system(size: 8.4 * s, weight: meetsLv ? .regular : .bold))
                        .foregroundColor(meetsLv ? Color.white : Color(red: 1.0, green: 0.22, blue: 0.20))
                        .shadow(color: meetsLv ? Color.clear : Color.black.opacity(0.45), radius: 0.6, x: 0.0, y: 0.6)
                    if entry.holes > 0 {
                        socketSummaryBadge(meta: entry.socketMeta, scale: s)
                    }
                }
                Spacer(minLength: 0.0)
            }

            Rectangle()
                .fill(Color.white.opacity(0.45))
                .frame(height: 0.75)

            if !item.desc.isEmpty {
                Text(item.desc)
                    .font(.system(size: 8.4 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.90, blue: 0.26))
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            HStack(spacing: 6.0 * s) {
                Spacer(minLength: 0.0)
                if mode == .phaHuy {
                    ClassicDrawerGoldButton(title: "Phá hủy", width: 64.0 * s, height: 24.5 * s, scale: s, isDanger: true) {
                        let msg = inventory.destroy(entry: entry)
                        expandedBagSlotIndex = nil
                        showToast(msg)
                    }
                } else {
                    if item.isSocketableEquipment {
                        ClassicDrawerGoldButton(title: "Trang bị", width: 62.0 * s, height: 24.5 * s, scale: s) {
                            if !inventory.meetsLevelRequirement(for: item) {
                                classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để trang bị \(item.name)."
                                return
                            }
                            let msg = inventory.equip(entry: entry)
                            expandedBagSlotIndex = nil
                            showToast(msg)
                        }
                    } else if item.isLobbyConsumable {
                        ClassicDrawerGoldButton(title: "Sử dụng", width: 62.0 * s, height: 24.5 * s, scale: s) {
                            if !inventory.meetsLevelRequirement(for: item) {
                                classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để dùng \(item.name)."
                                return
                            }
                            let msg = inventory.useItem(entry: entry)
                            if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                                expandedBagSlotIndex = nil
                            }
                            showToast(msg)
                        }
                    } else if item.isPackableBattleItem {
                        ClassicDrawerGoldButton(title: "Cất balô", width: 62.0 * s, height: 24.5 * s, scale: s) {
                            if !inventory.meetsLevelRequirement(for: item) {
                                classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để dùng \(item.name)."
                                return
                            }
                            let msg = inventory.packIntoCombatBalo(entry: entry)
                            if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                                expandedBagSlotIndex = nil
                            }
                            showToast(msg)
                        }
                    }
                    ClassicDrawerGoldButton(title: "Bán", width: 54.0 * s, height: 24.5 * s, scale: s) {
                        let msg = inventory.sell(entry: entry)
                        if inventory.bagEntries.first(where: { $0.id == entry.id }) == nil {
                            expandedBagSlotIndex = nil
                        }
                        showToast(msg)
                    }
                }
                Spacer(minLength: 0.0)
            }
            .padding(.top, 1.0 * s)
        }
        .padding(.horizontal, 7.0 * s)
        .padding(.vertical, 6.5 * s)
        .frame(maxWidth: .infinity)
        .background(detailDrawerBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(Color.white.opacity(0.32)).frame(height: 0.8)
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
    private func socketSummaryBadge(meta: ItemSocketMeta, scale s: CGFloat) -> some View {
        let names = meta.gemIds.compactMap { inventory.itemDef(forId: $0)?.name }
        VStack(alignment: .leading, spacing: 1.5 * s) {
            Text("Lỗ khảm: \(meta.gemIds.count)/\(meta.holes)")
                .font(.system(size: 8.2 * s, weight: .semibold))
                .foregroundColor(Color(red: 0.56, green: 0.95, blue: 1.0))
            if !names.isEmpty {
                Text(names.joined(separator: " · "))
                    .font(.system(size: 7.8 * s, weight: .medium))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.45))
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    @ViewBuilder
    private func bagRow(
        item: ShopItemDef,
        quantity: Int?,
        socketMeta: ItemSocketMeta,
        isEquipped: Bool,
        isSelected: Bool,
        scale s: CGFloat
    ) -> some View {
        let isGun = (item.itype == 5 && !item.isFullBodySkin)
        let iconColW: CGFloat = (isGun ? 50.0 : 25.0) * s

        ZStack(alignment: .bottomTrailing) {
            HStack(spacing: 5.5 * s) {
                ZStack(alignment: .bottomTrailing) {
                    AuthenticScaledItemIcon(iconId: item.iconId, isGun: isGun, scale: s, gauntletMask: socketMeta.infinityStoneBitmask)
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

                Spacer(minLength: 4.0 * s)

                if socketMeta.holes > 0 {
                    SocketPipsRow(meta: socketMeta, scale: s)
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


// MARK: - 5. Giao Diện Nâng Cấp Tiềm Năng Chuẩn Gốc ($hsr::$IOG / $hsr::$adt / $hsr::$PBd — Video 00:02..00:08)

struct PotentialUpgradePanelView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    let onClose: () -> Void

    @State private var selectedStatIndex: Int? = nil
    @State private var inputDialogStatIndex: Int? = nil
    @State private var inputText: String = ""
    @State private var inputError: String? = nil
    @State private var statusBanner: String? = nil
    @FocusState private var isInputFocused: Bool

    private let headerNavy = Color(red: 5.0 / 255.0, green: 51.0 / 255.0, blue: 86.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let rowBg = Color(red: 196.0 / 255.0, green: 235.0 / 255.0, blue: 250.0 / 255.0)
    private let rowSelectedBg = Color(red: 0.0 / 255.0, green: 96.0 / 255.0, blue: 149.0 / 255.0)
    private let detailDrawerBg = Color(red: 76.0 / 255.0, green: 117.0 / 255.0, blue: 150.0 / 255.0)
    private let rowDivider = Color(red: 142.0 / 255.0, green: 204.0 / 255.0, blue: 229.0 / 255.0)
    private let nameTextBlue = Color(red: 14.0 / 255.0, green: 62.0 / 255.0, blue: 102.0 / 255.0)
    private let priceYellow = Color(red: 1.0, green: 0.92, blue: 0.22)

    private let dialogPaperTop = Color(red: 216.0 / 255.0, green: 201.0 / 255.0, blue: 170.0 / 255.0)
    private let dialogPaperBottom = Color(red: 194.0 / 255.0, green: 177.0 / 255.0, blue: 144.0 / 255.0)
    private let dialogBorder = Color(red: 59.0 / 255.0, green: 40.0 / 255.0, blue: 20.0 / 255.0)
    private let dialogBtnTop = Color(red: 228.0 / 255.0, green: 216.0 / 255.0, blue: 186.0 / 255.0)
    private let dialogBtnBottom = Color(red: 188.0 / 255.0, green: 171.0 / 255.0, blue: 136.0 / 255.0)

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let panelW = min(max(proxy.size.width * 0.276, 198.0 * s), 238.0 * s)

            ZStack {
                // Vùng bố cục chính: chỉ 1 bảng bên trái, bên phải trong suốt nhìn rõ toàn sảnh
                HStack(spacing: 0.0) {
                    leftPotentialPanel(width: panelW, scale: s)

                    ZStack(alignment: .bottom) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                if inputDialogStatIndex != nil {
                                    isInputFocused = false
                                } else {
                                    onClose()
                                }
                            }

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
                }

                // Hộp thoại "Nhập số" chuẩn tông retro Army 3 (giống khung xác nhận trong video gốc)
                if let targetIdx = inputDialogStatIndex {
                    potentialAmountDialog(statIndex: targetIdx, scale: s)
                        .transition(.opacity)
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
    }

    @ViewBuilder
    private func leftPotentialPanel(width: CGFloat, scale s: CGFloat) -> some View {
        VStack(spacing: 0.0) {
            // 1. Header xanh đậm: "Tiềm năng: X điểm"
            ZStack {
                Text("Tiềm năng: \(inventory.potentialPoints) điểm")
                    .font(.system(size: 10.4 * s, weight: .bold))
                    .foregroundColor(Color.white)
                    .lineLimit(1)
                    .minimumScaleFactor(0.78)
                    .padding(.horizontal, 20.0 * s)

                HStack {
                    Spacer()
                    Button(action: {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onClose()
                    }) {
                        Text("✕")
                            .font(.system(size: 10.6 * s, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.82))
                            .padding(.horizontal, 7.0 * s)
                            .padding(.vertical, 4.0 * s)
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(height: 35.0 * s)
            .background(headerNavy)

            // 2. Thanh phụ xanh cyan: logo 12+ và "Chọn tiềm năng"
            HStack(spacing: 5.0 * s) {
                if let badge12 = Army3AssetStore.shared.uiImage(named: "12+.png") {
                    Image(uiImage: badge12)
                        .resizable()
                        .interpolation(.high)
                        .scaledToFit()
                        .frame(width: 15.0 * s, height: 15.0 * s)
                }
                Text("Chọn tiềm năng")
                    .font(.system(size: 9.2 * s, weight: .semibold))
                    .foregroundColor(Color.white)
                    .lineLimit(1)
                Spacer(minLength: 0.0)
            }
            .padding(.horizontal, 6.0 * s)
            .frame(height: 22.0 * s)
            .background(subBarCyan)

            // 3. 6 dòng chỉ số cố định + khung xổ 2 nút "Tăng" / "Nhập số"
            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 0.0) {
                    ForEach(PlayerInventoryStore.potentialSpecs) { spec in
                        let isSelected = (selectedStatIndex == spec.id)
                        potentialRow(spec: spec, isSelected: isSelected, scale: s)
                            .onTapGesture {
                                handleStatRowTap(statIndex: spec.id)
                            }

                        if isSelected {
                            potentialActionDrawer(statIndex: spec.id, scale: s)
                        }
                    }
                }
            }
            .background(rowBg)

            // 4. Thanh tiền Xu / Ngọc dưới đáy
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
    private func potentialRow(spec: PotentialStatSpec, isSelected: Bool, scale s: CGFloat) -> some View {
        let currentVal = inventory.potentialStatValue(at: spec.id)

        HStack(spacing: 7.0 * s) {
            if let iconImg = Army3AssetStore.shared.uiImage(named: spec.iconFilename) {
                Image(uiImage: iconImg)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 21.0 * s, height: 21.0 * s)
            } else {
                Color.clear.frame(width: 21.0 * s, height: 21.0 * s)
            }

            Text(spec.name)
                .font(.system(size: 9.8 * s, weight: isSelected ? .semibold : .medium))
                .foregroundColor(isSelected ? Color.white : nameTextBlue)
                .lineLimit(1)

            Spacer(minLength: 4.0 * s)

            Text("\(currentVal) (+\(spec.stepPerPoint))")
                .font(.system(size: 9.4 * s, weight: isSelected ? .semibold : .medium))
                .foregroundColor(isSelected ? Color.white : nameTextBlue)
                .lineLimit(1)
        }
        .padding(.horizontal, 8.0 * s)
        .frame(height: 31.0 * s)
        .background(isSelected ? rowSelectedBg : rowBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle()
                    .fill(isSelected ? Color.white.opacity(0.28) : rowDivider)
                    .frame(height: 0.7)
            }
        )
    }

    @ViewBuilder
    private func potentialActionDrawer(statIndex: Int, scale s: CGFloat) -> some View {
        HStack(spacing: 12.0 * s) {
            Spacer(minLength: 0.0)
            ClassicDrawerGoldButton(title: "Tăng", width: 62.0 * s, height: 25.0 * s, scale: s) {
                let res = inventory.allocatePotential(statIndex: statIndex, amount: 1)
                if res.ok {
                    if inventory.potentialPoints <= 0 {
                        selectedStatIndex = nil
                    }
                } else {
                    selectedStatIndex = nil
                    showToast(res.message)
                }
            }

            ClassicDrawerGoldButton(title: "Nhập số", width: 62.0 * s, height: 25.0 * s, scale: s) {
                guard inventory.potentialPoints > 0 else {
                    selectedStatIndex = nil
                    showToast("Bạn hãy tiếp tục chiến đấu để có thêm điểm tiềm năng.")
                    return
                }
                inputText = ""
                inputError = nil
                inputDialogStatIndex = statIndex
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) {
                    isInputFocused = true
                }
            }
            Spacer(minLength: 0.0)
        }
        .padding(.vertical, 8.5 * s)
        .frame(maxWidth: .infinity)
        .background(detailDrawerBg)
        .overlay(
            VStack {
                Spacer()
                Rectangle().fill(Color.white.opacity(0.32)).frame(height: 0.8)
            }
        )
    }

    @ViewBuilder
    private func potentialAmountDialog(statIndex: Int, scale s: CGFloat) -> some View {
        let spec = PlayerInventoryStore.potentialSpecs[statIndex]
        let maxPts = inventory.potentialPoints

        ZStack {
            Color.black.opacity(0.42)
                .ignoresSafeArea(.all)
                .contentShape(Rectangle())
                .onTapGesture {
                    isInputFocused = false
                }

            VStack(spacing: 8.0 * s) {
                Text("Nhập số điểm muốn cộng (1 - \(maxPts)):")
                    .font(.system(size: 10.6 * s, weight: .bold))
                    .foregroundColor(dialogBorder)
                    .multilineTextAlignment(.center)

                Text("\(spec.name) · Mỗi điểm +\(spec.stepPerPoint)")
                    .font(.system(size: 8.8 * s, weight: .medium))
                    .foregroundColor(dialogBorder.opacity(0.82))

                TextField("1 - \(maxPts)", text: $inputText)
                    .keyboardType(.numberPad)
                    .focused($isInputFocused)
                    .submitLabel(.done)
                    .onSubmit {
                        confirmInputAllocation(statIndex: statIndex)
                    }
                    .font(.system(size: 11.5 * s, weight: .bold))
                    .foregroundColor(Color(red: 0.14, green: 0.09, blue: 0.04))
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 10.0 * s)
                    .frame(width: 140.0 * s, height: 28.0 * s)
                    .background(
                        RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                            .fill(Color.white.opacity(0.92))
                            .overlay(
                                RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                                    .stroke(dialogBorder.opacity(0.75), lineWidth: 1.2 * s)
                            )
                    )

                if let err = inputError {
                    Text(err)
                        .font(.system(size: 8.4 * s, weight: .semibold))
                        .foregroundColor(Color(red: 0.72, green: 0.12, blue: 0.08))
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 16.0 * s) {
                    dialogButton(title: "OK", scale: s) {
                        confirmInputAllocation(statIndex: statIndex)
                    }
                    dialogButton(title: "Hủy", scale: s) {
                        isInputFocused = false
                        inputDialogStatIndex = nil
                        inputError = nil
                    }
                }
                .padding(.top, 2.0 * s)
            }
            .padding(.horizontal, 18.0 * s)
            .padding(.vertical, 14.0 * s)
            .frame(width: min(290.0 * s, UIScreen.main.bounds.width * 0.62))
            .background(
                RoundedRectangle(cornerRadius: 8.0 * s, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [dialogPaperTop, dialogPaperBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 8.0 * s, style: .continuous)
                            .stroke(dialogBorder, lineWidth: 1.8 * s)
                    )
            )
            .shadow(color: Color.black.opacity(0.50), radius: 6.0 * s, x: 0.0, y: 3.0 * s)
            .offset(y: isInputFocused ? -48.0 * s : 0.0)
            .animation(.easeOut(duration: 0.18), value: isInputFocused)
        }
    }

    @ViewBuilder
    private func dialogButton(title: String, scale s: CGFloat, action: @escaping () -> Void) -> some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            action()
        }) {
            Text(title)
                .font(.system(size: 10.0 * s, weight: .bold))
                .foregroundColor(dialogBorder)
                .frame(width: 78.0 * s, height: 26.0 * s)
                .background(
                    RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [dialogBtnTop, dialogBtnBottom],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 4.5 * s, style: .continuous)
                                .stroke(dialogBorder.opacity(0.85), lineWidth: 1.2 * s)
                        )
                )
        }
        .buttonStyle(.plain)
    }

    private func handleStatRowTap(statIndex: Int) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        if inventory.potentialPoints <= 0 {
            selectedStatIndex = nil
            showToast("Bạn hãy tiếp tục chiến đấu để có thêm điểm tiềm năng.")
            return
        }
        if selectedStatIndex == statIndex {
            selectedStatIndex = nil
        } else {
            selectedStatIndex = statIndex
        }
    }

    private func confirmInputAllocation(statIndex: Int) {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let amount = Int(trimmed), amount >= 1, amount <= inventory.potentialPoints else {
            inputError = "Số điểm không hợp lệ (1 - \(inventory.potentialPoints))."
            return
        }
        let res = inventory.allocatePotential(statIndex: statIndex, amount: amount)
        if res.ok {
            isInputFocused = false
            inputDialogStatIndex = nil
            inputError = nil
            if inventory.potentialPoints <= 0 {
                selectedStatIndex = nil
            }
            showToast(res.message)
        } else {
            inputError = res.message
        }
    }

    private func showToast(_ msg: String) {
        statusBanner = msg
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            if statusBanner == msg {
                statusBanner = nil
            }
        }
    }
}
