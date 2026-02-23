import AppKit
import SnapKit
import DGCharts
import RevenueLabCore

@MainActor
final class ContentViewController: NSViewController {

    // MARK: - UI Elements

    private let scrollView = NSScrollView()
    private let contentStack = NSStackView()

    // Header
    private let titleLabel = NSTextField(labelWithString: "")
    private let subtitleLabel = NSTextField(labelWithString: "")

    // Tabs
    private let tabControl = NSSegmentedControl()

    // Metrics cards
    private let metricsGrid = NSStackView()
    private let mrrCard = MetricCardMac()
    private let arrCard = MetricCardMac()
    private let monthlyCard = MetricCardMac()
    private let yearlyCard = MetricCardMac()
    private let cacCard = MetricCardMac()
    private let ltvCard = MetricCardMac()

    // Chart
    private let chartContainer = NSView()
    private let chartView = LineChartView()
    private let periodControl = NSSegmentedControl()

    // Compare
    private let compareStack = NSStackView()

    // Buttons
    private let runButton = NSButton()
    private let exportButton = NSButton()

    // Settings
    private let settingsStack = NSStackView()
    private let versionLabel = NSTextField(labelWithString: "")
    private let buildLabel = NSTextField(labelWithString: "")
    private let proStatusLabel = NSTextField(labelWithString: "")
    private let upgradeButton = NSButton()
    private let restoreButton = NSButton()

    // Data
    private let purchaseManager: PurchaseManaging
    private var selectedScenario: Scenario?
    private var availableProducts: [StoreProduct] = []

    private enum Tab: Int {
        case overview = 0
        case compare
        case reports
        case settings
    }

    // MARK: - Init

    override func loadView() {
        view = NSView()
    }

    init() {
        self.purchaseManager = PurchaseManager.shared
        super.init(nibName: nil, bundle: nil)
    }

