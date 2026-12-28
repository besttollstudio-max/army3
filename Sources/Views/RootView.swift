import SwiftUI

struct RootView: View {
    @StateObject private var engine = GameEngine()

    var body: some View {
        ZStack {
            switch engine.screen {
            case .title:
                TitleView(engine: engine)
            case .armory:
                ArmoryView(engine: engine)
            case .mapSelect:
                MapSelectView(engine: engine)
            case .battle:
                BattleView(engine: engine)
            }
        }
        .preferredColorScheme(.dark)
        .statusBar(hidden: true)
    }
}
