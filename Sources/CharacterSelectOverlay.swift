import SwiftUI
import UIKit

enum ArmyUIPalette {
    static let panelTop = Color(red: 234.0 / 255.0, green: 175.0 / 255.0, blue: 46.0 / 255.0)
    static let panelMid = Color(red: 222.0 / 255.0, green: 159.0 / 255.0, blue: 36.0 / 255.0)
    static let panelBottom = Color(red: 208.0 / 255.0, green: 136.0 / 255.0, blue: 30.0 / 255.0)
    static let panelInnerBevel = Color(red: 247.0 / 255.0, green: 214.0 / 255.0, blue: 114.0 / 255.0)
    static let panelOuterBorder = Color(red: 96.0 / 255.0, green: 46.0 / 255.0, blue: 8.0 / 255.0)

    static let inputFillTop = Color(red: 192.0 / 255.0, green: 132.0 / 255.0, blue: 34.0 / 255.0)
    static let inputFillBottom = Color(red: 212.0 / 255.0, green: 152.0 / 255.0, blue: 48.0 / 255.0)
    static let inputTopShadow = Color(red: 128.0 / 255.0, green: 76.0 / 255.0, blue: 12.0 / 255.0)
    static let inputBottomLip = Color(red: 245.0 / 255.0, green: 205.0 / 255.0, blue: 108.0 / 255.0)

    static let tealOuterBorder = Color(red: 9.0 / 255.0, green: 101.0 / 255.0, blue: 122.0 / 255.0)
    static let tealInnerRim = Color(red: 101.0 / 255.0, green: 228.0 / 255.0, blue: 243.0 / 255.0)
    static let tealCenter = Color(red: 45.0 / 255.0, green: 161.0 / 255.0, blue: 184.0 / 255.0)
    static let tealEdge = Color(red: 28.0 / 255.0, green: 130.0 / 255.0, blue: 155.0 / 255.0)

    static let goldBtnTop = Color(red: 248.0 / 255.0, green: 192.0 / 255.0, blue: 50.0 / 255.0)
    static let goldBtnMid = Color(red: 240.0 / 255.0, green: 175.0 / 255.0, blue: 42.0 / 255.0)
    static let goldBtnBottom = Color(red: 232.0 / 255.0, green: 158.0 / 255.0, blue: 34.0 / 255.0)
    static let goldBtnTopRim = Color(red: 255.0 / 255.0, green: 224.0 / 255.0, blue: 122.0 / 255.0)
    static let goldBtnBottomLip = Color(red: 196.0 / 255.0, green: 112.0 / 255.0, blue: 24.0 / 255.0)

    static let orangePressedTop = Color(red: 204.0 / 255.0, green: 64.0 / 255.0, blue: 4.0 / 255.0)
    static let orangePressedMid = Color(red: 240.0 / 255.0, green: 100.0 / 255.0, blue: 9.0 / 255.0)
    static let orangePressedBottom = Color(red: 251.0 / 255.0, green: 132.0 / 255.0, blue: 12.0 / 255.0)
    static let orangeBtnBorder = Color(red: 108.0 / 255.0, green: 38.0 / 255.0, blue: 4.0 / 255.0)

    static let startTop = Color(red: 253.0 / 255.0, green: 154.0 / 255.0, blue: 18.0 / 255.0)
    static let startMid = Color(red: 249.0 / 255.0, green: 126.0 / 255.0, blue: 15.0 / 255.0)
    static let startBottom = Color(red: 212.0 / 255.0, green: 74.0 / 255.0, blue: 12.0 / 255.0)
    static let startTopRim = Color(red: 255.0 / 255.0, green: 196.0 / 255.0, blue: 82.0 / 255.0)

    static let darkText = Color(red: 64.0 / 255.0, green: 26.0 / 255.0, blue: 4.0 / 255.0)
    static let placeholderText = Color(red: 98.0 / 255.0, green: 48.0 / 255.0, blue: 8.0 / 255.0)
}

enum ArmySelectWardrobeTab: String, CaseIterable, Identifiable {
    case weapon = "Súng"
    case hair = "Tóc/Đầu"
    case body = "Áo"
    case leg = "Quần"
    case hat = "Nón"
    case bag = "Balo"

    var id: String { rawValue }
}

