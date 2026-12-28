import SwiftUI
import UIKit

struct StudioEditorView: View {
    @ObservedObject var store: ExternalAssetStore
    @ObservedObject var controller: StudioController
    @State private var showFolderPicker: Bool = false
    @State private var showUnlockSheet: Bool = false

    var body: some View {
        ZStack {
            StudioTheme.bg.ignoresSafeArea()

            VStack(spacing: 0) {
                topToolbar

                // Middle Workspace: Left Hierarchy | Center 2D Canvas | Right Inspector
                HStack(spacing: 0) {
                    if !controller.isPlaying && controller.showHierarchy {
                        HierarchyPanelView(controller: controller)
                    }

                    ZStack {
                        SceneCanvasView(controller: controller)

                        // Toast notification banner
                        if let msg = controller.toastMessage {
                            VStack {
                                Text(msg)
                                    .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                                    .foregroundColor(StudioTheme.cyan)
                                    .padding(.horizontal, 10)
                                    .padding(.vertical, 5)
                                    .studioCard(border: StudioTheme.cyan.opacity(0.6), fill: StudioTheme.bg.opacity(0.9), radius: 6)
                                    .padding(.top, 8)
                                Spacer()
                            }
                            .allowsHitTesting(false)
                        }

                        // Play Mode On-Screen Test Pad!
                        if controller.isPlaying {
                            playModeOverlay
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)

                    if !controller.isPlaying && controller.showInspector {
                        InspectorPanelView(controller: controller)
                    }
                }

                // Bottom Asset Browser Drawer (hidden automatically in Play Mode)
                if !controller.isPlaying && controller.showAssetBrowser {
                    AssetBrowserDrawer(controller: controller, store: store) {
                        showFolderPicker = true
                    }
                }
            }
        }
        .sheet(isPresented: $showFolderPicker) {
            DocumentFolderPicker { pickedURL in
                store.mountFolder(url: pickedURL, saveBookmark: true)
            }
        }
        .sheet(isPresented: $showUnlockSheet) {
            HotResUnlockSheet(store: store)
        }
    }

    // MARK: - Top PC-Style Editor Toolbar
    private var topToolbar: some View {
        HStack(spacing: 6) {
            // App title + Folder Import Button
            Button {
                showFolderPicker = true
            } label: {
                HStack(spacing: 5) {
                    Image(systemName: store.isConnected ? "folder.fill.badge.checkmark" : "folder.badge.plus")
                        .font(.system(size: 11, weight: .bold))
                    Text(store.isConnected ? store.folderName : "NẠP Mobi Army 3")
                        .font(.system(size: 10, weight: .black, design: .monospaced))
                        .lineLimit(1)
                }
                .foregroundColor(store.isConnected ? StudioTheme.green : StudioTheme.bg)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 5)
                        .fill(store.isConnected ? StudioTheme.bg : StudioTheme.amber)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 5)
                        .stroke(store.isConnected ? StudioTheme.green.opacity(0.6) : StudioTheme.amber, lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            // Live Asset Counter Badge + AES Unlock Sheet Trigger
            Text(store.summaryBadgeText)
                .font(.system(size: 9, weight: .semibold, design: .monospaced))
                .foregroundColor(store.isConnected ? StudioTheme.cyan : StudioTheme.textMuted)
                .lineLimit(1)

            if store.hotTotalCount > 0 && !controller.isPlaying {
                Button {
                    showUnlockSheet = true
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "key.fill")
                            .font(.system(size: 8.5, weight: .bold))
                        Text("MỞ ẨN (\(store.lockedHotCount))")
                            .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                    }
                    .foregroundColor(StudioTheme.amber)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 4)
                    .studioCard(border: StudioTheme.amber.opacity(0.6), fill: StudioTheme.bg, radius: 4)
                }
                .buttonStyle(.plain)
            }

            Spacer(minLength: 4)

