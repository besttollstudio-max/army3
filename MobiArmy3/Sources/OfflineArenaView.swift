import SwiftUI
import Combine

struct CraterHole: Identifiable {
    let id = UUID()
    let x: CGFloat
    let y: CGFloat
    let radius: CGFloat
}

struct ShellProjectile {
    var x: CGFloat
    var y: CGFloat
    var vx: CGFloat
    var vy: CGFloat
    var fromPlayer: Bool
}

struct OfflineArenaView: View {
    @EnvironmentObject var state: OfflineGameState

    @State private var playerX: CGFloat = 130
    @State private var playerHP: Int = 1000
    @State private var playerMaxHP: Int = 1000
    @State private var botX: CGFloat = 560
    @State private var botHP: Int = 1000
    @State private var botFacingRight: Bool = false

    @State private var isMovingLeft: Bool = false
    @State private var isMovingRight: Bool = false
    @State private var isCharging: Bool = false
    @State private var power: CGFloat = 0.0
    @State private var wind: CGFloat = 1.2
    @State private var isPlayerTurn: Bool = true
    @State private var tick: Int = 0
    @State private var playerRecoil: Int = 0
    @State private var botRecoil: Int = 0

    @State private var activeShell: ShellProjectile? = nil
    @State private var craters: [CraterHole] = []
    @State private var explosionPos: CGPoint? = nil
    @State private var explosionTicks: Int = 0
    @State private var statusBanner: String = "Lượt của bạn"

    private let timer = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let baseGroundY = h * 0.72
            let pY = terrainY(at: playerX, baseY: baseGroundY)
            let bY = terrainY(at: botX, baseY: baseGroundY)
            let isRunning = isMovingLeft || isMovingRight
            let pFrame: Int = {
                if isRunning { return OfflineGameState.runFrames[(tick / 3) % 5] }
                if playerRecoil > 0 { return OfflineGameState.recoilFrames[state.aimStep] }
                return OfflineGameState.aimFrames[state.aimStep]
            }()
            let bFrame: Int = botRecoil > 0 ? 25 : ((tick / 12) % 2)

