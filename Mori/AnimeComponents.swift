import SwiftUI

struct HeroCard: View {
    let anime: Anime
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: anime.posterURL) { phase in
                if let image = phase.image { image.resizable().scaledToFill() }
                else { LinearGradient(colors: [MoriStyle.coral.opacity(0.48), MoriStyle.surface, .black], startPoint: .topLeading, endPoint: .bottomTrailing) }
            }
            .frame(maxWidth: .infinity).frame(height: 385).clipped()
            LinearGradient(colors: [.clear, .black.opacity(0.94)], startPoint: .center, endPoint: .bottom)
            LinearGradient(colors: [.black.opacity(0.28), .clear], startPoint: .topLeading, endPoint: .center)
            VStack(alignment: .leading, spacing: 10) {
                Text("ВЫБОР MORI").font(.system(size: 10, weight: .bold)).tracking(1.8).foregroundStyle(Color(red: 1, green: 0.7, blue: 0.63))
                Text(anime.displayTitle).font(.system(size: 29, weight: .heavy, design: .rounded)).tracking(-0.8).lineLimit(2)
                HStack(spacing: 8) {
                    if anime.ratingValue > 0 { Label(String(format: "%.1f", anime.ratingValue), systemImage: "star.fill").foregroundStyle(MoriStyle.lime) }
                    if let year = anime.year { Text("·  \(year)") }
                    if let age = anime.minAge?.title { Text("·  \(age)") }
                }.font(.system(size: 11, weight: .semibold)).foregroundStyle(.white.opacity(0.82))
                Text(anime.description ?? "Открой карточку, чтобы узнать больше.")
                    .font(.system(size: 12)).lineLimit(2).foregroundStyle(.white.opacity(0.76)).lineSpacing(2)
                HStack(spacing: 8) {
                    Label("Подробнее", systemImage: "play.fill").font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.black).padding(.horizontal, 15).padding(.vertical, 11)
                        .background(MoriStyle.coral, in: RoundedRectangle(cornerRadius: 13))
                    Text(anime.genreNames.prefix(2).joined(separator: " · ")).font(.system(size: 10, weight: .medium)).foregroundStyle(.white.opacity(0.8)).lineLimit(1)
                }.padding(.top, 2)
            }.padding(20)
        }
        .frame(height: 385).clipShape(RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(.white.opacity(0.08), lineWidth: 1))
    }
}

struct AnimePosterCard: View {
    @EnvironmentObject private var library: LibraryStore
    let anime: Anime
    var width: CGFloat? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            ZStack(alignment: .bottomLeading) {
                AsyncImage(url: anime.posterURL) { phase in
                    if let image = phase.image { image.resizable().scaledToFill() }
                    else { posterFallback }
                }
                .frame(maxWidth: .infinity).frame(height: cardHeight).clipped()
                LinearGradient(colors: [.clear, .black.opacity(0.78)], startPoint: .center, endPoint: .bottom)
                HStack(alignment: .bottom) {
                    Text(anime.type?.shortname ?? anime.type?.name ?? "Аниме")
                        .font(.system(size: 9, weight: .semibold)).padding(.horizontal, 8).padding(.vertical, 6)
                        .background(.black.opacity(0.55), in: Capsule())
                    Spacer()
                    Button { library.toggle(anime) } label: {
                        Image(systemName: library.contains(anime) ? "heart.fill" : "heart")
                            .font(.system(size: 13, weight: .semibold)).foregroundStyle(library.contains(anime) ? MoriStyle.coral : .white)
                            .frame(width: 31, height: 31).background(.black.opacity(0.55), in: Circle())
                    }.buttonStyle(.plain)
                }.padding(9)
                if anime.ratingValue > 0 {
                    HStack(spacing: 3) { Image(systemName: "star.fill"); Text(String(format: "%.1f", anime.ratingValue)) }
                        .font(.system(size: 9, weight: .bold)).foregroundStyle(MoriStyle.lime)
                        .padding(.horizontal, 8).padding(.vertical, 6).background(.black.opacity(0.62), in: Capsule())
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing).padding(9)
                }
            }
            .frame(height: cardHeight).clipShape(RoundedRectangle(cornerRadius: 15))
            Text(anime.displayTitle).font(.system(size: 12, weight: .bold, design: .rounded)).lineLimit(2).multilineTextAlignment(.leading)
            Text(anime.genreNames.prefix(2).joined(separator: " · "))
                .font(.system(size: 10)).foregroundStyle(MoriStyle.muted).lineLimit(1)
        }
        .frame(width: width)
        .contentShape(Rectangle())
    }

    private var cardHeight: CGFloat { width == nil ? 238 : 205 }
    private var posterFallback: some View {
        LinearGradient(colors: [MoriStyle.coral.opacity(0.38), MoriStyle.surfaceRaised, .black], startPoint: .topLeading, endPoint: .bottomTrailing)
            .overlay(Image(systemName: "sparkles").font(.system(size: 27)).foregroundStyle(.white.opacity(0.4)))
    }
}
