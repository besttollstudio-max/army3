import SwiftUI

struct GameFullScreenView: View {
    var body: some View {
        ZStack {
            // Nen du phong
            TwilightPalette.bg
                .ignoresSafeArea(.all)

            // Lop nen thanh pho hoang hon + hieu ung 60 FPS (khong bi co khi mo ban phim)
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

            // Lop giao dien khung chon nhan vat (o vuong xanh trong + nut bam doi mau cam)
            CharacterSelectOverlay()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.container, edges: .all)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .all)
    }
}
