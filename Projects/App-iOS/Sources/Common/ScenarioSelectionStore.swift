//
//  ScenarioSelectionStore.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import Foundation
import RevenueLabCore

extension Notification.Name {
    static let scenarioSelectionDidChange = Notification.Name("ScenarioSelectionStoreDidChange")
}

final class ScenarioSelectionStore {
    static let shared = ScenarioSelectionStore()

    private(set) var scenarios: [Scenario] = []
    var selectedScenario: Scenario? {
        didSet { notifyObservers() }
    }

    private init() {}

    func replaceScenarios(_ scenarios: [Scenario]) {
        self.scenarios = scenarios

        if let selectedScenario, scenarios.contains(where: { $0.id == selectedScenario.id }) {
            notifyObservers()
            return
        }

        self.selectedScenario = scenarios.first
    }

    private func notifyObservers() {
        NotificationCenter.default.post(name: .scenarioSelectionDidChange, object: self)
    }
}
