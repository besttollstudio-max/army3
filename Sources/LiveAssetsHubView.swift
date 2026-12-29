import SwiftUI
import UniformTypeIdentifiers
import UIKit

enum LiveHubPalette {
    static let bg = Color(red: 12.0 / 255.0, green: 14.0 / 255.0, blue: 18.0 / 255.0)
    static let card = Color(red: 20.0 / 255.0, green: 23.0 / 255.0, blue: 31.0 / 255.0)
    static let border = Color.white.opacity(0.12)
    static let cyan = Color(red: 86.0 / 255.0, green: 214.0 / 255.0, blue: 248.0 / 255.0)
    static let green = Color(red: 64.0 / 255.0, green: 232.0 / 255.0, blue: 148.0 / 255.0)
    static let amber = Color(red: 248.0 / 255.0, green: 192.0 / 255.0, blue: 64.0 / 255.0)
    static let red = Color(red: 248.0 / 255.0, green: 82.0 / 255.0, blue: 94.0 / 255.0)
}

/// Nút nhỏ gọn góc trên phải để mở bảng Cập nhật động bất kỳ lúc nào (không che tầm nhìn game)
struct LiveHubCornerButton: View {
    let scale: CGFloat
    let overrideCount: Int
    let onTap: () -> Void

    var body: some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            onTap()
        }) {
            HStack(spacing: 4.5 * scale) {
                Circle()
                    .fill(overrideCount > 0 ? LiveHubPalette.green : LiveHubPalette.cyan)
                    .frame(width: 6.0 * scale, height: 6.0 * scale)
                Text(overrideCount > 0 ? "LIVE (\(overrideCount))" : "LIVE")
                    .font(.system(size: 9.5 * scale, weight: .bold, design: .monospaced))
                    .foregroundColor(Color.white.opacity(0.92))
            }
            .padding(.horizontal, 9.0 * scale)
            .frame(height: 24.5 * scale)
            .background(
                RoundedRectangle(cornerRadius: 7.0 * scale, style: .continuous)
                    .fill(LiveHubPalette.bg.opacity(0.80))
                    .overlay(
                        RoundedRectangle(cornerRadius: 7.0 * scale, style: .continuous)
                            .stroke(LiveHubPalette.cyan.opacity(0.55), lineWidth: 1.1 * scale)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

/// Bảng Cập Nhật Động (Dark Mode ZERO DEPLOY) — Nạp ảnh từ Tệp, Đổi 6 khe đồ, Kéo OTA từ URL, Chỉnh nhanh thông số
struct LiveAssetsHubView: View {
    @Binding var activeLoadout: ArmyOriginalLoadout
    let onClose: () -> Void

    @ObservedObject private var manager = LiveAssetManager.shared

    @State private var selectedTab: Int = 0
    @State private var targetSlot: String = "backgrounds"
    @State private var customSubfolder: String = ""
    @State private var forcedFileName: String = ""
    @State private var showFileImporter: Bool = false

    @State private var manifestURLText: String = UserDefaults.standard.string(forKey: LiveAssetManager.manifestURLKey) ?? ""
    @State private var otaTokenText: String = LiveKeychainStore.load(account: LiveAssetManager.otaTokenAccount)

    private let importSlots: [String] = [
        "backgrounds", "props", "ui",
        "hair", "hat", "head_base", "torso", "legs", "backpack", "weapon",
        "rig", "config"
    ]

    var body: some View {
        ZStack {
            Color.black.opacity(0.62)
                .ignoresSafeArea(.all)
                .onTapGesture { onClose() }

            VStack(spacing: 10) {
                // Header
                HStack(spacing: 10) {
                    Circle()
                        .fill(manager.overrideFileCount > 0 ? LiveHubPalette.green : LiveHubPalette.cyan)
                        .frame(width: 8, height: 8)
                    Text("LIVE ASSETS • CẬP NHẬT ĐỘNG")
                        .font(.system(size: 13, weight: .bold, design: .monospaced))
                        .foregroundColor(.white)
                    Spacer()
                    Text("REV #\(manager.revision)")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .foregroundColor(LiveHubPalette.cyan)
                    Button(action: onClose) {
                        Text("ĐÓNG")
                            .font(.system(size: 11, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(.horizontal, 10)
                            .padding(.vertical, 5)
                            .background(RoundedRectangle(cornerRadius: 6).fill(LiveHubPalette.card))
                            .overlay(RoundedRectangle(cornerRadius: 6).stroke(LiveHubPalette.border, lineWidth: 1))
                    }
                    .buttonStyle(.plain)
                }

                // 3 Tabs
                HStack(spacing: 6) {
                    tabPill("1. Nạp Tệp / 6 Khe", idx: 0)
                    tabPill("2. Tải OTA (URL)", idx: 1)
                    tabPill("3. Chỉnh Nhanh", idx: 2)
                }

                // Content Body
                ScrollView(.vertical, showsIndicators: true) {
                    VStack(alignment: .leading, spacing: 10) {
                        if selectedTab == 0 {
                            localImportAndWardrobeSection
                        } else if selectedTab == 1 {
                            otaSyncSection
                        } else {
                            liveTweakSection
                        }
                    }
                    .padding(.vertical, 2)
                }

                // Status Bar
                HStack(spacing: 8) {
                    Text(manager.lastStatusText)
                        .font(.system(size: 10.5, weight: .medium, design: .monospaced))
                        .foregroundColor(LiveHubPalette.green)
                        .lineLimit(1)
                    Spacer()
                    Text("Files/ArmyReborn/LiveAssets")
                        .font(.system(size: 10, design: .monospaced))
                        .foregroundColor(Color.white.opacity(0.50))
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(RoundedRectangle(cornerRadius: 6).fill(LiveHubPalette.card))
                .overlay(RoundedRectangle(cornerRadius: 6).stroke(LiveHubPalette.border, lineWidth: 1))
            }
            .padding(14)
            .frame(maxWidth: 560, maxHeight: 336)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(LiveHubPalette.bg)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(LiveHubPalette.cyan.opacity(0.45), lineWidth: 1.2)
                    )
            )
            .shadow(color: Color.black.opacity(0.65), radius: 14, x: 0, y: 6)
        }
        .fileImporter(
            isPresented: $showFileImporter,
            allowedContentTypes: [.png, .jpeg, .json, .image],
            allowsMultipleSelection: true
        ) { result in
            switch result {
            case .success(let urls):
                let forced = forcedFileName.trimmingCharacters(in: .whitespacesAndNewlines)
                _ = manager.importFiles(
                    urls: urls,
                    targetSlot: targetSlot,
                    customSubfolder: customSubfolder,
                    renameSingleTo: forced.isEmpty ? nil : forced
                )
            case .failure(let err):
                manager.lastStatusText = "Lỗi chọn file: \(err.localizedDescription)"
            }
        }
    }

    private func tabPill(_ title: String, idx: Int) -> some View {
        let active = (selectedTab == idx)
        return Button(action: { selectedTab = idx }) {
            Text(title)
                .font(.system(size: 11, weight: .bold, design: .monospaced))
                .foregroundColor(active ? LiveHubPalette.bg : Color.white.opacity(0.85))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 7)
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(active ? LiveHubPalette.cyan : LiveHubPalette.card)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .stroke(active ? LiveHubPalette.cyan : LiveHubPalette.border, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Tab 1: Nạp file trực tiếp + Reload từ app Tệp + Test 6 khe trang bị
    private var localImportAndWardrobeSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Hàng thao tác nhanh
            HStack(spacing: 8) {
                actionButton("↻ RELOAD TỪ TỆP", color: LiveHubPalette.green) {
                    manager.reloadAll(silent: false)
                }
                actionButton("ĐỔI ẢNH NỀN NGAY", color: LiveHubPalette.cyan) {
                    targetSlot = "backgrounds"
                    customSubfolder = ""
                    forcedFileName = "TwilightCityBase.png"
                    showFileImporter = true
                }
                actionButton("ĐỔI GẠCH SÀN", color: LiveHubPalette.amber) {
                    targetSlot = "backgrounds"
                    customSubfolder = ""
                    forcedFileName = "FloorTile.png"
                    showFileImporter = true
                }
                actionButton("RESET GỐC", color: LiveHubPalette.red) {
                    manager.resetAllOverrides()
                    activeLoadout = .defaultStarter
                }
            }

            // Nhập tùy chọn vào đúng khe
            VStack(alignment: .leading, spacing: 7) {
                Text("NHẬP FILE PNG / JSON VÀO THƯ MỤC ĐÍCH")
                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                    .foregroundColor(LiveHubPalette.cyan)

                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 6) {
                        ForEach(importSlots, id: \.self) { slot in
                            let sel = (targetSlot == slot)
                            Button(action: {
                                targetSlot = slot
                                forcedFileName = ""
                            }) {
                                Text(slot)
                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(sel ? LiveHubPalette.bg : .white)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(RoundedRectangle(cornerRadius: 5).fill(sel ? LiveHubPalette.cyan : LiveHubPalette.bg))
                                    .overlay(RoundedRectangle(cornerRadius: 5).stroke(LiveHubPalette.border, lineWidth: 1))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }

                HStack(spacing: 8) {
                    TextField("Thư mục con (vd: toc_cam)", text: $customSubfolder)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 6).fill(LiveHubPalette.bg))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(LiveHubPalette.border, lineWidth: 1))

                    TextField("Đổi tên (tùy chọn)", text: $forcedFileName)
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundColor(.white)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 6)
                        .background(RoundedRectangle(cornerRadius: 6).fill(LiveHubPalette.bg))
                        .overlay(RoundedRectangle(cornerRadius: 6).stroke(LiveHubPalette.border, lineWidth: 1))

                    actionButton("+ CHỌN FILE", color: LiveHubPalette.cyan) {
                        showFileImporter = true
                    }
                }
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 8).fill(LiveHubPalette.card))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(LiveHubPalette.border, lineWidth: 1))

            // Tủ đồ gốc 125 món tự hút khít khung xương CF[30][7][3] + dataPart (dx, dy)
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text("TỦ ĐỒ GỐC TỰ KHỚP KHUNG XƯƠNG (125 MÓN)")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundColor(LiveHubPalette.amber)
                    Spacer()
                    Button(action: {
                        activeLoadout = .presetSWAT
                    }) {
                        Text("SWAT")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(LiveHubPalette.bg)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(RoundedRectangle(cornerRadius: 4).fill(LiveHubPalette.cyan))
                    }
                    .buttonStyle(.plain)
                    Button(action: {
                        activeLoadout = .presetAT
                    }) {
                        Text("SAS+AT4")
                            .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                            .foregroundColor(LiveHubPalette.bg)
                            .padding(.horizontal, 7)
                            .padding(.vertical, 3)
                            .background(RoundedRectangle(cornerRadius: 4).fill(LiveHubPalette.green))
                    }
                    .buttonStyle(.plain)
                }

                originalSlotRow(label: "Tóc (10)", slot: "hair", currentId: activeLoadout.hairPartId, allowNil: false) {
                    if let v = $0 { activeLoadout.hairPartId = v }
                }
                originalSlotRow(label: "Nón (25)", slot: "hat", currentId: activeLoadout.hatPartId, allowNil: true) {
                    activeLoadout.hatPartId = $0
                }
                originalSlotRow(label: "Áo giáp (22)", slot: "torso", currentId: activeLoadout.torsoPartId, allowNil: false) {
                    if let v = $0 { activeLoadout.torsoPartId = v }
                }
                originalSlotRow(label: "Quần (24)", slot: "legs", currentId: activeLoadout.legsPartId, allowNil: false) {
                    if let v = $0 { activeLoadout.legsPartId = v }
                }
                originalSlotRow(label: "Balo (25)", slot: "backpack", currentId: activeLoadout.backpackPartId, allowNil: true) {
                    activeLoadout.backpackPartId = $0
                }
                originalSlotRow(label: "Súng (19)", slot: "weapon", currentId: activeLoadout.weaponPartId, allowNil: true) {
                    activeLoadout.weaponPartId = $0
                }
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 8).fill(LiveHubPalette.card))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(LiveHubPalette.border, lineWidth: 1))
        }
    }

    private func originalSlotRow(
        label: String,
        slot: String,
        currentId: Int?,
        allowNil: Bool,
        onPick: @escaping (Int?) -> Void
    ) -> some View {
        let items = ArmyOriginalAssetStore.shared.items(forSlot: slot)
        return HStack(spacing: 8) {
            Text(label)
                .font(.system(size: 10.2, weight: .semibold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.78))
                .frame(width: 92, alignment: .leading)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 6) {
                    if allowNil {
                        let isNone = (currentId == nil)
                        Button(action: { onPick(nil) }) {
                            Text("Tháo")
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(isNone ? LiveHubPalette.bg : Color.white.opacity(0.85))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3.5)
                                .background(RoundedRectangle(cornerRadius: 5).fill(isNone ? LiveHubPalette.amber : LiveHubPalette.bg))
                                .overlay(RoundedRectangle(cornerRadius: 5).stroke(LiveHubPalette.border, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }

                    ForEach(items) { item in
                        let isSel = (currentId == item.partId)
                        Button(action: { onPick(item.partId) }) {
                            Text(item.name)
                                .font(.system(size: 10, weight: .bold, design: .monospaced))
                                .foregroundColor(isSel ? LiveHubPalette.bg : .white)
                                .padding(.horizontal, 8)
                                .padding(.vertical, 3.5)
                                .background(RoundedRectangle(cornerRadius: 5).fill(isSel ? LiveHubPalette.green : LiveHubPalette.bg))
                                .overlay(RoundedRectangle(cornerRadius: 5).stroke(LiveHubPalette.border, lineWidth: 1))
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    // MARK: - Tab 2: Cập nhật OTA từ GitHub Raw / Render manifest.json
    private var otaSyncSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 7) {
                HStack {
                    Text("CẬP NHẬT TỪ XA QUA MANIFEST.JSON (GITHUB / RENDER)")
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundColor(LiveHubPalette.cyan)
                    Spacer()
                    Text(manager.otaVersionLabel)
                        .font(.system(size: 10, weight: .bold, design: .monospaced))
                        .foregroundColor(LiveHubPalette.amber)
                }

                TextField("https://raw.githubusercontent.com/.../manifest.json", text: $manifestURLText)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.white)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 7)
                    .background(RoundedRectangle(cornerRadius: 6).fill(LiveHubPalette.bg))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(LiveHubPalette.border, lineWidth: 1))

                SecureField("Token xác thực (tùy chọn • lưu an toàn trong Keychain)", text: $otaTokenText)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundColor(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 7)
                    .background(RoundedRectangle(cornerRadius: 6).fill(LiveHubPalette.bg))
                    .overlay(RoundedRectangle(cornerRadius: 6).stroke(LiveHubPalette.border, lineWidth: 1))

                if manager.isSyncingOTA {
                    ProgressView(value: manager.otaProgress)
                        .tint(LiveHubPalette.cyan)
                }

                HStack(spacing: 8) {
                    actionButton(manager.isSyncingOTA ? "ĐANG TẢI..." : "KIỂM TRA & TẢI CẬP NHẬT", color: LiveHubPalette.green) {
                        guard !manager.isSyncingOTA else { return }
                        Task {
                            await manager.syncFromOTA(
                                manifestURLString: manifestURLText,
                                bearerToken: otaTokenText
                            )
                        }
                    }

                    actionButton("XÓA TOKEN", color: LiveHubPalette.red) {
                        otaTokenText = ""
                        LiveKeychainStore.delete(account: LiveAssetManager.otaTokenAccount)
                        manager.lastStatusText = "Đã xóa token trong Keychain"
                    }
                }
            }
            .padding(10)
            .background(RoundedRectangle(cornerRadius: 8).fill(LiveHubPalette.card))
            .overlay(RoundedRectangle(cornerRadius: 8).stroke(LiveHubPalette.border, lineWidth: 1))

            Text("Mẫu manifest.json: { \"version\": \"1.1\", \"baseUrl\": \"https://.../assets\", \"files\": [{ \"path\": \"backgrounds/TwilightCityBase.png\" }] }")
                .font(.system(size: 10, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.60))
                .padding(.horizontal, 4)
        }
    }

    // MARK: - Tab 3: Chỉnh nhanh tốc độ, tỷ lệ nhân vật, thời lượng cất súng ngay trên máy
    private var liveTweakSection: some View {
        VStack(alignment: .leading, spacing: 9) {
            tweakSlider(
                title: "Tỷ lệ nhân vật",
                valueText: String(format: "%.2fx", manager.config.characterScale),
                binding: $manager.config.characterScale,
                range: 0.22...0.50
            )
            tweakSlider(
                title: "Tốc độ chạy sảnh",
                valueText: "\(Int(manager.config.runSpeed)) pt/s",
                binding: $manager.config.runSpeed,
                range: 180.0...480.0
            )
            tweakSlider(
                title: "Tốc độ cất súng",
                valueText: "\(Int(manager.config.holsterFrameMs)) ms/f",
                binding: $manager.config.holsterFrameMs,
                range: 10.0...45.0
            )
            tweakSlider(
                title: "Cỡ ô gạch vuông",
                valueText: String(format: "%.1f pt", manager.config.brickTileSize),
                binding: $manager.config.brickTileSize,
                range: 20.0...44.0
            )
            tweakSlider(
                title: "Vị trí mặt sàn",
                valueText: "\(Int(manager.config.floorTopRatio * 100))% H",
                binding: $manager.config.floorTopRatio,
                range: 0.60...0.78
            )

            HStack(spacing: 8) {
                actionButton("LƯU VÀO LOBBY_CONFIG.JSON", color: LiveHubPalette.green) {
                    manager.saveCurrentConfigToDisk()
                }
                actionButton("MẶC ĐỊNH", color: LiveHubPalette.amber) {
                    manager.config = .default
                    manager.revision &+= 1
                }
            }
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 8).fill(LiveHubPalette.card))
        .overlay(RoundedRectangle(cornerRadius: 8).stroke(LiveHubPalette.border, lineWidth: 1))
    }

    private func tweakSlider(
        title: String,
        valueText: String,
        binding: Binding<Double>,
        range: ClosedRange<Double>
    ) -> some View {
        HStack(spacing: 10) {
            Text(title)
                .font(.system(size: 10.5, weight: .semibold, design: .monospaced))
                .foregroundColor(Color.white.opacity(0.85))
                .frame(width: 120, alignment: .leading)
            Slider(value: binding, in: range)
                .tint(LiveHubPalette.cyan)
            Text(valueText)
                .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                .foregroundColor(LiveHubPalette.cyan)
                .frame(width: 68, alignment: .trailing)
        }
    }

    private func actionButton(_ title: String, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: {
            let impact = UIImpactFeedbackGenerator(style: .light)
            impact.impactOccurred()
            action()
        }) {
            Text(title)
                .font(.system(size: 10, weight: .bold, design: .monospaced))
                .foregroundColor(LiveHubPalette.bg)
                .padding(.horizontal, 10)
                .padding(.vertical, 6.5)
                .background(RoundedRectangle(cornerRadius: 6, style: .continuous).fill(color))
        }
        .buttonStyle(.plain)
    }
}
