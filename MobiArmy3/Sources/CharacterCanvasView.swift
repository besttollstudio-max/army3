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
            // Subtle ground shadow right under feet (y = 0)
            Ellipse()
                .fill(Color.black.opacity(0.28))
                .frame(width: 22 * scale, height: 5 * scale)
                .offset(y: 1 * scale)

            if showRunDust {
                Circle()
                    .fill(Color.white.opacity(0.55))
                    .frame(width: 6 * scale, height: 6 * scale)
                    .offset(x: -14 * scale, y: -2 * scale)
                Circle()
                    .fill(Color.white.opacity(0.35))
                    .frame(width: 4 * scale, height: 4 * scale)
                    .offset(x: -20 * scale, y: -5 * scale)
            }

            if isGunStowedBehind {
                if let weapon = weapon {
                    drawPart(entry: weapon, slot: slots[3])
                }
                if let leg = leg {
                    drawPart(entry: leg, slot: slots[1])
                }
                if let bodyPart = bodyPart {
                    drawPart(entry: bodyPart, slot: slots[2])
                }
                if let head = head {
                    drawPart(entry: head, slot: slots[0])
                }
            } else {
                if let leg = leg {
                    drawPart(entry: leg, slot: slots[1])
                }
                if let bodyPart = bodyPart {
                    drawPart(entry: bodyPart, slot: slots[2])
                }
                if let head = head {
                    drawPart(entry: head, slot: slots[0])
                }
                if let weapon = weapon {
                    drawPart(entry: weapon, slot: slots[3])
                }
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
            let topLeftX = cdx + pdx
            let topLeftY = cdy + pdy
            let centerX = (topLeftX + w1x * 0.5) * scale
            let centerY = (topLeftY + h1x * 0.5) * scale

            Image(uiImage: uiImg)
                .interpolation(.none)
                .resizable()
                .frame(width: w1x * scale, height: h1x * scale)
                .offset(x: centerX, y: centerY)
        }
    }
}

struct GoldButton: View {
    let title: String
    var height: CGFloat = 34
    var fontSize: CGFloat = 14
    var isPrimary: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isPrimary
                                ? [Color(hex: 0xFFCB47), Color(hex: 0xF0831A)]
                                : [Color(hex: 0xFFE87C), Color(hex: 0xF2B134)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .stroke(ArmyTheme.goldBorder, lineWidth: 2)
                Text(title)
                    .font(.system(size: fontSize, weight: .heavy, design: .rounded))
                    .foregroundColor(ArmyTheme.goldText)
                    .lineLimit(1)
                    .minimumScaleFactor(0.75)
                    .padding(.horizontal, 8)
            }
            .frame(height: height)
            .shadow(color: .black.opacity(0.24), radius: 2, y: 2)
        }
        .buttonStyle(.plain)
    }
}

struct GoldSquareBtn: View {
    let icon: String
    var label: String? = nil
    var size: CGFloat = 38
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: 0xFFE678), Color(hex: 0xEFA426)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                RoundedRectangle(cornerRadius: 9, style: .continuous)
                    .stroke(ArmyTheme.goldBorder, lineWidth: 2)
                if let label = label {
                    Text(label)
                        .font(.system(size: 12, weight: .black, design: .rounded))
                        .foregroundColor(ArmyTheme.goldText)
                } else {
                    Image(systemName: icon)
                        .font(.system(size: 16, weight: .black))
                        .foregroundColor(ArmyTheme.goldText)
                }
            }
            .frame(width: label == nil ? size : max(52, size), height: size * 0.84)
            .shadow(color: .black.opacity(0.30), radius: 3, y: 2)
        }
        .buttonStyle(.plain)
    }
}
