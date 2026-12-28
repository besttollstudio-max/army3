import SwiftUI
import Combine

struct OfflineArenaView: View {
    @EnvironmentObject var state: OfflineGameState
    @State private var playerX: CGFloat = 180
    @State private var isMovingLeft: Bool = false
    @State private var isMovingRight: Bool = false
    @State private var runTick: Int = 0

    private let timer = Timer.publish(every: 1.0 / 30.0, on: .main, in: .common).autoconnect()

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let groundY = h * 0.72
            let isRunning = isMovingLeft || isMovingRight

            ZStack {
                Image(state.bgNames[state.bgIndex])
                    .resizable()
                    .interpolation(.none)
                    .scaledToFill()
                    .frame(width: w, height: h)
                    .clipped()

                // Ground bar
                VStack(spacing: 0) {
                    Spacer()
                    Rectangle()
                        .fill(Color(hex: 0x263147))
                        .overlay(
                            Rectangle().fill(Color(hex: 0xD8E8FF)).frame(height: 6),
                            alignment: .top
                        )
                        .frame(height: h - groundY)
                }

                // Player assembled from real Big0..4 sprites
                VStack(spacing: 2) {
                    Text(state.playerName.isEmpty ? "Tân Binh" : state.playerName)
                        .font(.system(size: 11, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                        .padding(.horizontal, 6)
                        .padding(.vertical, 2)
                        .background(Color.black.opacity(0.5))
                        .cornerRadius(5)

                    AssembledCharacterView(
                        head: state.currentHead,
                        bodyPart: state.currentBody,
                        leg: state.currentLeg,
                        weapon: state.currentWeapon,
                        action: isRunning ? .run : .idle,
                        animTick: runTick / 3,
                        aimIndex: state.aimIndex,
                        facingRight: state.facingRight,
                        scale: CGFloat(state.spriteScale)
                    )
                }
                .position(x: playerX, y: groundY - 38)

                // HUD
                VStack {
                    HStack {
                        GoldSquareBtn(icon: "arrow.left") {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                state.screen = .charSelect
                            }
                        }
                        Spacer()
                        Text("SÂN TẬP OFFLINE · GÓC \(state.aimIndex + 1)/7")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(ArmyTheme.cyan)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(ArmyTheme.bgCard.opacity(0.85))
                            .cornerRadius(8)
                        Spacer()
                        GoldSquareBtn(icon: "slider.horizontal.3", label: "MOD") {
                            state.showModPanel.toggle()
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 10)

                    Spacer()

                    HStack {
                        VStack(spacing: 6) {
                            GoldSquareBtn(icon: "arrowtriangle.up.fill", size: 38) {
                                state.aimIndex = min(6, state.aimIndex + 1)
                            }
                            HStack(spacing: 22) {
                                holdDirBtn(icon: "arrowtriangle.left.fill", held: $isMovingLeft)
                                holdDirBtn(icon: "arrowtriangle.right.fill", held: $isMovingRight)
                            }
                            GoldSquareBtn(icon: "arrowtriangle.down.fill", size: 38) {
                                state.aimIndex = max(0, state.aimIndex - 1)
                            }
                        }
                        Spacer()
                    }
                    .padding(.horizontal, 18)
                    .padding(.bottom, 14)
                }
            }
            .onReceive(timer) { _ in
                runTick = (runTick + 1) % 1000
                if isMovingLeft {
                    state.facingRight = false
                    playerX = max(48, playerX - 6)
                } else if isMovingRight {
                    state.facingRight = true
                    playerX = min(w - 48, playerX + 6)
                }
            }
        }
        .ignoresSafeArea()
    }

    private func holdDirBtn(icon: String, held: Binding<Bool>) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 9)
                .fill(held.wrappedValue ? ArmyTheme.amber : Color(hex: 0xFFE678))
            RoundedRectangle(cornerRadius: 9)
                .stroke(ArmyTheme.goldBorder, lineWidth: 2)
            Image(systemName: icon)
                .font(.system(size: 16, weight: .black))
                .foregroundColor(ArmyTheme.goldText)
        }
        .frame(width: 42, height: 36)
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in if !held.wrappedValue { held.wrappedValue = true } }
                .onEnded { _ in held.wrappedValue = false }
        )
    }
}
