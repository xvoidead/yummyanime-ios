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

    @ViewBuilder
    func body(content: Content) -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26, *), !reduceTransparency {
            content
                .glassEffect(.regular.tint(.black.opacity(bar == .player ? 0.45 : 0.22)), in: Capsule())
                .padding(.horizontal, bar == .tabs ? 10 : 0)
                .padding(.bottom, bar == .tabs ? 4 : 0)
        } else {
            standardSurface(content)
        }
        #else
        standardSurface(content)
        #endif
    }

    @ViewBuilder
    private func standardSurface(_ content: Content) -> some View {
        switch bar {
        case .tabs:
            content
                .background(Theme.surface.ignoresSafeArea(edges: .bottom))
                .overlay(alignment: .top) { Rectangle().fill(Theme.strokeStrong).frame(height: 1) }
        case .player:
            content
                .background(Color.black.opacity(reduceTransparency ? 1 : 0.82), in: Capsule())
                .overlay(Capsule().stroke(Theme.strokeStrong, lineWidth: 1))
        }
    }
}
