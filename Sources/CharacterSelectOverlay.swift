import SwiftUI
import UIKit

enum ArmyUIPalette {
    // Rich darkened warm gold panel colors (non-flat, glossy 2D game style)
    static let panelTop = Color(red: 236.0 / 255.0, green: 176.0 / 255.0, blue: 46.0 / 255.0)
    static let panelMid = Color(red: 222.0 / 255.0, green: 158.0 / 255.0, blue: 35.0 / 255.0)
    static let panelBottom = Color(red: 205.0 / 255.0, green: 132.0 / 255.0, blue: 28.0 / 255.0)
    static let panelInnerBevel = Color(red: 249.0 / 255.0, green: 218.0 / 255.0, blue: 118.0 / 255.0)
    static let panelOuterBorder = Color(red: 98.0 / 255.0, green: 48.0 / 255.0, blue: 8.0 / 255.0)

    // Recessed character name input field
    static let inputFillTop = Color(red: 196.0 / 255.0, green: 136.0 / 255.0, blue: 38.0 / 255.0)
    static let inputFillBottom = Color(red: 214.0 / 255.0, green: 155.0 / 255.0, blue: 52.0 / 255.0)
    static let inputTopShadow = Color(red: 132.0 / 255.0, green: 80.0 / 255.0, blue: 14.0 / 255.0)
    static let inputBottomLip = Color(red: 246.0 / 255.0, green: 209.0 / 255.0, blue: 114.0 / 255.0)

    // Deep glossy teal-cyan character preview square
    static let tealOuterBorder = Color(red: 10.0 / 255.0, green: 98.0 / 255.0, blue: 118.0 / 255.0)
    static let tealInnerGlow = Color(red: 118.0 / 255.0, green: 232.0 / 255.0, blue: 245.0 / 255.0)
    static let tealCenter = Color(red: 54.0 / 255.0, green: 174.0 / 255.0, blue: 196.0 / 255.0)
    static let tealEdge = Color(red: 22.0 / 255.0, green: 116.0 / 255.0, blue: 144.0 / 255.0)

    // Normal glossy gold button
    static let goldBtnTop = Color(red: 252.0 / 255.0, green: 214.0 / 255.0, blue: 108.0 / 255.0)
    static let goldBtnMid = Color(red: 238.0 / 255.0, green: 174.0 / 255.0, blue: 42.0 / 255.0)
    static let goldBtnBottom = Color(red: 206.0 / 255.0, green: 130.0 / 255.0, blue: 20.0 / 255.0)

    // Active / Touched fiery orange button
    static let orangeBtnTop = Color(red: 255.0 / 255.0, green: 152.0 / 255.0, blue: 32.0 / 255.0)
    static let orangeBtnMid = Color(red: 242.0 / 255.0, green: 98.0 / 255.0, blue: 10.0 / 255.0)
    static let orangeBtnBottom = Color(red: 204.0 / 255.0, green: 62.0 / 255.0, blue: 4.0 / 255.0)
    static let orangeBtnBorder = Color(red: 104.0 / 255.0, green: 34.0 / 255.0, blue: 4.0 / 255.0)

    // Start ("Bat dau") orange button
    static let startTop = Color(red: 254.0 / 255.0, green: 168.0 / 255.0, blue: 34.0 / 255.0)
    static let startMid = Color(red: 246.0 / 255.0, green: 128.0 / 255.0, blue: 14.0 / 255.0)
    static let startBottom = Color(red: 212.0 / 255.0, green: 72.0 / 255.0, blue: 8.0 / 255.0)

    // Rich dark brown ink text
    static let darkText = Color(red: 66.0 / 255.0, green: 28.0 / 255.0, blue: 4.0 / 255.0)
    static let placeholderText = Color(red: 98.0 / 255.0, green: 52.0 / 255.0, blue: 10.0 / 255.0)
}

