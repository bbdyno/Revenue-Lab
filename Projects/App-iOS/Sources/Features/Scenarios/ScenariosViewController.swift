import UIKit
import SnapKit
import RevenueLabCore

final class ScenariosViewController: UIViewController {
    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let scenarioStore = ScenarioStore()
    private var scenarios: [Scenario] = []

    private lazy var heroCard = TFHeroGuidanceCard(
        icon: "list.bullet.rectangle.portrait",
        title: RevenueLabStrings.heroScenariosTitle,
        subtitle: RevenueLabStrings.heroScenariosSubtitle,
        ctaTitle: RevenueLabStrings.heroScenariosCTA
    )

    private lazy var tipBanner = TFDismissibleTipBanner(
        icon: "lightbulb.fill",
        text: RevenueLabStrings.tipScenarios,
        dismissKey: "RevenueLab.TipDismissed.Scenarios"
    )

    private lazy var emptyStateView = TFEmptyStateView(
        iconName: "chart.line.uptrend.xyaxis",
        title: RevenueLabStrings.emptyScenariosTitle,
        hints: [
            .init(icon: "plus.circle", text: RevenueLabStrings.emptyScenariosHint1),
            .init(icon: "slider.horizontal.3", text: RevenueLabStrings.emptyScenariosHint2),
            .init(icon: "arrow.left.arrow.right", text: RevenueLabStrings.emptyScenariosHint3)
        ],
        ctaTitle: RevenueLabStrings.emptyScenariosCTA,
        secondaryTitle: RevenueLabStrings.emptyScenariosSecondary
    )

    private let exampleSectionLabel = UILabel()
    private let exampleCard1 = TFScenarioExampleCard(
        name: "Pro SaaS Growth",
        chipTitle: "Subscription",
        chipColor: TFColor.accent,
        metric1: "$12.4k MRR",
        metric2: "1.2k Users"
    )
    private let exampleCard2 = TFScenarioExampleCard(
        name: "E-book Launch",
        chipTitle: "One-time",
        chipColor: TFColor.lavender,
        metric1: "$2.8k Profit",
        metric2: "140 Sales"
    )

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.scenariosTitle
        view.backgroundColor = TFColor.background
        navigationController?.navigationBar.prefersLargeTitles = true

