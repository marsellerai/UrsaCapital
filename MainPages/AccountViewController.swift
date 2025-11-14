import UIKit
import Firebase

@MainActor
class AccountViewController: UIViewController {

    // UI Elements
    private let profileImageView = UIImageView()
    private let nameLabel = UILabel()
    private let emailLabel = UILabel()
    private let statusLabel = UILabel()
    private let userTypeLabel = UILabel()
    private let certificationLabel = UILabel()
    private let buyCourseButton = CustomButton()
    private let restorePurchaseButton = CustomButton()

    /// Called after the controller's view is loaded into memory.
    /// Sets up the user interface and adds necessary observers for handling restored purchases.
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        restorePurchaseButton.addTarget(self, action: #selector(handleRestorePurchases), for: .touchUpInside)
        NotificationCenter.default.addObserver(self, selector: #selector(handlePurchaseRestored(_:)), name: NSNotification.Name("PurchaseRestored"), object: nil)
    }

    /// Notifies the view controller that its view is about to be added to a view hierarchy.
    /// Fetches the user's account information to update the displayed data.
    /// - Parameter animated: If true, the view is being added to the window using an animation.
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        fetchAccountInfo()
    }

    /// Configures the user interface elements such as labels, buttons, and profile image.
    /// Sets up the layout and design of these elements on the screen.
    private func setupUI() {
        let moreButton = UIBarButtonItem(image: UIImage(systemName: "ellipsis"), style: .plain, target: nil, action: nil)
        navigationItem.rightBarButtonItem = moreButton
        navigationItem.rightBarButtonItem?.menu = createContextMenu()

        // Profile Image Configuration
        profileImageView.image = UIImage(systemName: "person.circle.fill")
        profileImageView.tintColor = UIColor.white
        profileImageView.contentMode = .scaleAspectFit
        profileImageView.clipsToBounds = true
        profileImageView.layer.cornerRadius = 50

        // Labels Configuration
        configureLabel(nameLabel, fontSize: 24, textColor: .white, textAlignment: .center)
        configureLabel(emailLabel, fontSize: 16, textColor: .lightGray, textAlignment: .center)

        // Creating label rows for status, user type, and certification
        let statusRow = createRowLabel(leftText: "Status", rightLabel: statusLabel)
        let userTypeRow = createRowLabel(leftText: "User Type", rightLabel: userTypeLabel)
        let certificationRow = createRowLabel(leftText: "Certificated", rightLabel: certificationLabel)

        buyCourseButton.addTarget(self, action: #selector(navigateToBuyCourse), for: .touchUpInside)
        buyCourseButton.setTitle("Buy Course", for: .normal)
        restorePurchaseButton.setTitle("Restore Purchase", for: .normal)

        // Layout the UI elements
        layoutUI(statusRow: statusRow, userTypeRow: userTypeRow, certificationRow: certificationRow)
    }

    /// Lays out the UI elements within the view using Auto Layout constraints.
    /// Positions elements like the profile image, labels, and buttons appropriately on the screen.
    /// - Parameters:
    ///   - statusRow: A UIView containing the status label.
    ///   - userTypeRow: A UIView containing the user type label.
    ///   - certificationRow: A UIView containing the certification label.
    private func layoutUI(statusRow: UIView, userTypeRow: UIView, certificationRow: UIView) {
        let divider1 = createDivider()
        let divider2 = createDivider()
        let divider3 = createDivider()

        view.addSubview(profileImageView)
        view.addSubview(nameLabel)
        view.addSubview(emailLabel)
        view.addSubview(statusRow)
        view.addSubview(divider1)
        view.addSubview(userTypeRow)
        view.addSubview(divider2)
        view.addSubview(certificationRow)
        view.addSubview(divider3)
        view.addSubview(buyCourseButton)
        view.addSubview(restorePurchaseButton)

        [profileImageView, nameLabel, emailLabel, statusRow, userTypeRow, certificationRow, divider1, divider2, divider3, buyCourseButton, restorePurchaseButton].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
        }

        NSLayoutConstraint.activate([
            profileImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            profileImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            profileImageView.widthAnchor.constraint(equalToConstant: 100),
            profileImageView.heightAnchor.constraint(equalToConstant: 100),

            nameLabel.topAnchor.constraint(equalTo: profileImageView.bottomAnchor, constant: 20),
            nameLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            nameLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            emailLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 10),
            emailLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            emailLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            statusRow.topAnchor.constraint(equalTo: emailLabel.bottomAnchor, constant: 20),
            statusRow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            statusRow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            divider1.topAnchor.constraint(equalTo: statusRow.bottomAnchor, constant: 8),
            divider1.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            divider1.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            divider1.heightAnchor.constraint(equalToConstant: 0.5),

            userTypeRow.topAnchor.constraint(equalTo: divider1.bottomAnchor, constant: 16),
            userTypeRow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            userTypeRow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            divider2.topAnchor.constraint(equalTo: userTypeRow.bottomAnchor, constant: 8),
            divider2.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            divider2.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            divider2.heightAnchor.constraint(equalToConstant: 0.5),

            certificationRow.topAnchor.constraint(equalTo: divider2.bottomAnchor, constant: 16),
            certificationRow.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            certificationRow.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),

            divider3.topAnchor.constraint(equalTo: certificationRow.bottomAnchor, constant: 8),
            divider3.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            divider3.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            divider3.heightAnchor.constraint(equalToConstant: 0.5),

            buyCourseButton.bottomAnchor.constraint(equalTo: restorePurchaseButton.topAnchor, constant: -20),
            buyCourseButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            buyCourseButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            buyCourseButton.heightAnchor.constraint(equalToConstant: 50),

            restorePurchaseButton.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -40),
            restorePurchaseButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            restorePurchaseButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            restorePurchaseButton.heightAnchor.constraint(equalToConstant: 50)
        ])
    }

    /// Fetches the account information of the current user from Firebase.
    /// Updates the UI labels with the fetched data such as name, email, status, and user type.
    private func fetchAccountInfo() {
            guard let currentUser = Auth.auth().currentUser else { return }
        
        let userId = currentUser.uid
        let certificationStatus = "None"
        
        if let userDetails = UserProfileManager.shared.fetchUserProfileFromCore(uid: userId) {
            nameLabel.text = "\(userDetails.name ?? "") \(userDetails.lastName ?? "")"
            emailLabel.text = userDetails.email
            switch userDetails.userStatus?.lowercased() {
                    case "active":
                        statusLabel.text = "Active"
                    case "basic":
                        statusLabel.text = "Basic"
                    case "premium":
                        statusLabel.text = "Premium"
                    default:
                        statusLabel.text = "Unknown"
                    }
            userTypeLabel.text = (userDetails.userType == "student") ? "Student" : "Specialist"
            certificationLabel.text = "\(certificationStatus)"
        } else {
            nameLabel.text = "Failed to fetch user details"
        }
    }

    /// Creates a horizontal stack view containing a left-aligned label and a right-aligned label.
    /// - Parameters:
    ///   - leftText: The text to be displayed in the left-aligned label.
    ///   - rightLabel: The UILabel that will be displayed on the right side.
    /// - Returns: A UIView that contains the left and right labels.
    private func createRowLabel(leftText: String, rightLabel: UILabel) -> UIView {
        let leftLabel = UILabel()
        leftLabel.text = leftText
        leftLabel.textColor = .white
        leftLabel.font = UIFont.systemFont(ofSize: 16)
        leftLabel.textAlignment = .left

        rightLabel.textColor = .white
        rightLabel.font = UIFont.systemFont(ofSize: 16)
        rightLabel.textAlignment = .right

        let stackView = UIStackView(arrangedSubviews: [leftLabel, rightLabel])
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually

        return stackView
    }

    /// Creates a context menu for the right bar button item in the navigation bar.
    /// The menu includes options for account settings, general settings, privacy, and signing out.
    /// - Returns: A UIMenu object containing the defined menu items.
    private func createContextMenu() -> UIMenu {
        return UIMenu(title: "", children: [
            UIAction(title: "Account Settings", image: UIImage(systemName: "person.crop.circle")) { [weak self] _ in
                self?.navigateToAccountSettings()
            },
            UIAction(title: "General Settings", image: UIImage(systemName: "gearshape")) { [weak self] _ in
                self?.navigateToGeneralSettings()
            },
            UIAction(title: "Privacy", image: UIImage(systemName: "lock.shield")) { [weak self] _ in
                self?.navigateToPrivacy()
            },
            UIAction(title: "Sign out", image: UIImage(systemName: "rectangle.portrait.and.arrow.right"), attributes: .destructive) { _ in
                UserProfileManager.shared.signOutAndEndSession()
            }
        ])
    }

    /// Configures a UILabel with the specified font size, text color, and alignment.
    /// - Parameters:
    ///   - label: The UILabel to be configured.
    ///   - fontSize: The size of the font for the label.
    ///   - textColor: The color of the text.
    ///   - textAlignment: The alignment of the text within the label.
    private func configureLabel(_ label: UILabel, fontSize: CGFloat, textColor: UIColor, textAlignment: NSTextAlignment) {
        label.font = UIFont.systemFont(ofSize: fontSize)
        label.textColor = textColor
        label.textAlignment = textAlignment
    }

    /// Creates a divider view to be used for separating different sections of the UI.
    /// - Returns: A UIView configured as a horizontal divider.
    private func createDivider() -> UIView {
        let divider = UIView()
        divider.backgroundColor = .accent
        divider.translatesAutoresizingMaskIntoConstraints = false
        divider.heightAnchor.constraint(equalToConstant: 0.5).isActive = true
        return divider
    }

    /// Handles the action to restore in-app purchases by calling the purchase manager.
    @objc private func handleRestorePurchases() {
        PurchaseManager.shared.restorePurchases()
    }

    /// Responds to a notification indicating that a purchase has been restored.
    /// Updates the UI based on the restored purchase's product identifier.
    /// - Parameter notification: The notification containing information about the restored purchase.
    @objc private func handlePurchaseRestored(_ notification: Notification) {
        if let productIdentifier = notification.userInfo?["productIdentifier"] as? String {
            updateUIForRestoredPurchase(productIdentifier)
        }
    }

    /// Updates the user interface to reflect a restored purchase.
    /// - Parameter productIdentifier: The identifier of the restored product.
    private func updateUIForRestoredPurchase(_ productIdentifier: String) {
        if productIdentifier == "basic" {
            statusLabel.text = "Status: Basic"
        } else if productIdentifier == "premium" {
            statusLabel.text = "Status: Premium"
        }
    }

    /// Navigates to the account settings view controller.
    private func navigateToAccountSettings() {
        let accountSettingsVC = AccountSettingsViewController()
        navigationController?.pushViewController(accountSettingsVC, animated: true)
    }

    /// Navigates to the general settings view controller.
    private func navigateToGeneralSettings() {
        let generalSettingsVC = GeneralSettingsViewController()
        navigationController?.pushViewController(generalSettingsVC, animated: true)
    }

    /// Navigates to the privacy settings view controller.
    private func navigateToPrivacy() {
        let privacyVC = PrivacyViewController()
        navigationController?.pushViewController(privacyVC, animated: true)
    }

    /// Navigates to the buy course view controller.
    @objc private func navigateToBuyCourse() {
        let buyCourseVC = BuyCourseViewController()
        navigationController?.pushViewController(buyCourseVC, animated: true)
    }

    /// Handles the sign-out action and resets to the login view controller.
    @objc private func handleSignOut() {
        do {
            try Auth.auth().signOut()
            resetToLoginViewController()
        } catch {
            print("Error signing out: \(error)")
        }
    }

    /// Resets the application to the login view controller.
    private func resetToLoginViewController() {
        guard let windowScene = view.window?.windowScene else { return }
        let newWindow = UIWindow(windowScene: windowScene)
        let loginViewController = LoginViewController()
        let navigationController = UINavigationController(rootViewController: loginViewController)
        navigationController.setNavigationBarHidden(true, animated: false)
        newWindow.rootViewController = navigationController
        newWindow.makeKeyAndVisible()

        if let sceneDelegate = windowScene.delegate as? SceneDelegate {
            sceneDelegate.window = newWindow
        }
    }
}
