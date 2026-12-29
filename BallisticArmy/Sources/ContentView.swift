import SwiftUI
import SpriteKit

struct ContentView: View {
    @StateObject private var hud = GameHUDState()
    @State private var scene: BattleScene = {
        let s = BattleScene(size: CGSize(width: 920, height: 430))
        s.scaleMode = .aspectFill
        return s
    }()

    var body: some View {
        ZStack {
            SpriteView(scene: scene)
                .ignoresSafeArea()
                .onAppear {
                    scene.hud = hud
                }

            VStack {
                topBar
                Spacer()
                if hud.showHairPicker {
                    hairPickerBar
                }
                bottomHUD
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 8)

            if let msg = hud.gameOverMessage {
                gameOverOverlay(message: msg)
            }
        }
        .background(Color(red: 12/255, green: 14/255, blue: 18/255))
    }

    private var topBar: some View {
        HStack {
            // Player status
            VStack(alignment: .leading, spacing: 3) {
                Text("PLAYER 1  •  HP \(hud.playerHP)")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(Color(red: 64/255, green: 232/255, blue: 148/255))
                ProgressView(value: Double(hud.stamina))
                    .tint(Color(red: 86/255, green: 214/255, blue: 248/255))
                    .frame(width: 110)
            }
            .padding(8)
            .background(Color(red: 20/255, green: 23/255, blue: 31/255).opacity(0.85))
            .cornerRadius(8)

            Spacer()

            // Wind & Turn
            VStack(spacing: 2) {
                HStack(spacing: 6) {
                    Text("GIÓ:")
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(.gray)
                    Text(windText)
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 248/255, green: 192/255, blue: 64/255))
                }
                Text(hud.statusBanner)
                    .font(.system(size: 10, weight: .semibold, design: .monospaced))
                    .foregroundColor(hud.currentTurn == .player ? Color(red: 86/255, green: 214/255, blue: 248/255) : Color(red: 248/255, green: 82/255, blue: 94/255))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .background(Color(red: 20/255, green: 23/255, blue: 31/255).opacity(0.88))
            .cornerRadius(8)

            Spacer()

            // Hair toggle & Reset
            HStack(spacing: 8) {
                Button {
                    hud.showHairPicker.toggle()
                } label: {
                    Text("TÓC")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(hud.selectedHair.swiftUIColor.opacity(0.85))
                        .foregroundColor(.black)
                        .cornerRadius(7)
                }

                Button {
                    scene.resetMatch()
                } label: {
                    Text("LẠI")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(Color(red: 26/255, green: 30/255, blue: 40/255))
                        .foregroundColor(.white)
                        .cornerRadius(7)
                }
            }
        }
    }

    private var hairPickerBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(HairColorOption.allCases) { option in
                    Button {
                        hud.selectedHair = option
                        scene.updateHairColor(option)
                    } label: {
                        HStack(spacing: 5) {
                            Circle()
                                .fill(option.swiftUIColor)
                                .frame(width: 12, height: 12)
                            Text(option.rawValue)
                                .font(.system(size: 11, weight: .bold, design: .monospaced))
                        }
                        .padding(.horizontal, 10)
                        .padding(.vertical, 6)
                        .background(hud.selectedHair == option ? Color.white.opacity(0.22) : Color(red: 20/255, green: 23/255, blue: 31/255).opacity(0.9))
                        .foregroundColor(.white)
                        .cornerRadius(8)
                    }
                }
            }
            .padding(.horizontal, 6)
        }
        .padding(.bottom, 4)
    }

    private var bottomHUD: some View {
        HStack(alignment: .bottom, spacing: 12) {
            // Left: Move & Angle Controls
            HStack(spacing: 8) {
                HoldButton(title: "◀", onDown: { scene.setMoveDirection(-1) }, onUp: { scene.setMoveDirection(0) })
                HoldButton(title: "▶", onDown: { scene.setMoveDirection(1) }, onUp: { scene.setMoveDirection(0) })

                VStack(spacing: 5) {
                    Button { scene.adjustAngle(delta: 3) } label: {
                        Text("▲")
                            .font(.system(size: 12, weight: .bold))
                            .frame(width: 36, height: 24)
                            .background(Color(red: 26/255, green: 30/255, blue: 40/255))
                            .foregroundColor(.white)
                            .cornerRadius(6)
                    }
                    Text("\(Int(hud.aimAngle))°")
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(Color(red: 86/255, green: 214/255, blue: 248/255))
                    Button { scene.adjustAngle(delta: -3) } label: {
                        Text("▼")
                            .font(.system(size: 12, weight: .bold))
                            .frame(width: 36, height: 24)
                            .background(Color(red: 26/255, green: 30/255, blue: 40/255))
                            .foregroundColor(.white)
                            .cornerRadius(6)
                    }
                }
            }

            // Center: Power Bar
            VStack(spacing: 4) {
                Text("LỰC BẮN: \(Int(hud.power * 100))%")
                    .font(.system(size: 11, weight: .bold, design: .monospaced))
                    .foregroundColor(.white)
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color(red: 20/255, green: 23/255, blue: 31/255))
                        RoundedRectangle(cornerRadius: 6)
                            .fill(LinearGradient(
                                colors: [Color(red: 248/255, green: 192/255, blue: 64/255), Color(red: 248/255, green: 82/255, blue: 94/255)],
                                startPoint: .leading,
                                endPoint: .trailing
                            ))
                            .frame(width: geo.size.width * hud.power)
                    }
                }
                .frame(height: 16)
            }
            .frame(maxWidth: 240)

            Spacer()

            // Right: Skills + FIRE Button
            HStack(spacing: 8) {
                skillButton(title: "x2", skill: .doubleShot)
                skillButton(title: "+50%", skill: .powerBoost)
                skillButton(title: "BAY", skill: .teleportPlane)

                Text("BẮN")
                    .font(.system(size: 15, weight: .black, design: .monospaced))
                    .foregroundColor(.white)
                    .frame(width: 68, height: 54)
                    .background(hud.isCharging ? Color(red: 248/255, green: 192/255, blue: 64/255) : Color(red: 248/255, green: 82/255, blue: 94/255))
                    .cornerRadius(14)
                    .gesture(
                        DragGesture(minimumDistance: 0)
                            .onChanged { _ in
                                if !hud.isCharging { scene.beginCharge() }
                            }
                            .onEnded { _ in
                                scene.releaseFire()
                            }
                    )
            }
        }
    }

    private func skillButton(title: String, skill: ActiveSkill) -> some View {
        let selected = hud.activeSkill == skill
        return Button {
            hud.activeSkill = selected ? .none : skill
        } label: {
            Text(title)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .frame(width: 44, height: 40)
                .background(selected ? Color(red: 86/255, green: 214/255, blue: 248/255) : Color(red: 20/255, green: 23/255, blue: 31/255).opacity(0.9))
                .foregroundColor(selected ? .black : .white)
                .cornerRadius(10)
        }
    }

    private func gameOverOverlay(message: String) -> some View {
        VStack(spacing: 14) {
            Text(message)
                .font(.system(size: 26, weight: .black, design: .monospaced))
                .foregroundColor(Color(red: 248/255, green: 192/255, blue: 64/255))
            Button {
                scene.resetMatch()
            } label: {
                Text("CHƠI LẠI")
                    .font(.system(size: 14, weight: .bold, design: .monospaced))
                    .padding(.horizontal, 24)
                    .padding(.vertical, 10)
                    .background(Color(red: 64/255, green: 232/255, blue: 148/255))
                    .foregroundColor(.black)
                    .cornerRadius(10)
            }
        }
        .padding(24)
        .background(Color(red: 12/255, green: 14/255, blue: 18/255).opacity(0.92))
        .cornerRadius(16)
    }

    private var windText: String {
        if hud.wind == 0 { return "0 m/s" }
        return hud.wind > 0 ? "→ \(Int(abs(hud.wind))) m/s" : "← \(Int(abs(hud.wind))) m/s"
    }
}

struct HoldButton: View {
    let title: String
    let onDown: () -> Void
    let onUp: () -> Void
    @State private var pressed = false

    var body: some View {
        Text(title)
            .font(.system(size: 16, weight: .bold))
            .foregroundColor(.white)
            .frame(width: 44, height: 44)
            .background(pressed ? Color(red: 86/255, green: 214/255, blue: 248/255) : Color(red: 26/255, green: 30/255, blue: 40/255))
            .cornerRadius(10)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !pressed {
                            pressed = true
                            onDown()
                        }
                    }
                    .onEnded { _ in
                        pressed = false
                        onUp()
                    }
            )
    }
}
