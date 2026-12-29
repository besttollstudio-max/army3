import SwiftUI

struct CharSelectView: View {
    @EnvironmentObject var state: OfflineGameState

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let safeL = max(18, geo.safeAreaInsets.leading + 6)
            let safeR = max(18, geo.safeAreaInsets.trailing + 6)
            let safeT = max(12, geo.safeAreaInsets.top + 4)
            let safeB = max(12, geo.safeAreaInsets.bottom + 2)

            // Authentic compact golden panel (~60% screen height on iPhone 14 Pro Max)
            let cardH = min(max(h * 0.62, 234), 278)
            let cardW = min(max(cardH * 1.15, 272), 324)
            // Authentic ~46pt body height (~62pt square canvas including gun) at 1.0x
            let hdFrameSize: CGFloat = 62.0 * CGFloat(state.spriteScale)

            ZStack {
                // Full Tràn Viền HD Background
                Image(state.bgNames[state.bgIndex])
                    .resizable()
                    .interpolation(state.bgIndex == 0 ? .high : .none)
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()
                    .ignoresSafeArea(.all)

                // Falling Snowflakes
                if state.snowEnabled {
                    SnowfallOverlayView()
                        .ignoresSafeArea(.all)
                }

                // Left location badge "Khu công nghệ"
                VStack {
                    Spacer()
                    HStack {
                        Text(state.bgTitles[state.bgIndex])
                            .font(.system(size: 14, weight: .heavy, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black.opacity(0.95), radius: 2, x: 1, y: 1)
                            .padding(.leading, safeL + 4)
                        Spacer()
                    }
                    Spacer()
                }

                // Top Bar (Real extracted Back & MOD buttons)
                VStack {
                    HStack(alignment: .top) {
                        Button {
                            state.cycleBackground(1)
                        } label: {
                            Image("ui_btn_back")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 36)
                                .shadow(color: .black.opacity(0.4), radius: 3, y: 2)
                        }
                        .buttonStyle(.plain)

                        Spacer()

                        VStack(spacing: 1) {
                            Text("60 FPS, 16 ms")
                                .font(.system(size: 10.5, weight: .bold, design: .rounded))
                                .foregroundColor(.white.opacity(0.92))
                            Text("mobiarmy3.me · \(state.animMode.rawValue) · \(OfflineGameState.aimAnglesDeg[state.aimStep])°")
                                .font(.system(size: 9.5, weight: .semibold, design: .rounded))
                                .foregroundColor(.white.opacity(0.86))
                        }
                        .shadow(color: .black.opacity(0.9), radius: 2)

                        Spacer()

                        Button {
                            withAnimation(.easeOut(duration: 0.16)) {
                                state.showModPanel.toggle()
                            }
                        } label: {
                            Image("ui_btn_mod")
                                .resizable()
                                .scaledToFit()
                                .frame(height: 36)
                                .shadow(color: .black.opacity(0.4), radius: 3, y: 2)
                        }
                        .buttonStyle(.plain)
                    }
                    .padding(.leading, safeL)
                    .padding(.trailing, safeR)
                    .padding(.top, safeT)
                    Spacer()
                }

                // Center Glossy Golden Card
                VStack(spacing: 0) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: 0xFFEA8A), Color(hex: 0xF9C64C), Color(hex: 0xE89D2C)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        VStack(spacing: 0) {
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.white.opacity(0.48), Color.white.opacity(0.0)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                                .frame(height: 32)
                                .padding(.horizontal, 4)
                                .padding(.top, 3)
                            Spacer()
                        }
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(ArmyTheme.goldBorder, lineWidth: 2.5)

                        VStack(spacing: 7) {
                            // Recessed Name Field
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(Color(hex: 0xF0C35B).opacity(0.85))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                                            .stroke(Color.white.opacity(0.45), lineWidth: 1)
                                    )
                                TextField("Tên nhân vật", text: $state.playerName)
                                    .font(.system(size: 13.5, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyTheme.goldText)
                                    .padding(.horizontal, 12)
                            }
                            .frame(height: 30)

