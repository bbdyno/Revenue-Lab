import UIKit
import SnapKit
import DGCharts
import RevenueLabCore

final class ReportsViewController: UIViewController {
    private enum ProjectionPeriod: Int, CaseIterable {
        case sixMonths
        case twelveMonths
        case twentyFourMonths

        var months: Int {
            switch self {
            case .sixMonths: return 6
            case .twelveMonths: return 12
            case .twentyFourMonths: return 24
            }
        }
    }

    private struct ReportRow {
        let month: Int
        let selectedRevenue: Double
        let comparedRevenue: Double?
    }

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private lazy var heroCard = TFHeroGuidanceCard(
        icon: "doc.text",
        title: RevenueLabStrings.heroReportsTitle,
        subtitle: RevenueLabStrings.heroReportsSubtitle,
        ctaTitle: RevenueLabStrings.heroReportsCTA
    )

    private lazy var tipBanner = TFDismissibleTipBanner(
        icon: "lightbulb.fill",
        text: RevenueLabStrings.tipReports,
        dismissKey: "RevenueLab.TipDismissed.Reports"
    )

    private let summaryCard = TFCardView()
    private let summaryLabel = UILabel()
    private let periodControl = UISegmentedControl(items: [])
    private let compareRow = UIStackView()
    private let compareLabel = UILabel()
    private let compareSwitch = UISwitch()
    private let chartCard = TFCardView()
    private let chartView = LineChartView()
    private let actionRow = UIStackView()
    private let runButton = TFPrimaryButton(title: "")
    private let exportButton = TFSecondaryButton(title: "")

    private var lastReportRows: [ReportRow] = []
    private var lastComparedScenarioName: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.tabReports
        view.backgroundColor = TFColor.background
        navigationController?.navigationBar.prefersLargeTitles = true

        configureUI()
        bindNotifications()
        renderReport()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        renderReport()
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

        // Summary card
        summaryLabel.numberOfLines = 0
        summaryLabel.font = TFTypography.callout()
        summaryLabel.textColor = TFColor.textPrimary
        summaryCard.contentView.addSubview(summaryLabel)
        summaryLabel.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
        contentStack.addArrangedSubview(summaryCard)

