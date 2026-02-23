import AppKit

enum RLColor {
    // MARK: - Backgrounds
    static let background: NSColor = {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .vibrantDark]) != nil
                ? NSColor.windowBackgroundColor
                : NSColor(red: 0xF7/255, green: 0xF7/255, blue: 0xFB/255, alpha: 1)
        }
    }()

    static let cardBackground: NSColor = {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .vibrantDark]) != nil
                ? NSColor.controlBackgroundColor
                : .white
        }
    }()

    // MARK: - Text
    static let textPrimary: NSColor = {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .vibrantDark]) != nil
                ? .labelColor
                : NSColor(red: 0x1B/255, green: 0x1B/255, blue: 0x1F/255, alpha: 1)
        }
    }()

    static let textSecondary = NSColor.secondaryLabelColor
    static let textTertiary = NSColor.tertiaryLabelColor

    // MARK: - Accents
    static let pink = NSColor(red: 0xFF/255, green: 0x5D/255, blue: 0xA2/255, alpha: 1)
    static let sky = NSColor(red: 0x58/255, green: 0xC4/255, blue: 0xFF/255, alpha: 1)
    static let lavender = NSColor(red: 0xB2/255, green: 0x8D/255, blue: 0xFF/255, alpha: 1)
    static let accent = NSColor(red: 0x4B/255, green: 0x5C/255, blue: 0xFF/255, alpha: 1)

    static func accentTint(_ alpha: CGFloat = 0.10) -> NSColor {
        accent.withAlphaComponent(alpha)
    }

    // MARK: - Semantic
    static let separator = NSColor.separatorColor
    static let cardBorder: NSColor = {
        NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.darkAqua, .vibrantDark]) != nil
                ? NSColor.separatorColor
                : NSColor(red: 0xE8/255, green: 0xE8/255, blue: 0xED/255, alpha: 1)
        }
    }()

    static let success = NSColor.systemGreen
    static let warning = NSColor.systemOrange
    static let destructive = NSColor.systemRed
}
