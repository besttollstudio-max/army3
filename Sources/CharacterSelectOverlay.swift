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
        HStack(spacing: 1.8 * scale) {
            Canvas { context, size in
                let w = size.width
                let h = size.height
                var arrow = Path()
                arrow.move(to: CGPoint(x: 0.0, y: h * 0.5))
                arrow.addLine(to: CGPoint(x: w * 0.48, y: 0.0))
                arrow.addLine(to: CGPoint(x: w * 0.48, y: h * 0.28))
                arrow.addLine(to: CGPoint(x: w, y: h * 0.28))
                arrow.addLine(to: CGPoint(x: w, y: h * 0.72))
                arrow.addLine(to: CGPoint(x: w * 0.48, y: h * 0.72))
                arrow.addLine(to: CGPoint(x: w * 0.48, y: h))
                arrow.closeSubpath()
                context.fill(arrow, with: .color(Color(red: 24.0 / 255.0, green: 12.0 / 255.0, blue: 4.0 / 255.0)))
            }
            .frame(width: 15.0 * scale, height: 11.0 * scale)

            ForEach(0..<3, id: \.self) { idx in
                RoundedRectangle(cornerRadius: 0.7 * scale)
                    .fill(Color(red: 24.0 / 255.0, green: 12.0 / 255.0, blue: 4.0 / 255.0))
                    .frame(width: (idx == 2 ? 1.5 : 1.9) * scale, height: 6.5 * scale)
            }
        }
    }
}

// MARK: - Compact Rich Gold Back Button
struct ArmyBackButtonStyle: ButtonStyle {
    let scale: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let corner = 7.0 * scale

        ZStack {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: pressed
                            ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedMid, ArmyUIPalette.orangePressedBottom]
                            : [ArmyUIPalette.goldBtnTop, ArmyUIPalette.goldBtnMid, ArmyUIPalette.goldBtnBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            if !pressed {
                VStack {
                    Spacer(minLength: 0.0)
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .fill(ArmyUIPalette.goldBtnBottomLip.opacity(0.65))
                        .frame(height: 3.0 * scale)
                        .padding(.horizontal, 2.0 * scale)
                        .padding(.bottom, 1.2 * scale)
                }
            }

            RoundedRectangle(cornerRadius: corner - 1.2 * scale, style: .continuous)
                .stroke(
                    pressed ? ArmyUIPalette.startTopRim.opacity(0.45) : ArmyUIPalette.goldBtnTopRim.opacity(0.85),
                    lineWidth: 1.2 * scale
                )
                .padding(1.5 * scale)

            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(pressed ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder, lineWidth: 1.8 * scale)

            configuration.label
        }
        .frame(width: 42.0 * scale, height: 26.5 * scale)
        .shadow(color: Color.black.opacity(0.40), radius: 3.0 * scale, x: 0.0, y: 2.0 * scale)
        .scaleEffect(pressed ? 0.93 : 1.0)
        .animation(.easeOut(duration: 0.12), value: pressed)
    }
}

// MARK: - Interactive Rich Gold Selector Button (Chạm trái/phải đổi mục, có số đếm rõ ràng)
struct ArmyOptionSelectorButton: View {
    let title: String
    let badgeText: String
    let isActive: Bool
    let scale: CGFloat
    let onStep: (Int) -> Void

    @State private var isTouching: Bool = false

    private var isOrangeLit: Bool {
        isTouching || isActive
    }

