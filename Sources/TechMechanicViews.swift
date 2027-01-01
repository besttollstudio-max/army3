import SwiftUI
import UIKit

enum TechMechanicTab: String, CaseIterable, Equatable, Identifiable {
    case nangCap = "nangcap"
    case vuotBac = "vuotbac"
    case chuyenHoa = "chuyenhoa"
    case tangCuong = "tangcuong"
    case cayGen = "caygen"
    case nanoHoa = "nanohoa"

    var id: String { rawValue }

    var tabLabel: String {
        switch self {
        case .nangCap: return "Nâng\ncấp"
        case .vuotBac: return "Vượt\nbậc"
        case .chuyenHoa: return "Chuyển\nhóa"
        case .tangCuong: return "Tăng\ncường"
        case .cayGen: return "Cấy\nGen"
        case .nanoHoa: return "Nano\nhóa"
        }
    }

    var headerTitle: String {
        switch self {
        case .nangCap: return "CÔNG NGHỆ NÂNG CẤP"
        case .vuotBac: return "VƯỢT BẬC CÔNG NGHỆ"
        case .chuyenHoa: return "CHUYỂN HÓA CÔNG NGHỆ"
        case .tangCuong: return "TĂNG CƯỜNG TRANG BỊ"
        case .cayGen: return "CẤY GEN CÔNG NGHỆ"
        case .nanoHoa: return "NANO HÓA TRANG BỊ"
        }
    }
}

/// Xưởng NPC Cơ khí lưu động (Cổng Khu công nghệ) chuẩn cơ chế GameLogic.dll:
/// Công nghệ nâng cấp (+0..+15) · Vượt bậc công nghệ (Đồ cấp V + 2 phôi +0 + Đá CN -> Đồ Công Nghệ) · Chuyển hóa · Tăng cường S..I · Cấy Gen.
struct TechMechanicWorkshopView: View {
    @ObservedObject var inventory: PlayerInventoryStore
    @State private var activeTab: TechMechanicTab
    let onClose: () -> Void

    @State private var selectedEquip: EquipmentRef? = nil
    @State private var useTechStone: Bool = false
    @State private var useProtectCircuit: Bool = false

    @State private var evoBaseEquip: EquipmentRef? = nil
    @State private var evoDonor1Id: UUID? = nil
    @State private var evoDonor2Id: UUID? = nil

    @State private var transferSource: EquipmentRef? = nil
    @State private var transferTarget: EquipmentRef? = nil

    @State private var enhanceEquip: EquipmentRef? = nil
    @State private var useSuperStone: Bool = false

    @State private var genEquip: EquipmentRef? = nil
    @State private var nanoEquip: EquipmentRef? = nil
    @State private var useNanoStone: Bool = false

    @State private var classicAlertMessage: String? = nil
    @State private var isPresented: Bool = false
    @State private var isClosing: Bool = false

    private let headerNavy = Color(red: 0.0 / 255.0, green: 64.0 / 255.0, blue: 114.0 / 255.0)
    private let subBarCyan = Color(red: 6.0 / 255.0, green: 152.0 / 255.0, blue: 214.0 / 255.0)
    private let equippedRowBg = Color(red: 217.0 / 255.0, green: 236.0 / 255.0, blue: 255.0 / 255.0)
    private let rowBg = Color(red: 177.0 / 255.0, green: 223.0 / 255.0, blue: 242.0 / 255.0)
    private let rowSelectedBg = Color(red: 0.0 / 255.0, green: 96.0 / 255.0, blue: 149.0 / 255.0)
    private let workshopBg = Color(red: 14.0 / 255.0, green: 52.0 / 255.0, blue: 80.0 / 255.0)
    private let slotCardBg = Color(red: 27.0 / 255.0, green: 79.0 / 255.0, blue: 114.0 / 255.0)
    private let rowDivider = Color(red: 122.0 / 255.0, green: 186.0 / 255.0, blue: 214.0 / 255.0)
    private let nameTextBlue = Color(red: 14.0 / 255.0, green: 62.0 / 255.0, blue: 102.0 / 255.0)
    private let equipGreen = Color(red: 58.0 / 255.0, green: 218.0 / 255.0, blue: 72.0 / 255.0)
    private let priceYellow = Color(red: 1.0, green: 0.92, blue: 0.22)

    init(initialTab: TechMechanicTab, inventory: PlayerInventoryStore, onClose: @escaping () -> Void) {
        self.inventory = inventory
        self.onClose = onClose
        _activeTab = State(initialValue: initialTab)
    }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let leftW = min(max(proxy.size.width * 0.355, 248.0 * s), 312.0 * s)
            let rightW = min(max(proxy.size.width * 0.285, 200.0 * s), 246.0 * s)

