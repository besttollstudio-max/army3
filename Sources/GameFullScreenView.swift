import SwiftUI

struct GameFullScreenView: View {
    var body: some View {
        ZStack {
            CyberPalette.bg
                .ignoresSafeArea(.all)

            GeometryReader { proxy in
                Image("CyberSkyFarCity")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.5)
                    .clipped()
            }
            .ignoresSafeArea(.all)

            CyberFarEffectsCanvas()
                .ignoresSafeArea(.all)

            GeometryReader { proxy in
                Image("CyberMidForeCity")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.5)
                    .clipped()
            }
            .ignoresSafeArea(.all)

            CyberNearEffectsCanvas()
                .ignoresSafeArea(.all)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.all)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .all)
    }
}