    init(purchaseManager: PurchaseManaging) {
        self.purchaseManager = purchaseManager
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    // MARK: - Lifecycle

    override func viewDidLoad() {
        super.viewDidLoad()
        configureUI()
        bindBuildInfo()
        bindPurchaseState()
        switchToTab(.overview)

        Task { await refreshPurchaseData() }
    }

    func updateScenario(_ scenario: Scenario) {
        selectedScenario = scenario
        renderCurrentTab()
    }

    // MARK: - UI Setup

    private func configureUI() {
        view.wantsLayer = true

        // Scroll view
        scrollView.hasVerticalScroller = true
        scrollView.hasHorizontalScroller = false
        scrollView.drawsBackground = false
        scrollView.borderType = .noBorder
        scrollView.autohidesScrollers = true

        let clipView = NSClipView()
        clipView.drawsBackground = false
        scrollView.contentView = clipView

        view.addSubview(scrollView)
        scrollView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        // Content stack
        contentStack.orientation = .vertical
        contentStack.spacing = RLSpacing.lg
        contentStack.alignment = .leading
        contentStack.edgeInsets = NSEdgeInsets(
            top: RLSpacing.xl,
            left: RLSpacing.margin,
            bottom: RLSpacing.xxl,
            right: RLSpacing.margin
        )

        let flippedContainer = FlippedView()
        flippedContainer.addSubview(contentStack)
        contentStack.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }

        scrollView.documentView = flippedContainer

        // Pin documentView width to clipView so content resizes with window
        flippedContainer.snp.makeConstraints { make in
            make.width.equalTo(scrollView.contentView)
        }

        // Title
        titleLabel.font = RLTypography.largeTitle()
        titleLabel.textColor = RLColor.textPrimary
        titleLabel.lineBreakMode = .byTruncatingTail
        titleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        subtitleLabel.font = RLTypography.callout()
        subtitleLabel.textColor = RLColor.textSecondary
        subtitleLabel.lineBreakMode = .byTruncatingTail
        subtitleLabel.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        let headerStack = NSStackView(views: [titleLabel, subtitleLabel])
        headerStack.orientation = .vertical
        headerStack.spacing = RLSpacing.xs
        headerStack.alignment = .leading
        contentStack.addArrangedSubview(headerStack)
        headerStack.snp.makeConstraints { make in
            make.width.equalToSuperview().offset(-(RLSpacing.margin * 2))
        }

        // Tab control
        tabControl.segmentCount = 4
        tabControl.setLabel(RevenueLabMacStrings.simulatorTitle, forSegment: 0)
        tabControl.setLabel(RevenueLabMacStrings.tabCompare, forSegment: 1)
        tabControl.setLabel(RevenueLabMacStrings.tabReports, forSegment: 2)
        tabControl.setLabel(RevenueLabMacStrings.settingsTitle, forSegment: 3)
        tabControl.segmentStyle = .texturedSquare
        tabControl.selectedSegment = 0
        tabControl.target = self
        tabControl.action = #selector(tabChanged)
        contentStack.addArrangedSubview(tabControl)

        // ---- Overview section ----
        buildMetricsGrid()
        contentStack.addArrangedSubview(metricsGrid)
        metricsGrid.snp.makeConstraints { make in
            make.width.equalToSuperview().offset(-(RLSpacing.margin * 2))
        }

        // Button row
        configureActionButton(runButton, title: RevenueLabMacStrings.runSimulation, icon: "play.fill", action: #selector(didTapRun))
        configureActionButton(exportButton, title: RevenueLabMacStrings.reportsExportCsv, icon: "square.and.arrow.up", action: #selector(didTapExport))
        let actionRow = NSStackView(views: [runButton, exportButton])
        actionRow.orientation = .horizontal
        actionRow.spacing = RLSpacing.sm
        contentStack.addArrangedSubview(actionRow)

        // ---- Chart section ----
        periodControl.segmentCount = 3
        periodControl.setLabel(RevenueLabMacStrings.reportsPeriod6, forSegment: 0)
        periodControl.setLabel(RevenueLabMacStrings.reportsPeriod12, forSegment: 1)
        periodControl.setLabel(RevenueLabMacStrings.reportsPeriod24, forSegment: 2)
        periodControl.selectedSegment = 1
        periodControl.target = self
        periodControl.action = #selector(periodChanged)
        contentStack.addArrangedSubview(periodControl)

        chartView.legend.enabled = true
        chartView.rightAxis.enabled = false
        chartView.xAxis.labelPosition = .bottom
        chartView.xAxis.granularity = 1
        chartView.leftAxis.axisMinimum = 0

        chartContainer.wantsLayer = true
        chartContainer.layer?.backgroundColor = RLColor.cardBackground.cgColor
        chartContainer.layer?.cornerRadius = RLRadius.card
        chartContainer.layer?.borderWidth = 1
        chartContainer.layer?.borderColor = RLColor.cardBorder.cgColor
        chartContainer.addSubview(chartView)
        chartView.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(RLSpacing.lg)
        }
        contentStack.addArrangedSubview(chartContainer)
        chartContainer.snp.makeConstraints { make in
            make.width.equalToSuperview().offset(-(RLSpacing.margin * 2))
            make.height.equalTo(300)
        }

        // ---- Compare section ----
        compareStack.orientation = .vertical
        compareStack.spacing = RLSpacing.sm
        compareStack.alignment = .leading
        contentStack.addArrangedSubview(compareStack)
        compareStack.snp.makeConstraints { make in
            make.width.equalToSuperview().offset(-(RLSpacing.margin * 2))
        }

        // ---- Settings section ----
        settingsStack.orientation = .vertical
        settingsStack.spacing = RLSpacing.md
        settingsStack.alignment = .leading

        proStatusLabel.font = RLTypography.body(weight: .medium)
        proStatusLabel.textColor = RLColor.textPrimary

        configureActionButton(upgradeButton, title: RevenueLabMacStrings.upgradeToPro, icon: "star.fill", action: #selector(didTapUpgrade))
        configureActionButton(restoreButton, title: RevenueLabMacStrings.restorePurchases, icon: "arrow.clockwise", action: #selector(didTapRestore))

        versionLabel.font = RLTypography.callout()
        versionLabel.textColor = RLColor.textSecondary
        buildLabel.font = RLTypography.callout()
        buildLabel.textColor = RLColor.textSecondary

        let iapRow = NSStackView(views: [upgradeButton, restoreButton])
        iapRow.orientation = .horizontal
        iapRow.spacing = RLSpacing.sm

        settingsStack.addArrangedSubview(proStatusLabel)
        settingsStack.addArrangedSubview(iapRow)
        settingsStack.addArrangedSubview(versionLabel)
        settingsStack.addArrangedSubview(buildLabel)

        contentStack.addArrangedSubview(settingsStack)
        settingsStack.snp.makeConstraints { make in
            make.width.equalToSuperview().offset(-(RLSpacing.margin * 2))
        }
    }

    private func buildMetricsGrid() {
        let row1 = NSStackView(views: [mrrCard, arrCard, monthlyCard])
        row1.orientation = .horizontal
        row1.spacing = RLSpacing.md
        row1.distribution = .fillEqually

        let row2 = NSStackView(views: [yearlyCard, cacCard, ltvCard])
        row2.orientation = .horizontal
        row2.spacing = RLSpacing.md
        row2.distribution = .fillEqually

        metricsGrid.orientation = .vertical
        metricsGrid.spacing = RLSpacing.md
        metricsGrid.alignment = .leading
        metricsGrid.addArrangedSubview(row1)
        metricsGrid.addArrangedSubview(row2)

        row1.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
        row2.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }
    }

    private func configureActionButton(_ button: NSButton, title: String, icon: String, action: Selector) {
        button.title = title
        button.image = NSImage(systemSymbolName: icon, accessibilityDescription: title)
        button.imagePosition = .imageLeading
        button.bezelStyle = .rounded
        button.controlSize = .regular
        button.target = self
        button.action = action
    }

    // MARK: - Tab Switching

    @objc private func tabChanged() {
        guard let tab = Tab(rawValue: tabControl.selectedSegment) else { return }
        switchToTab(tab)
    }

    private func switchToTab(_ tab: Tab) {
        // Hide all sections
        metricsGrid.isHidden = true
        chartContainer.isHidden = true
        periodControl.isHidden = true
        compareStack.isHidden = true
        settingsStack.isHidden = true
        runButton.superview?.isHidden = true
        exportButton.superview?.isHidden = true

        switch tab {
        case .overview:
            metricsGrid.isHidden = false
            runButton.superview?.isHidden = false
            renderMetrics()

        case .compare:
            compareStack.isHidden = false
            renderCompare()

        case .reports:
            chartContainer.isHidden = false
            periodControl.isHidden = false
            exportButton.superview?.isHidden = false
            renderChart()

        case .settings:
            settingsStack.isHidden = false
            renderPurchaseStatus()
        }

        updateHeader(for: tab)
    }

    private func updateHeader(for tab: Tab) {
        let scenario = selectedScenario
        switch tab {
        case .overview:
            titleLabel.stringValue = scenario?.name ?? RevenueLabMacStrings.noScenarioSelected
            subtitleLabel.stringValue = RevenueLabMacStrings.simulatorTitle
        case .compare:
            titleLabel.stringValue = RevenueLabMacStrings.compareSummaryTitle
            subtitleLabel.stringValue = ""
        case .reports:
            titleLabel.stringValue = RevenueLabMacStrings.reportsProjectionTitle
            subtitleLabel.stringValue = scenario?.name ?? ""
        case .settings:
            titleLabel.stringValue = RevenueLabMacStrings.settingsTitle
            subtitleLabel.stringValue = ""
        }
    }

    private func renderCurrentTab() {
        guard let tab = Tab(rawValue: tabControl.selectedSegment) else { return }
        switchToTab(tab)
    }

    // MARK: - Render Metrics

    private func renderMetrics() {
        guard let scenario = selectedScenario else {
            titleLabel.stringValue = RevenueLabMacStrings.noScenarioSelected
            return
        }

        let metrics = RevenueCalculator.calculate(for: scenario)

        mrrCard.configure(title: RevenueLabMacStrings.metricMRR, value: formatCurrency(metrics.mrr), color: RLColor.accent)
        arrCard.configure(title: RevenueLabMacStrings.metricARR, value: formatCurrency(metrics.arr), color: RLColor.sky)
        monthlyCard.configure(title: RevenueLabMacStrings.resultRevenueMonthly, value: formatCurrency(metrics.monthlyRevenue), color: RLColor.lavender)
        yearlyCard.configure(title: RevenueLabMacStrings.resultRevenueYearly, value: formatCurrency(metrics.yearlyRevenue), color: RLColor.pink)
        cacCard.configure(title: "CAC", value: formatCurrency(metrics.cac), color: RLColor.warning)
        ltvCard.configure(title: "LTV", value: formatCurrency(metrics.ltv), color: RLColor.success)
    }

    // MARK: - Render Compare

    private func renderCompare() {
        compareStack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        let scenarios = makeComparableScenarios()
        let metrics = scenarios.map { RevenueCalculator.calculate(for: $0.scenario) }
        let best = metrics.map(\.monthlyRevenue).max() ?? 0

        let header = NSTextField(labelWithString: RevenueLabMacStrings.compareSummaryTitle)
        header.font = RLTypography.caption(weight: .semibold)
        header.textColor = RLColor.textTertiary
        compareStack.addArrangedSubview(header)

        for (item, metric) in zip(scenarios, metrics) {
            let card = makeCompareRow(
                name: item.displayName,
                metric: metric,
                isBest: metric.monthlyRevenue == best
            )
            compareStack.addArrangedSubview(card)
            card.snp.makeConstraints { make in
                make.width.equalToSuperview()
            }
        }
    }

    private func makeCompareRow(name: String, metric: RevenueMetrics, isBest: Bool) -> NSView {
        let card = NSView()
        card.wantsLayer = true
        card.layer?.backgroundColor = RLColor.cardBackground.cgColor
        card.layer?.cornerRadius = RLRadius.card
        card.layer?.borderWidth = isBest ? 1.5 : 1
        card.layer?.borderColor = isBest ? RLColor.accent.withAlphaComponent(0.4).cgColor : RLColor.cardBorder.cgColor

        let nameLabel = NSTextField(labelWithString: isBest ? "\(name) · \(RevenueLabMacStrings.compareBestBadge)" : name)
        nameLabel.font = RLTypography.body(weight: .semibold)
        nameLabel.textColor = RLColor.textPrimary

        let monthly = makeMetricField(label: RevenueLabMacStrings.resultRevenueMonthly, value: formatCurrency(metric.monthlyRevenue))
        let yearly = makeMetricField(label: RevenueLabMacStrings.resultRevenueYearly, value: formatCurrency(metric.yearlyRevenue))
        let cacLtv = makeMetricField(label: RevenueLabMacStrings.metricCacLtv, value: "\(formatCurrency(metric.cac)) / \(formatCurrency(metric.ltv))")

        let metricsRow = NSStackView(views: [monthly, yearly, cacLtv])
        metricsRow.orientation = .horizontal
        metricsRow.distribution = .fillEqually
        metricsRow.spacing = RLSpacing.md

        let stack = NSStackView(views: [nameLabel, metricsRow])
        stack.orientation = .vertical
        stack.spacing = RLSpacing.sm
        stack.alignment = .leading

        card.addSubview(stack)
        stack.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(RLSpacing.lg)
        }

        metricsRow.snp.makeConstraints { make in
            make.width.equalToSuperview()
        }

        return card
    }

    private func makeMetricField(label: String, value: String) -> NSView {
        let titleField = NSTextField(labelWithString: label)
        titleField.font = RLTypography.caption()
        titleField.textColor = RLColor.textTertiary

        let valueField = NSTextField(labelWithString: value)
        valueField.font = RLTypography.body(weight: .semibold)
        valueField.textColor = RLColor.textPrimary

        let stack = NSStackView(views: [titleField, valueField])
        stack.orientation = .vertical
        stack.spacing = 2
        return stack
    }

    // MARK: - Render Chart

    private func renderChart() {
        guard let scenario = selectedScenario else { return }
        let months = selectedPeriodMonths
        let projection = makeMonthlyProjection(for: scenario, months: months)

        let entries = projection.enumerated().map { index, value in
            ChartDataEntry(x: Double(index + 1), y: value)
        }

        let dataSet = LineChartDataSet(entries: entries, label: RevenueLabMacStrings.reportsSelectedScenario)
        dataSet.mode = .cubicBezier
        dataSet.lineWidth = 2.2
        dataSet.setColor(RLColor.accent)
        dataSet.circleRadius = 2.5
        dataSet.setCircleColor(RLColor.accent)
        dataSet.drawValuesEnabled = false
        dataSet.fillAlpha = 0.12
        dataSet.drawFilledEnabled = true
        dataSet.fillColor = RLColor.accent

        chartView.data = LineChartData(dataSets: [dataSet])
        chartView.animate(xAxisDuration: 0.35)
    }

    private var selectedPeriodMonths: Int {
        switch periodControl.selectedSegment {
        case 0: return 6
        case 2: return 24
        default: return 12
        }
    }

    @objc private func periodChanged() { renderChart() }

    // MARK: - Actions

    @objc private func didTapRun() {
        renderMetrics()
    }

    @objc private func didTapExport() {
        guard let scenario = selectedScenario else { return }
        let months = selectedPeriodMonths
        let projection = makeMonthlyProjection(for: scenario, months: months)

        var lines = ["Month,Revenue"]
        for (i, rev) in projection.enumerated() {
            lines.append("\(i + 1),\(String(format: "%.4f", rev))")
        }

        let csv = lines.joined(separator: "\n")
        let fileName = "\(RevenueLabMacStrings.reportsExportFileName)-\(timestamp()).csv"

        let panel = NSSavePanel()
        panel.nameFieldStringValue = fileName
        panel.allowedContentTypes = [.commaSeparatedText]

        guard panel.runModal() == .OK, let url = panel.url else { return }

        do {
            try csv.write(to: url, atomically: true, encoding: .utf8)
        } catch {
            showAlert(message: RevenueLabMacStrings.reportsExportFailed)
        }
    }

    @objc private func didTapUpgrade() {
        if availableProducts.isEmpty {
            showAlert(message: RevenueLabMacStrings.iapNoProducts)
            return
        }

        let menu = NSMenu()
        for product in availableProducts {
            let item = NSMenuItem(title: "\(product.displayName) (\(product.displayPrice))", action: #selector(didSelectProduct(_:)), keyEquivalent: "")
            item.target = self
            item.representedObject = product.id
            menu.addItem(item)
        }
        menu.popUp(positioning: nil, at: NSPoint(x: 0, y: upgradeButton.bounds.height + 4), in: upgradeButton)
    }

    @objc private func didSelectProduct(_ sender: NSMenuItem) {
        guard let productID = sender.representedObject as? String else { return }

        Task { [weak self] in
            guard let self else { return }
            do {
                let outcome = try await self.purchaseManager.purchase(productID: productID)
                switch outcome {
                case .purchased:
                    await self.refreshPurchaseData()
                    self.showAlert(message: RevenueLabMacStrings.iapPurchaseSuccess)
                case .pending:
                    self.showAlert(message: RevenueLabMacStrings.iapPurchasePending)
                case .cancelled:
                    self.showAlert(message: RevenueLabMacStrings.iapPurchaseCancelled)
                }
            } catch {
                self.showAlert(message: self.messageForPurchaseError(error))
            }
        }
    }

    @objc private func didTapRestore() {
        Task { [weak self] in
            guard let self else { return }
            do {
                let restored = try await self.purchaseManager.restore()
                await self.refreshPurchaseData()
                self.showAlert(message: restored ? RevenueLabMacStrings.iapRestoreSuccess : RevenueLabMacStrings.iapRestoreNoEntitlement)
            } catch {
                self.showAlert(message: self.messageForPurchaseError(error))
            }
        }
    }

    // MARK: - Purchase

    private func bindPurchaseState() {
        purchaseManager.onEntitlementChanged = { [weak self] _ in
            self?.renderPurchaseStatus()
        }
    }

    private func refreshPurchaseData() async {
        await purchaseManager.refreshEntitlements()
        do {
            availableProducts = try await purchaseManager.fetchProducts()
        } catch {
            availableProducts = []
        }
        renderPurchaseStatus()
    }

    private func renderPurchaseStatus() {
        let status = purchaseManager.isProUnlocked ? RevenueLabMacStrings.proStatusActive : RevenueLabMacStrings.proStatusInactive
        proStatusLabel.stringValue = "\(RevenueLabMacStrings.proStatusTitle): \(status)"
    }

    private func bindBuildInfo() {
        let info = AppBuildInfo(bundle: .main)
        versionLabel.stringValue = "\(RevenueLabMacStrings.versionLabel): \(info.version)"
        buildLabel.stringValue = "\(RevenueLabMacStrings.buildLabel): \(info.buildTag)"
    }

    // MARK: - Helpers

    private func makeComparableScenarios() -> [(displayName: String, scenario: Scenario)] {
        guard let base = selectedScenario else { return [] }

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
            (RevenueLabMacStrings.compareConservative, conservative),
            (RevenueLabMacStrings.compareBase, base),
            (RevenueLabMacStrings.compareAggressive, aggressive)
        ]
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

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        formatter.maximumFractionDigits = 0
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.0f", value)
    }

    private func timestamp() -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        return formatter.string(from: Date())
    }

