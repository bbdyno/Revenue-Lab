//
//  Project.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "App-macOS",
    options: .options(
        defaultKnownRegions: AppConstants.knownRegions,
        developmentRegion: AppConstants.developmentRegion
    ),
    settings: .revenueLab(),
    targets: [
        TargetFactory.app(
            name: AppConstants.macOSTargetName,
            destinations: .macOS,
            bundleId: AppConstants.macOSBundleId,
            deploymentTargets: .macOS(AppConstants.macOSDeploymentTarget),
            infoPlist: InfoPlistFactory.macOSApp(),
            sources: ["Sources/**"],
            resources: ["Resources/**"],
            dependencies: [
                .project(target: "RevenueLabCore_macOS", path: "../Core"),
                .external(name: "SnapKit"),
                .external(name: "DGCharts")
            ]
        ),
        TargetFactory.unitTests(
            name: "RevenueLabMacTests",
            destinations: .macOS,
            bundleId: "\(AppConstants.macOSBundleId).tests",
            deploymentTargets: .macOS(AppConstants.macOSDeploymentTarget),
            sources: ["Tests/**"],
            dependencies: [
                .target(name: AppConstants.macOSTargetName)
            ]
        )
    ]
)
