import SwiftUI

struct MapSelectView: View {
    @ObservedObject var engine: GameEngine

    var body: some View {
        ZStack {
            ArmyTheme.bg.ignoresSafeArea()

            VStack(spacing: 10) {
                HStack {
                    Button {
                        engine.screen = .title
                    } label: {
                        HStack(spacing: 5) {
                            Image(systemName: "chevron.left")
                            Text("QUAY LẠI")
                        }
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(ArmyTheme.cyan)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .armyCard(border: ArmyTheme.cyan.opacity(0.5))
                    }
                    .buttonStyle(.plain)

                    Text("CHỌN BẢN ĐỒ & ĐỘ KHÓ")
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundColor(ArmyTheme.textPrimary)

                    Spacer()

                    HStack(spacing: 6) {
                        ForEach(BotDifficulty.allCases) { diff in
                            let active = engine.loadout.botDifficulty == diff
                            Button {
                                engine.loadout.botDifficulty = diff
                                engine.saveLoadout()
                            } label: {
                                Text("BOT \(diff.label)")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(active ? ArmyTheme.bg : ArmyTheme.textMuted)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 6)
                                    .background(RoundedRectangle(cornerRadius: 6).fill(active ? ArmyTheme.amber : ArmyTheme.card))
                                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(active ? ArmyTheme.amber : ArmyTheme.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                ScrollView(.vertical, showsIndicators: false) {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 190), spacing: 10)], spacing: 10) {
                        ForEach(Array(engine.mapChoices.enumerated()), id: \.element.id) { idx, mp in
                            let selected = engine.loadout.selectedMapIndex == idx
                            Button {
                                engine.loadout.selectedMapIndex = idx
                                engine.saveLoadout()
                                engine.openBattle(mode: .vsBot)
                            } label: {
                                VStack(alignment: .leading, spacing: 6) {
                                    HStack {
                                        Text(mp.name.uppercased())
                                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                                            .foregroundColor(selected ? ArmyTheme.cyan : ArmyTheme.textPrimary)
                                            .lineLimit(1)
                                        Spacer()
                                        Text(mp.isOriginal ? "GỐC" : "DEMO")
                                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                                            .foregroundColor(mp.isOriginal ? ArmyTheme.green : ArmyTheme.amber)
                                    }
                                    Text("\(mp.w)x\(mp.h) · \(mp.isOriginal ? "\(mp.brickCount) gạch" : "Phá đất")")
                                        .font(.system(size: 10, weight: .medium, design: .monospaced))
                                        .foregroundColor(ArmyTheme.textMuted)

                                    HStack {
                                        Spacer()
                                        Text("VÀO TRẬN →")
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .foregroundColor(ArmyTheme.cyan)
                                    }
                                }
                                .padding(10)
                                .armyCard(border: selected ? ArmyTheme.cyan : ArmyTheme.border, fill: selected ? ArmyTheme.cardElevated : ArmyTheme.card)
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 2)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }
}
