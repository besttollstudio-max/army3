import SwiftUI

struct InspectorPanelView: View {
    @ObservedObject var controller: StudioController

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text("THUỘC TÍNH")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.cyan)
                Spacer()
                if controller.selectedNode != nil {
                    Button {
                        controller.duplicateSelected()
                    } label: {
                        Image(systemName: "plus.square.on.square")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(StudioTheme.amber)
                    }
                    .buttonStyle(.plain)
                    .padding(.trailing, 4)

                    Button {
                        controller.deleteSelected()
                    } label: {
                        Image(systemName: "trash")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(StudioTheme.red)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 6)
            .background(StudioTheme.cardElevated)

            Rectangle().fill(StudioTheme.border).frame(height: 1)

            if let idx = controller.selectedNodeIndex {
                ScrollView(.vertical, showsIndicators: false) {
                    inspectorContent(nodeIndex: idx)
                        .padding(8)
                }
            } else {
                sceneSettingsPanel
                    .padding(8)
            }
        }
        .frame(width: 204)
        .background(StudioTheme.card)
        .overlay(
            Rectangle()
                .fill(StudioTheme.border)
                .frame(width: 1),
            alignment: .leading
        )
    }

    private var sceneSettingsPanel: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("CẤU HÌNH CẢNH")
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.amber)

            VStack(alignment: .leading, spacing: 3) {
                Text("Tên Scene")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                TextField("Scene_01", text: $controller.scene.name)
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.textPrimary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .studioCard(border: StudioTheme.border, fill: StudioTheme.bg, radius: 4)
            }

            HStack(spacing: 6) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Rộng (px)")
                        .font(.system(size: 8.5, design: .monospaced))
                        .foregroundColor(StudioTheme.textMuted)
                    Stepper("\(controller.scene.worldWidth)", value: $controller.scene.worldWidth, in: 400...2400, step: 50)
                        .labelsHidden()
                    Text("\(controller.scene.worldWidth)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.cyan)
                }
                Spacer()
                VStack(alignment: .leading, spacing: 2) {
                    Text("Cao (px)")
                        .font(.system(size: 8.5, design: .monospaced))
                        .foregroundColor(StudioTheme.textMuted)
                    Stepper("\(controller.scene.worldHeight)", value: $controller.scene.worldHeight, in: 320...1400, step: 40)
                        .labelsHidden()
                    Text("\(controller.scene.worldHeight)")
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.cyan)
                }
            }

            Text("Chạm vào đối tượng bất kỳ trên khung 2D để chỉnh tọa độ, tỷ lệ, hành vi hoặc đổi đồ nhân vật.")
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(StudioTheme.textMuted)
                .padding(.top, 4)

            Spacer()
        }
    }

    @ViewBuilder
    private func inspectorContent(nodeIndex idx: Int) -> some View {
        let node = controller.scene.nodes[idx]

        VStack(alignment: .leading, spacing: 8) {
            // Name
            TextField("Tên", text: $controller.scene.nodes[idx].name)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.textPrimary)
                .padding(.horizontal, 6)
                .padding(.vertical, 4)
                .studioCard(border: StudioTheme.border, fill: StudioTheme.bg, radius: 4)

            // Behavior selector
            VStack(alignment: .leading, spacing: 3) {
                Text("HÀNH VI")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                Menu {
                    ForEach(NodeBehavior.allCases) { bh in
                        Button(bh.label) {
                            controller.scene.nodes[idx].behavior = bh
                            if bh == .parallaxScroll {
                                controller.scene.nodes[idx].tileRepeatX = true
                                if controller.scene.nodes[idx].scrollSpeedX == 0 {
                                    controller.scene.nodes[idx].scrollSpeedX = -10
                                }
                            }
                        }
                    }
                } label: {
                    HStack {
                        Text(node.behavior.label)
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(StudioTheme.green)
                        Spacer()
                        Image(systemName: "chevron.up.chevron.down")
                            .font(.system(size: 9))
                            .foregroundColor(StudioTheme.textMuted)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 5)
                    .studioCard(border: StudioTheme.green.opacity(0.45), fill: StudioTheme.bg, radius: 4)
                }
            }

            // Transform X / Y precision nudge
            VStack(alignment: .leading, spacing: 4) {
                Text("TỌA ĐỘ & LỚP")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)

                coordRow(label: "X", value: Int(node.x)) { delta in
                    controller.scene.nodes[idx].x += Double(delta)
                }
                coordRow(label: "Y", value: Int(node.y)) { delta in
                    controller.scene.nodes[idx].y += Double(delta)
                }
                coordRow(label: "Z", value: node.zIndex, bigStep: 10) { delta in
                    controller.scene.nodes[idx].zIndex += delta
                }
            }

            // Scale, Rotation, Opacity, Flip
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("TỶ LỆ: \(String(format: "%.2fx", node.scale))")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.cyan)
                    Spacer()
                    Button("1x") { controller.scene.nodes[idx].scale = 1.0 }
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.amber)
                        .buttonStyle(.plain)
                }
                Slider(value: $controller.scene.nodes[idx].scale, in: 0.25...3.5, step: 0.05)
                    .tint(StudioTheme.cyan)

                if node.kind != .character {
                    HStack {
                        Text("XOAY: \(Int(node.rotationDeg))°")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(StudioTheme.textMuted)
                        Spacer()
                        Button("0°") { controller.scene.nodes[idx].rotationDeg = 0 }
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .foregroundColor(StudioTheme.amber)
                            .buttonStyle(.plain)
                    }
                    Slider(value: $controller.scene.nodes[idx].rotationDeg, in: -180...180, step: 5)
                        .tint(StudioTheme.amber)
                }

                HStack {
                    Text("ĐỘ MỜ: \(Int(node.opacity * 100))%")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.textMuted)
                    Spacer()
                    Button {
                        controller.scene.nodes[idx].flipX.toggle()
                    } label: {
                        Text(node.flipX ? "LẬT: TRÁI" : "LẬT: PHẢI")
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .foregroundColor(node.flipX ? StudioTheme.amber : StudioTheme.cyan)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .studioCard(border: StudioTheme.border, fill: StudioTheme.bg, radius: 3)
                    }
                    .buttonStyle(.plain)
                }
                Slider(value: $controller.scene.nodes[idx].opacity, in: 0.1...1.0, step: 0.05)
                    .tint(StudioTheme.cyan)
            }

            // Parallax Scroll controls
            if node.behavior == .parallaxScroll {
                VStack(alignment: .leading, spacing: 4) {
                    Text("NỀN TRÔI (PLAY)")
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.amber)
                    HStack {
                        Text("Tốc độ: \(Int(node.scrollSpeedX))")
                            .font(.system(size: 9, design: .monospaced))
                            .foregroundColor(StudioTheme.textPrimary)
                        Spacer()
                        Toggle("Lặp X", isOn: $controller.scene.nodes[idx].tileRepeatX)
                            .font(.system(size: 9, design: .monospaced))
                            .tint(StudioTheme.cyan)
                    }
                    Slider(value: $controller.scene.nodes[idx].scrollSpeedX, in: -80...80, step: 2)
                        .tint(StudioTheme.amber)
                }
                .padding(6)
                .studioCard(border: StudioTheme.amber.opacity(0.4), fill: StudioTheme.bg, radius: 5)
            }

            // Character Rig Controls (5 Hairs + 5 Outfits + 3 Guns + Raw Part IDs 0..562!)
            if node.kind == .character {
                characterRigSection(nodeIndex: idx)
            }
        }
    }

    @ViewBuilder
    private func characterRigSection(nodeIndex idx: Int) -> some View {
        let rig = controller.scene.nodes[idx].characterRig ?? CharacterRigConfig()

        VStack(alignment: .leading, spacing: 6) {
            Text("GHÉP NHÂN VẬT (dataPart)")
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.green)

            // Quick Hair Preset
            HStack(spacing: 4) {
                Text("Tóc:")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                Menu {
                    ForEach(StarterHairPreset.all) { h in
                        Button(h.name) {
                            var r = rig
                            r.headPartId = h.headPartId
                            controller.scene.nodes[idx].characterRig = r
                        }
                    }
                } label: {
                    let curName = StarterHairPreset.all.first(where: { $0.headPartId == rig.headPartId })?.name ?? "Part #\(rig.headPartId)"
                    Text(curName)
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.amber)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .studioCard(border: StudioTheme.amber.opacity(0.5), fill: StudioTheme.card, radius: 3)
                }
            }

            // Quick Outfit Preset
            HStack(spacing: 4) {
                Text("Bộ:")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                Menu {
                    ForEach(StarterOutfitPreset.all) { o in
                        Button(o.name) {
                            var r = rig
                            r.bodyPartId = o.bodyPartId
                            r.legPartId = o.legPartId
                            r.backPartId = o.backPartId
                            controller.scene.nodes[idx].characterRig = r
                        }
                    }
                } label: {
                    let curName = StarterOutfitPreset.all.first(where: { $0.bodyPartId == rig.bodyPartId })?.name ?? "Tùy chỉnh"
                    Text(curName)
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.cyan)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .studioCard(border: StudioTheme.cyan.opacity(0.5), fill: StudioTheme.card, radius: 3)
                }
            }

            // Quick Gun Preset
            HStack(spacing: 4) {
                Text("Súng:")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                Menu {
                    ForEach(StarterGunPreset.all) { g in
                        Button(g.name) {
                            var r = rig
                            r.gunPartId = g.gunPartId
                            controller.scene.nodes[idx].characterRig = r
                        }
                    }
                } label: {
                    let curName = StarterGunPreset.all.first(where: { $0.gunPartId == rig.gunPartId })?.name ?? "Part #\(rig.gunPartId)"
                    Text(curName)
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.green)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .studioCard(border: StudioTheme.green.opacity(0.5), fill: StudioTheme.card, radius: 3)
                }
            }

            // Raw part steppers across all 563 parts
            rawPartStepper(label: "Đầu", currentId: rig.headPartId, partType: 0) { newId in
                var r = rig; r.headPartId = newId; controller.scene.nodes[idx].characterRig = r
            }
            rawPartStepper(label: "Áo", currentId: rig.bodyPartId, partType: 1) { newId in
                var r = rig; r.bodyPartId = newId; controller.scene.nodes[idx].characterRig = r
            }
            rawPartStepper(label: "Chân", currentId: rig.legPartId, partType: 2) { newId in
                var r = rig; r.legPartId = newId; controller.scene.nodes[idx].characterRig = r
            }
            rawPartStepper(label: "Súng", currentId: rig.gunPartId, partType: 3) { newId in
                var r = rig; r.gunPartId = newId; controller.scene.nodes[idx].characterRig = r
            }
            rawPartStepper(label: "Balo", currentId: rig.backPartId, partType: 5) { newId in
                var r = rig; r.backPartId = newId; controller.scene.nodes[idx].characterRig = r
            }

            // Frame preview (0..29 in CharInfo)
            HStack {
                Text("DÁNG: #\(rig.previewFrame)")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                Spacer()
                Button("Thở") {
                    var r = rig; r.previewFrame = 0; r.autoAnimateInEditor = true
                    controller.scene.nodes[idx].characterRig = r
                }
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.green)
                .buttonStyle(.plain)
            }
            Slider(
                value: Binding(
                    get: { Double(rig.previewFrame) },
                    set: { val in
                        var r = rig
                        r.previewFrame = Int(val)
                        r.autoAnimateInEditor = (r.previewFrame == 0)
                        controller.scene.nodes[idx].characterRig = r
                    }
                ),
                in: 0...29,
                step: 1
            )
            .tint(StudioTheme.green)
        }
        .padding(6)
        .studioCard(border: StudioTheme.green.opacity(0.45), fill: StudioTheme.bg, radius: 5)
    }

    private func rawPartStepper(label: String, currentId: Int, partType: Int, onChangeId: @escaping (Int) -> Void) -> some View {
        let validIds = controller.assets.partIndices(forType: partType)
        return HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 8.5, design: .monospaced))
                .foregroundColor(StudioTheme.textMuted)
                .frame(width: 28, alignment: .leading)
            Button {
                guard !validIds.isEmpty else { return }
                if let pos = validIds.firstIndex(of: currentId) {
                    onChangeId(validIds[(pos - 1 + validIds.count) % validIds.count])
                } else {
                    onChangeId(validIds[0])
                }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(StudioTheme.cyan)
                    .frame(width: 20, height: 18)
                    .studioCard(border: StudioTheme.border, fill: StudioTheme.card, radius: 3)
            }
            .buttonStyle(.plain)

            Text("#\(currentId)")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.textPrimary)
                .frame(maxWidth: .infinity)

            Button {
                guard !validIds.isEmpty else { return }
                if let pos = validIds.firstIndex(of: currentId) {
                    onChangeId(validIds[(pos + 1) % validIds.count])
                } else {
                    onChangeId(validIds[0])
                }
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundColor(StudioTheme.cyan)
                    .frame(width: 20, height: 18)
                    .studioCard(border: StudioTheme.border, fill: StudioTheme.card, radius: 3)
            }
            .buttonStyle(.plain)
        }
    }

    private func coordRow(label: String, value: Int, bigStep: Int = 8, onDelta: @escaping (Int) -> Void) -> some View {
        HStack(spacing: 3) {
            Text(label)
                .font(.system(size: 9.5, weight: .black, design: .monospaced))
                .foregroundColor(StudioTheme.cyan)
                .frame(width: 14, alignment: .leading)
            nudgeBtn("-\(bigStep)") { onDelta(-bigStep) }
            nudgeBtn("-1") { onDelta(-1) }
            Text("\(value)")
                .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.textPrimary)
                .frame(maxWidth: .infinity)
            nudgeBtn("+1") { onDelta(1) }
            nudgeBtn("+\(bigStep)") { onDelta(bigStep) }
        }
    }

    private func nudgeBtn(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.textPrimary)
                .frame(width: 24, height: 20)
                .studioCard(border: StudioTheme.border, fill: StudioTheme.bg, radius: 3)
        }
        .buttonStyle(.plain)
    }
}