            if !controller.isPlaying {
                // Scene Menu (New / Save / Open)
                Menu {
                    Button("Lưu Scene (\(controller.scene.name))") {
                        controller.saveCurrentScene()
                    }
                    Button("Tạo Scene trống mới") {
                        controller.createNewBlankScene()
                    }
                    Button("Tạo Scene mẫu có sẵn") {
                        controller.setupStarterEmptyScene()
                    }
                    if !controller.savedSceneNames.isEmpty {
                        Divider()
                        ForEach(controller.savedSceneNames, id: \.self) { sName in
                            Button("Mở: \(sName)") {
                                _ = controller.loadScene(named: sName)
                            }
                        }
                    }
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "doc.text")
                        Text(controller.scene.name)
                            .lineLimit(1)
                    }
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.textPrimary)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .studioCard(border: StudioTheme.border, fill: StudioTheme.bg, radius: 4)
                }

                // Quick Save
                toolIconBtn("square.and.arrow.down", active: false, color: StudioTheme.cyan) {
                    controller.saveCurrentScene()
                }

                // Spawn Character shortcut
                Button {
                    controller.spawnCharacter()
                } label: {
                    HStack(spacing: 3) {
                        Image(systemName: "person.fill.badge.plus")
                        Text("+ NV")
                    }
                    .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.green)
                    .padding(.horizontal, 7)
                    .padding(.vertical, 4)
                    .studioCard(border: StudioTheme.green.opacity(0.6), fill: StudioTheme.bg, radius: 4)
                }
                .buttonStyle(.plain)

                // FX live preview toggle + Grid & Snap & Camera Reset
                toolIconBtn("sparkles", active: controller.previewMotionInEditor, color: StudioTheme.amber) {
                    controller.previewMotionInEditor.toggle()
                    controller.showToast(controller.previewMotionInEditor ? "Bật xem thử chuyển động 60 FPS" : "Tạm dừng chuyển động để căn pixel")
                }
                toolIconBtn("grid", active: controller.showGrid, color: StudioTheme.cyan) {
                    controller.showGrid.toggle()
                }
                toolIconBtn("magnet", active: controller.gridSnap, color: StudioTheme.amber) {
                    controller.gridSnap.toggle()
                }
                toolIconBtn("scope", active: false, color: StudioTheme.textMuted) {
                    controller.resetCamera()
                }

                // Panel Layout Toggles (Left / Bottom / Right)
                toolIconBtn("sidebar.left", active: controller.showHierarchy, color: StudioTheme.cyan) {
                    controller.showHierarchy.toggle()
                }
                toolIconBtn("dock.rectangle", active: controller.showAssetBrowser, color: StudioTheme.cyan) {
                    controller.showAssetBrowser.toggle()
                }
                toolIconBtn("sidebar.right", active: controller.showInspector, color: StudioTheme.cyan) {
                    controller.showInspector.toggle()
                }
            }

            // Big PLAY / STOP Button!
            Button {
                controller.togglePlayMode()
            } label: {
                HStack(spacing: 4) {
                    Image(systemName: controller.isPlaying ? "stop.fill" : "play.fill")
                        .font(.system(size: 10, weight: .black))
                    Text(controller.isPlaying ? "STOP" : "PLAY")
                        .font(.system(size: 10.5, weight: .black, design: .monospaced))
                }
                .foregroundColor(StudioTheme.bg)
                .padding(.horizontal, 12)
                .padding(.vertical, 5)
                .background(
                    RoundedRectangle(cornerRadius: 5)
                        .fill(controller.isPlaying ? StudioTheme.red : StudioTheme.green)
                )
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(StudioTheme.card)
        .overlay(
            Rectangle().fill(StudioTheme.border).frame(height: 1),
            alignment: .bottom
        )
    }

    private func toolIconBtn(_ icon: String, active: Bool, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Image(systemName: icon)
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(active ? color : StudioTheme.textMuted)
                .frame(width: 26, height: 24)
                .studioCard(border: active ? color.opacity(0.65) : StudioTheme.border, fill: StudioTheme.bg, radius: 4)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Play Mode Test Controls
    private var playModeOverlay: some View {
        VStack {
            HStack {
                Text("CHẾ ĐỘ CHẠY THỬ (60 FPS) · GÓC \(controller.playAimAngleDisplay)°")
                    .font(.system(size: 10, weight: .bold, design: .monospaced))
                    .foregroundColor(StudioTheme.green)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .studioCard(border: StudioTheme.green.opacity(0.6), fill: StudioTheme.bg.opacity(0.85), radius: 5)
                Spacer()
                if controller.runtimeChars.count > 1 {
                    Button {
                        controller.switchPlayableCharacter()
                    } label: {
                        Text("ĐỔI NV (\(controller.activePlayCharIndex + 1)/\(controller.runtimeChars.count))")
                            .font(.system(size: 10, weight: .bold, design: .monospaced))
                            .foregroundColor(StudioTheme.amber)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .studioCard(border: StudioTheme.amber.opacity(0.6), fill: StudioTheme.bg.opacity(0.85), radius: 5)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 8)

            Spacer()

            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 6) {
                        holdControl(icon: "arrow.up", label: "GÓC+", color: StudioTheme.cyan) { held in
                            controller.aimUpHeld = held
                        }
                        holdControl(icon: "arrow.down", label: "GÓC-", color: StudioTheme.cyan) { held in
                            controller.aimDownHeld = held
                        }
                        Button {
                            controller.playJump()
                        } label: {
                            VStack(spacing: 1) {
                                Image(systemName: "arrow.up.to.line")
                                    .font(.system(size: 13, weight: .bold))
                                Text("NHẢY")
                                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                            }
                            .foregroundColor(StudioTheme.green)
                            .frame(width: 54, height: 42)
                            .studioCard(border: StudioTheme.green.opacity(0.7), fill: StudioTheme.bg.opacity(0.85), radius: 7)
                        }
                        .buttonStyle(.plain)
                    }

                    HStack(spacing: 6) {
                        holdControl(icon: "chevron.left", label: "TRÁI", color: StudioTheme.textPrimary, width: 68) { held in
                            controller.moveLeftHeld = held
                        }
                        holdControl(icon: "chevron.right", label: "PHẢI", color: StudioTheme.textPrimary, width: 68) { held in
                            controller.moveRightHeld = held
                        }
                    }
                }

                Spacer()

                Button {
                    controller.playFire()
                } label: {
                    ZStack {
                        Circle()
                            .fill(StudioTheme.red.opacity(0.9))
                            .frame(width: 68, height: 68)
                            .overlay(Circle().stroke(Color.white.opacity(0.7), lineWidth: 2))
                        Text("BẮN")
                            .font(.system(size: 14, weight: .black, design: .monospaced))
                            .foregroundColor(StudioTheme.bg)
                    }
                }
                .buttonStyle(.plain)
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 12)
        }
    }

    private func holdControl(
        icon: String,
        label: String,
        color: Color,
        width: CGFloat = 54,
        onHold: @escaping (Bool) -> Void
    ) -> some View {
        ZStack {
            RoundedRectangle(cornerRadius: 7)
                .fill(StudioTheme.bg.opacity(0.85))
                .overlay(RoundedRectangle(cornerRadius: 7).stroke(color.opacity(0.55), lineWidth: 1))
            VStack(spacing: 1) {
                Image(systemName: icon)
                    .font(.system(size: 13, weight: .bold))
                Text(label)
                    .font(.system(size: 8.5, weight: .bold, design: .monospaced))
            }
            .foregroundColor(color)
        }
        .frame(width: width, height: 42)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { _ in onHold(true) }
                .onEnded { _ in onHold(false) }
        )
    }
}