// MARK: - Top-Left Retro Arrow Icon (Left Arrow + 3 Vertical Speed Bars)
struct RetroBackArrowIcon: View {
    let scale: CGFloat

    var body: some View {
        HStack(spacing: 2.2 * scale) {
            // Arrow head + shaft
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
                context.fill(arrow, with: .color(Color(red: 22.0 / 255.0, green: 12.0 / 255.0, blue: 4.0 / 255.0)))
            }
            .frame(width: 19.0 * scale, height: 14.0 * scale)

            // 3 trailing speed bars
            ForEach(0..<3, id: \.self) { idx in
                RoundedRectangle(cornerRadius: 0.8 * scale)
                    .fill(Color(red: 22.0 / 255.0, green: 12.0 / 255.0, blue: 4.0 / 255.0))
                    .frame(width: (idx == 2 ? 1.8 : 2.3) * scale, height: 8.0 * scale)
            }
        }
    }
}

// MARK: - Glossy Back Button Style
struct ArmyBackButtonStyle: ButtonStyle {
    let scale: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let corner = 8.5 * scale

        ZStack {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: pressed
                            ? [ArmyUIPalette.orangeBtnTop, ArmyUIPalette.orangeBtnMid, ArmyUIPalette.orangeBtnBottom]
                            : [ArmyUIPalette.goldBtnTop, ArmyUIPalette.goldBtnMid, ArmyUIPalette.goldBtnBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Top specular bevel shine
            VStack(spacing: 0.0) {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(pressed ? 0.28 : 0.46), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: 12.0 * scale)
                    .padding(.horizontal, 2.5 * scale)
                    .padding(.top, 2.0 * scale)
                Spacer(minLength: 0.0)
            }

            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(pressed ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder, lineWidth: 2.0 * scale)

            configuration.label
        }
        .frame(width: 54.0 * scale, height: 34.0 * scale)
        .shadow(color: Color.black.opacity(0.42), radius: 3.5 * scale, x: 0.0, y: 2.5 * scale)
        .scaleEffect(pressed ? 0.93 : 1.0)
        .animation(.easeOut(duration: 0.12), value: pressed)
    }
}

// MARK: - Interactive Gold -> Orange Option Button (with Touch Ripple Burst)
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
        let corner = 11.5 * scale
        let h = 34.5 * scale

        ZStack {
            // Base rich gold OR glowing fiery orange fill
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: isOrangeLit
                            ? [ArmyUIPalette.orangeBtnTop, ArmyUIPalette.orangeBtnMid, ArmyUIPalette.orangeBtnBottom]
                            : [ArmyUIPalette.goldBtnTop, ArmyUIPalette.goldBtnMid, ArmyUIPalette.goldBtnBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            // Glossy top highlight sheen
            VStack(spacing: 0.0) {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(isOrangeLit ? 0.34 : 0.45), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: h * 0.42)
                    .padding(.horizontal, 2.5 * scale)
                    .padding(.top, 2.0 * scale)
                Spacer(minLength: 0.0)
            }

            // Inner glowing bevel when lit orange
            RoundedRectangle(cornerRadius: corner - 1.5 * scale, style: .continuous)
                .stroke(
                    isOrangeLit
                        ? Color(red: 255.0 / 255.0, green: 204.0 / 255.0, blue: 92.0 / 255.0).opacity(0.75)
                        : Color(red: 255.0 / 255.0, green: 236.0 / 255.0, blue: 158.0 / 255.0).opacity(0.45),
                    lineWidth: 1.4 * scale
                )
                .padding(1.8 * scale)

            // Expanding translucent white touch-ripple ring on tap
            Circle()
                .stroke(Color.white.opacity(0.85), lineWidth: 2.0 * scale)
                .background(Circle().fill(Color.white.opacity(0.28)))
                .frame(width: 24.0 * scale, height: 24.0 * scale)
                .scaleEffect(rippleScale)
                .opacity(rippleOpacity)
                .allowsHitTesting(false)

            // Label text
            Text(title)
                .font(.system(size: 13.5 * scale, weight: .bold, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)
                .lineLimit(1)

            // Outer crisp dark brown outline
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(isOrangeLit ? ArmyUIPalette.orangeBtnBorder : ArmyUIPalette.panelOuterBorder, lineWidth: 2.0 * scale)
        }
        .frame(height: h)
        .clipShape(RoundedRectangle(cornerRadius: corner, style: .continuous))
        .shadow(
            color: isOrangeLit
                ? Color(red: 255.0 / 255.0, green: 112.0 / 255.0, blue: 16.0 / 255.0).opacity(0.42)
                : Color.black.opacity(0.24),
            radius: (isOrangeLit ? 4.5 : 2.0) * scale,
            x: 0.0,
            y: 1.8 * scale
        )
        .scaleEffect(isTouching ? 0.96 : 1.0)
        .animation(.easeOut(duration: 0.12), value: isTouching)
        .animation(.easeOut(duration: 0.16), value: isSelected)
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
                    if abs(value.translation.width) < 40.0 && abs(value.translation.height) < 40.0 {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onTap()
                    }
                }
        )
    }

    private func triggerRipple() {
        rippleScale = 0.35
        rippleOpacity = 0.85
        withAnimation(.easeOut(duration: 0.32)) {
            rippleScale = 1.65
            rippleOpacity = 0.0
        }
    }
}