        // Period control
        periodControl.insertSegment(withTitle: RevenueLabStrings.reportsPeriod6, at: 0, animated: false)
        periodControl.insertSegment(withTitle: RevenueLabStrings.reportsPeriod12, at: 1, animated: false)
        periodControl.insertSegment(withTitle: RevenueLabStrings.reportsPeriod24, at: 2, animated: false)
        periodControl.selectedSegmentIndex = ProjectionPeriod.twelveMonths.rawValue
        periodControl.addTarget(self, action: #selector(didChangePeriod), for: .valueChanged)
        contentStack.addArrangedSubview(periodControl)

        // Compare toggle
        compareLabel.font = TFTypography.callout()
        compareLabel.text = RevenueLabStrings.reportsCompareToggle
        compareLabel.textColor = TFColor.textPrimary
        compareSwitch.isOn = true
        compareSwitch.onTintColor = TFColor.accent
        compareSwitch.addTarget(self, action: #selector(didChangeCompareMode), for: .valueChanged)
        compareRow.addArrangedSubview(compareLabel)
        compareRow.addArrangedSubview(UIView())
        compareRow.addArrangedSubview(compareSwitch)
        compareRow.axis = .horizontal
        compareRow.alignment = .center
        compareRow.spacing = TFSpacing.sm
        contentStack.addArrangedSubview(compareRow)

        // Chart card
        chartView.legend.enabled = true
        chartView.rightAxis.enabled = false
        chartView.xAxis.labelPosition = .bottom
        chartView.xAxis.granularity = 1
        chartView.leftAxis.axisMinimum = 0
        chartView.legend.textColor = TFColor.textSecondary
        chartView.xAxis.labelTextColor = TFColor.textSecondary
        chartView.leftAxis.labelTextColor = TFColor.textSecondary

        chartCard.contentView.addSubview(chartView)
        chartView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
            make.height.equalTo(240)
        }
        contentStack.addArrangedSubview(chartCard)

        // Action buttons
        runButton.updateTitle(RevenueLabStrings.runSimulation)
        runButton.addTarget(self, action: #selector(didTapRun), for: .touchUpInside)

        exportButton.updateTitle(RevenueLabStrings.reportsExportCsv)
        exportButton.addTarget(self, action: #selector(didTapExport), for: .touchUpInside)

        actionRow.axis = .horizontal
        actionRow.spacing = TFSpacing.md
        actionRow.distribution = .fillEqually
        actionRow.addArrangedSubview(runButton)
        actionRow.addArrangedSubview(exportButton)
        contentStack.addArrangedSubview(actionRow)
    }

    private func bindNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScenarioChange),
            name: .scenarioSelectionDidChange,
            object: nil
        )
    }

    @objc private func didTapRun() { renderReport() }
    @objc private func didTapExport() { exportCSV() }
    @objc private func didChangePeriod() { renderReport() }
    @objc private func didChangeCompareMode() { renderReport() }
    @objc private func handleScenarioChange() { renderReport() }

    private func renderReport() {
        let selectedScenario = ScenarioSelectionStore.shared.selectedScenario ?? Scenario.sample
        let period = selectedPeriod
        let selectedProjection = makeMonthlyProjection(for: selectedScenario, months: period.months)

        let comparedScenario = compareSwitch.isOn ? makeComparedScenario(from: selectedScenario) : nil
        let comparedProjection = comparedScenario.map { makeMonthlyProjection(for: $0, months: period.months) }
        lastComparedScenarioName = comparedScenario?.name

        lastReportRows = (0..<period.months).map { monthIndex in
            ReportRow(
                month: monthIndex + 1,
                selectedRevenue: selectedProjection[monthIndex],
                comparedRevenue: comparedProjection?[monthIndex]
            )
        }

        applyChart(
            selectedProjection: selectedProjection,
            comparedProjection: comparedProjection
        )

        let total = selectedProjection.reduce(0, +)

        var lines = [
            "\(RevenueLabStrings.reportsSelectedScenario): \(selectedScenario.name)",
            "\(RevenueLabStrings.reportsYearOneTotal): \(formatCurrency(total))"
        ]

        if let comparedScenario {
            lines.append("\(RevenueLabStrings.reportsComparedScenario): \(comparedScenario.name)")
        }

        summaryLabel.text = lines.joined(separator: "\n")
    }

    private var selectedPeriod: ProjectionPeriod {
        ProjectionPeriod(rawValue: periodControl.selectedSegmentIndex) ?? .twelveMonths
    }

    private func applyChart(selectedProjection: [Double], comparedProjection: [Double]?) {
        let selectedEntries = selectedProjection.enumerated().map { index, value in
            ChartDataEntry(x: Double(index + 1), y: value)
        }

        let selectedDataSet = LineChartDataSet(entries: selectedEntries, label: RevenueLabStrings.reportsSelectedScenario)
        selectedDataSet.mode = .cubicBezier
        selectedDataSet.lineWidth = 2.2
        selectedDataSet.setColor(TFColor.accent)
        selectedDataSet.circleRadius = 2.5
        selectedDataSet.setCircleColor(TFColor.accent)
        selectedDataSet.drawValuesEnabled = false
        selectedDataSet.fillAlpha = 0.12
        selectedDataSet.drawFilledEnabled = true
        selectedDataSet.fillColor = TFColor.accent

        var dataSets: [LineChartDataSet] = [selectedDataSet]

        if let comparedProjection {
            let comparedEntries = comparedProjection.enumerated().map { index, value in
                ChartDataEntry(x: Double(index + 1), y: value)
            }

            let comparedDataSet = LineChartDataSet(entries: comparedEntries, label: RevenueLabStrings.reportsComparedScenario)
            comparedDataSet.mode = .linear
            comparedDataSet.lineWidth = 2.0
            comparedDataSet.setColor(TFColor.lavender)
            comparedDataSet.setCircleColor(TFColor.lavender)
            comparedDataSet.circleRadius = 2.5
            comparedDataSet.drawValuesEnabled = false
            comparedDataSet.lineDashLengths = [6, 4]
            dataSets.append(comparedDataSet)
        }

        chartView.data = LineChartData(dataSets: dataSets)
        chartView.animate(xAxisDuration: 0.35)
    }

    private func makeComparedScenario(from base: Scenario) -> Scenario? {
        let scenarios = ScenarioSelectionStore.shared.scenarios
        if let existing = scenarios.first(where: { $0.id != base.id }) {
            return existing
        }

        return Scenario(
            name: RevenueLabStrings.compareConservative,
            monthlyTraffic: max(0, base.monthlyTraffic * 0.85),
            conversionRate: max(0, base.conversionRate * 0.85),
            pricePerSubscription: base.pricePerSubscription,
            monthlyRetentionRate: max(0, base.monthlyRetentionRate * 0.95),
            customerAcquisitionCost: base.customerAcquisitionCost
        )
    }

    private func makeMonthlyProjection(for scenario: Scenario, months: Int) -> [Double] {
        let newCustomers = max(0, scenario.monthlyTraffic * scenario.conversionRate)
        let retention = min(max(scenario.monthlyRetentionRate, 0), 0.999)

        var activeCustomers = 0.0
        var projection: [Double] = []
        projection.reserveCapacity(months)

        for _ in 1...months {
            activeCustomers = activeCustomers * retention + newCustomers
            projection.append(activeCustomers * scenario.pricePerSubscription)
        }

        return projection
    }

    private func exportCSV() {
        guard lastReportRows.isEmpty == false else { return }

        let hasCompared = lastReportRows.contains(where: { $0.comparedRevenue != nil })
        var lines: [String] = []

        if hasCompared {
            lines.append("Month,SelectedRevenue,ComparedRevenue")
        } else {
            lines.append("Month,SelectedRevenue")
        }

        for row in lastReportRows {
            if let compared = row.comparedRevenue {
                lines.append("\(row.month),\(decimalString(row.selectedRevenue)),\(decimalString(compared))")
            } else {
                lines.append("\(row.month),\(decimalString(row.selectedRevenue))")
            }
        }

        let csvContent = lines.joined(separator: "\n")
        let fileName = "\(RevenueLabStrings.reportsExportFileName)-\(timestamp()).csv"
        let url = FileManager.default.temporaryDirectory.appendingPathComponent(fileName)

        do {
            try csvContent.write(to: url, atomically: true, encoding: .utf8)
            let activityController = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            if let popover = activityController.popoverPresentationController {
                popover.sourceView = exportButton
                popover.sourceRect = exportButton.bounds
            }
            present(activityController, animated: true)
        } catch {
            showExportError()
        }
    }

    private func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter.string(from: Date())
    }

    private func decimalString(_ value: Double) -> String {
        String(format: "%.4f", value)
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }

    private func showExportError() {
        let alert = UIAlertController(
            title: RevenueLabStrings.tabReports,
            message: RevenueLabStrings.reportsExportFailed,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: RevenueLabStrings.ok, style: .default))
        present(alert, animated: true)
    }
}