            HStack(spacing: 0.0) {
                leftWorkshopPanel(width: leftW, scale: s)
                    .offset(x: isPresented ? 0.0 : -(leftW + 16.0))
                    .animation(.easeOut(duration: 0.22), value: isPresented)

                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { dismissAnimated() }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                rightInventoryPickerPanel(width: rightW, scale: s)
                    .offset(x: isPresented ? 0.0 : (rightW + 16.0))
                    .animation(.easeOut(duration: 0.22), value: isPresented)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .onAppear {
                DispatchQueue.main.async { isPresented = true }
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
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.20) { onClose() }
    }

    @ViewBuilder
    private func leftWorkshopPanel(width: CGFloat, scale s: CGFloat) -> some View {
        VStack(spacing: 0.0) {
            HStack(spacing: 2.0 * s) {
                ForEach(TechMechanicTab.allCases) { tab in
                    ShopTabPillButton(title: tab.tabLabel, isSelected: activeTab == tab, scale: s, flexibleWidth: true) {
                        activeTab = tab
                        clearSelections()
                    }
                }
            }
            .padding(.horizontal, 4.0 * s)
            .padding(.top, 3.0 * s)
            .frame(height: 35.0 * s)
            .frame(maxWidth: .infinity)
            .background(headerNavy)

            HStack {
                Text(activeTab.headerTitle)
                    .font(.system(size: 8.6 * s, weight: .heavy))
                    .foregroundColor(Color.white)
                Spacer()
                Button(action: { clearSelections() }) {
                    Text("Làm mới")
                        .font(.system(size: 7.4 * s, weight: .bold))
                        .foregroundColor(priceYellow)
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 8.0 * s)
            .frame(height: 20.0 * s)
            .background(subBarCyan)

            ScrollView(.vertical, showsIndicators: false) {
                VStack(spacing: 7.0 * s) {
                    switch activeTab {
                    case .nangCap: upgradeTabContent(scale: s)
                    case .vuotBac: evolutionTabContent(scale: s)
                    case .chuyenHoa: transferTabContent(scale: s)
                    case .tangCuong: enhanceTabContent(scale: s)
                    case .cayGen: geneTabContent(scale: s)
                    case .nanoHoa: nanoTabContent(scale: s)
                    }
                }
                .padding(.horizontal, 8.0 * s)
                .padding(.vertical, 8.0 * s)
            }
            .background(workshopBg)

            HStack(spacing: 5.0 * s) {
                Text("Xu: \(PlayerInventoryStore.formatCurrency(inventory.xu))")
                    .font(.system(size: 7.6 * s, weight: .bold))
                    .foregroundColor(priceYellow)
                    .lineLimit(1)
                Text("· Ngọc: \(PlayerInventoryStore.formatCurrency(inventory.ngoc))")
                    .font(.system(size: 7.6 * s, weight: .bold))
                    .foregroundColor(Color(red: 0.48, green: 0.96, blue: 1.0))
                    .lineLimit(1)
                Spacer(minLength: 2.0)
                Button(action: { dismissAnimated() }) {
                    Text("Đóng")
                        .font(.system(size: 8.0 * s, weight: .heavy))
                        .foregroundColor(Color.white)
                        .padding(.horizontal, 7.0 * s)
                        .padding(.vertical, 3.0 * s)
                        .background(RoundedRectangle(cornerRadius: 4.0 * s).fill(Color.black.opacity(0.35)))
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 7.0 * s)
            .frame(height: 24.0 * s)
            .background(headerNavy)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .overlay(Rectangle().stroke(headerNavy, lineWidth: 1.2))
        .shadow(color: Color.black.opacity(0.45), radius: 7.0 * s, x: 2.0, y: 0.0)
    }

    @ViewBuilder
    private func upgradeTabContent(scale s: CGFloat) -> some View {
        let eqDef = selectedEquip.flatMap { inventory.itemDef(for: $0) }
        let meta = selectedEquip.map { inventory.socketMeta(for: $0) } ?? .empty
        let curLv = meta.techLevel
        let req = inventory.techUpgradeRequirements(currentLevel: curLv)
        let ownEnergy = inventory.quantityOfItemInBag(489)
        let ownChip = inventory.quantityOfItemInBag(487)
        let ownStone = inventory.quantityOfItemInBag(486)
        let ownCircuit = inventory.quantityOfItemInBag(488)
        let finalRate = min(100.0, req.baseRate * (useTechStone && ownStone > 0 ? 1.2 : 1.0))
        let rateText = PlayerInventoryStore.formatRatePct(finalRate)

        HStack(spacing: 8.0 * s) {
            slotBox(title: "Trang bị", item: eqDef, meta: eqDef != nil ? meta : nil, scale: s) { selectedEquip = nil }
            VStack(alignment: .leading, spacing: 3.0 * s) {
                if let def = eqDef {
                    Text("\(def.name) +\(curLv)")
                        .font(.system(size: 8.6 * s, weight: .heavy))
                        .foregroundColor(Color.white)
                        .lineLimit(2)
                    if curLv >= 15 {
                        Text("Đã đạt cấp tối đa +15!")
                            .font(.system(size: 7.6 * s, weight: .bold))
                            .foregroundColor(equipGreen)
                    } else {
                        Text("Nâng +\(curLv) → +\(curLv + 1) · Tỉ lệ \(rateText)")
                            .font(.system(size: 7.6 * s, weight: .bold))
                            .foregroundColor(priceYellow)
                        Text("Phí: \(PlayerInventoryStore.formatCurrency(req.xuCost)) xu · +\((curLv + 1) * 5)% chỉ số")
                            .font(.system(size: 7.0 * s, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.86))
                    }
                } else {
                    Text("Chọn trang bị ở hành trang bên phải để nâng cấp công nghệ (+0 → +15).")
                        .font(.system(size: 7.4 * s, weight: .semibold))
                        .foregroundColor(Color.white.opacity(0.85))
                }
            }
            Spacer(minLength: 0.0)
        }
        .padding(7.0 * s)
        .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(slotCardBg))

        if eqDef != nil && curLv < 15 {
            VStack(alignment: .leading, spacing: 4.0 * s) {
                Text("Nguyên liệu bắt buộc:")
                    .font(.system(size: 7.4 * s, weight: .heavy))
                    .foregroundColor(priceYellow)
                HStack(spacing: 8.0 * s) {
                    materialBadge(itemId: 489, label: "Năng lượng", need: req.energyNeed, own: ownEnergy, scale: s)
                    materialBadge(itemId: 487, label: "Chip dẫn", need: req.chipNeed, own: ownChip, scale: s)
                }

                Text("Hỗ trợ tùy chọn (bấm để bật/tắt):")
                    .font(.system(size: 7.4 * s, weight: .heavy))
                    .foregroundColor(Color(red: 0.62, green: 0.92, blue: 1.0))
                    .padding(.top, 2.0 * s)
                HStack(spacing: 6.0 * s) {
                    optionalTogglePill(itemId: 486, title: "Đá CN (×1.2)", own: ownStone, isOn: useTechStone && ownStone > 0, scale: s) {
                        if ownStone > 0 { useTechStone.toggle() }
                    }
                    optionalTogglePill(itemId: 488, title: "Mạch bảo vệ", own: ownCircuit, isOn: useProtectCircuit && ownCircuit > 0, scale: s) {
                        if ownCircuit > 0 { useProtectCircuit.toggle() }
                    }
                }
            }
            .padding(7.0 * s)
            .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(slotCardBg))

            ClassicDrawerGoldButton(title: "Nâng cấp +\(curLv + 1)", width: 112.0 * s, height: 27.0 * s, scale: s) {
                guard let target = selectedEquip else { return }
                let res = inventory.techUpgrade(
                    target: target,
                    useTechStone: useTechStone && ownStone > 0,
                    useProtectCircuit: useProtectCircuit && ownCircuit > 0
                )
                classicAlertMessage = res.message
            }
        }
    }

    @ViewBuilder
    private func evolutionTabContent(scale s: CGFloat) -> some View {
        let baseDef = evoBaseEquip.flatMap { inventory.itemDef(for: $0) }
        let baseMeta = evoBaseEquip.map { inventory.socketMeta(for: $0) } ?? .empty
        let d1Def = evoDonor1Id.flatMap { eid in inventory.bagEntries.first(where: { $0.id == eid }).flatMap { inventory.itemDef(forId: $0.itemId) } }
        let d2Def = evoDonor2Id.flatMap { eid in inventory.bagEntries.first(where: { $0.id == eid }).flatMap { inventory.itemDef(forId: $0.itemId) } }
        let ownStone = inventory.quantityOfItemInBag(486)
        let previewOut: ShopItemDef? = {
            guard let d1 = d1Def else { return nil }
            return inventory.techEvolutionOutput(donorItem: d1)
        }()

        VStack(alignment: .leading, spacing: 5.0 * s) {
            Text("Đồ gốc cấp V + 2 phôi cùng loại (+0, chưa ngọc) + 3 Đá CN + 500.000 xu → Đồ Công Nghệ (tỉ lệ 25%; xịt giữ nguyên Đồ gốc, mất 2 phôi + nguyên liệu).")
                .font(.system(size: 7.0 * s, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.90))

            HStack(spacing: 5.0 * s) {
                slotBox(title: "Đồ gốc V", item: baseDef, meta: baseDef != nil ? baseMeta : nil, scale: s) { evoBaseEquip = nil }
                slotBox(title: "Phôi 1", item: d1Def, meta: nil, scale: s) { evoDonor1Id = nil }
                slotBox(title: "Phôi 2", item: d2Def, meta: nil, scale: s) { evoDonor2Id = nil }
            }

            HStack(spacing: 6.0 * s) {
                materialBadge(itemId: 486, label: "Đá CN", need: 3, own: ownStone, scale: s)
                Spacer(minLength: 4.0)
                if let out = previewOut {
                    HStack(spacing: 4.0 * s) {
                        Text("→")
                            .font(.system(size: 10.0 * s, weight: .heavy))
                            .foregroundColor(equipGreen)
                        AuthenticScaledItemIcon(iconId: out.iconId, isGun: false, scale: s * 0.85)
                        Text(out.name)
                            .font(.system(size: 7.4 * s, weight: .heavy))
                            .foregroundColor(equipGreen)
                            .lineLimit(2)
                    }
                } else {
                    Text("Hỗ trợ: DELTA & SAS (4 món)\nSWAT (Quần, Áo, Balo)")
                        .font(.system(size: 6.8 * s, weight: .semibold))
                        .foregroundColor(priceYellow)
                }
            }
        }
        .padding(7.0 * s)
        .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(slotCardBg))

        ClassicDrawerGoldButton(title: "Vượt bậc công nghệ", width: 138.0 * s, height: 27.0 * s, scale: s) {
            guard let base = evoBaseEquip, let d1 = evoDonor1Id, let d2 = evoDonor2Id else {
                classicAlertMessage = "Hãy chọn đủ Đồ gốc cấp V (ô 1) và 2 món Phôi cấp V +0 chưa khảm ngọc (ô 2 & 3)."
                return
            }
            let res = inventory.techEvolveToTechGear(baseTarget: base, donor1EntryId: d1, donor2EntryId: d2)
            if res.ok {
                evoBaseEquip = nil
                evoDonor1Id = nil
                evoDonor2Id = nil
            }
            classicAlertMessage = res.message
        }
    }

