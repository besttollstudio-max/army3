import SwiftUI
import UIKit

final class ArmyAppDelegate: NSObject, UIApplicationDelegate {
    static var orientationLock: UIInterfaceOrientationMask = .landscape

    func application(
        _ application: UIApplication,
        supportedInterfaceOrientationsFor window: UIWindow?
    ) -> UIInterfaceOrientationMask {
        return ArmyAppDelegate.orientationLock
    }
}

@main
struct MobiArmy3App: App {
    @UIApplicationDelegateAdaptor(ArmyAppDelegate.self) var appDelegate
    @StateObject private var state = OfflineGameState()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(state)
                .preferredColorScheme(.dark)
                .statusBarHidden(true)
                .persistentSystemOverlays(.hidden)
        }
    }
}
