import SwiftUI

struct AnimeDetailView: View {
    @EnvironmentObject private var library: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let anime: Anime

    @State private var details: Anime?
    @State private var videos: [AnimeVideo] = []
    @State private var isValidating = true
    @State private var isLoadingVideos = false
    @State private var selectedVideo: AnimeVideo?
    @State private var detailError: String?
    @State private var videoError: String?
    @State private var isAgeRestricted = false

    private var currentAnime: Anime { details ?? anime }
    private var sourceGroups: [VideoSourceGroup] {
        Dictionary(grouping: videos) { "\($0.dubbing)|\($0.playerName)" }
            .values
            .map { group in
                let first = group[0]
                return VideoSourceGroup(
                    dubbing: first.dubbing,
                    player: first.playerName,
                    episodes: group.sorted { $0.episodeSortValue < $1.episodeSortValue }
                )
            }
            .sorted {
                if $0.dubbing != $1.dubbing { return $0.dubbing < $1.dubbing }
                return $0.player < $1.player
            }
    }

    var body: some View {
        NavigationStack {
            Group {
                if isValidating {
                    ProgressView("Проверяем карточку аниме…")
                        .tint(YummyAnimeStyle.brandRed)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else if isAgeRestricted {
                    ContentUnavailableView(
                        "Тайтл недоступен",
                        systemImage: "lock.fill",
                        description: Text("В приложении доступны тайтлы с маркировкой до PG-13 включительно.")
                    )
                } else if let detailError {
                    ContentUnavailableView(
                        "Не получилось проверить тайтл",
                        systemImage: "wifi.exclamationmark",
                        description: Text(detailError)
                    )
                    .overlay(alignment: .bottom) {
                        Button("Попробовать снова") { Task { await loadDetails() } }
                            .buttonStyle(.borderedProminent)
                            .tint(YummyAnimeStyle.brandRed)
                            .padding(.bottom, 40)
                    }
                } else if let details {
                    AnimeDetailContentView(
                        anime: details,
                        videos: videos,
                        sourceGroups: sourceGroups,
                        isLoadingVideos: isLoadingVideos,
                        videoError: videoError,
                        onRetryVideos: { Task { await loadVideos() } },
                        onPlay: { selectedVideo = $0 }
                    )
                }
            }
            .background(YummyAnimeStyle.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Закрыть", systemImage: "xmark") { dismiss() }
                        .labelStyle(.iconOnly)
                        .accessibilityLabel("Закрыть карточку")
                }
                if !isValidating && !isAgeRestricted && detailError == nil {
                    ToolbarItem(placement: .primaryAction) {
                        Button { library.toggle(currentAnime) } label: {
                            Image(systemName: library.contains(currentAnime) ? "heart.fill" : "heart")
                                .foregroundStyle(library.contains(currentAnime) ? YummyAnimeStyle.brandRed : .white)
                                .frame(minWidth: 44, minHeight: 44)
                        }
                        .accessibilityLabel(library.contains(currentAnime) ? "Убрать из избранного" : "Добавить в избранное")
                    }
                }
            }
            .toolbarBackground(YummyAnimeStyle.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .task { await loadDetails() }
            .fullScreenCover(item: $selectedVideo) { video in
                if let url = video.safePlayerURL {
                    YummyAnimePlayerView(url: url, title: "Серия \(video.episodeLabel)")
                } else {
                    ContentUnavailableView(
                        "Плеер недоступен",
                        systemImage: "play.slash",
                        description: Text("Сервис не вернул безопасную HTTPS-ссылку на эту серию.")
                    )
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    @MainActor private func loadDetails() async {
        isValidating = true
        detailError = nil
        videoError = nil
        videos = []
        isAgeRestricted = false
        defer { isValidating = false }

        do {
            let freshAnime = try await AnimeAPI.anime(id: anime.id)
            details = freshAnime
            guard freshAnime.ageValue <= 3 else {
                isAgeRestricted = true
                return
            }
            await loadVideos()
        } catch {
            detailError = error.localizedDescription
        }
    }

    @MainActor private func loadVideos() async {
        isLoadingVideos = true
        videoError = nil
        defer { isLoadingVideos = false }
        do {
            videos = try await AnimeAPI.videos(for: anime.id)
                .filter { $0.safePlayerURL != nil }
        } catch {
            videoError = error.localizedDescription
        }
    }
}
