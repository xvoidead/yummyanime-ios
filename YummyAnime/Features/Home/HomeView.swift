import Foundation
import SwiftUI

struct HomeView: View {
    @EnvironmentObject private var library: LibraryStore
    @EnvironmentObject private var account: AccountStore
    @EnvironmentObject private var navigation: AppNavigation
    @StateObject private var viewModel = HomeViewModel()
    @StateObject private var scheduleViewModel = ScheduleViewModel()

    let onAccountTap: () -> Void
    let onSearchTap: () -> Void

    var body: some View {
        NavigationStack(path: $navigation.homePath) {
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 18) {
                        if viewModel.isLoading && viewModel.trending.isEmpty {
                            HomeSkeleton()
                        } else if let message = viewModel.errorMessage, viewModel.trending.isEmpty {
                            ErrorStateView(message: message) {
                                Task { await viewModel.refresh() }
                            }
                            .padding(.top, 40)
                        } else {
                            if !heroItems.isEmpty {
                                heroCarousel
                            }

                            if !library.continueWatching.isEmpty {
                                VStack(alignment: .leading, spacing: 12) {
                                    SectionHeader(
                                        title: "Продолжить просмотр",
                                        subtitle: "Вы остановились здесь",
                                        actionTitle: "Все"
                                    ) {
                                        navigation.selectedTab = 3
                                    }

                                    ScrollView(.horizontal, showsIndicators: false) {
                                        LazyHStack(spacing: 10) {
                                            ForEach(library.continueWatching) { entry in
                                                NavigationLink(value: AppRoute.animeID(id: entry.animeID, title: entry.title)) {
                                                    ContinueWatchingCard(entry: entry)
                                                }
                                                .buttonStyle(.plain)
                                            }
                                        }
                                        .padding(.horizontal, Theme.contentPadding)
                                    }
                                }
                            }

                            if !scheduleViewModel.itemsForSelectedDate.isEmpty {
                                upcomingEpisodesSection
                            }

                            if !viewModel.favoriteGenres.isEmpty && (!viewModel.genreRecommendations.isEmpty || viewModel.isLoadingRecommendations) {
                                personalGenreSection
                            }

                            if viewModel.trending.count > 12 {
                                AnimeHorizontalRow(
                                    title: "Ещё из сезона",
                                    subtitle: nil,
                                    actionTitle: "Каталог",
                                    action: { navigation.selectedTab = 1 },
                                    anime: Array(viewModel.trending.dropFirst(12))
                                )
                            }

                            if !viewModel.ongoing.isEmpty {
                                OngoingWideRow(
                                    title: "Сейчас выходят",
                                    subtitle: nil,
                                    actionTitle: "График",
                                    action: { navigation.selectedTab = 2 },
                                    anime: viewModel.ongoing
                                )
                            }

                            if !viewModel.fresh.isEmpty {
                                AnimeHorizontalRow(
                                    title: "Последние добавления",
                                    subtitle: nil,
                                    anime: viewModel.fresh
                                )
                            }
                        }

                        HomeFooter()
                }
                .padding(.bottom, Theme.tabBarClearance)
            }
            .background(Theme.background.ignoresSafeArea())
            .safeAreaInset(edge: .top, spacing: 0) {
                SiteTopBar(
                    onAccountTap: onAccountTap,
                    onSearchTap: onSearchTap
                )
            }
            .toolbar(.hidden, for: .navigationBar)
            .toolbar(.hidden, for: .tabBar)
            .navigationDestination(for: AppRoute.self) { route in
                switch route {
                case .anime(let anime):
                    AnimeDetailView(anime: anime)
                case .animeID(let id, let title):
                    AnimeDetailLoaderView(animeID: id, title: title)
                }
            }
            .refreshable {
                async let main: Void = viewModel.refresh()
                async let schedule: Void = scheduleViewModel.refresh()
                async let personal: Void = viewModel.loadPersonalRecommendations(
                    library: library,
                    userID: account.profile?.id,
                    force: true
                )
                _ = await (main, schedule, personal)
            }
            .task {
                async let main: Void = viewModel.loadIfNeeded()
                async let schedule: Void = scheduleViewModel.loadIfNeeded()
                async let personal: Void = viewModel.loadPersonalRecommendations(
                    library: library,
                    userID: account.profile?.id
                )
                _ = await (main, schedule, personal)
            }
            .onChange(of: account.profile?.id) { _, newID in
                Task {
                    await viewModel.loadPersonalRecommendations(
                        library: library,
                        userID: newID,
                        force: true
                    )
                }
            }
            .onChange(of: library.items.count) { _, _ in
                Task {
                    await viewModel.loadPersonalRecommendations(
                        library: library,
                        userID: account.profile?.id
                    )
                }
            }
            .onChange(of: library.cachedGenresByAnimeID.count) { _, _ in
                Task {
                    await viewModel.loadPersonalRecommendations(
                        library: library,
                        userID: account.profile?.id
                    )
                }
            }
        }
    }

    @ViewBuilder
    private var personalGenreSection: some View {
        let selected = viewModel.selectedGenre
        let selectedSlug = selected?.genreSlug

        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: "Для вас",
                subtitle: selected.map { "Основной жанр: \($0.title)" },
                actionTitle: selectedSlug != nil ? "Все" : nil
            ) {
                if let slug = selectedSlug {
                    navigation.openCatalog(genreHref: slug)
                }
            }

            if viewModel.favoriteGenres.count > 1 {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(viewModel.favoriteGenres) { stat in
                            let isSelected = selected?.id == stat.id
                            Button {
                                Task {
                                    await viewModel.selectRecommendedGenre(
                                        stat,
                                        knownIDs: library.knownAnimeIDs
                                    )
                                }
                            } label: {
                                HStack(spacing: 6) {
                                    Text(stat.title)
                                        .font(.app(12.5, weight: isSelected ? .bold : .semibold))
                                        .foregroundStyle(isSelected ? Color.white : Theme.textPrimary)

                                    Text("\(stat.count)")
                                        .font(.app(10.5, weight: .bold))
                                        .foregroundStyle(isSelected ? Color.white.opacity(0.85) : Theme.textTertiary)
                                        .padding(.horizontal, 6)
                                        .padding(.vertical, 1.5)
                                        .background(
                                            Capsule()
                                                .fill(isSelected ? Color.white.opacity(0.20) : Color.white.opacity(0.08))
                                        )
                                }
                                                .padding(.horizontal, 9)
                                                .frame(height: 30)
                                                .background(isSelected ? Theme.brand : Theme.surfaceRaised, in: RoundedRectangle(cornerRadius: 4))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal, Theme.contentPadding)
                }
            }

            if viewModel.isLoadingRecommendations && viewModel.genreRecommendations.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 11) {
                        ForEach(0..<4, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: Theme.posterRadius, style: .continuous)
                                .fill(Theme.surface)
                                .frame(width: 128, height: 184)
                        }
                    }
                    .padding(.horizontal, Theme.contentPadding)
                }
            } else if !viewModel.genreRecommendations.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    LazyHStack(alignment: .top, spacing: 11) {
                        ForEach(viewModel.genreRecommendations) { item in
                            NavigationLink(value: AppRoute.anime(item)) {
                                AnimePosterCard(
                                    anime: item,
                                    width: 128,
                                    listKind: library.listKind(for: item.id),
                                    isFavorite: library.isFavorite(item.id)
                                )
                            }
                            .buttonStyle(.plain)
                            .contextMenu {
                                AnimeLibraryContextMenu(anime: item)
                            }
                        }
                    }
                    .padding(.horizontal, Theme.contentPadding)
                }
            }
        }
    }

    private var heroItems: [Anime] {
        Array(viewModel.trending.prefix(12))
    }

    private var heroCarousel: some View {
        VStack(spacing: 0) {
            SectionHeader(
                title: viewModel.seasonTitle,
                actionTitle: "Все",
                action: { navigation.selectedTab = 1 }
            )

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 8) {
                    ForEach(heroItems) { item in
                        NavigationLink(value: AppRoute.anime(item)) {
                            AnimePosterCard(
                                anime: item,
                                width: 132,
                                listKind: library.listKind(for: item.id),
                                isFavorite: library.isFavorite(item.id)
                            )
                        }
                        .buttonStyle(.plain)
                        .contextMenu { AnimeLibraryContextMenu(anime: item) }
                    }
                }
                .padding(.horizontal, Theme.contentPadding)
            }
        }
        .padding(.top, 6)
    }

    private var upcomingEpisodesSection: some View {
        VStack(spacing: 0) {
            SectionHeader(
                title: "Ближайшие серии",
                actionTitle: "Расписание",
                action: { navigation.selectedTab = 2 }
            )

            LazyVStack(spacing: 1) {
                ForEach(Array(scheduleViewModel.itemsForSelectedDate.prefix(4))) { item in
                    NavigationLink(value: AppRoute.animeID(id: item.animeID, title: item.title)) {
                        HStack(spacing: 10) {
                            RemoteImage(url: item.poster?.thumbnailURL)
                                .frame(width: 38, height: 52)
                                .clipped()

                            VStack(alignment: .leading, spacing: 3) {
                                Text(item.title)
                                    .font(.app(13, weight: .semibold))
                                    .foregroundStyle(Theme.textPrimary)
                                    .lineLimit(1)
                                Text(item.upcomingEpisodeText ?? "Новый эпизод")
                                    .font(.app(11, weight: .regular))
                                    .foregroundStyle(Theme.textSecondary)
                            }

                            Spacer(minLength: 4)
                            Text(item.airTimeText ?? "")
                                .font(.app(12, weight: .semibold))
                                .monospacedDigit()
                                .foregroundStyle(Theme.textPrimary)
                        }
                        .padding(.horizontal, Theme.contentPadding)
                        .padding(.vertical, 7)
                        .background(Theme.surface)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }
}

private struct AnimeHorizontalRow: View {
    @EnvironmentObject private var library: LibraryStore

    let title: String
    let subtitle: String?
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    let anime: [Anime]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: title,
                subtitle: subtitle,
                actionTitle: actionTitle,
                action: action
            )

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 11) {
                    ForEach(anime) { item in
                        NavigationLink(value: AppRoute.anime(item)) {
                            AnimePosterCard(
                                anime: item,
                                width: 128,
                                listKind: library.listKind(for: item.id),
                                isFavorite: library.isFavorite(item.id)
                            )
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            AnimeLibraryContextMenu(anime: item)
                        }
                    }
                }
                .padding(.horizontal, Theme.contentPadding)
            }
        }
    }
}

