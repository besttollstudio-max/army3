import SwiftUI
import UIKit

/// Bảng tính năng phong cách mật ong Army 3 mở trực tiếp khi tương tác với 7 NPC Sảnh Chính.
struct ArmyNPCFeatureSheet: View {
    let npc: ArmyLobbyNPC
    @ObservedObject var engine: BrickLobbyEngine
    let scale: CGFloat
    let onClose: () -> Void

    @State private var shopTab: ArmySelectWardrobeTab = .weapon
    @State private var intelSubTab: Int = 0
    @State private var mapSubTab: Int = 0
    @State private var selectedSocketSlot: ArmyEquipSlotKind = .weapon
    @State private var lastChestReward: ArmyChestReward? = nil

    private var store: ArmyCharacterAssetStore { ArmyCharacterAssetStore.shared }
    private var rig: ArmyOriginalRigData? { store.rig }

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

                VStack(spacing: 7.0 * scale) {
                    // Header với ảnh thật của NPC + tên + Xu/Ngọc + nút Đóng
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

                        VStack(alignment: .leading, spacing: 1.5 * scale) {
                            Text("\(npc.name) · \(npc.roleTitle)")
                                .font(.system(size: 11.2 * scale, weight: .heavy, design: .rounded))
                                .foregroundColor(ArmyUIPalette.darkText)
                                .lineLimit(1)

                            Text("Xu: \(engine.gold)  ·  Ngọc: \(engine.gems)  ·  \(engine.currentRank.name)")
                                .font(.system(size: 8.8 * scale, weight: .bold, design: .monospaced))
                                .foregroundColor(ArmyUIPalette.placeholderText)
                                .lineLimit(1)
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

                    // Nội dung tính năng riêng theo từng NPC
                    Group {
                        switch npc.kind {
                        case .quartermaster:
                            quartermasterShopContent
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
                .padding(11.0 * scale)

                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 2.2 * scale)
            }
            .frame(width: 465.0 * scale, height: 282.0 * scale)
            .shadow(color: Color.black.opacity(0.50), radius: 10.0 * scale, x: 0.0, y: 5.0 * scale)
        }
    }

