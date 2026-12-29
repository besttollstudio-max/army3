import SwiftUI
import UIKit

/// Màn Sảnh Nền Gạch sạch chuẩn tỷ lệ & tốc độ chạy của Mobi Army 3:
/// - Hậu cảnh: chính tấm TwilightCityBase + TwilightCityEffectsCanvas gốc của bạn (cuộn parallax nhẹ)
/// - Mặt sàn: lưới gạch vuông 1:1 xanh đen đậm 4 hàng + dải viền sáng xanh-bạc ở đúng 70% chiều cao màn hình
/// - Nhân vật: đúng bộ pixel 6 khe của bạn ở tỷ lệ 0.31 (~1.48 ô gạch), tốc độ chạy 330 pt/s, xung quanh sạch thoáng
struct BrickLobbyView: View {
    let playerName: String
    let loadout: ArmyCharacterLoadout
    let onExitToSelect: () -> Void

    @StateObject private var engine: BrickLobbyEngine

    init(playerName: String, loadout: ArmyCharacterLoadout, onExitToSelect: @escaping () -> Void) {
        self.playerName = playerName
        self.loadout = loadout
        self.onExitToSelect = onExitToSelect
        _engine = StateObject(wrappedValue: BrickLobbyEngine(playerName: playerName, loadout: loadout))
    }

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let s = max(size.height / BrickLobbyEngine.virtualHeight, 0.01)
            let uiScale = min(max(s, 0.78), 1.32)
            let visibleW = size.width / s
            let halfW = visibleW * 0.5
            let maxCamX = max(halfW, BrickLobbyEngine.worldWidth - halfW)
            let clampedCamX = min(max(engine.cameraX, halfW), maxCamX)
            let viewMinX = clampedCamX - halfW
            let camFrac: CGFloat = (maxCamX > halfW)
                ? ((clampedCamX - halfW) / (maxCamX - halfW))
                : 0.5

            // Tính khung vẽ TwilightCityBase có dư biên ngang để cuộn parallax mượt không hở viền,
            // căn chân hàng đèn đường (ny ≈ 0.76) khớp sát trên mép sàn gạch (70% H)
            let bgRect = computeCityParallaxRect(viewSize: size, cameraProgress: camFrac)
            let floorScreenY = size.height * BrickLobbyEngine.floorTopRatio

            let leadPad = max(proxy.safeAreaInsets.leading + 10.0, 28.0 * uiScale)
            let trailPad = max(proxy.safeAreaInsets.trailing + 10.0, 28.0 * uiScale)
            let bottomPad = max(proxy.safeAreaInsets.bottom + 8.0, 18.0 * uiScale)