    private func showAlert(message: String) {
        let alert = NSAlert()
        alert.messageText = RevenueLabMacStrings.appName
        alert.informativeText = message
        alert.addButton(withTitle: RevenueLabMacStrings.ok)
        alert.runModal()
    }

    private func messageForPurchaseError(_ error: Error) -> String {
        switch purchaseManager.classify(error: error) {
        case .network: return RevenueLabMacStrings.iapErrorNetwork
        case .unavailable: return RevenueLabMacStrings.iapErrorUnavailable
        case .notAllowed: return RevenueLabMacStrings.iapErrorNotAllowed
        case .verificationFailed: return RevenueLabMacStrings.iapErrorVerification
        case .productUnavailable: return RevenueLabMacStrings.iapErrorProductUnavailable
        case .unknown: return RevenueLabMacStrings.iapErrorUnknown
        }
    }
}

// MARK: - FlippedView

private final class FlippedView: NSView {
    override var isFlipped: Bool { true }
}

// MARK: - MetricCardMac

private final class MetricCardMac: NSView {
    private let titleField = NSTextField(labelWithString: "")
    private let valueField = NSTextField(labelWithString: "")
    private let colorBar = NSView()

    override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        setup()
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    private func setup() {
        wantsLayer = true
        layer?.backgroundColor = RLColor.cardBackground.cgColor
        layer?.cornerRadius = RLRadius.card
        layer?.borderWidth = 1
        layer?.borderColor = RLColor.cardBorder.cgColor

        colorBar.wantsLayer = true
        colorBar.layer?.cornerRadius = 2

        titleField.font = RLTypography.caption()
        titleField.textColor = RLColor.textSecondary
        titleField.lineBreakMode = .byTruncatingTail
        titleField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        valueField.font = RLTypography.title1()
        valueField.textColor = RLColor.textPrimary
        valueField.lineBreakMode = .byTruncatingTail
        valueField.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)

        addSubview(colorBar)
        addSubview(titleField)
        addSubview(valueField)

        colorBar.snp.makeConstraints { make in
            make.leading.top.equalToSuperview().offset(RLSpacing.md)
            make.size.equalTo(CGSize(width: 4, height: 24))
        }

        titleField.snp.makeConstraints { make in
            make.leading.equalTo(colorBar.snp.trailing).offset(RLSpacing.sm)
            make.trailing.equalToSuperview().offset(-RLSpacing.md)
            make.top.equalToSuperview().offset(RLSpacing.md)
        }

        valueField.snp.makeConstraints { make in
            make.leading.equalTo(titleField)
            make.trailing.equalTo(titleField)
            make.top.equalTo(titleField.snp.bottom).offset(RLSpacing.xs)
            make.bottom.equalToSuperview().offset(-RLSpacing.md)
        }

        snp.makeConstraints { make in
            make.height.greaterThanOrEqualTo(72)
        }
    }

    func configure(title: String, value: String, color: NSColor) {
        titleField.stringValue = title
        valueField.stringValue = value
        colorBar.layer?.backgroundColor = color.cgColor
    }
}
