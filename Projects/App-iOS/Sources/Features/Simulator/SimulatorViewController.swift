import UIKit
import SnapKit
import RevenueLabCore

final class SimulatorViewController: UIViewController {

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private lazy var heroCard = TFHeroGuidanceCard(
        icon: "play.square",
        title: RevenueLabStrings.heroSimulatorTitle,
        subtitle: RevenueLabStrings.heroSimulatorSubtitle,
        ctaTitle: RevenueLabStrings.heroSimulatorCTA
    )

    private lazy var tipBanner = TFDismissibleTipBanner(
        icon: "lightbulb.fill",
        text: RevenueLabStrings.tipSimulator,
        dismissKey: "RevenueLab.TipDismissed.Simulator"
    )

    // Metric cards
    private let metricsContainer = UIStackView()
    private let scenarioNameLabel = UILabel()
    private let mrrCard = MetricCardView()
    private let arrCard = MetricCardView()
    private let cacCard = MetricCardView()
    private let ltvCard = MetricCardView()
    private let monthlyCard = MetricCardView()
    private let yearlyCard = MetricCardView()

    private let runButton = TFPrimaryButton(title: "")

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.simulatorTitle
        view.backgroundColor = TFColor.background
        navigationController?.navigationBar.prefersLargeTitles = true

        configureUI()
        bindNotifications()
        renderMetrics()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        renderMetrics()
    }

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    private func configureUI() {
        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        contentStack.axis = .vertical
        contentStack.spacing = TFSpacing.lg
        scrollView.addSubview(contentStack)
        contentStack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(
                top: TFSpacing.lg,
                left: TFSpacing.screenMargin,
                bottom: TFSpacing.xxl,
                right: TFSpacing.screenMargin
            ))
            make.width.equalToSuperview().offset(-TFSpacing.screenMargin * 2)
        }

        // Hero
        heroCard.onCTATapped = { [weak self] in self?.didTapRun() }
        contentStack.addArrangedSubview(heroCard)

        // Tip
        if !tipBanner.isDismissed {
            contentStack.addArrangedSubview(tipBanner)
        }

        // Scenario name
        scenarioNameLabel.font = TFTypography.caption(weight: .medium)
        scenarioNameLabel.textColor = TFColor.textTertiary
        contentStack.addArrangedSubview(scenarioNameLabel)

        // Metrics grid (2 columns)
        let row1 = makeMetricRow(left: mrrCard, right: arrCard)
        let row2 = makeMetricRow(left: monthlyCard, right: yearlyCard)
        let row3 = makeMetricRow(left: cacCard, right: ltvCard)

        metricsContainer.axis = .vertical
        metricsContainer.spacing = TFSpacing.md
        metricsContainer.addArrangedSubview(row1)
        metricsContainer.addArrangedSubview(row2)
        metricsContainer.addArrangedSubview(row3)
        contentStack.addArrangedSubview(metricsContainer)

        // Run button
        runButton.updateTitle(RevenueLabStrings.runSimulation)
        runButton.addTarget(self, action: #selector(didTapRun), for: .touchUpInside)
        contentStack.addArrangedSubview(runButton)
    }

    private func makeMetricRow(left: UIView, right: UIView) -> UIStackView {
        let row = UIStackView(arrangedSubviews: [left, right])
        row.axis = .horizontal
        row.spacing = TFSpacing.md
        row.distribution = .fillEqually
        return row
    }

    @objc private func didTapRun() {
        renderMetrics()
    }

    @objc private func handleScenarioChange() {
        renderMetrics()
    }

    private func renderMetrics() {
        let scenario = ScenarioSelectionStore.shared.selectedScenario ?? Scenario.sample
        let metrics = RevenueCalculator.calculate(for: scenario)

        scenarioNameLabel.text = "\(RevenueLabStrings.scenarioSummary): \(scenario.name)"

        mrrCard.configure(
            title: RevenueLabStrings.metricMRR,
            value: formatCurrency(metrics.mrr),
            icon: "dollarsign.circle",
            tint: TFColor.accent
        )
        arrCard.configure(
            title: RevenueLabStrings.metricARR,
            value: formatCurrency(metrics.arr),
            icon: "calendar.circle",
            tint: TFColor.sky
        )
        monthlyCard.configure(
            title: RevenueLabStrings.resultRevenueMonthly,
            value: formatCurrency(metrics.monthlyRevenue),
            icon: "chart.bar",
            tint: TFColor.lavender
        )
        yearlyCard.configure(
            title: RevenueLabStrings.resultRevenueYearly,
            value: formatCurrency(metrics.yearlyRevenue),
            icon: "chart.bar.fill",
            tint: TFColor.pink
        )
        cacCard.configure(
            title: "CAC",
            value: formatCurrency(metrics.cac),
            icon: "person.badge.minus",
            tint: TFColor.warning
        )
        ltvCard.configure(
            title: "LTV",
            value: formatCurrency(metrics.ltv),
            icon: "person.badge.plus",
            tint: TFColor.success
        )
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.0f", value)
    }

    private func bindNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScenarioChange),
            name: .scenarioSelectionDidChange,
            object: nil
        )
    }
}

// MARK: - MetricCardView

private final class MetricCardView: UIView {
    private let iconImageView = UIImageView()
    private let titleLabel = UILabel()
    private let valueLabel = UILabel()
    private let iconBg = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func setup() {
        backgroundColor = TFColor.cardBackground
        layer.cornerRadius = TFRadius.card
        layer.borderWidth = 1
        layer.borderColor = TFColor.cardBorder.cgColor

        // Icon
        iconBg.layer.cornerRadius = 14
        iconBg.addSubview(iconImageView)
        iconImageView.contentMode = .scaleAspectFit
        iconImageView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(16)
        }
        iconBg.snp.makeConstraints { make in
            make.size.equalTo(28)
        }

        titleLabel.font = TFTypography.caption()
        titleLabel.textColor = TFColor.textSecondary

        valueLabel.font = TFTypography.title2()
        valueLabel.textColor = TFColor.textPrimary

        let stack = UIStackView(arrangedSubviews: [iconBg, titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = TFSpacing.xs
        stack.alignment = .leading

        addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(TFSpacing.md)
        }
    }

    func configure(title: String, value: String, icon: String, tint: UIColor) {
        titleLabel.text = title
        valueLabel.text = value

        let config = UIImage.SymbolConfiguration(pointSize: 14, weight: .medium)
        iconImageView.image = UIImage(systemName: icon, withConfiguration: config)
        iconImageView.tintColor = tint
        iconBg.backgroundColor = tint.withAlphaComponent(0.1)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        layer.borderColor = TFColor.cardBorder.cgColor
    }
}
