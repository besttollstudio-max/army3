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
    case quanDung      // Vật Phẩm + Ngọc
    case quanTrang     // Súng + Tóc + Áo + Quần + Nón + Balo
    case tienSiShop    // Cửa hàng NPC Tiến sĩ (Búa, Đá may mắn, Bảo hiểm, Đá thiên hà)
    case techPartsShop // Cửa hàng linh kiện (NPC Cơ khí lưu động)
    case blackMarket   // Chợ đen (NPC Gián điệp)
    case nangCap       // Cộng điểm Tiềm năng (6 chỉ số gốc)
    case phaHuy        // Phá hủy vật phẩm trong Hành trang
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
    let onOpenTechWorkshop: (TechMechanicTab) -> Void
    let onOpenSpyFeature: (SpyFeatureModal) -> Void
    let onOpenCaptainFeature: (CaptainFeatureModal) -> Void
    let onOpenBattleMode: (BattleModeKind) -> Void
    let onExpandBag: () -> String
    let onDismiss: () -> Void

    @State private var dialogMessage: String = ""
    @State private var isPresented: Bool = false
    @State private var isClosing: Bool = false

    private var activeSpeech: String {
        if !dialogMessage.isEmpty { return dialogMessage }
        if npc.id == 0 {
            return "Đồng chí cần gì không?"
        }
        if npc.id == 4 {
            return "Trang bị cần đục lỗ hay khảm ngọc gì không?"
        }
        if npc.id == 99 {
            return "Cơ khí lưu động: Công nghệ nâng cấp, Vượt bậc đồ Công Nghệ không? Có Đá công nghệ với Mạch bảo vệ thì càng chắc ăn."
        }
        if npc.id == 6 {
            return "Suỵt... hàng hiếm đây, có chìa khóa thì mở hòm thử vận may."
        }
        if npc.id == 2 {
            return "Xin chào đồng chí đến với khu Luyện tập Cầu Băng! Vào tập căn góc, canh gió và thử đạn chuẩn từng súng nhé."
        }
        if npc.id == 3 {
            return "Chiến sĩ! Hoàn thành nhiệm vụ hằng ngày để nhận thưởng và thăng cấp quân hàm."
        }
        return "Chào đồng chí!"
    }

    private func closeWithAnimation(delay: Double = 0.16, _ completion: @escaping () -> Void) {
        guard !isClosing else { return }
        isClosing = true
        isPresented = false
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            completion()
        }
    }

    @ViewBuilder
    private func waveTile(index: Int, title: String, scale s: CGFloat, action: @escaping () -> Void) -> some View {
        let waveDelay = isPresented ? Double(index) * 0.024 : Double(index) * 0.012
        NPCMenuTileButton(title: title, scale: s, onTap: action)
            .offset(y: isPresented ? 0.0 : 72.0 * s)
            .opacity(isPresented ? 1.0 : 0.0)
            .animation(.easeOut(duration: 0.21).delay(waveDelay), value: isPresented)
    }

    var body: some View {
        let s = scale
        ZStack {
            Color.black.opacity(isPresented ? 0.24 : 0.0)
                .ignoresSafeArea(.all)
                .contentShape(Rectangle())
                .animation(.easeOut(duration: 0.18), value: isPresented)
                .onTapGesture {
                    closeWithAnimation(delay: 0.18) { onDismiss() }
                }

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
                .offset(y: isPresented ? 0.0 : 20.0 * s)
                .opacity(isPresented ? 1.0 : 0.0)
                .animation(.easeOut(duration: 0.19), value: isPresented)

                if npc.id == 0 {
                    HStack(spacing: 5.0 * s) {
                        waveTile(index: 0, title: "Quân dụng", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenShop(.quanDung) }
                        }
                        waveTile(index: 1, title: "Quân trang", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenShop(.quanTrang) }
                        }
                        waveTile(index: 2, title: "Nâng cấp", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenShop(.nangCap) }
                        }
                        waveTile(index: 3, title: "Mở rộng\nhành trang", scale: s) {
                            dialogMessage = onExpandBag()
                        }
                        waveTile(index: 4, title: "Bộ sưu tập", scale: s) {
                            dialogMessage = "Bộ sưu tập đang tạm đóng."
                        }
                        waveTile(index: 5, title: "Phá hủy\nvật phẩm", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenShop(.phaHuy) }
                        }
                    }
                } else if npc.id == 4 {
                    HStack(spacing: 5.0 * s) {
                        waveTile(index: 0, title: "Cửa hàng", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenShop(.tienSiShop) }
                        }
                        waveTile(index: 1, title: "Đục lỗ", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenDoctor(.ducLo) }
                        }
                        waveTile(index: 2, title: "Đính ngọc", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenDoctor(.dinhNgoc) }
                        }
                        waveTile(index: 3, title: "Nhập ngọc", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenDoctor(.nhapNgoc) }
                        }
                        waveTile(index: 4, title: "Tháo ngọc", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenDoctor(.thaoNgoc) }
                        }
                        waveTile(index: 5, title: "Ghép Găng\nvô cực", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenDoctor(.ghepGang) }
                        }
                    }
                } else if npc.id == 99 {
                    HStack(spacing: 5.0 * s) {
                        waveTile(index: 0, title: "Cửa hàng\nlinh kiện", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenShop(.techPartsShop) }
                        }
                        waveTile(index: 1, title: "Công nghệ\nnâng cấp", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenTechWorkshop(.nangCap) }
                        }
                        waveTile(index: 2, title: "Vượt bậc\ncông nghệ", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenTechWorkshop(.vuotBac) }
                        }
                        waveTile(index: 3, title: "Chuyển hóa\ncông nghệ", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenTechWorkshop(.chuyenHoa) }
                        }
                        waveTile(index: 4, title: "Tăng cường\ntrang bị", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenTechWorkshop(.tangCuong) }
                        }
                        waveTile(index: 5, title: "Cấy Gen\ncông nghệ", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenTechWorkshop(.cayGen) }
                        }
                        waveTile(index: 6, title: "Nano hóa\ntrang bị", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenTechWorkshop(.nanoHoa) }
                        }
                    }
                } else if npc.id == 6 {
                    HStack(spacing: 5.0 * s) {
                        waveTile(index: 0, title: "Chợ đen", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenShop(.blackMarket) }
                        }
                        waveTile(index: 1, title: "Hòm\nđảm bảo", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenSpyFeature(.guaranteedBox) }
                        }
                        waveTile(index: 2, title: "Mở hòm\nbí ẩn", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenSpyFeature(.mysteryBox) }
                        }
                    }
                } else if npc.id == 2 {
                    HStack(spacing: 5.0 * s) {
                        waveTile(index: 0, title: "Luyện tập", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenBattleMode(.training) }
                        }
                    }
                } else if npc.id == 3 {
                    HStack(spacing: 5.0 * s) {
                        waveTile(index: 0, title: "Nhiệm vụ\nhằng ngày", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenCaptainFeature(.dailyQuests) }
                        }
                        waveTile(index: 1, title: "Vòng quay\nmay mắn", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenCaptainFeature(.luckyWheel) }
                        }
                        waveTile(index: 2, title: "Thẻ Pass\nTuần/Tháng", scale: s) {
                            closeWithAnimation(delay: 0.14) { onOpenCaptainFeature(.passCard) }
                        }
                    }
                } else {
                    waveTile(index: 0, title: "Đóng", scale: s) {
                        closeWithAnimation(delay: 0.18) { onDismiss() }
                    }
                }
            }
            .padding(.bottom, 14.0 * s)
        }
        .onAppear {
            DispatchQueue.main.async {
                isPresented = true
            }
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

    private static func glowOpacity(iconId: Int, at t: Double) -> Double {
        let ph = t.truncatingRemainder(dividingBy: 2.20)
        if iconId == 19600 {
            // Nghỉ yên ~1.4s rồi giật 2-3 nhịp điện cam ngắn sắc nét, không chạy liên tục
            if ph >= 1.42 && ph < 1.47 { return 0.86 }
            if ph >= 1.52 && ph < 1.58 { return 0.96 }
            if ph >= 1.64 && ph < 1.68 { return 0.52 }
            return 0.0
        }
        if ph >= 0.88 && ph < 0.94 { return 0.58 }
        if ph >= 0.98 && ph < 1.05 { return 0.74 }
        if ph >= 1.56 && ph < 1.61 { return 0.42 }
        return 0.08
    }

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
                let pulse: Double = Self.glowOpacity(iconId: iconId, at: t)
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

// MARK: - 2c. Bộ Hộp Thoại Gốc 9-Slice (popup10..17.png #FFE1B8 + nút 3 mảnh btn0*/btn1*)

struct ArmyClassicPopupFrame<Content: View>: View {
    let width: CGFloat
    let minHeight: CGFloat
    let scale: CGFloat
    let content: Content

    init(width: CGFloat, minHeight: CGFloat, scale: CGFloat, @ViewBuilder content: () -> Content) {
        self.width = width
        self.minHeight = minHeight
        self.scale = scale
        self.content = content()
    }

    var body: some View {
        let corner: CGFloat = 20.0 * scale
        let centerFill = Color(red: 255.0 / 255.0, green: 225.0 / 255.0, blue: 184.0 / 255.0) // #FFE1B8 gốc

        content
            .frame(width: width)
            .frame(minHeight: minHeight)
            .background(
                GeometryReader { geo in
                    let w = geo.size.width
                    let h = geo.size.height
                    let c = min(corner, min(w, h) * 0.42)
                    let store = Army3AssetStore.shared
                    if let p0 = store.uiImage(named: "popup10.png"),
                       let p1 = store.uiImage(named: "popup11.png"),
                       let p2 = store.uiImage(named: "popup12.png"),
                       let p3 = store.uiImage(named: "popup13.png"),
                       let p4 = store.uiImage(named: "popup14.png"),
                       let p5 = store.uiImage(named: "popup15.png"),
                       let p6 = store.uiImage(named: "popup16.png"),
                       let p7 = store.uiImage(named: "popup17.png") {
                        Canvas { ctx, sz in
                            let cw = max(0.0, sz.width - c * 2.0)
                            let ch = max(0.0, sz.height - c * 2.0)
                            ctx.fill(Path(CGRect(x: c - 1.0, y: c - 1.0, width: cw + 2.0, height: ch + 2.0)), with: .color(centerFill))
                            ctx.draw(ctx.resolve(Image(uiImage: p1)), in: CGRect(x: c - 0.5, y: 0.0, width: cw + 1.0, height: c))
                            ctx.draw(ctx.resolve(Image(uiImage: p6)), in: CGRect(x: c - 0.5, y: sz.height - c, width: cw + 1.0, height: c))
                            ctx.draw(ctx.resolve(Image(uiImage: p3)), in: CGRect(x: 0.0, y: c - 0.5, width: c, height: ch + 1.0))
                            ctx.draw(ctx.resolve(Image(uiImage: p4)), in: CGRect(x: sz.width - c, y: c - 0.5, width: c, height: ch + 1.0))
                            ctx.draw(ctx.resolve(Image(uiImage: p0)), in: CGRect(x: 0.0, y: 0.0, width: c, height: c))
                            ctx.draw(ctx.resolve(Image(uiImage: p2)), in: CGRect(x: sz.width - c, y: 0.0, width: c, height: c))
                            ctx.draw(ctx.resolve(Image(uiImage: p7)), in: CGRect(x: 0.0, y: sz.height - c, width: c, height: c))
                            ctx.draw(ctx.resolve(Image(uiImage: p5)), in: CGRect(x: sz.width - c, y: sz.height - c, width: c, height: c))
                        }
                    } else {
                        RoundedRectangle(cornerRadius: 8.5 * scale, style: .continuous)
                            .fill(centerFill)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8.5 * scale, style: .continuous)
                                    .stroke(Color(red: 94.0 / 255.0, green: 58.0 / 255.0, blue: 28.0 / 255.0), lineWidth: 1.5)
                            )
                    }
                }
            )
            .shadow(color: Color.black.opacity(0.45), radius: 8.0 * scale, x: 0.0, y: 3.0 * scale)
    }
}