    @ViewBuilder
    private func transferTabContent(scale s: CGFloat) -> some View {
        let srcDef = transferSource.flatMap { inventory.itemDef(for: $0) }
        let srcMeta = transferSource.map { inventory.socketMeta(for: $0) } ?? .empty
        let dstDef = transferTarget.flatMap { inventory.itemDef(for: $0) }
        let dstMeta = transferTarget.map { inventory.socketMeta(for: $0) } ?? .empty
        let needsHighChip = (srcDef?.isTechGear == true || dstDef?.isTechGear == true)
        let chipId = needsHighChip ? 526 : 494
        let ownChip = inventory.quantityOfItemInBag(chipId)

        VStack(alignment: .leading, spacing: 5.0 * s) {
            Text("Chuyển cấp nâng cấp (+) sang món cùng loại có cấp bằng hoặc cao hơn. Món cũ về +0.")
                .font(.system(size: 7.0 * s, weight: .semibold))
                .foregroundColor(Color.white.opacity(0.90))

            HStack(spacing: 8.0 * s) {
                slotBox(title: "Đồ nguồn (+)", item: srcDef, meta: srcDef != nil ? srcMeta : nil, scale: s) { transferSource = nil }
                Text("→")
                    .font(.system(size: 13.0 * s, weight: .heavy))
                    .foregroundColor(priceYellow)
                slotBox(title: "Đồ nhận", item: dstDef, meta: dstDef != nil ? dstMeta : nil, scale: s) { transferTarget = nil }
            }

            materialBadge(itemId: chipId, label: needsHighChip ? "Chip chuyển đổi cao cấp" : "Chip chuyển đổi", need: 1, own: ownChip, scale: s)
        }
        .padding(7.0 * s)
        .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(slotCardBg))

