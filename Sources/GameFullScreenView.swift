import SwiftUI
import UIKit

enum ArmyScreenRoute: Equatable {
    case characterSelect
    case brickLobby(playerName: String)
}

struct GameFullScreenView: View {
    @ObservedObject private var liveManager = LiveAssetManager.shared
    @State private var route: ArmyScreenRoute = .characterSelect
    @State private var activeLoadout: ArmyCharacterLoadout = .defaultGreenBandana
    @State private var showLiveHub: Bool = false

    var body: some View {
        let _ = liveManager.revision

        ZStack {
            TwilightPalette.bg
                .ignoresSafeArea(.all)

            switch route {
            case .characterSelect:
                ZStack {
                    ZStack {
                        GeometryReader { proxy in
                            if let bgUI = liveManager.loadImage(
                                named: "TwilightCityBase",
                                category: "backgrounds",
                                fallbackAsset: "TwilightCityBase"
                            ) {
                                Image(uiImage: bgUI)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: proxy.size.width, height: proxy.size.height)
                                    .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.5)
                                    .clipped()
                            } else {
                                Image("TwilightCityBase")
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: proxy.size.width, height: proxy.size.height)
                                    .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.5)
                                    .clipped()
                            }
                        }

                        if liveManager.config.showCityEffects {
                            TwilightCityEffectsCanvas(showHighwayCars: liveManager.config.showHighwayCarsInSelect)
                        }
                    }
                    .ignoresSafeArea(.all)

                    CharacterSelectOverlay(
                        loadout: $activeLoadout,
                        onOpenLiveHub: { showLiveHub = true }
                    ) { enteredName, chosenLoadout in
                        activeLoadout = chosenLoadout
                        withAnimation(.easeInOut(duration: 0.22)) {
                            route = .brickLobby(playerName: enteredName)
                        }
                    }
                    .ignoresSafeArea(.all)
                }
                .transition(.opacity)

            case .brickLobby(let playerName):
                BrickLobbyView(
                    playerName: playerName,
                    loadout: activeLoadout,
                    onExitToSelect: {
                        withAnimation(.easeInOut(duration: 0.22)) {
                            route = .characterSelect
                        }
                    },
                    onOpenLiveHub: {
                        showLiveHub = true
                    }
                )
                .transition(.opacity)
            }

            if showLiveHub {
                LiveAssetsHubView(activeLoadout: $activeLoadout) {
                    showLiveHub = false
                }
                .transition(.opacity)
                .zIndex(99)
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.all)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .all)
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            // Tự động nạp nóng mọi ảnh/JSON người dùng vừa thả vào app Tệp trên iPhone
            liveManager.reloadAll(silent: true)
        }
    }
}
