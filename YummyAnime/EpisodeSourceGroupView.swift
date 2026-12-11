import SwiftUI

struct EpisodeSourceGroupView: View {
    let group: VideoSourceGroup
    let onPlay: (AnimeVideo) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(group.dubbing).font(.subheadline.weight(.semibold))
            Text(group.player).font(.caption).foregroundStyle(YummyAnimeStyle.muted)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 88), spacing: 9)], alignment: .leading, spacing: 9) {
                ForEach(group.episodes) { video in
                    Button { onPlay(video) } label: {
                        Text("Серия \(video.episodeLabel)")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.white)
                            .frame(minWidth: 80, minHeight: 44)
                            .padding(.horizontal, 8)
                            .background(YummyAnimeStyle.surfaceRaised, in: RoundedRectangle(cornerRadius: 11))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Серия \(video.episodeLabel), \(group.dubbing), \(group.player)")
                }
            }
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(YummyAnimeStyle.surface, in: RoundedRectangle(cornerRadius: 17))
    }
}
