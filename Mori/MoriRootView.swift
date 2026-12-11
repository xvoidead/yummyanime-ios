import SwiftUI

private enum MoriTab: Hashable { case home, catalog, schedule, library }

struct MoriRootView: View {
    @EnvironmentObject private var library: LibraryStore
    @State private var selectedTab: MoriTab = .home
    @State private var anime: [Anime] = []
    @State private var isLoading = true
    @State private var selectedAnime: Anime?
    @State private var searchText = ""
    @State private var loadFailed = false

    private var safeAnime: [Anime] { anime.filter { $0.ageValue <= 3 } }
    private var filteredAnime: [Anime] {
        guard !searchText.isEmpty else { return safeAnime }
        return safeAnime.filter {
            $0.displayTitle.localizedCaseInsensitiveContains(searchText) ||
            $0.genreNames.contains { $0.localizedCaseInsensitiveContains(searchText) }
        }
    }

    var body: some View {
        TabView(selection: $selectedTab) {
            NavigationStack { home }.tabItem { Label("Главная", systemImage: "house.fill") }.tag(MoriTab.home)
            NavigationStack { catalog }.tabItem { Label("Каталог", systemImage: "square.grid.2x2.fill") }.tag(MoriTab.catalog)
            NavigationStack { schedule }.tabItem { Label("Расписание", systemImage: "calendar") }.tag(MoriTab.schedule)
            NavigationStack { myList }.tabItem { Label("Моё", systemImage: "heart.fill") }.tag(MoriTab.library)
        }
        .tint(MoriStyle.coral)
        .task { await loadCatalog() }
        .sheet(item: $selectedAnime) { item in
            AnimeDetailView(anime: item)
                .environmentObject(library)
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(28)
        }
    }

