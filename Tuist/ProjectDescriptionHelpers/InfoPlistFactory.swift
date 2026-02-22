//
//  InfoPlistFactory.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import ProjectDescription

public enum InfoPlistFactory {
    public static func iOSApp(displayName: String = "Revenue Lab") -> InfoPlist {
        .extendingDefault(with: [
            "CFBundleDisplayName": .string(displayName),
            "CFBundleShortVersionString": .string(AppConstants.marketingVersion),
            "CFBundleVersion": .string(AppConstants.currentProjectVersion),
            "RL_BUILD_TAG": .string(AppConstants.buildTag),
            "UIMainStoryboardFile": .string(""),
            "NSMainNibFile": .string(""),
            "UIApplicationSceneManifest": .dictionary([
                "UIApplicationSupportsMultipleScenes": .boolean(false),
                "UISceneConfigurations": .dictionary([
                    "UIWindowSceneSessionRoleApplication": .array([
                        .dictionary([
                            "UISceneConfigurationName": .string("Default Configuration"),
                            "UISceneDelegateClassName": .string("$(PRODUCT_MODULE_NAME).SceneDelegate")
                        ])
                    ])
                ])
            ]),
            "UILaunchScreen": .dictionary([:])
        ])
    }

    public static func macOSApp(displayName: String = "Revenue Lab") -> InfoPlist {
        .extendingDefault(with: [
            "CFBundleDisplayName": .string(displayName),
            "CFBundleShortVersionString": .string(AppConstants.marketingVersion),
            "CFBundleVersion": .string(AppConstants.currentProjectVersion),
            "RL_BUILD_TAG": .string(AppConstants.buildTag),
            "NSMainStoryboardFile": .string(""),
            "NSMainNibFile": .string(""),
            "NSQuitAlwaysKeepsWindows": .boolean(false),
            "LSUIElement": .boolean(false),
            "LSBackgroundOnly": .boolean(false),
            "LSApplicationCategoryType": .string("public.app-category.finance")
        ])
    }

    public static func framework() -> InfoPlist {
        .default
    }

    public static func tests() -> InfoPlist {
        .default
    }
}
