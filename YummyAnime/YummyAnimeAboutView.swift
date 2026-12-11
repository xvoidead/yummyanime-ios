import SwiftUI

struct YummyAnimeAboutView: View {
    var body: some View {
        VStack(spacing: 16) {
            Image("YummyAnimeSiteIcon")
                .resizable()
                .scaledToFit()
                .frame(width: 76, height: 76)
                .clipShape(RoundedRectangle(cornerRadius: 20))

            VStack(spacing: 5) {
                Text("YummyAnime")
                    .font(.title2.weight(.bold))
                Text("Аниме-каталог и просмотр серий")
                    .font(.subheadline)
                    .foregroundStyle(YummyAnimeStyle.muted)
            }

            HStack {
                Text("Автор")
                    .foregroundStyle(YummyAnimeStyle.muted)
                Spacer()
                Text("xvoidead")
                    .fontWeight(.semibold)
            }
            .font(.body)
            .padding(.horizontal, 18)
            .padding(.vertical, 14)
            .background(YummyAnimeStyle.surface, in: RoundedRectangle(cornerRadius: 16))
            .padding(.top, 4)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(YummyAnimeStyle.background.ignoresSafeArea())
    }
}