    var body: some View {
        let corner = 8.5 * scale
        let h = 23.5 * scale

        GeometryReader { geo in
            ZStack {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isOrangeLit
                                ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedMid, ArmyUIPalette.orangePressedBottom]
                                : [ArmyUIPalette.goldBtnTop, ArmyUIPalette.goldBtnMid, ArmyUIPalette.goldBtnBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )

                if !isOrangeLit {
                    VStack(spacing: 0.0) {
                        Spacer(minLength: 0.0)
                        RoundedRectangle(cornerRadius: corner, style: .continuous)
                            .fill(ArmyUIPalette.goldBtnBottomLip.opacity(0.55))
                            .frame(height: 2.6 * scale)
                            .padding(.horizontal, 2.0 * scale)
                            .padding(.bottom, 1.0 * scale)
                    }
                }

                RoundedRectangle(cornerRadius: corner - 1.2 * scale, style: .continuous)
                    .stroke(
                        isOrangeLit
                            ? Color(red: 255.0 / 255.0, green: 186.0 / 255.0, blue: 62.0 / 255.0).opacity(0.65)
                            : ArmyUIPalette.goldBtnTopRim.opacity(0.80),
                        lineWidth: 1.1 * scale
                    )
                    .padding(1.4 * scale)

                HStack(spacing: 2.0 * scale) {
                    Text("‹")
                        .font(.system(size: 11.5 * scale, weight: .black, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText.opacity(0.8))
                        .frame(width: 12.0 * scale)

                    HStack(spacing: 3.0 * scale) {
                        Text(title)
                            .font(.system(size: 9.8 * scale, weight: .bold, design: .rounded))
                            .foregroundColor(ArmyUIPalette.darkText)
                            .lineLimit(1)
                            .minimumScaleFactor(0.72)

                        Text(badgeText)
                            .font(.system(size: 7.8 * scale, weight: .heavy, design: .monospaced))
                            .foregroundColor(ArmyUIPalette.darkText.opacity(0.75))
                            .lineLimit(1)
                    }
                    .frame(maxWidth: .infinity)

                    Text("›")
                        .font(.system(size: 11.5 * scale, weight: .black, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText.opacity(0.8))
                        .frame(width: 12.0 * scale)
                }
                .padding(.horizontal, 4.0 * scale)

                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(isOrangeLit ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder, lineWidth: 1.55 * scale)
            }
            .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
            .scaleEffect(isTouching ? 0.96 : 1.0)
            .animation(.easeOut(duration: 0.10), value: isTouching)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0.0)
                    .onChanged { _ in
                        if !isTouching { isTouching = true }
                    }
                    .onEnded { value in
                        isTouching = false
                        if abs(value.translation.width) < 38.0 && abs(value.translation.height) < 38.0 {
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                            let step = value.location.x < geo.size.width * 0.32 ? -1 : 1
                            onStep(step)
                        }
                    }
            )
        }
        .frame(height: h)
    }
}

// MARK: - Mini Toggle Pill
struct ArmyMiniPillButton: View {
    let title: String
    let isLit: Bool
    let scale: CGFloat
    let onTap: () -> Void

    var body: some View {
        let corner = 6.5 * scale
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            onTap()
        }) {
            ZStack {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isLit
                                ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedMid, ArmyUIPalette.orangePressedBottom]
                                : [ArmyUIPalette.goldBtnTop, ArmyUIPalette.goldBtnMid, ArmyUIPalette.goldBtnBottom],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .stroke(isLit ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder, lineWidth: 1.3 * scale)
                Text(title)
                    .font(.system(size: 8.5 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.70)
                    .padding(.horizontal, 4.0 * scale)
            }
            .frame(height: 18.5 * scale)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Rich Tangerine-Orange "Bắt đầu" Button Style
struct ArmyStartButtonStyle: ButtonStyle {
    let scale: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let corner = 9.5 * scale
        let h = 26.5 * scale

        ZStack {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: pressed
                            ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedMid, ArmyUIPalette.orangePressedBottom]
                            : [ArmyUIPalette.startTop, ArmyUIPalette.startMid, ArmyUIPalette.startBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            if !pressed {
                VStack(spacing: 0.0) {
                    Spacer(minLength: 0.0)
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .fill(Color(red: 184.0 / 255.0, green: 52.0 / 255.0, blue: 8.0 / 255.0).opacity(0.60))
                        .frame(height: 3.2 * scale)
                        .padding(.horizontal, 2.0 * scale)
                        .padding(.bottom, 1.0 * scale)
                }
            }

            RoundedRectangle(cornerRadius: corner - 1.2 * scale, style: .continuous)
                .stroke(ArmyUIPalette.startTopRim.opacity(pressed ? 0.35 : 0.72), lineWidth: 1.15 * scale)
                .padding(1.5 * scale)

            configuration.label
                .font(.system(size: 11.5 * scale, weight: .heavy, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)

            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 1.8 * scale)
        }
        .frame(width: 98.0 * scale, height: h)
        .shadow(color: Color.black.opacity(0.42), radius: 3.5 * scale, x: 0.0, y: 2.2 * scale)
        .scaleEffect(pressed ? 0.95 : 1.0)
        .animation(.easeOut(duration: 0.11), value: pressed)
    }
}

