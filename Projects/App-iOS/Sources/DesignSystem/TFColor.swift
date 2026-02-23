import UIKit

enum TFColor {
    // MARK: - Backgrounds
    static let background = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? .systemBackground
            : UIColor(red: 0xF7/255, green: 0xF7/255, blue: 0xFB/255, alpha: 1)
    }

    static let cardBackground = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? .secondarySystemBackground
            : .white
    }

    // MARK: - Text
    static let textPrimary = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? .label
            : UIColor(red: 0x1B/255, green: 0x1B/255, blue: 0x1F/255, alpha: 1)
    }

    static let textSecondary = UIColor.secondaryLabel

    static let textTertiary = UIColor.tertiaryLabel

    // MARK: - Accents
    static let pink = UIColor(red: 0xFF/255, green: 0x5D/255, blue: 0xA2/255, alpha: 1)
    static let sky = UIColor(red: 0x58/255, green: 0xC4/255, blue: 0xFF/255, alpha: 1)
    static let lavender = UIColor(red: 0xB2/255, green: 0x8D/255, blue: 0xFF/255, alpha: 1)

    /// Primary accent – used for buttons and tints (matching stitch design indigo/blue)
    static let accent = UIColor(red: 0x4B/255, green: 0x5C/255, blue: 0xFF/255, alpha: 1)

    /// Subtle tint for chip backgrounds, selection highlights
    static func accentTint(_ alpha: CGFloat = 0.10) -> UIColor {
        accent.withAlphaComponent(alpha)
    }

    // MARK: - Semantic
    static let separator = UIColor.separator

    static let cardBorder = UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor.separator
            : UIColor(red: 0xE8/255, green: 0xE8/255, blue: 0xED/255, alpha: 1)
    }

    static let success = UIColor.systemGreen
    static let warning = UIColor.systemOrange
    static let destructive = UIColor.systemRed
}
