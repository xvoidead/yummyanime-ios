import SwiftUI

struct YummyAnimeRootView: View {
    @EnvironmentObject private var library: LibraryStore
    @State private var selectedTab: YummyAnimeTab = .home
    @State private var anime: [Anime] = []
    @State private var isCatalogLoading = true
    @State private var catalogError: String?
    @State private var selectedAnime: Anime?

    private var safeAnime: [Anime] { anime.filter { $0.ageValue <= 3 } }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack {
                YummyAnimeHomeScreen(
                    anime: safeAnime,
                    isLoading: isCatalogLoading,
                    errorMessage: catalogError,
                    onSelect: { selectedAnime = $0 },
                    onOpenCatalog: { selectedTab = .catalog },
                    onRefresh: loadCatalog
                )
            }
            .tabItem { Label("Главная", systemImage: "house.fill") }
            .tag(YummyAnimeTab.home)

            NavigationStack {
                YummyAnimeCatalogScreen(
                    popularAnime: safeAnime,
                    isPopularLoading: isCatalogLoading,
                    popularError: catalogError,
                    onSelect: { selectedAnime = $0 },
                    onRefresh: loadCatalog
                )
            }
            .tabItem { Label("Каталог", systemImage: "square.grid.2x2.fill") }
            .tag(YummyAnimeTab.catalog)

            NavigationStack {
                YummyAnimeScheduleScreen { selectedAnime = $0 }
            }
            .tabItem { Label("Расписание", systemImage: "calendar") }
            .tag(YummyAnimeTab.schedule)

            NavigationStack { YummyAnimeLibraryScreen { selectedAnime = $0 } }
                .tabItem { Label("Моё", systemImage: "heart.fill") }
                .tag(YummyAnimeTab.library)
        }
        .tint(YummyAnimeStyle.brandRed)
        .task { await loadCatalog() }
        .sheet(item: $selectedAnime) { item in
            AnimeDetailView(anime: item)
                .environmentObject(library)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
    }

    @MainActor private func loadCatalog() async {
        isCatalogLoading = true
        defer { isCatalogLoading = false }
        do {
            anime = try await AnimeAPI.popular()
            catalogError = nil
        } catch {
            catalogError = error.localizedDescription
        }
    }
}
