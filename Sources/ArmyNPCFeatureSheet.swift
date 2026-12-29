import SwiftUI
import UIKit

enum ArmyFullShopTab: String, CaseIterable, Identifiable {
    case weapon = "Súng"
    case hair = "Tóc/Đầu"
    case body = "Áo"
    case leg = "Quần"
    case hat = "Nón"
    case bag = "Balo"
    case aura = "Hào quang"
    case supply = "Vật phẩm"

    var id: String { rawValue }
}

/// Bảng tính năng phong cách mật ong Army 3 cho cả 7 NPC Sảnh Chính + Full Shop gốc.
struct ArmyNPCFeatureSheet: View {
    let npc: ArmyLobbyNPC
    @ObservedObject var engine: BrickLobbyEngine
    let scale: CGFloat
    let onClose: () -> Void

    @State private var shopTab: ArmyFullShopTab = .weapon
    @State private var weaponFilter: String = "Tất cả"
    @State private var hairFilter: String = "Tất cả"
    @State private var supplyFilter: String = "Tất cả"
    @State private var intelSubTab: Int = 0
    @State private var mapSubTab: Int = 0
    @State private var selectedSocketSlot: ArmyEquipSlotKind = .weapon
    @State private var lastChestReward: ArmyChestReward? = nil

    private var store: ArmyCharacterAssetStore { ArmyCharacterAssetStore.shared }
    private var rig: ArmyOriginalRigData? { store.rig }

    private let weaponCats: [String] = [
        "Tất cả", "Chống tăng", "Súng trường", "Tiểu liên", "Súng chuối",
        "Hoa cải", "Súng cối", "Súng gà", "Apache", "Boomerang", "Lazer"
    ]
    private let hairCats: [String] = ["Tất cả", "Cơ bản", "Anime/Hero", "Thời trang"]
    private let supplyCats: [String] = ["Tất cả", "Ngọc & Đá", "Item trận", "Cường hóa", "Rương & Thẻ"]

