import SwiftUI

struct HeroPlaceholder: View {
    var body: some View {
        RoundedRectangle(cornerRadius: 24)
            .fill(YummyAnimeStyle.surface)
            .frame(height: 340)
            .overlay(alignment: .bottomLeading) {
                VStack(alignment: .leading, spacing: 8) {
                    ProgressView().tint(YummyAnimeStyle.brandRed)
                    Text("Загружаем каталог")
                        .font(.headline).foregroundStyle(.white.opacity(0.8))
                }
                .padding(20)
            }
            .redacted(reason: .placeholder)
            .accessibilityLabel("Загрузка каталога")
    }
}