            ZStack {
                // 1. Nền thành phố gốc TwilightCityBase + hiệu ứng sống động (sao, mây, khinh khí cầu, đèn)
                ZStack {
                    Image("TwilightCityBase")
                        .resizable()
                        .frame(width: bgRect.width, height: bgRect.height)
                        .position(x: bgRect.midX, y: bgRect.midY)

                    TwilightCityEffectsCanvas(overrideRect: bgRect, showHighwayCars: false)
                }
                .frame(width: size.width, height: floorScreenY + 4.0)
                .clipped()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
                .allowsHitTesting(false)

                // 2. Nền gạch vuông phẳng (30% dưới) + Bụi bước chân + Nhân vật pixel thật + Tên trên đầu
                BrickFloorAndPlayerCanvas(
                    engine: engine,
                    viewMinX: viewMinX,
                    worldScale: s
                )
                .allowsHitTesting(false)

                // 3. Thanh trên cùng tối giản: Nút quay lại (trái) + 60 FPS (giữa)
                VStack {
                    ZStack {
                        HStack {
                            Button(action: {
                                let impact = UIImpactFeedbackGenerator(style: .light)
                                impact.impactOccurred()
                                onExitToSelect()
                            }) {
                                RetroBackArrowIcon(scale: uiScale)
                            }
                            .buttonStyle(ArmyBackButtonStyle(scale: uiScale))
                            Spacer()
                        }
                        .padding(.leading, max(proxy.safeAreaInsets.leading + 10.0, 44.0 * uiScale))

                        Text("60 FPS")
                            .font(.system(size: 9.5 * uiScale, weight: .bold, design: .monospaced))
                            .foregroundColor(Color.white.opacity(0.92))
                            .shadow(color: Color.black.opacity(0.75), radius: 2.0, x: 0.0, y: 1.0)
                            .allowsHitTesting(false)
                    }
                    .padding(.top, 10.0 * uiScale)

                    Spacer()
                }

                // 4. Nút điều khiển chuẩn Army 3 nằm gọn trên nền gạch tối:
                //    Trái: 2 mũi tên vàng cam Trái/Phải | Phải: 1 nút tròn vàng cam (quét 7 góc ngắm)
                VStack {
                    Spacer()
                    HStack(alignment: .center) {
                        ArmyBrickDirectionButtons(scale: uiScale) { dir in
                            engine.inputMoveDir = dir
                        }

                        Spacer()

                        ArmyBrickRoundActionButton(scale: uiScale) {
                            engine.triggerAimSweep()
                        }
                    }
                    .padding(.leading, leadPad)
                    .padding(.trailing, trailPad)
                    .padding(.bottom, bottomPad)
                }
            }
            .frame(width: size.width, height: size.height)
        }
        .ignoresSafeArea(.all)
        .onAppear {
            engine.start()
        }
        .onDisappear {
            engine.stop()
        }
    }

    private func computeCityParallaxRect(viewSize: CGSize, cameraProgress: CGFloat) -> CGRect {
        let aspect = TwilightCityLayout.imageAspect
        // Đủ rộng để cuộn parallax mượt 16% chiều ngang màn hình mà không lộ cạnh
        let baseW = max(viewSize.width * 1.18, viewSize.height * aspect * 1.08)
        let baseH = baseW / aspect
        let panSpan = max(0.0, baseW - viewSize.width)
        let originX = -cameraProgress * panSpan
        // Đặt đáy hàng đèn đường (ny ≈ 0.76) khớp ngay trên đường viền sàn gạch (0.70 * H)
        let floorY = viewSize.height * BrickLobbyEngine.floorTopRatio
        let originY = min(0.0, floorY - baseH * 0.76)
        return CGRect(x: originX, y: originY, width: baseW, height: baseH)
    }
}

// MARK: - Canvas Nền Gạch Vuông + Nhân Vật Pixel
private struct BrickFloorAndPlayerCanvas: View {
    @ObservedObject var engine: BrickLobbyEngine
    let viewMinX: CGFloat
    let worldScale: CGFloat

    var body: some View {
        let _ = engine.frameTick

        Canvas { context, size in
            let visibleW = size.width / max(worldScale, 0.01)
            let floorY = BrickLobbyEngine.floorTopY
            let vh = BrickLobbyEngine.virtualHeight

            context.drawLayer { world in
                world.scaleBy(x: worldScale, y: worldScale)

                // 1. Nền gạch vuông 1:1 xanh đen đậm (chiếm trọn 30% dưới, cuộn đúng 1.0x)
                drawSquareBrickFloor(in: &world, visibleW: visibleW, viewMinX: viewMinX, floorY: floorY, totalH: vh)

                // 2. Lớp bụi chân + nhân vật theo tọa độ thế giới
                world.drawLayer { scene in
                    scene.translateBy(x: -viewMinX, y: 0.0)

                    for p in engine.dust {
                        let r = p.radius
                        scene.fill(
                            Path(ellipseIn: CGRect(x: p.x - r, y: p.y - r, width: r * 2.0, height: r * 2.0)),
                            with: .color(Color(red: 205.0 / 255.0, green: 215.0 / 255.0, blue: 230.0 / 255.0).opacity(p.opacity))
                        )
                    }

                    // Chân nhân vật đứng đúng trên dải viền mặt sàn
                    let footY = floorY + 1.5
                    ArmyCharacterRenderer.draw(
                        in: &scene,
                        poseId: engine.currentPoseId,
                        loadout: engine.loadout,
                        footX: engine.playerX,
                        footY: footY,
                        groundY: footY,
                        scale: BrickLobbyEngine.characterScale,
                        facingRight: engine.facingRight,
                        showGroundShadow: true
                    )

                    // Tên nhân vật màu xanh cyan đậm nét ngay trên đầu (khớp phong cách sảnh gốc)
                    drawPlayerNameAboveHead(
                        in: &scene,
                        name: engine.playerName,
                        x: engine.playerX,
                        y: footY - 52.0
                    )
                }
            }
        }
    }