// MARK: - Glossy Orange "Bat dau" Button Style
struct ArmyStartButtonStyle: ButtonStyle {
    let scale: CGFloat

    func makeBody(configuration: Configuration) -> some View {
        let pressed = configuration.isPressed
        let corner = 12.0 * scale
        let h = 36.0 * scale

        ZStack {
            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: pressed
                            ? [ArmyUIPalette.orangeBtnMid, ArmyUIPalette.orangeBtnBottom]
                            : [ArmyUIPalette.startTop, ArmyUIPalette.startMid, ArmyUIPalette.startBottom],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            VStack(spacing: 0.0) {
                RoundedRectangle(cornerRadius: corner, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color.white.opacity(pressed ? 0.22 : 0.42), Color.clear],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .frame(height: h * 0.42)
                    .padding(.horizontal, 3.0 * scale)
                    .padding(.top, 2.0 * scale)
                Spacer(minLength: 0.0)
            }

            RoundedRectangle(cornerRadius: corner - 1.5 * scale, style: .continuous)
                .stroke(Color(red: 255.0 / 255.0, green: 214.0 / 255.0, blue: 112.0 / 255.0).opacity(0.65), lineWidth: 1.3 * scale)
                .padding(1.8 * scale)

            configuration.label
                .font(.system(size: 14.5 * scale, weight: .heavy, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)

            RoundedRectangle(cornerRadius: corner, style: .continuous)
                .stroke(ArmyUIPalette.orangeBtnBorder, lineWidth: 2.2 * scale)
        }
        .frame(width: 126.0 * scale, height: h)
        .shadow(color: Color.black.opacity(0.45), radius: 4.5 * scale, x: 0.0, y: 3.0 * scale)
        .scaleEffect(pressed ? 0.95 : 1.0)
        .animation(.easeOut(duration: 0.12), value: pressed)
    }
}

// MARK: - Single Stat Tile (Extracted 2D Icon + Bold Number)
struct ArmyStatItemView: View {
    let iconName: String
    let valueText: String
    let scale: CGFloat

