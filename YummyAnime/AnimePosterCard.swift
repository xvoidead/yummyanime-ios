import SwiftUI

struct AnimePosterCard: View {
    @EnvironmentObject private var library: LibraryStore
    let anime: Anime
    var width: CGFloat? = nil
    let onSelect: () -> Void

    private var posterHeight: CGFloat { width == nil ? 238 : 205 }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Button(action: onSelect) {
                VStack(alignment: .leading, spacing: 8) {
                    poster
                    Text(anime.displayTitle)
                        .font(.subheadline.weight(.semibold))
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                        .foregroundStyle(.white)
                    if !anime.genreNames.isEmpty {
                        Text(anime.genreNames.prefix(2).joined(separator: " · "))
                            .font(.caption)
                            .foregroundStyle(YummyAnimeStyle.muted)
                            .lineLimit(1)
                    }
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Открыть \(anime.displayTitle)")

            Button { library.toggle(anime) } label: {
                Image(systemName: library.contains(anime) ? "heart.fill" : "heart")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(library.contains(anime) ? YummyAnimeStyle.brandRed : .white)
                    .frame(width: 44, height: 44)
                    .background(.black.opacity(0.58), in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .padding(5)
            .accessibilityLabel(library.contains(anime) ? "Убрать из избранного" : "Добавить в избранное")
            .accessibilityHint(anime.displayTitle)
        }
        .frame(width: width)
    }

    private var poster: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: anime.posterURL) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else {
                    Rectangle().fill(YummyAnimeStyle.surfaceRaised)
                        .overlay {
                            Image(systemName: "sparkles")
                                .font(.system(size: 24, weight: .light))
                                .foregroundStyle(.white.opacity(0.3))
                        }
                }
            }
            .frame(maxWidth: .infinity)
            .frame(height: posterHeight)
            .clipped()

            if anime.ratingValue > 0 {
                Label(String(format: "%.1f", anime.ratingValue), systemImage: "star.fill")
                    .font(.caption2.weight(.bold))
                    .foregroundStyle(YummyAnimeStyle.lime)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 6)
                    .background(.black.opacity(0.7), in: Capsule())
                    .padding(9)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityHidden(true)
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(.white.opacity(0.07), lineWidth: 1)
        }
    }
}