private struct ArmyClassic3SliceButtonStyle: ButtonStyle {
    let width: CGFloat
    let height: CGFloat
    let scale: CGFloat
    let isDanger: Bool

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let capW = min(height * 0.42, width * 0.30)
        let store = Army3AssetStore.shared
        let prefix = pressed ? "btn1" : "btn0"

        ZStack {
            if isDanger {
                RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                    .fill(pressed
                          ? Color(red: 162.0 / 255.0, green: 42.0 / 255.0, blue: 32.0 / 255.0)
                          : Color(red: 196.0 / 255.0, green: 68.0 / 255.0, blue: 48.0 / 255.0))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                            .stroke(Color(red: 78.0 / 255.0, green: 20.0 / 255.0, blue: 14.0 / 255.0), lineWidth: 1.2)
                    )
            } else if let lImg = store.uiImage(named: "\(prefix)left.png"),
                      let mImg = store.uiImage(named: "\(prefix)mid.png"),
                      let rImg = store.uiImage(named: "\(prefix)right.png") {
                HStack(spacing: 0.0) {
                    Image(uiImage: lImg).resizable().interpolation(.high).frame(width: capW, height: height)
                    Image(uiImage: mImg).resizable().interpolation(.high).frame(width: max(1.0, width - capW * 2.0), height: height)
                    Image(uiImage: rImg).resizable().interpolation(.high).frame(width: capW, height: height)
                }
            } else {
                RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                    .fill(Color(red: 242.0 / 255.0, green: 174.0 / 255.0, blue: 51.0 / 255.0))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                            .stroke(Color(red: 76.0 / 255.0, green: 42.0 / 255.0, blue: 14.0 / 255.0), lineWidth: 1.2)
                    )
            }

            configuration.label
                .font(.system(size: 10.4 * scale, weight: .heavy))
                .foregroundColor(isDanger ? Color.white : Color(red: 46.0 / 255.0, green: 20.0 / 255.0, blue: 4.0 / 255.0))
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 6.0 * scale)
        }
        .frame(width: width, height: height)
        .scaleEffect(pressed ? 0.96 : 1.0)
        .contentShape(Rectangle())
    }
}

struct ArmyClassic3SliceButton: View {
    let title: String
    let width: CGFloat
    let height: CGFloat
    let scale: CGFloat
    var isDanger: Bool = false
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            onTap()
        }) {
            Text(title)
        }
        .buttonStyle(ArmyClassic3SliceButtonStyle(width: width, height: height, scale: scale, isDanger: isDanger))
    }
}

struct ArmyClassicAlertDialog: View {
    let message: String
    let scale: CGFloat
    let onDismiss: () -> Void

    @State private var appeared: Bool = false

