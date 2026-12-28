import Foundation
import SwiftUI
import UIKit
import CoreGraphics

@MainActor
final class StudioController: ObservableObject {
    let assets: ExternalAssetStore

    // Scene document & saved scenes list
    @Published var scene: StudioScene
    @Published var savedSceneNames: [String] = []
    @Published var selectedNodeId: UUID? = nil

    // Editor workspace toggles
    @Published var isPlaying: Bool = false
    @Published var previewMotionInEditor: Bool = true
    @Published var showGrid: Bool = true
    @Published var gridSnap: Bool = true
    @Published var gridSize: Double = 8.0
    @Published var showHierarchy: Bool = true
    @Published var showInspector: Bool = true
    @Published var showAssetBrowser: Bool = true
    @Published var toastMessage: String? = nil

    // Camera state (world space center)
    @Published var camZoom: Double = 1.0
    var camX: Double = 500
    var camY: Double = 320

    // Play Mode runtime state
    var playTime: Double = 0
    var runtimeChars: [PlayRuntimeCharacter] = []
    var activePlayCharIndex: Int = 0
    var projectiles: [PlayProjectile] = []
    var particles: [PlayParticle] = []
    private var prevPlatformPositions: [UUID: CGPoint] = [:]

    // Play mode live touch inputs
    var moveLeftHeld: Bool = false
    var moveRightHeld: Bool = false
    var aimUpHeld: Bool = false
    var aimDownHeld: Bool = false
    @Published var playAimAngleDisplay: Int = 22

    private var toastClearTask: Task<Void, Never>?

    init(assets: ExternalAssetStore) {
        self.assets = assets
        self.scene = StudioScene(name: "Scene_01", worldWidth: 1000, worldHeight: 640, nodes: [])
        refreshSavedSceneList()
        if let first = savedSceneNames.first, loadScene(named: first) {
            return
        }
        setupStarterEmptyScene()
    }

    var selectedNodeIndex: Int? {
        guard let id = selectedNodeId else { return nil }
        return scene.nodes.firstIndex(where: { $0.id == id })
    }

    var selectedNode: SceneNode? {
        guard let idx = selectedNodeIndex else { return nil }
        return scene.nodes[idx]
    }

    var sortedHierarchyNodes: [SceneNode] {
        scene.nodes.sorted { a, b in
            if a.zIndex != b.zIndex { return a.zIndex > b.zIndex }
            return a.name < b.name
        }
    }

    func showToast(_ msg: String) {
        toastMessage = msg
        toastClearTask?.cancel()
        toastClearTask = Task {
            try? await Task.sleep(nanoseconds: 2_300_000_000)
            if !Task.isCancelled {
                toastMessage = nil
            }
        }
    }

    // MARK: - Starter Scene & Scene Persistence (JSON in Documents/Scenes)
    func setupStarterEmptyScene() {
        var s = StudioScene(name: "Scene_01", worldWidth: 1000, worldHeight: 620)
        let ground = SceneNode(
            name: "Nền Đất Mẫu",
            kind: .brick,
            behavior: .solidGround,
            x: 500,
            y: 480,
            width: 680,
            height: 44,
            zIndex: 0
        )
        let floatingPlat = SceneNode(
            name: "Bệ Di Động",
            kind: .brick,
            behavior: .solidGround,
            x: 540,
            y: 372,
            width: 120,
            height: 22,
            zIndex: 2,
            tween: TweenConfig(
                previewInEditor: true,
                bobEnabled: false,
                pingPongEnabled: true,
                moveDX: 140,
                moveDY: -30,
                moveDuration: 2.8,
                easeSmooth: true,
                autoFlipOnReturn: false
            )
        )
        let hero = SceneNode(
            name: "Chiến Binh 01",
            kind: .character,
            behavior: .playableCharacter,
            x: 340,
            y: 458,
            width: 36,
            height: 44,
            scale: 1.0,
            zIndex: 20,
            characterRig: CharacterRigConfig()
        )
        s.nodes = [ground, floatingPlat, hero]
        scene = s
        selectedNodeId = hero.id
        camX = 480
        camY = 380
        camZoom = 1.05
    }

