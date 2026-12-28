import SwiftUI

struct TitleView: View {
    @ObservedObject var engine: GameEngine

    private var previewFighter: Fighter {
        let lo = engine.loadout
        return Fighter(
            isPlayer: true,
            name: lo.callsign,
            x: 0,
            y: 0,
            facing: 1,
            aimAngleDeg: 24,
            grounded: true,
            hp: 1000,
            maxHP: 1000,
            atkBonus: lo.preset.bonusATK,
            defense: lo.preset.defense,
            weapon: lo.weapon,
            hairId: lo.hairId,
            headbandId: lo.headbandId,
            outfitId: lo.outfitId,
            useOriginalParts: lo.useOriginalParts && engine.loader.isOriginalPacked,
            realHeadPartIdx: lo.realHeadPartIdx,
            realBodyPartIdx: lo.realBodyPartIdx,
            realLegPartIdx: lo.realLegPartIdx,
            realGunPartIdx: lo.realGunPartIdx,
            items: [:]
        )
    }

    var body: some View {
        ZStack {
            ArmyTheme.bg.ignoresSafeArea()

            HStack(spacing: 18) {
                // Left column: Title + live soldier showcase
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Text("ARMY REBORN")
                            .font(.system(size: 32, weight: .black, design: .monospaced))
                            .foregroundColor(ArmyTheme.textPrimary)
                        Text("v1.0")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(ArmyTheme.cyan)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 3)
                            .armyCard(border: ArmyTheme.cyan.opacity(0.6), fill: ArmyTheme.card)
                    }

                    Text(engine.assetSummaryText)
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(engine.assetPacked ? ArmyTheme.green : ArmyTheme.amber)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .armyCard(border: (engine.assetPacked ? ArmyTheme.green : ArmyTheme.amber).opacity(0.5), fill: ArmyTheme.card)

                    ZStack {
                        RoundedRectangle(cornerRadius: 10, style: .continuous)
                            .fill(ArmyTheme.card)
                            .overlay(
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .stroke(ArmyTheme.border, lineWidth: 1)
                            )
                        CharacterPreviewView(fighter: previewFighter, loader: engine.loader, scaleFactor: 3.1)
                            .padding(8)

                        VStack {
                            HStack {
                                Text(engine.loadout.weapon.displayName.uppercased())
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(Color(hex: engine.loadout.weapon.accentHex))
                                Spacer()
                                Text("+\(engine.loadout.preset.bonusHP) HP")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(ArmyTheme.amber)
                                Text("+\(engine.loadout.preset.bonusATK) ATK")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(ArmyTheme.green)
                            }
                            Spacer()
                            HStack {
                                Text("THẮNG \(engine.loadout.wins)/\(engine.loadout.matches)")
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundColor(ArmyTheme.textMuted)
                                Spacer()
                                Text("MAP: \(engine.currentMapName)")
                                    .font(.system(size: 11, weight: .semibold, design: .monospaced))
                                    .foregroundColor(ArmyTheme.cyan)
                            }
                        }
                        .padding(10)
                    }
                    .frame(maxWidth: .infinity, maxHeight: 205)
                }
                .frame(maxWidth: .infinity)

                // Right column: Primary action menu
                VStack(spacing: 10) {
                    menuButton(
                        title: "ĐẤU BOT (vs NPC)",
                        subtitle: "Độ khó: \(engine.loadout.botDifficulty.label)",
                        accent: ArmyTheme.cyan,
                        primary: true
                    ) {
                        engine.openBattle(mode: .vsBot)
                    }

                    menuButton(
                        title: "SÂN TẬP TRỐNG",
                        subtitle: "Test chạy, nhảy, xoay súng & phá đất",
                        accent: ArmyTheme.green,
                        primary: false
                    ) {
                        engine.openBattle(mode: .training)
                    }

                    menuButton(
                        title: "NHÂN VẬT & SÚNG",
                        subtitle: "Tóc, băng đô, áo, 5 súng & chỉ số",
                        accent: ArmyTheme.amber,
                        primary: false
                    ) {
                        engine.screen = .armory
                    }

                    menuButton(
                        title: "CHỌN BẢN ĐỒ",
                        subtitle: "\(engine.mapChoices.count) map khả dụng",
                        accent: ArmyTheme.textMuted,
                        primary: false
                    ) {
                        engine.screen = .mapSelect
                    }
                }
                .frame(width: 265)
            }
            .padding(.horizontal, 20)
            .padding(.vertical, 14)
        }
    }

    private func menuButton(
        title: String,
        subtitle: String,
        accent: Color,
        primary: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.system(size: 15, weight: .bold, design: .monospaced))
                        .foregroundColor(primary ? ArmyTheme.bg : ArmyTheme.textPrimary)
                    Text(subtitle)
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundColor(primary ? ArmyTheme.bg.opacity(0.8) : ArmyTheme.textMuted)
                }
                Spacer()
                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundColor(primary ? ArmyTheme.bg : accent)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .fill(primary ? accent : ArmyTheme.card)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8, style: .continuous)
                    .stroke(primary ? accent : accent.opacity(0.45), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}
