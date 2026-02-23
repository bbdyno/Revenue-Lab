import UIKit
import SnapKit
import RevenueLabCore

final class ScenarioCardCell: UITableViewCell {

    static let reuseIdentifier = "ScenarioCardCell"

    private let cardView = TFCardView()
    private let iconView = UIView()
    private let iconImageView = UIImageView()
    private let nameLabel = UILabel()
    private let subtitleLabel = UILabel()
    private let metricsLabel = UILabel()
    private let selectedIndicator = UIImageView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func setupUI() {
        selectionStyle = .none
        backgroundColor = .clear
        contentView.backgroundColor = .clear

        contentView.addSubview(cardView)
        cardView.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(TFSpacing.xs)
            make.leading.trailing.equalToSuperview()
            make.bottom.equalToSuperview().offset(-TFSpacing.xs)
        }

        // Icon
        iconView.backgroundColor = TFColor.accentTint(0.1)
        iconView.layer.cornerRadius = 20
        let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
        iconImageView.image = UIImage(systemName: "chart.line.uptrend.xyaxis", withConfiguration: config)
        iconImageView.tintColor = TFColor.accent
        iconView.addSubview(iconImageView)
        iconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
        }

        // Name
        nameLabel.font = TFTypography.body(weight: .semibold)
        nameLabel.textColor = TFColor.textPrimary

        // Subtitle
        subtitleLabel.font = TFTypography.caption()
        subtitleLabel.textColor = TFColor.textTertiary

        // Metrics
        metricsLabel.font = TFTypography.caption(weight: .medium)
        metricsLabel.textColor = TFColor.accent

        // Selected indicator
        selectedIndicator.contentMode = .scaleAspectFit

        // Layout
        let textStack = UIStackView(arrangedSubviews: [nameLabel, subtitleLabel])
        textStack.axis = .vertical
        textStack.spacing = 2

        cardView.contentView.addSubview(iconView)
        cardView.contentView.addSubview(textStack)
        cardView.contentView.addSubview(selectedIndicator)
        cardView.contentView.addSubview(metricsLabel)

        iconView.snp.makeConstraints { make in
            make.leading.top.equalToSuperview()
            make.size.equalTo(40)
        }

        textStack.snp.makeConstraints { make in
            make.leading.equalTo(iconView.snp.trailing).offset(TFSpacing.md)
            make.trailing.equalTo(selectedIndicator.snp.leading).offset(-TFSpacing.sm)
            make.top.equalToSuperview()
        }

        selectedIndicator.snp.makeConstraints { make in
            make.trailing.equalToSuperview()
            make.centerY.equalTo(textStack)
            make.size.equalTo(22)
        }

        metricsLabel.snp.makeConstraints { make in
            make.leading.equalTo(textStack)
            make.top.equalTo(textStack.snp.bottom).offset(TFSpacing.sm)
            make.bottom.equalToSuperview()
        }
    }

    func configure(with scenario: Scenario, isSelected: Bool) {
        nameLabel.text = scenario.name
        subtitleLabel.text = RevenueLabStrings.scenarioTrafficCvr(
            Int(scenario.monthlyTraffic),
            Int(scenario.conversionRate * 100)
        )

        let calculator = RevenueCalculator.calculate(for: scenario)
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        formatter.maximumFractionDigits = 0
        let mrr = formatter.string(from: NSNumber(value: calculator.mrr)) ?? ""
        metricsLabel.text = "\(mrr) MRR"

        if isSelected {
            let config = UIImage.SymbolConfiguration(pointSize: 18, weight: .medium)
            selectedIndicator.image = UIImage(systemName: "checkmark.circle.fill", withConfiguration: config)
            selectedIndicator.tintColor = TFColor.accent
            cardView.layer.borderColor = TFColor.accent.withAlphaComponent(0.3).cgColor
            cardView.layer.borderWidth = 1.5
        } else {
            selectedIndicator.image = nil
            cardView.layer.borderColor = TFColor.cardBorder.cgColor
            cardView.layer.borderWidth = 1
        }
    }
}