    private func drawSquareBrickFloor(
        in context: inout GraphicsContext,
        visibleW: CGFloat,
        viewMinX: CGFloat,
        floorY: CGFloat,
        totalH: CGFloat
    ) {
        let trimH: CGFloat = 5.5
        let gridTopY = floorY + trimH
        let floorH = max(1.0, totalH - gridTopY + 12.0)

        // Nền tối lót dưới gạch
        context.fill(
            Path(CGRect(x: 0.0, y: gridTopY, width: visibleW, height: floorH)),
            with: .color(Color(red: 18.0 / 255.0, green: 23.0 / 255.0, blue: 40.0 / 255.0))
        )

        // Lưới gạch vuông 1:1 chuẩn bản gốc (4 hàng dọc)
        let tile = BrickLobbyEngine.brickTileSize
        let startCol = Int(floor(viewMinX / tile)) - 1
        let endCol = Int(ceil((viewMinX + visibleW) / tile)) + 1
        let rowCount = Int(ceil(floorH / tile)) + 1

        let groutColor = Color(red: 49.0 / 255.0, green: 58.0 / 255.0, blue: 86.0 / 255.0)
        let topBevelColor = Color(red: 56.0 / 255.0, green: 68.0 / 255.0, blue: 100.0 / 255.0).opacity(0.60)
        let bottomShadeColor = Color(red: 13.0 / 255.0, green: 18.0 / 255.0, blue: 34.0 / 255.0).opacity(0.75)

        for row in 0..<rowCount {
            let ty = gridTopY + CGFloat(row) * tile
            let depthFactor = Double(row) * 0.06
            let topCol = Color(
                red: max(0.0, (37.0 / 255.0) - depthFactor * 0.08),
                green: max(0.0, (46.0 / 255.0) - depthFactor * 0.09),
                blue: max(0.0, (72.0 / 255.0) - depthFactor * 0.11)
            )
            let botCol = Color(
                red: max(0.0, (25.0 / 255.0) - depthFactor * 0.07),
                green: max(0.0, (31.0 / 255.0) - depthFactor * 0.08),
                blue: max(0.0, (51.0 / 255.0) - depthFactor * 0.10)
            )
            let tileGrad = Gradient(colors: [topCol, botCol])

            for col in startCol...endCol {
                let tx = CGFloat(col) * tile - viewMinX
                let tileRect = CGRect(x: tx, y: ty, width: tile, height: tile)
                let innerRect = tileRect.insetBy(dx: 0.9, dy: 0.9)

                context.fill(
                    Path(roundedRect: innerRect, cornerRadius: 1.4),
                    with: .linearGradient(
                        tileGrad,
                        startPoint: CGPoint(x: innerRect.minX, y: innerRect.minY),
                        endPoint: CGPoint(x: innerRect.minX, y: innerRect.maxY)
                    )
                )

                // Mép sáng nhẹ trên & trái từng viên gạch tạo chiều sâu 2D sắc nét
                var hi = Path()
                hi.move(to: CGPoint(x: innerRect.minX + 1.0, y: innerRect.maxY - 1.0))
                hi.addLine(to: CGPoint(x: innerRect.minX + 1.0, y: innerRect.minY + 1.0))
                hi.addLine(to: CGPoint(x: innerRect.maxX - 1.0, y: innerRect.minY + 1.0))
                context.stroke(hi, with: .color(topBevelColor), lineWidth: 0.9)

                // Mép tối dưới & phải
                var sh = Path()
                sh.move(to: CGPoint(x: innerRect.minX + 1.0, y: innerRect.maxY - 0.8))
                sh.addLine(to: CGPoint(x: innerRect.maxX - 0.8, y: innerRect.maxY - 0.8))
                sh.addLine(to: CGPoint(x: innerRect.maxX - 0.8, y: innerRect.minY + 1.0))
                context.stroke(sh, with: .color(bottomShadeColor), lineWidth: 1.0)

                // Đường ron chia ô vuông
                context.stroke(Path(tileRect), with: .color(groutColor), lineWidth: 1.0)
            }
        }

        // Dải viền mặt sàn kim loại xanh-bạc trên cùng (đúng như ảnh gốc Army 3)
        context.fill(
            Path(CGRect(x: 0.0, y: floorY - 1.0, width: visibleW, height: 1.2)),
            with: .color(Color(red: 24.0 / 255.0, green: 34.0 / 255.0, blue: 56.0 / 255.0))
        )
        let trimGrad = Gradient(stops: [
            .init(color: Color(red: 162.0 / 255.0, green: 196.0 / 255.0, blue: 224.0 / 255.0), location: 0.0),
            .init(color: Color(red: 122.0 / 255.0, green: 158.0 / 255.0, blue: 190.0 / 255.0), location: 0.55),
            .init(color: Color(red: 70.0 / 255.0, green: 102.0 / 255.0, blue: 136.0 / 255.0), location: 1.0)
        ])
        context.fill(
            Path(CGRect(x: 0.0, y: floorY, width: visibleW, height: trimH - 1.0)),
            with: .linearGradient(trimGrad, startPoint: CGPoint(x: 0, y: floorY), endPoint: CGPoint(x: 0, y: floorY + trimH - 1.0))
        )
        context.fill(
            Path(CGRect(x: 0.0, y: floorY + trimH - 1.2, width: visibleW, height: 1.6)),
            with: .color(Color(red: 12.0 / 255.0, green: 18.0 / 255.0, blue: 36.0 / 255.0))
        )
    }

