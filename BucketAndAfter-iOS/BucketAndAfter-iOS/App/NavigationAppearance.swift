import UIKit

enum NavigationAppearance {
    static func configure(_ navigationController: UINavigationController) {
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor.systemBackground
        appearance.shadowColor = UIColor(named: "gray300")?.withAlphaComponent(1)
        appearance.titleTextAttributes = [
            .foregroundColor: UIColor(named: "main800") ?? .label,
            .font: UIFont.systemFont(ofSize: 17, weight: .semibold)
        ]

        navigationController.navigationBar.standardAppearance = appearance
        navigationController.navigationBar.scrollEdgeAppearance = appearance
        navigationController.navigationBar.compactAppearance = appearance
        navigationController.navigationBar.tintColor = UIColor(named: "main800")
        navigationController.navigationBar.prefersLargeTitles = false
    }

    static func applyTitle(to viewController: UIViewController) {
        viewController.title = "B'Aft Log"
    }
}