    var body: some View {
        let corner = 12.0 * scale

        ZStack {
            Color.black.opacity(0.45)
                .ignoresSafeArea()
                .onTapGesture { onClose() }

            ZStack {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [ArmyUIPalette.panelTop, ArmyUIPalette.panelMid, ArmyUIPalette.panelBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                RoundedRectangle(cornerRadius: corner - 1.6 * scale, style: .continuous)
                    .stroke(ArmyUIPalette.panelInnerBevel.opacity(0.90), lineWidth: 1.8 * scale)
                    .padding(2.0 * scale)

                VStack(spacing: 6.5 * scale) {
                    sheetHeaderBar

                    Group {
                        switch npc.kind {
                        case .quartermaster:
                            quartermasterFullShopContent
                        case .intel:
                            intelMissionsAndBossContent
                        case .captain:
                            captainMapsAndRepairContent
                        case .major:
                            majorRankAndBagContent
                        case .scientist:
                            scientistSocketContent
                        case .treasurer:
                            treasurerBankContent
                        case .spy:
                            spyGachaContent
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
                .padding(10.5 * scale)

                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 2.2 * scale)
            }
            .frame(width: 486.0 * scale, height: 292.0 * scale)
            .shadow(color: Color.black.opacity(0.50), radius: 10.0 * scale, x: 0.0, y: 5.0 * scale)
        }
    }

    @ViewBuilder
    private var sheetHeaderBar: some View {
        HStack(spacing: 8.0 * scale) {
            if let npcImg = store.lobbyImage(named: npc.spriteName) {
                Image(uiImage: npcImg)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 30.0 * scale, height: 30.0 * scale)
                    .background(
                        RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                            .fill(ArmyUIPalette.tealEdge.opacity(0.85))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 6.0 * scale, style: .continuous)
                            .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.2 * scale)
                    )
            }

            VStack(alignment: .leading, spacing: 2.0 * scale) {
                Text("\(npc.name) · \(npc.roleTitle)")
                    .font(.system(size: 11.0 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .lineLimit(1)

                HStack(spacing: 6.0 * scale) {
                    currencyBadge(iconFile: "ui_gold.png", text: "\(engine.gold)")
                    currencyBadge(iconFile: "ui_gem.png", text: "\(engine.gems)")
                    Text("· \(engine.currentRank.name)")
                        .font(.system(size: 8.5 * scale, weight: .bold, design: .rounded))
                        .foregroundColor(ArmyUIPalette.placeholderText)
                        .lineLimit(1)
                }
            }

            Spacer()

            Button(action: {
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
                onClose()
            }) {
                Text("Đóng")
                    .font(.system(size: 9.5 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .padding(.horizontal, 10.0 * scale)
                    .frame(height: 24.0 * scale)
                    .background(
                        RoundedRectangle(cornerRadius: 7.0 * scale, style: .continuous)
                            .fill(ArmyUIPalette.startMid)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 7.0 * scale, style: .continuous)
                            .stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.5 * scale)
                    )
            }
            .buttonStyle(.plain)
        }
    }

    @ViewBuilder
    private func currencyBadge(iconFile: String, text: String) -> some View {
        HStack(spacing: 3.0 * scale) {
            if let img = store.effectImage(named: iconFile) {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 11.5 * scale, height: 11.5 * scale)
            }
            Text(text)
                .font(.system(size: 8.6 * scale, weight: .heavy, design: .monospaced))
                .foregroundColor(ArmyUIPalette.darkText)
        }
    }

    // MARK: - 1. Quân nhu: FULL SHOP (95 Súng · 70 Tóc/Đầu · 25 Áo · 25 Quần · 27 Nón · 30 Balo · 4 Hào Quang · 65 Vật Phẩm)
    private var quartermasterFullShopContent: some View {
        VStack(spacing: 5.0 * scale) {
            // Hàng 8 tab chính
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 4.0 * scale) {
                    ForEach(ArmyFullShopTab.allCases) { tab in
                        ArmyMiniPillButton(title: tab.rawValue, isLit: shopTab == tab, scale: scale) {
                            shopTab = tab
                        }
                    }
                }
            }

            // Hàng lọc danh mục con cho Súng / Tóc / Vật phẩm
            if shopTab == .weapon {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 3.5 * scale) {
                        ForEach(weaponCats, id: \.self) { cat in
                            ArmyMiniPillButton(title: cat, isLit: weaponFilter == cat, scale: scale * 0.90) {
                                weaponFilter = cat
                            }
                        }
                    }
                }
            } else if shopTab == .hair {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 3.5 * scale) {
                        ForEach(hairCats, id: \.self) { cat in
                            ArmyMiniPillButton(title: cat, isLit: hairFilter == cat, scale: scale * 0.90) {
                                hairFilter = cat
                            }
                        }
                    }
                }
            } else if shopTab == .supply {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 3.5 * scale) {
                        ForEach(supplyCats, id: \.self) { cat in
                            ArmyMiniPillButton(title: cat, isLit: supplyFilter == cat, scale: scale * 0.90) {
                                supplyFilter = cat
                            }
                        }
                    }
                }
            }

            // Lưới hiển thị vật phẩm + khung nhân vật xem thử bên trái cho tab trang bị
            HStack(spacing: 7.0 * scale) {
                if shopTab != .supply {
                    shopLivePreviewColumn
                }

                shopItemsGrid
            }
        }
    }

    @ViewBuilder
    private var shopLivePreviewColumn: some View {
        let stats = engine.totalStats
        VStack(spacing: 4.0 * scale) {
            ZStack {
                RoundedRectangle(cornerRadius: 8.5 * scale, style: .continuous)
                    .fill(ArmyUIPalette.tealEdge)
                ArmyCharacterPreviewView(loadout: engine.loadout, poseMode: .idle)
                    .padding(3.0 * scale)
            }
            .frame(width: 82.0 * scale, height: 82.0 * scale)
            .overlay(
                RoundedRectangle(cornerRadius: 8.5 * scale, style: .continuous)
                    .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.5 * scale)
            )

            VStack(alignment: .leading, spacing: 2.0 * scale) {
                Text("HP: \(stats.hp)")
                Text("ATK: \(stats.atk)")
                Text("Giáp: \(stats.def)")
                Text("Đạn: \(stats.bullets)")
            }
            .font(.system(size: 7.6 * scale, weight: .heavy, design: .monospaced))
            .foregroundColor(ArmyUIPalette.darkText)
            .frame(width: 82.0 * scale, alignment: .leading)
            .padding(5.0 * scale)
            .background(RoundedRectangle(cornerRadius: 6.5 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.86)))
            .overlay(RoundedRectangle(cornerRadius: 6.5 * scale).stroke(ArmyUIPalette.panelOuterBorder.opacity(0.7), lineWidth: 1.0))

            Spacer()
        }
    }

    @ViewBuilder
    private var shopItemsGrid: some View {
        let cols: [GridItem] = shopTab == .supply
            ? [GridItem(.flexible(), spacing: 5.0 * scale), GridItem(.flexible(), spacing: 5.0 * scale), GridItem(.flexible(), spacing: 5.0 * scale)]
            : [GridItem(.flexible(), spacing: 5.0 * scale), GridItem(.flexible(), spacing: 5.0 * scale)]

        ScrollView(.vertical, showsIndicators: true) {
            LazyVGrid(columns: cols, spacing: 5.0 * scale) {
                switch shopTab {
                case .weapon:
                    let list = (rig?.weapons ?? []).filter { weaponFilter == "Tất cả" || $0.category == weaponFilter }
                    ForEach(list) { w in
                        shopItemCard(
                            title: w.name,
                            sub: "ATK \(w.dmg) · \(w.bullets)đ · \(w.category)",
                            partId: w.partId,
                            price: w.price,
                            isEquipped: engine.loadout.weaponPartId == w.partId
                        ) {
                            engine.buyOrEquip(partId: w.partId, slot: .weapon, price: w.price, displayName: w.name)
                        }
                    }

                case .hair:
                    let list = (rig?.hairs ?? []).filter { hairFilter == "Tất cả" || $0.category == hairFilter }
                    ForEach(list) { h in
                        shopItemCard(
                            title: h.name,
                            sub: h.category,
                            partId: h.partId,
                            price: h.price,
                            isEquipped: engine.loadout.hairPartId == h.partId
                        ) {
                            engine.buyOrEquip(partId: h.partId, slot: nil, isHair: true, price: h.price, displayName: h.name)
                        }
                    }

                case .body:
                    ForEach(rig?.armorSets ?? []) { a in
                        shopItemCard(
                            title: "Áo \(a.name)",
                            sub: "HP \(a.hp) · Giáp \(a.def)",
                            partId: a.body,
                            price: a.price,
                            isEquipped: engine.loadout.bodyPartId == a.body
                        ) {
                            engine.buyOrEquip(partId: a.body, slot: .body, price: a.price, displayName: "Áo \(a.name)")
                        }
                    }

                case .leg:
                    ForEach(rig?.armorSets ?? []) { a in
                        shopItemCard(
                            title: "Quần \(a.name)",
                            sub: "\(a.line) Cấp \(a.tier)",
                            partId: a.leg,
                            price: a.price,
                            isEquipped: engine.loadout.legPartId == a.leg
                        ) {
                            engine.buyOrEquip(partId: a.leg, slot: .leg, price: a.price, displayName: "Quần \(a.name)")
                        }
                    }

                case .hat:
                    ForEach(store.allHatChoices()) { h in
                        shopItemCard(
                            title: h.name,
                            sub: h.partId < 0 ? "Lộ kiểu tóc" : "+45 HP · +8 Giáp",
                            partId: h.partId,
                            price: h.price,
                            isEquipped: engine.loadout.hatPartId == h.partId
                        ) {
                            engine.buyOrEquip(partId: h.partId, slot: .hat, price: h.price, displayName: h.name)
                        }
                    }

                case .bag:
                    ForEach(store.allBagChoices()) { b in
                        shopItemCard(
                            title: b.name,
                            sub: b.partId < 0 ? "Tháo balo" : "+10 May mắn",
                            partId: b.partId,
                            price: b.price,
                            isEquipped: engine.loadout.bagPartId == b.partId
                        ) {
                            engine.buyOrEquip(partId: b.partId, slot: .bag, price: b.price, displayName: b.name)
                        }
                    }

                case .aura:
                    ForEach(ArmyAuraKind.allCases) { aura in
                        shopAuraCard(aura: aura)
                    }

                case .supply:
                    let list = (rig?.shopSupplies ?? []).filter { supplyFilter == "Tất cả" || $0.category == supplyFilter }
                    ForEach(list) { sup in
                        shopSupplyCard(item: sup)
                    }
                }
            }
            .padding(.vertical, 2.0 * scale)
        }
    }

    private func shopItemCard(
        title: String,
        sub: String,
        partId: Int,
        price: Int,
        isEquipped: Bool,
        onAction: @escaping () -> Void
    ) -> some View {
        let isOwned = partId < 0 || price == 0 || engine.ownedPartIds.contains(partId)
        let actionText = isEquipped ? "Đang mặc" : (isOwned ? "Mặc ngay" : "\(price) Xu")

        return Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            onAction()
        }) {
            VStack(spacing: 3.5 * scale) {
                HStack(spacing: 5.0 * scale) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 5.5 * scale, style: .continuous)
                            .fill(ArmyUIPalette.tealEdge.opacity(0.90))
                        if let uiImg = store.thumbnailImage(forPartId: partId) {
                            Image(uiImage: uiImg)
                                .resizable()
                                .scaledToFit()
                                .padding(2.5 * scale)
                        } else {
                            Text("—")
                                .font(.system(size: 10.0 * scale, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    .frame(width: 28.0 * scale, height: 28.0 * scale)

                    VStack(alignment: .leading, spacing: 1.0 * scale) {
                        Text(title)
                            .font(.system(size: 8.4 * scale, weight: .heavy, design: .rounded))
                            .foregroundColor(ArmyUIPalette.darkText)
                            .lineLimit(1)
                        Text(sub)
                            .font(.system(size: 7.2 * scale, weight: .semibold, design: .rounded))
                            .foregroundColor(ArmyUIPalette.placeholderText)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0.0)
                }

                Text(actionText)
                    .font(.system(size: 7.9 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 2.5 * scale)
                    .background(
                        RoundedRectangle(cornerRadius: 5.0 * scale, style: .continuous)
                            .fill(isEquipped ? ArmyUIPalette.orangePressedBottom : (isOwned ? ArmyUIPalette.goldBtnTopRim : ArmyUIPalette.startTop))
                    )
            }
            .padding(5.0 * scale)
            .background(
                RoundedRectangle(cornerRadius: 8.0 * scale, style: .continuous)
                    .fill(ArmyUIPalette.goldBtnTop.opacity(0.88))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8.0 * scale, style: .continuous)
                    .stroke(isEquipped ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder.opacity(0.8), lineWidth: isEquipped ? 1.8 * scale : 1.1 * scale)
            )
        }
        .buttonStyle(.plain)
    }

    private func shopAuraCard(aura: ArmyAuraKind) -> some View {
        let isEquipped = engine.loadout.aura == aura
        let isOwned = engine.ownedAuras.contains(aura)
        let actionText = isEquipped ? "Đang bật" : (isOwned ? "Bật ngay" : "\(aura.priceGems) Ngọc")

        return Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            engine.buyOrEquipAura(aura)
        }) {
            VStack(spacing: 3.5 * scale) {
                HStack(spacing: 5.0 * scale) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 5.5 * scale, style: .continuous)
                            .fill(ArmyUIPalette.tealEdge.opacity(0.90))
                        if let sao = store.effectFrames(named: "eff_sao.png", frameCount: 3).first, aura != .none {
                            Image(uiImage: sao)
                                .resizable()
                                .scaledToFit()
                                .padding(3.0 * scale)
                        } else {
                            Text("—")
                                .font(.system(size: 10.0 * scale, weight: .bold))
                                .foregroundColor(.white.opacity(0.8))
                        }
                    }
                    .frame(width: 28.0 * scale, height: 28.0 * scale)

                    VStack(alignment: .leading, spacing: 1.0 * scale) {
                        Text(aura.rawValue)
                            .font(.system(size: 8.6 * scale, weight: .heavy, design: .rounded))
                            .foregroundColor(ArmyUIPalette.darkText)
                            .lineLimit(1)
                        Text(aura.bonusSummary)
                            .font(.system(size: 7.2 * scale, weight: .semibold, design: .rounded))
                            .foregroundColor(ArmyUIPalette.placeholderText)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0.0)
                }

                Text(actionText)
                    .font(.system(size: 7.9 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 2.5 * scale)
                    .background(
                        RoundedRectangle(cornerRadius: 5.0 * scale, style: .continuous)
                            .fill(isEquipped ? ArmyUIPalette.orangePressedBottom : (isOwned ? ArmyUIPalette.goldBtnTopRim : ArmyUIPalette.startTop))
                    )
            }
            .padding(5.0 * scale)
            .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.88)))
            .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(isEquipped ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder.opacity(0.8), lineWidth: isEquipped ? 1.8 * scale : 1.1 * scale))
        }
        .buttonStyle(.plain)
    }

    private func shopSupplyCard(item: ArmyShopSupplyOption) -> some View {
        let ownedCount = engine.supplyInventory[item.id] ?? 0
        let priceText = item.priceGems > 0 ? "\(item.priceGems) Ngọc" : "\(item.priceGold) Xu"

        return Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            engine.buyShopSupply(item)
        }) {
            VStack(spacing: 3.5 * scale) {
                HStack(spacing: 5.0 * scale) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 5.5 * scale, style: .continuous)
                            .fill(ArmyUIPalette.tealEdge.opacity(0.90))
                        if let uiImg = store.spriteImage(forIconId: item.iconId) {
                            Image(uiImage: uiImg)
                                .resizable()
                                .scaledToFit()
                                .padding(2.5 * scale)
                        }
                    }
                    .frame(width: 26.0 * scale, height: 26.0 * scale)

                    VStack(alignment: .leading, spacing: 1.0 * scale) {
                        Text(item.name)
                            .font(.system(size: 8.2 * scale, weight: .heavy, design: .rounded))
                            .foregroundColor(ArmyUIPalette.darkText)
                            .lineLimit(1)
                        Text(ownedCount > 0 ? "Kho: x\(ownedCount)" : item.category)
                            .font(.system(size: 7.0 * scale, weight: .semibold, design: .rounded))
                            .foregroundColor(ArmyUIPalette.placeholderText)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0.0)
                }

                Text("Mua · \(priceText)")
                    .font(.system(size: 7.8 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 2.5 * scale)
                    .background(RoundedRectangle(cornerRadius: 5.0 * scale).fill(ArmyUIPalette.startTop))
            }
            .padding(5.0 * scale)
            .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.88)))
            .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(ArmyUIPalette.panelOuterBorder.opacity(0.8), lineWidth: 1.1 * scale))
        }
        .buttonStyle(.plain)
    }

    // MARK: - 2. Tình báo: Nhiệm Vụ Ngày & 11 Boss gốc
    private var intelMissionsAndBossContent: some View {
        let bosses = (rig?.maps ?? []).filter { $0.isBoss }
        let bossCount = bosses.count

        return VStack(spacing: 6.0 * scale) {
            HStack(spacing: 6.0 * scale) {
                ArmyMiniPillButton(title: "Nhiệm vụ ngày (\(engine.missions.count))", isLit: intelSubTab == 0, scale: scale) {
                    intelSubTab = 0
                }
                ArmyMiniPillButton(title: "Danh sách Boss gốc (\(bossCount))", isLit: intelSubTab == 1, scale: scale) {
                    intelSubTab = 1
                }
                Spacer()
            }

            if intelSubTab == 0 {
                ScrollView(.vertical, showsIndicators: true) {
                    VStack(spacing: 5.0 * scale) {
                        ForEach(engine.missions) { m in
                            HStack(spacing: 8.0 * scale) {
                                VStack(alignment: .leading, spacing: 2.0 * scale) {
                                    Text(m.title)
                                        .font(.system(size: 9.6 * scale, weight: .heavy, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.darkText)
                                    Text("\(m.detail)  ·  Tiến độ: \(m.progress)/\(m.target)")
                                        .font(.system(size: 8.2 * scale, weight: .semibold, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.placeholderText)
                                    Text("Thưởng: +\(m.rewardGold) Xu · +\(m.rewardGems) Ngọc · +\(m.rewardExp) EXP")
                                        .font(.system(size: 7.8 * scale, weight: .bold, design: .monospaced))
                                        .foregroundColor(ArmyUIPalette.darkText)
                                }
                                Spacer()
                                Button(action: { engine.claimMission(m.id) }) {
                                    Text(m.claimed ? "Đã nhận" : (m.isReadyToClaim ? "Nhận thưởng" : "Đang làm"))
                                        .font(.system(size: 8.8 * scale, weight: .heavy, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.darkText)
                                        .padding(.horizontal, 10.0 * scale)
                                        .frame(height: 24.0 * scale)
                                        .background(
                                            RoundedRectangle(cornerRadius: 6.5 * scale, style: .continuous)
                                                .fill(m.isReadyToClaim ? ArmyUIPalette.startTop : ArmyUIPalette.inputFillBottom)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 6.5 * scale, style: .continuous)
                                                .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.3 * scale)
                                        )
                                }
                                .buttonStyle(.plain)
                                .disabled(!m.isReadyToClaim)
                            }
                            .padding(7.0 * scale)
                            .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.86)))
                            .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(ArmyUIPalette.panelOuterBorder.opacity(0.7), lineWidth: 1.1 * scale))
                        }
                    }
                }
            } else {
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVGrid(columns: [GridItem(.flexible(), spacing: 5.0 * scale), GridItem(.flexible(), spacing: 5.0 * scale)], spacing: 5.0 * scale) {
                        ForEach(bosses) { bossMap in
                            HStack {
                                VStack(alignment: .leading, spacing: 2.0 * scale) {
                                    Text(bossMap.name)
                                        .font(.system(size: 9.0 * scale, weight: .heavy, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.darkText)
                                        .lineLimit(1)
                                    Text("ID #\(bossMap.id) · +6.000 Xu · +650 EXP")
                                        .font(.system(size: 7.5 * scale, weight: .bold, design: .monospaced))
                                        .foregroundColor(ArmyUIPalette.placeholderText)
                                }
                                Spacer()
                                ArmyMiniPillButton(title: "Tập kích", isLit: true, scale: scale) {
                                    engine.selectedMapId = bossMap.id
                                    engine.runBossRaidSim(map: bossMap)
                                }
                            }
                            .padding(6.5 * scale)
                            .background(RoundedRectangle(cornerRadius: 7.5 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.86)))
                            .overlay(RoundedRectangle(cornerRadius: 7.5 * scale).stroke(ArmyUIPalette.panelOuterBorder.opacity(0.7), lineWidth: 1.1 * scale))
                        }
                    }
                }
            }
        }
    }

    // MARK: - 3. Đội trưởng: 54 Bản đồ gốc + Tập bắn sảnh + Sửa đồ
    private var captainMapsAndRepairContent: some View {
        let normalMaps = (rig?.maps ?? []).filter { !$0.isBoss }
        let bossMaps = (rig?.maps ?? []).filter { $0.isBoss }
        let activeMaps = mapSubTab == 0 ? normalMaps : bossMaps

        return VStack(spacing: 6.0 * scale) {
            HStack(spacing: 5.0 * scale) {
                ArmyMiniPillButton(title: "Map PvP (\(normalMaps.count))", isLit: mapSubTab == 0, scale: scale) {
                    mapSubTab = 0
                }
                ArmyMiniPillButton(title: "Map Boss (\(bossMaps.count))", isLit: mapSubTab == 1, scale: scale) {
                    mapSubTab = 1
                }
                Spacer()
                ArmyMiniPillButton(
                    title: engine.firingRangeEnabled ? "Tập bắn: Bật" : "Tập bắn: Tắt",
                    isLit: engine.firingRangeEnabled,
                    scale: scale
                ) {
                    engine.firingRangeEnabled.toggle()
                    engine.showToast(engine.firingRangeEnabled ? "Đã bật bắn đạn nổ thật trên sảnh!" : "Đã tắt đạn tập bắn.")
                }
                ArmyMiniPillButton(
                    title: "Sửa đồ (\(engine.durability)/100)",
                    isLit: engine.durability < 100,
                    scale: scale
                ) {
                    engine.repairEquipment()
                }
            }

            ScrollView(.vertical, showsIndicators: true) {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 4.5 * scale),
                        GridItem(.flexible(), spacing: 4.5 * scale),
                        GridItem(.flexible(), spacing: 4.5 * scale)
                    ],
                    spacing: 4.5 * scale
                ) {
                    ForEach(activeMaps) { m in
                        let isSel = engine.selectedMapId == m.id
                        Button(action: {
                            engine.selectedMapId = m.id
                            engine.showToast("Đã chọn bản đồ: \(m.name)")
                        }) {
                            VStack(alignment: .leading, spacing: 2.0 * scale) {
                                Text(m.name)
                                    .font(.system(size: 8.6 * scale, weight: .heavy, design: .rounded))
                                    .foregroundColor(ArmyUIPalette.darkText)
                                    .lineLimit(1)
                                Text(isSel ? "Đã chọn phòng" : "Map #\(m.id)")
                                    .font(.system(size: 7.4 * scale, weight: .bold, design: .monospaced))
                                    .foregroundColor(ArmyUIPalette.placeholderText)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(6.0 * scale)
                            .background(
                                RoundedRectangle(cornerRadius: 7.0 * scale, style: .continuous)
                                    .fill(isSel ? ArmyUIPalette.orangePressedBottom : ArmyUIPalette.goldBtnTop.opacity(0.88))
                            )
                            .overlay(
                                RoundedRectangle(cornerRadius: 7.0 * scale, style: .continuous)
                                    .stroke(isSel ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder.opacity(0.75), lineWidth: 1.2 * scale)
                            )
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - 4. Đại úy: 111 Quân hàm + Tổng chỉ số + Hành trang
    private var majorRankAndBagContent: some View {
        let stats = engine.totalStats
        let rank = engine.currentRank
        let nextExp = max(rank.exp + 1, engine.nextRankExp)
        let frac = min(1.0, max(0.0, Double(engine.exp - rank.exp) / Double(max(1, nextExp - rank.exp))))

        return HStack(spacing: 10.0 * scale) {
            VStack(spacing: 6.0 * scale) {
                ZStack {
                    RoundedRectangle(cornerRadius: 9.0 * scale)
                        .fill(ArmyUIPalette.tealEdge)
                    ArmyCharacterPreviewView(loadout: engine.loadout, poseMode: .idle)
                        .padding(4.0 * scale)
                }
                .frame(width: 96.0 * scale, height: 96.0 * scale)
                .overlay(RoundedRectangle(cornerRadius: 9.0 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.6 * scale))

                Text(engine.playerName)
                    .font(.system(size: 10.5 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                Text("Cấp \(rank.level) · \(rank.name)")
                    .font(.system(size: 8.8 * scale, weight: .bold, design: .rounded))
                    .foregroundColor(ArmyUIPalette.placeholderText)

                VStack(spacing: 2.0 * scale) {
                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule().fill(ArmyUIPalette.inputFillTop)
                            Capsule().fill(ArmyUIPalette.startTop)
                                .frame(width: geo.size.width * CGFloat(frac))
                        }
                    }
                    .frame(height: 6.5 * scale)
                    Text("EXP: \(engine.exp) / \(nextExp)")
                        .font(.system(size: 7.4 * scale, weight: .bold, design: .monospaced))
                        .foregroundColor(ArmyUIPalette.darkText)
                }
                .frame(width: 112.0 * scale)
            }

            VStack(alignment: .leading, spacing: 6.0 * scale) {
                Text("TỔNG CHỈ SỐ CHIẾN ĐẤU (ĐỒ + NGỌC + HÀO QUANG)")
                    .font(.system(size: 8.8 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)

                VStack(spacing: 5.0 * scale) {
                    HStack {
                        ArmyStatItemView(iconName: "StatIconHeart", valueText: "HP: \(stats.hp)", scale: scale)
                        ArmyStatItemView(iconName: "StatIconShield", valueText: "Giáp: \(stats.def)", scale: scale)
                    }
                    HStack {
                        ArmyStatItemView(iconName: "StatIconWeapon", valueText: "ATK: \(stats.atk)", scale: scale)
                        ArmyStatItemView(iconName: "StatIconStar", valueText: "May: \(stats.luck)", scale: scale)
                    }
                    HStack {
                        ArmyStatItemView(iconName: "StatIconTeam", valueText: "Đội: \(stats.team)", scale: scale)
                        ArmyStatItemView(iconName: "StatIconHourglass", valueText: "Nạp: \(stats.reload)", scale: scale)
                    }
                }
                .padding(7.0 * scale)
                .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.85)))
                .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(ArmyUIPalette.panelOuterBorder.opacity(0.7), lineWidth: 1.1 * scale))

                let totalSupplies = engine.supplyInventory.values.reduce(0, +)
                Text("Độ bền: \(engine.durability)/100 · Đồ mặc: \(engine.ownedPartIds.count) · Vật phẩm: \(totalSupplies)")
                    .font(.system(size: 8.0 * scale, weight: .bold, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)

                HStack(spacing: 5.0 * scale) {
                    ArmyMiniPillButton(title: "Nón", isLit: engine.loadout.hatPartId >= 0, scale: scale) {
                        if engine.loadout.hatPartId >= 0 {
                            engine.loadout.hatPartId = -1
                        } else if let r = rig, !r.armorSets.isEmpty {
                            let idx = engine.loadout.matchedArmorSetIndex(in: r)
                            engine.loadout.hatPartId = r.armorSets[idx].hat
                        }
                    }
                    ArmyMiniPillButton(title: "Balo", isLit: engine.loadout.bagPartId >= 0, scale: scale) {
                        if engine.loadout.bagPartId >= 0 {
                            engine.loadout.bagPartId = -1
                        } else if let r = rig, !r.armorSets.isEmpty {
                            let idx = engine.loadout.matchedArmorSetIndex(in: r)
                            engine.loadout.bagPartId = r.armorSets[idx].bag
                        }
                    }
                    ArmyMiniPillButton(title: "Aura: \(engine.loadout.aura.shortLabel)", isLit: engine.loadout.aura != .none, scale: scale) {
                        let owned = ArmyAuraKind.allCases.filter { engine.ownedAuras.contains($0) }
                        if let curIdx = owned.firstIndex(of: engine.loadout.aura), !owned.isEmpty {
                            engine.loadout.aura = owned[(curIdx + 1) % owned.count]
                        }
                    }
                }
                Spacer()
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - 5. Tiến sĩ: Đục Lỗ 1-4 (Ảnh Búa & Lỗ gốc) & Khảm Ngọc
    private var scientistSocketContent: some View {
        let state = engine.slotSockets[selectedSocketSlot] ?? ArmySlotSocketState()
        let unlockCost = state.unlockedSockets == 3 ? 60 : 25
        let unlockTitle = state.unlockedSockets < 4 ? "Đục lỗ (\(unlockCost) Ngọc)" : "Đủ 4 lỗ"
        let hammerFile = state.unlockedSockets == 3 ? "ui_hammer1.png" : "ui_hammer0.png"

        return VStack(spacing: 6.0 * scale) {
            HStack(spacing: 4.5 * scale) {
                ForEach(ArmyEquipSlotKind.allCases) { slot in
                    ArmyMiniPillButton(title: slot.rawValue, isLit: selectedSocketSlot == slot, scale: scale) {
                        selectedSocketSlot = slot
                    }
                }
            }

            HStack(spacing: 8.0 * scale) {
                VStack(alignment: .leading, spacing: 5.5 * scale) {
                    HStack(spacing: 5.0 * scale) {
                        if let hImg = store.effectImage(named: hammerFile) {
                            Image(uiImage: hImg)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 18.0 * scale, height: 18.0 * scale)
                        }
                        Text("\(selectedSocketSlot.rawValue) · Đã đục \(state.unlockedSockets)/4 lỗ")
                            .font(.system(size: 9.2 * scale, weight: .heavy, design: .rounded))
                            .foregroundColor(ArmyUIPalette.darkText)
                    }

                    HStack(spacing: 6.0 * scale) {
                        ForEach(0..<4, id: \.self) { idx in
                            let isUnlocked = idx < state.unlockedSockets
                            let gem: ArmyGemType? = idx < state.gems.count ? state.gems[idx] : nil
                            let gemLabel = gem?.shortName ?? (isUnlocked ? "Lỗ \(idx + 1)" : "Khóa")
                            VStack(spacing: 2.0 * scale) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 6.0 * scale)
                                        .fill(isUnlocked ? ArmyUIPalette.tealEdge : ArmyUIPalette.inputFillTop)
                                    if let sockImg = store.effectImage(named: "ui_socket.png"), isUnlocked && gem == nil {
                                        Image(uiImage: sockImg)
                                            .resizable()
                                            .scaledToFit()
                                            .padding(4.0 * scale)
                                    } else {
                                        Text(gem != nil ? "◆" : "🔒")
                                            .font(.system(size: 12.0 * scale, weight: .heavy))
                                            .foregroundColor(gem != nil ? Color.yellow : .white)
                                    }
                                }
                                .frame(width: 34.0 * scale, height: 34.0 * scale)
                                .overlay(RoundedRectangle(cornerRadius: 6.0 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.2 * scale))

                                Text(gemLabel)
                                    .font(.system(size: 6.8 * scale, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyUIPalette.darkText)
                                    .lineLimit(1)
                            }
                        }
                    }

                    HStack(spacing: 5.0 * scale) {
                        ArmyMiniPillButton(title: unlockTitle, isLit: state.unlockedSockets < 4, scale: scale) {
                            engine.unlockSocket(for: selectedSocketSlot)
                        }
                        if !state.gems.isEmpty {
                            ArmyMiniPillButton(title: "Tháo ngọc", isLit: false, scale: scale) {
                                engine.clearSockets(for: selectedSocketSlot)
                            }
                        }
                    }
                    Spacer()
                }
                .padding(7.0 * scale)
                .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.85)))
                .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(ArmyUIPalette.panelOuterBorder.opacity(0.75), lineWidth: 1.1 * scale))

                ScrollView(.vertical, showsIndicators: true) {
                    VStack(spacing: 4.5 * scale) {
                        ForEach(ArmyGemType.allCases) { gem in
                            HStack {
                                Text(gem.rawValue)
                                    .font(.system(size: 8.4 * scale, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyUIPalette.darkText)
                                    .lineLimit(1)
                                Spacer()
                                ArmyMiniPillButton(title: "Khảm (\(gem.gemCost) Ngọc)", isLit: true, scale: scale) {
                                    engine.socketGem(gem, into: selectedSocketSlot)
                                }
                            }
                            .padding(5.5 * scale)
                            .background(RoundedRectangle(cornerRadius: 7.0 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.88)))
                            .overlay(RoundedRectangle(cornerRadius: 7.0 * scale).stroke(ArmyUIPalette.panelOuterBorder.opacity(0.7), lineWidth: 1.0 * scale))
                        }
                    }
                }
            }
        }
    }

    // MARK: - 6. Thủ quỹ: Kho bạc & Trợ cấp
    private var treasurerBankContent: some View {
        VStack(spacing: 10.0 * scale) {
            HStack(spacing: 10.0 * scale) {
                VStack(spacing: 4.0 * scale) {
                    HStack(spacing: 4.0 * scale) {
                        if let gImg = store.effectImage(named: "ui_gold.png") {
                            Image(uiImage: gImg).resizable().scaledToFit().frame(width: 14.0 * scale, height: 14.0 * scale)
                        }
                        Text("QUỸ XU HIỆN CÓ")
                            .font(.system(size: 8.5 * scale, weight: .heavy, design: .rounded))
                            .foregroundColor(ArmyUIPalette.placeholderText)
                    }
                    Text("\(engine.gold) Xu")
                        .font(.system(size: 16.0 * scale, weight: .black, design: .monospaced))
                        .foregroundColor(ArmyUIPalette.darkText)
                }
                .frame(maxWidth: .infinity)
                .padding(10.0 * scale)
                .background(RoundedRectangle(cornerRadius: 8.5 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.88)))
                .overlay(RoundedRectangle(cornerRadius: 8.5 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.4 * scale))

                VStack(spacing: 4.0 * scale) {
                    HStack(spacing: 4.0 * scale) {
                        if let dImg = store.effectImage(named: "ui_gem.png") {
                            Image(uiImage: dImg).resizable().scaledToFit().frame(width: 14.0 * scale, height: 14.0 * scale)
                        }
                        Text("QUỸ NGỌC HIỆN CÓ")
                            .font(.system(size: 8.5 * scale, weight: .heavy, design: .rounded))
                            .foregroundColor(ArmyUIPalette.placeholderText)
                    }
                    Text("\(engine.gems) Ngọc")
                        .font(.system(size: 16.0 * scale, weight: .black, design: .monospaced))
                        .foregroundColor(ArmyUIPalette.darkText)
                }
                .frame(maxWidth: .infinity)
                .padding(10.0 * scale)
                .background(RoundedRectangle(cornerRadius: 8.5 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.88)))
                .overlay(RoundedRectangle(cornerRadius: 8.5 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.4 * scale))
            }

            Button(action: { engine.claimDailyAllowance() }) {
                Text("Nhận Trợ Cấp (+30.000 Xu · +250 Ngọc · +800 EXP)")
                    .font(.system(size: 9.5 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 30.0 * scale)
                    .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.startTop))
                    .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.6 * scale))
            }
            .buttonStyle(.plain)

            HStack(spacing: 8.0 * scale) {
                Button(action: { engine.exchangeGemsToGold() }) {
                    Text("Đổi 10 Ngọc → 3.000 Xu")
                        .font(.system(size: 9.5 * scale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 28.0 * scale)
                        .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.goldBtnTop))
                        .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.4 * scale))
                }
                .buttonStyle(.plain)

                Button(action: { engine.exchangeGoldToGems() }) {
                    Text("Đổi 3.000 Xu → 10 Ngọc")
                        .font(.system(size: 9.5 * scale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 28.0 * scale)
                        .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.goldBtnTop))
                        .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.4 * scale))
                }
                .buttonStyle(.plain)
            }
            Spacer()
        }
    }

    // MARK: - 7. Gián điệp: Chợ Đen & Hòm Bí Ẩn (Quay trúng Súng VIP / Giáp IV-V / Tóc Anime & Noel)
    private var spyGachaContent: some View {
        VStack(spacing: 8.0 * scale) {
            HStack(spacing: 7.0 * scale) {
                gachaChestCard(
                    title: "Rương Súng VIP",
                    desc: "Printstream, Kim Cương, Doppler, 40k, Súng Noel...",
                    cost: 50
                ) {
                    lastChestReward = engine.openBlackMarketChest(tier: 0)
                }

                gachaChestCard(
                    title: "Rương Giáp IV–V",
                    desc: "Trọn bộ SWAT/SAS/SEAL/DELTA/CYBER cấp cao",
                    cost: 75
                ) {
                    lastChestReward = engine.openBlackMarketChest(tier: 1)
                }

                gachaChestCard(
                    title: "Rương Tóc Hiếm",
                    desc: "Sôngôku, Broly, Naruto, Ultra Instinct, Tóc Noel...",
                    cost: 90
                ) {
                    lastChestReward = engine.openBlackMarketChest(tier: 2)
                }
            }

            if let rw = lastChestReward {
                HStack(spacing: 10.0 * scale) {
                    if let uiImg = store.thumbnailImage(forPartId: rw.partId) {
                        Image(uiImage: uiImg)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 34.0 * scale, height: 34.0 * scale)
                            .padding(3.0 * scale)
                            .background(RoundedRectangle(cornerRadius: 6.5 * scale).fill(ArmyUIPalette.tealEdge))
                    }
                    VStack(alignment: .leading, spacing: 2.0 * scale) {
                        Text("Vừa mở trúng: \(rw.title)")
                            .font(.system(size: 10.0 * scale, weight: .heavy, design: .rounded))
                            .foregroundColor(ArmyUIPalette.darkText)
                        Text("Đã lưu vào hành trang sở hữu!")
                            .font(.system(size: 8.2 * scale, weight: .semibold, design: .rounded))
                            .foregroundColor(ArmyUIPalette.placeholderText)
                    }
                    Spacer()
                    ArmyMiniPillButton(title: "Mặc ngay!", isLit: true, scale: scale) {
                        engine.buyOrEquip(partId: rw.partId, slot: rw.slot, isHair: rw.isHair, price: 0, displayName: rw.title)
                    }
                }
                .padding(8.0 * scale)
                .background(RoundedRectangle(cornerRadius: 8.5 * scale).fill(ArmyUIPalette.goldBtnTopRim.opacity(0.92)))
                .overlay(RoundedRectangle(cornerRadius: 8.5 * scale).stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.6 * scale))
            } else {
                Text("Chọn 1 trong 3 loại rương bí ẩn phía trên để quay nhận vật phẩm VIP bằng Ngọc.")
                    .font(.system(size: 8.8 * scale, weight: .semibold, design: .rounded))
                    .foregroundColor(ArmyUIPalette.placeholderText)
                    .padding(.top, 8.0 * scale)
            }
            Spacer()
        }
    }

    private func gachaChestCard(title: String, desc: String, cost: Int, onOpen: @escaping () -> Void) -> some View {
        VStack(spacing: 5.0 * scale) {
            Text(title)
                .font(.system(size: 9.6 * scale, weight: .heavy, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)
                .multilineTextAlignment(.center)
            Text(desc)
                .font(.system(size: 7.6 * scale, weight: .semibold, design: .rounded))
                .foregroundColor(ArmyUIPalette.placeholderText)
                .multilineTextAlignment(.center)
                .lineLimit(3)
            Spacer(minLength: 2.0)
            Button(action: {
                let impact = UIImpactFeedbackGenerator(style: .medium)
                impact.impactOccurred()
                onOpen()
            }) {
                Text("Mở (\(cost) Ngọc)")
                    .font(.system(size: 8.8 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .frame(maxWidth: .infinity)
                    .frame(height: 24.0 * scale)
                    .background(RoundedRectangle(cornerRadius: 6.5 * scale).fill(ArmyUIPalette.startTop))
                    .overlay(RoundedRectangle(cornerRadius: 6.5 * scale).stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.4 * scale))
            }
            .buttonStyle(.plain)
        }
        .padding(7.5 * scale)
        .frame(maxWidth: .infinity)
        .frame(height: 112.0 * scale)
        .background(RoundedRectangle(cornerRadius: 8.5 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.90)))
        .overlay(RoundedRectangle(cornerRadius: 8.5 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.4 * scale))
    }
}
