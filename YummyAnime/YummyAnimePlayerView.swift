import SwiftUI

struct YummyAnimePlayerView: View {
    @Environment(\.dismiss) private var dismiss
    let url: URL
    let title: String

    var body: some View {
        ZStack(alignment: .top) {
            Color.black.ignoresSafeArea()
            EmbeddedPlayer(url: url).ignoresSafeArea()
            HStack {
                Button { dismiss() } label: {
                    Image(systemName: "chevron.down").font(.system(size: 15, weight: .bold))
                        .foregroundStyle(.white).frame(width: 44, height: 44)
                        .background(.black.opacity(0.55), in: Circle())
                }
                .accessibilityLabel("Закрыть плеер")
                Spacer()
                Text(title).font(.footnote.weight(.semibold)).lineLimit(1)
                Spacer()
                Color.clear.frame(width: 44, height: 44)
            }.padding(.horizontal, 16).padding(.top, 12)
        }
        .statusBarHidden()
    }
}
