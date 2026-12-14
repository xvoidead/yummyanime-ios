import SwiftUI

enum ControlBar {
    case tabs
    case player
}

extension View {
    func controlBarSurface(_ bar: ControlBar) -> some View {
        modifier(ControlBarSurface(bar: bar))
    }
}

private struct ControlBarSurface: ViewModifier {
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    let bar: ControlBar

    func body(content: Content) -> some View {
        surface(content)
            .padding(.horizontal, bar == .tabs ? 10 : 0)
            .padding(.bottom, bar == .tabs ? 12 : 0)
    }

    @ViewBuilder
    private func surface(_ content: Content) -> some View {
        if reduceTransparency {
            content
                .background(bar == .player ? Color.black : Theme.surface, in: Capsule())
                .overlay { Capsule().strokeBorder(Theme.strokeStrong) }
        } else {
            #if compiler(>=6.2)
            if #available(iOS 26, *) {
                content.glassEffect(.regular.tint(.black.opacity(bar == .player ? 0.45 : 0.22)), in: Capsule())
            } else {
                refractingSurface(content)
            }
            #else
            refractingSurface(content)
            #endif
        }
    }

    private func refractingSurface(_ content: Content) -> some View {
        let rim = LinearGradient(
            colors: [.white.opacity(0.52), .white.opacity(0.08), .white.opacity(0.32)],
            startPoint: .topLeading, endPoint: .bottomTrailing
        )
        return content.background {
            RefractingBackdrop()
                .clipShape(Capsule())
                .overlay {
                    Capsule().fill(.black.opacity(bar == .player ? 0.48 : 0.26))
                    Capsule().fill(LinearGradient(
                        colors: [.white.opacity(0.12), .clear, .white.opacity(0.04)],
                        startPoint: .top, endPoint: .bottom
                    ))
                    Capsule().strokeBorder(rim, lineWidth: 1)
                }
                .shadow(color: .black.opacity(0.24), radius: 8, y: 3)
                .allowsHitTesting(false)
        }
    }
}
