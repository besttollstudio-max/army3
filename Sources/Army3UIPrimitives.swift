import SwiftUI
import UIKit

/// Khung 9 mảnh chuẩn 100% Mobi Army 3 ($Sij::$wzo): popup00..popup07.png + nền giữa #009de0.
struct ArmyNineSlicePopup: View {
    let cornerSize: CGFloat

    private static let centerBlue = Color(red: 0.0 / 255.0, green: 157.0 / 255.0, blue: 224.0 / 255.0)

    var body: some View {
        Canvas { context, size in
            let store = Army3AssetStore.shared
            let w = size.width
            let h = size.height
            let c = min(cornerSize, min(w, h) * 0.48)
            let midW = max(0.0, w - c * 2.0)
            let midH = max(0.0, h - c * 2.0)

            // Center fill (#009de0 đúng như ldc.i4 40416 trong $Sij::$wzo)
            context.fill(
                Path(CGRect(x: c - 0.5, y: c - 0.5, width: midW + 1.0, height: midH + 1.0)),
                with: .color(Self.centerBlue)
            )

            // Top edge (popup01) & Bottom edge (popup06)
            if midW > 0.0 {
                if let top = store.uiImage(named: "popup01.png") {
                    context.draw(context.resolve(Image(uiImage: top)), in: CGRect(x: c - 0.5, y: 0.0, width: midW + 1.0, height: c))
                }
                if let bot = store.uiImage(named: "popup06.png") {
                    context.draw(context.resolve(Image(uiImage: bot)), in: CGRect(x: c - 0.5, y: h - c, width: midW + 1.0, height: c))
                }
            }

            // Left edge (popup03) & Right edge (popup04)
            if midH > 0.0 {
                if let left = store.uiImage(named: "popup03.png") {
                    context.draw(context.resolve(Image(uiImage: left)), in: CGRect(x: 0.0, y: c - 0.5, width: c, height: midH + 1.0))
                }
                if let right = store.uiImage(named: "popup04.png") {
                    context.draw(context.resolve(Image(uiImage: right)), in: CGRect(x: w - c, y: c - 0.5, width: c, height: midH + 1.0))
                }
            }

            // 4 Corners: popup00 (TL), popup02 (TR), popup07 (BL), popup05 (BR)
            if let tl = store.uiImage(named: "popup00.png") {
                context.draw(context.resolve(Image(uiImage: tl)), in: CGRect(x: 0.0, y: 0.0, width: c, height: c))
            }
            if let tr = store.uiImage(named: "popup02.png") {
                context.draw(context.resolve(Image(uiImage: tr)), in: CGRect(x: w - c, y: 0.0, width: c, height: c))
            }
            if let bl = store.uiImage(named: "popup07.png") {
                context.draw(context.resolve(Image(uiImage: bl)), in: CGRect(x: 0.0, y: h - c, width: c, height: c))
            }
            if let br = store.uiImage(named: "popup05.png") {
                context.draw(context.resolve(Image(uiImage: br)), in: CGRect(x: w - c, y: h - c, width: c, height: c))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Nút 3 mảnh chuẩn 100% Mobi Army 3 ($YUE::$dnl): btn0left/mid/right (vàng) & btn1left/mid/right (cam).
struct ArmyThreeSliceButtonBg: View {
    let isHighlighted: Bool

    var body: some View {
        Canvas { context, size in
            let store = Army3AssetStore.shared
            let prefix = isHighlighted ? "btn1" : "btn0"
            let w = size.width
            let h = size.height
            // Gốc 40x96 -> tỷ lệ capW = h * (40/96)
            let capW = min(h * (40.0 / 96.0), w * 0.45)
            let midW = max(0.0, w - capW * 2.0)

            if midW > 0.0, let mid = store.uiImage(named: "\(prefix)mid.png") {
                context.draw(
                    context.resolve(Image(uiImage: mid)),
                    in: CGRect(x: capW - 0.8, y: 0.0, width: midW + 1.6, height: h)
                )
            }
            if let left = store.uiImage(named: "\(prefix)left.png") {
                context.draw(
                    context.resolve(Image(uiImage: left)),
                    in: CGRect(x: 0.0, y: 0.0, width: capW, height: h)
                )
            }
            if let right = store.uiImage(named: "\(prefix)right.png") {
                context.draw(
                    context.resolve(Image(uiImage: right)),
                    in: CGRect(x: w - capW, y: 0.0, width: capW, height: h)
                )
            }
        }
        .allowsHitTesting(false)
    }
}

/// Nút tùy chọn gốc trong CreateCharScr (Tóc / Đồ / Súng) dùng thẳng ảnh btn0/btn1.
struct ArmyOriginalOptionButton: View {
    let title: String
    let isSelected: Bool
    let height: CGFloat
    let fontSize: CGFloat
    let onTap: () -> Void

    @State private var isTouching: Bool = false

    private var lit: Bool { isTouching || isSelected }

    var body: some View {
        ZStack {
            ArmyThreeSliceButtonBg(isHighlighted: lit)

            Text(title)
                .font(.system(size: fontSize, weight: .heavy, design: .rounded))
                .foregroundColor(Color.white)
                .shadow(color: Color.black.opacity(0.85), radius: 0.8, x: 0.0, y: 1.0)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
                .padding(.horizontal, 6.0)
        }
        .frame(height: height)
        .scaleEffect(isTouching ? 0.96 : 1.0)
        .animation(.easeOut(duration: 0.09), value: isTouching)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { _ in
                    if !isTouching { isTouching = true }
                }
                .onEnded { value in
                    isTouching = false
                    if abs(value.translation.width) < 38.0 && abs(value.translation.height) < 38.0 {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onTap()
                    }
                }
        )
    }
}

/// Nút Bắt đầu gốc dùng ảnh 3 mảnh btn0 / btn1.
struct ArmyOriginalCommandButton: View {
    let title: String
    let width: CGFloat
    let height: CGFloat
    let fontSize: CGFloat
    let onTap: () -> Void

    @State private var isTouching: Bool = false

    var body: some View {
        ZStack {
            ArmyThreeSliceButtonBg(isHighlighted: isTouching)

            Text(title)
                .font(.system(size: fontSize, weight: .heavy, design: .rounded))
                .foregroundColor(Color.white)
                .shadow(color: Color.black.opacity(0.85), radius: 0.8, x: 0.0, y: 1.0)
        }
        .frame(width: width, height: height)
        .scaleEffect(isTouching ? 0.95 : 1.0)
        .animation(.easeOut(duration: 0.09), value: isTouching)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { _ in
                    if !isTouching { isTouching = true }
                }
                .onEnded { value in
                    isTouching = false
                    if abs(value.translation.width) < 42.0 && abs(value.translation.height) < 42.0 {
                        let impact = UIImpactFeedbackGenerator(style: .medium)
                        impact.impactOccurred()
                        onTap()
                    }
                }
        )
    }
}

/// Ô nhập tên nhân vật gốc ($fhd::$eau): dùng đúng ảnh tf0.png (chưa focus) và tf1.png (đang gõ) cắt 3 phần chuẩn 29×25 x1.
struct ArmyOriginalTextFieldBg: View {
    let isFocused: Bool

    var body: some View {
        Canvas { context, size in
            let store = Army3AssetStore.shared
            guard let ui = store.uiImage(named: isFocused ? "tf1.png" : "tf0.png"),
                  let cg = ui.cgImage else { return }

            // tf0/tf1 có kích thước 465x100 (gồm 4 đoạn 116x100: trái=0, giữa=116, giữa2=232, phải=348)
            let segW = cg.width / 4
            let segH = cg.height
            let w = size.width
            let h = size.height
            let capW = min(h * (CGFloat(segW) / CGFloat(segH)), w * 0.36)
            let midW = max(0.0, w - capW * 2.0)

            if let midCg = cg.cropping(to: CGRect(x: segW, y: 0, width: segW, height: segH)), midW > 0.0 {
                let midUi = UIImage(cgImage: midCg, scale: 1.0, orientation: .up)
                context.draw(context.resolve(Image(uiImage: midUi)), in: CGRect(x: capW - 1.0, y: 0.0, width: midW + 2.0, height: h))
            }
            if let leftCg = cg.cropping(to: CGRect(x: 0, y: 0, width: segW, height: segH)) {
                let leftUi = UIImage(cgImage: leftCg, scale: 1.0, orientation: .up)
                context.draw(context.resolve(Image(uiImage: leftUi)), in: CGRect(x: 0.0, y: 0.0, width: capW, height: h))
            }
            if let rightCg = cg.cropping(to: CGRect(x: segW * 3, y: 0, width: cg.width - segW * 3, height: segH)) {
                let rightUi = UIImage(cgImage: rightCg, scale: 1.0, orientation: .up)
                context.draw(context.resolve(Image(uiImage: rightUi)), in: CGRect(x: w - capW, y: 0.0, width: capW, height: h))
            }
        }
        .allowsHitTesting(false)
    }
}

/// Nút quay lại gốc dùng thẳng ảnh x4/back.png (136×88).
struct ArmyOriginalBackButton: View {
    let scale: CGFloat
    let onTap: () -> Void

    @State private var isTouching: Bool = false

    var body: some View {
        let w: CGFloat = 46.0 * scale
        let h: CGFloat = 46.0 * (88.0 / 136.0) * scale

        Group {
            if let img = Army3AssetStore.shared.uiImage(named: "back.png") {
                Image(uiImage: img)
                    .resizable()
                    .interpolation(.high)
                    .frame(width: w, height: h)
            } else {
                RoundedRectangle(cornerRadius: 6.0 * scale)
                    .fill(Color.orange)
                    .frame(width: w, height: h)
            }
        }
        .scaleEffect(isTouching ? 0.92 : 1.0)
        .shadow(color: Color.black.opacity(0.38), radius: 2.5 * scale, x: 0.0, y: 1.5 * scale)
        .animation(.easeOut(duration: 0.09), value: isTouching)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0.0)
                .onChanged { _ in
                    if !isTouching { isTouching = true }
                }
                .onEnded { value in
                    isTouching = false
                    if abs(value.translation.width) < 38.0 && abs(value.translation.height) < 38.0 {
                        let impact = UIImpactFeedbackGenerator(style: .light)
                        impact.impactOccurred()
                        onTap()
                    }
                }
        )
    }
}