// MARK: - Top-Left Retro Arrow Icon
struct RetroBackArrowIcon: View {
    let scale: CGFloat

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.30)
            let panelWidth: CGFloat = 256.0 * s
            let drawerWidth: CGFloat = 228.0 * s
            let topLead = max(proxy.safeAreaInsets.leading + 10.0, 42.0 * s)
            let topTrail = max(proxy.safeAreaInsets.trailing + 10.0, 26.0 * s)

            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { isNameFocused = false }

                selectTopBar(scale: s, topLead: topLead, topTrail: topTrail)

                VStack {
                    Text("60 FPS · ARMY 3 GỐC v3.1")
                        .font(.system(size: 8.8 * s, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.92))
                        .shadow(color: Color.black.opacity(0.75), radius: 2.0, x: 0.0, y: 1.0)
                        .padding(.top, 5.0 * s)
                    Spacer()
                }
                .allowsHitTesting(false)

                HStack(alignment: .center, spacing: 10.0 * s) {
                    VStack(spacing: 0.0) {
                        selectMainCard(scale: s, panelWidth: panelWidth)

                        Button(action: {
                            isNameFocused = false
                            let impact = UIImpactFeedbackGenerator(style: .medium)
                            impact.impactOccurred()
                            onStart(characterName, loadout)
                        }) {
                            Text("Bắt đầu")
                        }
                        .buttonStyle(ArmyStartButtonStyle(scale: s))
                        .padding(.top, 3.0 * s)
                    }

                    if showWardrobeDrawer {
                        CharacterWardrobeDrawerView(
                            loadout: $loadout,
                            selectedTab: $wardrobeTab,
                            scale: s
                        )
                        .frame(width: drawerWidth, height: 245.0 * s)
                        .transition(.move(edge: .trailing).combined(with: .opacity))
                    }
                }
                .offset(y: isNameFocused ? -24.0 * s : 6.0 * s)
                .animation(.easeOut(duration: 0.20), value: isNameFocused)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
    }

    @ViewBuilder
    private func selectTopBar(scale s: CGFloat, topLead: CGFloat, topTrail: CGFloat) -> some View {
        VStack {
            HStack {
                Button(action: {
                    isNameFocused = false
                    loadout = .defaultStarter
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                }) {
                    RetroBackArrowIcon(scale: s)
                }
                .buttonStyle(ArmyBackButtonStyle(scale: s))

                Spacer()

                Button(action: {
                    isNameFocused = false
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                    withAnimation(.easeInOut(duration: 0.18)) {
                        showWardrobeDrawer.toggle()
                    }
                }) {
                    Text(showWardrobeDrawer ? "Thu gọn kho" : "Kho đồ (19 súng+)")
                        .font(.system(size: 9.5 * s, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .padding(.horizontal, 10.0 * s)
                        .frame(height: 25.0 * s)
                        .background(
                            RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: showWardrobeDrawer
                                            ? [ArmyUIPalette.startTop, ArmyUIPalette.startMid, ArmyUIPalette.startBottom]
                                            : [ArmyUIPalette.goldBtnTop, ArmyUIPalette.goldBtnMid, ArmyUIPalette.goldBtnBottom],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                        )
                        .overlay(
                            RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                                .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 1.6 * s)
                        )
                        .shadow(color: Color.black.opacity(0.38), radius: 3.0 * s, x: 0.0, y: 1.5 * s)
                }
                .buttonStyle(.plain)
            }
            .padding(.top, 10.0 * s)
            .padding(.leading, topLead)
            .padding(.trailing, topTrail)

            Spacer()
        }
    }

    @ViewBuilder
    private func selectMainCard(scale s: CGFloat, panelWidth: CGFloat) -> some View {
        let panelCorner: CGFloat = 12.0 * s
        let stats = currentStats

        ZStack {
            RoundedRectangle(cornerRadius: panelCorner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [ArmyUIPalette.panelTop, ArmyUIPalette.panelMid, ArmyUIPalette.panelBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            RoundedRectangle(cornerRadius: panelCorner - 1.6 * s, style: .continuous)
                .stroke(ArmyUIPalette.panelInnerBevel.opacity(0.90), lineWidth: 1.8 * s)
                .padding(2.0 * s)

            VStack(spacing: 6.5 * s) {
                selectNameField(scale: s)

                HStack(alignment: .bottom, spacing: 8.5 * s) {
                    selectPreviewColumn(scale: s, bullets: stats.bullets)
                    selectButtonsColumn(scale: s)
                }

                selectStatsGrid(scale: s, stats: stats)
            }
            .padding(.horizontal, 11.0 * s)
            .padding(.top, 9.5 * s)
            .padding(.bottom, 10.0 * s)

            RoundedRectangle(cornerRadius: panelCorner, style: .continuous)
                .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 2.1 * s)
        }
        .frame(width: panelWidth)
        .fixedSize(horizontal: false, vertical: true)
        .shadow(color: Color.black.opacity(0.42), radius: 8.0 * s, x: 0.0, y: 4.5 * s)
    }

    @ViewBuilder
    private func selectNameField(scale s: CGFloat) -> some View {
        ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 8.5 * s, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [ArmyUIPalette.inputFillTop, ArmyUIPalette.inputFillBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8.5 * s, style: .continuous)
                        .stroke(ArmyUIPalette.inputTopShadow.opacity(0.55), lineWidth: 1.2 * s)
                )

            if characterName.isEmpty {
                Text("Tên nhân vật")
                    .font(.system(size: 10.8 * s, weight: .semibold, design: .rounded))
                    .foregroundColor(ArmyUIPalette.placeholderText)
                    .padding(.horizontal, 10.0 * s)
                    .allowsHitTesting(false)
            }

            TextField("", text: $characterName)
                .font(.system(size: 10.8 * s, weight: .bold, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)
                .tint(ArmyUIPalette.orangePressedMid)
                .focused($isNameFocused)
                .submitLabel(.done)
                .onSubmit { isNameFocused = false }
                .padding(.horizontal, 10.0 * s)
        }
        .frame(height: 24.0 * s)
    }

    @ViewBuilder
    private func selectPreviewColumn(scale s: CGFloat, bullets: Int) -> some View {
        VStack(spacing: 3.0 * s) {
            Text("Đạn: \(bullets) · \(poseMode.rawValue)")
                .font(.system(size: 8.5 * s, weight: .heavy, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)
                .lineLimit(1)

            ZStack {
                RoundedRectangle(cornerRadius: 9.0 * s, style: .continuous)
                    .fill(ArmyUIPalette.tealOuterBorder)

                RoundedRectangle(cornerRadius: 7.4 * s, style: .continuous)
                    .fill(ArmyUIPalette.tealInnerRim)
                    .padding(1.5 * s)

                RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                    .fill(
                        RadialGradient(
                            colors: [ArmyUIPalette.tealCenter, ArmyUIPalette.tealEdge],
                            center: .center,
                            startRadius: 2.0 * s,
                            endRadius: 48.0 * s
                        )
                    )
                    .padding(3.0 * s)

                ArmyCharacterPreviewView(loadout: loadout, facingRight: facingRight, poseMode: poseMode)
                    .padding(3.0 * s)
                    .clipShape(RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous))

                RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                    .stroke(Color.black.opacity(0.24), lineWidth: 2.0 * s)
                    .blur(radius: 1.3 * s)
                    .clipShape(RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous))
                    .padding(3.0 * s)
            }
            .frame(width: 74.0 * s, height: 74.0 * s)
            .onTapGesture {
                let impact = UIImpactFeedbackGenerator(style: .light)
                impact.impactOccurred()
                facingRight.toggle()
            }

            HStack(spacing: 3.0 * s) {
                ArmyMiniPillButton(title: "Tư thế", isLit: false, scale: s) {
                    cyclePoseMode()
                }
                ArmyMiniPillButton(title: "Ngẫu nhiên", isLit: false, scale: s) {
                    randomizeLoadout()
                }
            }
            .frame(width: 74.0 * s)
        }
    }

    @ViewBuilder
    private func selectButtonsColumn(scale s: CGFloat) -> some View {
        let totalHairs = rig?.hairs.count ?? 7
        let totalArmors = rig?.armorSets.count ?? 25
        let totalWeapons = rig?.weapons.count ?? 19

        VStack(spacing: 4.5 * s) {
            ArmyOptionSelectorButton(
                title: currentHairLabel,
                badgeText: "\(currentHairIndex + 1)/\(totalHairs)",
                isActive: activeRow == 0,
                scale: s
            ) { delta in
                isNameFocused = false
                stepHair(delta)
            }

            ArmyOptionSelectorButton(
                title: currentArmorLabel,
                badgeText: "\(currentArmorIndex + 1)/\(totalArmors)",
                isActive: activeRow == 1,
                scale: s
            ) { delta in
                isNameFocused = false
                stepArmorLine(delta)
            }

            ArmyOptionSelectorButton(
                title: currentWeaponLabel,
                badgeText: "\(currentWeaponIndex + 1)/\(totalWeapons)",
                isActive: activeRow == 2,
                scale: s
            ) { delta in
                isNameFocused = false
                stepWeapon(delta)
            }

            HStack(spacing: 3.5 * s) {
                ArmyMiniPillButton(title: "Cấp +", isLit: false, scale: s) {
                    isNameFocused = false
                    stepArmorTier()
                }
                ArmyMiniPillButton(
                    title: loadout.hatPartId >= 0 ? "Nón ✓" : "Nón",
                    isLit: loadout.hatPartId >= 0,
                    scale: s
                ) {
                    isNameFocused = false
                    toggleHat()
                }
                ArmyMiniPillButton(
                    title: loadout.bagPartId >= 0 ? "Balo ✓" : "Balo",
                    isLit: loadout.bagPartId >= 0,
                    scale: s
                ) {
                    isNameFocused = false
                    toggleBag()
                }
            }
        }
        .frame(maxWidth: .infinity)
    }

    @ViewBuilder
    private func selectStatsGrid(scale s: CGFloat, stats: ArmyCharacterStats) -> some View {
        VStack(spacing: 3.5 * s) {
            HStack(spacing: 5.0 * s) {
                ArmyStatItemView(iconName: "StatIconHeart", valueText: "\(stats.hp)", scale: s)
                ArmyStatItemView(iconName: "StatIconShield", valueText: "\(stats.def)", scale: s)
                ArmyStatItemView(iconName: "StatIconWeapon", valueText: "\(stats.atk)", scale: s)
            }
            HStack(spacing: 5.0 * s) {
                ArmyStatItemView(iconName: "StatIconStar", valueText: "\(stats.luck)", scale: s)
                ArmyStatItemView(iconName: "StatIconTeam", valueText: "\(stats.team)", scale: s)
                ArmyStatItemView(iconName: "StatIconHourglass", valueText: "\(stats.reload)", scale: s)
            }
        }
    }
}

