import SwiftUI
import UIKit

/// Палитра опирается на сайт YummyAnime: графитовые панели и коралловый акцент.
enum Theme {
    static let background = Color(hex: 0x262626)
    static let backgroundElevated = Color(hex: 0x2A2A2A)
    static let surface = Color(hex: 0x303030)
    static let surfaceRaised = Color(hex: 0x393939)
    static let surfaceElevated = Color(hex: 0x222222)

    static let textPrimary = Color(hex: 0xF7F5F5)
    static let textSecondary = Color(hex: 0xC4C4C4)
    static let textTertiary = Color(hex: 0x929292)

    /// Фирменный красный сайта: главные кнопки, активные вкладки и акценты.
    static let brand = Color(hex: 0xFF6666)
    static let accent = Color(hex: 0xFF6666)
    static let accentSecondary = Color(hex: 0xE94D59)

    static let onAccent = Color(hex: 0xFFFFFF)
    static let gold = Color(hex: 0xF5B90A)
    static let goldSecondary = Color(hex: 0xFF9500)
    static let danger = Color(hex: 0xFF5A5A)
    static let success = Color(hex: 0x34D37B)

    static let stroke = Color.white.opacity(0.06)
    static let strokeStrong = Color.white.opacity(0.12)

    static let cornerRadius: CGFloat = 6
    static let cardRadius: CGFloat = 5
    static let posterRadius: CGFloat = 4
    static let contentPadding: CGFloat = 16
    static let tabBarClearance: CGFloat = 104

    static let accentGradient = LinearGradient(
        colors: [brand, brand],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let ratingGradient = LinearGradient(
        colors: [gold, gold],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let backgroundGradient = LinearGradient(
        colors: [background, background],
        startPoint: .top,
        endPoint: .bottom
    )

    static let heroFade = LinearGradient(
        stops: [
            .init(color: .clear, location: 0.0),
            .init(color: background.opacity(0.15), location: 0.40),
            .init(color: background.opacity(0.84), location: 0.78),
            .init(color: background, location: 1.0)
        ],
        startPoint: .top,
        endPoint: .bottom
    )
}

extension Color {
    init(hex: UInt32, alpha: Double = 1) {
        let red = Double((hex >> 16) & 0xFF) / 255
        let green = Double((hex >> 8) & 0xFF) / 255
        let blue = Double(hex & 0xFF) / 255
        self.init(red: red, green: green, blue: blue, opacity: alpha)
    }
}

extension Font {
    /// Нативная системная гарнитура iOS.
    static func app(
        _ size: CGFloat,
        weight: Font.Weight = .regular,
        relativeTo style: Font.TextStyle = .body
    ) -> Font {
        .custom(fontName(for: weight), size: size, relativeTo: style)
    }

    /// Фиксированный размер — для иконок и декоративных подписей.
    static func appFixed(_ size: CGFloat, weight: Font.Weight = .regular) -> Font {
        .system(size: size, weight: weight, design: .default)
    }

    static func fontName(for weight: Font.Weight) -> String {
        switch weight {
        case .medium:
            return "OpenSans-SemiBold"
        case .semibold:
            return "OpenSans-SemiBold"
        case .bold:
            return "OpenSans-Bold"
        case .heavy, .black:
            return "OpenSans-ExtraBold"
        default:
            return "OpenSans-Regular"
        }
    }
}

extension UIFont {
    /// Нативная системная гарнитура для UIKit-настроек.
    static func app(_ size: CGFloat, weight: UIFont.Weight = .regular) -> UIFont {
        let name: String
        if weight.rawValue >= UIFont.Weight.bold.rawValue {
            name = "OpenSans-Bold"
        } else if weight.rawValue >= UIFont.Weight.semibold.rawValue {
            name = "OpenSans-SemiBold"
        } else {
            name = "OpenSans-Regular"
        }
        let base = UIFont(name: name, size: size) ?? .systemFont(ofSize: size, weight: weight)
        return UIFontMetrics.default.scaledFont(for: base)
    }
}

extension View {
    func appBackground() -> some View {
        background(Theme.background.ignoresSafeArea())
    }

    func surfaceCard(cornerRadius: CGFloat = Theme.cardRadius) -> some View {
        background(Theme.surface, in: RoundedRectangle(cornerRadius: cornerRadius))
        .overlay(RoundedRectangle(cornerRadius: cornerRadius).stroke(Theme.stroke, lineWidth: 1))
    }

    func glassCard(cornerRadius: CGFloat = Theme.cardRadius) -> some View {
        background(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Theme.surfaceRaised)
        )
        .overlay(
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .stroke(Theme.strokeStrong, lineWidth: 1)
        )
    }

    func lineLimit2Fixed() -> some View {
        lineLimit(2)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Restrained elevation for brand actions.
    func accentGlow(radius: CGFloat = 16, intensity: Double = 0.30) -> some View {
        self
    }
}