    private func scenesDirectory() -> URL? {
        guard let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first else {
            return nil
        }
        let dir = docs.appendingPathComponent("Scenes", isDirectory: true)
        if !FileManager.default.fileExists(atPath: dir.path) {
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        }
        return dir
    }

    func refreshSavedSceneList() {
        guard let dir = scenesDirectory(),
              let items = try? FileManager.default.contentsOfDirectory(atPath: dir.path) else {
            savedSceneNames = []
            return
        }
        savedSceneNames = items
            .filter { $0.hasSuffix(".json") }
            .map { String($0.dropLast(5)) }
            .sorted()
    }

    func saveCurrentScene() {
        guard let dir = scenesDirectory() else { return }
        let safeName = scene.name
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .replacingOccurrences(of: "/", with: "_")
        let finalName = safeName.isEmpty ? "Scene_01" : safeName
        scene.name = finalName
        scene.updatedAt = Date()

        let url = dir.appendingPathComponent("\(finalName).json")
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        if let data = try? encoder.encode(scene) {
            do {
                try data.write(to: url, options: .atomic)
                refreshSavedSceneList()
                showToast("Đã lưu \(finalName).json (\(scene.nodes.count) đối tượng)")
                UIImpactFeedbackGenerator(style: .medium).impactOccurred()
            } catch {
                showToast("Lỗi lưu scene!")
            }
        }
    }

    @discardableResult
    func loadScene(named name: String) -> Bool {
        guard let dir = scenesDirectory() else { return false }
        let url = dir.appendingPathComponent("\(name).json")
        guard let data = try? Data(contentsOf: url),
              let loaded = try? JSONDecoder().decode(StudioScene.self, from: data) else {
            return false
        }
        if isPlaying { stopPlayMode() }
        scene = loaded
        selectedNodeId = loaded.nodes.last?.id
        camX = Double(loaded.worldWidth) * 0.5
        camY = Double(loaded.worldHeight) * 0.55
        camZoom = 1.0
        showToast("Đã mở \(name) (\(loaded.nodes.count) đối tượng)")
        return true
    }

    func createNewBlankScene() {
        if isPlaying { stopPlayMode() }
        let nextNum = savedSceneNames.count + 1
        var s = StudioScene(name: String(format: "Scene_%02d", nextNum), worldWidth: 1000, worldHeight: 620)
        s.nodes = []
        scene = s
        selectedNodeId = nil
        camX = 500
        camY = 320
        camZoom = 1.0
        showToast("Đã tạo cảnh trống \(s.name)")
    }