            ZStack {
                // Background
                Image(state.bgNames[state.bgIndex])
                    .resizable()
                    .interpolation(.none)
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()

                // Destructible Terrain Canvas
                Canvas { ctx, size in
                    var groundPath = Path()
                    groundPath.move(to: CGPoint(x: 0, y: size.height))
                    for xStep in stride(from: 0, through: Int(size.width), by: 6) {
                        let gx = CGFloat(xStep)
                        let gy = terrainY(at: gx, baseY: baseGroundY)
                        groundPath.addLine(to: CGPoint(x: gx, y: gy))
                    }
                    groundPath.addLine(to: CGPoint(x: size.width, y: size.height))
                    groundPath.closeSubpath()

                    ctx.fill(groundPath, with: .color(Color(hex: 0x263147)))

                    var topEdge = Path()
                    for xStep in stride(from: 0, through: Int(size.width), by: 6) {
                        let gx = CGFloat(xStep)
                        let gy = terrainY(at: gx, baseY: baseGroundY)
                        if xStep == 0 {
                            topEdge.move(to: CGPoint(x: gx, y: gy))
                        } else {
                            topEdge.addLine(to: CGPoint(x: gx, y: gy))
                        }
                    }
                    ctx.stroke(topEdge, with: .color(Color(hex: 0xCFE4FF)), lineWidth: 4)
                }

                // Aim guide arc for player
                if isPlayerTurn && activeShell == nil && !isRunning {
                    let deg = CGFloat(OfflineGameState.aimAnglesDeg[state.aimStep])
                    let rad = deg * .pi / 180.0
                    let dir: CGFloat = state.facingRight ? 1 : -1
                    Path { path in
                        let start = CGPoint(x: playerX + dir * 16, y: pY - 24)
                        path.move(to: start)
                        path.addLine(to: CGPoint(
                            x: start.x + cos(rad) * 44 * dir,
                            y: start.y - sin(rad) * 44
                        ))
                    }
                    .stroke(ArmyTheme.amber, style: StrokeStyle(lineWidth: 2, dash: [4, 4]))
                }

                // Player Sprite (Feet anchored right on pY!)
                ZStack {
                    AssembledCharacterView(
                        head: state.currentHead,
                        bodyPart: state.currentBody,
                        leg: state.currentLeg,
                        weapon: state.currentWeapon,
                        frameIndex: pFrame,
                        facingRight: state.facingRight,
                        scale: CGFloat(state.spriteScale),
                        showMuzzleFlash: playerRecoil > 0,
                        showRunDust: isRunning
                    )
                    VStack(spacing: 2) {
                        Text(state.playerName.isEmpty ? "Tân Binh" : state.playerName)
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(.white)
                            .shadow(color: .black, radius: 2)
                        hpBar(hp: playerHP, maxHP: playerMaxHP, color: ArmyTheme.green)
                    }
                    .offset(y: -48 * CGFloat(state.spriteScale) * 0.55 - 24)
                }
                .position(x: playerX, y: pY)

                // Bot Sprite (assembled from real Big0..4 parts)
                ZStack {
                    AssembledCharacterView(
                        head: state.heads.count > 1 ? state.heads[1] : state.currentHead,
                        bodyPart: state.bodies.count > 1 ? state.bodies[1] : state.currentBody,
                        leg: state.legs.count > 1 ? state.legs[1] : state.currentLeg,
                        weapon: state.weapons.count > 1 ? state.weapons[1] : state.currentWeapon,
                        frameIndex: bFrame,
                        facingRight: botFacingRight,
                        scale: CGFloat(state.spriteScale),
                        showMuzzleFlash: botRecoil > 0,
                        showRunDust: false
                    )
                    VStack(spacing: 2) {
                        Text("BOT ĐẶC NHIỆM")
                            .font(.system(size: 10, weight: .bold, design: .rounded))
                            .foregroundColor(ArmyTheme.amber)
                            .shadow(color: .black, radius: 2)
                        hpBar(hp: botHP, maxHP: 1000, color: ArmyTheme.red)
                    }
                    .offset(y: -48 * CGFloat(state.spriteScale) * 0.55 - 24)
                }
                .position(x: botX, y: bY)

                // Active projectile
                if let shell = activeShell {
                    Circle()
                        .fill(ArmyTheme.amber)
                        .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                        .frame(width: 10, height: 10)
                        .position(x: shell.x, y: shell.y)
                }

                // Explosion flash
                if let exp = explosionPos, explosionTicks > 0 {
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [.white, ArmyTheme.amber, ArmyTheme.red.opacity(0)],
                                center: .center,
                                startRadius: 2,
                                endRadius: 34
                            )
                        )
                        .frame(width: 68, height: 68)
                        .position(exp)
                }

                // Top HUD
                VStack {
                    HStack {
                        GoldSquareBtn(icon: "arrow.left") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                state.screen = .charSelect
                            }
                        }
                        Spacer()
                        VStack(spacing: 2) {
                            Text(statusBanner)
                                .font(.system(size: 12, weight: .black, design: .rounded))
                                .foregroundColor(.white)
                            Text(String(format: "GIÓ: %@ %.1f · GÓC: %d°", wind >= 0 ? "→" : "←", abs(wind), OfflineGameState.aimAnglesDeg[state.aimStep]))
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(ArmyTheme.cyan)
                        }
                        .padding(.horizontal, 12)
                        .padding(.vertical, 5)
                        .background(ArmyTheme.bgCard.opacity(0.86))
                        .cornerRadius(9)
                        .overlay(RoundedRectangle(cornerRadius: 9).stroke(ArmyTheme.cyan.opacity(0.35), lineWidth: 1))
                        Spacer()
                        GoldSquareBtn(icon: "arrow.clockwise") {
                            resetMatch(width: w)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)

                    Spacer()

                    // Bottom D-Pad + Power Bar + Fire Button
                    HStack(alignment: .bottom, spacing: 14) {
                        // D-Pad
                        VStack(spacing: 4) {
                            GoldSquareBtn(icon: "arrowtriangle.up.fill", size: 36) {
                                state.aimStep = min(6, state.aimStep + 1)
                            }
                            HStack(spacing: 24) {
                                holdMoveBtn(icon: "arrowtriangle.left.fill", held: $isMovingLeft)
                                holdMoveBtn(icon: "arrowtriangle.right.fill", held: $isMovingRight)
                            }
                            GoldSquareBtn(icon: "arrowtriangle.down.fill", size: 36) {
                                state.aimStep = max(0, state.aimStep - 1)
                            }
                        }

                        // Power Bar
                        VStack(spacing: 4) {
                            ZStack(alignment: .leading) {
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(ArmyTheme.bgCard.opacity(0.9))
                                    .frame(height: 16)
                                RoundedRectangle(cornerRadius: 6)
                                    .fill(
                                        LinearGradient(
                                            colors: [ArmyTheme.green, ArmyTheme.amber, ArmyTheme.red],
                                            startPoint: .leading,
                                            endPoint: .trailing
                                        )
                                    )
                                    .frame(width: max(0, min(1, power)) * 180, height: 16)
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(Color.white.opacity(0.35), lineWidth: 1)
                                    .frame(height: 16)
                            }
                            .frame(width: 180)
                            Text("LỰC BẮN: \(Int(power * 100))%")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(.white)
                        }
                        .padding(.bottom, 6)

                        Spacer()

                        // Hold-to-Fire Button
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: isCharging
                                            ? [ArmyTheme.red, Color(hex: 0xB31926)]
                                            : [Color(hex: 0xFFE678), Color(hex: 0xEE7F1B)],
                                        startPoint: .top,
                                        endPoint: .bottom
                                    )
                                )
                            Circle().stroke(ArmyTheme.goldBorder, lineWidth: 3)
                            Text(isCharging ? "THẢ" : "BẮN")
                                .font(.system(size: 15, weight: .black, design: .rounded))
                                .foregroundColor(isCharging ? .white : ArmyTheme.goldText)
                        }
                        .frame(width: 62, height: 62)
                        .shadow(color: .black.opacity(0.4), radius: 4, y: 2)
                        .gesture(
                            DragGesture(minimumDistance: 0)
                                .onChanged { _ in
                                    guard isPlayerTurn && activeShell == nil && playerHP > 0 && botHP > 0 else { return }
                                    if !isCharging {
                                        isCharging = true
                                        power = 0.08
                                    }
                                }
                                .onEnded { _ in
                                    if isCharging {
                                        isCharging = false
                                        firePlayerShot(baseGroundY: baseGroundY)
                                    }
                                }
                        )
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 12)
                }
            }
            .onAppear {
                playerMaxHP = 1000 + state.bonusHP
                playerHP = playerMaxHP
                botX = max(360, w - 140)
            }
            .onReceive(timer) { _ in
                stepPhysics(width: w, height: h, baseGroundY: baseGroundY)
            }
        }
        .ignoresSafeArea()
    }

    private func terrainY(at x: CGFloat, baseY: CGFloat) -> CGFloat {
        // Gentle terrain hill + real crater depressions
        let hill = sin(x / 120.0) * 14.0
        var y = baseY + hill
        for c in craters {
            let dx = x - c.x
            if abs(dx) < c.radius {
                let depth = sqrt(max(0, c.radius * c.radius - dx * dx))
                let craterBottom = c.y + depth * 0.78
                if craterBottom > y {
                    y = craterBottom
                }
            }
        }
        return y
    }

    private func firePlayerShot(baseGroundY: CGFloat) {
        let deg = CGFloat(OfflineGameState.aimAnglesDeg[state.aimStep])
        let rad = deg * .pi / 180.0
        let dir: CGFloat = state.facingRight ? 1 : -1
        let speed: CGFloat = 7.0 + power * 14.5
        let pY = terrainY(at: playerX, baseY: baseGroundY)
        activeShell = ShellProjectile(
            x: playerX + dir * 16,
            y: pY - 22,
            vx: cos(rad) * speed * dir,
            vy: -sin(rad) * speed,
            fromPlayer: true
        )
        playerRecoil = 8
        statusBanner = "Đang bắn..."
    }

    private func fireBotShot(baseGroundY: CGFloat) {
        botFacingRight = playerX > botX
        let dir: CGFloat = botFacingRight ? 1 : -1
        let dist = abs(playerX - botX)
        let speed = min(18.5, max(8.5, dist / 28.0 + CGFloat.random(in: -1.2...1.2)))
        let rad: CGFloat = 45.0 * .pi / 180.0
        let bY = terrainY(at: botX, baseY: baseGroundY)
        activeShell = ShellProjectile(
            x: botX + dir * 14,
            y: bY - 22,
            vx: cos(rad) * speed * dir,
            vy: -sin(rad) * speed,
            fromPlayer: false
        )
        botRecoil = 8
        statusBanner = "Bot đang phản công..."
    }

    private func stepPhysics(width: CGFloat, height: CGFloat, baseGroundY: CGFloat) {
        tick = (tick + 1) % 100000
        if playerRecoil > 0 { playerRecoil -= 1 }
        if botRecoil > 0 { botRecoil -= 1 }
        if explosionTicks > 0 { explosionTicks -= 1 }

        if isCharging {
            power = min(1.0, power + 0.025)
        }

        if isPlayerTurn && activeShell == nil && playerHP > 0 && botHP > 0 {
            if isMovingLeft {
                state.facingRight = false
                playerX = max(36, playerX - 3.6)
            } else if isMovingRight {
                state.facingRight = true
                playerX = min(width - 36, playerX + 3.6)
            }
        }

        if var shell = activeShell {
            shell.vx += wind * 0.025
            shell.vy += 0.36
            shell.x += shell.vx
            shell.y += shell.vy

            let groundHere = terrainY(at: shell.x, baseY: baseGroundY)
            let hitBot = shell.fromPlayer && hypot(shell.x - botX, shell.y - (terrainY(at: botX, baseY: baseGroundY) - 18)) < 26
            let hitPlayer = !shell.fromPlayer && hypot(shell.x - playerX, shell.y - (terrainY(at: playerX, baseY: baseGroundY) - 18)) < 26
            let outOfBounds = shell.x < -20 || shell.x > width + 20 || shell.y > height + 20

            if hitBot || hitPlayer || shell.y >= groundHere || outOfBounds {
                if !outOfBounds {
                    let blastRadius: CGFloat = (state.weaponBullets == 1) ? 34 : 24
                    craters.append(CraterHole(x: shell.x, y: min(shell.y, groundHere), radius: blastRadius))
                    explosionPos = CGPoint(x: shell.x, y: min(shell.y, groundHere))
                    explosionTicks = 12

                    let dmgBotDist = hypot(shell.x - botX, shell.y - (terrainY(at: botX, baseY: baseGroundY) - 16))
                    if dmgBotDist < blastRadius + 24 {
                        let dmg = Int(Double(state.weaponDamage * state.weaponBullets) * max(0.35, 1.0 - Double(dmgBotDist / (blastRadius + 30))))
                        botHP = max(0, botHP - dmg)
                    }
                    let dmgPlayerDist = hypot(shell.x - playerX, shell.y - (terrainY(at: playerX, baseY: baseGroundY) - 16))
                    if dmgPlayerDist < blastRadius + 24 && !shell.fromPlayer {
                        let raw = max(60, 190 - state.bonusArmor)
                        playerHP = max(0, playerHP - raw)
                    }
                }
                activeShell = nil
                power = 0

                if botHP <= 0 {
                    statusBanner = "CHIẾN THẮNG! (Bấm ↻ chơi lại)"
                } else if playerHP <= 0 {
                    statusBanner = "THẤT BẠI! (Bấm ↻ chơi lại)"
                } else if shell.fromPlayer {
                    isPlayerTurn = false
                    wind = CGFloat.random(in: -3.0...3.0)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.7) {
                        if !isPlayerTurn && botHP > 0 && playerHP > 0 {
                            fireBotShot(baseGroundY: baseGroundY)
                        }
                    }
                } else {
                    isPlayerTurn = true
                    wind = CGFloat.random(in: -3.0...3.0)
                    statusBanner = "Lượt của bạn"
                }
            } else {
                activeShell = shell
            }
        }
    }

    private func resetMatch(width: CGFloat) {
        craters.removeAll()
        activeShell = nil
        playerMaxHP = 1000 + state.bonusHP
        playerHP = playerMaxHP
        botHP = 1000
        playerX = 130
        botX = max(360, width - 140)
        isPlayerTurn = true
        power = 0
        wind = CGFloat.random(in: -2.5...2.5)
        statusBanner = "Lượt của bạn"
    }

    private func hpBar(hp: Int, maxHP: Int, color: Color) -> some View {
        let ratio = max(0, min(1, CGFloat(hp) / CGFloat(max(1, maxHP))))
        return ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 3).fill(Color.black.opacity(0.65)).frame(width: 46, height: 6)
            RoundedRectangle(cornerRadius: 3).fill(color).frame(width: 46 * ratio, height: 6)
        }
    }

    private func holdMoveBtn(icon: String, held: Binding<Bool>) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(held.wrappedValue ? ArmyTheme.amber : Color(hex: 0xFFE678))
            RoundedRectangle(cornerRadius: 9)
                .stroke(ArmyTheme.goldBorder, lineWidth: 2)
            Image(systemName: icon)
                .font(.system(size: 16, weight: .black))
                .foregroundColor(ArmyTheme.goldText)
        }
        .frame(width: 40, height: 34)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in if !held.wrappedValue { held.wrappedValue = true } }
                .onEnded { _ in held.wrappedValue = false }
        )
    }
}
