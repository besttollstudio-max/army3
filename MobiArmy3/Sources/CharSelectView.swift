import SwiftUI

struct CharSelectView: View {
    @EnvironmentObject var state: OfflineGameState

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cardW = min(max(w * 0.38, 285), 355)
            let cardH = min(max(h * 0.72, 240), 296)
            let isRunning = state.isHoldingLeft || state.isHoldingRight

            ZStack {
                // 100% Full Tràn Viền HD Background
                Image(state.bgNames[state.bgIndex])
                    .resizable()
                    .interpolation(state.bgIndex == 0 ? .high : .none)
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()
                    .ignoresSafeArea(.all)

                // Falling Snowflakes like the picture
                if state.snowEnabled {
                    SnowfallOverlayView()
                        .ignoresSafeArea(.all)
                }

                // Left location title "Khu công nghệ"
                VStack {
                    Spacer()
                    HStack {
                        Text(state.bgTitles[state.bgIndex])
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.9), radius: 2, x: 1, y: 1)
                            .padding(.leading, 22)
                        Spacer()
                    }
                    Spacer()
                }

                // Top Bar (Back arrow with bars, center 60 FPS / mobiarmy3.me, MOD button)
                VStack {
                    HStack(alignment: .top) {
                        GlossySquareBtn(isBackWithBars: true, width: 48, height: 36) {
                            state.cycleBackground(1)
                        }

                        Spacer()

                        VStack(spacing: 1) {
                            Text("60 FPS · Offline")
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.92))
                            Text("mobiarmy3.me · Góc \(OfflineGameState.aimAnglesDeg[state.aimStep])°")
                                .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.85))
                        }
                        .shadow(color: .black.opacity(0.85), radius: 2)

                        Spacer()

                        GlossySquareBtn(label: "MOD", width: 54, height: 36) {
                            withAnimation(.easeOut(duration: 0.16)) {
                                state.showModPanel.toggle()
                            }
                        }
                    }
                    .padding(.horizontal, 18)
                    .padding(.top, 12)
                    Spacer()
                }

                // Center Glossy Golden Card matching the reference picture
                VStack(spacing: 0) {
                    ZStack {
                        // Outer glossy bevelled card body
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: 0xFFEA8A), Color(hex: 0xF9C64C), Color(hex: 0xE89D2C)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        // Soft glossy top sheen
                        VStack(spacing: 0) {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.45), Color.white.opacity(0.0)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(height: 36)
                                .padding(.horizontal, 4)
                                .padding(.top, 3)
                            Spacer()
                        }
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(ArmyTheme.goldBorder, lineWidth: 2.5)

                        VStack(spacing: 8) {
                            // Recessed Name Field
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color(hex: 0xF0C35B).opacity(0.85))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .stroke(Color.white.opacity(0.45), lineWidth: 1)
                                    )
                                TextField("Tên nhân vật", text: $state.playerName)
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyTheme.goldText)
                                    .padding(.horizontal, 12)
                            }
                            .frame(height: 32)

                            // Character Stage (NO black box!) + 3 Glossy Pill Buttons
                            HStack(spacing: 10) {
                                VStack(spacing: 2) {
                                    Text("Số đạn: \(state.weaponBullets)")
                                        .font(.system(size: 12.5, weight: .heavy, design: .rounded))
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
                                    .frame(width: 112, height: 86)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        state.stepAimAngle(1)
                                    }
                                }
                                .frame(width: 114)

                                VStack(spacing: 6) {
                                    GlossyGoldButton(title: state.currentHairLabel, height: 32) {
                                        state.cycleHead(1)
                                    }
                                    GlossyGoldButton(title: state.currentOutfitLabel, height: 32) {
                                        state.cycleOutfit(1)
                                    }
                                    GlossyGoldButton(title: state.currentWeaponLabel, height: 32) {
                                        state.cycleWeapon(1)
                                    }
                                }
                            }

                            // 6 Extracted Glossy Cartoon Stat Icons Grid (2x3)
                            VStack(spacing: 5) {
                                HStack(spacing: 6) {
                                    statCell(asset: "icon_hp", val: "\(state.bonusHP)")
                                    statCell(asset: "icon_armor", val: "\(state.bonusArmor)")
                                    statCell(asset: "icon_atk", val: "\(state.weaponDamage)")
                                }
                                HStack(spacing: 6) {
                                    statCell(asset: "icon_star", val: "\(state.bonusStar)")
                                    statCell(asset: "icon_team", val: "\(state.bonusTeam)")
                                    statCell(asset: "icon_delay", val: "\(state.weaponDelay)")
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                    }
                    .frame(width: cardW, height: cardH)
                    .shadow(color: .black.opacity(0.42), radius: 10, y: 5)

                    // Overlapping "Bắt đầu" Glossy Orange-Gold Button
                    GlossyGoldButton(title: "Bắt đầu", height: 38, fontSize: 15, isPrimary: true) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            state.screen = .offlineArena
                        }
                    }
                    .frame(width: 136)
                    .offset(y: -14)
                }
                .offset(y: 12)

                // Bottom Edge Controls: Left/Right Run Arrows + Right Aim & Glowing Golden Orb
                VStack {
                    Spacer()
                    HStack(alignment: .bottom) {
                        HStack(spacing: 12) {
                            holdCartoonArrow(isLeft: true)
                            holdCartoonArrow(isLeft: false)
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            GlossySquareBtn(icon: "arrowtriangle.down.fill", width: 34, height: 34) {
                                state.stepAimAngle(-1)
                            }
                            GlossySquareBtn(icon: "arrowtriangle.up.fill", width: 34, height: 34) {
                                state.stepAimAngle(1)
                            }
                            // Glowing Golden Fire Orb matching bottom-right of picture
                            Button {
                                state.triggerPreviewFire()
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(
                                            RadialGradient(
                                                colors: [Color(hex: 0xFFF7B2), Color(hex: 0xFFC738), Color(hex: 0xE58A14)],
                                                center: .topLeading,
                                                endRadius: 34
                                            )
                                        )
                                    Circle()
                                        .stroke(ArmyTheme.goldBorder, lineWidth: 2.5)
                                    Image(systemName: "sparkle")
                                        .font(.system(size: 20, weight: .bold))
                                        .foregroundColor(.white.opacity(0.85))
                                }
                                .frame(width: 48, height: 48)
                                .shadow(color: .black.opacity(0.38), radius: 4, y: 2)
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
        .ignoresSafeArea(.all)
    }

    private func holdCartoonArrow(isLeft: Bool) -> some View {
        let active = isLeft ? state.isHoldingLeft : state.isHoldingRight
        return ZStack {
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .fill(
                    LinearGradient(
                        colors: active
                            ? [Color(hex: 0xFFB030), Color(hex: 0xD96A0A)]
                            : [Color(hex: 0xFFF090), Color(hex: 0xF4B328)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            RoundedRectangle(cornerRadius: 11, style: .continuous)
                .stroke(ArmyTheme.goldBorder, lineWidth: 2.2)
            Image(systemName: isLeft ? "arrow.left" : "arrow.right")
                .font(.system(size: 20, weight: .black))
                .foregroundColor(ArmyTheme.goldText)
        }
        .frame(width: 46, height: 40)
        .shadow(color: .black.opacity(0.35), radius: 3, y: 2)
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

    private func statCell(asset: String, val: String) -> some View {
        HStack(spacing: 5) {
            Image(asset)
                .resizable()
                .scaledToFit()
                .frame(width: 28, height: 28)
            Text(val)
                .font(.system(size: 13.5, weight: .heavy, design: .rounded))
                .foregroundColor(ArmyTheme.goldText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
