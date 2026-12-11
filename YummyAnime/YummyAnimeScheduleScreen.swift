import SwiftUI

struct YummyAnimeScheduleScreen: View {
    let onSelect: (Anime) -> Void

    @State private var scheduleItems: [ScheduledAnime] = []
    @State private var isLoading = true
    @State private var errorMessage: String?

    private var orderedSchedule: [ScheduledAnime] {
        scheduleItems.sorted {
            let leftIsUpcoming = ($0.nextDate ?? .distantPast) >= .now
            let rightIsUpcoming = ($1.nextDate ?? .distantPast) >= .now
            if leftIsUpcoming != rightIsUpcoming { return leftIsUpcoming }
            return ($0.nextDate ?? .distantFuture) < ($1.nextDate ?? .distantFuture)
        }
    }

    var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 16) {
                Text("Расписание")
                    .font(.system(.largeTitle, design: .rounded).weight(.bold))
                    .tracking(-0.7)
                Text("Выходящие серии")
                    .font(.subheadline).foregroundStyle(YummyAnimeStyle.muted)

                if isLoading && scheduleItems.isEmpty {
                    ProgressView().tint(YummyAnimeStyle.brandRed)
                        .frame(maxWidth: .infinity).padding(.top, 36)
                } else if let errorMessage, scheduleItems.isEmpty {
                    RetryStateView(
                        title: "Расписание не загрузилось",
                        message: errorMessage,
                        retry: { Task { await loadSchedule() } }
                    )
                } else if scheduleItems.isEmpty {
                    EmptyStateView(
                        title: "Расписание пока пусто",
                        subtitle: "Новые серии появятся здесь, когда сервис их добавит."
                    )
                } else {
                    ForEach(orderedSchedule) { item in
                        Button {
                            onSelect(Anime(
                                animeID: item.animeID,
                                title: item.title,
                                year: nil,
                                description: item.description,
                                poster: item.poster,
                                rating: nil,
                                genres: nil,
                                type: nil,
                                status: nil,
                                minAge: nil
                            ))
                        } label: {
                            ScheduleAnimeRow(item: item)
                        }
                        .buttonStyle(.plain)
                    }
                    if let errorMessage {
                        Text("Не удалось обновить расписание.")
                            .font(.footnote).foregroundStyle(YummyAnimeStyle.muted)
                            .accessibilityHint(errorMessage)
                    }
                }
            }
            .padding(.horizontal, 18)
            .padding(.top, 18)
            .padding(.bottom, 28)
        }
        .scrollIndicators(.hidden)
        .refreshable { await loadSchedule() }
        .background(YummyAnimeStyle.background.ignoresSafeArea())
        .toolbar(.hidden, for: .navigationBar)
        .task { if scheduleItems.isEmpty { await loadSchedule() } }
    }

    @MainActor private func loadSchedule() async {
        isLoading = true
        defer { isLoading = false }
        do {
            scheduleItems = try await AnimeAPI.schedule()
            errorMessage = nil
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
