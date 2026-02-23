import UIKit
import SnapKit

final class TFHeroGuidanceCard: UIView {

    var onCTATapped: (() -> Void)?

    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let ctaButton = TFPrimaryButton(title: "")

    init(icon: String, title: String, subtitle: String, ctaTitle: String) {
        super.init(frame: .zero)
        setup(icon: icon, title: title, subtitle: subtitle, ctaTitle: ctaTitle)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func setup(icon: String, title: String, subtitle: String, ctaTitle: String) {
        backgroundColor = TFColor.cardBackground
        layer.cornerRadius = TFRadius.card
        layer.borderWidth = 1
        layer.borderColor = TFColor.cardBorder.cgColor
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.04
        layer.shadowOffset = CGSize(width: 0, height: 2)
        layer.shadowRadius = 8

        // Icon
        let iconConfig = UIImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        iconImageView.image = UIImage(systemName: icon, withConfiguration: iconConfig)
        iconImageView.tintColor = TFColor.accent
        iconImageView.contentMode = .scaleAspectFit

        let iconBg = UIView()
        iconBg.backgroundColor = TFColor.accentTint(0.1)
        iconBg.layer.cornerRadius = 18
        iconBg.addSubview(iconImageView)
        iconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(20)
        }
        iconBg.snp.makeConstraints { make in
            make.size.equalTo(36)
        }

        // Title
        titleLabel.text = title
        titleLabel.font = TFTypography.title3()
        titleLabel.textColor = TFColor.textPrimary
        titleLabel.numberOfLines = 0

        // Subtitle
        subtitleLabel.text = subtitle
        subtitleLabel.font = TFTypography.callout()
        subtitleLabel.textColor = TFColor.textSecondary
        subtitleLabel.numberOfLines = 0

        // CTA
        ctaButton.updateTitle(ctaTitle)
        ctaButton.addTarget(self, action: #selector(ctaTapped), for: .touchUpInside)

        // Header row
        let headerRow = UIStackView(arrangedSubviews: [iconBg, titleLabel])
        headerRow.axis = .horizontal
        headerRow.spacing = TFSpacing.md
        headerRow.alignment = .center

        // Vertical stack
        let stack = UIStackView(arrangedSubviews: [headerRow, subtitleLabel, ctaButton])
        stack.axis = .vertical
        stack.spacing = TFSpacing.sm

        stack.setCustomSpacing(TFSpacing.lg, after: subtitleLabel)

        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(TFSpacing.lg)
        }
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        layer.borderColor = TFColor.cardBorder.cgColor
    }

    @objc private func ctaTapped() { onCTATapped?() }
}