    var body: some View {
        let s = scale
        let btnW = 90.0 * s
        let btnH = 30.0 * s

        GeometryReader { geo in
            let boxW = min(max(geo.size.width * 0.60, 290.0 * s), 520.0 * s)
            let boxH = max(84.0 * s, 74.0)

            ZStack {
                Color.black.opacity(0.001)
                    .ignoresSafeArea(.all)
                    .contentShape(Rectangle())
                    .onTapGesture { }

                VStack(spacing: 0.0) {
                    Spacer()

                    ZStack(alignment: .bottom) {
                        ArmyClassicPopupFrame(width: boxW, minHeight: boxH, scale: s) {
                            Text(message)
                                .font(.system(size: 10.6 * s, weight: .bold))
                                .foregroundColor(Color(red: 36.0 / 255.0, green: 18.0 / 255.0, blue: 6.0 / 255.0))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, 22.0 * s)
                                .padding(.top, 20.0 * s)
                                .padding(.bottom, 28.0 * s)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, btnH * 0.44)

                        ArmyClassic3SliceButton(title: "OK", width: btnW, height: btnH, scale: s) {
                            onDismiss()
                        }
                    }
                    .offset(y: appeared ? 0.0 : 18.0 * s)
                    .scaleEffect(appeared ? 1.0 : 0.96)
                    .opacity(appeared ? 1.0 : 0.0)
                    .animation(.easeOut(duration: 0.16), value: appeared)
                    .padding(.bottom, max(geo.safeAreaInsets.bottom + 12.0, 22.0 * s))
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea(.all)
        .onAppear {
            DispatchQueue.main.async {
                appeared = true
            }
        }
    }
}

struct ArmyClassicConfirmDialog: View {
    let message: String
    let confirmTitle: String
    let cancelTitle: String
    var isDanger: Bool = false
    let scale: CGFloat
    let onConfirm: () -> Void
    let onCancel: () -> Void

    @State private var appeared: Bool = false

    var body: some View {
        let s = scale
        let btnW = 92.0 * s
        let btnH = 30.0 * s

        GeometryReader { geo in
            let boxW = min(max(geo.size.width * 0.62, 300.0 * s), 540.0 * s)
            let boxH = max(86.0 * s, 76.0)

            ZStack {
                Color.black.opacity(0.001)
                    .ignoresSafeArea(.all)
                    .contentShape(Rectangle())
                    .onTapGesture { }

                VStack(spacing: 0.0) {
                    Spacer()

                    ZStack(alignment: .bottom) {
                        ArmyClassicPopupFrame(width: boxW, minHeight: boxH, scale: s) {
                            Text(message)
                                .font(.system(size: 10.6 * s, weight: .bold))
                                .foregroundColor(Color(red: 36.0 / 255.0, green: 18.0 / 255.0, blue: 6.0 / 255.0))
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                                .padding(.horizontal, 22.0 * s)
                                .padding(.top, 20.0 * s)
                                .padding(.bottom, 28.0 * s)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, btnH * 0.44)

                        HStack(spacing: 14.0 * s) {
                            ArmyClassic3SliceButton(title: confirmTitle, width: btnW, height: btnH, scale: s, isDanger: isDanger) {
                                onConfirm()
                            }
                            ArmyClassic3SliceButton(title: cancelTitle, width: btnW, height: btnH, scale: s) {
                                onCancel()
                            }
                        }
                    }
                    .offset(y: appeared ? 0.0 : 18.0 * s)
                    .scaleEffect(appeared ? 1.0 : 0.96)
                    .opacity(appeared ? 1.0 : 0.0)
                    .animation(.easeOut(duration: 0.16), value: appeared)
                    .padding(.bottom, max(geo.safeAreaInsets.bottom + 12.0, 22.0 * s))
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea(.all)
        .onAppear {
            DispatchQueue.main.async {
                appeared = true
            }
        }
    }
}

private struct ArmyClassicNumberTextField: UIViewRepresentable {
    @Binding var text: String
    let maxDigits: Int
    let fontSize: CGFloat
    let textColor: UIColor
    let onTextEdited: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeUIView(context: Context) -> UITextField {
        let tf = UITextField(frame: .zero)
        tf.keyboardType = .numberPad
        tf.textAlignment = .left
        tf.font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
        tf.textColor = textColor
        tf.tintColor = textColor
        tf.backgroundColor = .clear
        tf.borderStyle = .none
        tf.autocorrectionType = .no
        tf.spellCheckingType = .no
        tf.delegate = context.coordinator
        tf.addTarget(context.coordinator, action: #selector(Coordinator.editingChanged(_:)), for: .editingChanged)

        // Thanh bàn phím chuẩn iOS Unity gốc (ô đen + nút xóa × + Xong xanh + Hủy xám)
        let barH: CGFloat = 46.0
        let accessory = UIView(frame: CGRect(x: 0.0, y: 0.0, width: UIScreen.main.bounds.width, height: barH))
        accessory.autoresizingMask = [.flexibleWidth]
        accessory.backgroundColor = UIColor(red: 0.11, green: 0.12, blue: 0.14, alpha: 0.96)

        let topLine = UIView()
        topLine.translatesAutoresizingMaskIntoConstraints = false
        topLine.backgroundColor = UIColor.white.withAlphaComponent(0.14)
        accessory.addSubview(topLine)

        let pill = UIView()
        pill.translatesAutoresizingMaskIntoConstraints = false
        pill.backgroundColor = UIColor.black
        pill.layer.cornerRadius = 7.0
        pill.layer.masksToBounds = true
        accessory.addSubview(pill)

        let previewLabel = UILabel()
        previewLabel.translatesAutoresizingMaskIntoConstraints = false
        previewLabel.font = UIFont.systemFont(ofSize: 18.0, weight: .medium)
        previewLabel.textColor = UIColor.white
        previewLabel.textAlignment = .left
        previewLabel.text = text
        pill.addSubview(previewLabel)

        let clearBtn = UIButton(type: .system)
        clearBtn.translatesAutoresizingMaskIntoConstraints = false
        if let xImg = UIImage(systemName: "xmark.circle.fill") {
            clearBtn.setImage(xImg, for: .normal)
        } else {
            clearBtn.setTitle("×", for: .normal)
        }
        clearBtn.tintColor = UIColor(white: 0.56, alpha: 1.0)
        clearBtn.isHidden = text.isEmpty
        clearBtn.addTarget(context.coordinator, action: #selector(Coordinator.clearTapped), for: .touchUpInside)
        pill.addSubview(clearBtn)

        let doneBtn = UIButton(type: .system)
        doneBtn.translatesAutoresizingMaskIntoConstraints = false
        doneBtn.setTitle("Xong", for: .normal)
        doneBtn.titleLabel?.font = UIFont.systemFont(ofSize: 16.5, weight: .semibold)
        doneBtn.setTitleColor(UIColor(red: 0.08, green: 0.52, blue: 1.0, alpha: 1.0), for: .normal)
        doneBtn.addTarget(context.coordinator, action: #selector(Coordinator.doneTapped), for: .touchUpInside)
        accessory.addSubview(doneBtn)

        let cancelBtn = UIButton(type: .system)
        cancelBtn.translatesAutoresizingMaskIntoConstraints = false
        cancelBtn.setTitle("Hủy", for: .normal)
        cancelBtn.titleLabel?.font = UIFont.systemFont(ofSize: 16.5, weight: .regular)
        cancelBtn.setTitleColor(UIColor(white: 0.58, alpha: 1.0), for: .normal)
        cancelBtn.addTarget(context.coordinator, action: #selector(Coordinator.cancelTapped), for: .touchUpInside)
        accessory.addSubview(cancelBtn)

        NSLayoutConstraint.activate([
            topLine.topAnchor.constraint(equalTo: accessory.topAnchor),
            topLine.leadingAnchor.constraint(equalTo: accessory.leadingAnchor),
            topLine.trailingAnchor.constraint(equalTo: accessory.trailingAnchor),
            topLine.heightAnchor.constraint(equalToConstant: 0.5),

            cancelBtn.trailingAnchor.constraint(equalTo: accessory.safeAreaLayoutGuide.trailingAnchor, constant: -16.0),
            cancelBtn.centerYAnchor.constraint(equalTo: accessory.centerYAnchor),
            cancelBtn.widthAnchor.constraint(greaterThanOrEqualToConstant: 42.0),

            doneBtn.trailingAnchor.constraint(equalTo: cancelBtn.leadingAnchor, constant: -14.0),
            doneBtn.centerYAnchor.constraint(equalTo: accessory.centerYAnchor),
            doneBtn.widthAnchor.constraint(greaterThanOrEqualToConstant: 48.0),

            pill.leadingAnchor.constraint(equalTo: accessory.safeAreaLayoutGuide.leadingAnchor, constant: 16.0),
            pill.trailingAnchor.constraint(equalTo: doneBtn.leadingAnchor, constant: -12.0),
            pill.centerYAnchor.constraint(equalTo: accessory.centerYAnchor),
            pill.heightAnchor.constraint(equalToConstant: 32.0),

            clearBtn.trailingAnchor.constraint(equalTo: pill.trailingAnchor, constant: -6.0),
            clearBtn.centerYAnchor.constraint(equalTo: pill.centerYAnchor),
            clearBtn.widthAnchor.constraint(equalToConstant: 24.0),
            clearBtn.heightAnchor.constraint(equalToConstant: 24.0),

            previewLabel.leadingAnchor.constraint(equalTo: pill.leadingAnchor, constant: 10.0),
            previewLabel.trailingAnchor.constraint(equalTo: clearBtn.leadingAnchor, constant: -6.0),
            previewLabel.centerYAnchor.constraint(equalTo: pill.centerYAnchor)
        ])

        tf.inputAccessoryView = accessory
        context.coordinator.textField = tf
        context.coordinator.previewLabel = previewLabel
        context.coordinator.clearButton = clearBtn
        return tf
    }

    func updateUIView(_ uiView: UITextField, context: Context) {
        context.coordinator.parent = self
        if uiView.text != text {
            uiView.text = text
        }
        context.coordinator.previewLabel?.text = text
        context.coordinator.clearButton?.isHidden = text.isEmpty
    }

    final class Coordinator: NSObject, UITextFieldDelegate {
        var parent: ArmyClassicNumberTextField
        weak var textField: UITextField?
        weak var previewLabel: UILabel?
        weak var clearButton: UIButton?
        private var textBeforeEditing: String = ""

        init(_ parent: ArmyClassicNumberTextField) {
            self.parent = parent
        }

        func textFieldDidBeginEditing(_ textField: UITextField) {
            textBeforeEditing = textField.text ?? ""
            previewLabel?.text = textBeforeEditing
            clearButton?.isHidden = textBeforeEditing.isEmpty
        }

        func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
            let current = textField.text ?? ""
            guard let swiftRange = Range(range, in: current) else { return false }
            let filtered = string.filter { $0.isNumber }
            let updated = current.replacingCharacters(in: swiftRange, with: filtered)
            if updated.count > parent.maxDigits {
                let capped = String(updated.prefix(parent.maxDigits))
                textField.text = capped
                parent.text = capped
                previewLabel?.text = capped
                clearButton?.isHidden = capped.isEmpty
                parent.onTextEdited()
                return false
            }
            if filtered != string {
                textField.text = updated
                parent.text = updated
                previewLabel?.text = updated
                clearButton?.isHidden = updated.isEmpty
                parent.onTextEdited()
                return false
            }
            return true
        }

        @objc func editingChanged(_ sender: UITextField) {
            let digits = String((sender.text ?? "").filter { $0.isNumber }.prefix(parent.maxDigits))
            if sender.text != digits {
                sender.text = digits
            }
            parent.text = digits
            previewLabel?.text = digits
            clearButton?.isHidden = digits.isEmpty
            parent.onTextEdited()
        }

        @objc func clearTapped() {
            textField?.text = ""
            parent.text = ""
            previewLabel?.text = ""
            clearButton?.isHidden = true
            parent.onTextEdited()
        }

        @objc func doneTapped() {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            textField?.resignFirstResponder()
        }

        @objc func cancelTapped() {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            textField?.text = textBeforeEditing
            parent.text = textBeforeEditing
            previewLabel?.text = textBeforeEditing
            clearButton?.isHidden = textBeforeEditing.isEmpty
            textField?.resignFirstResponder()
        }
    }
}

struct ArmyClassicNumberInputDialog: View {
    let title: String
    let subtitle: String
    let minVal: Int
    let maxVal: Int
    let initialVal: Int?
    let cancelTitle: String
    let scale: CGFloat
    let onSubmit: (Int) -> Void
    let onCancel: () -> Void

    @State private var inputText: String
    @State private var errorMsg: String? = nil
    @State private var appeared: Bool = false

    init(
        title: String,
        subtitle: String = "",
        minVal: Int = 1,
        maxVal: Int,
        initialVal: Int? = nil,
        cancelTitle: String = "Đóng",
        scale: CGFloat,
        onSubmit: @escaping (Int) -> Void,
        onCancel: @escaping () -> Void
    ) {
        self.title = title
        self.subtitle = subtitle
        self.minVal = minVal
        self.maxVal = max(minVal, maxVal)
        self.initialVal = initialVal
        self.cancelTitle = cancelTitle
        self.scale = scale
        self.onSubmit = onSubmit
        self.onCancel = onCancel
        if let iv = initialVal {
            let clamped = max(minVal, min(iv, max(minVal, maxVal)))
            _inputText = State(initialValue: "\(clamped)")
        } else {
            _inputText = State(initialValue: "")
        }
    }

    private var maxDigitCount: Int {
        max(6, String(maxVal).count)
    }

    var body: some View {
        let s = scale
        let btnW = 92.0 * s
        let btnH = 30.0 * s
        let brownText = Color(red: 36.0 / 255.0, green: 18.0 / 255.0, blue: 6.0 / 255.0)
        let brownUIColor = UIColor(red: 36.0 / 255.0, green: 18.0 / 255.0, blue: 6.0 / 255.0, alpha: 1.0)

        GeometryReader { geo in
            let boxW = min(max(geo.size.width * 0.56, 290.0 * s), 480.0 * s)

            ZStack {
                // Chặn chạm ra nền: KHÔNG tự tắt hộp thoại khi bấm chỗ khác, chỉ đóng khi bấm nút Đóng / Hủy
                Color.black.opacity(0.001)
                    .ignoresSafeArea(.all)
                    .contentShape(Rectangle())
                    .onTapGesture { }

                VStack(spacing: 0.0) {
                    Spacer()

                    ZStack(alignment: .bottom) {
                        ArmyClassicPopupFrame(width: boxW, minHeight: 96.0 * s, scale: s) {
                            VStack(spacing: 6.0 * s) {
                                Text(title)
                                    .font(.system(size: 10.6 * s, weight: .bold))
                                    .foregroundColor(brownText)
                                    .multilineTextAlignment(.center)
                                    .fixedSize(horizontal: false, vertical: true)

                                if !subtitle.isEmpty {
                                    Text(subtitle)
                                        .font(.system(size: 8.6 * s, weight: .semibold))
                                        .foregroundColor(brownText.opacity(0.78))
                                        .multilineTextAlignment(.center)
                                }

                                ZStack {
                                    if let tfImg = Army3AssetStore.shared.uiImage(named: "tf1.png") {
                                        Image(uiImage: tfImg)
                                            .resizable()
                                            .interpolation(.high)
                                    } else {
                                        RoundedRectangle(cornerRadius: 7.0 * s, style: .continuous)
                                            .fill(Color(red: 255.0 / 255.0, green: 192.0 / 255.0, blue: 78.0 / 255.0))
                                            .overlay(
                                                RoundedRectangle(cornerRadius: 7.0 * s, style: .continuous)
                                                    .stroke(Color(red: 145.0 / 255.0, green: 89.0 / 255.0, blue: 0.0 / 255.0), lineWidth: 1.2 * s)
                                            )
                                    }

                                    HStack(spacing: 4.0 * s) {
                                        ArmyClassicNumberTextField(
                                            text: $inputText,
                                            maxDigits: maxDigitCount,
                                            fontSize: 11.4 * s,
                                            textColor: brownUIColor,
                                            onTextEdited: {
                                                if errorMsg != nil { errorMsg = nil }
                                            }
                                        )

                                        if !inputText.isEmpty {
                                            Button(action: {
                                                let impact = UIImpactFeedbackGenerator(style: .light)
                                                impact.impactOccurred()
                                                inputText = ""
                                                errorMsg = nil
                                            }) {
                                                Group {
                                                    if let erImg = Army3AssetStore.shared.uiImage(named: "er.png") {
                                                        Image(uiImage: erImg)
                                                            .resizable()
                                                            .interpolation(.high)
                                                            .scaledToFit()
                                                    } else {
                                                        ZStack {
                                                            Circle()
                                                                .fill(Color(red: 118.0 / 255.0, green: 26.0 / 255.0, blue: 14.0 / 255.0))
                                                            Image(systemName: "xmark")
                                                                .font(.system(size: 8.0 * s, weight: .black))
                                                                .foregroundColor(Color.white)
                                                        }
                                                    }
                                                }
                                                .frame(width: 17.0 * s, height: 17.0 * s)
                                            }
                                            .buttonStyle(.plain)
                                        }
                                    }
                                    .padding(.leading, 12.0 * s)
                                    .padding(.trailing, 8.0 * s)
                                }
                                .frame(maxWidth: .infinity)
                                .frame(height: 28.0 * s)

                                if let err = errorMsg {
                                    Text(err)
                                        .font(.system(size: 8.4 * s, weight: .bold))
                                        .foregroundColor(Color(red: 0.75, green: 0.12, blue: 0.08))
                                        .multilineTextAlignment(.center)
                                }
                            }
                            .padding(.horizontal, 14.0 * s)
                            .padding(.top, 11.0 * s)
                            .padding(.bottom, 22.0 * s)
                        }
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.bottom, btnH * 0.36)

                        let hasDigits = !inputText.isEmpty
                        HStack(spacing: 14.0 * s) {
                            ArmyClassic3SliceButton(title: "OK", width: btnW, height: btnH, scale: s) {
                                handleOK()
                            }
                            ArmyClassic3SliceButton(title: hasDigits ? "Xoá" : cancelTitle, width: btnW, height: btnH, scale: s) {
                                if !inputText.isEmpty {
                                    inputText.removeLast()
                                    if errorMsg != nil { errorMsg = nil }
                                } else {
                                    UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
                                    onCancel()
                                }
                            }
                        }
                    }
                    .offset(y: appeared ? 0.0 : 18.0 * s)
                    .scaleEffect(appeared ? 1.0 : 0.96)
                    .opacity(appeared ? 1.0 : 0.0)
                    .animation(.easeOut(duration: 0.16), value: appeared)
                    .padding(.bottom, max(geo.safeAreaInsets.bottom + 12.0, 22.0 * s))
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .ignoresSafeArea(.all)
        .onAppear {
            DispatchQueue.main.async {
                appeared = true
            }
        }
    }

    private func handleOK() {
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let v = Int(trimmed), v >= minVal, v <= maxVal else {
            errorMsg = "Số lượng không hợp lệ (\(minVal) - \(maxVal))."
            return
        }
        onSubmit(v)
    }
}

struct PendingConfirmModal {
    let message: String
    let confirmTitle: String
    let cancelTitle: String
    let isDanger: Bool
    let onConfirm: () -> Void
}

struct PendingNumberInputModal {
    let title: String
    let subtitle: String
    let minVal: Int
    let maxVal: Int
    let initialVal: Int?
    let onSubmit: (Int) -> Void
}

struct DestroyQueueItem: Identifiable, Equatable {
    var id: UUID { bagEntryId }
    let bagEntryId: UUID
    let itemId: Int
    var quantity: Int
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

    @State private var expandedEquippedSlot: Int? = nil
    @State private var expandedBagSlotIndex: Int? = nil
    @State private var classicAlertMessage: String? = nil
    @State private var pendingConfirm: PendingConfirmModal? = nil
    @State private var pendingNumberInput: PendingNumberInputModal? = nil
    @State private var pendingTextPrompt: (itemId: Int, entryId: UUID, title: String, placeholder: String)? = nil
    @State private var promptInputText: String = ""

    // Trạng thái chuẩn $Qxe: Ô phá hủy (tối đa 50 loại) & Thùng rác (20 món / 24 giờ)
    @State private var destroyQueue: [DestroyQueueItem] = []
    @State private var showTrashBin: Bool = false
    @State private var isPresented: Bool = false
    @State private var isClosing: Bool = false

    private let itemsPerPage = 20

    // Bảng màu 100% chuẩn gốc $hsr / $Qxe từ GameLogic.dll
    private let headerNavy = Color(red: 0.0 / 255.0, green: 64.0 / 255.0, blue: 114.0 / 255.0)        // #004072
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)       // #0698D6
    private let equippedRowBg = Color(red: 217.0 / 255.0, green: 236.0 / 255.0, blue: 255.0 / 255.0)  // #D9ECFF (7 ô trang bị)
    private let rowBg = Color(red: 177.0 / 255.0, green: 223.0 / 255.0, blue: 242.0 / 255.0)          // #B1DFF2 (ô thường)
    private let rowSelectedBg = Color(red: 0.0 / 255.0, green: 96.0 / 255.0, blue: 149.0 / 255.0)     // #006095 (ô đang chọn)
    private let baloMarkedBg = Color(red: 255.0 / 255.0, green: 170.0 / 255.0, blue: 51.0 / 255.0)    // #FFAA33 (đang trong balô)
    private let detailDrawerBg = Color(red: 16.0 / 255.0, green: 92.0 / 255.0, blue: 138.0 / 255.0)  // #105C8A chuẩn xanh đại dương gốc
    private let rowDivider = Color(red: 122.0 / 255.0, green: 186.0 / 255.0, blue: 214.0 / 255.0)
    private let nameTextBlue = Color(red: 14.0 / 255.0, green: 62.0 / 255.0, blue: 102.0 / 255.0)
    private let equipGreen = Color(red: 58.0 / 255.0, green: 218.0 / 255.0, blue: 72.0 / 255.0)
    private let priceYellow = Color(red: 1.0, green: 0.92, blue: 0.22)
    private let destroySlotBg = Color(red: 30.0 / 255.0, green: 92.0 / 255.0, blue: 140.0 / 255.0)    // #1E5C8C
    private let destroyAccent = Color(red: 119.0 / 255.0, green: 207.0 / 255.0, blue: 244.0 / 255.0)  // #77CFF4

    init(mode: QuartermasterShopMode, inventory: PlayerInventoryStore, onClose: @escaping () -> Void) {
        self.mode = mode
        self.inventory = inventory
        self.onClose = onClose
        let initKey: String
        switch mode {
        case .quanTrang: initKey = "giap"
        case .tienSiShop: initKey = "tiensi"
        case .techPartsShop: initKey = "linhkien"
        case .blackMarket: initKey = "bm_hiem"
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
                ("giap", "Giáp"),
                ("nontoc", "Nón\nTóc"),
                ("hotro", "Hỗ\nTrợ"),
                ("sung", "Súng"),
                ("skin", "Skin")
            ]
        case .tienSiShop:
            return [
                ("tiensi", "Tiến sĩ")
            ]
        case .techPartsShop:
            return [
                ("linhkien", "Linh kiện")
            ]
        case .blackMarket:
            return [
                ("bm_hiem", "Hàng\nHiếm"),
                ("bm_ria",  "Rìa\nCN"),
                ("bm_sung", "Súng\n40k/Noel"),
                ("bm_toc", "Tóc\nHiếm"),
                ("bm_skin", "Skin")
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
            // Cửa hàng NPC Tiến sĩ: Búa, Đá may mắn, Bảo hiểm, 5 Đá sao, Đá thiên hà I-VI (VII-X ghép lên), 6 Đá vô cực
            return all.filter {
                $0.isHammer || $0.isLuckStone || $0.isInsurance || $0.isStarStone || ($0.isGalaxyStone && $0.tier <= 6) || $0.isInfinityStone
            }
        }
        if mode == .techPartsShop {
            // Cửa hàng linh kiện NPC Cơ khí lưu động
            return all.filter { $0.isTechWorkshopItem }
        }
        if mode == .blackMarket {
            switch selectedTabKey {
            case "bm_hiem":
                return all.filter { $0.category == "choden" }
            case "bm_ria":
                return all.filter { $0.isTechEdgeGear }
            case "bm_sung":
                let psIds: Set<Int> = [114, 124, 134, 144, 154, 164, 174, 184, 194, 204]
                return all.filter { (635...644).contains($0.id) || (694...703).contains($0.id) || psIds.contains($0.id) }
            case "bm_toc":
                return all.filter { (452...460).contains($0.id) }
            case "bm_skin":
                return all.filter { $0.id == 9600 || $0.isFullBodySkin }
            default:
                return all.filter { $0.category == "choden" }
            }
        }
        if selectedTabKey == "giap" {
            // Tab Giáp chuẩn gốc: Quần (itype 1) + Áo (itype 2)
            let pants = all.filter { $0.category == "quan" && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id) }
            let shirts = all.filter { $0.category == "ao" && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id) }
            return pants + shirts
        }
        if selectedTabKey == "nontoc" {
            // Tab Nón Tóc chuẩn gốc (IMG_9880): 5 Tóc cơ bản đầu tiên -> Nón -> Tóc Ngọc đặc biệt
            let starterHairs = all.filter { $0.category == "toc" && $0.id < 10 && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id) }
            let hats = all.filter { $0.category == "non" && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id) }
            let specialHairs = all.filter { $0.category == "toc" && $0.id >= 10 && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id) }
            return starterHairs + hats + specialHairs
        }
        if selectedTabKey == "hotro" {
            // Tab Hỗ Trợ chuẩn gốc: Balo (itype 4)
            return all.filter { $0.category == "balo" && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id) }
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
        if selectedTabKey == "ngoc" {
            return all.filter {
                $0.isRegularGem && !PlayerInventoryStore.hiddenShopItemIds.contains($0.id)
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
                    .offset(x: isPresented ? 0.0 : -(panelW + 16.0))
                    .animation(.easeOut(duration: 0.22), value: isPresented)

                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismissAnimated()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                rightBagPanel(width: panelW, scale: s)
                    .offset(x: isPresented ? 0.0 : (panelW + 16.0))
                    .animation(.easeOut(duration: 0.22), value: isPresented)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .onAppear {
                if mode == .phaHuy {
                    inventory.pruneExpiredTrash()
                }
                DispatchQueue.main.async {
                    isPresented = true
                }
            }
            .overlay(
                ZStack {
                    if let inputModal = pendingNumberInput {
                        ArmyClassicNumberInputDialog(
                            title: inputModal.title,
                            subtitle: inputModal.subtitle,
                            minVal: inputModal.minVal,
                            maxVal: inputModal.maxVal,
                            initialVal: inputModal.initialVal,
                            scale: s,
                            onSubmit: { val in
                                pendingNumberInput = nil
                                inputModal.onSubmit(val)
                            },
                            onCancel: {
                                pendingNumberInput = nil
                            }
                        )
                    }
                    if let prompt = pendingTextPrompt {
                        ZStack {
                            Color.black.opacity(0.62)
                                .ignoresSafeArea(.all)
                                .onTapGesture { pendingTextPrompt = nil }
                            VStack(spacing: 8.0 * s) {
                                Text(prompt.title)
                                    .font(.system(size: 11.2 * s, weight: .heavy, design: .rounded))
                                    .foregroundColor(priceYellow)
                                TextField(prompt.placeholder, text: $promptInputText)
                                    .font(.system(size: 10.5 * s, weight: .bold))
                                    .foregroundColor(Color.white)
                                    .padding(.horizontal, 10.0 * s)
                                    .padding(.vertical, 7.0 * s)
                                    .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(Color.black.opacity(0.45)))
                                    .overlay(RoundedRectangle(cornerRadius: 6.0 * s).stroke(Color.cyan, lineWidth: 1.2))
                                HStack(spacing: 10.0 * s) {
                                    ClassicDrawerGoldButton(title: "Xác nhận", width: 88.0 * s, height: 26.0 * s, scale: s) {
                                        let text = promptInputText
                                        let p = prompt
                                        pendingTextPrompt = nil
                                        if p.itemId == 647 {
                                            let res = inventory.renamePlayer(to: text, usingEntryId: p.entryId)
                                            if res.ok && inventory.bagEntries.first(where: { $0.id == p.entryId }) == nil {
                                                expandedBagSlotIndex = nil
                                            }
                                            classicAlertMessage = res.message
                                        } else if p.itemId == 501 {
                                            let res = inventory.setExclusiveAnnouncement(text)
                                            classicAlertMessage = res.message
                                        }
                                    }
                                    ClassicDrawerGoldButton(title: "Hủy", width: 70.0 * s, height: 26.0 * s, scale: s) {
                                        pendingTextPrompt = nil
                                    }
                                }
                            }
                            .padding(14.0 * s)
                            .frame(width: 260.0 * s)
                            .background(RoundedRectangle(cornerRadius: 9.0 * s).fill(headerNavy))
                            .overlay(RoundedRectangle(cornerRadius: 9.0 * s).stroke(subBarCyan, lineWidth: 1.6))
                        }
                    }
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

    // MARK: - Left Shop Panel (Kéo lên tự load trang + Khung xổ dọc chuẩn gốc)
    @ViewBuilder
    private func leftShopPanel(width: CGFloat, scale s: CGFloat) -> some View {
        let items = pagedShopItems
        let safePage = max(1, min(currentPage, totalPages))

        VStack(spacing: 0.0) {
            // 1. Header tabs (tự co khít khi >= 4 tab như Giáp · Nón Tóc · Hỗ Trợ · Súng · Skin, không bị ẩn khuất tab)
            let fitWidth = (tabs.count >= 4)
            HStack(spacing: (fitWidth ? 3.0 : 6.0) * s) {
                ForEach(tabs, id: \.key) { tab in
                    let isAct = (selectedTabKey == tab.key)
                    ShopTabPillButton(title: tab.label, isSelected: isAct, scale: s, flexibleWidth: fitWidth) {
                        selectedTabKey = tab.key
                        currentPage = 1
                        expandedShopItemId = nil
                        pullNextArmed = false
                        pullPrevArmed = false
                        lastTopMinY = 0.0
                        pageEnteredAt = Date().timeIntervalSinceReferenceDate
                    }
                }
                if !fitWidth {
                    Spacer(minLength: 0.0)
                }
            }
            .padding(.horizontal, (fitWidth ? 4.0 : 8.0) * s)
            .padding(.vertical, 3.5 * s)
            .frame(height: 35.0 * s)
            .frame(maxWidth: .infinity)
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
                    Text(showTrashBin
                         ? "Vật phẩm đã phá hủy (\(inventory.trashEntries.count)/\(PlayerInventoryStore.maxTrashEntries))"
                         : "Ô phá hủy (\(destroyQueue.count)/50) - bấm để bỏ ra")
                        .font(.system(size: 8.4 * s, weight: .semibold))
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

            // 3. Danh sách vật phẩm + Pull-up/Pull-down tự động chuyển trang (hoặc Ô phá hủy / Thùng rác chuẩn $Qxe)
            if mode == .phaHuy {
                destroyLeftPanelContent(scale: s)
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
                                        withAnimation(.easeOut(duration: 0.16)) {
                                            expandedShopItemId = (expandedShopItemId == item.id) ? nil : item.id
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
                .font(.system(size: 9.9 * s, weight: isSelected ? .bold : .semibold))
                .foregroundColor(isSelected ? Color.white : nameTextBlue)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 2.0 * s)

            // Chuẩn gốc video 00:20–00:24: trên dòng chính hiện giá Xu (giá Ngọc thứ 2 nằm trong khung xổ dọc!)
            priceTagView(amount: item.price, isGem: item.isGem, scale: s)
        }
        .padding(.horizontal, 5.5 * s)
        .frame(height: 27.5 * s)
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
        let qty = max(1, min(quantity, 999))
        let payingGem: Bool
        let unitPrice: Int
        if useAltGem, let altG = item.altGemPrice {
            payingGem = true
            unitPrice = altG
        } else {
            payingGem = item.isGem
            unitPrice = item.price
        }
        let totalCost = unitPrice * qty
        let unitLabel = payingGem ? "ngọc" : "xu"
        pendingConfirm = PendingConfirmModal(
            message: "Bạn mua \(qty) \(item.name) với giá \(PlayerInventoryStore.formatCurrency(totalCost)) \(unitLabel)?",
            confirmTitle: "Đồng ý",
            cancelTitle: "Hủy bỏ",
            isDanger: false,
            onConfirm: {
                let msg = inventory.buy(item, quantity: qty, useAltGem: useAltGem)
                classicAlertMessage = msg
            }
        )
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
                VStack(alignment: .leading, spacing: 2.2 * s) {
                    ForEach(inventory.comparedStatLines(for: item, compareWithEquipped: true)) { statLine in
                        Text(statLine.text)
                            .font(.system(size: 9.7 * s, weight: statLine.tone == .neutral ? .semibold : .bold))
                            .foregroundColor(statCompareColor(for: statLine.tone))
                            .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
                    }
                    Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                        .font(.system(size: 9.4 * s, weight: meetsLv ? .semibold : .bold))
                        .foregroundColor(meetsLv ? Color.white : Color(red: 1.0, green: 0.26, blue: 0.22))
                        .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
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
                    .font(.system(size: 9.3 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.28))
                    .shadow(color: Color.black.opacity(0.45), radius: 0.4, x: 0.0, y: 0.5)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4.0 * s)
            }

            // 4. Hàng nút vàng tabshop0 căn giữa chuẩn gốc (bấm Mua nhiều mở hộp thoại nhập số chuẩn gốc!)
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
                        openBulkBuyDialog(for: item)
                    }
                } else {
                    ClassicDrawerGoldButton(title: "Mua", width: btnW, height: btnH, scale: s) {
                        triggerShopBuy(item: item, quantity: 1, useAltGem: false)
                    }
                    ClassicDrawerGoldButton(title: "Mua\nnhiều", width: btnW, height: btnH, scale: s) {
                        openBulkBuyDialog(for: item)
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
                        dismissAnimated()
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
                                isInBalo: false,
                                isQueuedDestroy: false,
                                isSelected: isExp,
                                scale: s
                            )
                            .onTapGesture {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                withAnimation(.easeOut(duration: 0.16)) {
                                    expandedBagSlotIndex = nil
                                    expandedEquippedSlot = (expandedEquippedSlot == slot.id) ? nil : slot.id
                                }
                            }

                            if isExp {
                                equippedInlineDetailDrawer(slot: slot, item: item, scale: s)
                            }
                        } else {
                            emptySlotRow(isEquippedSlot: true, scale: s)
                        }
                    }

                    // Cố định đúng bagCapacity (mặc định 20) ô hành trang trống sẵn
                    ForEach(0..<inventory.bagCapacity, id: \.self) { slotIdx in
                        if let entry = inventory.bagEntry(at: slotIdx),
                           let item = inventory.itemDef(forId: entry.itemId) {
                            let isExp = (expandedBagSlotIndex == slotIdx)
                            let inBalo = inventory.isEntryInBalo(entry.id)
                            let queued = destroyQueue.contains(where: { $0.bagEntryId == entry.id })
                            bagRow(
                                item: item,
                                quantity: entry.quantity > 1 ? entry.quantity : nil,
                                socketMeta: entry.socketMeta,
                                isEquipped: false,
                                isInBalo: inBalo,
                                isQueuedDestroy: queued,
                                isSelected: isExp,
                                scale: s
                            )
                            .onTapGesture {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                if mode == .phaHuy {
                                    expandedEquippedSlot = nil
                                    expandedBagSlotIndex = nil
                                    handleTapBagItemForDestroy(entry: entry, item: item)
                                } else {
                                    withAnimation(.easeOut(duration: 0.16)) {
                                        expandedEquippedSlot = nil
                                        expandedBagSlotIndex = (expandedBagSlotIndex == slotIdx) ? nil : slotIdx
                                    }
                                }
                            }

                            if isExp && mode != .phaHuy {
                                bagInlineDetailDrawer(entry: entry, item: item, scale: s)
                            }
                        } else {
                            emptySlotRow(isEquippedSlot: false, scale: s)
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
                VStack(alignment: .leading, spacing: 2.2 * s) {
                    ForEach(item.effectiveStatLines(meta: slot.socketMeta), id: \.self) { line in
                        Text(line)
                            .font(.system(size: 9.6 * s, weight: .semibold))
                            .foregroundColor(Color.white)
                            .shadow(color: Color.black.opacity(0.50), radius: 0.4, x: 0.0, y: 0.5)
                    }
                    Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                        .font(.system(size: 9.3 * s, weight: meetsLv ? .semibold : .bold))
                        .foregroundColor(meetsLv ? Color.white : Color(red: 1.0, green: 0.26, blue: 0.22))
                        .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
                    if slot.socketMeta.hasAnyBadge {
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
                    .font(.system(size: 9.2 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.28))
                    .shadow(color: Color.black.opacity(0.45), radius: 0.4, x: 0.0, y: 0.5)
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
                        if msg.contains("đầy") {
                            classicAlertMessage = msg
                        }
                    }
                    Spacer()
                }
                .padding(.top, 1.0 * s)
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
                VStack(alignment: .leading, spacing: 2.2 * s) {
                    ForEach(inventory.comparedStatLines(for: item, meta: entry.socketMeta, compareWithEquipped: true)) { statLine in
                        Text(statLine.text)
                            .font(.system(size: 9.6 * s, weight: statLine.tone == .neutral ? .semibold : .bold))
                            .foregroundColor(statCompareColor(for: statLine.tone))
                            .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
                    }
                    Text("Cấp độ yêu cầu: \(item.requiredLevel)")
                        .font(.system(size: 9.3 * s, weight: meetsLv ? .semibold : .bold))
                        .foregroundColor(meetsLv ? Color.white : Color(red: 1.0, green: 0.26, blue: 0.22))
                        .shadow(color: Color.black.opacity(0.55), radius: 0.5, x: 0.0, y: 0.6)
                    if entry.socketMeta.hasAnyBadge {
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
                    .font(.system(size: 9.2 * s, weight: .semibold))
                    .foregroundColor(Color(red: 1.0, green: 0.92, blue: 0.28))
                    .shadow(color: Color.black.opacity(0.45), radius: 0.4, x: 0.0, y: 0.5)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            let inBalo = inventory.isEntryInBalo(entry.id)
            let canPackBalo = inventory.canPackIntoBalo(entry: entry)

            HStack(spacing: 5.0 * s) {
                Spacer(minLength: 0.0)
                if item.isSocketableEquipment {
                    ClassicDrawerGoldButton(title: "Trang bị", width: 54.0 * s, height: 24.5 * s, scale: s) {
                        if !inventory.meetsLevelRequirement(for: item) {
                            classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để trang bị \(item.name)."
                            return
                        }
                        _ = inventory.equip(entry: entry)
                        expandedBagSlotIndex = nil
                    }
                    if item.itype == 5 && !item.isFullBodySkin {
                        if inBalo {
                            ClassicDrawerGoldButton(title: "Bỏ balô", width: 52.0 * s, height: 24.5 * s, scale: s) {
                                _ = inventory.unpackEntryFromCombatBalo(entryId: entry.id)
                            }
                        } else if canPackBalo {
                            ClassicDrawerGoldButton(title: "Cất balô", width: 54.0 * s, height: 24.5 * s, scale: s) {
                                let res = inventory.packIntoCombatBalo(entry: entry)
                                if !res.ok { classicAlertMessage = res.message }
                            }
                        }
                    }
                } else if item.isLobbyConsumable {
                    ClassicDrawerGoldButton(title: "Sử dụng", width: 58.0 * s, height: 24.5 * s, scale: s) {
                        if !inventory.meetsLevelRequirement(for: item) {
                            classicAlertMessage = "Cần đạt cấp \(item.requiredLevel) để dùng \(item.name)."
                            return
                        }
                        if item.id == 647 {
                            promptInputText = inventory.customPlayerName
                            pendingTextPrompt = (647, entry.id, "ĐỔI TÊN NHÂN VẬT (1-20 KÝ TỰ)", "Nhập tên mới...")
                            return
                        }
                        if item.id == 501 {
                            promptInputText = inventory.exclusiveAnnouncement
                            pendingTextPrompt = (501, entry.id, "THÔNG BÁO ĐỘC QUYỀN (KHÔNG MẤT THẺ)", "Nhập câu thoại hiển thị trên sảnh...")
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
                        ClassicDrawerGoldButton(title: "Cất balô", width: 56.0 * s, height: 24.5 * s, scale: s) {
                            let res = inventory.packIntoCombatBalo(entry: entry)
                            if !res.ok { classicAlertMessage = res.message }
                        }
                    }
                    if inBalo {
                        ClassicDrawerGoldButton(title: "Bỏ balô", width: 54.0 * s, height: 24.5 * s, scale: s) {
                            _ = inventory.unpackEntryFromCombatBalo(entryId: entry.id)
                        }
                    }
                }
                ClassicDrawerGoldButton(title: "Bán", width: 44.0 * s, height: 24.5 * s, scale: s) {
                    triggerBagSell(entry: entry, item: item)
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
    private func emptySlotRow(isEquippedSlot: Bool = false, scale s: CGFloat) -> some View {
        Rectangle()
            .fill(isEquippedSlot ? equippedRowBg : rowBg)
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
        let techLines = meta.techSummaryLines
        VStack(alignment: .leading, spacing: 1.6 * s) {
            ForEach(techLines, id: \.self) { tLine in
                Text(tLine)
                    .font(.system(size: 8.2 * s, weight: .bold))
                    .foregroundColor(Color(red: 0.42, green: 0.96, blue: 0.58))
            }
            if meta.holes > 0 {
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
    }

    @ViewBuilder
    private func bagRow(
        item: ShopItemDef,
        quantity: Int?,
        socketMeta: ItemSocketMeta,
        isEquipped: Bool,
        isInBalo: Bool,
        isQueuedDestroy: Bool,
        isSelected: Bool,
        scale s: CGFloat
    ) -> some View {
        let isGun = (item.itype == 5 && !item.isFullBodySkin)
        let iconColW: CGFloat = (isGun ? 50.0 : 25.0) * s
        let bgColor: Color = {
            if isSelected { return rowSelectedBg }
            if isEquipped { return equippedRowBg }
            if isInBalo { return baloMarkedBg }
            if isQueuedDestroy { return destroyAccent }
            return rowBg
        }()
        let textColor: Color = isSelected ? Color.white : (isInBalo ? Color(red: 0.24, green: 0.10, blue: 0.02) : nameTextBlue)

        ZStack(alignment: .bottomTrailing) {
            HStack(spacing: 5.5 * s) {
                ZStack(alignment: .bottomTrailing) {
                    AuthenticScaledItemIcon(iconId: item.iconId, isGun: isGun, scale: s, gauntletMask: socketMeta.infinityStoneBitmask)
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

                if socketMeta.hasAnyBadge {
                    SocketPipsRow(meta: socketMeta, scale: s)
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
                .font(.system(size: 9.6 * s, weight: .heavy))
                .foregroundColor(priceYellow)
                .shadow(color: Color.black, radius: 0.35, x: 0.7, y: 0.7)
                .shadow(color: Color.black.opacity(0.85), radius: 0.35, x: -0.5, y: -0.5)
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

    // MARK: - Authentic $Qxe Left Panel: Ô Phá Hủy (50 loại) & Thùng Rác (20 món / 24h)

    @ViewBuilder
    private func destroyLeftPanelContent(scale s: CGFloat) -> some View {
        VStack(spacing: 0.0) {
            if showTrashBin {
                if inventory.trashEntries.isEmpty {
                    VStack(spacing: 6.0 * s) {
                        Spacer()
                        Text("Thùng rác trống.")
                            .font(.system(size: 9.6 * s, weight: .bold))
                            .foregroundColor(Color.white.opacity(0.88))
                        Text("Vật phẩm tự xóa sau 24 giờ (tối đa 20 món).")
                            .font(.system(size: 7.8 * s))
                            .foregroundColor(destroyAccent.opacity(0.90))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 10.0 * s)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(destroySlotBg)
                } else {
                    ScrollView(.vertical, showsIndicators: true) {
                        LazyVStack(spacing: 0.0) {
                            ForEach(inventory.trashEntries) { tEntry in
                                if let item = inventory.itemDef(forId: tEntry.itemId) {
                                    let isGun = (item.itype == 5 && !item.isFullBodySkin)
                                    let iconColW: CGFloat = (isGun ? 46.0 : 24.0) * s
                                    HStack(spacing: 5.0 * s) {
                                        AuthenticScaledItemIcon(iconId: item.iconId, isGun: isGun, scale: s, gauntletMask: tEntry.socketMeta.infinityStoneBitmask)
                                            .frame(width: iconColW, height: 22.0 * s)
                                        Text(tEntry.quantity > 1 ? "\(item.name) x\(tEntry.quantity)" : item.name)
                                            .font(.system(size: 8.8 * s, weight: .semibold))
                                            .foregroundColor(Color.white)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.75)
                                        Spacer(minLength: 2.0 * s)
                                        priceTagView(amount: PlayerInventoryStore.trashRestoreGemCost, isGem: true, scale: s)
                                    }
                                    .padding(.horizontal, 6.0 * s)
                                    .frame(height: 27.0 * s)
                                    .background(destroySlotBg)
                                    .overlay(VStack { Spacer(); Rectangle().fill(destroyAccent.opacity(0.28)).frame(height: 0.65) })
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        let impact = UIImpactFeedbackGenerator(style: .light)
                                        impact.impactOccurred()
                                        pendingConfirm = PendingConfirmModal(
                                            message: "Nhận lại \(item.name) x\(tEntry.quantity) với \(PlayerInventoryStore.trashRestoreGemCost) ngọc?",
                                            confirmTitle: "Nhận lại",
                                            cancelTitle: "Hủy",
                                            isDanger: false,
                                            onConfirm: {
                                                let res = inventory.restoreFromTrash(trashId: tEntry.id)
                                                classicAlertMessage = res.message
                                            }
                                        )
                                    }
                                }
                            }
                        }
                    }
                    .background(destroySlotBg)
                }

                HStack(spacing: 6.0 * s) {
                    Spacer()
                    ClassicDrawerGoldButton(title: "Quay lại", width: 72.0 * s, height: 24.0 * s, scale: s) {
                        showTrashBin = false
                    }
                    Spacer()
                }
                .padding(.vertical, 5.0 * s)
                .background(headerNavy.opacity(0.92))
            } else {
                if destroyQueue.isEmpty {
                    VStack(spacing: 6.0 * s) {
                        Spacer()
                        Text("PHÁ HỦY VẬT PHẨM")
                            .font(.system(size: 10.0 * s, weight: .bold))
                            .foregroundColor(destroyAccent)
                        Text("Bấm vật phẩm ở hành trang để thêm vào ô phá hủy.")
                            .font(.system(size: 8.2 * s))
                            .foregroundColor(Color.white.opacity(0.86))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal, 12.0 * s)
                        Spacer()
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(destroySlotBg)
                } else {
                    ScrollView(.vertical, showsIndicators: true) {
                        LazyVStack(spacing: 0.0) {
                            ForEach(destroyQueue) { qItem in
                                if let item = inventory.itemDef(forId: qItem.itemId) {
                                    let isGun = (item.itype == 5 && !item.isFullBodySkin)
                                    let iconColW: CGFloat = (isGun ? 46.0 : 24.0) * s
                                    HStack(spacing: 5.0 * s) {
                                        AuthenticScaledItemIcon(iconId: item.iconId, isGun: isGun, scale: s)
                                            .frame(width: iconColW, height: 22.0 * s)
                                        Text(item.name)
                                            .font(.system(size: 8.9 * s, weight: .semibold))
                                            .foregroundColor(Color.white)
                                            .lineLimit(1)
                                            .minimumScaleFactor(0.75)
                                        Spacer(minLength: 2.0 * s)
                                        if qItem.quantity > 1 {
                                            Text("x\(qItem.quantity)")
                                                .font(.system(size: 8.4 * s, weight: .bold))
                                                .foregroundColor(priceYellow)
                                        }
                                        Image(systemName: "xmark.circle.fill")
                                            .font(.system(size: 10.0 * s))
                                            .foregroundColor(destroyAccent.opacity(0.85))
                                    }
                                    .padding(.horizontal, 6.0 * s)
                                    .frame(height: 27.0 * s)
                                    .background(destroySlotBg)
                                    .overlay(VStack { Spacer(); Rectangle().fill(destroyAccent.opacity(0.28)).frame(height: 0.65) })
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        let impact = UIImpactFeedbackGenerator(style: .light)
                                        impact.impactOccurred()
                                        destroyQueue.removeAll(where: { $0.bagEntryId == qItem.bagEntryId })
                                    }
                                }
                            }
                        }
                    }
                    .background(destroySlotBg)
                }

                // Thanh nút thao tác $Qxe: Phá hủy / Bỏ hết / Thùng rác
                HStack(spacing: 4.5 * s) {
                    ClassicDrawerGoldButton(title: "Phá hủy", width: 58.0 * s, height: 24.0 * s, scale: s, isDanger: true) {
                        confirmDestroyQueue()
                    }
                    ClassicDrawerGoldButton(title: "Bỏ hết", width: 52.0 * s, height: 24.0 * s, scale: s) {
                        destroyQueue.removeAll()
                    }
                    ClassicDrawerGoldButton(title: "Thùng rác", width: 64.0 * s, height: 24.0 * s, scale: s) {
                        inventory.pruneExpiredTrash()
                        showTrashBin = true
                    }
                }
                .padding(.vertical, 5.0 * s)
                .frame(maxWidth: .infinity)
                .background(headerNavy.opacity(0.92))
            }
        }
    }

    private func handleTapBagItemForDestroy(entry: BagItemEntry, item: ShopItemDef) {
        if showTrashBin {
            showTrashBin = false
        }
        if inventory.isEntryInBalo(entry.id) {
            classicAlertMessage = "Vật phẩm đã cất vào balô, bỏ ra khỏi balô rồi mới phá hủy được."
            return
        }
        if !entry.socketedGemIds.isEmpty {
            classicAlertMessage = "Cần tháo hết ngọc ở NPC Tiến sĩ trước khi phá hủy \(item.name)."
            return
        }
        let alreadyQueued = destroyQueue.first(where: { $0.bagEntryId == entry.id })?.quantity ?? 0
        let remaining = entry.quantity - alreadyQueued
        if remaining <= 0 {
            classicAlertMessage = "\(item.name) đã nằm hết trong ô phá hủy."
            return
        }
        if alreadyQueued == 0 && destroyQueue.count >= 50 {
            classicAlertMessage = "Mỗi lần phá hủy tối đa 50 loại vật phẩm."
            return
        }
        if remaining > 1 {
            pendingNumberInput = PendingNumberInputModal(
                title: "Phá hủy bao nhiêu \(item.name)? (1 - \(remaining))",
                subtitle: "",
                minVal: 1,
                maxVal: remaining,
                initialVal: nil,
                onSubmit: { qty in
                    addEntryToDestroyQueue(entry: entry, qty: qty)
                }
            )
        } else {
            addEntryToDestroyQueue(entry: entry, qty: 1)
        }
    }

    private func addEntryToDestroyQueue(entry: BagItemEntry, qty: Int) {
        if let idx = destroyQueue.firstIndex(where: { $0.bagEntryId == entry.id }) {
            destroyQueue[idx].quantity = min(entry.quantity, destroyQueue[idx].quantity + qty)
        } else {
            destroyQueue.append(DestroyQueueItem(bagEntryId: entry.id, itemId: entry.itemId, quantity: min(entry.quantity, qty)))
        }
    }

    private func confirmDestroyQueue() {
        guard !destroyQueue.isEmpty else {
            classicAlertMessage = "Chưa có vật phẩm nào trong ô phá hủy. Bấm vật phẩm ở hành trang để thêm."
            return
        }
        let names = destroyQueue.prefix(3).compactMap { q -> String? in
            guard let nm = inventory.itemDef(forId: q.itemId)?.name else { return nil }
            return q.quantity > 1 ? "\(nm) x\(q.quantity)" : nm
        }
        var summary = names.joined(separator: ", ")
        if destroyQueue.count > 3 {
            summary += ", ... (\(destroyQueue.count) loại)"
        }
        let batch = destroyQueue.map { (entryId: $0.bagEntryId, quantity: $0.quantity) }
        pendingConfirm = PendingConfirmModal(
            message: "Phá hủy vĩnh viễn: \(summary)?\nVật phẩm bị xóa khỏi hành trang, có thể nhận lại ở Thùng rác trong 24 giờ.",
            confirmTitle: "Phá hủy",
            cancelTitle: "Hủy",
            isDanger: true,
            onConfirm: {
                let res = inventory.destroyBatch(batch)
                if res.ok {
                    destroyQueue.removeAll()
                }
                classicAlertMessage = res.message
            }
        )
    }

    private func openBulkBuyDialog(for item: ShopItemDef) {
        let maxBuy = item.stackable ? 999 : 99
        pendingNumberInput = PendingNumberInputModal(
            title: "Nhập số lượng muốn mua (1 - \(maxBuy)):",
            subtitle: "",
            minVal: 1,
            maxVal: maxBuy,
            initialVal: nil,
            onSubmit: { qty in
                triggerShopBuy(item: item, quantity: qty, useAltGem: false)
            }
        )
    }

    private func dismissAnimated() {
        guard !isClosing else { return }
        isClosing = true
        isPresented = false
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) {
            onClose()
        }
    }

    private func triggerBagSell(entry: BagItemEntry, item: ShopItemDef) {
        if inventory.isEntryInBalo(entry.id) {
            classicAlertMessage = "Vật phẩm đã cất vào balô, bỏ ra khỏi balô rồi mới bán được."
            return
        }
        if item.isInfinityStone {
            classicAlertMessage = "\(item.name) không thể bán hoặc giao dịch."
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
}

func statCompareColor(for tone: StatCompareTone) -> Color {
    switch tone {
    case .positive: return Color(red: 0.24, green: 1.0, blue: 0.40)
    case .negative: return Color(red: 1.0, green: 0.28, blue: 0.24)
    case .neutral: return Color.white
    }
}

struct ShopTabPillButton: View {
    let title: String
    let isSelected: Bool
    let scale: CGFloat
    var flexibleWidth: Bool = false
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
                } else {
                    RoundedRectangle(cornerRadius: 5.0 * scale)
                        .fill(isSelected ? Color.orange : Color.yellow)
                }

                Text(title)
                    .font(.system(size: (flexibleWidth ? 7.9 : 8.4) * scale, weight: .bold))
                    .foregroundColor(Color(red: 0.22, green: 0.08, blue: 0.01))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .minimumScaleFactor(0.68)
                    .padding(.horizontal, 2.5 * scale)
            }
            .frame(maxWidth: flexibleWidth ? .infinity : w)
            .frame(height: h)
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
    @State private var classicAlertMessage: String? = nil
    @State private var isPresented: Bool = false
    @State private var isClosing: Bool = false

    private let headerNavy = Color(red: 0.0 / 255.0, green: 64.0 / 255.0, blue: 114.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let rowBg = Color(red: 177.0 / 255.0, green: 223.0 / 255.0, blue: 242.0 / 255.0)
    private let rowSelectedBg = Color(red: 0.0 / 255.0, green: 96.0 / 255.0, blue: 149.0 / 255.0)
    private let detailDrawerBg = Color(red: 76.0 / 255.0, green: 117.0 / 255.0, blue: 150.0 / 255.0)
    private let rowDivider = Color(red: 122.0 / 255.0, green: 186.0 / 255.0, blue: 214.0 / 255.0)
    private let nameTextBlue = Color(red: 14.0 / 255.0, green: 62.0 / 255.0, blue: 102.0 / 255.0)
    private let priceYellow = Color(red: 1.0, green: 0.92, blue: 0.22)

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let panelW = min(max(proxy.size.width * 0.276, 198.0 * s), 238.0 * s)

            ZStack {
                // Vùng bố cục chính: chỉ 1 bảng bên trái trượt từ mép trái, chạm vùng trống bên phải để đóng
                HStack(spacing: 0.0) {
                    leftPotentialPanel(width: panelW, scale: s)
                        .offset(x: isPresented ? 0.0 : -(panelW + 16.0))
                        .animation(.easeOut(duration: 0.22), value: isPresented)

                    Color.clear
                        .contentShape(Rectangle())
                        .onTapGesture {
                            dismissAnimated()
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }

                if let targetIdx = inputDialogStatIndex,
                   targetIdx < PlayerInventoryStore.potentialSpecs.count {
                    let spec = PlayerInventoryStore.potentialSpecs[targetIdx]
                    let maxPts = max(1, inventory.potentialPoints)
                    ArmyClassicNumberInputDialog(
                        title: "Nhập số điểm muốn cộng (1 - \(maxPts)):",
                        subtitle: "",
                        minVal: 1,
                        maxVal: maxPts,
                        initialVal: nil,
                        scale: s,
                        onSubmit: { amount in
                            inputDialogStatIndex = nil
                            let res = inventory.allocatePotential(statIndex: targetIdx, amount: amount)
                            if inventory.potentialPoints <= 0 {
                                selectedStatIndex = nil
                            }
                            if !res.ok {
                                classicAlertMessage = res.message
                            }
                        },
                        onCancel: {
                            inputDialogStatIndex = nil
                        }
                    )
                }

                if let alertMsg = classicAlertMessage {
                    ArmyClassicAlertDialog(message: alertMsg, scale: s) {
                        classicAlertMessage = nil
                    }
                }
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .onAppear {
                DispatchQueue.main.async {
                    isPresented = true
                }
            }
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
                        dismissAnimated()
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
                    classicAlertMessage = res.message
                }
            }

            ClassicDrawerGoldButton(title: "Nhập số", width: 62.0 * s, height: 25.0 * s, scale: s) {
                guard inventory.potentialPoints > 0 else {
                    selectedStatIndex = nil
                    classicAlertMessage = "Bạn hãy tiếp tục chiến đấu để có thêm điểm tiềm năng."
                    return
                }
                inputDialogStatIndex = statIndex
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

    private func handleStatRowTap(statIndex: Int) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        if inventory.potentialPoints <= 0 {
            selectedStatIndex = nil
            classicAlertMessage = "Bạn hãy tiếp tục chiến đấu để có thêm điểm tiềm năng."
            return
        }
        withAnimation(.easeOut(duration: 0.16)) {
            if selectedStatIndex == statIndex {
                selectedStatIndex = nil
            } else {
                selectedStatIndex = statIndex
            }
        }
    }
}