    var body: some View {
        HStack(spacing: 5.5 * scale) {
            Image(iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 31.0 * scale, height: 31.0 * scale)

            Text(valueText)
                .font(.system(size: 13.5 * scale, weight: .bold, design: .rounded))
                .foregroundColor(ArmyUIPalette.darkText)
                .lineLimit(1)
                .minimumScaleFactor(0.8)

            Spacer(minLength: 0.0)
        }
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Main Character Selection Overlay (Empty Teal Box + Interactive Controls)
struct CharacterSelectOverlay: View {
    @State private var characterName: String = ""
    @State private var selectedOptionIndex: Int? = nil
    @FocusState private var isNameFocused: Bool

    private let optionTitles: [String] = ["Tóc cam", "SWAT", "AT"]

    var body: some View {
        GeometryReader { proxy in
            // Scale cleanly to any iPhone landscape height (reference height = 390pt)
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.32)
            let panelWidth: CGFloat = 296.0 * s
            let panelCorner: CGFloat = 15.0 * s

            ZStack {
                // Tap background to dismiss keyboard without blocking buttons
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
                            let impact = UIImpactFeedbackGenerator(style: .light)
                            impact.impactOccurred()
                        }) {
                            RetroBackArrowIcon(scale: s)
                        }
                        .buttonStyle(ArmyBackButtonStyle(scale: s))
                        .padding(.top, 12.0 * s)
                        .padding(.leading, max(proxy.safeAreaInsets.leading + 10.0, 44.0 * s))

                        Spacer()
                    }
                    Spacer()
                }

                // Subtle Top-Center 60 FPS Indicator
                VStack {
                    Text("60 FPS")
                        .font(.system(size: 10.5 * s, weight: .bold, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.92))
                        .shadow(color: Color.black.opacity(0.75), radius: 2.0, x: 0.0, y: 1.0)
                        .padding(.top, 6.0 * s)
                    Spacer()
                }
                .allowsHitTesting(false)

                // Center Rich Gold Character Creation Box + Overlapping "Bat dau" Button
                VStack(spacing: 0.0) {
                    ZStack {
                        // Rich darkened gold panel background
                        RoundedRectangle(cornerRadius: panelCorner, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [ArmyUIPalette.panelTop, ArmyUIPalette.panelMid, ArmyUIPalette.panelBottom],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )

                        // Inner crisp bright gold bevel rim
                        RoundedRectangle(cornerRadius: panelCorner - 2.0 * s, style: .continuous)
                            .stroke(ArmyUIPalette.panelInnerBevel.opacity(0.88), lineWidth: 2.2 * s)
                            .padding(2.4 * s)

                        // Panel content
                        VStack(spacing: 11.0 * s) {
                            // 1. Character Name Input Field
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 11.0 * s, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [ArmyUIPalette.inputFillTop, ArmyUIPalette.inputFillBottom],
                                            startPoint: .top,
                                            endPoint: .bottom
                                        )
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 11.0 * s, style: .continuous)
                                            .stroke(ArmyUIPalette.inputTopShadow.opacity(0.55), lineWidth: 1.5 * s)
                                    )
                                    .overlay(
                                        VStack {
                                            Spacer()
                                            Capsule()
                                                .fill(ArmyUIPalette.inputBottomLip.opacity(0.65))
                                                .frame(height: 1.2 * s)
                                                .padding(.horizontal, 8.0 * s)
                                        }
                                    )

