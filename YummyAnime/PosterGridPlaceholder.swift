import SwiftUI

struct PosterGridPlaceholder: View {
    let columns: [GridItem]

    var body: some View {
        LazyVGrid(columns: columns, spacing: 18) {
            ForEach(0..<6, id: \.self) { _ in
                RoundedRectangle(cornerRadius: 18)
                    .fill(YummyAnimeStyle.surface)
                    .frame(height: 250)
                    .redacted(reason: .placeholder)
            }
        }
        .accessibilityLabel("Загрузка каталога")
    }
}
