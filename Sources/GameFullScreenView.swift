import SwiftUI

struct GameFullScreenView: View {
    var body: some View {
        ZStack {
            // Nen du phong phong truong hop tai cham
            Color(red: 12.0 / 255.0, green: 14.0 / 255.0, blue: 18.0 / 255.0)
                .ignoresSafeArea(.all)

            // Lop anh nen tran vien tuyet doi (phu kin tai tho / Dynamic Island & Home Indicator)
            GeometryReader { proxy in
                Image("GameBackground")
                    .resizable()
                    .scaledToFill()
                    .frame(width: proxy.size.width, height: proxy.size.height)
                    .position(x: proxy.size.width * 0.5, y: proxy.size.height * 0.5)
                    .clipped()
            }
            .ignoresSafeArea(.all)

            // Lop nut bam & giao dien game se dat o day o buoc tiep theo
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .ignoresSafeArea(.all)
        .statusBarHidden(true)
        .persistentSystemOverlays(.hidden)
        .defersSystemGestures(on: .all)
    }
}
