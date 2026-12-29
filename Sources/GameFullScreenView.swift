import SwiftUI

enum ArmyScreenRoute: Equatable {
    case characterSelect
    case brickLobby(playerName: String, loadout: ArmyCharacterLoadout)
}

struct GameFullScreenView: View {
    @State private var route: ArmyScreenRoute = .characterSelect

    var body: some View {
        ZStack {
            TwilightPalette.bg
                .ignoresSafeArea(.all)

            switch route {
            case .characterSelect:
                ZStack {
                    ZStack {
                        GeometryReader { proxy in
                            Image("TwilightCityBase")
                                .resizable()
                                .scaledToFill()
                                .frame(width: proxy.size.width, height: proxy.size.height)
                                .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.5)
                                .clipped()
                        }

                        TwilightCityEffectsCanvas()
                    }
                    .ignoresSafeArea(.all)

                    CharacterSelectOverlay { enteredName, chosenLoadout in
                        withAnimation(.easeInOut(duration: 0.22)) {
                            route = .brickLobby(playerName: enteredName, loadout: chosenLoadout)
                        }
                    }
                    .ignoresSafeArea(.all)
                }
                .transition(.opacity)

            case .brickLobby(let playerName, let loadout):
                BrickLobbyView(playerName: playerName, loadout: loadout) {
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