// MARK: - Live AES-256-CBC Hot Resource Inspector & Custom Name Unlocker
private struct HotResUnlockSheet: View {
    @ObservedObject var store: ExternalAssetStore
    @Environment(\.dismiss) private var dismiss
    @State private var guessText: String = ""
    @State private var feedbackText: String = ""
    @State private var feedbackSuccess: Bool = false

    var body: some View {
        ZStack {
            StudioTheme.bg.ignoresSafeArea()

            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    HStack(spacing: 6) {
                        Image(systemName: "key.fill")
                            .foregroundColor(StudioTheme.amber)
                        Text("GIẢI MÃ TRỰC TIẾP AES-256-CBC")
                            .font(.system(size: 13, weight: .black, design: .monospaced))
                            .foregroundColor(StudioTheme.textPrimary)
                    }
                    Spacer()
                    Button("ĐÓNG") { dismiss() }
                        .font(.system(size: 11, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.cyan)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 5)
                        .studioCard(border: StudioTheme.cyan.opacity(0.6), fill: StudioTheme.card, radius: 5)
                        .buttonStyle(.plain)
                }

                HStack(spacing: 8) {
                    metricBox(label: "TỔNG x4.json", value: "\(store.hotTotalCount)", color: StudioTheme.cyan)
                    metricBox(label: "ĐÃ GIẢI MÃ", value: "\(store.hotDecryptedCount)", color: StudioTheme.green)
                    metricBox(label: "CÒN KHÓA", value: "\(store.lockedHotCount)", color: StudioTheme.amber)
                    metricBox(label: "TỰ MỞ THÊM", value: "\(store.customUnlockedPaths.count)", color: StudioTheme.textPrimary)
                }

                Text("App tự đọc và giải mã trực tiếp trên RAM (không tốn thêm dung lượng). Với \(store.lockedHotCount) file chưa có tên trong GameLogic.dll, gõ thử đường dẫn hoặc tên file bên dưới để kiểm tra khớp SHA-256 và mở khóa ngay:")
                    .font(.system(size: 10.5, design: .monospaced))
                    .foregroundColor(StudioTheme.textMuted)

                HStack(spacing: 8) {
                    TextField("Ví dụ: boss/robot_arm hoặc item/s1", text: $guessText)
                        .font(.system(size: 12, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.textPrimary)
                        .autocorrectionDisabled(true)
                        .textInputAutocapitalization(.never)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 8)
                        .studioCard(border: StudioTheme.border, fill: StudioTheme.card, radius: 6)

                    Button {
                        let res = store.tryUnlockCustomPath(guessText)
                        feedbackSuccess = res.unlocked
                        feedbackText = res.message
                        if res.unlocked {
                            guessText = ""
                            UIImpactFeedbackGenerator(style: .medium).impactOccurred()
                        }
                    } label: {
                        Text("THỬ MỞ")
                            .font(.system(size: 11, weight: .black, design: .monospaced))
                            .foregroundColor(StudioTheme.bg)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 9)
                            .background(RoundedRectangle(cornerRadius: 6).fill(StudioTheme.amber))
                    }
                    .buttonStyle(.plain)
                }

