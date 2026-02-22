//
//  Settings+Defaults.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import ProjectDescription

extension Settings {
    public static func revenueLab(extraBase: SettingsDictionary = [:]) -> Settings {
        let base: SettingsDictionary = [
            "MARKETING_VERSION": .string(AppConstants.marketingVersion),
            "CURRENT_PROJECT_VERSION": .string(AppConstants.currentProjectVersion),
            "VERSIONING_SYSTEM": .string("apple-generic")
        ].merging(extraBase) { _, new in new }

        return .settings(
            base: base,
            defaultSettings: .recommended
        )
    }
}