    // MARK: - 1. Quân nhu: Cửa hàng Súng (19), Tóc/Đầu (7), Áo (25), Quần (25), Nón (27), Balo (30)
    private var quartermasterShopContent: some View {
        VStack(spacing: 6.0 * scale) {
            HStack(spacing: 4.5 * scale) {
                ForEach(ArmySelectWardrobeTab.allCases) { tab in
                    ArmyMiniPillButton(title: tab.rawValue, isLit: shopTab == tab, scale: scale) {
                        shopTab = tab
                    }
                }
            }

            ScrollView(.vertical, showsIndicators: true) {
                LazyVGrid(
                    columns: [
                        GridItem(.flexible(), spacing: 5.0 * scale),
                        GridItem(.flexible(), spacing: 5.0 * scale),
                        GridItem(.flexible(), spacing: 5.0 * scale)
                    ],
                    spacing: 5.0 * scale
                ) {
                    switch shopTab {
                    case .weapon:
                        ForEach(rig?.weapons ?? []) { w in
                            shopItemCard(
                                title: w.name,
                                sub: "ATK \(w.dmg) · \(w.bullets) đạn",
                                partId: w.partId,
                                price: w.price,
                                isEquipped: engine.loadout.weaponPartId == w.partId
                            ) {
                                engine.buyOrEquip(partId: w.partId, slot: .weapon, price: w.price, displayName: w.name)
                            }
                        }

                    case .hair:
                        ForEach(rig?.hairs ?? []) { h in
                            shopItemCard(
                                title: h.name,
                                sub: h.partId >= 100 ? "Đầu đặc biệt" : "Thời trang",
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
                    }
                }
                .padding(.vertical, 2.0 * scale)
            }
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
                            .font(.system(size: 8.6 * scale, weight: .heavy, design: .rounded))
                            .foregroundColor(ArmyUIPalette.darkText)
                            .lineLimit(1)
                        Text(sub)
                            .font(.system(size: 7.4 * scale, weight: .semibold, design: .rounded))
                            .foregroundColor(ArmyUIPalette.placeholderText)
                            .lineLimit(1)
                    }
                    Spacer(minLength: 0.0)
                }

                Text(actionText)
                    .font(.system(size: 8.0 * scale, weight: .heavy, design: .rounded))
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

    // MARK: - 2. Tình báo: Nhiệm Vụ Ngày & 11 Boss gốc từ dataMap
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
                                Button(action: {
                                    engine.claimMission(m.id)
                                }) {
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
                                    Text("ID #\(bossMap.id) · +4.500 Xu · +500 EXP")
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
                    title: engine.firingRangeEnabled ? "Tập bắn sảnh: Bật" : "Tập bắn sảnh: Tắt",
                    isLit: engine.firingRangeEnabled,
                    scale: scale
                ) {
                    engine.firingRangeEnabled.toggle()
                    engine.showToast(engine.firingRangeEnabled ? "Đã bật đạn tập bắn trên sảnh!" : "Đã tắt đạn tập bắn.")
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

    // MARK: - 4. Đại úy: Quân hàm dataLevel (111 cấp) + Tổng chỉ số + Hành trang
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

                // Thanh tiến độ EXP quân hàm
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
                Text("TỔNG CHỈ SỐ CHIẾN ĐẤU (ĐỒ + NGỌC)")
                    .font(.system(size: 9.0 * scale, weight: .heavy, design: .rounded))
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

                Text("Độ bền trang bị: \(engine.durability)/100  ·  Đã sở hữu: \(engine.ownedPartIds.count) món")
                    .font(.system(size: 8.2 * scale, weight: .bold, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)

                HStack(spacing: 6.0 * scale) {
                    ArmyMiniPillButton(title: "Tháo/Đội Nón", isLit: engine.loadout.hatPartId >= 0, scale: scale) {
                        if engine.loadout.hatPartId >= 0 {
                            engine.loadout.hatPartId = -1
                        } else if let r = rig, !r.armorSets.isEmpty {
                            let idx = engine.loadout.matchedArmorSetIndex(in: r)
                            engine.loadout.hatPartId = r.armorSets[idx].hat
                        }
                    }
                    ArmyMiniPillButton(title: "Tháo/Đeo Balo", isLit: engine.loadout.bagPartId >= 0, scale: scale) {
                        if engine.loadout.bagPartId >= 0 {
                            engine.loadout.bagPartId = -1
                        } else if let r = rig, !r.armorSets.isEmpty {
                            let idx = engine.loadout.matchedArmorSetIndex(in: r)
                            engine.loadout.bagPartId = r.armorSets[idx].bag
                        }
                    }
                }
                Spacer()
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - 5. Tiến sĩ: Đục Lỗ 1-4 & Khảm Ngọc tăng chỉ số thật
    private var scientistSocketContent: some View {
        let state = engine.slotSockets[selectedSocketSlot] ?? ArmySlotSocketState()

        return VStack(spacing: 6.0 * scale) {
            HStack(spacing: 4.5 * scale) {
                ForEach(ArmyEquipSlotKind.allCases) { slot in
                    ArmyMiniPillButton(title: slot.rawValue, isLit: selectedSocketSlot == slot, scale: scale) {
                        selectedSocketSlot = slot
                    }
                }
            }

            HStack(spacing: 8.0 * scale) {
                // Trái: Trạng thái 4 lỗ trên món đang chọn
                VStack(alignment: .leading, spacing: 5.0 * scale) {
                    Text("\(selectedSocketSlot.rawValue) · Đã đục \(state.unlockedSockets)/4 lỗ")
                        .font(.system(size: 9.2 * scale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)

                    HStack(spacing: 6.0 * scale) {
                        ForEach(0..<4, id: \.self) { idx in
                            let isUnlocked = idx < state.unlockedSockets
                            let gem: ArmyGemType? = idx < state.gems.count ? state.gems[idx] : nil
                            let gemSymbol = gem != nil ? "◆" : (isUnlocked ? "○" : "🔒")
                            let gemLabel = gem?.shortName ?? (isUnlocked ? "Lỗ \(idx + 1)" : "Khóa")
                            VStack(spacing: 2.0 * scale) {
                                ZStack {
                                    RoundedRectangle(cornerRadius: 6.0 * scale)
                                        .fill(isUnlocked ? ArmyUIPalette.tealEdge : ArmyUIPalette.inputFillTop)
                                    Text(gemSymbol)
                                        .font(.system(size: 12.0 * scale, weight: .heavy))
                                        .foregroundColor(gem != nil ? Color.yellow : .white)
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

                    let unlockCost = state.unlockedSockets == 3 ? 60 : 25
                    let unlockTitle = state.unlockedSockets < 4 ? "Đục lỗ (\(unlockCost) Ngọc)" : "Đủ 4 lỗ"
                    HStack(spacing: 5.0 * scale) {
                        ArmyMiniPillButton(
                            title: unlockTitle,
                            isLit: state.unlockedSockets < 4,
                            scale: scale
                        ) {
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

                // Phải: Danh sách ngọc để khảm
                ScrollView(.vertical, showsIndicators: true) {
                    VStack(spacing: 4.5 * scale) {
                        ForEach(ArmyGemType.allCases) { gem in
                            HStack {
                                Text(gem.rawValue)
                                    .font(.system(size: 8.4 * scale, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyUIPalette.darkText)
                                    .lineLimit(1)
                                Spacer()
                                ArmyMiniPillButton(title: "Khảm (\(gem.gemCost)💎)", isLit: true, scale: scale) {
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

    // MARK: - 6. Thủ quỹ: Kho bạc, Trợ cấp & Đổi Xu/Ngọc
    private var treasurerBankContent: some View {
        VStack(spacing: 10.0 * scale) {
            HStack(spacing: 10.0 * scale) {
                VStack(spacing: 3.0 * scale) {
                    Text("QUỸ XU HIỆN CÓ")
                        .font(.system(size: 8.5 * scale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.placeholderText)
                    Text("\(engine.gold) Xu")
                        .font(.system(size: 16.0 * scale, weight: .black, design: .monospaced))
                        .foregroundColor(ArmyUIPalette.darkText)
                }
                .frame(maxWidth: .infinity)
                .padding(10.0 * scale)
                .background(RoundedRectangle(cornerRadius: 8.5 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.88)))
                .overlay(RoundedRectangle(cornerRadius: 8.5 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.4 * scale))

                VStack(spacing: 3.0 * scale) {
                    Text("QUỸ NGỌC HIỆN CÓ")
                        .font(.system(size: 8.5 * scale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.placeholderText)
                    Text("\(engine.gems) Ngọc")
                        .font(.system(size: 16.0 * scale, weight: .black, design: .monospaced))
                        .foregroundColor(ArmyUIPalette.darkText)
                }
                .frame(maxWidth: .infinity)
                .padding(10.0 * scale)
                .background(RoundedRectangle(cornerRadius: 8.5 * scale).fill(ArmyUIPalette.goldBtnTop.opacity(0.88)))
                .overlay(RoundedRectangle(cornerRadius: 8.5 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.4 * scale))
            }

            HStack(spacing: 8.0 * scale) {
                Button(action: { engine.claimDailyAllowance() }) {
                    Text("Nhận Trợ Cấp (+15.000 Xu · +150 Ngọc · +600 EXP)")
                        .font(.system(size: 9.5 * scale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 30.0 * scale)
                        .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.startTop))
                        .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.6 * scale))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8.0 * scale) {
                Button(action: { engine.exchangeGemsToGold() }) {
                    Text("Đổi 10 Ngọc → 2.500 Xu")
                        .font(.system(size: 9.5 * scale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .frame(maxWidth: .infinity)
                        .frame(height: 28.0 * scale)
                        .background(RoundedRectangle(cornerRadius: 8.0 * scale).fill(ArmyUIPalette.goldBtnTop))
                        .overlay(RoundedRectangle(cornerRadius: 8.0 * scale).stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.4 * scale))
                }
                .buttonStyle(.plain)

                Button(action: { engine.exchangeGoldToGems() }) {
                    Text("Đổi 2.500 Xu → 10 Ngọc")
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

    // MARK: - 7. Gián điệp: Chợ Đen & Hòm Bí Ẩn (Gacha mở đồ hiếm)
    private var spyGachaContent: some View {
        VStack(spacing: 8.0 * scale) {
            HStack(spacing: 7.0 * scale) {
                gachaChestCard(
                    title: "Rương Súng Hiếm",
                    desc: "RPG-7, M134 Mini, M1 Carbine, Lazer Alpha...",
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
                    title: "Rương Đặc Biệt",
                    desc: "Đầu Ultron, Hawkeye, Nón IS, Balo Công Nghệ",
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
                Text("Chọn 1 trong 3 loại rương bí ẩn phía trên để quay nhận vật phẩm hiếm bằng Ngọc.")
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
