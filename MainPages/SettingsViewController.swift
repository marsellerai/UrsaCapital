import UIKit
import FirebaseAuth

class SettingsViewController: UIViewController {

    /// Label to display the user's name.
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// Button that triggers the sign-out action.
    private lazy var signOutButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Sign Out", for: .normal)
        button.addTarget(self, action: #selector(handleSignOut), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    /// Called after the controller's view is loaded into memory.
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        
        view.addSubview(nameLabel)
        view.addSubview(signOutButton)
        
        NSLayoutConstraint.activate([
            nameLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            nameLabel.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            
            signOutButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            signOutButton.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 20)
        ])
        
        fetchAndDisplayUserDetails()
    }
    
    /// Fetches and displays the user's details from Core Data.
    /// If no user is logged in, or if fetching fails, appropriate messages are shown on the `nameLabel`.
    private func fetchAndDisplayUserDetails() {
        guard let currentUser = Auth.auth().currentUser else {
            nameLabel.text = "No user is currently logged in"
            return
        }
        
        let userId = currentUser.uid
        
        // Синхронизируем профиль из Firestore в Core Data
        UserProfileManager.shared.synchronizeUserProfile(uid: userId) { [weak self] error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    print("Failed to sync user profile: \(error.localizedDescription)")
                }
                
                if let userDetails = UserProfileManager.shared.fetchUserProfileFromCore(uid: userId) {
                    let name = userDetails.name ?? ""
                    let lastName = userDetails.lastName ?? ""
                    // убрал лишние скобки
                    self.nameLabel.text = "Name: \(name) \(lastName)"
                } else {
                    self.nameLabel.text = "Failed to fetch user details"
                }
            }
        }
    }
    
    /// Handles the sign-out process for the user.
    /// On successful sign-out, the view controller is reset to the login screen.
    @objc private func handleSignOut() {
        let firebaseAuth = Auth.auth()
        do {
            try firebaseAuth.signOut()
            
            // Reset the root view controller to the login page
            resetToLoginViewController()
            
        } catch let signOutError as NSError {
            print("Error signing out: \(signOutError)")
        }
    }
    
    /// Resets the root view controller to the login view controller.
    /// This method creates a new instance of `LoginViewController` and sets it as the root of the navigation stack.
    private func resetToLoginViewController() {
        guard let windowScene = view.window?.windowScene else { return }

        // Create a new instance of UIWindow with the same windowScene
        let newWindow = UIWindow(windowScene: windowScene)
        
        // Create the initial view controller
        let loginViewController = LoginViewController()
        let navigationController = UINavigationController(rootViewController: loginViewController)
        navigationController.setNavigationBarHidden(true, animated: false)
        
        // Set the new root view controller
        newWindow.rootViewController = navigationController
        newWindow.makeKeyAndVisible()
        
        // Set the new window as the main window
        if let sceneDelegate = windowScene.delegate as? SceneDelegate {
            sceneDelegate.window = newWindow
        }
    }
}
