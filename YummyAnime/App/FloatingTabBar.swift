import SwiftUI

struct FloatingTabBar: View {
    @EnvironmentObject private var navigation: AppNavigation

    private struct TabItem: Identifiable {
        let id: Int
        let title: String
        let icon: String
    }

    private let items: [TabItem] = [
        TabItem(id: 0, title: "Главная", icon: "house.fill"),
        TabItem(id: 1, title: "Каталог", icon: "square.grid.2x2.fill"),
        TabItem(id: 2, title: "Расписание", icon: "calendar"),
        TabItem(id: 3, title: "Моё", icon: "person.crop.circle.fill")
    ]

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.accessibilityReduceTransparency) private var reduceTransparency
    @Environment(\.layoutDirection) private var direction
    @GestureState private var fingerX: CGFloat?

    private var snap: Animation? {
        reduceMotion ? nil : .spring(response: 0.32, dampingFraction: 0.82)
    }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let step = width / CGFloat(items.count)
            let restingX = (CGFloat(navigation.selectedTab) + 0.5) * step
            let x = min(max(fingerX ?? restingX, step / 2), width - step / 2)
            let preview = index(at: x, width: width)

            ZStack {
                selection
                    .frame(width: max(0, step - 4), height: 46)
                    .scaleEffect(fingerX != nil && !reduceMotion ? 1.06 : 1)
                    .animation(reduceMotion ? nil : .snappy(duration: 0.18), value: fingerX != nil)
                    .offset(x: (x - width / 2) * (direction == .rightToLeft ? -1 : 1))
                    .animation(fingerX == nil ? snap : nil, value: x)
                    .allowsHitTesting(false)

                HStack(spacing: 0) {
                    ForEach(items) { item in
                        tab(item, highlighted: preview == item.id)
                    }
                }
            }
            .contentShape(Rectangle())
            .highPriorityGesture(scrub(width: width))
            .sensoryFeedback(.selection, trigger: preview)
        }
        .frame(height: 54)
        .padding(.horizontal, 6)
        .padding(.top, 1)
        .controlBarSurface(.tabs)
    }

    private func index(at x: CGFloat, width: CGFloat) -> Int {
        let fraction = min(1, max(0, x / max(width, 1)))
        return min(items.count - 1, Int(fraction * CGFloat(items.count)))
    }

    private func scrub(width: CGFloat) -> some Gesture {
        DragGesture(minimumDistance: 5, coordinateSpace: .local)
            .updating($fingerX) { value, position, transaction in
                transaction.animation = nil
                position = direction == .rightToLeft ? width - value.location.x : value.location.x
            }
            .onEnded { value in
                guard value.location.y >= -44, value.location.y <= 98 else { return }
                let x = direction == .rightToLeft ? width - value.location.x : value.location.x
                let target = index(at: x, width: width)
                if target != navigation.selectedTab {
                    navigation.selectTab(target)
                }
            }
    }

    private var selection: some View {
        Capsule()
            .fill(reduceTransparency ? Theme.surfaceRaised : Theme.brand.opacity(0.18))
            .background {
                if !reduceTransparency {
                    if #available(iOS 26, *) {
                        Color.clear.glassEffect(.regular.interactive(), in: Capsule())
                    } else {
                        RefractingBackdrop()
                            .clipShape(Capsule())
                    }
                }
            }
            .overlay {
                if !reduceTransparency {
                    Capsule().fill(LinearGradient(
                        colors: [.white.opacity(fingerX == nil ? 0.09 : 0.22), .clear, .white.opacity(0.06)],
                        startPoint: .top, endPoint: .bottom
                    ))
                }
                Capsule().strokeBorder(
                    LinearGradient(colors: [.white.opacity(0.46), .clear, .white.opacity(0.24)],
                                   startPoint: .topLeading, endPoint: .bottomTrailing),
                    lineWidth: 1
                )
            }
    }

    private func tab(_ item: TabItem, highlighted: Bool) -> some View {
        Button {
            navigation.selectTab(item.id)
        } label: {
            VStack(spacing: 3) {
                Image(systemName: item.icon)
                    .font(.system(size: 18, weight: highlighted ? .semibold : .regular))

                Text(item.title)
                    .font(.app(10, weight: highlighted ? .semibold : .regular))
                    .lineLimit(1)
                    .minimumScaleFactor(0.85)
            }
            .foregroundStyle(highlighted ? Theme.brand : Theme.textSecondary)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(item.title)
        .accessibilityAddTraits(navigation.selectedTab == item.id ? .isSelected : [])
    }
}
