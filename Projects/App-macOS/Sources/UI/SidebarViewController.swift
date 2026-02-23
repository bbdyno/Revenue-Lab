import AppKit
import SnapKit
import RevenueLabCore

final class SidebarViewController: NSViewController {
    weak var delegate: SidebarSelectionDelegate?

    private let appIconView = NSImageView()
    private let appNameLabel = NSTextField(labelWithString: "")
    private let sectionLabel = NSTextField(labelWithString: "")
    private let tableView = NSTableView()
    private let scrollView = NSScrollView()

    private let addButton = NSButton()
    private let editButton = NSButton()
    private let deleteButton = NSButton()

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

    // MARK: - UI Setup

    private func configureUI() {
        view.wantsLayer = true

        // App icon + name header
        let iconConfig = NSImage.SymbolConfiguration(pointSize: 20, weight: .semibold)
        appIconView.image = NSImage(systemSymbolName: "chart.line.uptrend.xyaxis", accessibilityDescription: nil)?
            .withSymbolConfiguration(iconConfig)
        appIconView.contentTintColor = RLColor.accent

        let iconBg = NSView()
        iconBg.wantsLayer = true
        iconBg.layer?.backgroundColor = RLColor.accent.withAlphaComponent(0.12).cgColor
        iconBg.layer?.cornerRadius = 10
        iconBg.addSubview(appIconView)
        appIconView.snp.makeConstraints { make in
            make.center.equalToSuperview()
            make.size.equalTo(20)
        }

        appNameLabel.stringValue = RevenueLabMacStrings.appName
        appNameLabel.font = RLTypography.title2()
        appNameLabel.textColor = RLColor.textPrimary

        let headerRow = NSStackView(views: [iconBg, appNameLabel])
        headerRow.orientation = .horizontal
        headerRow.spacing = RLSpacing.sm
        headerRow.alignment = .centerY

        iconBg.snp.makeConstraints { make in
            make.size.equalTo(36)
        }

        // Section label
        sectionLabel.stringValue = "MENU"
        sectionLabel.font = RLTypography.caption(weight: .semibold)
        sectionLabel.textColor = RLColor.textTertiary

        // Styled buttons
        configureButton(addButton, title: RevenueLabMacStrings.scenarioAdd, icon: "plus", action: #selector(didTapAdd))
        configureButton(editButton, title: RevenueLabMacStrings.scenarioEdit, icon: "pencil", action: #selector(didTapEdit))
        configureButton(deleteButton, title: RevenueLabMacStrings.scenarioDelete, icon: "trash", action: #selector(didTapDelete))
        deleteButton.contentTintColor = RLColor.destructive

        let buttonRow = NSStackView(views: [addButton, editButton, deleteButton])
        buttonRow.orientation = .horizontal
        buttonRow.spacing = RLSpacing.xs

        // Table view
        let column = NSTableColumn(identifier: NSUserInterfaceItemIdentifier("ScenarioColumn"))
        column.title = RevenueLabMacStrings.scenariosTitle
        tableView.addTableColumn(column)
        tableView.headerView = nil
        tableView.dataSource = self
        tableView.delegate = self
        tableView.rowHeight = 52
        tableView.backgroundColor = .clear
        tableView.selectionHighlightStyle = .regular
        tableView.intercellSpacing = NSSize(width: 0, height: 4)

        scrollView.borderType = .noBorder
        scrollView.hasVerticalScroller = true
        scrollView.drawsBackground = false
        scrollView.documentView = tableView

        // Layout
        view.addSubview(headerRow)
        view.addSubview(sectionLabel)
        view.addSubview(scrollView)
        view.addSubview(buttonRow)

        headerRow.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(RLSpacing.lg)
            make.leading.trailing.equalToSuperview().inset(RLSpacing.lg)
        }

        sectionLabel.snp.makeConstraints { make in
            make.top.equalTo(headerRow.snp.bottom).offset(RLSpacing.xl)
            make.leading.trailing.equalToSuperview().inset(RLSpacing.lg)
        }

        scrollView.snp.makeConstraints { make in
            make.top.equalTo(sectionLabel.snp.bottom).offset(RLSpacing.sm)
            make.leading.trailing.equalToSuperview().inset(RLSpacing.sm)
            make.bottom.equalTo(buttonRow.snp.top).offset(-RLSpacing.sm)
        }

        buttonRow.snp.makeConstraints { make in
            make.leading.trailing.equalToSuperview().inset(RLSpacing.lg)
            make.bottom.equalToSuperview().offset(-RLSpacing.lg)
        }
    }

    private func configureButton(_ button: NSButton, title: String, icon: String, action: Selector) {
        button.image = NSImage(systemSymbolName: icon, accessibilityDescription: title)
        button.imagePosition = .imageOnly
        button.bezelStyle = .recessed
        button.isBordered = false
        button.toolTip = title
        button.target = self
        button.action = action
        button.snp.makeConstraints { make in
            make.size.equalTo(28)
        }
    }

    // MARK: - Data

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
        let editor = ScenarioEditorViewController(mode: .create) { [weak self] scenario in
            guard let self else { return }
            self.scenarios.append(scenario)
            self.persistScenarios(selecting: self.scenarios.count - 1)
        }
        presentAsSheet(editor)
    }

    @objc
    private func didTapEdit() {
        guard let index = selectedIndex else { return }
        let current = scenarios[index]
        let editor = ScenarioEditorViewController(mode: .edit(current)) { [weak self] scenario in
            guard let self else { return }
            self.scenarios[index] = scenario
            self.persistScenarios(selecting: index)
        }
        presentAsSheet(editor)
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
        alert.alertStyle = .warning
        return alert.runModal() == .alertFirstButtonReturn
    }

    private func showAlert(message: String) {
        let alert = NSAlert()
        alert.messageText = RevenueLabMacStrings.appName
        alert.informativeText = message
        alert.addButton(withTitle: RevenueLabMacStrings.ok)
        alert.runModal()
    }
}

// MARK: - NSTableViewDataSource

extension SidebarViewController: NSTableViewDataSource {
    func numberOfRows(in tableView: NSTableView) -> Int {
        scenarios.count
    }
}

// MARK: - NSTableViewDelegate

extension SidebarViewController: NSTableViewDelegate {
    func tableView(_ tableView: NSTableView, viewFor tableColumn: NSTableColumn?, row: Int) -> NSView? {
        let identifier = NSUserInterfaceItemIdentifier("ScenarioCell")

        let cellView = tableView.makeView(withIdentifier: identifier, owner: nil) as? NSTableCellView ?? {
            let created = NSTableCellView()
            created.identifier = identifier

            let iconView = NSView()
            iconView.wantsLayer = true
            iconView.layer?.backgroundColor = RLColor.accent.withAlphaComponent(0.1).cgColor
            iconView.layer?.cornerRadius = 8

            let iconImage = NSImageView()
            let iconConfig = NSImage.SymbolConfiguration(pointSize: 12, weight: .medium)
            iconImage.image = NSImage(systemSymbolName: "chart.line.uptrend.xyaxis", accessibilityDescription: nil)?
                .withSymbolConfiguration(iconConfig)
            iconImage.contentTintColor = RLColor.accent
            iconView.addSubview(iconImage)
            iconImage.snp.makeConstraints { m in m.center.equalToSuperview() }
            iconView.snp.makeConstraints { m in m.size.equalTo(28) }

            let textField = NSTextField(labelWithString: "")
            textField.font = RLTypography.body(weight: .medium)
            textField.textColor = RLColor.textPrimary
            textField.lineBreakMode = .byTruncatingTail
            created.textField = textField

            let row = NSStackView(views: [iconView, textField])
            row.orientation = .horizontal
            row.spacing = RLSpacing.sm
            row.alignment = .centerY
            created.addSubview(row)
            row.snp.makeConstraints { make in
                make.leading.trailing.equalToSuperview().inset(RLSpacing.sm)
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
