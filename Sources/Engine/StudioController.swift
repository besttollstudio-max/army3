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

    // Play Mode runtime state (mutated at 60 FPS, discarded cleanly on Stop!)
    var playTime: Double = 0
    var runtimeChars: [PlayRuntimeCharacter] = []
    var activePlayCharIndex: Int = 0
    var projectiles: [PlayProjectile] = []
    var particles: [PlayParticle] = []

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
            try? await Task.sleep(nanoseconds: 2_200_000_000)
            if !Task.isCancelled {
                toastMessage = nil
            }
        }
    }

    // MARK: - Starter Scene & Scene Persistence (JSON in Documents/Scenes)
    func setupStarterEmptyScene() {
        var s = StudioScene(name: "Scene_01", worldWidth: 1000, worldHeight: 620)
        // Starter ground platform + 1 playable character so user can test immediately!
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
        s.nodes = [ground, hero]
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

    // MARK: - Spawning Objects onto the 2D Scene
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

    func loadOriginalMap(_ map: ArmyRawMapData) {
        if isPlaying { stopPlayMode() }
        var newScene = StudioScene(
            name: map.name.isEmpty ? "Map_\(map.id)" : map.name,
            worldWidth: max(500, min(2400, map.w)),
            worldHeight: max(360, min(1400, map.h))
        )

        var nodes: [SceneNode] = []

        // 1. Add matching parallax background layers from out_army!
        let bgKeys = assets.bgAssetKeys(for: map.mapType)
        for (i, key) in bgKeys.enumerated() {
            let sz = assets.logicalSize(forKey: key)
            let speed = -Double(i + 1) * 4.5
            let bgNode = SceneNode(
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
            )
            nodes.append(bgNode)
        }

        // 2. Add every brick from dataMap at its exact coordinate!
        var firstSpawnX = Double(newScene.worldWidth) * 0.28
        var firstSpawnY = Double(newScene.worldHeight) * 0.45
        var foundSpawn = false

        for (idx, br) in map.bricks.enumerated() {
            let key = assets.brickAssetKey(id: br.id)
            let sz: CGSize
            if let k = key {
                sz = assets.logicalSize(forKey: k)
            } else {
                sz = CGSize(width: 96, height: 28)
            }
            let centerX = Double(br.x) + Double(sz.width) * 0.5
            let centerY = Double(br.y) + Double(sz.height) * 0.5

            if !foundSpawn && centerX > 80 && centerX < Double(newScene.worldWidth) - 80 {
                firstSpawnX = centerX
                firstSpawnY = Double(br.y) - 2.0
                foundSpawn = true
            }

            let brickNode = SceneNode(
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
            )
            nodes.append(brickNode)
        }

        // 3. Place a playable character right on top of the terrain!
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

    func updateSelectedNode(_ mutate: (inout SceneNode) -> Void) {
        guard let idx = selectedNodeIndex else { return }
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

    func deleteNode(id: UUID) {
        scene.nodes.removeAll { $0.id == id }
        if selectedNodeId == id { selectedNodeId = nil }
    }

    func toggleVisibility(id: UUID) {
        guard let idx = scene.nodes.firstIndex(where: { $0.id == id }) else { return }
        scene.nodes[idx].visible.toggle()
    }

    func toggleLock(id: UUID) {
        guard let idx = scene.nodes.firstIndex(where: { $0.id == id }) else { return }
        scene.nodes[idx].locked.toggle()
    }

    func shiftZIndex(id: UUID, delta: Int) {
        guard let idx = scene.nodes.firstIndex(where: { $0.id == id }) else { return }
        scene.nodes[idx].zIndex += delta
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

    // MARK: - Real-Time Play Mode Simulation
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
        UIImpactFeedbackGenerator(style: .medium).impactOccurred()
    }

    func playJump() {
        guard isPlaying, activePlayCharIndex < runtimeChars.count else { return }
        guard runtimeChars[activePlayCharIndex].grounded else { return }
        runtimeChars[activePlayCharIndex].vy = -285.0
        runtimeChars[activePlayCharIndex].grounded = false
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
        projectiles.append(PlayProjectile(
            x: mx,
            y: my,
            vx: dx * 430.0,
            vy: dy * 430.0
        ))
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

        let solidRects: [CGRect] = scene.nodes.compactMap { n in
            guard n.visible && n.behavior == .solidGround else { return nil }
            let w = n.effectiveWidth
            let h = n.effectiveHeight
            return CGRect(x: n.x - w * 0.5, y: n.y - h * 0.5, width: w, height: h)
        }

        // 1. Update playable characters (gravity, walking, slope/platform landing)
        for i in runtimeChars.indices {
            var ch = runtimeChars[i]
            if ch.recoil > 0 { ch.recoil = max(0, ch.recoil - dt * 4.5) }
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

            if ch.vy >= 0 {
                for rect in solidRects {
                    if ch.x >= Double(rect.minX) - 6 && ch.x <= Double(rect.maxX) + 6 {
                        let top = Double(rect.minY)
                        if prevY <= top + 12 && nextY >= top {
                            ch.y = top
                            ch.vy = 0
                            landed = true
                            break
                        }
                    }
                }
            }
            if !landed {
                ch.y = nextY
            }
            ch.grounded = landed

            // Respawn if falling out of world bottom
            if ch.y > Double(scene.worldHeight) + 120 {
                if let orig = scene.nodes.first(where: { $0.id == ch.nodeId }) {
                    ch.x = orig.x
                    ch.y = orig.y
                    ch.vy = 0
                }
            }
            runtimeChars[i] = ch
        }

        // Smooth camera follow active character in Play Mode
        if activePlayCharIndex < runtimeChars.count {
            let active = runtimeChars[activePlayCharIndex]
            let lerp = min(1.0, dt * 6.0)
            camX += (active.x - camX) * lerp
            camY += ((active.y - 26.0) - camY) * lerp
        }

        // 2. Update projectiles & collisions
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
                for rect in solidRects {
                    if rect.contains(pt) {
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

        // 3. Particles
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