                if !feedbackText.isEmpty {
                    Text(feedbackText)
                        .font(.system(size: 10.5, weight: .bold, design: .monospaced))
                        .foregroundColor(feedbackSuccess ? StudioTheme.green : StudioTheme.red)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .studioCard(border: (feedbackSuccess ? StudioTheme.green : StudioTheme.red).opacity(0.5), fill: StudioTheme.card, radius: 5)
                }

                if !store.customUnlockedPaths.isEmpty {
                    Text("DANH SÁCH ĐÃ MỞ KHÓA THỦ CÔNG (LƯU KEYCHAIN):")
                        .font(.system(size: 9.5, weight: .bold, design: .monospaced))
                        .foregroundColor(StudioTheme.green)
                    ScrollView(.vertical, showsIndicators: false) {
                        VStack(alignment: .leading, spacing: 3) {
                            ForEach(store.customUnlockedPaths, id: \.self) { p in
                                Text("• \(p).png")
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundColor(StudioTheme.textPrimary)
                            }
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .padding(8)
                    .studioCard(border: StudioTheme.border, fill: StudioTheme.card, radius: 6)
                }

                Spacer()
            }
            .padding(16)
        }
        .preferredColorScheme(.dark)
    }

    private func metricBox(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: 8.5, weight: .bold, design: .monospaced))
                .foregroundColor(StudioTheme.textMuted)
            Text(value)
                .font(.system(size: 15, weight: .black, design: .monospaced))
                .foregroundColor(color)
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity)
        .studioCard(border: color.opacity(0.45), fill: StudioTheme.card, radius: 6)
    }
}
