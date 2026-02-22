//
//  ContentViewController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import AppKit
import SnapKit
import RevenueLabCore

@MainActor
final class ContentViewController: NSViewController {
    private let scenarioLabel = NSTextField(labelWithString: "")
    private let resultLabel = NSTextField(wrappingLabelWithString: "")
    private let versionLabel = NSTextField(labelWithString: "")
    private let buildLabel = NSTextField(labelWithString: "")
    private let proStatusLabel = NSTextField(labelWithString: "")

    private let runButton = NSButton(title: "", target: nil, action: nil)
    private let upgradeButton = NSButton(title: "", target: nil, action: nil)
    private let restoreButton = NSButton(title: "", target: nil, action: nil)

    private let purchaseManager: PurchaseManaging

    private var selectedScenario: Scenario?
    private var availableProducts: [StoreProduct] = []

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
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        configureUI()
        bindBuildInfo()
        bindPurchaseState()
        renderContent()

        Task {
            await refreshPurchaseData()
        }
    }

    func updateScenario(_ scenario: Scenario) {
        selectedScenario = scenario
        renderContent()
    }

    private func configureUI() {
        runButton.title = RevenueLabMacStrings.runSimulation
        runButton.target = self
        runButton.action = #selector(didTapRun)

        upgradeButton.title = RevenueLabMacStrings.upgradeToPro
        upgradeButton.target = self
        upgradeButton.action = #selector(didTapUpgrade)

        restoreButton.title = RevenueLabMacStrings.restorePurchases
        restoreButton.target = self
        restoreButton.action = #selector(didTapRestore)

        scenarioLabel.font = NSFont.preferredFont(forTextStyle: .headline)
        resultLabel.maximumNumberOfLines = 0
        resultLabel.font = NSFont.monospacedDigitSystemFont(ofSize: 13, weight: .regular)
        proStatusLabel.font = NSFont.preferredFont(forTextStyle: .subheadline)

        view.addSubview(scenarioLabel)
        view.addSubview(resultLabel)
        view.addSubview(runButton)
        view.addSubview(upgradeButton)
        view.addSubview(restoreButton)
        view.addSubview(proStatusLabel)
        view.addSubview(versionLabel)
        view.addSubview(buildLabel)

        scenarioLabel.snp.makeConstraints { make in
            make.top.equalToSuperview().offset(24)
            make.leading.trailing.equalToSuperview().inset(24)
        }

        runButton.snp.makeConstraints { make in
            make.top.equalTo(scenarioLabel.snp.bottom).offset(12)
            make.leading.equalTo(scenarioLabel)
        }

        upgradeButton.snp.makeConstraints { make in
            make.leading.equalTo(runButton.snp.trailing).offset(12)
            make.centerY.equalTo(runButton)
        }

        restoreButton.snp.makeConstraints { make in
            make.leading.equalTo(upgradeButton.snp.trailing).offset(12)
            make.centerY.equalTo(runButton)
        }

        proStatusLabel.snp.makeConstraints { make in
            make.top.equalTo(runButton.snp.bottom).offset(12)
            make.leading.trailing.equalTo(scenarioLabel)
        }

        resultLabel.snp.makeConstraints { make in
            make.top.equalTo(proStatusLabel.snp.bottom).offset(12)
            make.leading.trailing.equalTo(scenarioLabel)
        }

        versionLabel.snp.makeConstraints { make in
            make.top.equalTo(resultLabel.snp.bottom).offset(24)
            make.leading.trailing.equalTo(scenarioLabel)
        }

        buildLabel.snp.makeConstraints { make in
            make.top.equalTo(versionLabel.snp.bottom).offset(8)
            make.leading.trailing.equalTo(scenarioLabel)
        }
    }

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

    @objc
    private func didTapRun() {
        renderContent()
    }

    @objc
    private func didTapUpgrade() {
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

    @objc
    private func didSelectProduct(_ sender: NSMenuItem) {
        guard let productID = sender.representedObject as? String else {
            return
        }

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

    @objc
    private func didTapRestore() {
        Task { [weak self] in
            guard let self else { return }

            do {
                let restored = try await self.purchaseManager.restore()
                await self.refreshPurchaseData()

                if restored {
                    self.showAlert(message: RevenueLabMacStrings.iapRestoreSuccess)
                } else {
                    self.showAlert(message: RevenueLabMacStrings.iapRestoreNoEntitlement)
                }
            } catch {
                self.showAlert(message: self.messageForPurchaseError(error))
            }
        }
    }

    private func renderPurchaseStatus() {
        let status = purchaseManager.isProUnlocked ? RevenueLabMacStrings.proStatusActive : RevenueLabMacStrings.proStatusInactive
        proStatusLabel.stringValue = "\(RevenueLabMacStrings.proStatusTitle): \(status)"
    }

    private func renderContent() {
        guard let selectedScenario else {
            scenarioLabel.stringValue = RevenueLabMacStrings.noScenarioSelected
            resultLabel.stringValue = ""
            return
        }

        let metrics = RevenueCalculator.calculate(for: selectedScenario)
        scenarioLabel.stringValue = "\(RevenueLabMacStrings.scenarioSummary): \(selectedScenario.name)"
        resultLabel.stringValue = [
            "\(RevenueLabMacStrings.resultRevenueMonthly): \(formatCurrency(metrics.monthlyRevenue))",
            "\(RevenueLabMacStrings.resultRevenueYearly): \(formatCurrency(metrics.yearlyRevenue))",
            "\(RevenueLabMacStrings.metricMRR): \(formatCurrency(metrics.mrr))",
            "\(RevenueLabMacStrings.metricARR): \(formatCurrency(metrics.arr))",
            "\(RevenueLabMacStrings.metricCacLtv): \(formatCurrency(metrics.cac))/\(formatCurrency(metrics.ltv))"
        ].joined(separator: "\n")
    }

    private func bindBuildInfo() {
        let info = AppBuildInfo(bundle: .main)
        versionLabel.stringValue = "\(RevenueLabMacStrings.versionLabel): \(info.version)"
        buildLabel.stringValue = "\(RevenueLabMacStrings.buildLabel): \(info.buildTag)"
    }

    private func formatCurrency(_ value: Double) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale.current
        return formatter.string(from: NSNumber(value: value)) ?? String(format: "%.2f", value)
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
        case .network:
            return RevenueLabMacStrings.iapErrorNetwork
        case .unavailable:
            return RevenueLabMacStrings.iapErrorUnavailable
        case .notAllowed:
            return RevenueLabMacStrings.iapErrorNotAllowed
        case .verificationFailed:
            return RevenueLabMacStrings.iapErrorVerification
        case .productUnavailable:
            return RevenueLabMacStrings.iapErrorProductUnavailable
        case .unknown:
            return RevenueLabMacStrings.iapErrorUnknown
        }
    }
}
