import SwiftUI

struct ModPanelView: View {
    @EnvironmentObject var state: OfflineGameState

    var body: some View {
        ZStack {
            Color.black.opacity(0.55)
                .ignoresSafeArea(.all)
                .onTapGesture {
                    state.showModPanel = false
                }

            VStack(spacing: 10) {
                HStack {
                    HStack(spacing: 6) {
                        Circle().fill(ArmyTheme.green).frame(width: 8, height: 8)
                        Text("ZERO MOD · HD FULLSCREEN")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(ArmyTheme.cyan)
                    }
                    Spacer()
                    Button {
                        state.showModPanel = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.white.opacity(0.75))
                    }
                    .buttonStyle(.plain)
                }

                Divider().background(Color.white.opacity(0.12))

                VStack(alignment: .leading, spacing: 9) {
                    VStack(alignment: .leading, spacing: 4) {
                        HStack {
                            Text("Tỉ lệ nhân vật")
                                .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                .foregroundColor(.white)
                            Spacer()
                            Text(String(format: "%.1fx", state.spriteScale))
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                                .foregroundColor(ArmyTheme.amber)
                        }
                        Slider(value: $state.spriteScale, in: 0.6...1.8, step: 0.1)
                            .tint(ArmyTheme.cyan)
                    }

                    Toggle(isOn: $state.unlockAllParts) {
                        Text("Mở full kho (22 tóc / 22 đồ / 29 súng)")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    .tint(ArmyTheme.green)

                    Toggle(isOn: $state.useHDCharacter) {
                        Text("Nhân vật HD (Đủ 17 frame chuẩn gốc)")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    .tint(ArmyTheme.amber)

                    Toggle(isOn: $state.snowEnabled) {
                        Text("Hiệu ứng tuyết rơi")
                            .font(.system(size: 11, weight: .semibold, design: .monospaced))
                            .foregroundColor(.white)
                    }
                    .tint(ArmyTheme.cyan)

                    HStack(spacing: 8) {
                        Text("F\(String(format: "%02d", state.currentPreviewFrameIndex))")
                        Spacer()
                        Text("Tóc:\(state.currentHead?.id ?? 0)")
                        Spacer()
                        Text("Áo:\(state.currentBody?.id ?? 0)")
                        Spacer()
                        Text("Súng:\(state.currentWeapon?.id ?? 0)")
                    }
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(ArmyTheme.green)
                    .padding(8)
                    .background(ArmyTheme.bgInput)
                    .cornerRadius(8)

                    HStack(spacing: 8) {
                        Button("Đổi nền map") {
                            state.cycleBackground(1)
                        }
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(ArmyTheme.bgInput)
                        .cornerRadius(8)
                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(ArmyTheme.cyan.opacity(0.4), lineWidth: 1))

                        Button("Ngẫu nhiên") {
                            state.cycleHead(Int.random(in: 1...4))
                            state.cycleOutfit(Int.random(in: 1...4))
                            state.cycleWeapon(Int.random(in: 1...3))
                        }
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(ArmyTheme.bgOuter)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(ArmyTheme.cyan)
                        .cornerRadius(8)
                    }
                }
            }
            .padding(14)
            .frame(width: 325)
            .background(ArmyTheme.bgCard)
            .cornerRadius(14)
            .overlay(RoundedRectangle(cornerRadius: 14).stroke(ArmyTheme.cyan.opacity(0.35), lineWidth: 1))
        }
    }
}
