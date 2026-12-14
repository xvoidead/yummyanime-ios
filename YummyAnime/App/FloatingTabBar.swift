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

    var body: some View {
        HStack(spacing: 4) {
            ForEach(items) { item in
                let isSelected = navigation.selectedTab == item.id

                Button {
                    UIImpactFeedbackGenerator(style: .light).impactOccurred()
                    navigation.selectTab(item.id)
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: item.icon)
                            .font(.system(size: 18, weight: isSelected ? .semibold : .regular))

                        Text(item.title)
                            .font(.app(10, weight: isSelected ? .semibold : .regular))
                            .lineLimit(1)
                            .minimumScaleFactor(0.85)
                    }
                    .foregroundStyle(isSelected ? Theme.brand : Theme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .frame(height: 54)
                    .background(Theme.brand.opacity(isSelected ? 0.16 : 0), in: Capsule())
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(item.title)
                .accessibilityAddTraits(isSelected ? .isSelected : [])
            }
        }
        .padding(.horizontal, 8)
        .padding(.top, 1)
        .controlBarSurface(.tabs)
    }
}
