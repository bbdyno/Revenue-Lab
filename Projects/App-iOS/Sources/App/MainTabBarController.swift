//
//  MainTabBarController.swift
//  RevenueLab
//
//  Created by bbdyno on 2/22/26.
//

import UIKit

final class MainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()

        viewControllers = [
            makeNavigationController(
                root: ScenariosViewController(),
                title: RevenueLabStrings.tabScenarios,
                systemImage: "list.bullet.rectangle"
            ),
            makeNavigationController(
                root: SimulatorViewController(),
                title: RevenueLabStrings.tabSimulator,
                systemImage: "play.square"
            ),
            makeNavigationController(
                root: CompareViewController(),
                title: RevenueLabStrings.tabCompare,
                systemImage: "chart.bar.xaxis"
            ),
            makeNavigationController(
                root: ReportsViewController(),
                title: RevenueLabStrings.tabReports,
                systemImage: "doc.text"
            ),
            makeNavigationController(
                root: SettingsViewController(),
                title: RevenueLabStrings.tabSettings,
                systemImage: "gearshape"
            )
        ]
    }

    private func makeNavigationController(root: UIViewController, title: String, systemImage: String) -> UINavigationController {
        let navigationController = UINavigationController(rootViewController: root)
        navigationController.tabBarItem.title = title
        navigationController.tabBarItem.image = UIImage(systemName: systemImage)
        return navigationController
    }
}
