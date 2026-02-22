//
//  Project.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "App-iOS",
    options: .options(
        defaultKnownRegions: AppConstants.knownRegions,
        developmentRegion: AppConstants.developmentRegion
    ),
    settings: .revenueLab(),
    targets: [
        TargetFactory.app(
            name: AppConstants.iOSTargetName,
            destinations: .iOS,
            bundleId: AppConstants.iOSBundleId,
            deploymentTargets: .iOS(AppConstants.iOSDeploymentTarget),
            infoPlist: InfoPlistFactory.iOSApp(),
            sources: ["Sources/**"],
            resources: ["Resources/**"],
            dependencies: [
                .project(target: "RevenueLabCore_iOS", path: "../Core"),
                .external(name: "SnapKit"),
                .external(name: "DGCharts")
            ]
        ),
        TargetFactory.unitTests(
            name: "RevenueLabTests",
            destinations: .iOS,
            bundleId: "\(AppConstants.iOSBundleId).tests",
            deploymentTargets: .iOS(AppConstants.iOSDeploymentTarget),
            sources: ["Tests/**"],
            dependencies: [
                .target(name: AppConstants.iOSTargetName)
            ]
        )
    ]
)
