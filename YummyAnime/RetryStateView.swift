import SwiftUI

struct RetryStateView: View {
    let title: String
    let message: String
    let retry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Label(title, systemImage: "wifi.exclamationmark")
                .font(.headline)
            Text(message).font(.subheadline).foregroundStyle(YummyAnimeStyle.muted)
            Button("Попробовать снова", action: retry)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(YummyAnimeStyle.brandRed)
                .padding(.top, 2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(YummyAnimeStyle.surface, in: RoundedRectangle(cornerRadius: 18))
    }
}
