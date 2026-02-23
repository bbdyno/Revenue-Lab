import UIKit

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }

        let window = UIWindow(windowScene: windowScene)
        window.tintColor = TFColor.accent

        if OnboardingViewController.hasCompletedOnboarding {
            window.rootViewController = MainTabBarController()
        } else {
            let onboarding = OnboardingViewController()
            onboarding.onFinished = { [weak self] in
                self?.transitionToMainApp()
            }
            window.rootViewController = onboarding
        }

        window.makeKeyAndVisible()
        self.window = window
    }

    private func transitionToMainApp() {
        guard let window else { return }

        let tabBar = MainTabBarController()

        UIView.transition(with: window, duration: 0.4, options: .transitionCrossDissolve, animations: {
            window.rootViewController = tabBar
        })
    }
}
