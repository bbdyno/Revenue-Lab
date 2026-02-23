import UIKit
import SnapKit

@MainActor
final class SettingsViewController: UIViewController {
    private enum Section: Int, CaseIterable {
        case about
        case pro
    }

    private enum ProRow: Int, CaseIterable {
        case status
        case upgrade
        case restore
    }

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()

    private lazy var heroCard = TFHeroGuidanceCard(
        icon: "gearshape",
        title: RevenueLabStrings.heroSettingsTitle,
        subtitle: RevenueLabStrings.heroSettingsSubtitle,
        ctaTitle: RevenueLabStrings.heroSettingsCTA
    )

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let purchaseManager: PurchaseManaging
    private var availableProducts: [StoreProduct] = []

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

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.settingsTitle
        view.backgroundColor = TFColor.background
        navigationController?.navigationBar.prefersLargeTitles = true

        configureUI()
        bindPurchaseState()

        Task {
            await refreshPurchaseData()
        }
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
                left: 0,
                bottom: TFSpacing.xxl,
                right: 0
            ))
            make.width.equalToSuperview()
        }

        // Hero (with margins)
        let heroWrapper = UIView()
        heroWrapper.addSubview(heroCard)
        heroCard.snp.makeConstraints { make in
            make.edges.equalToSuperview().inset(UIEdgeInsets(
                top: 0,
                left: TFSpacing.screenMargin,
                bottom: 0,
                right: TFSpacing.screenMargin
            ))
        }
        heroCard.onCTATapped = { [weak self] in self?.presentProductsActionSheet() }
        contentStack.addArrangedSubview(heroWrapper)

        // Table
        tableView.dataSource = self
        tableView.delegate = self
        tableView.isScrollEnabled = false
        tableView.backgroundColor = .clear

        contentStack.addArrangedSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.height.equalTo(300)
        }
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        tableView.layoutIfNeeded()
        let height = tableView.contentSize.height
        tableView.snp.updateConstraints { make in
            make.height.equalTo(height)
        }
    }

    private func bindPurchaseState() {
        purchaseManager.onEntitlementChanged = { [weak self] _ in
            guard let self else { return }
            self.reloadProSection()
        }
    }

    private func refreshPurchaseData() async {
        await purchaseManager.refreshEntitlements()

        do {
            availableProducts = try await purchaseManager.fetchProducts()
        } catch {
            availableProducts = []
        }

        reloadProSection()
    }

    private func reloadProSection() {
        let sectionIndex = IndexSet(integer: Section.pro.rawValue)

        if tableView.window == nil {
            tableView.reloadData()
            return
        }

        tableView.reloadSections(sectionIndex, with: .automatic)
    }

    private func showMessage(_ message: String) {
        let alert = UIAlertController(title: RevenueLabStrings.tabSettings, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: RevenueLabStrings.ok, style: .default))
        present(alert, animated: true)
    }

    private func presentProductsActionSheet() {
        if availableProducts.isEmpty {
            showMessage(RevenueLabStrings.iapNoProducts)
            return
        }

        let sheet = UIAlertController(title: RevenueLabStrings.upgradeToPro, message: nil, preferredStyle: .actionSheet)

        for product in availableProducts {
            let title = "\(product.displayName) (\(product.displayPrice))"
            sheet.addAction(UIAlertAction(title: title, style: .default, handler: { [weak self] _ in
                self?.startPurchase(productID: product.id)
            }))
        }

        sheet.addAction(UIAlertAction(title: RevenueLabStrings.ok, style: .cancel))

        if let popover = sheet.popoverPresentationController {
            let indexPath = IndexPath(row: ProRow.upgrade.rawValue, section: Section.pro.rawValue)
            popover.sourceView = tableView
            popover.sourceRect = tableView.rectForRow(at: indexPath)
        }

        present(sheet, animated: true)
    }

    private func startPurchase(productID: String) {
        Task { [weak self] in
            guard let self else { return }

            do {
                let outcome = try await self.purchaseManager.purchase(productID: productID)

                switch outcome {
                case .purchased:
                    await self.refreshPurchaseData()
                    self.showMessage(RevenueLabStrings.iapPurchaseSuccess)
                case .pending:
                    self.showMessage(RevenueLabStrings.iapPurchasePending)
                case .cancelled:
                    self.showMessage(RevenueLabStrings.iapPurchaseCancelled)
                }
            } catch {
                self.showMessage(messageForPurchaseError(error))
            }
        }
    }

    private func startRestore() {
        Task { [weak self] in
            guard let self else { return }

            do {
                let restored = try await self.purchaseManager.restore()
                await self.refreshPurchaseData()

                if restored {
                    self.showMessage(RevenueLabStrings.iapRestoreSuccess)
                } else {
                    self.showMessage(RevenueLabStrings.iapRestoreNoEntitlement)
                }
            } catch {
                self.showMessage(messageForPurchaseError(error))
            }
        }
    }

    private func proStatusText() -> String {
        purchaseManager.isProUnlocked ? RevenueLabStrings.proStatusActive : RevenueLabStrings.proStatusInactive
    }

    private func messageForPurchaseError(_ error: Error) -> String {
        switch purchaseManager.classify(error: error) {
        case .network:
            return RevenueLabStrings.iapErrorNetwork
        case .unavailable:
            return RevenueLabStrings.iapErrorUnavailable
        case .notAllowed:
            return RevenueLabStrings.iapErrorNotAllowed
        case .verificationFailed:
            return RevenueLabStrings.iapErrorVerification
        case .productUnavailable:
            return RevenueLabStrings.iapErrorProductUnavailable
        case .unknown:
            return RevenueLabStrings.iapErrorUnknown
        }
    }
}

