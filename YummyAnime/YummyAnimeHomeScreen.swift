import SwiftUI

struct YummyAnimeHomeScreen: View {
    let anime: [Anime]
    let isLoading: Bool
    let errorMessage: String?
    let onSelect: (Anime) -> Void
    let onOpenCatalog: () -> Void
    let onRefresh: () async -> Void
    @State private var isAboutPresented = false

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 24) {
                HStack(spacing: 10) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 12).fill(YummyAnimeStyle.brandRed).frame(width: 36, height: 36)
                        Image(systemName: "play.fill").font(.system(size: 13, weight: .black)).foregroundStyle(.white)
                    }
                    Text("YummyAnime")
                        .font(.system(size: 22, weight: .heavy, design: .rounded))
                        .tracking(-0.7)
                    Spacer()
                    Button(action: onOpenCatalog) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(.white)
                            .frame(width: 44, height: 44)
                            .background(YummyAnimeStyle.surfaceRaised, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Открыть поиск")
                    Button { isAboutPresented = true } label: {
                        Image(systemName: "info.circle")
                            .font(.system(size: 17, weight: .semibold))
                            .foregroundStyle(YummyAnimeStyle.muted)
                            .frame(width: 44, height: 44)
                            .background(YummyAnimeStyle.surfaceRaised, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("О приложении")
                }

                if let featured = anime.first {
                    Button { onSelect(featured) } label: { HeroCard(anime: featured) }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Открыть \(featured.displayTitle)")
                } else if isLoading {
                    HeroPlaceholder()
                } else if let errorMessage {
                    RetryStateView(
                        title: "Каталог не загрузился",
                        message: errorMessage,
                        retry: { Task { await onRefresh() } }
                    )
                } else {
                    EmptyStateView(
                        title: "Пока нет доступных тайтлов",
                        subtitle: "Попробуй обновить каталог позже."
                    )
                }

                HStack(alignment: .firstTextBaseline) {
                    Text("Популярное")
                    .font(.system(.title2, design: .rounded).weight(.bold))
                        .tracking(-0.4)
                    Spacer()
                    Button("Каталог", action: onOpenCatalog)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(YummyAnimeStyle.brandRed)
                }

                if isLoading && anime.isEmpty {
                    PosterShelfPlaceholder()
                } else if anime.count > 1 {
                    ScrollView(.horizontal) {
                        HStack(alignment: .top, spacing: 14) {
                            ForEach(Array(anime.dropFirst().prefix(14))) { item in
                                AnimePosterCard(anime: item, width: 146) { onSelect(item) }
                            }
                        }
                        .padding(.horizontal, 1)
                    }
                    .scrollIndicators(.hidden)
                    .contentMargins(.trailing, -18)
                }

                if let errorMessage, !anime.isEmpty {
                    Text("Не удалось обновить каталог. Показаны последние загруженные тайтлы.")
                        .font(.footnote)
                        .foregroundStyle(YummyAnimeStyle.muted)
                        .accessibilityHint(errorMessage)
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .refreshable { await onRefresh() }
        .background(YummyAnimeStyle.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .sheet(isPresented: $isAboutPresented) {
            YummyAnimeAboutView()
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
    }
}
