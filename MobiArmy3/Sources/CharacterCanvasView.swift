import SwiftUI

struct AssembledCharacterView: View {
    let head: PartEntry?
    let bodyPart: PartEntry?
    let leg: PartEntry?
    let weapon: PartEntry?
    let action: PreviewAction
    let animTick: Int
    let aimIndex: Int
    let facingRight: Bool
    let scale: CGFloat

    var body: some View {
        let breathY: CGFloat = (action == .idle && animTick % 2 == 1) ? 1.0 : 0.0
        let runPhase = animTick % 4
        let legFrame: Int = {
            if action == .run {
                let frames = [1, 2, 3, 4]
                return frames[runPhase]
            }
            return 0
        }()
        let bodyFrame: Int = {
            if action == .run {
                let frames = [1, 2, 3, 4]
                return frames[runPhase]
            }
            return 0
        }()
        let headFrame: Int = (action == .idle && animTick % 8 == 0) ? 1 : 0
        let gunFrame: Int = max(0, min(6, aimIndex))

        ZStack {
            // Ground shadow
            Ellipse()
                .fill(Color.black.opacity(0.28))
                .frame(width: 24 * scale, height: 6 * scale)
                .offset(y: 17 * scale)

            // 1. Legs (bottom layer)
            if let leg = leg {
                partLayer(entry: leg, frameIdx: legFrame, baseOffsetX: 0, baseOffsetY: 10)
            }

            // 2. Body / Torso
            if let bodyPart = bodyPart {
                partLayer(entry: bodyPart, frameIdx: bodyFrame, baseOffsetX: 0, baseOffsetY: 2 + breathY)
            }

            // 3. Head / Hair
            if let head = head {
                partLayer(entry: head, frameIdx: headFrame, baseOffsetX: 0, baseOffsetY: -10 + breathY)
            }

            // 4. Weapon (7-angle gun)
            if let weapon = weapon, action != .run {
                partLayer(entry: weapon, frameIdx: gunFrame, baseOffsetX: 6, baseOffsetY: 2 + breathY)
            }
        }
        .scaleEffect(x: facingRight ? 1.0 : -1.0, y: 1.0)
    }

    @ViewBuilder
    private func partLayer(entry: PartEntry, frameIdx: Int, baseOffsetX: CGFloat, baseOffsetY: CGFloat) -> some View {
        let safeIdx = min(frameIdx, max(0, entry.pi.count - 1))
        let tuple = entry.pi[safeIdx]
        let imgId = tuple[0]
        let dx = CGFloat(tuple[1])
        let dy = CGFloat(tuple[2])

        if let uiImg = SpriteAtlasManager.shared.spriteImage(for: imgId) {
            Image(uiImage: uiImg)
                .interpolation(.none)
                .resizable()
                .frame(width: uiImg.size.width * scale, height: uiImg.size.height * scale)
                .offset(x: (baseOffsetX + dx) * scale, y: (baseOffsetY + dy) * scale)
        }
    }
}

struct GoldButton: View {
    let title: String
    var height: CGFloat = 34
    var fontSize: CGFloat = 13
    var isPrimary: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: isPrimary
                                ? [Color(hex: 0xFFC247), Color(hex: 0xEE7F1B)]
                                : [Color(hex: 0xFFE97F), Color(hex: 0xF3B63A)],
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
            .shadow(color: .black.opacity(0.28), radius: 2, y: 2)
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
            .shadow(color: .black.opacity(0.32), radius: 3, y: 2)
        }
        .buttonStyle(.plain)
    }
}
