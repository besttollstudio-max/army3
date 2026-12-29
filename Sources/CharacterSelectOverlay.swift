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

// MARK: - Interactive Rich Gold Selector Button (Hỗ trợ chạm trái/phải để lùi/tiến mục)
struct ArmyOptionSelectorButton: View {
    let title: String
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
                            .frame(height: 2.8 * scale)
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
                        .foregroundColor(ArmyUIPalette.darkText.opacity(0.75))
                        .frame(width: 12.0 * scale)

                    Text(title)
                        .font(.system(size: 10.2 * scale, weight: .bold, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText)
                        .lineLimit(1)
                        .minimumScaleFactor(0.75)
                        .frame(maxWidth: .infinity)

                    Text("›")
                        .font(.system(size: 11.5 * scale, weight: .black, design: .rounded))
                        .foregroundColor(ArmyUIPalette.darkText.opacity(0.75))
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

// MARK: - Mini Toggle Pill (Nón / Balo / Cấp I..V)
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
                    .stroke(isLit ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder, lineWidth: 1.35 * scale)
                Text(title)
                    .font(.system(size: 8.8 * scale, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyUIPalette.darkText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.horizontal, 3.0 * scale)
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
                .frame(width: 21.0 * scale, height: 21.0 * scale)

            Text(valueText)
                .font(.system(size: 10.2 * scale, weight: .bold, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 0.0)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Main Character Selection Overlay (Đổi trực tiếp Tóc / Giáp I-V / Nón / Balo / 17 Súng gốc)
struct CharacterSelectOverlay: View {
    var onStart: (String, ArmyCharacterLoadout) -> Void = { _, _ in }

    @State private var characterName: String = ""
    @State private var activeRow: Int = 0
    @State private var loadout: ArmyCharacterLoadout = .defaultStarter
    @FocusState private var isNameFocused: Bool

    private var rig: ArmyOriginalRigData? {
        ArmyCharacterAssetStore.shared.rig
    }

    private var currentHairLabel: String {
        guard let r = rig, !r.hairs.isEmpty else { return "Tóc lá cây" }
        let idx = max(0, min(loadout.hairIndex, r.hairs.count - 1))
        return r.hairs[idx].short
    }

    private var currentArmorLabel: String {
        guard let r = rig, !r.armorSets.isEmpty else { return "SWAT I" }
        let idx = max(0, min(loadout.armorIndex, r.armorSets.count - 1))
        return r.armorSets[idx].name
    }

    private var currentWeaponLabel: String {
        guard let r = rig, !r.weapons.isEmpty, let wIdx = loadout.weaponIndex else { return "Tay không" }
        let idx = max(0, min(wIdx, r.weapons.count - 1))
        return r.weapons[idx].name
    }

    private var currentStats: ArmyCharacterStats {
        guard let r = rig else {
            return ArmyCharacterStats(hp: 400, def: 0, atk: 280, luck: 0, team: 0, reload: 280, bullets: 1)
        }
        return loadout.computedStats(using: r)
    }

    private func stepHair(_ delta: Int) {
        guard let count = rig?.hairs.count, count > 0 else { return }
        loadout.hairIndex = (loadout.hairIndex + delta + count) % count
        activeRow = 0
    }

    private func stepArmorLine(_ delta: Int) {
        guard let r = rig, !r.armorSets.isEmpty else { return }
        let count = r.armorSets.count
        // Nhảy theo dòng giáp (mỗi dòng 5 cấp I..V)
        let currentLineIdx = loadout.armorIndex / 5
        let currentTierOffset = loadout.armorIndex % 5
        let lineCount = max(1, count / 5)
        let nextLine = (currentLineIdx + delta + lineCount) % lineCount
        loadout.armorIndex = min(count - 1, nextLine * 5 + currentTierOffset)
        activeRow = 1
    }

    private func stepArmorTier() {
        guard let r = rig, !r.armorSets.isEmpty else { return }
        let currentLineIdx = loadout.armorIndex / 5
        let nextTierOffset = (loadout.armorIndex % 5 + 1) % 5
        let candidate = currentLineIdx * 5 + nextTierOffset
        if candidate < r.armorSets.count {
            loadout.armorIndex = candidate
        }
        activeRow = 1
    }

    private func stepWeapon(_ delta: Int) {
        guard let count = rig?.weapons.count, count > 0 else { return }
        let cur = loadout.weaponIndex ?? 0
        loadout.weaponIndex = (cur + delta + count) % count
        activeRow = 2
    }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let panelWidth: CGFloat = 246.0 * s
            let panelCorner: CGFloat = 12.0 * s
            let stats = currentStats

            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isNameFocused = false
                    }

                // Top-left Back Button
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
                        .padding(.top, 10.0 * s)
                        .padding(.leading, max(proxy.safeAreaInsets.leading + 10.0, 44.0 * s))

                        Spacer()
                    }
                    Spacer()
                }

                // Top-Center 60 FPS Label
                VStack {
                    Text("60 FPS · RIG GỐC 30F")
                        .font(.system(size: 9.0 * s, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.92))
                        .shadow(color: Color.black.opacity(0.75), radius: 2.0, x: 0.0, y: 1.0)
                        .padding(.top, 5.0 * s)
                    Spacer()
                }
                .allowsHitTesting(false)

                // Center Compact Rich Gold Character Creation Box + "Bắt đầu" Button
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

                        VStack(spacing: 7.0 * s) {
                            // 1. Recessed Character Name Field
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
                                    .overlay(
                                        VStack {
                                            Spacer()
                                            Capsule()
                                                .fill(ArmyUIPalette.inputBottomLip.opacity(0.65))
                                                .frame(height: 1.0 * s)
                                                .padding(.horizontal, 7.0 * s)
                                        }
                                    )

                                if characterName.isEmpty {
                                    Text("Tên nhân vật")
                                        .font(.system(size: 11.0 * s, weight: .semibold, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.placeholderText)
                                        .padding(.horizontal, 10.0 * s)
                                        .allowsHitTesting(false)
                                }

                                TextField("", text: $characterName)
                                    .font(.system(size: 11.0 * s, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyUIPalette.darkText)
                                    .tint(ArmyUIPalette.orangePressedMid)
                                    .focused($isNameFocused)
                                    .submitLabel(.done)
                                    .onSubmit {
                                        isNameFocused = false
                                    }
                                    .padding(.horizontal, 10.0 * s)
                            }
                            .frame(height: 25.0 * s)

                            // 2. Middle Split: Teal Character Preview Box (Left) + Live Selectors (Right)
                            HStack(alignment: .bottom, spacing: 9.0 * s) {
                                VStack(spacing: 3.0 * s) {
                                    Text("Số đạn: \(stats.bullets)")
                                        .font(.system(size: 10.0 * s, weight: .bold, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.darkText)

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

                                        ArmyCharacterPreviewView(loadout: loadout)
                                            .padding(3.0 * s)
                                            .clipShape(RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous))

                                        RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                                            .stroke(Color.black.opacity(0.24), lineWidth: 2.0 * s)
                                            .blur(radius: 1.3 * s)
                                            .clipShape(RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous))
                                            .padding(3.0 * s)
                                    }
                                    .frame(width: 72.0 * s, height: 72.0 * s)
                                }

                                VStack(spacing: 4.5 * s) {
                                    ArmyOptionSelectorButton(
                                        title: currentHairLabel,
                                        isActive: activeRow == 0,
                                        scale: s
                                    ) { delta in
                                        isNameFocused = false
                                        stepHair(delta)
                                    }

                                    ArmyOptionSelectorButton(
                                        title: currentArmorLabel,
                                        isActive: activeRow == 1,
                                        scale: s
                                    ) { delta in
                                        isNameFocused = false
                                        stepArmorLine(delta)
                                    }

                                    ArmyOptionSelectorButton(
                                        title: currentWeaponLabel,
                                        isActive: activeRow == 2,
                                        scale: s
                                    ) { delta in
                                        isNameFocused = false
                                        stepWeapon(delta)
                                    }

                                    // Thanh công cụ phụ nhỏ gọn: Cấp I-V + Đội Nón + Đeo Balo
                                    HStack(spacing: 4.0 * s) {
                                        ArmyMiniPillButton(
                                            title: "Cấp +",
                                            isLit: false,
                                            scale: s
                                        ) {
                                            isNameFocused = false
                                            stepArmorTier()
                                        }

                                        ArmyMiniPillButton(
                                            title: loadout.wearHat ? "Nón: Bật" : "Nón: Tắt",
                                            isLit: loadout.wearHat,
                                            scale: s
                                        ) {
                                            isNameFocused = false
                                            loadout.wearHat.toggle()
                                        }

                                        ArmyMiniPillButton(
                                            title: loadout.wearBackpack ? "Balo: Bật" : "Balo: Tắt",
                                            isLit: loadout.wearBackpack,
                                            scale: s
                                        ) {
                                            isNameFocused = false
                                            loadout.wearBackpack.toggle()
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }

                            // 3. Compact 2x3 Live Stat Icons Grid
                            VStack(spacing: 4.0 * s) {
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
                            .padding(.top, 1.0 * s)
                        }
                        .padding(.horizontal, 11.5 * s)
                        .padding(.top, 10.0 * s)
                        .padding(.bottom, 10.5 * s)

                        RoundedRectangle(cornerRadius: panelCorner, style: .continuous)
                            .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 2.1 * s)
                    }
                    .frame(width: panelWidth)
                    .fixedSize(horizontal: false, vertical: true)
                    .shadow(color: Color.black.opacity(0.42), radius: 8.0 * s, x: 0.0, y: 4.5 * s)

                    // 4. Orange "Bắt đầu" Button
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
                .offset(y: isNameFocused ? -26.0 * s : 3.0 * s)
                .animation(.easeOut(duration: 0.22), value: isNameFocused)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
    }
}