    // MARK: - Spawning Assets, Sequence Groups, Characters & Maps
    func spawnAsset(_ entry: AssetEntry) {
        if isPlaying { stopPlayMode() }
        let logical = assets.logicalSize(forKey: entry.id)

        let kind: NodeKind
        let behavior: NodeBehavior
        let z: Int
        var speedX: Double = 0
        var repeatX = false
        var spawnX = camX
        var spawnY = camY

        switch entry.category {
        case .bg:
            kind = .sprite
            behavior = .parallaxScroll
            z = -50
            speedX = -12.0
            repeatX = true
            spawnY = Double(scene.worldHeight) - Double(logical.height) * 0.5
        case .brick:
            kind = .brick
            behavior = .solidGround
            z = 0
        case .gui, .gui2:
            kind = .sprite
            behavior = .uiOverlay
            z = 100
        default:
            kind = .sprite
            behavior = .prop
            z = 15
        }

        if gridSnap && behavior != .parallaxScroll {
            spawnX = snapValue(spawnX)
            spawnY = snapValue(spawnY)
        }

        let node = SceneNode(
            name: entry.name,
            kind: kind,
            behavior: behavior,
            assetKey: entry.id,
            brickId: (entry.category == .brick) ? Int(entry.name) : nil,
            x: spawnX,
            y: spawnY,
            width: Double(logical.width),
            height: Double(logical.height),
            scale: 1.0,
            zIndex: z,
            scrollSpeedX: speedX,
            tileRepeatX: repeatX
        )
        scene.nodes.append(node)
        selectedNodeId = node.id
        showToast("Đã đặt '\(entry.name)' lên cảnh")
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func spawnSequenceGroup(_ group: AssetSequenceGroup) {
        guard let first = group.entries.first else { return }
        if isPlaying { stopPlayMode() }

        let logical = assets.logicalSize(forKey: first.id)
        let seq = FrameSequenceConfig(
            enabled: true,
            frameKeys: group.frameKeys,
            fps: 8.0,
            loop: true,
            pingPong: false,
            previewFrame: 0,
            animateInEditor: true
        )

        let node = SceneNode(
            name: "\(group.displayName)_\(group.frameCount)F",
            kind: .sprite,
            behavior: .prop,
            assetKey: first.id,
            x: gridSnap ? snapValue(camX) : camX,
            y: gridSnap ? snapValue(camY) : camY,
            width: Double(logical.width),
            height: Double(logical.height),
            scale: 1.0,
            zIndex: 22,
            frameSequence: seq
        )
        scene.nodes.append(node)
        selectedNodeId = node.id
        showToast("Đã đặt chuỗi '\(group.displayName)' (\(group.frameCount) khung · 8 FPS)")
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func spawnCharacter(
        hair: StarterHairPreset = StarterHairPreset.all[2],
        outfit: StarterOutfitPreset = StarterOutfitPreset.all[0],
        gun: StarterGunPreset = StarterGunPreset.all[0]
    ) {
        if isPlaying { stopPlayMode() }
        let charCount = scene.nodes.filter { $0.kind == .character }.count + 1
        var rig = CharacterRigConfig()
        rig.headPartId = hair.headPartId
        rig.bodyPartId = outfit.bodyPartId
        rig.legPartId = outfit.legPartId
        rig.backPartId = outfit.backPartId
        rig.gunPartId = gun.gunPartId

        let sx = gridSnap ? snapValue(camX) : camX
        let sy = gridSnap ? snapValue(camY) : camY

        let node = SceneNode(
            name: "\(outfit.name)_\(charCount)",
            kind: .character,
            behavior: .playableCharacter,
            x: sx,
            y: sy,
            width: 36,
            height: 44,
            scale: 1.0,
            zIndex: 25,
            characterRig: rig
        )
        scene.nodes.append(node)
        selectedNodeId = node.id
        showToast("Đã đặt nhân vật \(outfit.name) + \(gun.name)")
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func spawnPartSprite(partIndex: Int) {
        guard partIndex >= 0, partIndex < assets.parts.count else { return }
        let part = assets.parts[partIndex]
        guard let firstValid = part.frames.first(where: { $0.id > 0 }) else { return }
        if isPlaying { stopPlayMode() }

        let cg = assets.spriteImage(id: firstValid.id)
        let lw = cg != nil ? max(12.0, Double(cg!.width) / 4.0) : 32.0
        let lh = cg != nil ? max(12.0, Double(cg!.height) / 4.0) : 32.0

        let node = SceneNode(
            name: "Part_\(partIndex)_t\(part.type)",
            kind: .sprite,
            behavior: .prop,
            spriteId: firstValid.id,
            x: gridSnap ? snapValue(camX) : camX,
            y: gridSnap ? snapValue(camY) : camY,
            width: lw,
            height: lh,
            scale: 1.0,
            zIndex: 18
        )
        scene.nodes.append(node)
        selectedNodeId = node.id
        showToast("Đã đặt Part #\(partIndex)")
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    // MARK: - v1.1 Auto Sprite-Sheet Slicing, Sequence Grouping & Tween Presets
    func autoDetectSpriteSheetForSelected() {
        guard let idx = selectedNodeIndex else { return }
        let node = scene.nodes[idx]
        guard let detected = assets.autoDetectSpriteSheet(for: node) else {
            showToast("Không đọc được ảnh gốc của vật thể này")
            return
        }
        if detected.enabled && (detected.columns > 1 || detected.rows > 1) {
            scene.nodes[idx].spriteSheet = detected
            // Disable conflicting frame sequence if user chose sheet slicing
            if var seq = scene.nodes[idx].frameSequence {
                seq.enabled = false
                scene.nodes[idx].frameSequence = seq
            }
            showToast("Tự cắt: \(detected.columns) cột × \(detected.rows) hàng (\(detected.frameCount) khung)")
            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
        } else {
            showToast("Ảnh này giống ảnh đơn 1×1 — có thể chỉnh cột/hàng thủ công")
        }
    }

    func applySpriteSheetPreset(cols: Int, rows: Int) {
        guard let idx = selectedNodeIndex else { return }
        let total = max(1, cols) * max(1, rows)
        var sheet = scene.nodes[idx].spriteSheet ?? SpriteSheetConfig()
        sheet.enabled = true
        sheet.columns = max(1, cols)
        sheet.rows = max(1, rows)
        sheet.frameCount = total
        sheet.previewFrame = 0
        scene.nodes[idx].spriteSheet = sheet
        if var seq = scene.nodes[idx].frameSequence {
            seq.enabled = false
            scene.nodes[idx].frameSequence = seq
        }
        showToast("Đặt lưới Sprite Sheet \(cols)×\(rows)")
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func groupSiblingsForSelected() {
        guard let idx = selectedNodeIndex else { return }
        guard let key = scene.nodes[idx].assetKey else {
            showToast("Đối tượng này không có đường dẫn ảnh PNG để gom chuỗi")
            return
        }
        let siblings = assets.siblingSequenceEntries(for: key)
        guard siblings.count >= 2 else {
            showToast("Không tìm thấy ảnh cùng tên đánh số kế bên trong thư mục")
            return
        }
        let keys = siblings.map { $0.id }
        var seq = scene.nodes[idx].frameSequence ?? FrameSequenceConfig()
        seq.enabled = true
        seq.frameKeys = keys
        seq.previewFrame = 0
        seq.animateInEditor = true
        scene.nodes[idx].frameSequence = seq
        // Disable sprite sheet slice so sequence takes precedence cleanly
        if var sheet = scene.nodes[idx].spriteSheet {
            sheet.enabled = false
            scene.nodes[idx].spriteSheet = sheet
        }
        showToast("Đã gom \(keys.count) ảnh cùng tên thành hoạt ảnh (\(Int(seq.fps)) FPS)")
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func appendFrameToSelected(assetKey: String) {
        guard let idx = selectedNodeIndex else { return }
        var seq = scene.nodes[idx].frameSequence ?? FrameSequenceConfig()
        if seq.frameKeys.isEmpty, let baseKey = scene.nodes[idx].assetKey {
            seq.frameKeys.append(baseKey)
        }
        seq.frameKeys.append(assetKey)
        seq.enabled = seq.frameKeys.count >= 2
        scene.nodes[idx].frameSequence = seq
        if seq.enabled, var sheet = scene.nodes[idx].spriteSheet {
            sheet.enabled = false
            scene.nodes[idx].spriteSheet = sheet
        }
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func removeFrameFromSelected(at frameIdx: Int) {
        guard let idx = selectedNodeIndex, var seq = scene.nodes[idx].frameSequence else { return }
        guard frameIdx >= 0 && frameIdx < seq.frameKeys.count else { return }
        seq.frameKeys.remove(at: frameIdx)
        if seq.previewFrame >= seq.frameKeys.count {
            seq.previewFrame = max(0, seq.frameKeys.count - 1)
        }
        seq.enabled = seq.frameKeys.count >= 2
        scene.nodes[idx].frameSequence = seq
    }

    func moveFrameInSelected(from: Int, to: Int) {
        guard let idx = selectedNodeIndex, var seq = scene.nodes[idx].frameSequence else { return }
        guard from >= 0 && from < seq.frameKeys.count && to >= 0 && to < seq.frameKeys.count && from != to else { return }
        let moved = seq.frameKeys.remove(at: from)
        seq.frameKeys.insert(moved, at: to)
        scene.nodes[idx].frameSequence = seq
    }

    func applyTweenPreset(_ preset: TweenPreset) {
        guard let idx = selectedNodeIndex else { return }
        var tw = TweenConfig(previewInEditor: true)
        switch preset {
        case .none:
            scene.nodes[idx].tween = nil
            showToast("Đã tắt chuyển động 60 FPS")
            return
        case .float:
            tw.bobEnabled = true
            tw.bobAmplitude = 10
            tw.bobSpeed = 2.2
        case .patrol:
            tw.pingPongEnabled = true
            tw.moveDX = 130
            tw.moveDY = 0
            tw.moveDuration = 2.6
            tw.easeSmooth = true
            tw.autoFlipOnReturn = true
        case .spin:
            tw.spinEnabled = true
            tw.spinSpeedDeg = 90
        case .glow:
            tw.pulseEnabled = true
            tw.pulseMinOpacity = 0.35
            tw.pulseSpeed = 3.5
            tw.pulseScaleAmount = 0.08
        }
        scene.nodes[idx].tween = tw
        showToast("Đã gán hiệu ứng: \(preset.rawValue)")
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func loadOriginalMap(_ map: ArmyRawMapData) {
        if isPlaying { stopPlayMode() }
        var newScene = StudioScene(
            name: map.name.isEmpty ? "Map_\(map.id)" : map.name,
            worldWidth: max(500, min(2400, map.w)),
            worldHeight: max(360, min(1400, map.h))
        )

        var nodes: [SceneNode] = []

        let bgKeys = assets.bgAssetKeys(for: map.mapType)
        for (i, key) in bgKeys.enumerated() {
            let sz = assets.logicalSize(forKey: key)
            let speed = -Double(i + 1) * 4.5
            nodes.append(SceneNode(
                name: "BG_\(assets.assetEntry(for: key)?.name ?? "\(i)")",
                kind: .sprite,
                behavior: .parallaxScroll,
                assetKey: key,
                x: Double(newScene.worldWidth) * 0.5,
                y: Double(newScene.worldHeight) - Double(sz.height) * 0.5,
                width: Double(sz.width),
                height: Double(sz.height),
                scale: 1.0,
                opacity: 0.92,
                zIndex: -80 + i * 5,
                locked: true,
                scrollSpeedX: speed,
                tileRepeatX: true
            ))
        }

        var firstSpawnX = Double(newScene.worldWidth) * 0.28
        var firstSpawnY = Double(newScene.worldHeight) * 0.45
        var foundSpawn = false

        for (idx, br) in map.bricks.enumerated() {
            let key = assets.brickAssetKey(id: br.id)
            let sz: CGSize = key != nil ? assets.logicalSize(forKey: key!) : CGSize(width: 96, height: 28)
            let centerX = Double(br.x) + Double(sz.width) * 0.5
            let centerY = Double(br.y) + Double(sz.height) * 0.5

            if !foundSpawn && centerX > 80 && centerX < Double(newScene.worldWidth) - 80 {
                firstSpawnX = centerX
                firstSpawnY = Double(br.y) - 2.0
                foundSpawn = true
            }

            nodes.append(SceneNode(
                name: "Brick_\(br.id)_\(idx)",
                kind: .brick,
                behavior: .solidGround,
                assetKey: key,
                brickId: br.id,
                x: centerX,
                y: centerY,
                width: Double(sz.width),
                height: Double(sz.height),
                scale: 1.0,
                zIndex: 0
            ))
        }

        let hero = SceneNode(
            name: "SWAT_Player",
            kind: .character,
            behavior: .playableCharacter,
            x: firstSpawnX,
            y: firstSpawnY,
            width: 36,
            height: 44,
            scale: 1.0,
            zIndex: 25,
            characterRig: CharacterRigConfig()
        )
        nodes.append(hero)

        newScene.nodes = nodes
        scene = newScene
        selectedNodeId = hero.id
        camX = firstSpawnX + 60
        camY = firstSpawnY - 20
        camZoom = 1.0
        showToast("Đã nạp map '\(newScene.name)' (\(map.bricks.count) gạch + \(bgKeys.count) nền)")
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    // MARK: - Edit Operations
    func snapValue(_ v: Double) -> Double {
        let g = max(1.0, gridSize)
        return (v / g).rounded() * g
    }

    func updateNode(id: UUID, _ mutate: (inout SceneNode) -> Void) {
        guard let idx = scene.nodes.firstIndex(where: { $0.id == id }) else { return }
        mutate(&scene.nodes[idx])
    }

    func duplicateSelected() {
        guard let node = selectedNode else { return }
        var copy = node
        copy.id = UUID()
        copy.name = "\(node.name)_copy"
        copy.x += 24
        copy.y += 12
        copy.zIndex += 1
        scene.nodes.append(copy)
        selectedNodeId = copy.id
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func deleteSelected() {
        guard let id = selectedNodeId else { return }
        scene.nodes.removeAll { $0.id == id }
        selectedNodeId = nil
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func toggleVisibility(id: UUID) {
        guard let idx = scene.nodes.firstIndex(where: { $0.id == id }) else { return }
        scene.nodes[idx].visible.toggle()
    }

    func toggleLock(id: UUID) {
        guard let idx = scene.nodes.firstIndex(where: { $0.id == id }) else { return }
        scene.nodes[idx].locked.toggle()
    }

    func resetCamera() {
        if let sel = selectedNode {
            camX = sel.x
            camY = sel.y
        } else {
            camX = Double(scene.worldWidth) * 0.5
            camY = Double(scene.worldHeight) * 0.5
        }
        camZoom = 1.0
    }

    // MARK: - Real-Time Play Mode Simulation (supports moving platforms!)
    func togglePlayMode() {
        if isPlaying {
            stopPlayMode()
        } else {
            startPlayMode()
        }
    }

    func startPlayMode() {
        playTime = 0
        projectiles.removeAll()
        particles.removeAll()
        runtimeChars = []
        prevPlatformPositions = [:]

        for node in scene.nodes where node.visible && node.behavior == .solidGround {
            prevPlatformPositions[node.id] = CGPoint(x: node.x, y: node.y)
        }

        for node in scene.nodes where node.visible && (node.kind == .character || node.behavior == .playableCharacter) {
            let rig = node.characterRig ?? CharacterRigConfig()
            runtimeChars.append(PlayRuntimeCharacter(
                nodeId: node.id,
                x: node.x,
                y: node.y,
                facing: node.flipX ? -1 : 1,
                aimAngleDeg: rig.aimAngleDeg,
                grounded: false,
                rig: rig,
                scale: node.scale
            ))
        }
        activePlayCharIndex = 0
        if let first = runtimeChars.first {
            playAimAngleDisplay = Int(first.aimAngleDeg)
            camX = first.x
            camY = first.y - 24
        }

        moveLeftHeld = false
        moveRightHeld = false
        aimUpHeld = false
        aimDownHeld = false
        isPlaying = true
        UIImpactFeedbackGenerator(style: .heavy).impactOccurred()
    }

    func stopPlayMode() {
        isPlaying = false
        moveLeftHeld = false
        moveRightHeld = false
        aimUpHeld = false
        aimDownHeld = false
        projectiles.removeAll()
        particles.removeAll()
        runtimeChars.removeAll()
        prevPlatformPositions.removeAll()
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func playJump() {
        guard isPlaying, activePlayCharIndex < runtimeChars.count else { return }
        guard runtimeChars[activePlayCharIndex].grounded else { return }
        runtimeChars[activePlayCharIndex].vy = -285.0
        runtimeChars[activePlayCharIndex].grounded = false
        runtimeChars[activePlayCharIndex].standingPlatformId = nil
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    func playFire() {
        guard isPlaying, activePlayCharIndex < runtimeChars.count else { return }
        let ch = runtimeChars[activePlayCharIndex]
        let rad = ch.aimAngleDeg * .pi / 180.0
        let dx = cos(rad) * Double(ch.facing)
        let dy = -sin(rad)
        let mx = ch.x + dx * 26.0 * ch.scale
        let my = ch.y - 18.0 * ch.scale + dy * 26.0 * ch.scale

        runtimeChars[activePlayCharIndex].recoil = 1.0
        projectiles.append(PlayProjectile(x: mx, y: my, vx: dx * 430.0, vy: dy * 430.0))
        spawnParticles(x: mx, y: my, count: 8, hex: 0xF8C040, speed: 110)
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func switchPlayableCharacter() {
        guard isPlaying, !runtimeChars.isEmpty else { return }
        activePlayCharIndex = (activePlayCharIndex + 1) % runtimeChars.count
        playAimAngleDisplay = Int(runtimeChars[activePlayCharIndex].aimAngleDeg)
    }

    func stepPlay(dt rawDt: Double) {
        let dt = min(0.05, max(0.0, rawDt))
        playTime += dt

        // Compute live moving platform bounds & frame deltas
        var solidPlatforms: [(id: UUID, rect: CGRect, dx: Double, dy: Double)] = []
        var nextPlatformPositions: [UUID: CGPoint] = [:]

        for n in scene.nodes where n.visible && n.behavior == .solidGround {
            let mot = MotionEvaluator.evaluate(tween: n.tween, time: playTime, allowPreview: true)
            let curX = n.x + mot.offsetX
            let curY = n.y + mot.offsetY
            let prev = prevPlatformPositions[n.id] ?? CGPoint(x: curX, y: curY)
            let pdx = curX - Double(prev.x)
            let pdy = curY - Double(prev.y)
            nextPlatformPositions[n.id] = CGPoint(x: curX, y: curY)

            let w = n.effectiveWidth * mot.scaleMultiplier
            let h = n.effectiveHeight * mot.scaleMultiplier
            let rect = CGRect(x: curX - w * 0.5, y: curY - h * 0.5, width: w, height: h)
            solidPlatforms.append((id: n.id, rect: rect, dx: pdx, dy: pdy))
        }
        prevPlatformPositions = nextPlatformPositions

        for i in runtimeChars.indices {
            var ch = runtimeChars[i]
            if ch.recoil > 0 { ch.recoil = max(0, ch.recoil - dt * 4.5) }

            // Carry character smoothly with moving platform they're standing on!
            if ch.grounded, let pid = ch.standingPlatformId,
               let plat = solidPlatforms.first(where: { $0.id == pid }) {
                ch.x += plat.dx
                ch.y += plat.dy
            }

            var moved = false
            if i == activePlayCharIndex {
                let speed = 96.0
                if moveLeftHeld {
                    ch.facing = -1
                    ch.x = max(16, ch.x - speed * dt)
                    moved = true
                } else if moveRightHeld {
                    ch.facing = 1
                    ch.x = min(Double(scene.worldWidth) - 16, ch.x + speed * dt)
                    moved = true
                }
                if aimUpHeld {
                    ch.aimAngleDeg = min(85, ch.aimAngleDeg + dt * 62.0)
                    let rounded = Int(ch.aimAngleDeg)
                    if rounded != playAimAngleDisplay { playAimAngleDisplay = rounded }
                } else if aimDownHeld {
                    ch.aimAngleDeg = max(-35, ch.aimAngleDeg - dt * 62.0)
                    let rounded = Int(ch.aimAngleDeg)
                    if rounded != playAimAngleDisplay { playAimAngleDisplay = rounded }
                }
            }

            ch.isMoving = moved
            if moved { ch.walkPhase += dt * 11.0 }

            let prevY = ch.y
            ch.vy += 640.0 * dt
            let nextY = ch.y + ch.vy * dt
            var landed = false
            var landedPlatId: UUID? = nil

            if ch.vy >= 0 {
                for plat in solidPlatforms {
                    if ch.x >= Double(plat.rect.minX) - 6 && ch.x <= Double(plat.rect.maxX) + 6 {
                        let top = Double(plat.rect.minY)
                        if prevY <= top + 14 && nextY >= top - 2 {
                            ch.y = top
                            ch.vy = 0
                            landed = true
                            landedPlatId = plat.id
                            break
                        }
                    }
                }
            }
            if !landed {
                ch.y = nextY
            }
            ch.grounded = landed
            ch.standingPlatformId = landedPlatId

            if ch.y > Double(scene.worldHeight) + 120 {
                if let orig = scene.nodes.first(where: { $0.id == ch.nodeId }) {
                    ch.x = orig.x
                    ch.y = orig.y
                    ch.vy = 0
                    ch.standingPlatformId = nil
                }
            }
            runtimeChars[i] = ch
        }

        if activePlayCharIndex < runtimeChars.count {
            let active = runtimeChars[activePlayCharIndex]
            let lerp = min(1.0, dt * 6.0)
            camX += (active.x - camX) * lerp
            camY += ((active.y - 26.0) - camY) * lerp
        }

        var aliveProj: [PlayProjectile] = []
        for var p in projectiles {
            p.age += dt
            p.vy += 450.0 * dt
            p.x += p.vx * dt
            p.y += p.vy * dt

            var hit = false
            if p.x < -120 || p.x > Double(scene.worldWidth) + 120 || p.y > Double(scene.worldHeight) + 160 {
                hit = true
            } else {
                let pt = CGPoint(x: p.x, y: p.y)
                for plat in solidPlatforms {
                    if plat.rect.contains(pt) {
                        spawnParticles(x: p.x, y: p.y, count: 22, hex: 0xF8C040, speed: 170)
                        spawnParticles(x: p.x, y: p.y, count: 12, hex: 0xF8525E, speed: 110)
                        hit = true
                        break
                    }
                }
            }
            if !hit {
                p.trail.append(CGPoint(x: p.x, y: p.y))
                if p.trail.count > 16 { p.trail.removeFirst() }
                aliveProj.append(p)
            }
        }
        projectiles = aliveProj

        particles = particles.compactMap { pt in
            var copy = pt
            copy.life -= dt
            if copy.life <= 0 { return nil }
            copy.vy += 260.0 * dt
            copy.x += copy.vx * dt
            copy.y += copy.vy * dt
            return copy
        }
    }

    private func spawnParticles(x: Double, y: Double, count: Int, hex: UInt32, speed: Double) {
        for _ in 0..<count {
            let ang = Double.random(in: 0..<(Double.pi * 2))
            let spd = Double.random(in: (speed * 0.25)...speed)
            particles.append(PlayParticle(
                x: x,
                y: y,
                vx: cos(ang) * spd,
                vy: sin(ang) * spd - 40,
                life: Double.random(in: 0.25...0.55),
                maxLife: 0.55,
                size: Double.random(in: 3.0...6.5),
                hex: hex
            ))
        }
    }
}
