import UIKit

final class TFPrimaryButton: UIButton {

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.7 : 1.0 }
    }

    init(title: String) {
        super.init(frame: .zero)
        setup(title: title)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func setup(title: String) {
        var config = UIButton.Configuration.filled()
        config.title = title
        config.baseForegroundColor = .white
        config.baseBackgroundColor = TFColor.accent
        config.cornerStyle = .fixed
        config.background.cornerRadius = TFRadius.button
        config.contentInsets = NSDirectionalEdgeInsets(
            top: TFSpacing.md,
            leading: TFSpacing.xl,
            bottom: TFSpacing.md,
            trailing: TFSpacing.xl
        )
        config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
            var outgoing = incoming
            outgoing.font = TFTypography.body(weight: .semibold)
            return outgoing
        }

        configuration = config
    }

    func updateTitle(_ title: String) {
        configuration?.title = title
    }
}