                                if characterName.isEmpty {
                                    Text("Tên nhân vật")
                                        .font(.system(size: 13.5 * s, weight: .semibold, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.placeholderText)
                                        .padding(.horizontal, 12.0 * s)
                                        .allowsHitTesting(false)
                                }

                                TextField("", text: $characterName)
                                    .font(.system(size: 13.5 * s, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyUIPalette.darkText)
                                    .tint(ArmyUIPalette.orangeBtnMid)
                                    .focused($isNameFocused)
                                    .submitLabel(.done)
                                    .padding(.horizontal, 12.0 * s)
                            }
                            .frame(height: 35.0 * s)

                            // 2. Middle Split: Empty Teal Character Box (Left) + 3 Option Buttons (Right)
                            HStack(alignment: .bottom, spacing: 14.0 * s) {
                                // Left Column: "So dan: 1" + Empty Teal Square
                                VStack(spacing: 5.0 * s) {
                                    Text("Số đạn: 1")
                                        .font(.system(size: 13.0 * s, weight: .bold, design: .rounded))
                                        .foregroundColor(ArmyUIPalette.darkText)

                                    ZStack {
                                        // Outer dark teal frame
                                        RoundedRectangle(cornerRadius: 11.0 * s, style: .continuous)
                                            .fill(ArmyUIPalette.tealOuterBorder)

                                        // Bright cyan-aqua inner glow border
                                        RoundedRectangle(cornerRadius: 9.2 * s, style: .continuous)
                                            .fill(ArmyUIPalette.tealInnerGlow)
                                            .padding(1.8 * s)

                                        // Deep luminous teal interior (empty for now)
                                        RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                                            .fill(
                                                RadialGradient(
                                                    colors: [ArmyUIPalette.tealCenter, ArmyUIPalette.tealEdge],
                                                    center: .center,
                                                    startRadius: 4.0 * s,
                                                    endRadius: 56.0 * s
                                                )
                                            )
                                            .padding(3.6 * s)

                                        // Subtle inner vignette shadow
                                        RoundedRectangle(cornerRadius: 7.5 * s, style: .continuous)
                                            .stroke(Color.black.opacity(0.18), lineWidth: 2.0 * s)
                                            .padding(3.6 * s)
                                    }
                                    .frame(width: 90.0 * s, height: 90.0 * s)
                                }

                                // Right Column: Toc cam / SWAT / AT Interactive Buttons
                                VStack(spacing: 7.5 * s) {
                                    ForEach(0..<optionTitles.count, id: \.self) { index in
                                        ArmyOptionButton(
                                            title: optionTitles[index],
                                            isSelected: selectedOptionIndex == index,
                                            scale: s
                                        ) {
                                            isNameFocused = false
                                            selectedOptionIndex = index
                                        }
                                    }
                                }
                                .frame(maxWidth: .infinity)
                            }

                            // 3. Bottom 2x3 Stat Icons Grid
                            VStack(spacing: 6.5 * s) {
                                HStack(spacing: 8.0 * s) {
                                    ArmyStatItemView(iconName: "StatIconHeart", valueText: "400", scale: s)
                                    ArmyStatItemView(iconName: "StatIconShield", valueText: "0", scale: s)
                                    ArmyStatItemView(iconName: "StatIconWeapon", valueText: "280", scale: s)
                                }

                                HStack(spacing: 8.0 * s) {
                                    ArmyStatItemView(iconName: "StatIconStar", valueText: "0", scale: s)
                                    ArmyStatItemView(iconName: "StatIconTeam", valueText: "0", scale: s)
                                    ArmyStatItemView(iconName: "StatIconHourglass", valueText: "280", scale: s)
                                }
                            }
                            .padding(.top, 2.0 * s)
                        }
                        .padding(.horizontal, 16.0 * s)
                        .padding(.top, 14.0 * s)
                        .padding(.bottom, 15.0 * s)

                        // Outer crisp dark brown panel border
                        RoundedRectangle(cornerRadius: panelCorner, style: .continuous)
                            .stroke(ArmyUIPalette.panelOuterBorder, lineWidth: 2.6 * s)
                    }
                    .frame(width: panelWidth)
                    .fixedSize(horizontal: false, vertical: true)
                    .shadow(color: Color.black.opacity(0.42), radius: 10.0 * s, x: 0.0, y: 6.0 * s)

                    // 4. Bottom "Bat dau" Orange Button tucked right beneath panel edge
                    Button(action: {
                        isNameFocused = false
                        let impact = UIImpactFeedbackGenerator(style: .medium)
                        impact.impactOccurred()
                    }) {
                        Text("Bắt đầu")
                    }
                    .buttonStyle(ArmyStartButtonStyle(scale: s))
                    .padding(.top, 4.0 * s)
                }
                .offset(y: 4.0 * s)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
    }
}
