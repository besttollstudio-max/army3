import SwiftUI
import UIKit

enum ArmyUIPalette {
    // Rich hand-painted honey-gold panel (exact match to mockup, zero milky glare)
    static let panelTop = Color(red: 234.0 / 255.0, green: 175.0 / 255.0, blue: 46.0 / 255.0)
    static let panelMid = Color(red: 222.0 / 255.0, green: 159.0 / 255.0, blue: 36.0 / 255.0)
    static let panelBottom = Color(red: 208.0 / 255.0, green: 136.0 / 255.0, blue: 30.0 / 255.0)
    static let panelInnerBevel = Color(red: 247.0 / 255.0, green: 214.0 / 255.0, blue: 114.0 / 255.0)
    static let panelOuterBorder = Color(red: 96.0 / 255.0, green: 46.0 / 255.0, blue: 8.0 / 255.0)

    // Recessed warm caramel name field
    static let inputFillTop = Color(red: 192.0 / 255.0, green: 132.0 / 255.0, blue: 34.0 / 255.0)
    static let inputFillBottom = Color(red: 212.0 / 255.0, green: 152.0 / 255.0, blue: 48.0 / 255.0)
    static let inputTopShadow = Color(red: 128.0 / 255.0, green: 76.0 / 255.0, blue: 12.0 / 255.0)
    static let inputBottomLip = Color(red: 245.0 / 255.0, green: 205.0 / 255.0, blue: 108.0 / 255.0)

    // Deep calm ocean-teal preview box (no harsh white spotlight)
    static let tealOuterBorder = Color(red: 9.0 / 255.0, green: 101.0 / 255.0, blue: 122.0 / 255.0)
    static let tealInnerRim = Color(red: 101.0 / 255.0, green: 228.0 / 255.0, blue: 243.0 / 255.0)
    static let tealCenter = Color(red: 45.0 / 255.0, green: 161.0 / 255.0, blue: 184.0 / 255.0)
    static let tealEdge = Color(red: 28.0 / 255.0, green: 130.0 / 255.0, blue: 155.0 / 255.0)

    // Normal rich honey-gold button (authentic 2D matte-gloss, zero washed-out white)
    static let goldBtnTop = Color(red: 248.0 / 255.0, green: 192.0 / 255.0, blue: 50.0 / 255.0)
    static let goldBtnMid = Color(red: 240.0 / 255.0, green: 175.0 / 255.0, blue: 42.0 / 255.0)
    static let goldBtnBottom = Color(red: 232.0 / 255.0, green: 158.0 / 255.0, blue: 34.0 / 255.0)
    static let goldBtnTopRim = Color(red: 255.0 / 255.0, green: 224.0 / 255.0, blue: 122.0 / 255.0)
    static let goldBtnBottomLip = Color(red: 196.0 / 255.0, green: 112.0 / 255.0, blue: 24.0 / 255.0)

    // Active / Touched fiery burnt-orange button (inset pressed shading: deep top -> bright glowing bottom)
    static let orangePressedTop = Color(red: 204.0 / 255.0, green: 64.0 / 255.0, blue: 4.0 / 255.0)
    static let orangePressedMid = Color(red: 240.0 / 255.0, green: 100.0 / 255.0, blue: 9.0 / 255.0)
    static let orangePressedBottom = Color(red: 251.0 / 255.0, green: 132.0 / 255.0, blue: 12.0 / 255.0)
    static let orangeBtnBorder = Color(red: 108.0 / 255.0, green: 38.0 / 255.0, blue: 4.0 / 255.0)

    // Raised fiery tangerine "Bat dau" button
    static let startTop = Color(red: 253.0 / 255.0, green: 154.0 / 255.0, blue: 18.0 / 255.0)
    static let startMid = Color(red: 249.0 / 255.0, green: 126.0 / 255.0, blue: 15.0 / 255.0)
    static let startBottom = Color(red: 212.0 / 255.0, green: 74.0 / 255.0, blue: 12.0 / 255.0)
    static let startTopRim = Color(red: 255.0 / 255.0, green: 196.0 / 255.0, blue: 82.0 / 255.0)

    // Rich dark chestnut ink text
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

            // Crisp warm bottom bevel lip (when unpressed)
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

            // Thin warm golden top rim highlight (no milky washout)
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

// MARK: - Interactive Rich Gold -> Pressed Fiery Orange Option Button
struct ArmyOptionButton: View {
    let title: String
    let isSelected: Bool
    let scale: CGFloat
    let onTap: () -> Void

