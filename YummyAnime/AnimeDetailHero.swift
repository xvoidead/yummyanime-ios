import SwiftUI

struct AnimeDetailHero: View {
    let anime: Anime

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: anime.posterURL) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else {
                    Rectangle().fill(YummyAnimeStyle.surfaceRaised)
                        .overlay {
                            Image(systemName: "sparkles")
                                .font(.system(size: 28, weight: .light))
                                .foregroundStyle(.white.opacity(0.28))
                        }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 285)
            .clipped()
            .accessibilityHidden(true)

            LinearGradient(colors: [.clear, YummyAnimeStyle.background.opacity(0.92)], startPoint: .center, endPoint: .bottom)
            Text(anime.displayTitle)
                .font(.system(.title, design: .rounded).weight(.heavy))
                .tracking(-0.6)
                .lineLimit(3)
                .padding(18)
        }
        .frame(height: 285)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay {
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(.white.opacity(0.08), lineWidth: 1)
        }
        .padding(.top, 8)
    }
}
