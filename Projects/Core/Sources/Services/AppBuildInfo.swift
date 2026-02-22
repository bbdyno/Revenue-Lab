//
//  AppBuildInfo.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import Foundation

public struct AppBuildInfo: Equatable {
    public let version: String
    public let buildTag: String

    public init(version: String, buildTag: String) {
        self.version = version
        self.buildTag = buildTag
    }

    public init(
        bundle: Bundle = .main,
        versionKey: String = "CFBundleShortVersionString",
        buildTagKey: String = "RL_BUILD_TAG"
    ) {
        version = bundle.object(forInfoDictionaryKey: versionKey) as? String ?? "-"
        buildTag = bundle.object(forInfoDictionaryKey: buildTagKey) as? String ?? "-"
    }
}