    @State private var isTouching: Bool = false
    @State private var rippleScale: CGFloat = 0.25
    @State private var rippleOpacity: Double = 0.0

    private var isOrangeLit: Bool {
        isTouching || isSelected
    }

    var body: some View {
        let corner = 9.0 * scale
        let h = 25.5 * scale

        ZStack {
            // Unpressed: rich honey-gold (brighter top -> deeper bottom)
            // Pressed/Selected: inset fiery orange (deep burnt top -> bright glowing bottom)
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

            // Warm subtle bottom bevel lip for unpressed gold button
            if !isOrangeLit {
                VStack(spacing: 0.0) {
                    Spacer(minLength: 0.0)
                    RoundedRectangle(cornerRadius: corner, style: .continuous)
                        .fill(ArmyUIPalette.goldBtnBottomLip.opacity(0.55))
                        .frame(height: 3.0 * scale)
                        .padding(.horizontal, 2.0 * scale)
                        .padding(.bottom, 1.0 * scale)
                }
            }

            // Crisp thin golden inner rim (no milky white bar!)
            RoundedRectangle(cornerRadius: corner - 1.2 * scale, style: .continuous)
                .stroke(
                    isOrangeLit
                        ? Color(red: 255.0 / 255.0, green: 186.0 / 255.0, blue: 62.0 / 255.0).opacity(0.65)
                        : ArmyUIPalette.goldBtnTopRim.opacity(0.80),
                    lineWidth: 1.15 * scale
                )
                .padding(1.5 * scale)

            // Subtle expanding white touch ripple ring
            Circle()
                .stroke(Color.white.opacity(0.80), lineWidth: 1.6 * scale)
                .background(Circle().fill(Color.white.opacity(0.24)))
                .frame(width: 18.0 * scale, height: 18.0 * scale)
                .scaleEffect(rippleScale)
                .opacity(rippleOpacity)
                .allowsHitTesting(false)

            Text(title)
                .font(.system(size: 11.2 * scale, weight: .bold, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)
                .lineLimit(1)

            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(isOrangeLit ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder, lineWidth: 1.65 * scale)
        }
        .frame(height: h)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .shadow(
            color: isOrangeLit
                ? Color(red: 242.0 / 255.0, green: 92.0 / 255.0, blue: 8.0 / 255.0).opacity(0.35)
                : Color.black.opacity(0.18),
            radius: (isOrangeLit ? 3.2 : 1.4) * scale,
            x: 0.0,
            y: 1.2 * scale
        )
        .scaleEffect(isTouching ? 0.96 : 1.0)
        .animation(.easeOut(duration: 0.11), value: isTouching)
        .animation(.easeOut(duration: 0.15), value: isSelected)
        .contentShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { _ in
                    if !isTouching {
                        isTouching = true
                        triggerRipple()
                    }
                }
                .onEnded { value in
                    isTouching = false
                    if abs(value.translation.width) < 38.0 && abs(value.translation.height) < 38.0 {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onTap()
                    }
                }
        )
    }

