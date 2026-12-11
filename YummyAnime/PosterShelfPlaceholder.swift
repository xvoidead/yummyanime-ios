import SwiftUI

struct PosterShelfPlaceholder: View {
    var body: some View {
        ScrollView(.horizontal) {
            HStack(spacing: 14) {
                ForEach(0..<4, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 18)
                        .fill(YummyAnimeStyle.surface)
                        .frame(width: 146, height: 238)
                        .redacted(reason: .placeholder)
                }
            }
        }
        .scrollIndicators(.hidden)
    }
}
