import UIKit

final class MainTabBarController: UITabBarController {
    override func viewDidLoad() {
        super.viewDidLoad()

        configureTabBarAppearance()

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

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithDefaultBackground()
        appearance.backgroundColor = TFColor.cardBackground

        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.selected.iconColor = TFColor.accent
        itemAppearance.selected.titleTextAttributes = [.foregroundColor: TFColor.accent]
        itemAppearance.normal.iconColor = TFColor.textTertiary
        itemAppearance.normal.titleTextAttributes = [.foregroundColor: TFColor.textTertiary]

        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance

        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
    }

    private func makeNavigationController(root: UIViewController, title: String, systemImage: String) -> UINavigationController {
        let nav = UINavigationController(rootViewController: root)
        nav.tabBarItem.title = title
        nav.tabBarItem.image = UIImage(systemName: systemImage)

        // Navigation bar appearance
        let navAppearance = UINavigationBarAppearance()
        navAppearance.configureWithDefaultBackground()
        navAppearance.backgroundColor = TFColor.background
        navAppearance.largeTitleTextAttributes = [
            .foregroundColor: TFColor.textPrimary,
            .font: TFTypography.largeTitle()
        ]
        navAppearance.titleTextAttributes = [
            .foregroundColor: TFColor.textPrimary,
            .font: TFTypography.title3()
        ]

        nav.navigationBar.standardAppearance = navAppearance
        nav.navigationBar.scrollEdgeAppearance = navAppearance
        nav.navigationBar.tintColor = TFColor.accent

        return nav
    }
}
