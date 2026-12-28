import SwiftUI

struct CharSelectView: View {
    @EnvironmentObject var state: OfflineGameState

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let cardW = min(max(w * 0.44, 310), 390)
            let cardH = min(max(h * 0.74, 245), 305)

            ZStack {
                // Real original background from cache (b00 / b01 / b110)
                Image(state.bgNames[state.bgIndex])
                    .resizable()
                    .interpolation(.none)
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()

                // Subtle twilight tint
                LinearGradient(
                    colors: [Color.black.opacity(0.18), Color.clear, Color.black.opacity(0.28)],
                    startPoint: .top,
                    endPoint: .bottom
                )

                // Top HUD
                VStack {
                    HStack {
                        GoldSquareBtn(icon: "arrow.left.arrow.right") {
                            state.facingRight.toggle()
                        }

                        Spacer()

                        VStack(spacing: 1) {
                            Text("MOBI ARMY 3 · OFFLINE")
                                .font(.system(size: 12, weight: .black, design: .monospaced))
                                .foregroundColor(.white)
                            Text(state.bgTitles[state.bgIndex])
                                .font(.system(size: 10, weight: .bold, design: .rounded))
                                .foregroundColor(ArmyTheme.amber)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 4)
                        .background(Color.black.opacity(0.45))
                        .cornerRadius(8)

                        Spacer()

                        GoldSquareBtn(icon: "slider.horizontal.3", label: "MOD") {
                            withAnimation(.easeOut(duration: 0.18)) {
                                state.showModPanel.toggle()
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    Spacer()
                }

                // Center Golden Character Selection Card
                VStack(spacing: 0) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [Color(hex: 0xFFE37E), Color(hex: 0xF5B946), Color(hex: 0xE89F2F)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .stroke(ArmyTheme.goldBorder, lineWidth: 2.5)

                        VStack(spacing: 8) {
                            // Player Name Input
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(Color(hex: 0xF2CA66))
                                    .overlay(RoundedRectangle(cornerRadius: 8).stroke(ArmyTheme.goldBorder.opacity(0.45), lineWidth: 1.2))
                                TextField("Tên nhân vật", text: $state.playerName)
                                    .font(.system(size: 14, weight: .bold, design: .rounded))
                                    .foregroundColor(ArmyTheme.goldText)
                                    .padding(.horizontal, 10)
                            }
                            .frame(height: 30)

                            // Character Stage + Selectors
                            HStack(spacing: 10) {
                                VStack(spacing: 3) {
                                    Text("Số đạn: \(state.currentBullets)")
                                        .font(.system(size: 12, weight: .heavy, design: .rounded))
                                        .foregroundColor(ArmyTheme.goldText)

                                    ZStack {
                                        RoundedRectangle(cornerRadius: 10)
                                            .fill(Color.black.opacity(0.14))
                                        AssembledCharacterView(
                                            head: state.currentHead,
                                            bodyPart: state.currentBody,
                                            leg: state.currentLeg,
                                            weapon: state.currentWeapon,
                                            action: state.previewAction,
                                            animTick: state.animTick,
                                            aimIndex: state.aimIndex,
                                            facingRight: state.facingRight,
                                            scale: CGFloat(state.spriteScale)
                                        )
                                    }
                                    .frame(width: 126, height: 102)
                                    .onTapGesture {
                                        state.cyclePreviewAction()
                                    }

                                    Text(state.previewAction.rawValue)
                                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                                        .foregroundColor(ArmyTheme.goldText.opacity(0.8))
                                }
                                .frame(width: 130)

                                VStack(spacing: 6) {
                                    GoldButton(title: "Tóc #\(state.headIdx + 1)/\(max(1, state.heads.count))", height: 32) {
                                        state.cycleHead(1)
                                    }
                                    GoldButton(title: "Bộ đồ #\(state.bodyIdx + 1)/\(max(1, state.bodies.count))", height: 32) {
                                        state.cycleOutfit(1)
                                    }
                                    GoldButton(title: "Súng #\(state.weaponIdx + 1)/\(max(1, state.weapons.count))", height: 32) {
                                        state.cycleWeapon(1)
                                    }
                                }
                            }

                            // 6 Stat Icons Grid
                            VStack(spacing: 5) {
                                HStack(spacing: 8) {
                                    statCell(icon: "heart.fill", color: Color(hex: 0xE83845), val: "\(state.currentHP)")
                                    statCell(icon: "shield.fill", color: Color(hex: 0xD98218), val: "\(state.currentArmor)")
                                    statCell(icon: "scope", color: Color(hex: 0xB85C00), val: "\(state.currentAttack)")
                                }
                                HStack(spacing: 8) {
                                    statCell(icon: "star.fill", color: Color(hex: 0xE5A00D), val: "1")
                                    statCell(icon: "person.2.fill", color: Color(hex: 0x7A49D9), val: "40")
                                    statCell(icon: "bolt.fill", color: Color(hex: 0x0088CC), val: "OFFLINE")
                                }
                            }
                        }
                        .padding(.horizontal, 14)
                        .padding(.vertical, 10)
                    }
                    .frame(width: cardW, height: cardH)
                    .shadow(color: .black.opacity(0.4), radius: 8, y: 4)

                    GoldButton(title: "Vào sân tập (Offline)", height: 36, fontSize: 14, isPrimary: true) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            state.screen = .offlineArena
                        }
                    }
                    .frame(width: 175)
                    .offset(y: -12)
                }
                .offset(y: 12)

                // Bottom-Left: Switch Background & Bottom-Right: Cycle Preview Action
                VStack {
                    Spacer()
                    HStack {
                        HStack(spacing: 8) {
                            GoldSquareBtn(icon: "arrowtriangle.left.fill", size: 38) {
                                state.cycleBackground(-1)
                            }
                            GoldSquareBtn(icon: "arrowtriangle.right.fill", size: 38) {
                                state.cycleBackground(1)
                            }
                        }
                        Spacer()
                        GoldSquareBtn(icon: "flame.fill", size: 42) {
                            state.cyclePreviewAction()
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

    private func statCell(icon: String, color: Color, val: String) -> some View {
        HStack(spacing: 5) {
            ZStack {
                RoundedRectangle(cornerRadius: 6)
                    .fill(Color.white.opacity(0.68))
                    .frame(width: 22, height: 22)
                Image(systemName: icon)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(color)
            }
            Text(val)
                .font(.system(size: 12, weight: .heavy, design: .rounded))
                .foregroundColor(ArmyTheme.goldText)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
