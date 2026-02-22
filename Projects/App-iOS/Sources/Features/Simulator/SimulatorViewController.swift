//
//  SimulatorViewController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import UIKit
import SnapKit
import RevenueLabCore

final class SimulatorViewController: UIViewController {
    private let resultLabel = UILabel()
    private let runButton = UIButton(type: .system)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.simulatorTitle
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
        view.backgroundColor = .systemBackground

        resultLabel.numberOfLines = 0
        resultLabel.font = .preferredFont(forTextStyle: .body)

        runButton.setTitle(RevenueLabStrings.runSimulation, for: .normal)
        runButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        runButton.addTarget(self, action: #selector(didTapRun), for: .touchUpInside)

        view.addSubview(resultLabel)
        view.addSubview(runButton)

        resultLabel.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(24)
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(20)
        }

        runButton.snp.makeConstraints { make in
            make.top.equalTo(resultLabel.snp.bottom).offset(16)
            make.centerX.equalToSuperview()
        }
    }

    @objc
    private func didTapRun() {
        renderMetrics()
    }

    @objc
    private func handleScenarioChange() {
        renderMetrics()
    }

    private func renderMetrics() {
        let scenario = ScenarioSelectionStore.shared.selectedScenario ?? Scenario.sample
        let metrics = RevenueCalculator.calculate(for: scenario)

        let monthly = formatCurrency(metrics.monthlyRevenue)
        let yearly = formatCurrency(metrics.yearlyRevenue)

        resultLabel.text = [
            "\(RevenueLabStrings.resultRevenueMonthly): \(monthly)",
            "\(RevenueLabStrings.resultRevenueYearly): \(yearly)",
            "\(RevenueLabStrings.metricMRR): \(monthly)",
            "\(RevenueLabStrings.metricARR): \(yearly)",
            "\(RevenueLabStrings.metricCacLtv): \(formatCurrency(metrics.cac))/\(formatCurrency(metrics.ltv))"
        ].joined(separator: "\n")
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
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