        ClassicDrawerGoldButton(title: "Chuyển hóa", width: 108.0 * s, height: 27.0 * s, scale: s) {
            guard let src = transferSource, let dst = transferTarget else {
                classicAlertMessage = "Chọn trang bị nguồn (có cấp +) và trang bị đích cùng loại."
                return
            }
            let res = inventory.techTransferLevel(from: src, to: dst)
            if res.ok {
                transferSource = nil
                transferTarget = nil
            }
            classicAlertMessage = res.message
        }
    }

    @ViewBuilder
    private func enhanceTabContent(scale s: CGFloat) -> some View {
        let eqDef = enhanceEquip.flatMap { inventory.itemDef(for: $0) }
        let meta = enhanceEquip.map { inventory.socketMeta(for: $0) } ?? .empty
        let ownTemplate = inventory.quantityOfItemInBag(578)
        let ownSuper = inventory.quantityOfItemInBag(579)
        let rate: Double = 30.0 * (useSuperStone && ownSuper > 0 ? 1.2 : 1.0)
        let rateText = PlayerInventoryStore.formatRatePct(rate)

        VStack(alignment: .leading, spacing: 5.0 * s) {
            HStack(spacing: 8.0 * s) {
                slotBox(title: "Quần/Áo/Nón/Balo", item: eqDef, meta: eqDef != nil ? meta : nil, scale: s) { enhanceEquip = nil }
                VStack(alignment: .leading, spacing: 3.0 * s) {
                    if let def = eqDef {
                        Text(def.name)
                            .font(.system(size: 8.4 * s, weight: .heavy))
                            .foregroundColor(Color.white)
                        Text(meta.enhanceRank.isEmpty ? "Chưa tăng cường" : "Bậc hiện tại: \(meta.enhanceRank) (+\(meta.enhanceBonusPct)% gốc)")
                            .font(.system(size: 7.4 * s, weight: .bold))
                            .foregroundColor(meta.enhanceRank.isEmpty ? Color.white.opacity(0.75) : equipGreen)
                        Text("Tỉ lệ: \(rateText) · Phí 100.000 xu (bậc S cực hiếm 2%)")
                            .font(.system(size: 7.0 * s, weight: .semibold))
                            .foregroundColor(priceYellow)
                    } else {
                        Text("Chọn Quần, Áo, Nón hoặc Balo bên phải để quay bậc Tăng cường (S cao nhất +15% chỉ số gốc).")
                            .font(.system(size: 7.2 * s, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.86))
                    }
                }
                Spacer(minLength: 0.0)
            }

            HStack(spacing: 8.0 * s) {
                materialBadge(itemId: 578, label: "Mẫu TC", need: 1, own: ownTemplate, scale: s)
                optionalTogglePill(itemId: 579, title: "Đá siêu cường (×1.2)", own: ownSuper, isOn: useSuperStone && ownSuper > 0, scale: s) {
                    if ownSuper > 0 { useSuperStone.toggle() }
                }
            }
        }
        .padding(7.0 * s)
        .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(slotCardBg))

        ClassicDrawerGoldButton(title: "Tăng cường", width: 108.0 * s, height: 27.0 * s, scale: s) {
            guard let eq = enhanceEquip else {
                classicAlertMessage = "Chọn Quần, Áo, Nón hoặc Balo cần tăng cường ở hành trang bên phải."
                return
            }
            let res = inventory.techEnhance(target: eq, useSuperStone: useSuperStone && ownSuper > 0)
            classicAlertMessage = res.message
        }
    }

    @ViewBuilder
    private func geneTabContent(scale s: CGFloat) -> some View {
        let eqDef = genEquip.flatMap { inventory.itemDef(for: $0) }
        let meta = genEquip.map { inventory.socketMeta(for: $0) } ?? .empty
        let ownGen = inventory.quantityOfItemInBag(503)
        let genReq = inventory.techGeneRequirement(currentCount: meta.techGenCount)

        VStack(alignment: .leading, spacing: 5.0 * s) {
            HStack(spacing: 8.0 * s) {
                slotBox(title: "Trang bị", item: eqDef, meta: eqDef != nil ? meta : nil, scale: s) { genEquip = nil }
                VStack(alignment: .leading, spacing: 3.0 * s) {
                    if let def = eqDef {
                        Text(def.name)
                            .font(.system(size: 8.4 * s, weight: .heavy))
                            .foregroundColor(Color.white)
                        Text("Gen đã cấy: \(meta.techGenCount)/2 (+\(meta.techGenCount)% tất cả chỉ số)")
                            .font(.system(size: 7.4 * s, weight: .bold))
                            .foregroundColor(equipGreen)
                        if meta.techGenCount >= 2 {
                            Text("Đã đạt tối đa 2/2 Gen công nghệ.")
                                .font(.system(size: 6.9 * s, weight: .semibold))
                                .foregroundColor(priceYellow)
                        } else {
                            Text("Gen \(meta.techGenCount + 1): tỉ lệ \(genReq.rate)% · Phí \(PlayerInventoryStore.formatCurrency(genReq.xuCost)) xu · Xịt mất Gen.")
                                .font(.system(size: 6.9 * s, weight: .semibold))
                                .foregroundColor(priceYellow)
                        }
                    } else {
                        Text("Chọn Quần, Áo, Nón hoặc Balo bên phải để cấy Gen (+1% tất cả chỉ số/gen; Gen 1: 40%, Gen 2: 20%).")
                            .font(.system(size: 7.2 * s, weight: .semibold))
                            .foregroundColor(Color.white.opacity(0.86))
                    }
                }
                Spacer(minLength: 0.0)
            }

            materialBadge(itemId: 503, label: "Gen công nghệ", need: 1, own: ownGen, scale: s)
        }
        .padding(7.0 * s)
        .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(slotCardBg))

        ClassicDrawerGoldButton(title: "Cấy Gen công nghệ", width: 134.0 * s, height: 27.0 * s, scale: s) {
            guard let eq = genEquip else {
                classicAlertMessage = "Chọn Quần, Áo, Nón hoặc Balo cần cấy Gen ở hành trang bên phải."
                return
            }
            let res = inventory.implantTechGene(target: eq)
            classicAlertMessage = res.message
        }
    }

    @ViewBuilder
    private func nanoTabContent(scale s: CGFloat) -> some View {
        let eqDef = nanoEquip.flatMap { inventory.itemDef(for: $0) }
        let meta = nanoEquip.map { inventory.socketMeta(for: $0) } ?? .empty
        let outDef = eqDef.flatMap { inventory.nanoEvolutionOutput(techItem: $0) }
        let ownSample = inventory.quantityOfItemInBag(669)
        let ownCore = inventory.quantityOfItemInBag(670)
        let ownStone = inventory.quantityOfItemInBag(486)
        let activeStone = useNanoStone && ownStone > 0
        let finalRate = min(100.0, 35.0 * (activeStone ? 1.2 : 1.0))

        VStack(alignment: .leading, spacing: 5.0 * s) {
            HStack(spacing: 8.0 * s) {
                slotBox(title: "Đồ CN", item: eqDef, meta: eqDef != nil ? meta : nil, scale: s) { nanoEquip = nil }
                Text("→")
                    .font(.system(size: 13.0 * s, weight: .heavy))
                    .foregroundColor(priceYellow)
                slotBox(title: "Giáp Nano", item: outDef, meta: outDef != nil ? meta : nil, scale: s) {}
                Spacer(minLength: 0.0)
            }

            if let out = outDef {
                Text("Kết quả: \(out.name) (×1.5 chỉ số Đồ Công Nghệ, giữ nguyên +\(meta.techLevel), lỗ, ngọc, Tăng cường, Gen).")
                    .font(.system(size: 7.0 * s, weight: .bold))
                    .foregroundColor(equipGreen)
            } else {
                Text("Chọn 1 món Đồ Công Nghệ (Quần, Áo, Nón hoặc Balo) ở hành trang bên phải để tiến hóa lên Giáp Nano.")
                    .font(.system(size: 7.1 * s, weight: .semibold))
                    .foregroundColor(Color.white.opacity(0.86))
            }

            HStack(spacing: 6.0 * s) {
                materialBadge(itemId: 669, label: "Mẫu Nano", need: 1, own: ownSample, scale: s)
                materialBadge(itemId: 670, label: "Lõi Nano", need: 10, own: ownCore, scale: s)
            }

            optionalTogglePill(itemId: 486, title: "Đá CN (×1.2)", own: ownStone, isOn: activeStone, scale: s) {
                useNanoStone.toggle()
            }

            Text("Tỉ lệ: \(PlayerInventoryStore.formatRatePct(finalRate)) · Phí: 1.000.000 xu · Xịt giữ nguyên Đồ Công Nghệ.")
                .font(.system(size: 6.9 * s, weight: .bold))
                .foregroundColor(priceYellow)
        }
        .padding(7.0 * s)
        .background(RoundedRectangle(cornerRadius: 6.0 * s).fill(slotCardBg))

        ClassicDrawerGoldButton(title: "Nano hóa trang bị", width: 138.0 * s, height: 27.0 * s, scale: s) {
            guard let eq = nanoEquip else {
                classicAlertMessage = "Chọn 1 món Đồ Công Nghệ ở hành trang bên phải."
                return
            }
            let res = inventory.nanoEvolve(target: eq, useTechStone: activeStone)
            classicAlertMessage = res.message
        }
    }

    @ViewBuilder
    private func rightInventoryPickerPanel(width: CGFloat, scale s: CGFloat) -> some View {
        VStack(spacing: 0.0) {
            HStack {
                Text("HÀNH TRANG (\(inventory.bagEntries.count)/\(inventory.bagCapacity))")
                    .font(.system(size: 8.4 * s, weight: .heavy))
                    .foregroundColor(Color.white)
                Spacer()
            }
            .padding(.horizontal, 8.0 * s)
            .frame(height: 35.0 * s)
            .background(headerNavy)

            HStack {
                Text("Bấm trang bị để đưa lên bàn")
                    .font(.system(size: 7.2 * s, weight: .bold))
                    .foregroundColor(Color.white)
                Spacer()
            }
            .padding(.horizontal, 8.0 * s)
            .frame(height: 20.0 * s)
            .background(subBarCyan)

            ScrollView(.vertical, showsIndicators: false) {
                LazyVStack(spacing: 0.0) {
                    ForEach(inventory.allEquippedSlots.filter { (1...5).contains($0.id) }) { slot in
                        if let item = slot.item, isEligibleForCurrentTab(item: item) {
                            let ref = EquipmentRef.equipped(slot: slot.id)
                            pickerRow(item: item, badge: "Đang mặc", meta: slot.socketMeta, isSelected: isSelectedRef(ref), isEquippedBg: true, scale: s) {
                                handlePick(ref: ref, item: item, meta: slot.socketMeta)
                            }
                        }
                    }

                    ForEach(inventory.bagEntries) { entry in
                        if let item = inventory.itemDef(forId: entry.itemId), isEligibleForCurrentTab(item: item) {
                            let ref = EquipmentRef.bag(entryId: entry.id)
                            pickerRow(item: item, badge: entry.quantity > 1 ? "x\(entry.quantity)" : nil, meta: entry.socketMeta, isSelected: isSelectedRef(ref), isEquippedBg: false, scale: s) {
                                handlePick(ref: ref, item: item, meta: entry.socketMeta)
                            }
                        }
                    }
                }
            }
            .background(rowBg)
        }
        .frame(width: width)
        .frame(maxHeight: .infinity)
        .overlay(Rectangle().stroke(headerNavy, lineWidth: 1.2))
        .shadow(color: Color.black.opacity(0.45), radius: 7.0 * s, x: -2.0, y: 0.0)
    }

    private func isEligibleForCurrentTab(item: ShopItemDef) -> Bool {
        switch activeTab {
        case .nangCap: return (1...5).contains(item.itype) && !item.isFullBodySkin
        case .vuotBac: return (1...4).contains(item.itype) && item.tier == 5 && !item.isTechGear && !item.isTechEdgeGear
        case .chuyenHoa: return (1...5).contains(item.itype) && !item.isFullBodySkin
        case .tangCuong, .cayGen: return (1...4).contains(item.itype)
        case .nanoHoa: return item.isTechGear
        }
    }

    private func isSelectedRef(_ ref: EquipmentRef) -> Bool {
        switch activeTab {
        case .nangCap: return selectedEquip == ref
        case .vuotBac:
            if evoBaseEquip == ref { return true }
            if case .bag(let eid) = ref { return evoDonor1Id == eid || evoDonor2Id == eid }
            return false
        case .chuyenHoa: return transferSource == ref || transferTarget == ref
        case .tangCuong: return enhanceEquip == ref
        case .cayGen: return genEquip == ref
        case .nanoHoa: return nanoEquip == ref
        }
    }

    private func handlePick(ref: EquipmentRef, item: ShopItemDef, meta: ItemSocketMeta) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        switch activeTab {
        case .nangCap:
            selectedEquip = ref
        case .vuotBac:
            if evoBaseEquip == nil {
                evoBaseEquip = ref
            } else if evoBaseEquip == ref {
                evoBaseEquip = nil
            } else if case .bag(let eid) = ref {
                guard meta.techLevel == 0 && meta.gemIds.isEmpty else {
                    classicAlertMessage = "Đồ phôi bắt buộc ở cấp +0 và chưa khảm ngọc."
                    return
                }
                guard let baseDef = evoBaseEquip.flatMap({ inventory.itemDef(for: $0) }),
                      baseDef.itype == item.itype else {
                    classicAlertMessage = "Phôi phải cùng loại (Quần / Áo / Nón / Balo) với Đồ gốc."
                    return
                }
                if evoDonor1Id == eid { evoDonor1Id = nil }
                else if evoDonor2Id == eid { evoDonor2Id = nil }
                else if evoDonor1Id == nil { evoDonor1Id = eid }
                else if evoDonor2Id == nil { evoDonor2Id = eid }
                else { evoDonor2Id = eid }
            } else {
                classicAlertMessage = "Tháo món đồ xuống hành trang để làm phôi."
            }
        case .chuyenHoa:
            if transferSource == nil {
                guard meta.techLevel > 0 else {
                    classicAlertMessage = "\(item.name) chưa có cấp công nghệ (+) để chuyển."
                    return
                }
                transferSource = ref
            } else if transferSource == ref {
                transferSource = nil
            } else {
                transferTarget = ref
            }
        case .tangCuong:
            enhanceEquip = ref
        case .cayGen:
            genEquip = ref
        case .nanoHoa:
            nanoEquip = ref
        }
    }

    private func clearSelections() {
        selectedEquip = nil
        evoBaseEquip = nil
        evoDonor1Id = nil
        evoDonor2Id = nil
        transferSource = nil
        transferTarget = nil
        enhanceEquip = nil
        genEquip = nil
        nanoEquip = nil
    }

    @ViewBuilder
    private func slotBox(title: String, item: ShopItemDef?, meta: ItemSocketMeta?, scale s: CGFloat, onClear: @escaping () -> Void) -> some View {
        Button(action: onClear) {
            VStack(spacing: 2.5 * s) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5.0 * s)
                        .fill(Color.black.opacity(0.32))
                        .overlay(RoundedRectangle(cornerRadius: 5.0 * s).stroke(item != nil ? equipGreen : Color.white.opacity(0.30), lineWidth: 1.1))
                    if let it = item {
                        AuthenticScaledItemIcon(iconId: it.iconId, isGun: (it.itype == 5 && !it.isFullBodySkin), scale: s * 0.92)
                    } else {
                        Text("+")
                            .font(.system(size: 13.0 * s, weight: .bold))
                            .foregroundColor(Color.white.opacity(0.45))
                    }
                }
                .frame(width: 40.0 * s, height: 40.0 * s)

                Text(title)
                    .font(.system(size: 6.6 * s, weight: .bold))
                    .foregroundColor(Color.white.opacity(0.88))
                    .lineLimit(1)

                if let m = meta, !m.shortTechBadgeText.isEmpty {
                    Text(m.shortTechBadgeText)
                        .font(.system(size: 6.2 * s, weight: .heavy))
                        .foregroundColor(priceYellow)
                        .lineLimit(1)
                }
            }
            .frame(minWidth: 50.0 * s)
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func materialBadge(itemId: Int, label: String, need: Int, own: Int, scale s: CGFloat) -> some View {
        let iconId = inventory.itemDef(forId: itemId)?.iconId ?? 7230
        let ok = own >= need
        HStack(spacing: 4.0 * s) {
            AuthenticScaledItemIcon(iconId: iconId, isGun: false, scale: s * 0.72)
            VStack(alignment: .leading, spacing: 1.0) {
                Text(label)
                    .font(.system(size: 6.8 * s, weight: .bold))
                    .foregroundColor(Color.white)
                    .lineLimit(1)
                Text("\(own)/\(need)")
                    .font(.system(size: 7.0 * s, weight: .heavy))
                    .foregroundColor(ok ? equipGreen : Color(red: 1.0, green: 0.42, blue: 0.42))
            }
        }
    }

    @ViewBuilder
    private func optionalTogglePill(itemId: Int, title: String, own: Int, isOn: Bool, scale s: CGFloat, onTap: @escaping () -> Void) -> some View {
        let iconId = inventory.itemDef(forId: itemId)?.iconId ?? 7230
        Button(action: onTap) {
            HStack(spacing: 3.5 * s) {
                AuthenticScaledItemIcon(iconId: iconId, isGun: false, scale: s * 0.65)
                VStack(alignment: .leading, spacing: 0.5) {
                    Text(title)
                        .font(.system(size: 6.5 * s, weight: .bold))
                        .foregroundColor(Color.white)
                        .lineLimit(1)
                    Text("Có: \(own)")
                        .font(.system(size: 6.2 * s, weight: .semibold))
                        .foregroundColor(own > 0 ? priceYellow : Color.white.opacity(0.45))
                }
            }
            .padding(.horizontal, 5.0 * s)
            .padding(.vertical, 3.0 * s)
            .background(
                RoundedRectangle(cornerRadius: 5.0 * s)
                    .fill(isOn ? Color(red: 0.14, green: 0.54, blue: 0.28) : Color.black.opacity(0.28))
                    .overlay(RoundedRectangle(cornerRadius: 5.0 * s).stroke(isOn ? equipGreen : Color.white.opacity(0.25), lineWidth: 1.0))
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func pickerRow(item: ShopItemDef, badge: String?, meta: ItemSocketMeta, isSelected: Bool, isEquippedBg: Bool, scale s: CGFloat, onTap: @escaping () -> Void) -> some View {
        Button(action: onTap) {
            HStack(spacing: 6.0 * s) {
                AuthenticScaledItemIcon(iconId: item.iconId, isGun: (item.itype == 5 && !item.isFullBodySkin), scale: s * 0.86)
                VStack(alignment: .leading, spacing: 1.5 * s) {
                    HStack(spacing: 3.0 * s) {
                        Text(item.name)
                            .font(.system(size: 8.0 * s, weight: .heavy))
                            .foregroundColor(isSelected ? Color.white : nameTextBlue)
                            .lineLimit(1)
                        if meta.techLevel > 0 {
                            Text("+\(meta.techLevel)")
                                .font(.system(size: 7.4 * s, weight: .heavy))
                                .foregroundColor(priceYellow)
                        }
                    }
                    HStack(spacing: 4.0 * s) {
                        if let b = badge {
                            Text(b)
                                .font(.system(size: 6.6 * s, weight: .bold))
                                .foregroundColor(isSelected ? priceYellow : Color(red: 0.08, green: 0.48, blue: 0.16))
                        }
                        SocketPipsRow(meta: meta, scale: s * 0.88)
                    }
                }
                Spacer(minLength: 0.0)
            }
            .padding(.horizontal, 6.0 * s)
            .padding(.vertical, 4.5 * s)
            .background(isSelected ? rowSelectedBg : (isEquippedBg ? equippedRowBg : rowBg))
            .overlay(Rectangle().frame(height: 0.8).foregroundColor(rowDivider), alignment: .bottom)
        }
        .buttonStyle(.plain)
    }
}
