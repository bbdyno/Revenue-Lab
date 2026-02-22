//
//  ScenariosViewController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import UIKit
import SnapKit
import RevenueLabCore

final class ScenariosViewController: UIViewController {
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let scenarioStore = ScenarioStore()
    private var scenarios: [Scenario] = []

    override func viewDidLoad() {
        super.viewDidLoad()
        title = RevenueLabStrings.scenariosTitle

        configureUI()
        loadScenarios()
    }

    private func configureUI() {
        view.backgroundColor = .systemBackground

        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add,
            target: self,
            action: #selector(didTapAdd)
        )

        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "ScenarioCell")

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.edges.equalToSuperview()
        }
    }

    private func loadScenarios() {
        scenarios = scenarioStore.loadScenarios()

        if scenarios.count == 1 {
            scenarios[0].name = RevenueLabStrings.sampleScenarioName
            try? scenarioStore.saveScenarios(scenarios)
        }

        ScenarioSelectionStore.shared.replaceScenarios(scenarios)
        tableView.reloadData()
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
            var fallback = Scenario.sample
            fallback.name = RevenueLabStrings.sampleScenarioName
            scenarios = [fallback]
        }

        let selectedID = scenarios[min(index, scenarios.count - 1)].id
        persistScenarios(selecting: selectedID)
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
        let navigationController = UINavigationController(rootViewController: editor)
        navigationController.modalPresentationStyle = .formSheet
        present(navigationController, animated: true)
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

        tableView.reloadData()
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

extension ScenariosViewController: UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        scenarios.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ScenarioCell", for: indexPath)
        let scenario = scenarios[indexPath.row]

        var content = cell.defaultContentConfiguration()
        content.text = scenario.name
        content.secondaryText = RevenueLabStrings.scenarioTrafficCvr(
            Int(scenario.monthlyTraffic),
            Int(scenario.conversionRate * 100)
        )
        cell.contentConfiguration = content

        if ScenarioSelectionStore.shared.selectedScenario?.id == scenario.id {
            cell.accessoryType = .checkmark
        } else {
            cell.accessoryType = .none
        }

        return cell
    }
}

extension ScenariosViewController: UITableViewDelegate {
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let scenario = scenarios[indexPath.row]
        ScenarioSelectionStore.shared.selectedScenario = scenario
        tableView.reloadData()
    }

    func tableView(_ tableView: UITableView, trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let scenario = scenarios[indexPath.row]

        let editAction = UIContextualAction(style: .normal, title: RevenueLabStrings.scenarioEdit) { [weak self] _, _, completion in
            self?.editScenario(scenario)
            completion(true)
        }
        editAction.backgroundColor = .systemBlue

        let deleteAction = UIContextualAction(style: .destructive, title: RevenueLabStrings.scenarioDelete) { [weak self] _, _, completion in
            self?.presentDeleteConfirmation(index: indexPath.row)
            completion(true)
        }

        return UISwipeActionsConfiguration(actions: [deleteAction, editAction])
    }
}
