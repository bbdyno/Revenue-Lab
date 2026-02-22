//
//  ScenarioStore.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import Foundation

public final class ScenarioStore {
    private let fileManager: FileManager
    private let scenariosFileURL: URL

    public init(
        fileManager: FileManager = .default,
        appSupportDirectoryURL: URL? = nil,
        fileName: String = "scenarios.json"
    ) {
        self.fileManager = fileManager

        if let appSupportDirectoryURL {
            scenariosFileURL = appSupportDirectoryURL.appendingPathComponent(fileName)
            return
        }

        let appSupportURL = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.temporaryDirectory
        let appDirectory = appSupportURL.appendingPathComponent("RevenueLab", isDirectory: true)
        scenariosFileURL = appDirectory.appendingPathComponent(fileName)
    }

    public func loadScenarios() -> [Scenario] {
        do {
            try ensureDirectoryExists()

            guard fileManager.fileExists(atPath: scenariosFileURL.path) else {
                let sample = [Scenario.sample]
                try saveScenarios(sample)
                return sample
            }

            let data = try Data(contentsOf: scenariosFileURL)
            let scenarios = try JSONDecoder().decode([Scenario].self, from: data)

            guard scenarios.isEmpty == false else {
                let sample = [Scenario.sample]
                try saveScenarios(sample)
                return sample
            }

            return scenarios
        } catch {
            let sample = [Scenario.sample]
            try? saveScenarios(sample)
            return sample
        }
    }

    public func saveScenarios(_ scenarios: [Scenario]) throws {
        try ensureDirectoryExists()
        let data = try JSONEncoder().encode(scenarios)
        try data.write(to: scenariosFileURL, options: .atomic)
    }

    private func ensureDirectoryExists() throws {
        let directoryURL = scenariosFileURL.deletingLastPathComponent()
        try fileManager.createDirectory(at: directoryURL, withIntermediateDirectories: true)
    }
}
