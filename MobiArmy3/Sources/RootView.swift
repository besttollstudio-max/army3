import SwiftUI

struct RootView: View {
    @EnvironmentObject var state: OfflineGameState

    var body: some View {
        ZStack {
            ArmyTheme.bgOuter.ignoresSafeArea()

            switch state.screen {
            case .charSelect:
                CharSelectView()
            case .offlineArena:
                OfflineArenaView()
            }

            if state.showModPanel {
                ModPanelView()
                    .transition(.opacity)
                    .zIndex(20)
            }
        }
    }
}
