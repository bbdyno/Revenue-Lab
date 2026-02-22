//
//  Project.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import ProjectDescription
import ProjectDescriptionHelpers

let project = Project(
    name: "Core",
    options: .options(
        defaultKnownRegions: AppConstants.knownRegions,
        developmentRegion: AppConstants.developmentRegion
    ),
    settings: .revenueLab(),
    targets: [
        TargetFactory.framework(
            name: "RevenueLabCore_iOS",
            destinations: .iOS,
            bundleId: "\(AppConstants.iOSBundleId).core",
            deploymentTargets: .iOS(AppConstants.iOSDeploymentTarget),
            infoPlist: InfoPlistFactory.framework(),
            sources: ["Sources/**"],
            settings: .revenueLab(extraBase: [
                "PRODUCT_MODULE_NAME": .string("RevenueLabCore"),
                "PRODUCT_NAME": .string("RevenueLabCore")
            ])
        ),
        TargetFactory.framework(
            name: "RevenueLabCore_macOS",
            destinations: .macOS,
            bundleId: "\(AppConstants.macOSBundleId).core",
            deploymentTargets: .macOS(AppConstants.macOSDeploymentTarget),
            infoPlist: InfoPlistFactory.framework(),
            sources: ["Sources/**"],
            settings: .revenueLab(extraBase: [
                "PRODUCT_MODULE_NAME": .string("RevenueLabCore"),
                "PRODUCT_NAME": .string("RevenueLabCore")
            ])
        ),
        TargetFactory.unitTests(
            name: "RevenueLabCoreTests",
            destinations: .iOS,
            bundleId: "\(AppConstants.iOSBundleId).core.tests",
            deploymentTargets: .iOS(AppConstants.iOSDeploymentTarget),
            sources: ["Tests/**"],
            dependencies: [
                .target(name: "RevenueLabCore_iOS")
            ]
        )
    ]
)
