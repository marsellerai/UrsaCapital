import UIKit
import FirebaseAuth
import CoreData

@MainActor
class SceneDelegate: UIResponder, UIWindowSceneDelegate {
    var window: UIWindow?

    func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        guard let windowScene = scene as? UIWindowScene else { return }
        setupWindow(windowScene)
        checkAuthenticationStatus()
    }

    private func setupWindow(_ windowScene: UIWindowScene) {
        let window = UIWindow(windowScene: windowScene)
        self.window = window
        window.makeKeyAndVisible()
    }

    func checkAuthenticationStatus(alertTitle: String? = nil, alertMessage: String? = nil) {
        guard let window = window else { return }

        if Auth.auth().currentUser != nil {
            window.rootViewController = HomePageViewController()
        } else {
            window.rootViewController = LoginViewController()
            if let title = alertTitle, let message = alertMessage {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                    self?.showAlert(title: title, message: message)
                }
            }
        }
    }

    private func showAlert(title: String, message: String) {
        guard let rootViewController = window?.rootViewController else { return }
        let alertController = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alertController.addAction(UIAlertAction(title: "OK", style: .default))
        rootViewController.present(alertController, animated: true)
    }
}