extension SettingsViewController: UITableViewDataSource {
    func numberOfSections(in tableView: UITableView) -> Int {
        Section.allCases.count
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        guard let section = Section(rawValue: section) else { return 0 }

        switch section {
        case .about:
            return 1
        case .pro:
            return ProRow.allCases.count
        }
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        guard let section = Section(rawValue: section) else { return nil }

        switch section {
        case .about:
            return RevenueLabStrings.aboutTitle
        case .pro:
            return RevenueLabStrings.upgradeToPro
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let section = Section(rawValue: indexPath.section) else {
            return UITableViewCell(style: .default, reuseIdentifier: nil)
        }

        switch section {
        case .about:
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.textLabel?.text = RevenueLabStrings.aboutTitle
            cell.accessoryType = .disclosureIndicator
            return cell
        case .pro:
            return proCell(for: indexPath)
        }
    }

    private func proCell(for indexPath: IndexPath) -> UITableViewCell {
        guard let row = ProRow(rawValue: indexPath.row) else {
            return UITableViewCell(style: .default, reuseIdentifier: nil)
        }

        switch row {
        case .status:
            let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
            cell.selectionStyle = .none
            cell.textLabel?.text = RevenueLabStrings.proStatusTitle
            cell.detailTextLabel?.text = proStatusText()
            return cell
        case .upgrade:
            let cell = UITableViewCell(style: .value1, reuseIdentifier: nil)
            cell.textLabel?.text = RevenueLabStrings.upgradeToPro
            cell.detailTextLabel?.text = availableProducts.isEmpty ? RevenueLabStrings.iapNoProducts : "\(availableProducts.count)"
            cell.accessoryType = .disclosureIndicator
            return cell
        case .restore:
            let cell = UITableViewCell(style: .default, reuseIdentifier: nil)
            cell.textLabel?.text = RevenueLabStrings.restorePurchases
            cell.accessoryType = .none
            return cell
        }
    }
}

extension SettingsViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        defer { tableView.deselectRow(at: indexPath, animated: true) }

        guard let section = Section(rawValue: indexPath.section) else { return }

        switch section {
        case .about:
            navigationController?.pushViewController(AboutViewController(), animated: true)
        case .pro:
            guard let row = ProRow(rawValue: indexPath.row) else { return }

            switch row {
            case .status:
                break
            case .upgrade:
                presentProductsActionSheet()
            case .restore:
                startRestore()
            }
        }
    }
}
