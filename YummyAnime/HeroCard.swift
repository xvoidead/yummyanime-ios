import SwiftUI

struct HeroCard: View {
    let anime: Anime

    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: anime.posterURL) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else {
                    Rectangle().fill(YummyAnimeStyle.surfaceRaised)
                        .overlay(alignment: .topTrailing) {
                            Image(systemName: "sparkles")
                                .font(.system(size: 24, weight: .light))
                                .foregroundStyle(.white.opacity(0.28))
                                .padding(18)
                        }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: 340)
            .clipped()
            .accessibilityHidden(true)

            LinearGradient(
                colors: [.clear, .black.opacity(0.35), .black.opacity(0.94)],
                startPoint: .center,
                endPoint: .bottom
            )
            VStack(alignment: .leading, spacing: 9) {
                Text("ПОПУЛЯРНОЕ")
                    .font(.caption2.weight(.bold))
                    .tracking(1.4)
                    .foregroundStyle(YummyAnimeStyle.brandRed)
                Text(anime.displayTitle)
                    .font(.system(.title, design: .rounded).weight(.heavy))
                    .tracking(-0.7)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                HStack(spacing: 8) {
                    if anime.ratingValue > 0 {
                        Label(String(format: "%.1f", anime.ratingValue), systemImage: "star.fill")
                            .foregroundStyle(YummyAnimeStyle.lime)
                    }
                    if let year = anime.year { Text(String(year)) }
                    if let age = anime.minAge?.title { Text(age) }
                }
                .font(.caption.weight(.medium))
                .foregroundStyle(.white.opacity(0.82))

                HStack(spacing: 7) {
                    Image(systemName: "play.fill").font(.caption.weight(.bold))
                    Text("Открыть").font(.subheadline.weight(.bold))
                }
                .foregroundStyle(.black)
                .padding(.horizontal, 15)
                .padding(.vertical, 11)
                .background(YummyAnimeStyle.brandRed, in: RoundedRectangle(cornerRadius: 13))
                .padding(.top, 2)
            }
            .padding(20)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 340)
        .clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay {
            RoundedRectangle(cornerRadius: 24)
                .strokeBorder(.white.opacity(0.08), lineWidth: 1)
        }
        .contentShape(RoundedRectangle(cornerRadius: 24))
    }
}
