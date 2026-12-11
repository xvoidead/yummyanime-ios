import SwiftUI

struct AnimeDetailView: View {
    @EnvironmentObject private var library: LibraryStore
    @Environment(\.dismiss) private var dismiss
    let anime: Anime
    @State private var videos: [AnimeVideo] = []
    @State private var isLoading = true
    @State private var selectedVideo: AnimeVideo?
    @State private var failed = false

    private var groupedVideos: [(String, [AnimeVideo])] {
        let groups = Dictionary(grouping: videos, by: \.dubbing)
        return groups.keys.sorted().map { ($0, groups[$0] ?? []) }
    }

    var body: some View {
        NavigationStack {
            ScrollView(showsIndicators: false) {
                VStack(alignment: .leading, spacing: 18) {
                    detailHero
                    HStack {
                        Label(anime.type?.name ?? "Аниме", systemImage: "sparkles")
                        if let year = anime.year { Text("·  \(year)") }
                        if let age = anime.minAge?.title { Text("·  \(age)") }
                        Spacer()
                        if anime.ratingValue > 0 { Label(String(format: "%.1f", anime.ratingValue), systemImage: "star.fill").foregroundStyle(MoriStyle.lime) }
                    }.font(.system(size: 11, weight: .medium)).foregroundStyle(MoriStyle.muted)
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 7) { ForEach(anime.genreNames, id: \.self) { Text($0).font(.system(size: 10, weight: .medium)).padding(.horizontal, 11).padding(.vertical, 8).background(MoriStyle.surfaceRaised, in: Capsule()) } }
                    }
                    Text(anime.description ?? "Описание пока не добавлено.")
                        .font(.system(size: 13)).foregroundStyle(.white.opacity(0.76)).lineSpacing(5)
                    HStack {
                        Text("Серии и озвучки").font(.system(size: 18, weight: .bold, design: .rounded))
                        Spacer()
                        if isLoading { ProgressView().tint(MoriStyle.coral).scaleEffect(0.8) }
                    }.padding(.top, 4)
                    if failed {
                        Text("Не удалось загрузить список серий. Попробуй позже.").font(.footnote).foregroundStyle(MoriStyle.muted)
                    } else if !isLoading && videos.isEmpty {
                        Text("Серии пока недоступны.").font(.footnote).foregroundStyle(MoriStyle.muted)
                    }
                    ForEach(groupedVideos, id: \.0) { dubbing, episodes in
                        VStack(alignment: .leading, spacing: 9) {
                            Text(dubbing).font(.system(size: 12, weight: .semibold)).foregroundStyle(.white.opacity(0.83))
                            Text(episodes.first?.playerName ?? "Встроенный плеер").font(.system(size: 10)).foregroundStyle(MoriStyle.muted)
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 72), spacing: 8)], alignment: .leading, spacing: 8) {
                                ForEach(episodes.prefix(48)) { video in
                                    Button { selectedVideo = video } label: {
                                        Text("Серия \(video.episodeLabel)").font(.system(size: 11, weight: .semibold))
                                            .foregroundStyle(.white).padding(.horizontal, 11).padding(.vertical, 10)
                                            .background(MoriStyle.surfaceRaised, in: RoundedRectangle(cornerRadius: 10))
                                    }.buttonStyle(.plain)
                                }
                            }
                        }.padding(14).background(MoriStyle.surface, in: RoundedRectangle(cornerRadius: 16))
                    }
                    Text("Плеер предоставляется сторонним сервисом. Его доступность зависит от этого сервиса.")
                        .font(.system(size: 10)).foregroundStyle(MoriStyle.muted).padding(.top, 5)
                }.padding(.horizontal, 18).padding(.bottom, 30)
            }
            .background(MoriStyle.background.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .topBarLeading) { Button("Готово") { dismiss() }.foregroundStyle(.white.opacity(0.85)) }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { library.toggle(anime) } label: { Image(systemName: library.contains(anime) ? "heart.fill" : "heart").foregroundStyle(library.contains(anime) ? MoriStyle.coral : .white) }
                }
            }
            .toolbarBackground(MoriStyle.background.opacity(0.95), for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .task { await loadVideos() }
            .fullScreenCover(item: $selectedVideo) { video in
                if let raw = video.iframeURL, let url = URL(string: raw), url.scheme == "https" {
                    MoriPlayerView(url: url, title: "Серия \(video.episodeLabel)")
                } else {
                    ContentUnavailableView("Плеер недоступен", systemImage: "play.slash", description: Text("Не получилось открыть эту серию."))
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    private var detailHero: some View {
        ZStack(alignment: .bottomLeading) {
            AsyncImage(url: anime.posterURL) { phase in
                if let image = phase.image { image.resizable().scaledToFill() }
                else { LinearGradient(colors: [MoriStyle.coral.opacity(0.4), MoriStyle.surface, .black], startPoint: .topLeading, endPoint: .bottomTrailing) }
            }.frame(maxWidth: .infinity).frame(height: 320).clipped()
            LinearGradient(colors: [.clear, MoriStyle.background], startPoint: .center, endPoint: .bottom)
            Text(anime.displayTitle).font(.system(size: 26, weight: .heavy, design: .rounded)).tracking(-0.6)
                .lineLimit(3).padding(18)
        }
        .frame(height: 320).clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(RoundedRectangle(cornerRadius: 20).stroke(.white.opacity(0.08), lineWidth: 1))
        .padding(.top, 8)
    }

    @MainActor private func loadVideos() async {
        do { videos = try await AnimeAPI.videos(for: anime.id); failed = false }
        catch { failed = true }
        isLoading = false
    }
}