    private func drawPlayerNameAboveHead(in context: inout GraphicsContext, name: String, x: CGFloat, y: CGFloat) {
        let shadowTxt = context.resolve(
            Text(name)
                .font(.system(size: 9.8, weight: .heavy, design: .rounded))
                .foregroundColor(Color(red: 10.0 / 255.0, green: 16.0 / 255.0, blue: 28.0 / 255.0))
        )
        let offsets: [CGFloat] = [-1.0, 1.0, 0.0]
        for ox in offsets {
            for oy in offsets {
                if ox == 0.0 && oy == 0.0 { continue }
                context.draw(shadowTxt, at: CGPoint(x: x + ox, y: y + oy), anchor: .center)
            }
        }
        let mainTxt = context.resolve(
            Text(name)
                .font(.system(size: 9.8, weight: .heavy, design: .rounded))
                .foregroundColor(Color(red: 92.0 / 255.0, green: 232.0 / 255.0, blue: 255.0 / 255.0))
        )
        context.draw(mainTxt, at: CGPoint(x: x, y: y), anchor: .center)
    }
}

// MARK: - 2 Nút Mũi Tên Trái / Phải Bo Tròn Vàng Cam (Khớp Bản Gốc Army 3)
private struct RoundedTriangleShape: Shape {
    let pointsRight: Bool

    func path(in rect: CGRect) -> Path {
        let w = rect.width
        let h = rect.height
        let r = min(w, h) * 0.22
        let p1: CGPoint
        let p2: CGPoint
        let p3: CGPoint

        if pointsRight {
            p1 = CGPoint(x: rect.minX + w * 0.14, y: rect.minY + h * 0.10)
            p2 = CGPoint(x: rect.maxX - w * 0.10, y: rect.midY)
            p3 = CGPoint(x: rect.minX + w * 0.14, y: rect.maxY - h * 0.10)
        } else {
            p1 = CGPoint(x: rect.maxX - w * 0.14, y: rect.minY + h * 0.10)
            p2 = CGPoint(x: rect.minX + w * 0.10, y: rect.midY)
            p3 = CGPoint(x: rect.maxX - w * 0.14, y: rect.maxY - h * 0.10)
        }

        var path = Path()
        let mid12 = CGPoint(x: (p1.x + p2.x) * 0.5, y: (p1.y + p2.y) * 0.5)
        path.move(to: mid12)
        path.addArc(tangent1End: p2, tangent2End: p3, radius: r)
        path.addArc(tangent1End: p3, tangent2End: p1, radius: r)
        path.addArc(tangent1End: p1, tangent2End: p2, radius: r)
        path.closeSubpath()
        return path
    }
}

