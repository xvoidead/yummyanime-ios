import SwiftUI

struct AnimeDetailContentView: View {
    let anime: Anime
    let videos: [AnimeVideo]
    let sourceGroups: [VideoSourceGroup]
    let isLoadingVideos: Bool
    let videoError: String?
    let onRetryVideos: () -> Void
    let onPlay: (AnimeVideo) -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                AnimeDetailHero(anime: anime)
                AnimeMetadataRow(anime: anime)

                if !anime.genreNames.isEmpty {
                    ScrollView(.horizontal) {
                        HStack(spacing: 8) {
                            ForEach(anime.genreNames, id: \.self) { genre in
                                Text(genre)
                                    .font(.caption.weight(.medium))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 8)
                                    .background(YummyAnimeStyle.surfaceRaised, in: Capsule())
                            }
                        }
                    }
                    .scrollIndicators(.hidden)
                }

                if let description = anime.description, !description.isEmpty {
                    Text(description)
                        .font(.body)
                        .foregroundStyle(.white.opacity(0.82))
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                }

                HStack(alignment: .firstTextBaseline) {
                    Text("Серии").font(.title3.weight(.bold))
                    Spacer()
                    if isLoadingVideos { ProgressView().tint(YummyAnimeStyle.brandRed).scaleEffect(0.85) }
                }
                .padding(.top, 5)

                if let videoError {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Не удалось загрузить серии").font(.subheadline.weight(.semibold))
                        Text(videoError).font(.footnote).foregroundStyle(YummyAnimeStyle.muted)
                        Button("Повторить", action: onRetryVideos)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(YummyAnimeStyle.brandRed)
                    }
                    .padding(14)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(YummyAnimeStyle.surface, in: RoundedRectangle(cornerRadius: 16))
                } else if !isLoadingVideos && videos.isEmpty {
                    Text("Серии пока не добавлены.")
                        .font(.subheadline).foregroundStyle(YummyAnimeStyle.muted)
                }

                ForEach(sourceGroups) { group in
                    EpisodeSourceGroupView(group: group, onPlay: onPlay)
                }

                if !videos.isEmpty {
                    Text("Видео воспроизводится сторонним плеером. Доступность зависит от источника.")
                        .font(.caption).foregroundStyle(YummyAnimeStyle.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 2)
                }
            }
            .padding(.horizontal, 18)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .background(YummyAnimeStyle.background.ignoresSafeArea())
    }
}
