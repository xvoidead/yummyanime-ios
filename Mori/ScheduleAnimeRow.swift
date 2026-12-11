import SwiftUI

struct ScheduleAnimeRow: View {
    let item: ScheduledAnime

    var body: some View {
        HStack(spacing: 13) {
            AsyncImage(url: item.posterURL) { phase in
                if let image = phase.image {
                    image.resizable().scaledToFill()
                } else {
                    Rectangle().fill(MoriStyle.surfaceRaised)
                        .overlay { Image(systemName: "play.rectangle").foregroundStyle(MoriStyle.muted) }
                }
            }
            .frame(width: 62, height: 82)
            .clipShape(RoundedRectangle(cornerRadius: 11))
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 6) {
                Text(item.title).font(.subheadline.weight(.semibold)).lineLimit(2)
                if let aired = item.episodes?.aired, let count = item.episodes?.count, count > 0 {
                    Text("Вышло \(aired) из \(count) серий")
                        .font(.caption).foregroundStyle(MoriStyle.muted)
                } else if let aired = item.episodes?.aired {
                    Text("Вышло серий: \(aired)").font(.caption).foregroundStyle(MoriStyle.muted)
                }
                if let nextDate = item.nextDate, nextDate >= .now {
                    Label(nextDate.formatted(date: .abbreviated, time: .shortened), systemImage: "calendar")
                        .font(.caption2).foregroundStyle(MoriStyle.coral)
                } else if item.nextDate != nil {
                    Label("Дата серии уточняется", systemImage: "clock")
                        .font(.caption2).foregroundStyle(MoriStyle.muted)
                }
            }
            Spacer(minLength: 0)
            Image(systemName: "chevron.right")
                .font(.caption.weight(.semibold)).foregroundStyle(MoriStyle.muted)
                .accessibilityHidden(true)
        }
        .padding(10)
        .background(MoriStyle.surface, in: RoundedRectangle(cornerRadius: 16))
        .contentShape(RoundedRectangle(cornerRadius: 16))
        .accessibilityElement(children: .combine)
        .accessibilityHint("Открыть карточку и проверить доступность серий")
    }
}