private struct ArmyBrickDirectionButtons: View {
    let scale: CGFloat
    let onDirChanged: (Int) -> Void

    @State private var activeDir: Int = 0

    var body: some View {
        let btnW: CGFloat = 44.0 * scale
        let btnH: CGFloat = 48.0 * scale
        let gap: CGFloat = 18.0 * scale
        let totalW = btnW * 2.0 + gap

        HStack(spacing: gap) {
            arrowButton(pointsRight: false, isLit: activeDir == -1, w: btnW, h: btnH)
            arrowButton(pointsRight: true, isLit: activeDir == 1, w: btnW, h: btnH)
        }
        .frame(width: totalW, height: btnH)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { val in
                    let newDir = val.location.x < (totalW * 0.5) ? -1 : 1
                    if newDir != activeDir {
                        activeDir = newDir
                        onDirChanged(newDir)
                    }
                }
                .onEnded { _ in
                    activeDir = 0
                    onDirChanged(0)
                }
        )
    }

    private func arrowButton(pointsRight: Bool, isLit: Bool, w: CGFloat, h: CGFloat) -> some View {
        let shape = RoundedTriangleShape(pointsRight: pointsRight)
        return ZStack {
            shape
                .fill(
                    LinearGradient(
                        colors: isLit
                            ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedBottom]
                            : [Color(red: 255.0 / 255.0, green: 204.0 / 255.0, blue: 54.0 / 255.0),
                               Color(red: 242.0 / 255.0, green: 148.0 / 255.0, blue: 24.0 / 255.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
            shape
                .stroke(
                    isLit ? ArmyUIPalette.orangeBtnBorder : Color(red: 120.0 / 255.0, green: 62.0 / 255.0, blue: 10.0 / 255.0),
                    lineWidth: 2.2 * scale
                )
        }
        .frame(width: w, height: h)
        .scaleEffect(isLit ? 0.92 : 1.0)
        .shadow(color: Color.black.opacity(0.45), radius: 3.5 * scale, x: 0.0, y: 2.0 * scale)
        .animation(.easeOut(duration: 0.08), value: isLit)
    }
}

// MARK: - Nút Tròn Vàng Cam Góc Dưới Phải (Bấm Quét 7 Góc Ngắm)
private struct ArmyBrickRoundActionButton: View {
    let scale: CGFloat
    let onTap: () -> Void

    @State private var isPressed: Bool = false

    var body: some View {
        let d: CGFloat = 46.0 * scale

        ZStack {
            Circle()
                .fill(
                    LinearGradient(
                        colors: isPressed
                            ? [ArmyUIPalette.orangePressedTop, ArmyUIPalette.orangePressedBottom]
                            : [Color(red: 255.0 / 255.0, green: 204.0 / 255.0, blue: 54.0 / 255.0),
                               Color(red: 242.0 / 255.0, green: 148.0 / 255.0, blue: 24.0 / 255.0)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )

            Circle()
                .stroke(
                    Color(red: 255.0 / 255.0, green: 228.0 / 255.0, blue: 120.0 / 255.0).opacity(isPressed ? 0.35 : 0.85),
                    lineWidth: 2.0 * scale
                )
                .padding(3.5 * scale)

            Circle()
                .stroke(
                    isPressed ? ArmyUIPalette.orangeBtnBorder : Color(red: 120.0 / 255.0, green: 62.0 / 255.0, blue: 10.0 / 255.0),
                    lineWidth: 2.2 * scale
                )
        }
        .frame(width: d, height: d)
        .scaleEffect(isPressed ? 0.92 : 1.0)
        .shadow(color: Color.black.opacity(0.45), radius: 3.5 * scale, x: 0.0, y: 2.0 * scale)
        .animation(.easeOut(duration: 0.08), value: isPressed)
        .contentShape(Circle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { _ in
                    if !isPressed {
                        isPressed = true
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onTap()
                    }
                }
                .onEnded { _ in
                    isPressed = false
                }
        )
    }
}
