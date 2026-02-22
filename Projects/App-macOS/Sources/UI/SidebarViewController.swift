//
//  SidebarViewController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import AppKit
import SnapKit
import RevenueLabCore

final class SidebarViewController: NSViewController {
    weak var delegate: SidebarSelectionDelegate?

    private let titleLabel = NSTextField(labelWithString: "")
    private let tableView = NSTableView()
    private let scrollView = NSScrollView()
    private let addButton = NSButton(title: "", target: nil, action: nil)
    private let editButton = NSButton(title: "", target: nil, action: nil)
    private let deleteButton = NSButton(title: "", target: nil, action: nil)

    private let scenarioStore = ScenarioStore()
    private var scenarios: [Scenario] = []

    override func loadView() {
        view = NSView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        loadScenarios()
    }

    private func configureUI() {
        titleLabel.font = NSFont.preferredFont(forTextStyle: .headline)
        titleLabel.stringValue = RevenueLabMacStrings.scenariosTitle

        addButton.title = RevenueLabMacStrings.scenarioAdd
        addButton.target = self
        addButton.action = #selector(didTapAdd)

        editButton.title = RevenueLabMacStrings.scenarioEdit
        editButton.target = self
        editButton.action = #selector(didTapEdit)

        deleteButton.title = RevenueLabMacStrings.scenarioDelete
        deleteButton.target = self
        deleteButton.action = #selector(didTapDelete)

        let buttonRow = NSStackView(views: [addButton, editButton, deleteButton])
        buttonRow.orientation = .horizontal
        buttonRow.spacing = 8
        buttonRow.alignment = .centerY

        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("ScenarioColumn"))
        column.title = RevenueLabMacStrings.scenariosTitle
        tableView.addTableColumn(column)
        tableView.headerView = nil
        tableView.dataSource = self
        tableView.delegate = self
        tableView.usesAlternatingRowBackgroundColors = true

        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = true
        scrollView.documentView = tableView

        view.addSubview(titleLabel)
        view.addSubview(buttonRow)
        view.addSubview(scrollView)

        titleLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(18)
            make.leading.trailing.equalToSuperview().inset(14)
        }

        buttonRow.snp.makeConstraints { make in
            make.top.equalTo(titleLabel.snp.bottom).offset(10)
            make.leading.trailing.equalToSuperview().inset(10)
        }

        scrollView.snp.makeConstraints { make in
            make.top.equalTo(buttonRow.snp.bottom).offset(10)
            make.leading.trailing.bottom.equalToSuperview().inset(10)
        }
    }

    private func loadScenarios() {
        scenarios = scenarioStore.loadScenarios()

        if scenarios.count == 1 {
            scenarios[0].name = RevenueLabMacStrings.sampleScenarioName
            try? scenarioStore.saveScenarios(scenarios)
        }

        tableView.reloadData()
        selectScenario(at: scenarios.isEmpty ? nil : 0)
    }

    @objc
    private func didTapAdd() {
        guard let created = presentScenarioEditor(existing: nil) else { return }
        scenarios.append(created)
        persistScenarios(selecting: scenarios.count - 1)
    }

    @objc
    private func didTapEdit() {
        guard let index = selectedIndex else { return }
        let current = scenarios[index]
        guard let edited = presentScenarioEditor(existing: current) else { return }
        scenarios[index] = edited
        persistScenarios(selecting: index)
    }

    @objc
    private func didTapDelete() {
        guard let index = selectedIndex else { return }
        guard confirmDelete() else { return }

        scenarios.remove(at: index)
        if scenarios.isEmpty {
            var fallback = Scenario.sample
            fallback.name = RevenueLabMacStrings.sampleScenarioName
            scenarios = [fallback]
        }

        let targetIndex = min(index, scenarios.count - 1)
        persistScenarios(selecting: targetIndex)
    }

    private var selectedIndex: Int? {
        let selected = tableView.selectedRow
        guard selected >= 0, selected < scenarios.count else { return nil }
        return selected
    }

    private func persistScenarios(selecting index: Int) {
        do {
            try scenarioStore.saveScenarios(scenarios)
        } catch {
            showAlert(message: RevenueLabMacStrings.scenarioSaveFailed)
            return
        }

        tableView.reloadData()
        selectScenario(at: index)
    }

    private func selectScenario(at index: Int?) {
        guard let index, index >= 0, index < scenarios.count else {
            tableView.deselectAll(nil)
            updateButtons()
            return
        }

        tableView.selectRowIndexes(IndexSet(integer: index), byExtendingSelection: false)
        delegate?.sidebarViewController(self, didSelect: scenarios[index])
        updateButtons()
    }

    private func updateButtons() {
        let hasSelection = selectedIndex != nil
        editButton.isEnabled = hasSelection
        deleteButton.isEnabled = hasSelection
    }

    private func confirmDelete() -> Bool {
        let alert = NSAlert()
        alert.messageText = RevenueLabMacStrings.scenarioDeleteConfirmTitle
        alert.informativeText = RevenueLabMacStrings.scenarioDeleteConfirmMessage
        alert.addButton(withTitle: RevenueLabMacStrings.scenarioDeleteConfirmAction)
        alert.addButton(withTitle: RevenueLabMacStrings.scenarioCancel)
        return alert.runModal() == .alertFirstButtonReturn
    }

    private func presentScenarioEditor(existing: Scenario?) -> Scenario? {
        let base = existing ?? Scenario.sample

        let nameField = NSTextField(string: base.name)
        let trafficField = NSTextField(string: decimalString(base.monthlyTraffic))
        let conversionField = NSTextField(string: decimalString(base.conversionRate * 100))
        let priceField = NSTextField(string: decimalString(base.pricePerSubscription))
        let retentionField = NSTextField(string: decimalString(base.monthlyRetentionRate * 100))
        let cacField = NSTextField(string: decimalString(base.customerAcquisitionCost))

        let accessory = NSStackView()
        accessory.orientation = .vertical
        accessory.spacing = 8
        accessory.alignment = .leading

        let fields: [(String, NSTextField)] = [
            (RevenueLabMacStrings.scenarioInputName, nameField),
            (RevenueLabMacStrings.scenarioInputTraffic, trafficField),
            (RevenueLabMacStrings.scenarioInputConversionRate, conversionField),
            (RevenueLabMacStrings.scenarioInputPrice, priceField),
            (RevenueLabMacStrings.scenarioInputRetentionRate, retentionField),
            (RevenueLabMacStrings.scenarioInputCAC, cacField)
        ]

        for (title, field) in fields {
            field.controlSize = .small
            field.frame.size.width = 220

            let rowLabel = NSTextField(labelWithString: title)
            let row = NSStackView(views: [rowLabel, field])
            row.orientation = .vertical
            row.spacing = 4
            row.alignment = .leading
            accessory.addArrangedSubview(row)
        }

        let alert = NSAlert()
        alert.messageText = existing == nil ? RevenueLabMacStrings.scenarioAdd : RevenueLabMacStrings.scenarioEdit
        alert.accessoryView = accessory
        alert.addButton(withTitle: RevenueLabMacStrings.scenarioSave)
        alert.addButton(withTitle: RevenueLabMacStrings.scenarioCancel)

        guard alert.runModal() == .alertFirstButtonReturn else {
            return nil
        }

        let name = nameField.stringValue.trimmingCharacters(in: .whitespacesAndNewlines)

        guard name.isEmpty == false,
              let traffic = Double(trafficField.stringValue),
              let conversion = Double(conversionField.stringValue),
              let price = Double(priceField.stringValue),
              let retention = Double(retentionField.stringValue),
              let cac = Double(cacField.stringValue),
              traffic >= 0,
              price >= 0,
              cac >= 0,
              (0...100).contains(conversion),
              (0...100).contains(retention) else {
            showAlert(message: RevenueLabMacStrings.scenarioInvalidInput)
            return nil
        }

        return Scenario(
            id: existing?.id ?? UUID(),
            name: name,
            monthlyTraffic: traffic,
            conversionRate: conversion / 100.0,
            pricePerSubscription: price,
            monthlyRetentionRate: retention / 100.0,
            customerAcquisitionCost: cac
        )
    }

    private func decimalString(_ value: Double) -> String {
        String(format: "%.2f", value)
    }

    private func showAlert(message: String) {
        let alert = NSAlert()
        alert.messageText = RevenueLabMacStrings.appName
        alert.informativeText = message
        alert.addButton(withTitle: RevenueLabMacStrings.ok)
        alert.runModal()
    }
}

extension SidebarViewController: NSTableViewDataSource {
    func numberOfRows(in tableView: NSTableView) -> Int {
        scenarios.count
    }
}

extension SidebarViewController: NSTableViewDelegate {
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let identifier = NSUserInterfaceItemIdentifier("ScenarioCell")

        let cellView = tableView.makeView(withIdentifier: identifier, owner: nil) as? NSTableCellView ?? {
            let created = NSTableCellView()
            created.identifier = identifier

            let textField = NSTextField(labelWithString: "")
            textField.lineBreakMode = .byTruncatingTail
            created.textField = textField
            created.addSubview(textField)
            textField.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(8)
                make.centerY.equalToSuperview()
            }

            return created
        }()

        cellView.textField?.stringValue = scenarios[row].name
        return cellView
    }

    func tableViewSelectionDidChange(_ notification: Notification) {
        updateButtons()

        guard let index = selectedIndex else { return }
        delegate?.sidebarViewController(self, didSelect: scenarios[index])
    }
}
