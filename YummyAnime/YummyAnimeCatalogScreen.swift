import SwiftUI

struct YummyAnimeCatalogScreen: View {
    let popularAnime: [Anime]
    let isPopularLoading: Bool
    let popularError: String?
    let onSelect: (Anime) -> Void
    let onRefresh: () async -> Void

    @State private var searchText = ""
    @State private var searchResults: [Anime] = []
    @State private var isSearching = false
    @State private var searchError: String?
    @State private var retryID = 0

    private var query: String { searchText.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var taskID: String { "\(query)-\(retryID)" }
    private var results: [Anime] { query.isEmpty ? popularAnime : searchResults }
    private var columns: [GridItem] { [GridItem(.flexible(), spacing: 14), GridItem(.flexible(), spacing: 14)] }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 18) {
                Text("Каталог")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .tracking(-0.7)

                HStack(spacing: 11) {
                    Image(systemName: "magnifyingglass").foregroundStyle(YummyAnimeStyle.muted)
                    TextField("Название аниме", text: $searchText)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                        .submitLabel(.search)
                        .foregroundStyle(.white)
                        .accessibilityLabel("Поиск аниме")
                    if !searchText.isEmpty {
                        Button { searchText = "" } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundStyle(YummyAnimeStyle.muted)
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Очистить поиск")
                    }
                }
                .padding(.leading, 14)
                .padding(.trailing, 5)
                .frame(minHeight: 50)
                .background(YummyAnimeStyle.surface, in: RoundedRectangle(cornerRadius: 15))

                if isSearching && !query.isEmpty {
                    PosterGridPlaceholder(columns: columns)
                } else if let searchError, !query.isEmpty {
                    RetryStateView(
                        title: "Поиск не сработал",
                        message: searchError,
                        retry: { retryID += 1 }
                    )
                } else if results.isEmpty {
                    if query.isEmpty && isPopularLoading {
                        PosterGridPlaceholder(columns: columns)
                    } else if query.isEmpty, let popularError {
                        RetryStateView(
                            title: "Каталог пока недоступен",
                            message: popularError,
                            retry: { Task { await onRefresh() } }
                        )
                    } else if query.isEmpty {
                        EmptyStateView(
                            title: "Каталог пока недоступен",
                            subtitle: "Попробуй обновить каталог позже."
                        )
                    } else {
                        EmptyStateView(
                            title: "Ничего не нашлось",
                            subtitle: "Попробуй другое название."
                        )
                    }
                } else {
                    LazyVGrid(columns: columns, alignment: .center, spacing: 20) {
                        ForEach(results) { item in
                            AnimePosterCard(anime: item) { onSelect(item) }
                        }
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 16)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .refreshable {
            if query.isEmpty { await onRefresh() }
            else { retryID += 1 }
        }
        .background(YummyAnimeStyle.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task(id: taskID) { await searchCatalog() }
    }

    @MainActor private func searchCatalog() async {
        guard !query.isEmpty else {
            searchResults = []
            searchError = nil
            isSearching = false
            return
        }

        isSearching = true
        searchError = nil
        do {
            try await Task.sleep(nanoseconds: 350_000_000)
            let fetchedResults = try await AnimeAPI.search(query)
            guard !Task.isCancelled else { return }
            searchResults = fetchedResults.filter { $0.ageValue <= 3 }
        } catch is CancellationError {
            return
        } catch {
            guard !Task.isCancelled else { return }
            searchResults = []
            searchError = error.localizedDescription
        }
        isSearching = false
    }
}
