import UIKit
import FirebaseAuth
import FirebaseFirestore

class ChangeEmailViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let newEmailTextField = UITextField()
    private let currentPasswordTextField = UITextField()
    
    private var auth = Auth.auth()
    private let firestore = Firestore.firestore()
    
    /// Called after the controller's view is loaded into memory.
    /// Sets up the user interface elements and initializes the table view.
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    /// Configures the user interface elements such as the table view, email text field, and password text field.
    private func setupUI() {
        title = NSLocalizedString("change_email", comment: "")
        view.backgroundColor = .systemBackground
        
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
        
        newEmailTextField.placeholder = NSLocalizedString("new_email", comment: "")
        newEmailTextField.autocapitalizationType = .none
        newEmailTextField.autocorrectionType = .no
        newEmailTextField.keyboardType = .emailAddress

        currentPasswordTextField.placeholder = NSLocalizedString("current_password", comment: "")
        currentPasswordTextField.isSecureTextEntry = true
    }
    
    /// Returns the number of sections in the table view.
    /// - Parameter tableView: The table view requesting this information.
    /// - Returns: The number of sections.
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    /// Returns the number of rows in a given section of the table view.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: The index of the section.
    /// - Returns: The number of rows in the section.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? 2 : 1
    }
    
    /// Returns the title for the header of the specified section.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: The index of the section.
    /// - Returns: The title for the header.
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return section == 0 ? NSLocalizedString("change_email", comment: "") : nil
    }
    
    /// Configures and returns a cell for a given index path.
    /// - Parameters:
    ///   - tableView: The table view requesting the cell.
    ///   - indexPath: The index path specifying the location of the cell.
    /// - Returns: A configured UITableViewCell object.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        
        if indexPath.section == 0 {
            if indexPath.row == 0 {
                cell.contentView.addSubview(newEmailTextField)
                newEmailTextField.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    newEmailTextField.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
                    newEmailTextField.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                    newEmailTextField.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 8),
                    newEmailTextField.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -8)
                ])
            } else if indexPath.row == 1 {
                cell.contentView.addSubview(currentPasswordTextField)
                currentPasswordTextField.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    currentPasswordTextField.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
                    currentPasswordTextField.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                    currentPasswordTextField.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 8),
                    currentPasswordTextField.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -8)
                ])
            }
        } else {
            cell.textLabel?.text = NSLocalizedString("update_email", comment: "")
            cell.textLabel?.textColor = .accent
            cell.textLabel?.textAlignment = .center
        }
        
        return cell
    }
    
    /// Handles the row selection in the table view.
    /// Triggers the email update process if the user taps on the "Update Email" button.
    /// - Parameters:
    ///   - tableView: The table view informing the delegate of this event.
    ///   - indexPath: The index path of the selected row.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.section == 1 {
            updateEmailTapped()
        }
    }
    
    /// Initiates the process to update the user's email.
    /// Re-authenticates the user with their current password, then updates their email in Firebase Authentication and Firestore.
    @objc private func updateEmailTapped() {
        guard let newEmail = newEmailTextField.text, !newEmail.isEmpty,
              let currentPassword = currentPasswordTextField.text, !currentPassword.isEmpty else {
            showAlert(title: "Error", message: "Please fill in all fields.")
            return
        }

        guard let user = auth.currentUser, let userEmail = user.email else {
            showAlert(title: "Error", message: "No authenticated user found.")
            return
        }

        let credential = EmailAuthProvider.credential(withEmail: userEmail, password: currentPassword)

        user.reauthenticate(with: credential) { [weak self] result, error in
            guard let self = self else { return }

            if let error = error {
                // Handle the specific error code
                if let authError = error as NSError?, authError.code == AuthErrorCode.invalidCredential.rawValue {
                    self.showAlert(title: "Error", message: "Invalid credentials. Please check your password.")
                } else {
                    self.showAlert(title: "Error", message: error.localizedDescription)
                }
                return
            }

            // Proceed with updating email
            user.sendEmailVerification(beforeUpdatingEmail: newEmail) { error in
                if let error = error {
                    self.showAlert(title: "Error", message: error.localizedDescription)
                } else {
                    self.updateUserEmailInFirestore(newEmail) {
                        Task { @MainActor in
                            UserProfileManager.shared.signOutAndEndSession(
                                alertTitle: "Success",
                                alertMessage: "Email updated successfully. Please verify your new email."
                            )
                        }
                    }
                }
            }
        }
    }

    /// Updates the user's email in Firestore and Core Data asynchronously.
    /// - Parameters:
    ///   - newEmail: The new email address to be updated.
    private func updateUserEmailInFirestore(_ newEmail: String, completion: @escaping () -> Void) {
        guard let user = auth.currentUser else { return }
        let userId = user.uid
        
        firestore.collection("users").document(userId).updateData(["email": newEmail]) { [weak self] error in
            if let error = error {
                self?.showAlert(title: "Error", message: "Failed to update email in Firestore: \(error.localizedDescription)")
            } else {
                UserProfileManager.shared.updateUserProfile(uid: userId, firstName: nil, lastName: nil, email: newEmail) { [weak self] error in
                    if let error = error {
                        self?.showAlert(title: "Error", message: "Failed to update email in Core Data: \(error.localizedDescription)")
                    } else {
                        completion()
                    }
                }
            }
        }
    }
}
