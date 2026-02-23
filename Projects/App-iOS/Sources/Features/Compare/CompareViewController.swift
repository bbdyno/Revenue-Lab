import UIKit
import SnapKit
import RevenueLabCore

final class CompareViewController: UIViewController {
    private struct ComparableRow {
        let title: String
        let metrics: RevenueMetrics
        let isBest: Bool
    }

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private lazy var heroCard = TFHeroGuidanceCard(
        icon: "chart.bar.xaxis",
        title: RevenueLabStrings.heroCompareTitle,
        subtitle: RevenueLabStrings.heroCompareSubtitle,
        ctaTitle: RevenueLabStrings.heroCompareCTA
    )

    private lazy var emptyStateView = TFEmptyStateView(
        iconName: "chart.bar.xaxis",
        title: RevenueLabStrings.emptyCompareTitle,
        hints: [
            .init(icon: "plus.circle", text: RevenueLabStrings.emptyCompareHint1),
            .init(icon: "arrow.left.arrow.right", text: RevenueLabStrings.emptyCompareHint2)
        ],
        ctaTitle: RevenueLabStrings.heroScenariosCTA
    )

    private let compareCardsContainer = UIStackView()
    private var rows: [ComparableRow] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.tabCompare
        view.backgroundColor = TFColor.background
        navigationController?.navigationBar.prefersLargeTitles = true

        configureUI()
        bindNotifications()
        rebuildRows()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        rebuildRows()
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
        heroCard.onCTATapped = { [weak self] in self?.rebuildRows() }
        contentStack.addArrangedSubview(heroCard)

        // Empty state
        contentStack.addArrangedSubview(emptyStateView)

        // Compare cards
        compareCardsContainer.axis = .vertical
        compareCardsContainer.spacing = TFSpacing.md
        contentStack.addArrangedSubview(compareCardsContainer)
    }

    private func bindNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScenarioChange),
            name: .scenarioSelectionDidChange,
            object: nil
        )
    }

    @objc private func handleScenarioChange() {
        rebuildRows()
    }

    private func rebuildRows() {
        let comparableScenarios = makeComparableScenarios()
        let metrics = comparableScenarios.map { RevenueCalculator.calculate(for: $0.scenario) }
        let bestRevenue = metrics.map(\.monthlyRevenue).max() ?? .zero

        rows = zip(comparableScenarios, metrics).map { item, metric in
            ComparableRow(
                title: item.displayName,
                metrics: metric,
                isBest: metric.monthlyRevenue == bestRevenue
            )
        }

        updateUI()
    }

    private func updateUI() {
        compareCardsContainer.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let hasRows = !rows.isEmpty
        emptyStateView.isHidden = hasRows
        compareCardsContainer.isHidden = !hasRows

        // Section header
        let headerLabel = UILabel()
        headerLabel.text = RevenueLabStrings.compareSummaryTitle
        headerLabel.font = TFTypography.caption(weight: .medium)
        headerLabel.textColor = TFColor.textTertiary
        compareCardsContainer.addArrangedSubview(headerLabel)

        for row in rows {
            let card = makeCompareCard(row)
            compareCardsContainer.addArrangedSubview(card)
        }
    }

    private func makeCompareCard(_ row: ComparableRow) -> UIView {
        let card = TFCardView()

        let nameLabel = UILabel()
        nameLabel.text = row.title
        nameLabel.font = TFTypography.body(weight: .semibold)
        nameLabel.textColor = TFColor.textPrimary

        let badgeView: UIView? = row.isBest ? {
            let chip = TFChipView(title: RevenueLabStrings.compareBestBadge)
            chip.isChipSelected = true
            return chip
        }() : nil

        let headerRow = UIStackView(arrangedSubviews: [nameLabel, UIView()])
        headerRow.axis = .horizontal
        headerRow.alignment = .center
        if let badge = badgeView {
            headerRow.addArrangedSubview(badge)
        }

        // Metrics
        let monthly = makeMetricLabel(
            title: RevenueLabStrings.resultRevenueMonthly,
            value: formatCurrency(row.metrics.monthlyRevenue)
        )
        let yearly = makeMetricLabel(
            title: RevenueLabStrings.resultRevenueYearly,
            value: formatCurrency(row.metrics.yearlyRevenue)
        )
        let cacLtv = makeMetricLabel(
            title: RevenueLabStrings.metricCacLtv,
            value: "\(formatCurrency(row.metrics.cac)) / \(formatCurrency(row.metrics.ltv))"
        )

        let metricsRow = UIStackView(arrangedSubviews: [monthly, yearly, cacLtv])
        metricsRow.axis = .horizontal
        metricsRow.distribution = .fillEqually
        metricsRow.spacing = TFSpacing.sm

        let stack = UIStackView(arrangedSubviews: [headerRow, metricsRow])
        stack.axis = .vertical
        stack.spacing = TFSpacing.md

        card.contentView.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        if row.isBest {
            card.layer.borderColor = TFColor.accent.withAlphaComponent(0.3).cgColor
            card.layer.borderWidth = 1.5
        }

        return card
    }

    private func makeMetricLabel(title: String, value: String) -> UIView {
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = TFTypography.caption()
        titleLabel.textColor = TFColor.textTertiary

        let valueLabel = UILabel()
        valueLabel.text = value
        valueLabel.font = TFTypography.callout(weight: .semibold)
        valueLabel.textColor = TFColor.textPrimary

        let stack = UIStackView(arrangedSubviews: [titleLabel, valueLabel])
        stack.axis = .vertical
        stack.spacing = 2
        return stack
    }

    private func makeComparableScenarios() -> [(displayName: String, scenario: Scenario)] {
        let savedScenarios = ScenarioSelectionStore.shared.scenarios

        if savedScenarios.count >= 2 {
            return savedScenarios.map { ($0.name, $0) }
        }

        let base = ScenarioSelectionStore.shared.selectedScenario ?? savedScenarios.first ?? Scenario.sample

        let conservative = Scenario(
            name: base.name,
            monthlyTraffic: max(0, base.monthlyTraffic * 0.8),
            conversionRate: max(0, base.conversionRate * 0.8),
            pricePerSubscription: base.pricePerSubscription,
            monthlyRetentionRate: base.monthlyRetentionRate,
            customerAcquisitionCost: base.customerAcquisitionCost
        )

        let aggressive = Scenario(
            name: base.name,
            monthlyTraffic: max(0, base.monthlyTraffic * 1.2),
            conversionRate: max(0, base.conversionRate * 1.2),
            pricePerSubscription: base.pricePerSubscription,
            monthlyRetentionRate: min(base.monthlyRetentionRate * 1.05, 0.99),
            customerAcquisitionCost: base.customerAcquisitionCost
        )

        return [
            (RevenueLabStrings.compareConservative, conservative),
            (RevenueLabStrings.compareBase, base),
            (RevenueLabStrings.compareAggressive, aggressive)
        ]
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.0f", value)
    }
}
