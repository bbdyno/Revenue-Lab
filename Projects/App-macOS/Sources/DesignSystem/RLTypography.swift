import AppKit

enum RLTypography {
    static func largeTitle(weight: NSFont.Weight = .bold) -> NSFont {
        .systemFont(ofSize: 24, weight: weight)
    }

    static func title1(weight: NSFont.Weight = .bold) -> NSFont {
        .systemFont(ofSize: 20, weight: weight)
    }

    static func title2(weight: NSFont.Weight = .semibold) -> NSFont {
        .systemFont(ofSize: 16, weight: weight)
    }

    static func title3(weight: NSFont.Weight = .semibold) -> NSFont {
        .systemFont(ofSize: 14, weight: weight)
    }

    static func body(weight: NSFont.Weight = .regular) -> NSFont {
        .systemFont(ofSize: 13, weight: weight)
    }

    static func callout(weight: NSFont.Weight = .regular) -> NSFont {
        .systemFont(ofSize: 12, weight: weight)
    }

    static func caption(weight: NSFont.Weight = .regular) -> NSFont {
        .systemFont(ofSize: 11, weight: weight)
    }

    static func monoDigits(size: CGFloat = 13, weight: NSFont.Weight = .regular) -> NSFont {
        .monospacedDigitSystemFont(ofSize: size, weight: weight)
    }
}