    private var home: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 28) {
                header
                if let featured = safeAnime.first {
                    Button { selectedAnime = featured } label: { HeroCard(anime: featured) }
                        .buttonStyle(.plain)
                } else if isLoading { HeroPlaceholder() }
                HStack(alignment: .firstTextBaseline) {
                    VStack(alignment: .leading, spacing: 5) {
                        Text("ДЛЯ ТЕБЯ").font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1.7).foregroundStyle(MoriStyle.coral)
                        Text("Популярное сейчас").font(.system(size: 21, weight: .bold, design: .rounded))
                    }
                    Spacer()
                    Button("Весь каталог  →") { selectedTab = .catalog }
                        .font(.system(size: 12, weight: .semibold)).foregroundStyle(MoriStyle.coral)
                }
                if isLoading { cardLoadingRow }
                else if safeAnime.isEmpty { emptyState("Каталог пока недоступен", subtitle: "Проверь подключение и попробуй ещё раз.") }
                else { horizontalCards(safeAnime) }
                if loadFailed {
                    Text("Показаны примеры. Не получилось подключиться к каталогу.")
                        .font(.footnote).foregroundStyle(MoriStyle.muted)
                }
                Color.clear.frame(height: 8)
            }
            .padding(.horizontal, 18)
            .padding(.top, 12)
        }
        .background(MoriStyle.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
    }

    private var header: some View {
        HStack(spacing: 10) {
            ZStack {
                RoundedRectangle(cornerRadius: 12).fill(MoriStyle.coral).frame(width: 35, height: 35)
                Image(systemName: "sparkle").font(.system(size: 16, weight: .bold)).foregroundStyle(.black)
            }
            Text("mori").font(.system(size: 22, weight: .heavy, design: .rounded)).tracking(-0.7)
            Spacer()
            Button { selectedTab = .catalog } label: {
                Image(systemName: "magnifyingglass").font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(.white).frame(width: 42, height: 42)
                    .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 14))
            }
        }
    }

    private var catalog: some View {
        ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                pageHeading("Каталог", eyebrow: "НАЙДИ СВОЁ")
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass").foregroundStyle(MoriStyle.muted)
                    TextField("Название или жанр", text: $searchText).autocorrectionDisabled()
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 14).frame(height: 46)
                .background(MoriStyle.surface, in: RoundedRectangle(cornerRadius: 14))
                if isLoading { cardLoadingGrid }
                else if filteredAnime.isEmpty { emptyState("Ничего не нашлось", subtitle: "Попробуй другое название или жанр.") }
                else { LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                    ForEach(filteredAnime) { item in Button { selectedAnime = item } label: { AnimePosterCard(anime: item) }.buttonStyle(.plain) }
                } }
            }.padding(.horizontal, 18).padding(.top, 14).padding(.bottom, 28)
        }
        .background(MoriStyle.background.ignoresSafeArea())
        .navigationBarHidden(true)
    }

    private var myList: some View {
        let items = safeAnime.filter { library.favorites.contains($0.id) }
        return ScrollView(showsIndicators: false) {
            VStack(alignment: .leading, spacing: 18) {
                pageHeading("Моё", eyebrow: "ТВОЯ БИБЛИОТЕКА")
                Text("Избранное сохраняется на этом устройстве")
                    .font(.system(size: 12)).foregroundStyle(MoriStyle.muted)
                if items.isEmpty { emptyState("Здесь пока пусто", subtitle: "Сохраняй понравившиеся тайтлы кнопкой с сердцем.") }
                else { LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 20) {
                    ForEach(items) { item in Button { selectedAnime = item } label: { AnimePosterCard(anime: item) }.buttonStyle(.plain) }
                } }
            }.padding(.horizontal, 18).padding(.top, 18).padding(.bottom, 28)
        }
        .background(MoriStyle.background.ignoresSafeArea())
        .navigationBarHidden(true)
    }

    private var schedule: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                pageHeading("Расписание", eyebrow: "НЕ ПРОПУСТИ")
                Text("Премьеры и новые серии")
                    .font(.system(size: 13)).foregroundStyle(MoriStyle.muted)
                ForEach(["Сегодня", "Завтра", "Пятница", "Суббота", "Воскресенье"], id: \.self) { day in
                    HStack(spacing: 14) {
                        Image(systemName: "calendar.badge.clock").foregroundStyle(MoriStyle.coral)
                            .frame(width: 42, height: 42).background(MoriStyle.surfaceRaised, in: RoundedRectangle(cornerRadius: 13))
                        VStack(alignment: .leading, spacing: 4) {
                            Text(day).font(.system(size: 14, weight: .semibold))
                            Text("Новые серии появятся в течение дня").font(.system(size: 11)).foregroundStyle(MoriStyle.muted)
                        }
                        Spacer()
                    }.padding(13).background(MoriStyle.surface, in: RoundedRectangle(cornerRadius: 17))
                }
                Text("Подключение расписания будет следующим этапом.")
                    .font(.footnote).foregroundStyle(MoriStyle.muted).padding(.top, 4)
            }.padding(18)
        }
        .background(MoriStyle.background.ignoresSafeArea())
        .navigationBarHidden(true)
    }

    private func pageHeading(_ title: String, eyebrow: String) -> some View {
        VStack(alignment: .leading, spacing: 7) {
            Text(eyebrow).font(.system(size: 10, weight: .bold, design: .rounded)).tracking(1.8).foregroundStyle(MoriStyle.coral)
            Text(title).font(.system(size: 28, weight: .bold, design: .rounded)).tracking(-0.7)
        }
    }

    private func horizontalCards(_ items: [Anime]) -> some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 13) {
                ForEach(items.prefix(12)) { item in Button { selectedAnime = item } label: { AnimePosterCard(anime: item, width: 145) }.buttonStyle(.plain) }
            }.padding(.horizontal, 1)
        }.contentMargins(.trailing, -18)
    }

    private var cardLoadingRow: some View {
        ScrollView(.horizontal, showsIndicators: false) { HStack(spacing: 13) { ForEach(0..<4, id: \.self) { _ in RoundedRectangle(cornerRadius: 15).fill(MoriStyle.surface).frame(width: 145, height: 220).redacted(reason: .placeholder) } } }
    }

    private var cardLoadingGrid: some View {
        LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 18) { ForEach(0..<6, id: \.self) { _ in RoundedRectangle(cornerRadius: 15).fill(MoriStyle.surface).frame(height: 245).redacted(reason: .placeholder) } }
    }

    private func emptyState(_ title: String, subtitle: String) -> some View {
        VStack(spacing: 9) {
            Image(systemName: "sparkles").font(.system(size: 22)).foregroundStyle(MoriStyle.coral)
            Text(title).font(.system(size: 15, weight: .semibold))
            Text(subtitle).font(.system(size: 12)).foregroundStyle(MoriStyle.muted).multilineTextAlignment(.center)
        }.frame(maxWidth: .infinity).padding(.vertical, 40)
            .background(MoriStyle.surface, in: RoundedRectangle(cornerRadius: 18))
    }

    @MainActor private func loadCatalog() async {
        do {
            let result = try await AnimeAPI.popular()
            anime = result.filter { $0.ageValue <= 3 }
            loadFailed = false
        } catch {
            anime = demoAnime
            loadFailed = true
        }
        isLoading = false
    }

    private var demoAnime: [Anime] {
        let data = [
            (91001, "Поднятие уровня в одиночку", "Экшен · Фэнтези", 9.1),
            (91002, "Фрирен: Провожающая в последний путь", "Приключения · Фэнтези", 9.5),
            (91003, "Голубая шкатулка", "Романтика · Драма", 8.2),
            (91004, "Магическая битва", "Экшен · Мистика", 8.6),
            (91005, "Вайолет Эвергарден", "Драма · Фэнтези", 8.7),
            (91006, "Мой сосед Тоторо", "Приключения · Семейное", 8.4)
        ]
        return data.map { Anime(animeID: $0.0, title: $0.1, year: nil, description: "Открой эту историю и найди своё настроение.", poster: nil, rating: AnimeRating(average: $0.3), genres: $0.2.components(separatedBy: " · ").map { AnimeGenre(title: $0) }, type: AnimeType(name: "Аниме", shortname: nil), status: AnimeStatus(title: "Популярное", alias: nil), minAge: AnimeAge(value: 3, title: "PG-13")) }
    }
}

private struct HeroPlaceholder: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 24).fill(LinearGradient(colors: [MoriStyle.coral.opacity(0.6), MoriStyle.surface, .black], startPoint: .topLeading, endPoint: .bottomTrailing))
            .frame(height: 385).overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 9) {
                    Text("ТВОЯ СЛЕДУЮЩАЯ ИСТОРИЯ").font(.system(size: 10, weight: .bold)).tracking(1.5).foregroundStyle(.white.opacity(0.7))
                    Text("Аниме рядом").font(.system(size: 31, weight: .heavy, design: .rounded))
                    Text("Подбираем истории для тебя").font(.system(size: 13)).foregroundStyle(.white.opacity(0.75))
                }.padding(23)
            }
    }
}
