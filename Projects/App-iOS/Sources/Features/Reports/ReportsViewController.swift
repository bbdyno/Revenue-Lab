//
//  ReportsViewController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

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

    private let summaryLabel = UILabel()
    private let chartView = LineChartView()
    private let runButton = UIButton(type: .system)
    private let exportButton = UIButton(type: .system)
    private let compareSwitch = UISwitch()
    private let compareLabel = UILabel()
    private let periodControl = UISegmentedControl(items: [])

    private var lastReportRows: [ReportRow] = []
    private var lastComparedScenarioName: String?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.tabReports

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
        view.backgroundColor = .systemBackground

        summaryLabel.numberOfLines = 0
        summaryLabel.font = .preferredFont(forTextStyle: .body)

        compareLabel.font = .preferredFont(forTextStyle: .subheadline)
        compareLabel.text = RevenueLabStrings.reportsCompareToggle

        runButton.setTitle(RevenueLabStrings.runSimulation, for: .normal)
        runButton.addTarget(self, action: #selector(didTapRun), for: .touchUpInside)

        exportButton.setTitle(RevenueLabStrings.reportsExportCsv, for: .normal)
        exportButton.addTarget(self, action: #selector(didTapExport), for: .touchUpInside)

        periodControl.insertSegment(withTitle: RevenueLabStrings.reportsPeriod6, at: 0, animated: false)
        periodControl.insertSegment(withTitle: RevenueLabStrings.reportsPeriod12, at: 1, animated: false)
        periodControl.insertSegment(withTitle: RevenueLabStrings.reportsPeriod24, at: 2, animated: false)
        periodControl.selectedSegmentIndex = ProjectionPeriod.twelveMonths.rawValue
        periodControl.addTarget(self, action: #selector(didChangePeriod), for: .valueChanged)

        compareSwitch.isOn = true
        compareSwitch.addTarget(self, action: #selector(didChangeCompareMode), for: .valueChanged)

        chartView.legend.enabled = true
        chartView.rightAxis.enabled = false
        chartView.xAxis.labelPosition = .bottom
        chartView.xAxis.granularity = 1
        chartView.leftAxis.axisMinimum = 0

        let compareRow = UIStackView(arrangedSubviews: [compareLabel, UIView(), compareSwitch])
        compareRow.axis = .horizontal
        compareRow.alignment = .center
        compareRow.spacing = 8

        let actionRow = UIStackView(arrangedSubviews: [runButton, exportButton])
        actionRow.axis = .horizontal
        actionRow.alignment = .center
        actionRow.spacing = 12

        view.addSubview(summaryLabel)
        view.addSubview(periodControl)
        view.addSubview(compareRow)
        view.addSubview(actionRow)
        view.addSubview(chartView)

        summaryLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(16)
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
        }

        periodControl.snp.makeConstraints { make in
            make.top.equalTo(summaryLabel.snp.bottom).offset(12)
            make.leading.trailing.equalTo(summaryLabel)
        }

        compareRow.snp.makeConstraints { make in
            make.top.equalTo(periodControl.snp.bottom).offset(12)
            make.leading.trailing.equalTo(summaryLabel)
        }

        actionRow.snp.makeConstraints { make in
            make.top.equalTo(compareRow.snp.bottom).offset(12)
            make.leading.equalTo(summaryLabel)
        }

        chartView.snp.makeConstraints { make in
            make.top.equalTo(actionRow.snp.bottom).offset(12)
            make.leading.trailing.bottom.equalTo(view.safeAreaLayoutGuide).inset(16)
        }
    }

    private func bindNotifications() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleScenarioChange),
            name: .scenarioSelectionDidChange,
            object: nil
        )
    }

    @objc
    private func didTapRun() {
        renderReport()
    }

    @objc
    private func didTapExport() {
        exportCSV()
    }

    @objc
    private func didChangePeriod() {
        renderReport()
    }

    @objc
    private func didChangeCompareMode() {
        renderReport()
    }

    @objc
    private func handleScenarioChange() {
        renderReport()
    }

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
        selectedDataSet.setColor(.systemBlue)
        selectedDataSet.circleRadius = 2.5
        selectedDataSet.setCircleColor(.systemBlue)
        selectedDataSet.drawValuesEnabled = false
        selectedDataSet.fillAlpha = 0.2
        selectedDataSet.drawFilledEnabled = true
        selectedDataSet.fillColor = .systemBlue

        var dataSets: [LineChartDataSet] = [selectedDataSet]

        if let comparedProjection {
            let comparedEntries = comparedProjection.enumerated().map { index, value in
                ChartDataEntry(x: Double(index + 1), y: value)
            }

            let comparedDataSet = LineChartDataSet(entries: comparedEntries, label: RevenueLabStrings.reportsComparedScenario)
            comparedDataSet.mode = .linear
            comparedDataSet.lineWidth = 2.0
            comparedDataSet.setColor(.systemOrange)
            comparedDataSet.setCircleColor(.systemOrange)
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
