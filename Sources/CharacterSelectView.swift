import SwiftUI
import UIKit

/// Màn Chọn Nhân Vật chuẩn gốc 100% Mobi Army 3 ($kfj / CreateCharScr):
/// Khung 9 mảnh xanh popup00..07, ô nhập tên tf0/tf1, nút 3 mảnh btn0/btn1, nút back.png, bóng bong.png, 6 icon stat_0..5, 5 tóc / 5 đồ / 3 súng tân thủ.
struct CharacterSelectView: View {
    var onStart: (String, ArmyClassicLoadout) -> Void = { _, _ in }

    @State private var characterName: String = ""
    @State private var selectedRow: Int? = nil
    @State private var loadout: ArmyClassicLoadout = .defaultStarter
    @FocusState private var isNameFocused: Bool

    private var data: ClassicRigBundle? { Army3AssetStore.shared.data }

    private var hairName: String {
        guard let d = data, !d.hairs.isEmpty else { return "Tóc lá cây" }
        return d.hairs[max(0, min(loadout.hairIndex, d.hairs.count - 1))].name
    }

    private var outfitName: String {
        guard let d = data, !d.outfits.isEmpty else { return "SWAT" }
        return d.outfits[max(0, min(loadout.outfitIndex, d.outfits.count - 1))].name
    }

    private var weaponName: String {
        guard let d = data, !d.weapons.isEmpty else { return "AT" }
        return d.weapons[max(0, min(loadout.weaponIndex, d.weapons.count - 1))].name
    }

    private var stats: ArmyClassicStats {
        guard let d = data else {
            return ArmyClassicStats(hp: 400, def: 0, atk: 280, luck: 0, team: 0, reload: 280, bullets: 1)
        }
        return loadout.computedStats(using: d)
    }

    private func nextHair() {
        let count = data?.hairs.count ?? 5
        loadout.hairIndex = (loadout.hairIndex + 1) % max(1, count)
        selectedRow = 0
    }

    private func nextOutfit() {
        let count = data?.outfits.count ?? 5
        loadout.outfitIndex = (loadout.outfitIndex + 1) % max(1, count)
        selectedRow = 1
    }

    private func nextWeapon() {
        let count = data?.weapons.count ?? 3
        loadout.weaponIndex = (loadout.weaponIndex + 1) % max(1, count)
        selectedRow = 2
    }

