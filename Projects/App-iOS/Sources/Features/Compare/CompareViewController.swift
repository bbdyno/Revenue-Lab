//
//  CompareViewController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import UIKit
import SnapKit
import RevenueLabCore

final class CompareViewController: UIViewController {
    private struct ComparableRow {
        let title: String
        let metrics: RevenueMetrics
        let isBest: Bool
    }

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var rows: [ComparableRow] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.tabCompare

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
        view.backgroundColor = .systemBackground

        tableView.dataSource = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "CompareCell")

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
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
    private func handleScenarioChange() {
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

        tableView.reloadData()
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
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
    }
}

extension CompareViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        rows.count
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        RevenueLabStrings.compareSummaryTitle
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "CompareCell", for: indexPath)
        let row = rows[indexPath.row]

        var content = UIListContentConfiguration.subtitleCell()
        content.text = row.isBest ? "\(row.title) · \(RevenueLabStrings.compareBestBadge)" : row.title
        content.secondaryText = [
            "\(RevenueLabStrings.resultRevenueMonthly): \(formatCurrency(row.metrics.monthlyRevenue))",
            "\(RevenueLabStrings.resultRevenueYearly): \(formatCurrency(row.metrics.yearlyRevenue))",
            "\(RevenueLabStrings.metricCacLtv): \(formatCurrency(row.metrics.cac))/\(formatCurrency(row.metrics.ltv))"
        ].joined(separator: "  |  ")

        cell.contentConfiguration = content
        return cell
    }
}
