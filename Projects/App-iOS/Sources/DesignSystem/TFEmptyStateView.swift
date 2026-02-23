import UIKit
import SnapKit

final class TFEmptyStateView: UIView {

    struct HintItem {
        let icon: String
        let text: String
    }

    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let hintsStack = UIStackView()
    private let ctaButton = TFPrimaryButton(title: "")
    private let secondaryButton = TFSecondaryButton(title: "")

    var onCTATapped: (() -> Void)?
    var onSecondaryTapped: (() -> Void)?

    init(
        iconName: String,
        title: String,
        hints: [HintItem],
        ctaTitle: String,
        secondaryTitle: String? = nil
    ) {
        super.init(frame: .zero)
        setup(iconName: iconName, title: title, hints: hints, ctaTitle: ctaTitle, secondaryTitle: secondaryTitle)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func setup(
        iconName: String,
        title: String,
        hints: [HintItem],
        ctaTitle: String,
        secondaryTitle: String?
    ) {
        // Icon
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 48, weight: .light)
        iconImageView.image = UIImage(systemName: iconName, withConfiguration: iconConfig)
        iconImageView.tintColor = TFColor.accent.withAlphaComponent(0.6)
        iconImageView.contentMode = .scaleAspectFit

        let iconContainer = UIView()
        iconContainer.backgroundColor = TFColor.accentTint(0.08)
        iconContainer.layer.cornerRadius = 40
        iconContainer.addSubview(iconImageView)
        iconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(48)
        }
        iconContainer.snp.makeConstraints { make in
            make.size.equalTo(80)
        }

        // Title
        titleLabel.text = title
        titleLabel.font = TFTypography.title2()
        titleLabel.textColor = TFColor.textPrimary
        titleLabel.textAlignment = .center

        // Hints
        hintsStack.axis = .vertical
        hintsStack.spacing = TFSpacing.sm
        hintsStack.alignment = .leading

        for hint in hints {
            let row = makeHintRow(icon: hint.icon, text: hint.text)
            hintsStack.addArrangedSubview(row)
        }

        // CTA
        ctaButton.updateTitle(ctaTitle)
        ctaButton.addTarget(self, action: #selector(ctaTapped), for: .touchUpInside)

        // Layout
        let stack = UIStackView(arrangedSubviews: [iconContainer, titleLabel, hintsStack, ctaButton])
        stack.axis = .vertical
        stack.spacing = TFSpacing.lg
        stack.alignment = .center
        stack.setCustomSpacing(TFSpacing.md, after: iconContainer)
        stack.setCustomSpacing(TFSpacing.xl, after: hintsStack)

        if let secondaryTitle {
            secondaryButton.updateTitle(secondaryTitle)
            secondaryButton.addTarget(self, action: #selector(secondaryTapped), for: .touchUpInside)
            stack.addArrangedSubview(secondaryButton)
            stack.setCustomSpacing(TFSpacing.md, after: ctaButton)
        }

        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        ctaButton.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(TFSpacing.lg)
        }

        if secondaryTitle != nil {
            secondaryButton.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(TFSpacing.lg)
            }
        }
    }

    private func makeHintRow(icon: String, text: String) -> UIView {
        let imageView = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        imageView.image = UIImage(systemName: icon, withConfiguration: config)
        imageView.tintColor = TFColor.accent
        imageView.contentMode = .scaleAspectFit

        let label = UILabel()
        label.text = text
        label.font = TFTypography.callout()
        label.textColor = TFColor.textSecondary
        label.numberOfLines = 0

        let row = UIStackView(arrangedSubviews: [imageView, label])
        row.axis = .horizontal
        row.spacing = TFSpacing.sm
        row.alignment = .center

        imageView.snp.makeConstraints { make in
            make.size.equalTo(20)
        }

        return row
    }

    @objc private func ctaTapped() { onCTATapped?() }
    @objc private func secondaryTapped() { onSecondaryTapped?() }
}
