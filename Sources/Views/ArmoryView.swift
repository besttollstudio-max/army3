import SwiftUI

struct ArmoryView: View {
    @ObservedObject var engine: GameEngine
    @State private var previewAngle: Double = 22
    @State private var previewFacing: Int = 1
    @State private var previewTab: Int = 0 // 0=Ngoại hình, 1=Súng, 2=Chỉ số

    private var liveFighter: Fighter {
        let lo = engine.loadout
        return Fighter(
            isPlayer: true,
            name: lo.callsign,
            x: 0,
            y: 0,
            facing: previewFacing,
            aimAngleDeg: previewAngle,
            grounded: true,
            hp: 1000 + lo.preset.bonusHP,
            maxHP: 1000 + lo.preset.bonusHP,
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

            VStack(spacing: 10) {
                // Header
                HStack {
                    Button {
                        engine.saveLoadout()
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

                    Text("NHÂN VẬT & SÚNG")
                        .font(.system(size: 16, weight: .black, design: .monospaced))
                        .foregroundColor(ArmyTheme.textPrimary)

                    Spacer()

                    Button {
                        engine.saveLoadout()
                        engine.openBattle(mode: .training)
                    } label: {
                        Text("TEST SÂN TẬP")
                            .font(.system(size: 12, weight: .bold, design: .monospaced))
                            .foregroundColor(ArmyTheme.bg)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(RoundedRectangle(cornerRadius: 6).fill(ArmyTheme.green))
                    }
                    .buttonStyle(.plain)
                }

                // Main split layout
                HStack(spacing: 14) {
                    // Left live preview + angle/flip test
                    VStack(spacing: 8) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 10, style: .continuous)
                                .fill(ArmyTheme.card)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                                        .stroke(ArmyTheme.border, lineWidth: 1)
                                )
                            CharacterPreviewView(fighter: liveFighter, loader: engine.loader, scaleFactor: 3.4)

                            VStack {
                                HStack {
                                    Text(engine.loadout.weapon.displayName.uppercased())
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundColor(Color(hex: engine.loadout.weapon.accentHex))
                                    Spacer()
                                    Button {
                                        previewFacing *= -1
                                    } label: {
                                        Text(previewFacing > 0 ? "HƯỚNG PHẢI" : "HƯỚNG TRÁI")
                                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                                            .foregroundColor(ArmyTheme.cyan)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 3)
                                            .armyCard(border: ArmyTheme.cyan.opacity(0.4))
                                    }
                                    .buttonStyle(.plain)
                                }
                                Spacer()
                                HStack(spacing: 8) {
                                    Text("GÓC: \(Int(previewAngle))°")
                                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                                        .foregroundColor(ArmyTheme.amber)
                                        .frame(width: 68, alignment: .leading)
                                    Slider(value: $previewAngle, in: -30...85, step: 1)
                                        .tint(ArmyTheme.cyan)
                                }
                            }
                            .padding(10)
                        }
                        .frame(maxHeight: .infinity)

                        HStack(spacing: 8) {
                            statBadge(label: "HP", value: "\(1000 + engine.loadout.preset.bonusHP)", bonus: "+\(engine.loadout.preset.bonusHP)", color: ArmyTheme.amber)
                            statBadge(label: "ATK", value: "+\(engine.loadout.preset.bonusATK)", bonus: "SÁT THƯƠNG", color: ArmyTheme.green)
                            statBadge(label: "DEF", value: "\(engine.loadout.preset.defense)", bonus: "GIÁP", color: ArmyTheme.cyan)
                        }
                    }
                    .frame(width: 270)

