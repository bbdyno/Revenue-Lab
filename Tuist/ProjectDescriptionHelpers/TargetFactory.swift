//
//  TargetFactory.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import ProjectDescription

public enum TargetFactory {
    public static func app(
        name: String,
        destinations: Destinations,
        bundleId: String,
        deploymentTargets: DeploymentTargets,
        infoPlist: InfoPlist,
        sources: SourceFilesList,
        resources: ResourceFileElements,
        dependencies: [TargetDependency] = [],
        settings: Settings = .revenueLab()
    ) -> Target {
        .target(
            name: name,
            destinations: destinations,
            product: .app,
            bundleId: bundleId,
            deploymentTargets: deploymentTargets,
            infoPlist: infoPlist,
            sources: sources,
            resources: resources,
            dependencies: dependencies,
            settings: settings
        )
    }

    public static func framework(
        name: String,
        destinations: Destinations,
        bundleId: String,
        deploymentTargets: DeploymentTargets,
        infoPlist: InfoPlist = .default,
        sources: SourceFilesList,
        dependencies: [TargetDependency] = [],
        settings: Settings = .revenueLab()
    ) -> Target {
        .target(
            name: name,
            destinations: destinations,
            product: .framework,
            bundleId: bundleId,
            deploymentTargets: deploymentTargets,
            infoPlist: infoPlist,
            sources: sources,
            dependencies: dependencies,
            settings: settings
        )
    }

    public static func unitTests(
        name: String,
        destinations: Destinations,
        bundleId: String,
        deploymentTargets: DeploymentTargets,
        sources: SourceFilesList,
        dependencies: [TargetDependency],
        settings: Settings = .revenueLab()
    ) -> Target {
        .target(
            name: name,
            destinations: destinations,
            product: .unitTests,
            bundleId: bundleId,
            deploymentTargets: deploymentTargets,
            infoPlist: .default,
            sources: sources,
            dependencies: dependencies,
            settings: settings
        )
    }
}