        configureUI()
        loadScenarios()
    }

    private func configureUI() {
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "plus.circle.fill"),
            style: .plain,
            target: self,
            action: #selector(didTapAdd)
        )
        navigationItem.rightBarButtonItem?.tintColor = TFColor.accent

        // ScrollView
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
                left: TFSpacing.screenMargin,
                bottom: TFSpacing.xxl,
                right: TFSpacing.screenMargin
            ))
            make.width.equalToSuperview().offset(-TFSpacing.screenMargin * 2)
        }

        // Hero card
        heroCard.onCTATapped = { [weak self] in self?.didTapAdd() }
        contentStack.addArrangedSubview(heroCard)

        // Tip banner
        if !tipBanner.isDismissed {
            contentStack.addArrangedSubview(tipBanner)
            tipBanner.onDismiss = { [weak self] in
                self?.contentStack.layoutIfNeeded()
            }
        }

        // Table view for scenarios
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(ScenarioCardCell.self, forCellReuseIdentifier: ScenarioCardCell.reuseIdentifier)
        tableView.separatorStyle = .none
        tableView.backgroundColor = .clear
        tableView.isScrollEnabled = false
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 80
        contentStack.addArrangedSubview(tableView)

        // Empty state
        emptyStateView.onCTATapped = { [weak self] in self?.didTapAdd() }
        emptyStateView.onSecondaryTapped = { [weak self] in self?.importSampleScenario() }
        contentStack.addArrangedSubview(emptyStateView)

        // Example preview section
        exampleSectionLabel.text = RevenueLabStrings.examplePreviewTitle
        exampleSectionLabel.font = TFTypography.caption(weight: .medium)
        exampleSectionLabel.textColor = TFColor.textTertiary
        contentStack.addArrangedSubview(exampleSectionLabel)
        contentStack.addArrangedSubview(exampleCard1)
        contentStack.addArrangedSubview(exampleCard2)
    }

    private func loadScenarios() {
        scenarios = scenarioStore.loadScenarios()

        if scenarios.count == 1 {
            scenarios[0].name = RevenueLabStrings.sampleScenarioName
            try? scenarioStore.saveScenarios(scenarios)
        }

        ScenarioSelectionStore.shared.replaceScenarios(scenarios)
        updateViewState()
    }

    private func updateViewState() {
        let hasScenarios = !scenarios.isEmpty
        tableView.isHidden = !hasScenarios
        emptyStateView.isHidden = hasScenarios
        exampleSectionLabel.isHidden = hasScenarios
        exampleCard1.isHidden = hasScenarios
        exampleCard2.isHidden = hasScenarios

        tableView.reloadData()

        // Update table height
        tableView.layoutIfNeeded()
        tableView.snp.remakeConstraints { make in
            make.height.equalTo(tableView.contentSize.height)
        }
    }

    private func importSampleScenario() {
        var sample = Scenario.sample
        sample.name = RevenueLabStrings.sampleScenarioName
        scenarios = [sample]
        persistScenarios(selecting: sample.id)
    }

    @objc
    private func didTapAdd() {
        let editor = ScenarioEditorViewController(mode: .create) { [weak self] created in
            self?.createScenario(created)
        }
        presentEditor(editor)
    }

    private func createScenario(_ scenario: Scenario) {
        scenarios.append(scenario)
        persistScenarios(selecting: scenario.id)
    }

    private func editScenario(_ scenario: Scenario) {
        let editor = ScenarioEditorViewController(mode: .edit(scenario)) { [weak self] updated in
            guard let self,
                  let index = self.scenarios.firstIndex(where: { $0.id == updated.id }) else {
                return
            }
            self.scenarios[index] = updated
            self.persistScenarios(selecting: updated.id)
        }
        presentEditor(editor)
    }

    private func deleteScenario(at index: Int) {
        guard index >= 0, index < scenarios.count else { return }

        scenarios.remove(at: index)

        if scenarios.isEmpty {
            persistScenarios(selecting: nil)
        } else {
            let selectedID = scenarios[min(index, scenarios.count - 1)].id
            persistScenarios(selecting: selectedID)
        }
    }

    private func presentDeleteConfirmation(index: Int) {
        let alert = UIAlertController(
            title: RevenueLabStrings.scenarioDeleteConfirmTitle,
            message: RevenueLabStrings.scenarioDeleteConfirmMessage,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: RevenueLabStrings.scenarioCancel, style: .cancel))
        alert.addAction(UIAlertAction(
            title: RevenueLabStrings.scenarioDeleteConfirmAction,
            style: .destructive,
            handler: { [weak self] _ in self?.deleteScenario(at: index) }
        ))
        present(alert, animated: true)
    }

    private func presentEditor(_ editor: UIViewController) {
        let nav = UINavigationController(rootViewController: editor)
        nav.modalPresentationStyle = .formSheet
        present(nav, animated: true)
    }

    private func persistScenarios(selecting id: UUID?) {
        do {
            try scenarioStore.saveScenarios(scenarios)
        } catch {
            showSaveError()
            return
        }

        ScenarioSelectionStore.shared.replaceScenarios(scenarios)

        if let id, let selected = scenarios.first(where: { $0.id == id }) {
            ScenarioSelectionStore.shared.selectedScenario = selected
        }

        updateViewState()
    }

    private func showSaveError() {
        let alert = UIAlertController(
            title: RevenueLabStrings.scenariosTitle,
            message: RevenueLabStrings.scenarioSaveFailed,
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: RevenueLabStrings.ok, style: .default))
        present(alert, animated: true)
    }
}

// MARK: - UITableViewDataSource

extension ScenariosViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        scenarios.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        guard let cell = tableView.dequeueReusableCell(
            withIdentifier: ScenarioCardCell.reuseIdentifier,
            for: indexPath
        ) as? ScenarioCardCell else {
            return UITableViewCell()
        }

        let scenario = scenarios[indexPath.row]
        let isSelected = ScenarioSelectionStore.shared.selectedScenario?.id == scenario.id
        cell.configure(with: scenario, isSelected: isSelected)
        return cell
    }
}

// MARK: - UITableViewDelegate

extension ScenariosViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let scenario = scenarios[indexPath.row]
        ScenarioSelectionStore.shared.selectedScenario = scenario
        tableView.reloadData()
    }

    func tableView(
        _ tableView: UITableView,
        trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath
    ) -> UISwipeActionsConfiguration? {
        let scenario = scenarios[indexPath.row]

        let editAction = UIContextualAction(style: .normal, title: RevenueLabStrings.scenarioEdit) { [weak self] _, _, completion in
            self?.editScenario(scenario)
            completion(true)
        }
        editAction.backgroundColor = TFColor.accent

        let deleteAction = UIContextualAction(style: .destructive, title: RevenueLabStrings.scenarioDelete) { [weak self] _, _, completion in
            self?.presentDeleteConfirmation(index: indexPath.row)
            completion(true)
        }

        return UISwipeActionsConfiguration(actions: [deleteAction, editAction])
    }
}
