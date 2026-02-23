//
//  ScenarioEditorViewController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import UIKit
import SnapKit
import RevenueLabCore

final class ScenarioEditorViewController: UIViewController {
    enum Mode {
        case create
        case edit(Scenario)
    }

    private let mode: Mode
    private let onSave: (Scenario) -> Void

    private let stackView = UIStackView()
    private let nameField = UITextField()
    private let trafficField = UITextField()
    private let conversionField = UITextField()
    private let priceField = UITextField()
    private let retentionField = UITextField()
    private let cacField = UITextField()

    init(mode: Mode, onSave: @escaping (Scenario) -> Void) {
        self.mode = mode
        self.onSave = onSave
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        applyInitialValues()
    }

    private func configureUI() {
        view.backgroundColor = TFColor.background
        title = modeTitle

        navigationItem.leftBarButtonItem = UIBarButtonItem(
            title: RevenueLabStrings.scenarioCancel,
            style: .plain,
            target: self,
            action: #selector(didTapCancel)
        )

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: RevenueLabStrings.scenarioSave,
            style: .done,
            target: self,
            action: #selector(didTapSave)
        )

        stackView.axis = .vertical
        stackView.spacing = TFSpacing.md

        view.addSubview(stackView)
        stackView.snp.makeConstraints { make in
            make.top.equalTo(view.safeAreaLayoutGuide).offset(TFSpacing.lg)
            make.leading.trailing.equalTo(view.safeAreaLayoutGuide).inset(TFSpacing.screenMargin)
        }

        addField(nameField, title: RevenueLabStrings.scenarioInputName, keyboardType: .default)
        addField(trafficField, title: RevenueLabStrings.scenarioInputTraffic, keyboardType: .decimalPad)
        addField(conversionField, title: RevenueLabStrings.scenarioInputConversionRate, keyboardType: .decimalPad)
        addField(priceField, title: RevenueLabStrings.scenarioInputPrice, keyboardType: .decimalPad)
        addField(retentionField, title: RevenueLabStrings.scenarioInputRetentionRate, keyboardType: .decimalPad)
        addField(cacField, title: RevenueLabStrings.scenarioInputCAC, keyboardType: .decimalPad)
    }

    private func addField(_ textField: UITextField, title: String, keyboardType: UIKeyboardType) {
        let titleLabel = UILabel()
        titleLabel.font = TFTypography.callout(weight: .medium)
        titleLabel.textColor = TFColor.textSecondary
        titleLabel.text = title

        textField.borderStyle = .roundedRect
        textField.keyboardType = keyboardType
        textField.autocorrectionType = .no
        textField.autocapitalizationType = .none

        let container = UIStackView(arrangedSubviews: [titleLabel, textField])
        container.axis = .vertical
        container.spacing = 6
        stackView.addArrangedSubview(container)
    }

    private func applyInitialValues() {
        let scenario: Scenario
        switch mode {
        case .create:
            scenario = Scenario.sample
        case .edit(let existing):
            scenario = existing
        }

        nameField.text = scenario.name
        trafficField.text = formatDecimal(scenario.monthlyTraffic)
        conversionField.text = formatPercent(scenario.conversionRate)
        priceField.text = formatDecimal(scenario.pricePerSubscription)
        retentionField.text = formatPercent(scenario.monthlyRetentionRate)
        cacField.text = formatDecimal(scenario.customerAcquisitionCost)
    }

    @objc
    private func didTapCancel() {
        dismiss(animated: true)
    }

    @objc
    private func didTapSave() {
        guard let scenario = makeScenarioFromInputs() else {
            showInvalidInputAlert()
            return
        }

        onSave(scenario)
        dismiss(animated: true)
    }

    private var modeTitle: String {
        switch mode {
        case .create:
            return RevenueLabStrings.scenarioAdd
        case .edit:
            return RevenueLabStrings.scenarioEdit
        }
    }

    private func makeScenarioFromInputs() -> Scenario? {
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
        guard name.isEmpty == false else { return nil }

        guard let traffic = parseDecimal(trafficField.text),
              let conversion = parseDecimal(conversionField.text),
              let price = parseDecimal(priceField.text),
              let retention = parseDecimal(retentionField.text),
              let cac = parseDecimal(cacField.text) else {
            return nil
        }

        guard traffic >= 0,
              price >= 0,
              cac >= 0,
              (0...100).contains(conversion),
              (0...100).contains(retention) else {
            return nil
        }

        let id: UUID
        switch mode {
        case .create:
            id = UUID()
        case .edit(let existing):
            id = existing.id
        }

        return Scenario(
            id: id,
            name: name,
            monthlyTraffic: traffic,
            conversionRate: conversion / 100.0,
            pricePerSubscription: price,
            monthlyRetentionRate: retention / 100.0,
            customerAcquisitionCost: cac
        )
    }

    private func parseDecimal(_ text: String?) -> Double? {
        guard let trimmed = text?.trimmingCharacters(in: .whitespacesAndNewlines),
              trimmed.isEmpty == false else {
            return nil
        }

        return Double(trimmed)
    }

    private func formatDecimal(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    private func formatPercent(_ ratio: Double) -> String {
        String(format: "%.2f", ratio * 100.0)
    }

    private func showInvalidInputAlert() {
        let alert = UIAlertController(
            title: RevenueLabStrings.scenarioEdit,
            message: RevenueLabStrings.scenarioInvalidInput,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: RevenueLabStrings.ok, style: .default))
        present(alert, animated: true)
    }
}
