import UIKit
import SnapKit

/// A small example card used inside empty states to preview how real scenario cards look.
final class TFScenarioExampleCard: UIView {

    init(name: String, chipTitle: String, chipColor: UIColor, metric1: String, metric2: String) {
        super.init(frame: .zero)
        setup(name: name, chipTitle: chipTitle, chipColor: chipColor, metric1: metric1, metric2: metric2)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func setup(name: String, chipTitle: String, chipColor: UIColor, metric1: String, metric2: String) {
        backgroundColor = TFColor.cardBackground
        layer.cornerRadius = TFRadius.card
        layer.borderWidth = 1
        layer.borderColor = TFColor.cardBorder.cgColor

        // Icon placeholder
        let iconView = UIView()
        iconView.backgroundColor = chipColor.withAlphaComponent(0.15)
        iconView.layer.cornerRadius = 18
        let iconImage = UIImageView()
        let config = UIImage.SymbolConfiguration(pointSize: 16, weight: .medium)
        iconImage.image = UIImage(systemName: "chart.line.uptrend.xyaxis", withConfiguration: config)
        iconImage.tintColor = chipColor
        iconView.addSubview(iconImage)
        iconImage.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }
        iconView.snp.makeConstraints { make in
            make.size.equalTo(36)
        }

        // Name
        let nameLabel = UILabel()
        nameLabel.text = name
        nameLabel.font = TFTypography.body(weight: .semibold)
        nameLabel.textColor = TFColor.textPrimary

        // Chip
        let chip = TFChipView(title: chipTitle)

        // Header row
        let nameStack = UIStackView(arrangedSubviews: [nameLabel, UIView(), chip])
        nameStack.axis = .horizontal
        nameStack.alignment = .center
        nameStack.spacing = TFSpacing.sm

        // Metrics
        let m1 = UILabel()
        m1.text = metric1
        m1.font = TFTypography.caption()
        m1.textColor = TFColor.textSecondary

        let m2 = UILabel()
        m2.text = metric2
        m2.font = TFTypography.caption()
        m2.textColor = TFColor.textSecondary

        let metricsRow = UIStackView(arrangedSubviews: [m1, m2])
        metricsRow.axis = .horizontal
        metricsRow.spacing = TFSpacing.lg

        // Layout
        let headerRow = UIStackView(arrangedSubviews: [iconView, nameStack])
        headerRow.axis = .horizontal
        headerRow.spacing = TFSpacing.md
        headerRow.alignment = .center

        nameStack.snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(20)
        }

        let stack = UIStackView(arrangedSubviews: [headerRow, metricsRow])
        stack.axis = .vertical
        stack.spacing = TFSpacing.sm

        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(TFSpacing.lg)
        }

        // Dim to indicate this is an example
        alpha = 0.6
        isUserInteractionEnabled = false
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        layer.borderColor = TFColor.cardBorder.cgColor
    }
}