// MARK: - Kho Đồ Mở Rộng Ngay Trên Màn Chọn Nhân Vật
private struct CharacterWardrobeDrawerView: View {
    @Binding var loadout: ArmyCharacterLoadout
    @Binding var selectedTab: ArmySelectWardrobeTab
    let scale: CGFloat

    private var store: ArmyCharacterAssetStore { ArmyCharacterAssetStore.shared }
    private var rig: ArmyOriginalRigData? { store.rig }

    var body: some View {
        let corner = 11.0 * scale
        ZStack {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: [ArmyUIPalette.panelTop, ArmyUIPalette.panelMid, ArmyUIPalette.panelBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            RoundedRectangle(cornerRadius: corner - 1.5 * scale, style: .continuous)
                .stroke(ArmyUIPalette.panelInnerBevel.opacity(0.88), lineWidth: 1.6 * scale)
                .padding(1.8 * scale)

            VStack(spacing: 5.5 * scale) {
                // 6 Tabs
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 3.5 * scale) {
                        ForEach(ArmySelectWardrobeTab.allCases) { tab in
                            ArmyMiniPillButton(
                                title: tab.rawValue,
                                isLit: selectedTab == tab,
                                scale: scale
                            ) {
                                selectedTab = tab
                            }
                        }
                    }
                }

                // Grid of real sprite items
                ScrollView(.vertical, showsIndicators: true) {
                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 4.5 * scale),
                            GridItem(.flexible(), spacing: 4.5 * scale)
                        ],
                        spacing: 4.5 * scale
                    ) {
                        switch selectedTab {
                        case .weapon:
                            ForEach(rig?.weapons ?? []) { w in
                                wardrobeCell(
                                    title: w.name,
                                    sub: "ATK \(w.dmg) · \(w.bullets)đ",
                                    partId: w.partId,
                                    isSelected: loadout.weaponPartId == w.partId
                                ) {
                                    loadout.weaponPartId = w.partId
                                }
                            }

                        case .hair:
                            ForEach(rig?.hairs ?? []) { h in
                                wardrobeCell(
                                    title: h.name,
                                    sub: h.partId >= 100 ? "Đặc biệt" : "Cơ bản",
                                    partId: h.partId,
                                    isSelected: loadout.hairPartId == h.partId
                                ) {
                                    loadout.hairPartId = h.partId
                                    if h.partId >= 100 { loadout.hatPartId = -1 }
                                }
                            }

                        case .body:
                            ForEach(rig?.armorSets ?? []) { a in
                                wardrobeCell(
                                    title: "Áo \(a.name)",
                                    sub: "HP \(a.hp) · Giáp \(a.def)",
                                    partId: a.body,
                                    isSelected: loadout.bodyPartId == a.body
                                ) {
                                    loadout.bodyPartId = a.body
                                }
                            }

                        case .leg:
                            ForEach(rig?.armorSets ?? []) { a in
                                wardrobeCell(
                                    title: "Quần \(a.name)",
                                    sub: "\(a.line) Cấp \(a.tier)",
                                    partId: a.leg,
                                    isSelected: loadout.legPartId == a.leg
                                ) {
                                    loadout.legPartId = a.leg
                                }
                            }

                        case .hat:
                            ForEach(store.allHatChoices()) { h in
                                wardrobeCell(
                                    title: h.name,
                                    sub: h.partId < 0 ? "Lộ tóc" : "Nón giáp",
                                    partId: h.partId,
                                    isSelected: loadout.hatPartId == h.partId
                                ) {
                                    loadout.hatPartId = h.partId
                                }
                            }

                        case .bag:
                            ForEach(store.allBagChoices()) { b in
                                wardrobeCell(
                                    title: b.name,
                                    sub: b.partId < 0 ? "Gọn nhẹ" : "Phụ kiện",
                                    partId: b.partId,
                                    isSelected: loadout.bagPartId == b.partId
                                ) {
                                    loadout.bagPartId = b.partId
                                }
                            }
                        }
                    }
                    .padding(.vertical, 2.0 * scale)
                }
            }
            .padding(8.5 * scale)

            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 2.0 * scale)
        }
        .shadow(color: Color.black.opacity(0.42), radius: 7.0 * scale, x: 0.0, y: 4.0 * scale)
    }

    private func wardrobeCell(
        title: String,
        sub: String,
        partId: Int,
        isSelected: Bool,
        onTap: @escaping () -> Void
    ) -> some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            onTap()
        }) {
            HStack(spacing: 4.0 * scale) {
                ZStack {
                    RoundedRectangle(cornerRadius: 5.0 * scale, style: .continuous)
                        .fill(ArmyUIPalette.tealEdge.opacity(0.85))
                    if let uiImg = store.thumbnailImage(forPartId: partId) {
                        Image(uiImage: uiImg)
                            .resizable()
                            .scaledToFit()
                            .padding(2.0 * scale)
                    } else {
                        Text("—")
                            .font(.system(size: 10.0 * scale, weight: .bold))
                            .foregroundColor(.white.opacity(0.8))
                    }
                }
                .frame(width: 24.0 * scale, height: 24.0 * scale)

                VStack(alignment: .leading, spacing: 1.0 * scale) {
                    Text(title)
                        .font(.system(size: 8.2 * scale, weight: .heavy, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .lineLimit(1)
                    Text(sub)
                        .font(.system(size: 7.0 * scale, weight: .semibold, design: .rounded))
                        .foregroundColor(ArmyUIPalette.placeholderText)
                        .lineLimit(1)
                }
                Spacer(minLength: 0.0)
            }
            .padding(4.0 * scale)
            .background(
                RoundedRectangle(cornerRadius: 7.0 * scale, style: .continuous)
                    .fill(
                        isSelected
                            ? ArmyUIPalette.orangePressedBottom.opacity(0.92)
                            : ArmyUIPalette.goldBtnTop.opacity(0.85)
                    )
            )
            .overlay(
                RoundedRectangle(cornerRadius: 7.0 * scale, style: .continuous)
                    .stroke(isSelected ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder.opacity(0.75), lineWidth: isSelected ? 1.6 * scale : 1.0 * scale)
            )
        }
        .buttonStyle(.plain)
    }
}