                            // Character Stage (compact authentic 46pt scale) + 3 Glossy Pill Buttons
                            HStack(spacing: 10) {
                                VStack(spacing: 2) {
                                    Text("Số đạn: \(state.weaponBullets)")
                                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                                        .foregroundColor(ArmyTheme.goldText)

                                    ZStack {
                                        Color.clear
                                        if state.useHDCharacter {
                                            HDCharacterView(
                                                headIdx: state.headIdx,
                                                animMode: state.animMode,
                                                aimStep: state.aimStep,
                                                holsterStep: state.holsterStep,
                                                animTick: state.animTick,
                                                facingRight: state.facingRight,
                                                frameSize: hdFrameSize,
                                                showMuzzleFlash: state.recoilTicks > 0
                                            )
                                        } else {
                                            AssembledCharacterView(
                                                head: state.currentHead,
                                                bodyPart: state.currentBody,
                                                leg: state.currentLeg,
                                                weapon: state.currentWeapon,
                                                frameIndex: state.currentPreviewFrameIndex,
                                                facingRight: state.facingRight,
                                                scale: CGFloat(state.spriteScale) * 1.4,
                                                showMuzzleFlash: state.recoilTicks > 0,
                                                showRunDust: state.animMode == .run
                                            )
                                            .offset(y: 22)
                                        }
                                    }
                                    .frame(width: 106, height: 76)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        state.stepAimAngle(1)
                                    }
                                }
                                .frame(width: 108)

                                VStack(spacing: 6) {
                                    GlossyGoldButton(title: state.currentHairLabel, height: 29, fontSize: 13) {
                                        state.cycleHead(1)
                                    }
                                    GlossyGoldButton(title: state.currentOutfitLabel, height: 29, fontSize: 13) {
                                        state.cycleOutfit(1)
                                    }
                                    GlossyGoldButton(title: state.currentWeaponLabel, height: 29, fontSize: 13) {
                                        state.cycleWeapon(1)
                                    }
                                }
                            }

                            // 6 Extracted Glossy Cartoon Stat Icons (2x3)
                            VStack(spacing: 4) {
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
                        .padding(.horizontal, 13)
                        .padding(.vertical, 9)
                    }
                    .frame(width: cardW, height: cardH)
                    .shadow(color: .black.opacity(0.45), radius: 10, y: 5)

                    // Overlapping "Bắt đầu" Button (locked — does not enter lobby yet)
                    GlossyGoldButton(title: "Bắt đầu", height: 35, fontSize: 14.5, isPrimary: true) {
                        state.notifyLobbyLocked()
                    }
                    .frame(width: 132)
                    .offset(y: -13)
                }
                .offset(y: 10)

                // Toast banner when tapping "Bắt đầu"
                if let toast = state.lobbyToastMessage {
                    VStack {
                        Spacer()
                        Text(toast)
                            .font(.system(size: 11.5, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(ArmyTheme.bgCard.opacity(0.92))
                            .cornerRadius(10)
                            .overlay(RoundedRectangle(cornerRadius: 10).stroke(ArmyTheme.amber.opacity(0.65), lineWidth: 1))
                            .padding(.bottom, safeB + 52)
                    }
                    .transition(.opacity)
                }

                // Bottom Controls (Real extracted Golden Arrows & Fire Orb)
                VStack {
                    Spacer()
                    HStack(alignment: .bottom) {
                        HStack(spacing: 14) {
                            holdRealArrow(asset: "ui_arrow_left", isLeft: true)
                            holdRealArrow(asset: "ui_arrow_right", isLeft: false)
                        }

                        Spacer()

                        HStack(spacing: 8) {
                            GlossySquareBtn(icon: "arrowtriangle.down.fill", width: 34, height: 34) {
                                state.stepAimAngle(-1)
                            }
                            GlossySquareBtn(icon: "arrowtriangle.up.fill", width: 34, height: 34) {
                                state.stepAimAngle(1)
                            }
                            Button {
                                state.triggerPreviewFire()
                            } label: {
                                Image("ui_fire_orb")
                                    .resizable()
                                    .scaledToFit()
                                    .frame(width: 48, height: 48)
                                    .shadow(color: .black.opacity(0.42), radius: 4, y: 2)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.leading, safeL)
                    .padding(.trailing, safeR)
                    .padding(.bottom, safeB)
                }
            }
            .frame(width: w, height: h)
        }
        .ignoresSafeArea(.all)
    }

    private func holdRealArrow(asset: String, isLeft: Bool) -> some View {
        let active = isLeft ? state.isHoldingLeft : state.isHoldingRight
        return Image(asset)
            .resizable()
            .scaledToFit()
            .frame(width: 48, height: 44)
            .scaleEffect(active ? 0.92 : 1.0)
            .brightness(active ? -0.08 : 0)
            .shadow(color: .black.opacity(0.4), radius: 3, y: 2)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        state.beginRun(facingRight: !isLeft)
                    }
                    .onEnded { _ in
                        state.endRun()
                    }
            )
    }

    private func statCell(asset: String, val: String) -> some View {
        HStack(spacing: 5) {
            Image(asset)
                .resizable()
                .scaledToFit()
                .frame(width: 25, height: 25)
            Text(val)
                .font(.system(size: 13, weight: .heavy, design: .rounded))
                .foregroundColor(ArmyTheme.goldText)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
