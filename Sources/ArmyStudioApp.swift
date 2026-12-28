import SwiftUI
import UIKit

final class StudioAppDelegate: NSObject, UIApplicationDelegate {
    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        return .landscape
    }
}

private struct StudioRootHostView: View {
    @StateObject private var store: ExternalAssetStore
    @StateObject private var controller: StudioController

    init() {
        let s = ExternalAssetStore()
        _store = StateObject(wrappedValue: s)
        _controller = StateObject(wrappedValue: StudioController(assets: s))
    }

    var body: some View {
        StudioEditorView(store: store, controller: controller)
            .preferredColorScheme(.dark)
            .statusBar(hidden: true)
            .onAppear {
                enforceLandscape()
                store.restoreSavedFolderIfAvailable()
            }
    }

    private func enforceLandscape() {
        let scenes = UIApplication.shared.connectedScenes
        guard let windowScene = scenes.first(where: { $0.activationState == .foregroundActive }) as? UIWindowScene
            ?? scenes.first as? UIWindowScene else {
            return
        }
        let prefs = UIWindowScene.GeometryPreferences.iOS(interfaceOrientations: .landscape)
        windowScene.requestGeometryUpdate(prefs) { _ in }
        for window in windowScene.windows {
            window.rootViewController?.setNeedsUpdateOfSupportedInterfaceOrientations()
        }
    }
}

@main
struct ArmyStudioApp: App {
    @UIApplicationDelegateAdaptor(StudioAppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            StudioRootHostView()
        }
    }
}