private struct OngoingWideRow: View {
    @EnvironmentObject private var library: LibraryStore

    let title: String
    let subtitle: String?
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil
    let anime: [Anime]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            SectionHeader(
                title: title,
                subtitle: subtitle,
                actionTitle: actionTitle,
                action: action
            )

            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(spacing: 12) {
                    ForEach(anime) { item in
                        NavigationLink(value: AppRoute.anime(item)) {
                            CinemaWideCard(
                                anime: item,
                                listKind: library.listKind(for: item.id),
                                isFavorite: library.isFavorite(item.id)
                            )
                        }
                        .buttonStyle(.plain)
                        .contextMenu {
                            AnimeLibraryContextMenu(anime: item)
                        }
                    }
                }
                .padding(.horizontal, Theme.contentPadding)
            }
        }
    }
}

private struct HomeSkeleton: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 18) {
            SectionHeader(title: "Загружаем сезон", actionTitle: nil)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(0..<5, id: \.self) { _ in
                        PosterSkeleton().frame(width: 132)
                    }
                }
                .padding(.horizontal, Theme.contentPadding)
            }

            ForEach(0..<2, id: \.self) { _ in
                RoundedRectangle(cornerRadius: Theme.cardRadius)
                    .fill(Theme.surface)
                    .frame(height: 70)
                    .padding(.horizontal, Theme.contentPadding)
            }
        }
    }
}

private struct HomeFooter: View {
    var body: some View {
        VStack(spacing: 4) {
            Text("Данные и видео предоставлены yummyani.me")
                .font(.app(11, weight: .medium))
                .foregroundStyle(Theme.textTertiary)
            Text("Неофициальный клиент для личного использования")
                .font(.app(10, weight: .regular))
                .foregroundStyle(Theme.textTertiary.opacity(0.75))
            Text("Автор: xvoidead")
                .font(.app(10, weight: .semibold))
                .foregroundStyle(Theme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.top, 8)
    }
}
