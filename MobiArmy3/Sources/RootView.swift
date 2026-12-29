import SwiftUI

struct RootView: View {
    @EnvironmentObject var state: OfflineGameState

    var body: some View {
        ZStack {
            ArmyTheme.bgOuter.ignoresSafeArea(.all)

            CharSelectView()

            if state.showModPanel {
                ModPanelView()
                    .transition(.opacity)
                    .zIndex(20)
            }
        }
        .ignoresSafeArea(.all)
    }
}
