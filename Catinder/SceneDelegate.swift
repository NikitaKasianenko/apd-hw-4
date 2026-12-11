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
        let environment = ProcessInfo.processInfo.environment
        let shouldReset = environment["CATINDER_RESET"] == "1"
        let service = FixtureCatService(failFirst: environment["CATINDER_SCENARIO"] == "fail-first")
        let favorites = FavoritesStore()
        if shouldReset {
            favorites.reset()
        }
        let controller = DiscoveryViewController(
            model: DiscoveryViewModel(service: service, resetFilter: shouldReset), favorites: favorites
        )
        window.rootViewController = UINavigationController(rootViewController: controller)
        window.makeKeyAndVisible()
        self.window = window
    }
}