                    // Right tabbed customization panel
                    VStack(spacing: 8) {
                        HStack(spacing: 6) {
                            tabButton(title: "NGOẠI HÌNH", idx: 0)
                            tabButton(title: "5 SÚNG", idx: 1)
                            tabButton(title: "CHỈ SỐ", idx: 2)
                        }

                        ScrollView(.vertical, showsIndicators: false) {
                            VStack(alignment: .leading, spacing: 10) {
                                if previewTab == 0 {
                                    appearancePanel
                                } else if previewTab == 1 {
                                    weaponPanel
                                } else {
                                    presetPanel
                                }
                            }
                            .padding(10)
                        }
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .armyCard()
                    }
                    .frame(maxWidth: .infinity)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    private var appearancePanel: some View {
        VStack(alignment: .leading, spacing: 10) {
            if engine.loader.isOriginalPacked {
                HStack {
                    Text("Dùng sprite gốc (dataPart)")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(ArmyTheme.green)
                    Spacer()
                    Toggle("", isOn: $engine.loadout.useOriginalParts)
                        .labelsHidden()
                        .tint(ArmyTheme.green)
                        .onChange(of: engine.loadout.useOriginalParts) { _ in
                            engine.saveLoadout()
                        }
                }
                .padding(8)
                .armyCard(border: ArmyTheme.green.opacity(0.4), fill: ArmyTheme.cardElevated)
            }

            if engine.loadout.useOriginalParts && engine.loader.isOriginalPacked {
                partStepper(title: "Đầu / Tóc", indices: engine.loader.headPartIndices, selected: $engine.loadout.realHeadPartIdx)
                partStepper(title: "Áo / Thân", indices: engine.loader.bodyPartIndices, selected: $engine.loadout.realBodyPartIdx)
                partStepper(title: "Chân", indices: engine.loader.legPartIndices, selected: $engine.loadout.realLegPartIdx)
                partStepper(title: "Súng gốc", indices: engine.loader.gunPartIndices, selected: $engine.loadout.realGunPartIdx, allowNone: true)
            } else {
                // 5 solid hair colors
                Text("MÀU TÓC (5 MẪU)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(ArmyTheme.textMuted)
                HStack(spacing: 8) {
                    ForEach(HairOption.all) { opt in
                        swatchButton(color: Color(hex: opt.hex), label: opt.name, selected: engine.loadout.hairId == opt.id) {
                            engine.loadout.hairId = opt.id
                            engine.saveLoadout()
                        }
                    }
                }

                // 8 headband colors
                Text("BĂNG ĐÔ (8 MÀU)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(ArmyTheme.textMuted)
                LazyVGrid(columns: [GridItem(.adaptive(minimum: 74), spacing: 6)], spacing: 6) {
                    ForEach(HeadbandOption.all) { opt in
                        swatchButton(color: Color(hex: opt.hex), label: opt.name, selected: engine.loadout.headbandId == opt.id) {
                            engine.loadout.headbandId = opt.id
                            engine.saveLoadout()
                        }
                    }
                }

                // 5 outfit options
                Text("TRANG PHỤC (5 BỘ)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(ArmyTheme.textMuted)
                HStack(spacing: 8) {
                    ForEach(OutfitOption.all) { opt in
                        swatchButton(color: Color(hex: opt.bodyHex), label: opt.name, selected: engine.loadout.outfitId == opt.id) {
                            engine.loadout.outfitId = opt.id
                            engine.saveLoadout()
                        }
                    }
                }
            }
        }
    }

    private func partStepper(title: String, indices: [Int], selected: Binding<Int>, allowNone: Bool = false) -> some View {
        let countText: String
        if selected.wrappedValue < 0 {
            countText = "Mặc định súng"
        } else {
            countText = "Part #\(selected.wrappedValue)"
        }
        return HStack {
            Text(title)
                .font(.system(size: 12, weight: .semibold, design: .monospaced))
                .foregroundColor(ArmyTheme.textPrimary)
            Spacer()
            Button {
                guard !indices.isEmpty else { return }
                if let pos = indices.firstIndex(of: selected.wrappedValue) {
                    let prev = (pos - 1 + indices.count) % indices.count
                    selected.wrappedValue = indices[prev]
                } else {
                    selected.wrappedValue = indices[0]
                }
                engine.saveLoadout()
            } label: {
                Image(systemName: "chevron.left")
                    .foregroundColor(ArmyTheme.cyan)
                    .padding(6)
                    .armyCard(border: ArmyTheme.cyan.opacity(0.4))
            }
            .buttonStyle(.plain)

            Text(countText)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(ArmyTheme.amber)
                .frame(width: 96)

            Button {
                guard !indices.isEmpty else { return }
                if let pos = indices.firstIndex(of: selected.wrappedValue) {
                    let next = (pos + 1) % indices.count
                    selected.wrappedValue = indices[next]
                } else {
                    selected.wrappedValue = indices[0]
                }
                engine.saveLoadout()
            } label: {
                Image(systemName: "chevron.right")
                    .foregroundColor(ArmyTheme.cyan)
                    .padding(6)
                    .armyCard(border: ArmyTheme.cyan.opacity(0.4))
            }
            .buttonStyle(.plain)

            if allowNone {
                Button {
                    selected.wrappedValue = -1
                    engine.saveLoadout()
                } label: {
                    Text("TẮT")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(ArmyTheme.textMuted)
                        .padding(6)
                        .armyCard()
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var weaponPanel: some View {
        VStack(spacing: 8) {
            ForEach(WeaponKind.allCases) { w in
                let active = engine.loadout.weapon == w
                Button {
                    engine.selectWeapon(w)
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 2) {
                            Text("\(w.displayName.uppercased()) [\(w.shortCode)]")
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(active ? Color(hex: w.accentHex) : ArmyTheme.textPrimary)
                            Text("DMG \(w.baseDamage) · NỔ \(w.craterRadius)px · GIÓ x\(String(format: "%.2f", w.windFactor)) · \(w == .chicky ? "3 trứng" : "\(w.projectileCount) đạn")")
                                .font(.system(size: 10, weight: .medium, design: .monospaced))
                                .foregroundColor(ArmyTheme.textMuted)
                        }
                        Spacer()
                        if active {
                            Text("ĐANG DÙNG")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(ArmyTheme.bg)
                                .padding(.horizontal, 6)
                                .padding(.vertical, 3)
                                .background(RoundedRectangle(cornerRadius: 4).fill(Color(hex: w.accentHex)))
                        }
                    }
                    .padding(10)
                    .armyCard(border: active ? Color(hex: w.accentHex) : ArmyTheme.border, fill: active ? ArmyTheme.cardElevated : ArmyTheme.card)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private var presetPanel: some View {
        VStack(spacing: 8) {
            ForEach(StatPreset.all) { p in
                let active = engine.loadout.presetId == p.id
                Button {
                    engine.loadout.presetId = p.id
                    engine.saveLoadout()
                } label: {
                    HStack {
                        VStack(alignment: .leading, spacing: 3) {
                            Text(p.name.uppercased())
                                .font(.system(size: 13, weight: .bold, design: .monospaced))
                                .foregroundColor(active ? ArmyTheme.cyan : ArmyTheme.textPrimary)
                            HStack(spacing: 10) {
                                Text("HP +\(p.bonusHP)")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(ArmyTheme.amber)
                                Text("ATK +\(p.bonusATK)")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(ArmyTheme.green)
                                Text("DEF \(p.defense)")
                                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                                    .foregroundColor(ArmyTheme.cyan)
                            }
                        }
                        Spacer()
                        if active {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(ArmyTheme.cyan)
                        }
                    }
                    .padding(10)
                    .armyCard(border: active ? ArmyTheme.cyan : ArmyTheme.border, fill: active ? ArmyTheme.cardElevated : ArmyTheme.card)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func swatchButton(color: Color, label: String, selected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                RoundedRectangle(cornerRadius: 5, style: .continuous)
                    .fill(color)
                    .frame(height: 22)
                    .overlay(
                        RoundedRectangle(cornerRadius: 5, style: .continuous)
                            .stroke(selected ? ArmyTheme.cyan : ArmyTheme.border, lineWidth: selected ? 2 : 1)
                    )
                Text(label)
                    .font(.system(size: 9, weight: .semibold, design: .monospaced))
                    .foregroundColor(selected ? ArmyTheme.cyan : ArmyTheme.textMuted)
                    .lineLimit(1)
            }
            .padding(4)
            .frame(maxWidth: .infinity)
            .armyCard(border: selected ? ArmyTheme.cyan.opacity(0.8) : ArmyTheme.border, fill: ArmyTheme.cardElevated)
        }
        .buttonStyle(.plain)
    }

    private func tabButton(title: String, idx: Int) -> some View {
        let active = previewTab == idx
        return Button {
            previewTab = idx
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(active ? ArmyTheme.bg : ArmyTheme.textMuted)
                .padding(.vertical, 7)
                .frame(maxWidth: .infinity)
                .background(RoundedRectangle(cornerRadius: 6).fill(active ? ArmyTheme.cyan : ArmyTheme.card))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(active ? ArmyTheme.cyan : ArmyTheme.border, lineWidth: 1))
        }
        .buttonStyle(.plain)
    }

    private func statBadge(label: String, value: String, bonus: String, color: Color) -> some View {
        VStack(spacing: 1) {
            Text(label)
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(ArmyTheme.textMuted)
            Text(value)
                .font(.system(size: 12, weight: .black, design: .monospaced))
                .foregroundColor(color)
            Text(bonus)
                .font(.system(size: 8, weight: .semibold, design: .monospaced))
                .foregroundColor(color.opacity(0.8))
        }
        .padding(.vertical, 5)
        .frame(maxWidth: .infinity)
        .armyCard(border: color.opacity(0.4))
    }
}
