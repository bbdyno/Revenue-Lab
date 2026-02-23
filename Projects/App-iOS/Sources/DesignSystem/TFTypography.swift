import UIKit

enum TFTypography {
    static func largeTitle(weight: UIFont.Weight = .bold) -> UIFont {
        .systemFont(ofSize: 28, weight: weight)
    }

    static func title1(weight: UIFont.Weight = .bold) -> UIFont {
        .systemFont(ofSize: 22, weight: weight)
    }

    static func title2(weight: UIFont.Weight = .semibold) -> UIFont {
        .systemFont(ofSize: 18, weight: weight)
    }

    static func title3(weight: UIFont.Weight = .semibold) -> UIFont {
        .systemFont(ofSize: 16, weight: weight)
    }

    static func body(weight: UIFont.Weight = .regular) -> UIFont {
        .systemFont(ofSize: 15, weight: weight)
    }

    static func callout(weight: UIFont.Weight = .regular) -> UIFont {
        .systemFont(ofSize: 14, weight: weight)
    }

    static func caption(weight: UIFont.Weight = .regular) -> UIFont {
        .systemFont(ofSize: 12, weight: weight)
    }

    static func caption2(weight: UIFont.Weight = .medium) -> UIFont {
        .systemFont(ofSize: 11, weight: weight)
    }
}
