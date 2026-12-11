import SwiftUI

struct YummyAnimeLibraryScreen: View {
    @EnvironmentObject private var library: LibraryStore
    let onSelect: (Anime) -> Void

    private var safeFavorites: [Anime] { library.favoriteAnime.filter { $0.ageValue <= 3 } }
    private var columns: [GridItem] { [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)] }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                Text("Избранное")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .tracking(-0.7)
                Text("Сохранено на этом устройстве")
                    .font(.subheadline).foregroundStyle(YummyAnimeStyle.muted)

                if safeFavorites.isEmpty {
                    EmptyStateView(
                        title: "Здесь пока пусто",
                        subtitle: "Добавляй тайтлы в избранное кнопкой с сердцем."
                    )
                } else {
                    LazyVGrid(columns: columns, alignment: .center, spacing: 20) {
                        ForEach(safeFavorites) { anime in
                            AnimePosterCard(anime: anime) { onSelect(anime) }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .background(YummyAnimeStyle.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }
}
