import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    func application(_ application: UIApplication,
                     configurationForConnecting session: UISceneSession,
                     options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        let config = UISceneConfiguration(name: "Main", sessionRole: session.role)
        config.delegateClass = SceneDelegate.self
        return config
    }
}
// MARK: - Создание окна и загрузка Main
final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.tintColor = .black
        let main = UIStoryboard(name: "Main", bundle: nil)
        let navigation = main.instantiateInitialViewController() as! OnboardingNavigation
        navigation.isNavigationBarHidden = true
        window.rootViewController = navigation
        self.window = window
        window.makeKeyAndVisible()
    }
}

final class OnboardingNavigation: UINavigationController {
    override var childForStatusBarStyle: UIViewController? { topViewController }
}