    private func triggerRipple() {
        rippleScale = 0.30
        rippleOpacity = 0.85
        withAnimation(.easeOut(duration: 0.30)) {
            rippleScale = 1.60
            rippleOpacity = 0.0
        }
    }
}

// MARK: - Rich Tangerine-Orange "Bat dau" Button Style
struct ArmyStartButtonStyle: ButtonStyle {
    let scale: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let corner = 9.5 * scale
        let h = 27.5 * scale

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
                        .frame(height: 3.4 * scale)
                        .padding(.horizontal, 2.0 * scale)
                        .padding(.bottom, 1.0 * scale)
                }
            }

            RoundedRectangle(cornerRadius: corner - 1.2 * scale, style: .continuous)
                .stroke(ArmyUIPalette.startTopRim.opacity(pressed ? 0.35 : 0.72), lineWidth: 1.15 * scale)
                .padding(1.5 * scale)

            configuration.label
                .font(.system(size: 11.8 * scale, weight: .heavy, design: .rounded))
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

    @ObservedObject private var liveManager = LiveAssetManager.shared

    var body: some View {
        let _ = liveManager.revision
        HStack(spacing: 4.0 * scale) {
            Group {
                if let liveUI = liveManager.loadImage(named: iconName, category: "ui", fallbackAsset: iconName) {
                    Image(uiImage: liveUI)
                        .resizable()
                        .scaledToFit()
                } else {
                    Image(iconName)
                        .resizable()
                        .scaledToFit()
                }
            }
            .frame(width: 23.0 * scale, height: 23.0 * scale)

            Text(valueText)
                .font(.system(size: 10.8 * scale, weight: .bold, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0.0)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Main Character Selection Overlay (Compact Scale + Rich Colors + Keyboard-Safe)
struct CharacterSelectOverlay: View {
    @Binding var loadout: ArmyCharacterLoadout
    var onOpenLiveHub: () -> Void = {}
    var onStart: (String, ArmyCharacterLoadout) -> Void = { _, _ in }

    @ObservedObject private var liveManager = LiveAssetManager.shared
    @State private var characterName: String = ""
    @State private var selectedOptionIndex: Int? = nil
    @FocusState private var isNameFocused: Bool

    private var optionTitles: [String] {
        if let presets = liveManager.config.presets, presets.count >= 3 {
            return Array(presets.prefix(3).map { $0.title })
        }
        return ["Tóc cam", "SWAT", "AT"]
    }

    private var selectedPreset: LivePresetSpec? {
        guard let idx = selectedOptionIndex,
              let presets = liveManager.config.presets,
              presets.indices.contains(idx) else { return nil }
        return presets[idx]
    }

    var body: some View {
        GeometryReader { proxy in
            // Reference iPhone landscape height = 390pt -> panel occupies ~52% of screen height (matches mockup)
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let panelWidth: CGFloat = 228.0 * s
            let panelCorner: CGFloat = 12.0 * s

            ZStack {
                // Tap anywhere outside to dismiss keyboard cleanly
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture {
                        isNameFocused = false
                    }

                // Top-left Back Button (stays fixed, never pushed off-screen by keyboard)
                VStack {
                    HStack {
                        Button(action: {
                            isNameFocused = false
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                        }) {
                            RetroBackArrowIcon(scale: s)
                        }
                        .buttonStyle(ArmyBackButtonStyle(scale: s))
                        .padding(.top, 10.0 * s)
                        .padding(.leading, max(proxy.safeAreaInsets.leading + 10.0, 44.0 * s))

                        Spacer()

                        LiveHubCornerButton(
                            scale: s,
                            overrideCount: liveManager.overrideFileCount,
                            onTap: {
                                isNameFocused = false
                                onOpenLiveHub()
                            }
                        )
                        .padding(.top, 10.0 * s)
                        .padding(.trailing, max(proxy.safeAreaInsets.trailing + 10.0, 22.0 * s))
                    }
                    Spacer()
                }

                // Subtle Top-Center 60 FPS Label
                VStack {
                    Text("60 FPS")
                        .font(.system(size: 9.5 * s, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.92))
                        .shadow(color: Color.black.opacity(0.75), radius: 2.0, x: 0.0, y: 1.0)
                        .padding(.top, 5.0 * s)
                    Spacer()
                }
                .allowsHitTesting(false)

                // Center Compact Rich Gold Character Creation Box + "Bat dau" Button
                VStack(spacing: 0.0) {
                    ZStack {
                        // Rich honey-gold panel fill
                        RoundedRectangle(cornerRadius: panelCorner, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [ArmyUIPalette.panelTop, ArmyUIPalette.panelMid, ArmyUIPalette.panelBottom],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )

                        // Inner crisp warm gold bevel rim
                        RoundedRectangle(cornerRadius: panelCorner - 1.6 * s, style: .continuous)
                            .stroke(ArmyUIPalette.panelInnerBevel.opacity(0.90), lineWidth: 1.8 * s)
                            .padding(2.0 * s)

                        VStack(spacing: 8.0 * s) {
                            // 1. Recessed Character Name Field
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 9.0 * s, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [ArmyUIPalette.inputFillTop, ArmyUIPalette.inputFillBottom],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 9.0 * s, style: .continuous)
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
                                        .font(.system(size: 11.2 * s, weight: .semibold, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.placeholderText)
                                        .padding(.horizontal, 10.0 * s)
                                        .allowsHitTesting(false)
                                }

                                TextField("", text: $characterName)
                                    .font(.system(size: 11.2 * s, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyUIPalette.darkText)
                                    .tint(ArmyUIPalette.orangePressedMid)
                                    .focused($isNameFocused)
                                    .submitLabel(.done)
                                    .onSubmit {
                                        isNameFocused = false
                                    }
                                    .padding(.horizontal, 10.0 * s)
                            }
                            .frame(height: 26.5 * s)

                            // 2. Middle Split: Empty Calm Teal Square (Left) + 3 Option Buttons (Right)
                            HStack(alignment: .bottom, spacing: 11.0 * s) {
                                VStack(spacing: 3.5 * s) {
                                    Text("Số đạn: \(selectedPreset?.ammo ?? "1")")
                                        .font(.system(size: 10.5 * s, weight: .bold, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.darkText)

                                    ZStack {
                                        // Outer dark ocean-teal border
                                        RoundedRectangle(cornerRadius: 9.0 * s, style: .continuous)
                                            .fill(ArmyUIPalette.tealOuterBorder)

                                        // Crisp bright cyan inner rim
                                        RoundedRectangle(cornerRadius: 7.4 * s, style: .continuous)
                                            .fill(ArmyUIPalette.tealInnerRim)
                                            .padding(1.5 * s)

                                        // Deep, calm ocean-teal interior (empty for now)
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

                                        // Modular 6-slot Army 3 animated character (100% pure pixel sprites)
                                        ArmyCharacterPreviewView(loadout: loadout)
                                            .padding(3.5 * s)
                                            .clipShape(RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous))

                                        // Soft inner recessed depth shadow around edges
                                        RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous)
                                            .stroke(Color.black.opacity(0.24), lineWidth: 2.2 * s)
                                            .blur(radius: 1.4 * s)
                                            .clipShape(RoundedRectangle(cornerRadius: 6.0 * s, style: .continuous))
                                            .padding(3.0 * s)
                                    }
                                    .frame(width: 68.0 * s, height: 68.0 * s)
                                }

                                VStack(spacing: 5.5 * s) {
                                    ForEach(0..<optionTitles.count, id: \.self) { index in
                                        ArmyOptionButton(
                                            title: optionTitles[index],
                                            isSelected: selectedOptionIndex == index,
                                            scale: s
                                        ) {
                                            isNameFocused = false
                                            selectedOptionIndex = index
                                            if let presets = liveManager.config.presets, presets.indices.contains(index) {
                                                let p = presets[index]
                                                loadout = ArmyCharacterLoadout(
                                                    hairId: p.hairId,
                                                    hatId: p.hatId,
                                                    headBaseId: p.headBaseId,
                                                    torsoId: p.torsoId,
                                                    legsId: p.legsId,
                                                    backpackId: p.backpackId,
                                                    weaponId: p.weaponId
                                                )
                                            }
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }

                            // 3. Compact 2x3 Stat Icons Grid
                            VStack(spacing: 5.0 * s) {
                                HStack(spacing: 6.0 * s) {
                                    ArmyStatItemView(iconName: "StatIconHeart", valueText: selectedPreset?.hp ?? "400", scale: s)
                                    ArmyStatItemView(iconName: "StatIconShield", valueText: selectedPreset?.shield ?? "0", scale: s)
                                    ArmyStatItemView(iconName: "StatIconWeapon", valueText: selectedPreset?.weaponStat ?? "280", scale: s)
                                }

                                HStack(spacing: 6.0 * s) {
                                    ArmyStatItemView(iconName: "StatIconStar", valueText: selectedPreset?.star ?? "0", scale: s)
                                    ArmyStatItemView(iconName: "StatIconTeam", valueText: selectedPreset?.team ?? "0", scale: s)
                                    ArmyStatItemView(iconName: "StatIconHourglass", valueText: selectedPreset?.speed ?? "280", scale: s)
                                }
                            }
                            .padding(.top, 1.5 * s)
                        }
                        .padding(.horizontal, 12.5 * s)
                        .padding(.top, 11.0 * s)
                        .padding(.bottom, 11.5 * s)

                        // Outer crisp dark brown outline
                        RoundedRectangle(cornerRadius: panelCorner, style: .continuous)
                            .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 2.1 * s)
                    }
                    .frame(width: panelWidth)
                    .fixedSize(horizontal: false, vertical: true)
                    .shadow(color: Color.black.opacity(0.42), radius: 8.0 * s, x: 0.0, y: 4.5 * s)

                    // 4. Compact Orange "Bat dau" Button tucked right below panel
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
                // Subtle controlled upward nudge ONLY while typing so "Ten nhan vat" sits cleanly above keyboard without flying off top!
                .offset(y: isNameFocused ? -26.0 * s : 4.0 * s)
                .animation(.easeOut(duration: 0.22), value: isNameFocused)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
    }
}
