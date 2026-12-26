import UIKit

final class StoreTabs: UITabBarController {
    // У Home и Favorites общие товары и один набор избранного.
    let store = CatalogStore()
    // MARK: Вкладки и выбор Shop при запуске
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

        let style = UINavigationBarAppearance()
        style.configureWithOpaqueBackground()
        style.backgroundColor = .white
        style.shadowColor = .clear
        style.titleTextAttributes = [.font: UIFont.systemFont(ofSize: 16, weight: .medium)]
        for case let navigation as UINavigationController in viewControllers ?? [] {
            navigation.navigationBar.standardAppearance = style
            navigation.navigationBar.scrollEdgeAppearance = style
            navigation.viewControllers.first?.navigationItem.backButtonDisplayMode = .minimal
        }
        selectedIndex = 1 // Порядок вкладок в Store.storyboard — Home, Shop, Favorites.
        store.load()
    }
}
