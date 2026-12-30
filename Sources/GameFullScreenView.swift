import SwiftUI

enum ArmyScreenRoute: Equatable {
    case characterSelect
    case classicLobby(playerName: String, loadout: ArmyClassicLoadout)
}

struct GameFullScreenView: View {
    @State private var route: ArmyScreenRoute = .characterSelect

    var body: some View {
        ZStack {
            Color(red: 12.0 / 255.0, green: 14.0 / 255.0, blue: 18.0 / 255.0)
                .ignoresSafeArea(.all)

            switch route {
            case .characterSelect:
                GeometryReader { proxy in
                    let s = max(proxy.size.height / ClassicLobbyEngine.virtualHeight, 0.01)
                    ZStack {
                        ArmyOriginalCityBgView(scrollX: 0.0, worldScale: s)
                            .ignoresSafeArea(.all)

                        CharacterSelectOverlay { enteredName, chosenLoadout in
                            withAnimation(.easeInOut(duration: 0.22)) {
                                route = .classicLobby(playerName: enteredName, loadout: chosenLoadout)
                            }
                        }
                        .ignoresSafeArea(.all)
                    }
                }
                .ignoresSafeArea(.all)
                .transition(.opacity)

            case .classicLobby(let playerName, let loadout):
                ClassicLobbyView(playerName: playerName, loadout: loadout) {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        route = .characterSelect
                    }
                }
                .transition(.opacity)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.all)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .all)
    }
}
