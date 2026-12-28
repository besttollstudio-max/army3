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

            if let node = controller.selectedNode {
                ScrollView(.vertical, showsIndicators: false) {
                    inspectorContent(node: node)
                        .padding(8)
                }
            } else {
                sceneSettingsPanel
                    .padding(8)
            }
        }
        .frame(width: 214)
        .background(StudioTheme.card)
        .overlay(
            Rectangle()
                .fill(StudioTheme.border)
                .frame(width: 1),
            alignment: .leading
        )
    }

    // Safe ID-based Binding helper to avoid index-out-of-range crashes during SwiftUI updates
    private func nodeBinding<T>(id: UUID, _ get: @escaping (SceneNode) -> T, _ set: @escaping (inout SceneNode, T) -> Void) -> Binding<T> {
        Binding(
            get: {
                if let n = controller.scene.nodes.first(where: { $0.id == id }) {
                    return get(n)
                }
                return get(SceneNode(name: "", kind: .sprite, behavior: .prop, x: 0, y: 0, width: 16, height: 16))
            },
            set: { newVal in
                controller.updateNode(id: id) { n in
                    set(&n, newVal)
                }
            }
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

            Text("Chạm bất kỳ đối tượng nào để cắt Sprite Sheet, gom chuỗi ảnh cùng tên theo FPS hoặc gán chuyển động mượt 60 FPS.")
                .font(.system(size: 9, design: .monospaced))
                .foregroundColor(StudioTheme.textMuted)
                .padding(.top, 4)

            Spacer()
        }
    }

    @ViewBuilder
    private func inspectorContent(node: SceneNode) -> some View {
        let nid = node.id

        VStack(alignment: .leading, spacing: 8) {
            // Name
            TextField("Tên", text: nodeBinding(id: nid, { $0.name }, { $0.name = $1 }))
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
                            controller.updateNode(id: nid) { n in
                                n.behavior = bh
                                if bh == .parallaxScroll {
                                    n.tileRepeatX = true
                                    if n.scrollSpeedX == 0 { n.scrollSpeedX = -10 }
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

            // Transform X / Y / Z
            VStack(alignment: .leading, spacing: 4) {
                Text("TỌA ĐỘ & LỚP")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)

                coordRow(label: "X", value: Int(node.x)) { delta in
                    controller.updateNode(id: nid) { $0.x += Double(delta) }
                }
                coordRow(label: "Y", value: Int(node.y)) { delta in
                    controller.updateNode(id: nid) { $0.y += Double(delta) }
                }
                coordRow(label: "Z", value: node.zIndex, bigStep: 10) { delta in
                    controller.updateNode(id: nid) { $0.zIndex += delta }
                }
            }

            // Scale, Rotation, Opacity, Flip
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Text("TỶ LỆ: \(String(format: "%.2fx", node.scale))")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.cyan)
                    Spacer()
                    Button("1x") { controller.updateNode(id: nid) { $0.scale = 1.0 } }
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.amber)
                        .buttonStyle(.plain)
                }
                Slider(value: nodeBinding(id: nid, { $0.scale }, { $0.scale = $1 }), in: 0.25...3.5, step: 0.05)
                    .tint(StudioTheme.cyan)

                if node.kind != .character {
                    HStack {
                        Text("XOAY: \(Int(node.rotationDeg))°")
                            .font(.system(size: 9, weight: .bold, design: .monospaced))
                            .foregroundColor(StudioTheme.textMuted)
                        Spacer()
                        Button("0°") { controller.updateNode(id: nid) { $0.rotationDeg = 0 } }
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            .foregroundColor(StudioTheme.amber)
                            .buttonStyle(.plain)
                    }
                    Slider(value: nodeBinding(id: nid, { $0.rotationDeg }, { $0.rotationDeg = $1 }), in: -180...180, step: 5)
                        .tint(StudioTheme.amber)
                }

                HStack {
                    Text("ĐỘ MỜ: \(Int(node.opacity * 100))%")
                        .font(.system(size: 9, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.textMuted)
                    Spacer()
                    Button {
                        controller.updateNode(id: nid) { $0.flipX.toggle() }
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
                Slider(value: nodeBinding(id: nid, { $0.opacity }, { $0.opacity = $1 }), in: 0.1...1.0, step: 0.05)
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
                        Toggle("Lặp X", isOn: nodeBinding(id: nid, { $0.tileRepeatX }, { $0.tileRepeatX = $1 }))
                            .font(.system(size: 9, design: .monospaced))
                            .tint(StudioTheme.cyan)
                    }
                    Slider(value: nodeBinding(id: nid, { $0.scrollSpeedX }, { $0.scrollSpeedX = $1 }), in: -80...80, step: 2)
                        .tint(StudioTheme.amber)
                }
                .padding(6)
                .studioCard(border: StudioTheme.amber.opacity(0.4), fill: StudioTheme.bg, radius: 5)
            }

            // v1.1: Sprite Sheet Auto-Slicer (for .sprite & .brick)
            if node.kind != .character {
                spriteSheetSection(node: node)
            }

            // v1.1: Same-Name Frame Sequence Animator (for .sprite)
            if node.kind == .sprite {
                frameSequenceSection(node: node)
            }

            // v1.1: Smooth 60 FPS Motion / Tween Engine (for ALL nodes!)
            tweenSection(node: node)

            // Character Rig Controls (5 Hairs + 5 Outfits + 3 Guns + Raw Part IDs)
            if node.kind == .character {
                characterRigSection(node: node)
            }
        }
    }

    // MARK: - Section 1: Sprite Sheet Auto-Slicer
    @ViewBuilder
    private func spriteSheetSection(node: SceneNode) -> some View {
        let nid = node.id
        let sheet = node.spriteSheet ?? SpriteSheetConfig()

        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("CẮT SPRITE SHEET")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.cyan)
                Spacer()
                Toggle("", isOn: nodeBinding(
                    id: nid,
                    { $0.spriteSheet?.enabled ?? false },
                    { n, val in
                        var s = n.spriteSheet ?? SpriteSheetConfig()
                        s.enabled = val
                        if val && s.columns == 1 && s.rows == 1 {
                            s.rows = 2
                            s.frameCount = 2
                        }
                        n.spriteSheet = s
                        if val, var seq = n.frameSequence {
                            seq.enabled = false
                            n.frameSequence = seq
                        }
                    }
                ))
                .labelsHidden()
                .scaleEffect(0.75)
                .tint(StudioTheme.cyan)
            }

            // One-tap Auto-Detect button!
            Button {
                controller.autoDetectSpriteSheetForSelected()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: "viewfinder")
                    Text("TỰ DÒ KHUNG (AUTO)")
                }
                .font(.system(size: 9, weight: .black, design: .monospaced))
                .foregroundColor(StudioTheme.bg)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 5)
                .background(RoundedRectangle(cornerRadius: 4).fill(StudioTheme.cyan))
            }
            .buttonStyle(.plain)

            // Quick strip/grid presets
            HStack(spacing: 3) {
                sheetPresetBtn("1×2", cols: 1, rows: 2)
                sheetPresetBtn("1×3", cols: 1, rows: 3)
                sheetPresetBtn("1×4", cols: 1, rows: 4)
                sheetPresetBtn("1×8", cols: 1, rows: 8)
                sheetPresetBtn("2×2", cols: 2, rows: 2)
                sheetPresetBtn("4×1", cols: 4, rows: 1)
            }

            if sheet.enabled {
                compactIntStepper(label: "Cột", value: sheet.columns, minVal: 1, maxVal: 16) { newVal in
                    controller.updateNode(id: nid) { n in
                        var s = n.spriteSheet ?? SpriteSheetConfig()
                        s.columns = newVal
                        s.frameCount = s.maxGridCells
                        s.previewFrame = min(s.previewFrame, s.activeFrameCount - 1)
                        n.spriteSheet = s
                    }
                }
                compactIntStepper(label: "Hàng", value: sheet.rows, minVal: 1, maxVal: 16) { newVal in
                    controller.updateNode(id: nid) { n in
                        var s = n.spriteSheet ?? SpriteSheetConfig()
                        s.rows = newVal
                        s.frameCount = s.maxGridCells
                        s.previewFrame = min(s.previewFrame, s.activeFrameCount - 1)
                        n.spriteSheet = s
                    }
                }
                compactIntStepper(label: "Số ô", value: sheet.activeFrameCount, minVal: 1, maxVal: sheet.maxGridCells) { newVal in
                    controller.updateNode(id: nid) { n in
                        var s = n.spriteSheet ?? SpriteSheetConfig()
                        s.frameCount = newVal
                        s.previewFrame = min(s.previewFrame, newVal - 1)
                        n.spriteSheet = s
                    }
                }

                HStack {
                    Text("FPS: \(Int(sheet.fps))")
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.amber)
                    Spacer()
                    Toggle("Lặp", isOn: nodeBinding(
                        id: nid,
                        { $0.spriteSheet?.loop ?? true },
                        { n, val in var s = n.spriteSheet ?? SpriteSheetConfig(); s.loop = val; n.spriteSheet = s }
                    ))
                    .font(.system(size: 8, design: .monospaced))
                    .tint(StudioTheme.cyan)
                }
                Slider(
                    value: nodeBinding(
                        id: nid,
                        { $0.spriteSheet?.fps ?? 8.0 },
                        { n, val in var s = n.spriteSheet ?? SpriteSheetConfig(); s.fps = val; n.spriteSheet = s }
                    ),
                    in: 1...30,
                    step: 1
                )
                .tint(StudioTheme.cyan)

                HStack(spacing: 6) {
                    Toggle("Qua lại", isOn: nodeBinding(
                        id: nid,
                        { $0.spriteSheet?.pingPong ?? false },
                        { n, val in var s = n.spriteSheet ?? SpriteSheetConfig(); s.pingPong = val; n.spriteSheet = s }
                    ))
                    .font(.system(size: 8, design: .monospaced))
                    .tint(StudioTheme.amber)
                    Toggle("Chạy", isOn: nodeBinding(
                        id: nid,
                        { $0.spriteSheet?.animateInEditor ?? true },
                        { n, val in var s = n.spriteSheet ?? SpriteSheetConfig(); s.animateInEditor = val; n.spriteSheet = s }
                    ))
                    .font(.system(size: 8, design: .monospaced))
                    .tint(StudioTheme.green)
                }

                if !sheet.animateInEditor {
                    compactIntStepper(label: "Khung", value: sheet.previewFrame + 1, minVal: 1, maxVal: sheet.activeFrameCount) { newVal in
                        controller.updateNode(id: nid) { n in
                            var s = n.spriteSheet ?? SpriteSheetConfig()
                            s.previewFrame = newVal - 1
                            n.spriteSheet = s
                        }
                    }
                }
            }
        }
        .padding(6)
        .studioCard(border: StudioTheme.cyan.opacity(0.45), fill: StudioTheme.bg, radius: 5)
    }

    private func sheetPresetBtn(_ title: String, cols: Int, rows: Int) -> some View {
        Button {
            controller.applySpriteSheetPreset(cols: cols, rows: rows)
        } label: {
            Text(title)
                .font(.system(size: 7.5, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.cyan)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 3)
                .studioCard(border: StudioTheme.border, fill: StudioTheme.card, radius: 3)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Section 2: Same-Name Frame Sequence Animator
    @ViewBuilder
    private func frameSequenceSection(node: SceneNode) -> some View {
        let nid = node.id
        let seq = node.frameSequence ?? FrameSequenceConfig()
        let addCandidates = controller.assets.assetsInSameCategory(as: node.assetKey, limit: 40)

        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("CHUỖI ẢNH (\(seq.frameKeys.count))")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.green)
                Spacer()
                if seq.frameKeys.count >= 2 {
                    Toggle("", isOn: nodeBinding(
                        id: nid,
                        { $0.frameSequence?.enabled ?? false },
                        { n, val in
                            var q = n.frameSequence ?? FrameSequenceConfig()
                            q.enabled = val
                            n.frameSequence = q
                            if val, var s = n.spriteSheet { s.enabled = false; n.spriteSheet = s }
                        }
                    ))
                    .labelsHidden()
                    .scaleEffect(0.75)
                    .tint(StudioTheme.green)
                }
            }

            HStack(spacing: 4) {
                Button {
                    controller.groupSiblingsForSelected()
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "square.stack.3d.up")
                        Text("GOM CÙNG TÊN")
                    }
                    .font(.system(size: 8.2, weight: .black, design: .monospaced))
                    .foregroundColor(StudioTheme.bg)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 5)
                    .background(RoundedRectangle(cornerRadius: 4).fill(StudioTheme.green))
                }
                .buttonStyle(.plain)

                Menu {
                    ForEach(addCandidates) { entry in
                        Button(entry.name) {
                            controller.appendFrameToSelected(assetKey: entry.id)
                        }
                    }
                } label: {
                    Text("+")
                        .font(.system(size: 12, weight: .black, design: .monospaced))
                        .foregroundColor(StudioTheme.cyan)
                        .frame(width: 26, height: 22)
                        .studioCard(border: StudioTheme.cyan.opacity(0.6), fill: StudioTheme.card, radius: 4)
                }
            }

            if !seq.frameKeys.isEmpty {
                VStack(spacing: 2) {
                    ForEach(Array(seq.frameKeys.enumerated()), id: \.offset) { fIdx, fKey in
                        let shortName = controller.assets.assetEntry(for: fKey)?.name ?? (fKey as NSString).lastPathComponent
                        HStack(spacing: 3) {
                            Text("\(fIdx + 1).")
                                .font(.system(size: 8, weight: .bold, design: .monospaced))
                                .foregroundColor(StudioTheme.amber)
                                .frame(width: 14, alignment: .leading)
                            Text(shortName)
                                .font(.system(size: 8.2, design: .monospaced))
                                .foregroundColor(StudioTheme.textPrimary)
                                .lineLimit(1)
                            Spacer()
                            Button {
                                controller.moveFrameInSelected(from: fIdx, to: max(0, fIdx - 1))
                            } label: {
                                Image(systemName: "arrow.up").font(.system(size: 7.5)).foregroundColor(StudioTheme.textMuted)
                            }
                            .buttonStyle(.plain)
                            .disabled(fIdx == 0)

                            Button {
                                controller.moveFrameInSelected(from: fIdx, to: min(seq.frameKeys.count - 1, fIdx + 1))
                            } label: {
                                Image(systemName: "arrow.down").font(.system(size: 7.5)).foregroundColor(StudioTheme.textMuted)
                            }
                            .buttonStyle(.plain)
                            .disabled(fIdx >= seq.frameKeys.count - 1)

                            Button {
                                controller.removeFrameFromSelected(at: fIdx)
                            } label: {
                                Image(systemName: "xmark").font(.system(size: 8, weight: .bold)).foregroundColor(StudioTheme.red)
                            }
                            .buttonStyle(.plain)
                        }
                        .padding(.horizontal, 4)
                        .padding(.vertical, 2)
                        .background(RoundedRectangle(cornerRadius: 3).fill(StudioTheme.card))
                    }
                }
            }

            if seq.enabled && seq.frameKeys.count >= 2 {
                HStack {
                    Text("FPS: \(Int(seq.fps))")
                        .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.amber)
                    Spacer()
                    Toggle("Lặp", isOn: nodeBinding(
                        id: nid,
                        { $0.frameSequence?.loop ?? true },
                        { n, val in var q = n.frameSequence ?? FrameSequenceConfig(); q.loop = val; n.frameSequence = q }
                    ))
                    .font(.system(size: 8, design: .monospaced))
                    .tint(StudioTheme.green)
                }
                Slider(
                    value: nodeBinding(
                        id: nid,
                        { $0.frameSequence?.fps ?? 8.0 },
                        { n, val in var q = n.frameSequence ?? FrameSequenceConfig(); q.fps = val; n.frameSequence = q }
                    ),
                    in: 1...30,
                    step: 1
                )
                .tint(StudioTheme.green)

                HStack(spacing: 6) {
                    Toggle("Qua lại", isOn: nodeBinding(
                        id: nid,
                        { $0.frameSequence?.pingPong ?? false },
                        { n, val in var q = n.frameSequence ?? FrameSequenceConfig(); q.pingPong = val; n.frameSequence = q }
                    ))
                    .font(.system(size: 8, design: .monospaced))
                    .tint(StudioTheme.amber)
                    Toggle("Chạy", isOn: nodeBinding(
                        id: nid,
                        { $0.frameSequence?.animateInEditor ?? true },
                        { n, val in var q = n.frameSequence ?? FrameSequenceConfig(); q.animateInEditor = val; n.frameSequence = q }
                    ))
                    .font(.system(size: 8, design: .monospaced))
                    .tint(StudioTheme.green)
                }

                if !seq.animateInEditor {
                    compactIntStepper(label: "Khung", value: seq.previewFrame + 1, minVal: 1, maxVal: seq.frameKeys.count) { newVal in
                        controller.updateNode(id: nid) { n in
                            var q = n.frameSequence ?? FrameSequenceConfig()
                            q.previewFrame = newVal - 1
                            n.frameSequence = q
                        }
                    }
                }
            }
        }
        .padding(6)
        .studioCard(border: StudioTheme.green.opacity(0.42), fill: StudioTheme.bg, radius: 5)
    }

    // MARK: - Section 3: Smooth 60 FPS Motion / Tween Engine
    @ViewBuilder
    private func tweenSection(node: SceneNode) -> some View {
        let nid = node.id
        let tw = node.tween ?? TweenConfig()

        VStack(alignment: .leading, spacing: 5) {
            HStack {
                Text("CHUYỂN ĐỘNG 60 FPS")
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.amber)
                Spacer()
                if tw.hasAnyMotion {
                    Toggle("Xem", isOn: nodeBinding(
                        id: nid,
                        { $0.tween?.previewInEditor ?? true },
                        { n, val in var t = n.tween ?? TweenConfig(); t.previewInEditor = val; n.tween = t }
                    ))
                    .font(.system(size: 8, design: .monospaced))
                    .tint(StudioTheme.amber)
                }
            }

            // One-tap presets
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 54), spacing: 3)], spacing: 3) {
                ForEach(TweenPreset.allCases) { preset in
                    Button {
                        controller.applyTweenPreset(preset)
                    } label: {
                        Text(preset.rawValue)
                            .font(.system(size: 7.8, weight: .bold, design: .monospaced))
                            .foregroundColor(preset == .none ? StudioTheme.red : StudioTheme.amber)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 3)
                            .studioCard(border: StudioTheme.border, fill: StudioTheme.card, radius: 3)
                    }
                    .buttonStyle(.plain)
                }
            }

            // 1. Bồng bềnh
            tweenToggleRow(
                title: "Bồng bềnh (Lên/Xuống)",
                isOn: nodeBinding(
                    id: nid,
                    { $0.tween?.bobEnabled ?? false },
                    { n, val in var t = n.tween ?? TweenConfig(); t.bobEnabled = val; n.tween = t }
                )
            )
            if tw.bobEnabled {
                sliderLine(label: "Biên độ \(Int(tw.bobAmplitude))px", value: nodeBinding(
                    id: nid,
                    { $0.tween?.bobAmplitude ?? 10 },
                    { n, val in var t = n.tween ?? TweenConfig(); t.bobAmplitude = val; n.tween = t }
                ), range: 2...80, step: 1)
                sliderLine(label: "Tốc độ \(String(format: "%.1f", tw.bobSpeed))", value: nodeBinding(
                    id: nid,
                    { $0.tween?.bobSpeed ?? 2.2 },
                    { n, val in var t = n.tween ?? TweenConfig(); t.bobSpeed = val; n.tween = t }
                ), range: 0.4...8.0, step: 0.2)
            }

            // 2. Qua lại A <-> B
            tweenToggleRow(
                title: "Qua lại A ↔ B",
                isOn: nodeBinding(
                    id: nid,
                    { $0.tween?.pingPongEnabled ?? false },
                    { n, val in var t = n.tween ?? TweenConfig(); t.pingPongEnabled = val; n.tween = t }
                )
            )
            if tw.pingPongEnabled {
                sliderLine(label: "Đoạn X: \(Int(tw.moveDX))px", value: nodeBinding(
                    id: nid,
                    { $0.tween?.moveDX ?? 120 },
                    { n, val in var t = n.tween ?? TweenConfig(); t.moveDX = val; n.tween = t }
                ), range: -400...400, step: 10)
                sliderLine(label: "Đoạn Y: \(Int(tw.moveDY))px", value: nodeBinding(
                    id: nid,
                    { $0.tween?.moveDY ?? 0 },
                    { n, val in var t = n.tween ?? TweenConfig(); t.moveDY = val; n.tween = t }
                ), range: -300...300, step: 10)
                sliderLine(label: "Thời gian: \(String(format: "%.1fs", tw.moveDuration))", value: nodeBinding(
                    id: nid,
                    { $0.tween?.moveDuration ?? 2.6 },
                    { n, val in var t = n.tween ?? TweenConfig(); t.moveDuration = val; n.tween = t }
                ), range: 0.4...12.0, step: 0.2)
                HStack(spacing: 6) {
                    Toggle("Mượt", isOn: nodeBinding(
                        id: nid,
                        { $0.tween?.easeSmooth ?? true },
                        { n, val in var t = n.tween ?? TweenConfig(); t.easeSmooth = val; n.tween = t }
                    ))
                    .font(.system(size: 8, design: .monospaced))
                    .tint(StudioTheme.amber)
                    Toggle("Tự lật", isOn: nodeBinding(
                        id: nid,
                        { $0.tween?.autoFlipOnReturn ?? true },
                        { n, val in var t = n.tween ?? TweenConfig(); t.autoFlipOnReturn = val; n.tween = t }
                    ))
                    .font(.system(size: 8, design: .monospaced))
                    .tint(StudioTheme.cyan)
                }
            }

            // 3. Xoay đều
            tweenToggleRow(
                title: "Xoay đều",
                isOn: nodeBinding(
                    id: nid,
                    { $0.tween?.spinEnabled ?? false },
                    { n, val in var t = n.tween ?? TweenConfig(); t.spinEnabled = val; n.tween = t }
                )
            )
            if tw.spinEnabled {
                sliderLine(label: "Tốc độ: \(Int(tw.spinSpeedDeg))°/s", value: nodeBinding(
                    id: nid,
                    { $0.tween?.spinSpeedDeg ?? 90 },
                    { n, val in var t = n.tween ?? TweenConfig(); t.spinSpeedDeg = val; n.tween = t }
                ), range: -360...360, step: 15)
            }

            // 4. Nhấp nháy / Thở
            tweenToggleRow(
                title: "Nhấp nháy / Thở",
                isOn: nodeBinding(
                    id: nid,
                    { $0.tween?.pulseEnabled ?? false },
                    { n, val in var t = n.tween ?? TweenConfig(); t.pulseEnabled = val; n.tween = t }
                )
            )
            if tw.pulseEnabled {
                sliderLine(label: "Mờ thấp: \(Int(tw.pulseMinOpacity * 100))%", value: nodeBinding(
                    id: nid,
                    { $0.tween?.pulseMinOpacity ?? 0.35 },
                    { n, val in var t = n.tween ?? TweenConfig(); t.pulseMinOpacity = val; n.tween = t }
                ), range: 0.05...0.95, step: 0.05)
                sliderLine(label: "Nhịp: \(String(format: "%.1f", tw.pulseSpeed))", value: nodeBinding(
                    id: nid,
                    { $0.tween?.pulseSpeed ?? 3.2 },
                    { n, val in var t = n.tween ?? TweenConfig(); t.pulseSpeed = val; n.tween = t }
                ), range: 0.5...12.0, step: 0.2)
                sliderLine(label: "Co giãn: \(Int(tw.pulseScaleAmount * 100))%", value: nodeBinding(
                    id: nid,
                    { $0.tween?.pulseScaleAmount ?? 0.06 },
                    { n, val in var t = n.tween ?? TweenConfig(); t.pulseScaleAmount = val; n.tween = t }
                ), range: 0.0...0.40, step: 0.02)
            }
        }
        .padding(6)
        .studioCard(border: StudioTheme.amber.opacity(0.45), fill: StudioTheme.bg, radius: 5)
    }

    private func tweenToggleRow(title: String, isOn: Binding<Bool>) -> some View {
        Toggle(title, isOn: isOn)
            .font(.system(size: 8.5, weight: .semibold, design: .monospaced))
            .foregroundColor(StudioTheme.textPrimary)
            .tint(StudioTheme.amber)
    }

    private func sliderLine(label: String, value: Binding<Double>, range: ClosedRange<Double>, step: Double) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(label)
                .font(.system(size: 8, design: .monospaced))
                .foregroundColor(StudioTheme.textMuted)
            Slider(value: value, in: range, step: step)
                .tint(StudioTheme.amber)
        }
    }

    // MARK: - Character Rig Section
    @ViewBuilder
    private func characterRigSection(node: SceneNode) -> some View {
        let nid = node.id
        let rig = node.characterRig ?? CharacterRigConfig()

        VStack(alignment: .leading, spacing: 6) {
            Text("GHÉP NHÂN VẬT (dataPart)")
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.green)

            HStack(spacing: 4) {
                Text("Tóc:")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                Menu {
                    ForEach(StarterHairPreset.all) { h in
                        Button(h.name) {
                            controller.updateNode(id: nid) { n in
                                var r = n.characterRig ?? CharacterRigConfig()
                                r.headPartId = h.headPartId
                                n.characterRig = r
                            }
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

            HStack(spacing: 4) {
                Text("Bộ:")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                Menu {
                    ForEach(StarterOutfitPreset.all) { o in
                        Button(o.name) {
                            controller.updateNode(id: nid) { n in
                                var r = n.characterRig ?? CharacterRigConfig()
                                r.bodyPartId = o.bodyPartId
                                r.legPartId = o.legPartId
                                r.backPartId = o.backPartId
                                n.characterRig = r
                            }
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

            HStack(spacing: 4) {
                Text("Súng:")
                    .font(.system(size: 9, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                Menu {
                    ForEach(StarterGunPreset.all) { g in
                        Button(g.name) {
                            controller.updateNode(id: nid) { n in
                                var r = n.characterRig ?? CharacterRigConfig()
                                r.gunPartId = g.gunPartId
                                n.characterRig = r
                            }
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

            rawPartStepper(label: "Đầu", currentId: rig.headPartId, partType: 0) { newId in
                controller.updateNode(id: nid) { n in
                    var r = n.characterRig ?? CharacterRigConfig(); r.headPartId = newId; n.characterRig = r
                }
            }
            rawPartStepper(label: "Áo", currentId: rig.bodyPartId, partType: 1) { newId in
                controller.updateNode(id: nid) { n in
                    var r = n.characterRig ?? CharacterRigConfig(); r.bodyPartId = newId; n.characterRig = r
                }
            }
            rawPartStepper(label: "Chân", currentId: rig.legPartId, partType: 2) { newId in
                controller.updateNode(id: nid) { n in
                    var r = n.characterRig ?? CharacterRigConfig(); r.legPartId = newId; n.characterRig = r
                }
            }
            rawPartStepper(label: "Súng", currentId: rig.gunPartId, partType: 3) { newId in
                controller.updateNode(id: nid) { n in
                    var r = n.characterRig ?? CharacterRigConfig(); r.gunPartId = newId; n.characterRig = r
                }
            }
            rawPartStepper(label: "Balo", currentId: rig.backPartId, partType: 5) { newId in
                controller.updateNode(id: nid) { n in
                    var r = n.characterRig ?? CharacterRigConfig(); r.backPartId = newId; n.characterRig = r
                }
            }

            HStack {
                Text("DÁNG: #\(rig.previewFrame)")
                    .font(.system(size: 9, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)
                Spacer()
                Button("Thở") {
                    controller.updateNode(id: nid) { n in
                        var r = n.characterRig ?? CharacterRigConfig()
                        r.previewFrame = 0
                        r.autoAnimateInEditor = true
                        n.characterRig = r
                    }
                }
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.green)
                .buttonStyle(.plain)
            }
            Slider(
                value: nodeBinding(
                    id: nid,
                    { Double($0.characterRig?.previewFrame ?? 0) },
                    { n, val in
                        var r = n.characterRig ?? CharacterRigConfig()
                        r.previewFrame = Int(val)
                        r.autoAnimateInEditor = (r.previewFrame == 0)
                        n.characterRig = r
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

    private func compactIntStepper(label: String, value: Int, minVal: Int, maxVal: Int, onChangeVal: @escaping (Int) -> Void) -> some View {
        HStack(spacing: 4) {
            Text(label)
                .font(.system(size: 8.5, design: .monospaced))
                .foregroundColor(StudioTheme.textMuted)
                .frame(width: 34, alignment: .leading)
            Button {
                onChangeVal(max(minVal, value - 1))
            } label: {
                Image(systemName: "minus")
                    .font(.system(size: 8.5, weight: .bold))
                    .foregroundColor(StudioTheme.cyan)
                    .frame(width: 22, height: 19)
                    .studioCard(border: StudioTheme.border, fill: StudioTheme.card, radius: 3)
            }
            .buttonStyle(.plain)

            Text("\(value)")
                .font(.system(size: 9, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.textPrimary)
                .frame(maxWidth: .infinity)

            Button {
                onChangeVal(min(maxVal, value + 1))
            } label: {
                Image(systemName: "plus")
                    .font(.system(size: 8.5, weight: .bold))
                    .foregroundColor(StudioTheme.cyan)
                    .frame(width: 22, height: 19)
                    .studioCard(border: StudioTheme.border, fill: StudioTheme.card, radius: 3)
            }
            .buttonStyle(.plain)
        }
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
