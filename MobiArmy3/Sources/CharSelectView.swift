import SwiftUI

struct CharSelectView: View {
    @EnvironmentObject var state: OfflineGameState

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cardW = min(max(w * 0.42, 290), 360)
            let cardH = min(max(h * 0.72, 240), 296)
            let isRunning = state.isHoldingLeft || state.isHoldingRight

            ZStack {
                // Original game background (default b110 Night City)
                Image(state.bgNames[state.bgIndex])
                    .resizable()
                    .interpolation(.none)
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()

                LinearGradient(
                    colors: [Color(hex: 0x161233).opacity(0.35), Color.clear, Color.black.opacity(0.22)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                // Left location badge like original screen
                VStack {
                    Spacer()
                    HStack {
                        Text(state.bgTitles[state.bgIndex])
                            .font(.system(size: 13, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.85), radius: 2, x: 1, y: 1)
                            .padding(.leading, 18)
                        Spacer()
                    }
                    Spacer()
                }

                // Top HUD
                VStack {
                    HStack {
                        GoldSquareBtn(icon: "arrow.left") {
                            state.cycleBackground(1)
                        }

                        Spacer()

                        VStack(spacing: 1) {
                            Text("60 FPS · OFFLINE")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(.white.opacity(0.9))
                            Text("Frame F\(String(format: "%02d", state.currentPreviewFrameIndex)) · Góc \(OfflineGameState.aimAnglesDeg[state.aimStep])°")
                                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                                .foregroundColor(ArmyTheme.amber)
                        }
                        .shadow(color: .black.opacity(0.8), radius: 2)

                        Spacer()

                        GoldSquareBtn(icon: "slider.horizontal.3", label: "MOD") {
                            withAnimation(.easeOut(duration: 0.16)) {
                                state.showModPanel.toggle()
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    Spacer()
                }

                // Center Golden Character Card (exact video layout)
                VStack(spacing: 0) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: 0xFFE27A), Color(hex: 0xF5B946), Color(hex: 0xE79D2E)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(ArmyTheme.goldBorder, lineWidth: 2.2)

                        VStack(spacing: 8) {
                            // Name Input
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(hex: 0xF1CA66))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(ArmyTheme.goldBorder.opacity(0.4), lineWidth: 1)
                                    )
                                TextField("Tên nhân vật", text: $state.playerName)
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyTheme.goldText)
                                    .padding(.horizontal, 10)
                            }
                            .frame(height: 30)

                            // Character Stage (directly on golden card, NO black box!) + 3 Selector Buttons
                            HStack(spacing: 10) {
                                VStack(spacing: 2) {
                                    Text("Số đạn: \(state.weaponBullets)")
                                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                                        .foregroundColor(ArmyTheme.goldText)

                                    ZStack {
                                        Color.clear
                                        AssembledCharacterView(
                                            head: state.currentHead,
                                            bodyPart: state.currentBody,
                                            leg: state.currentLeg,
                                            weapon: state.currentWeapon,
                                            frameIndex: state.currentPreviewFrameIndex,
                                            facingRight: state.facingRight,
                                            scale: CGFloat(state.spriteScale),
                                            showMuzzleFlash: state.recoilTicks > 0,
                                            showRunDust: isRunning
                                        )
                                        .offset(y: 34)
                                    }
                                    .frame(width: 118, height: 88)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        state.stepAimAngle(1)
                                    }
                                }
                                .frame(width: 120)

                                VStack(spacing: 6) {
                                    GoldButton(title: state.currentHairLabel, height: 32) {
                                        state.cycleHead(1)
                                    }
                                    GoldButton(title: state.currentOutfitLabel, height: 32) {
                                        state.cycleOutfit(1)
                                    }
                                    GoldButton(title: state.currentWeaponLabel, height: 32) {
                                        state.cycleWeapon(1)
                                    }
                                }
                            }

                            // 2x3 Stat Icons Grid
                            VStack(spacing: 5) {
                                HStack(spacing: 8) {
                                    statCell(icon: "heart.fill", color: Color(hex: 0xE83845), val: "\(state.bonusHP)")
                                    statCell(icon: "shield.fill", color: Color(hex: 0xD98218), val: "\(state.bonusArmor)")
                                    statCell(icon: "scope", color: Color(hex: 0xB85C00), val: "\(state.weaponDamage)")
                                }
                                HStack(spacing: 8) {
                                    statCell(icon: "star.fill", color: Color(hex: 0xE5A00D), val: "\(state.bonusStar)")
                                    statCell(icon: "person.2.fill", color: Color(hex: 0x7A49D9), val: "\(state.bonusTeam)")
                                    statCell(icon: "hourglass", color: Color(hex: 0x8E44AD), val: "\(state.weaponDelay)")
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                    }
                    .frame(width: cardW, height: cardH)
                    .shadow(color: .black.opacity(0.38), radius: 8, y: 4)

                    GoldButton(title: "Bắt đầu", height: 36, fontSize: 15, isPrimary: true) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            state.screen = .offlineArena
                        }
                    }
                    .frame(width: 132)
                    .offset(y: -12)
                }
                .offset(y: 12)

                // Bottom Controls: Hold Left/Right to RUN (F02..F06) + Right Aim/Fire Controls (F11..F17 & F23..F29)
                VStack {
                    Spacer()
                    HStack(alignment: .bottom) {
                        HStack(spacing: 10) {
                            holdRunArrow(icon: "arrowtriangle.left.fill", isLeft: true)
                            holdRunArrow(icon: "arrowtriangle.right.fill", isLeft: false)
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            GoldSquareBtn(icon: "arrowtriangle.down.fill", size: 34) {
                                state.stepAimAngle(-1)
                            }
                            GoldSquareBtn(icon: "arrowtriangle.up.fill", size: 34) {
                                state.stepAimAngle(1)
                            }
                            // Glowing Fire / Recoil Test Orb
                            Button {
                                state.triggerPreviewFire()
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [Color(hex: 0xFFF08A), Color(hex: 0xF39C12)],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                    Circle()
                                        .stroke(ArmyTheme.goldBorder, lineWidth: 2.5)
                                    Image(systemName: "flame.fill")
                                        .font(.system(size: 18, weight: .black))
                                        .foregroundColor(ArmyTheme.goldText)
                                }
                                .frame(width: 44, height: 44)
                                .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 12)
                }
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea()
    }

    private func holdRunArrow(icon: String, isLeft: Bool) -> some View {
        let active = isLeft ? state.isHoldingLeft : state.isHoldingRight
        return ZStack {
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: active
                            ? [Color(hex: 0xFFAE33), Color(hex: 0xD96B0B)]
                            : [Color(hex: 0xFFE678), Color(hex: 0xEFA426)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            RoundedRectangle(cornerRadius: 10, style: .continuous)
                .stroke(ArmyTheme.goldBorder, lineWidth: 2)
            Image(systemName: icon)
                .font(.system(size: 18, weight: .black))
                .foregroundColor(ArmyTheme.goldText)
        }
        .frame(width: 44, height: 38)
        .shadow(color: .black.opacity(0.32), radius: 3, y: 2)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in
                    if isLeft {
                        state.facingRight = false
                        state.isHoldingLeft = true
                        state.isHoldingRight = false
                    } else {
                        state.facingRight = true
                        state.isHoldingRight = true
                        state.isHoldingLeft = false
                    }
                    state.animMode = .run
                }
                .onEnded { _ in
                    state.isHoldingLeft = false
                    state.isHoldingRight = false
                    state.animMode = .idle
                }
        )
    }

    private func statCell(icon: String, color: Color, val: String) -> some View {
        HStack(spacing: 5) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white.opacity(0.75))
                    .frame(width: 22, height: 22)
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(color)
            }
            Text(val)
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .foregroundColor(ArmyTheme.goldText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
