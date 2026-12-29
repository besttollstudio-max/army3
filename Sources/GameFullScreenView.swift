import SwiftUI

struct GameFullScreenView: View {
    var body: some View {
        ZStack {
            TwilightPalette.bg
                .ignoresSafeArea(.all)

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

            CharacterSelectOverlay()
                .ignoresSafeArea(.all)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.all)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .all)
    }
}
