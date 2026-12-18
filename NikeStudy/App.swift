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

final class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession,
               options connectionOptions: UIScene.ConnectionOptions) {
        guard let scene = scene as? UIWindowScene else { return }
        let window = UIWindow(windowScene: scene)
        window.tintColor = .black
        let navigation = OnboardingNavigation(rootViewController: WelcomeController())
        navigation.isNavigationBarHidden = true
        window.rootViewController = navigation
        self.window = window
        window.makeKeyAndVisible()
    }
}

private final class OnboardingNavigation: UINavigationController {
    override var childForStatusBarStyle: UIViewController? { topViewController }
}

final class StoreTabs: UITabBarController {
    private let store = CatalogStore()

    override func viewDidLoad() {
        super.viewDidLoad()
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        appearance.shadowColor = .clear
        tabBar.standardAppearance = appearance
        tabBar.scrollEdgeAppearance = appearance
        tabBar.tintColor = .black
        tabBar.unselectedItemTintColor = .secondaryLabel

        let shop = ShopController()
        let home = CatalogController(store: store, mode: .home)
        let favorites = CatalogController(store: store, mode: .favorites)
        viewControllers = [
            tab(home, "Home", "house"),
            tab(shop, "Shop", "magnifyingglass"),
            tab(favorites, "Favorites", "heart")
        ]
        shop.openCategory = { [weak self, weak home] category in
            self?.selectedIndex = 0
            home?.show(category)
        }
        selectedIndex = 1
        store.load()
    }

    private func tab(_ root: UIViewController, _ name: String, _ symbol: String) -> UINavigationController {
        let navigation = UINavigationController(rootViewController: root)
        let style = UINavigationBarAppearance()
        style.configureWithOpaqueBackground()
        style.backgroundColor = .white
        style.shadowColor = .clear
        style.titleTextAttributes = [.font: UIFont.systemFont(ofSize: 16, weight: .medium)]
        navigation.navigationBar.standardAppearance = style
        navigation.navigationBar.scrollEdgeAppearance = style
        navigation.tabBarItem = UITabBarItem(title: name, image: UIImage(systemName: symbol), tag: 0)
        root.navigationItem.backButtonDisplayMode = .minimal
        return navigation
    }
}
