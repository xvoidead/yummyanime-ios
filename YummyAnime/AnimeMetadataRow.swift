import SwiftUI

struct AnimeMetadataRow: View {
    let anime: Anime

    var body: some View {
        HStack(spacing: 8) {
            Text(anime.type?.name ?? "Аниме")
            if let year = anime.year { Text("· \(year)") }
            if let age = anime.minAge?.title { Text("· \(age)") }
            Spacer(minLength: 0)
            if anime.ratingValue > 0 {
                Label(String(format: "%.1f", anime.ratingValue), systemImage: "star.fill")
                    .foregroundStyle(YummyAnimeStyle.lime)
            }
        }
        .font(.caption.weight(.medium))
        .foregroundStyle(YummyAnimeStyle.muted)
    }
}
