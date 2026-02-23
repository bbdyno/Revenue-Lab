import AppKit
import SnapKit
import RevenueLabCore

final class ScenarioEditorViewController: NSViewController {
    enum Mode {
        case create
        case edit(Scenario)
    }

    private let mode: Mode
    private let onSave: (Scenario) -> Void

    private let nameField = NSTextField()
    private let trafficField = NSTextField()
    private let conversionField = NSTextField()
    private let priceField = NSTextField()
    private let retentionField = NSTextField()
    private let cacField = NSTextField()

    private let cancelButton = NSButton()
    private let saveButton = NSButton()

    init(mode: Mode, onSave: @escaping (Scenario) -> Void) {
        self.mode = mode
        self.onSave = onSave
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func loadView() {
        view = NSView()
        preferredContentSize = NSSize(width: 440, height: 520)
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        applyInitialValues()
    }

    // MARK: - UI

    private func configureUI() {
        view.wantsLayer = true

        // Title
        let titleLabel = NSTextField(labelWithString: modeTitle)
        titleLabel.font = RLTypography.title1()
        titleLabel.textColor = RLColor.textPrimary

        let subtitleLabel = NSTextField(labelWithString: RevenueLabMacStrings.scenarioEditorSubtitle)
        subtitleLabel.font = RLTypography.callout()
        subtitleLabel.textColor = RLColor.textSecondary

        let headerStack = NSStackView(views: [titleLabel, subtitleLabel])
        headerStack.orientation = .vertical
        headerStack.spacing = RLSpacing.xs
        headerStack.alignment = .leading

        // Form
        let formStack = NSStackView()
        formStack.orientation = .vertical
        formStack.spacing = RLSpacing.md
        formStack.alignment = .leading

        addFormRow(nameField, title: RevenueLabMacStrings.scenarioInputName, placeholder: "My Scenario", to: formStack)
        addFormRow(trafficField, title: RevenueLabMacStrings.scenarioInputTraffic, placeholder: "10000", to: formStack)
        addFormRow(conversionField, title: RevenueLabMacStrings.scenarioInputConversionRate, placeholder: "3.50", to: formStack)
        addFormRow(priceField, title: RevenueLabMacStrings.scenarioInputPrice, placeholder: "9.99", to: formStack)
        addFormRow(retentionField, title: RevenueLabMacStrings.scenarioInputRetentionRate, placeholder: "85.00", to: formStack)
        addFormRow(cacField, title: RevenueLabMacStrings.scenarioInputCAC, placeholder: "5.00", to: formStack)

        // Buttons
        cancelButton.title = RevenueLabMacStrings.scenarioCancel
        cancelButton.bezelStyle = .rounded
        cancelButton.controlSize = .large
        cancelButton.target = self
        cancelButton.action = #selector(didTapCancel)
        cancelButton.keyEquivalent = "\u{1b}"

        saveButton.title = RevenueLabMacStrings.scenarioSave
        saveButton.bezelStyle = .rounded
        saveButton.controlSize = .large
        saveButton.hasDestructiveAction = false
        saveButton.keyEquivalent = "\r"
        saveButton.target = self
        saveButton.action = #selector(didTapSave)

        let spacer = NSView()
        spacer.setContentHuggingPriority(.defaultLow, for: .horizontal)

        let buttonRow = NSStackView(views: [spacer, cancelButton, saveButton])
        buttonRow.orientation = .horizontal
        buttonRow.spacing = RLSpacing.sm

        // Separator
        let separator = NSBox()
        separator.boxType = .separator

        // Main layout
        let mainStack = NSStackView(views: [headerStack, separator, formStack, buttonRow])
        mainStack.orientation = .vertical
        mainStack.spacing = RLSpacing.lg
        mainStack.alignment = .leading

        view.addSubview(mainStack)
        mainStack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(RLSpacing.xl)
        }

        headerStack.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
        separator.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
        formStack.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
        buttonRow.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
    }

    private func addFormRow(_ textField: NSTextField, title: String, placeholder: String, to stack: NSStackView) {
        let label = NSTextField(labelWithString: title)
        label.font = RLTypography.callout(weight: .medium)
        label.textColor = RLColor.textSecondary

        textField.font = RLTypography.body()
        textField.placeholderString = placeholder
        textField.controlSize = .large
        textField.focusRingType = .exterior
        textField.bezelStyle = .roundedBezel
        textField.usesSingleLineMode = true

        let row = NSStackView(views: [label, textField])
        row.orientation = .vertical
        row.spacing = 4
        row.alignment = .leading
        stack.addArrangedSubview(row)

        row.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
        textField.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
    }

    // MARK: - Values

    private func applyInitialValues() {
        let scenario: Scenario
        switch mode {
        case .create:
            scenario = Scenario.sample
        case .edit(let existing):
            scenario = existing
        }

        nameField.stringValue = scenario.name
        trafficField.stringValue = formatDecimal(scenario.monthlyTraffic)
        conversionField.stringValue = formatPercent(scenario.conversionRate)
        priceField.stringValue = formatDecimal(scenario.pricePerSubscription)
        retentionField.stringValue = formatPercent(scenario.monthlyRetentionRate)
        cacField.stringValue = formatDecimal(scenario.customerAcquisitionCost)
    }

    // MARK: - Actions

    @objc private func didTapCancel() {
        presentingViewController?.dismiss(self)
    }

    @objc private func didTapSave() {
        guard let scenario = makeScenarioFromInputs() else {
            showInvalidInputAlert()
            return
        }

        onSave(scenario)
        presentingViewController?.dismiss(self)
    }

    // MARK: - Helpers

    private var modeTitle: String {
        switch mode {
        case .create: return RevenueLabMacStrings.scenarioAdd
        case .edit: return RevenueLabMacStrings.scenarioEdit
        }
    }

    private func makeScenarioFromInputs() -> Scenario? {
        let name = nameField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard name.isEmpty == false else { return nil }

        guard let traffic = parseDecimal(trafficField.stringValue),
              let conversion = parseDecimal(conversionField.stringValue),
              let price = parseDecimal(priceField.stringValue),
              let retention = parseDecimal(retentionField.stringValue),
              let cac = parseDecimal(cacField.stringValue) else {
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

    private func parseDecimal(_ text: String) -> Double? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return nil }
        return Double(trimmed)
    }

    private func formatDecimal(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    private func formatPercent(_ ratio: Double) -> String {
        String(format: "%.2f", ratio * 100.0)
    }

    private func showInvalidInputAlert() {
        let alert = NSAlert()
        alert.messageText = RevenueLabMacStrings.scenarioEdit
        alert.informativeText = RevenueLabMacStrings.scenarioInvalidInput
        alert.addButton(withTitle: RevenueLabMacStrings.ok)
        alert.alertStyle = .warning
        alert.runModal()
    }
}
