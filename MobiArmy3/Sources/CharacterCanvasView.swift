import SwiftUI

struct AssembledCharacterView: View {
    let head: PartEntry?
    let bodyPart: PartEntry?
    let leg: PartEntry?
    let weapon: PartEntry?
    let frameIndex: Int
    let facingRight: Bool
    let scale: CGFloat
    var showMuzzleFlash: Bool = false
    var showRunDust: Bool = false

    var body: some View {
        let charInfo = SpriteAtlasManager.shared.manifest.charInfo
        let safeFrame = max(0, min(frameIndex, max(0, charInfo.count - 1)))
        let slots: [[Int]] = charInfo.isEmpty
            ? [[0, -9, -33], [0, -5, -8], [0, -6, -15], [5, -17, -24]]
            : charInfo[safeFrame]
        let isGunStowedBehind = (safeFrame >= 2 && safeFrame <= 9)

        ZStack {
            Ellipse()
                .fill(Color.black.opacity(0.30))
                .frame(width: 24 * scale, height: 5.5 * scale)
                .offset(y: 1 * scale)

            if showRunDust {
                Circle()
                    .fill(Color.white.opacity(0.65))
                    .frame(width: 6.5 * scale, height: 6.5 * scale)
                    .offset(x: -14 * scale, y: -2 * scale)
                Circle()
                    .fill(Color.white.opacity(0.42))
                    .frame(width: 4.5 * scale, height: 4.5 * scale)
                    .offset(x: -20 * scale, y: -5 * scale)
            }

            if isGunStowedBehind {
                if let weapon = weapon { drawPart(entry: weapon, slot: slots[3]) }
                if let leg = leg { drawPart(entry: leg, slot: slots[1]) }
                if let bodyPart = bodyPart { drawPart(entry: bodyPart, slot: slots[2]) }
                if let head = head { drawPart(entry: head, slot: slots[0]) }
            } else {
                if let leg = leg { drawPart(entry: leg, slot: slots[1]) }
                if let bodyPart = bodyPart { drawPart(entry: bodyPart, slot: slots[2]) }
                if let head = head { drawPart(entry: head, slot: slots[0]) }
                if let weapon = weapon { drawPart(entry: weapon, slot: slots[3]) }
            }

            if showMuzzleFlash {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [.white, Color(hex: 0xFFE650), Color(hex: 0xFF6B1A).opacity(0)],
                            center: .center,
                            startRadius: 1,
                            endRadius: 12 * scale
                        )
                    )
                    .frame(width: 24 * scale, height: 24 * scale)
                    .offset(x: 22 * scale, y: -20 * scale)
            }
        }
        .scaleEffect(x: facingRight ? 1.0 : -1.0, y: 1.0)
    }

    @ViewBuilder
    private func drawPart(entry: PartEntry, slot: [Int]) -> some View {
        let piIdx = max(0, min(slot[0], max(0, entry.pi.count - 1)))
        let cdx = CGFloat(slot[1])
        let cdy = CGFloat(slot[2])
        let pi = entry.pi[piIdx]
        let imgId = pi[0]
        let pdx = CGFloat(pi[1])
        let pdy = CGFloat(pi[2])

        if let uiImg = SpriteAtlasManager.shared.spriteImage(for: imgId) {
            let w1x = uiImg.size.width
            let h1x = uiImg.size.height
            let centerX = (cdx + pdx + w1x * 0.5) * scale
            let centerY = (cdy + pdy + h1x * 0.5) * scale

            Image(uiImage: uiImg)
                .interpolation(.none)
                .resizable()
                .frame(width: w1x * scale, height: h1x * scale)
                .offset(x: centerX, y: centerY)
        }
    }
}

struct SnowfallOverlayView: View {
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
            Canvas { ctx, size in
                let t = timeline.date.timeIntervalSinceReferenceDate
                for i in 0..<28 {
                    let seed = Double(i) * 13.37
                    let speed = 18.0 + Double(i % 5) * 9.0
                    let xBase = (sin(seed) * 0.5 + 0.5) * size.width
                    let drift = sin(t * 0.9 + seed) * 16.0
                    let y = (t * speed + seed * 37.0).truncatingRemainder(dividingBy: Double(size.height + 20)) - 10.0
                    let r = CGFloat(1.4 + Double(i % 3) * 0.9)
                    let rect = CGRect(x: xBase + drift, y: y, width: r * 2, height: r * 2)
                    ctx.fill(Path(ellipseIn: rect), with: .color(.white.opacity(0.65)))
                }
            }
        }
        .allowsHitTesting(false)
    }
}

struct GlossyGoldButton: View {
    let title: String
    var height: CGFloat = 34
    var fontSize: CGFloat = 14
    var isPrimary: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isPrimary
                                ? [Color(hex: 0xFFD966), Color(hex: 0xF59F22), Color(hex: 0xDF7712)]
                                : [Color(hex: 0xFFF099), Color(hex: 0xF9C646), Color(hex: 0xE69A22)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                // Glossy top specular shine
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 9, style: .continuous)
                        .fill(
                            LinearGradient(
                                colors: [Color.white.opacity(0.62), Color.white.opacity(0.08)],
                                startPoint: .top,
                                endPoint: .bottom
                            )
                        )
                        .frame(height: height * 0.42)
                        .padding(.horizontal, 4)
                        .padding(.top, 2.5)
                    Spacer()
                }
                RoundedRectangle(cornerRadius: 11, style: .continuous)
                    .stroke(ArmyTheme.goldBorder, lineWidth: 2.2)

                Text(title)
                    .font(.system(size: fontSize, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyTheme.goldText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.horizontal, 8)
            }
            .frame(height: height)
            .shadow(color: .black.opacity(0.28), radius: 2.5, y: 2)
        }
        .buttonStyle(.plain)
    }
}

struct GlossySquareBtn: View {
    var icon: String? = nil
    var label: String? = nil
    var isBackWithBars: Bool = false
    var width: CGFloat = 46
    var height: CGFloat = 36
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0xFFF090), Color(hex: 0xF5B935), Color(hex: 0xDF8E18)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                VStack(spacing: 0) {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(Color.white.opacity(0.55))
                        .frame(height: height * 0.36)
                        .padding(.horizontal, 4)
                        .padding(.top, 2)
                    Spacer()
                }
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(ArmyTheme.goldBorder, lineWidth: 2.2)

                if isBackWithBars {
                    HStack(spacing: 2.5) {
                        Image(systemName: "arrowtriangle.left.fill")
                            .font(.system(size: 15, weight: .black))
                            .foregroundColor(ArmyTheme.goldText)
                        ForEach(0..<3, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 1)
                                .fill(ArmyTheme.goldText)
                                .frame(width: 2.5, height: 11)
                        }
                    }
                } else if let label = label {
                    Text(label)
                        .font(.system(size: 13, weight: .black, design: .rounded))
                        .foregroundColor(ArmyTheme.goldText)
                } else if let icon = icon {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(ArmyTheme.goldText)
                }
            }
            .frame(width: width, height: height)
            .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
        }
        .buttonStyle(.plain)
    }
}
