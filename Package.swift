// swift-tools-version: 5.9

//
//  Package.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//
import PackageDescription

#if TUIST
import ProjectDescription

let packageSettings = PackageSettings()
#endif

let package = Package(
    name: "RevenueLabDependencies",
    platforms: [
        .iOS(.v16),
        .macOS(.v13)
    ],
    dependencies: [
        .package(url: "https://github.com/SnapKit/SnapKit.git", from: "5.7.1"),
        .package(url: "https://github.com/ChartsOrg/Charts.git", from: "5.1.0")
    ]
)