    var body: some View {
        GeometryReader { proxy in
            let s = min(max(proxy.size.height / 390.0, 0.78), 1.35)
            // Tỷ lệ gốc CreateCharScr: khung vuông 176×176 (x1) -> scale đẹp vừa màn ngang iPhone
            let unit: CGFloat = 1.44 * s
            let panelW: CGFloat = 176.0 * unit   // ~253 pt
            let panelH: CGFloat = 176.0 * unit   // ~253 pt
            let leadPad = max(proxy.safeAreaInsets.leading + 10.0, 40.0 * s)

            ZStack {
                Color.clear
                    .contentShape(Rectangle())
                    .onTapGesture { isNameFocused = false }

                // Nút quay lại góc trên trái bằng ảnh gốc x4/back.png
                VStack {
                    HStack {
                        ArmyOriginalBackButton(scale: s) {
                            isNameFocused = false
                            loadout = .defaultStarter
                            selectedRow = nil
                        }
                        .padding(.top, 10.0 * s)
                        .padding(.leading, leadPad)

                        Spacer()
                    }
                    Spacer()
                }

                // Khung Tạo Nhân Vật chuẩn gốc 100% + nút Bắt đầu bên dưới
                VStack(spacing: 4.0 * unit) {
                    originalCreatePanel(unit: unit, panelW: panelW, panelH: panelH)

                    ArmyOriginalCommandButton(
                        title: "Bắt đầu",
                        width: 78.0 * unit,
                        height: 24.0 * unit,
                        fontSize: 10.8 * unit
                    ) {
                        isNameFocused = false
                        onStart(characterName, loadout)
                    }
                }
                .offset(y: isNameFocused ? -28.0 * s : 2.0 * s)
                .animation(.easeOut(duration: 0.22), value: isNameFocused)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .ignoresSafeArea(.all)
    }

    @ViewBuilder
    private func originalCreatePanel(unit u: CGFloat, panelW: CGFloat, panelH: CGFloat) -> some View {
        let curStats = stats
        let statValues: [(String, Int)] = [
            ("stat_0.png", curStats.hp),
            ("stat_1.png", curStats.def),
            ("stat_2.png", curStats.atk),
            ("stat_3.png", curStats.luck),
            ("stat_4.png", curStats.team),
            ("stat_5.png", curStats.reload)
        ]

        ZStack(alignment: .topLeading) {
            // Khung 9 mảnh màu xanh gốc (popup00..07.png, góc 22×22 x1)
            ArmyNineSlicePopup(cornerSize: 22.0 * u)

            // 1. Ô nhập tên gốc tf0/tf1 tại (odF + 16, lgU + 10), rộng 144, cao 25
            ZStack(alignment: .leading) {
                ArmyOriginalTextFieldBg(isFocused: isNameFocused)

                if characterName.isEmpty {
                    Text("Tên nhân vật")
                        .font(.system(size: 10.0 * u, weight: .bold, design: .rounded))
                        .foregroundColor(isNameFocused ? Color(red: 0.38, green: 0.18, blue: 0.04) : Color.white.opacity(0.75))
                        .padding(.horizontal, 10.0 * u)
                        .allowsHitTesting(false)
                }

                TextField("", text: $characterName)
                    .font(.system(size: 10.2 * u, weight: .bold, design: .rounded))
                    .foregroundColor(isNameFocused ? Color(red: 0.22, green: 0.10, blue: 0.02) : Color.white)
                    .tint(Color.orange)
                    .focused($isNameFocused)
                    .submitLabel(.done)
                    .onSubmit { isNameFocused = false }
                    .padding(.horizontal, 10.0 * u)
            }
            .frame(width: 144.0 * u, height: 24.5 * u)
            .offset(x: 16.0 * u, y: 10.0 * u)

            // 2. Bên trái giữa: dòng "Số đạn: X" + nhân vật 30-frame gốc đứng thẳng trên nền xanh cùng bóng bong.png
            VStack(spacing: 1.5 * u) {
                Text("Số đạn: \(curStats.bullets)")
                    .font(.system(size: 9.2 * u, weight: .heavy, design: .rounded))
                    .foregroundColor(Color.white)
                    .shadow(color: Color.black.opacity(0.85), radius: 0.8, x: 0.0, y: 1.0)
                    .lineLimit(1)

                ArmyCharacterPreviewView(loadout: loadout, facingRight: true, showGroundShadow: true)
                    .frame(width: 72.0 * u, height: 70.0 * u)
            }
            .frame(width: 74.0 * u)
            .offset(x: 10.0 * u, y: 39.0 * u)

            // 3. Bên phải giữa: đúng 3 nút gốc btn0/btn1 rộng 76, cách đều 28 (tại x = 176 - 92 = 84, y = 40)
            VStack(spacing: 4.0 * u) {
                ArmyOriginalOptionButton(
                    title: hairName,
                    isSelected: selectedRow == 0,
                    height: 24.0 * u,
                    fontSize: 9.6 * u
                ) {
                    isNameFocused = false
                    nextHair()
                }
                ArmyOriginalOptionButton(
                    title: outfitName,
                    isSelected: selectedRow == 1,
                    height: 24.0 * u,
                    fontSize: 9.6 * u
                ) {
                    isNameFocused = false
                    nextOutfit()
                }
                ArmyOriginalOptionButton(
                    title: weaponName,
                    isSelected: selectedRow == 2,
                    height: 24.0 * u,
                    fontSize: 9.6 * u
                ) {
                    isNameFocused = false
                    nextWeapon()
                }
            }
            .frame(width: 76.0 * u)
            .offset(x: 84.0 * u, y: 40.0 * u)

            // 4. Lưới 2×3 chỉ số gốc (icon stat_0..5 20×20 x1 tại x = 15 + col*52, y = 123 + row*22)
            VStack(spacing: 3.5 * u) {
                HStack(spacing: 0.0) {
                    statTile(icon: statValues[0].0, value: statValues[0].1, unit: u)
                    statTile(icon: statValues[1].0, value: statValues[1].1, unit: u)
                    statTile(icon: statValues[2].0, value: statValues[2].1, unit: u)
                }
                HStack(spacing: 0.0) {
                    statTile(icon: statValues[3].0, value: statValues[3].1, unit: u)
                    statTile(icon: statValues[4].0, value: statValues[4].1, unit: u)
                    statTile(icon: statValues[5].0, value: statValues[5].1, unit: u)
                }
            }
            .frame(width: 150.0 * u)
            .offset(x: 13.0 * u, y: 122.0 * u)
        }
        .frame(width: panelW, height: panelH)
        .shadow(color: Color.black.opacity(0.42), radius: 7.0 * u, x: 0.0, y: 3.5 * u)
    }

    @ViewBuilder
    private func statTile(icon: String, value: Int, unit u: CGFloat) -> some View {
        HStack(spacing: 3.5 * u) {
            if let ui = Army3AssetStore.shared.uiImage(named: icon) {
                Image(uiImage: ui)
                    .resizable()
                    .interpolation(.high)
                    .scaledToFit()
                    .frame(width: 19.0 * u, height: 19.0 * u)
                    .clipShape(RoundedRectangle(cornerRadius: 3.0 * u, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 3.0 * u, style: .continuous)
                            .stroke(Color.black.opacity(0.45), lineWidth: 0.8 * u)
                    )
            }
            Text("\(value)")
                .font(.system(size: 9.2 * u, weight: .heavy, design: .rounded))
                .foregroundColor(Color.white)
                .shadow(color: Color.black.opacity(0.85), radius: 0.8, x: 0.0, y: 1.0)
                .lineLimit(1)
                .minimumScaleFactor(0.75)

            Spacer(minLength: 0.0)
        }
        .frame(width: 50.0 * u, height: 20.5 * u)
    }
}