// MARK: - Compact Single Stat Tile
struct ArmyStatItemView: View {
    let iconName: String
    let valueText: String
    let scale: CGFloat

    var body: some View {
        HStack(spacing: 3.5 * scale) {
            Image(iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 20.0 * scale, height: 20.0 * scale)

            Text(valueText)
                .font(.system(size: 10.0 * scale, weight: .bold, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 0.0)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Main Character Selection Overlay (Mở đầy đủ 19 Súng + 7 Tóc/Đầu + 25 Bộ Giáp + Mix Đồ Rời + Kho Đồ Trực Quan)
struct CharacterSelectOverlay: View {
    var onStart: (String, ArmyCharacterLoadout) -> Void = { _, _ in }

    @State private var characterName: String = ""
    @State private var activeRow: Int = 2
    @State private var loadout: ArmyCharacterLoadout = .defaultStarter
    @State private var facingRight: Bool = true
    @State private var poseMode: ArmyPreviewPoseMode = .auto
    @State private var showWardrobeDrawer: Bool = false
    @State private var wardrobeTab: ArmySelectWardrobeTab = .weapon
    @FocusState private var isNameFocused: Bool

    private var store: ArmyCharacterAssetStore { ArmyCharacterAssetStore.shared }
    private var rig: ArmyOriginalRigData? { store.rig }

    private var currentHairIndex: Int {
        guard let r = rig else { return 0 }
        return loadout.matchedHairIndex(in: r)
    }

    private var currentArmorIndex: Int {
        guard let r = rig else { return 0 }
        return loadout.matchedArmorSetIndex(in: r)
    }

    private var currentWeaponIndex: Int {
        guard let r = rig else { return 0 }
        return loadout.matchedWeaponIndex(in: r)
    }

    private var currentHairLabel: String {
        guard let r = rig, !r.hairs.isEmpty else { return "Tóc lá cây" }
        return r.hairs[currentHairIndex].short
    }

    private var currentArmorLabel: String {
        guard let r = rig, !r.armorSets.isEmpty else { return "SWAT I" }
        return r.armorSets[currentArmorIndex].name
    }

    private var currentWeaponLabel: String {
        guard let r = rig, !r.weapons.isEmpty else { return "AT4" }
        return r.weapons[currentWeaponIndex].name
    }

    private var currentStats: ArmyCharacterStats {
        guard let r = rig else {
            return ArmyCharacterStats(hp: 400, def: 0, atk: 280, luck: 0, team: 0, reload: 280, bullets: 1)
        }
        return loadout.computedStats(using: r)
    }

    private func stepHair(_ delta: Int) {
        guard let r = rig, !r.hairs.isEmpty else { return }
        let next = (currentHairIndex + delta + r.hairs.count) % r.hairs.count
        loadout.hairPartId = r.hairs[next].partId
        // Nếu chọn đầu Ultron/Hawkeye thì tự cởi nón để nhìn rõ đầu siêu anh hùng
        if next >= 5 { loadout.hatPartId = -1 }
        activeRow = 0
    }

    private func stepArmorLine(_ delta: Int) {
        guard let r = rig, !r.armorSets.isEmpty else { return }
        let cur = currentArmorIndex
        let lineIdx = cur / 5
        let tierOff = cur % 5
        let lineCount = max(1, r.armorSets.count / 5)
        let nextLine = (lineIdx + delta + lineCount) % lineCount
        let target = min(r.armorSets.count - 1, nextLine * 5 + tierOff)
        loadout.applyArmorSet(r.armorSets[target])
        activeRow = 1
    }

    private func stepArmorTier() {
        guard let r = rig, !r.armorSets.isEmpty else { return }
        let cur = currentArmorIndex
        let lineIdx = cur / 5
        let nextTier = (cur % 5 + 1) % 5
        let target = min(r.armorSets.count - 1, lineIdx * 5 + nextTier)
        loadout.applyArmorSet(r.armorSets[target])
        activeRow = 1
    }

    private func stepWeapon(_ delta: Int) {
        guard let r = rig, !r.weapons.isEmpty else { return }
        let next = (currentWeaponIndex + delta + r.weapons.count) % r.weapons.count
        loadout.weaponPartId = r.weapons[next].partId
        activeRow = 2
    }

    private func toggleHat() {
        guard let r = rig, !r.armorSets.isEmpty else { return }
        if loadout.hatPartId >= 0 {
            loadout.hatPartId = -1
        } else {
            loadout.hatPartId = r.armorSets[currentArmorIndex].hat
        }
    }

    private func toggleBag() {
        guard let r = rig, !r.armorSets.isEmpty else { return }
        if loadout.bagPartId >= 0 {
            loadout.bagPartId = -1
        } else {
            loadout.bagPartId = r.armorSets[currentArmorIndex].bag
        }
    }

    private func randomizeLoadout() {
        guard let r = rig, !r.hairs.isEmpty, !r.armorSets.isEmpty, !r.weapons.isEmpty else { return }
        let randHair = r.hairs[Int.random(in: 0..<r.hairs.count)]
        let randSet = r.armorSets[Int.random(in: 0..<r.armorSets.count)]
        let randWeapon = r.weapons[Int.random(in: 0..<r.weapons.count)]
        let useHat = randHair.partId < 100 && Bool.random()
        loadout = ArmyCharacterLoadout(
            hairPartId: randHair.partId,
            bodyPartId: randSet.body,
            legPartId: randSet.leg,
            hatPartId: useHat ? randSet.hat : -1,
            bagPartId: Bool.random() ? randSet.bag : -1,
            weaponPartId: randWeapon.partId
        )
    }

    private func cyclePoseMode() {
        let all = ArmyPreviewPoseMode.allCases
        let idx = all.firstIndex(of: poseMode) ?? 0
        poseMode = all[(idx + 1) % all.count]
    }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.30)
            let panelWidth: CGFloat = 256.0 * s
            let drawerWidth: CGFloat = 228.0 * s
            let panelCorner: CGFloat = 12.0 * s
            let stats = currentStats
            let totalHairs = rig?.hairs.count ?? 7
            let totalArmors = rig?.armorSets.count ?? 25
            let totalWeapons = rig?.weapons.count ?? 19

            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isNameFocused = false
                    }

                // Top-left Reset Button + Top-right Quick Open Wardrobe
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
                            HStack(spacing: 4.0 * s) {
                                Text(showWardrobeDrawer ? "Thu gọn kho" : "Kho đồ (19 súng+)")
                                    .font(.system(size: 9.5 * s, weight: .heavy, design: .rounded))
                                    .foregroundColor(ArmyUIPalette.darkText)
                            }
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
                    .padding(.leading, max(proxy.safeAreaInsets.leading + 10.0, 42.0 * s))
                    .padding(.trailing, max(proxy.safeAreaInsets.trailing + 10.0, 26.0 * s))

                    Spacer()
                }

                // Top-Center FPS
                VStack {
                    Text("60 FPS · ARMY 3 GỐC v3")
                        .font(.system(size: 8.8 * s, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.92))
                        .shadow(color: Color.black.opacity(0.75), radius: 2.0, x: 0.0, y: 1.0)
                        .padding(.top, 5.0 * s)
                    Spacer()
                }
                .allowsHitTesting(false)

                // Center Main Panel + Optional Expandable Wardrobe Drawer side-by-side
                HStack(alignment: .center, spacing: 10.0 * s) {
                    VStack(spacing: 0.0) {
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
                                // 1. Name field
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

                                // 2. Split: Teal Character Box + Selectors
                                HStack(alignment: .bottom, spacing: 8.5 * s) {
                                    VStack(spacing: 3.0 * s) {
                                        Text("Đạn: \(stats.bullets) · \(poseMode.rawValue)")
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

                                            ArmyCharacterPreviewView(
                                                loadout: loadout,
                                                facingRight: facingRight,
                                                poseMode: poseMode
                                            )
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

                                // 3. Live 2x3 Stats Grid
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
                            .padding(.horizontal, 11.0 * s)
                            .padding(.top, 9.5 * s)
                            .padding(.bottom, 10.0 * s)

                            RoundedRectangle(cornerRadius: panelCorner, style: .continuous)
                                .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 2.1 * s)
                        }
                        .frame(width: panelWidth)
                        .fixedSize(horizontal: false, vertical: true)
                        .shadow(color: Color.black.opacity(0.42), radius: 8.0 * s, x: 0.0, y: 4.5 * s)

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

                    // Expandable Full Wardrobe Drawer (19 Súng / 7 Đầu / 25 Áo / 25 Quần / 27 Nón / 30 Balo)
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
