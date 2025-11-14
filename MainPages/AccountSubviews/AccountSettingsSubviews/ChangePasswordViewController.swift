import UIKit
import FirebaseAuth

class ChangePasswordViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let currentPasswordTextField = UITextField()
    private let newPasswordTextField = UITextField()
    private let confirmPasswordTextField = UITextField()
    
    private var auth = Auth.auth()
    
    /// Called after the controller's view is loaded into memory.
    /// Sets up the user interface by configuring the table view and its layout.
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    /// Configures the user interface elements such as the table view and text fields.
    /// Sets up the layout constraints for the table view.
    private func setupUI() {
        title = NSLocalizedString("change_password", comment: "")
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
        
        currentPasswordTextField.placeholder = NSLocalizedString("current_password", comment: "")
        currentPasswordTextField.isSecureTextEntry = true

        newPasswordTextField.placeholder = NSLocalizedString("new_password", comment: "")
        newPasswordTextField.isSecureTextEntry = true

        confirmPasswordTextField.placeholder = NSLocalizedString("confirm_new", comment: "")
        confirmPasswordTextField.isSecureTextEntry = true
    }
    
    /// Returns the number of sections in the table view.
    /// - Parameter tableView: The table view requesting this information.
    /// - Returns: The number of sections in the table view.
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    /// Returns the number of rows in a given section.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: An index number identifying a section in tableView.
    /// - Returns: The number of rows in the specified section.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return section == 0 ? 3 : 1
    }
    
    /// Returns the title for the header of the specified section.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: An index number identifying a section in tableView.
    /// - Returns: A string to use as the title of the section's header, or nil if there is no title.
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return section == 0 ? NSLocalizedString("change_password", comment: "") : nil
    }
    
    /// Configures and returns a cell for the specified row at the given index path.
    /// - Parameters:
    ///   - tableView: The table view requesting the cell.
    ///   - indexPath: An index path locating a row in tableView.
    /// - Returns: An object inheriting from UITableViewCell that the table view can use for the specified row.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = UITableViewCell()
        
        if indexPath.section == 0 {
            if indexPath.row == 0 {
                cell.contentView.addSubview(currentPasswordTextField)
                currentPasswordTextField.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    currentPasswordTextField.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
                    currentPasswordTextField.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                    currentPasswordTextField.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 8),
                    currentPasswordTextField.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -8)
                ])
            } else if indexPath.row == 1 {
                cell.contentView.addSubview(newPasswordTextField)
                newPasswordTextField.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    newPasswordTextField.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
                    newPasswordTextField.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                    newPasswordTextField.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 8),
                    newPasswordTextField.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -8)
                ])
            } else if indexPath.row == 2 {
                cell.contentView.addSubview(confirmPasswordTextField)
                confirmPasswordTextField.translatesAutoresizingMaskIntoConstraints = false
                NSLayoutConstraint.activate([
                    confirmPasswordTextField.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 16),
                    confirmPasswordTextField.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -16),
                    confirmPasswordTextField.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 8),
                    confirmPasswordTextField.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -8)
                ])
            }
        } else {
            cell.textLabel?.text = NSLocalizedString("change_password", comment: "")
            cell.textLabel?.textColor = .accent
            cell.textLabel?.textAlignment = .center
        }
        
        return cell
    }
    
    /// Handles the selection of a row in the table view.
    /// If the "Change Password" row is selected, it triggers the password change process.
    /// - Parameters:
    ///   - tableView: The table view informing the delegate about the new row selection.
    ///   - indexPath: An index path locating the new selected row in tableView.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.section == 1 {
            changePasswordTapped()
        }
    }
    
    @objc private func changePasswordTapped() {
        guard let currentPassword = currentPasswordTextField.text, !currentPassword.isEmpty,
              let newPassword = newPasswordTextField.text, !newPassword.isEmpty,
              let confirmPassword = confirmPasswordTextField.text, !confirmPassword.isEmpty else {
            showAlert(title: "Error", message: "Please fill in all fields.")
            return
        }
        
        guard newPassword == confirmPassword else {
            showAlert(title: "Password Mismatch", message: "New passwords do not match.")
            return
        }
        
        let user = auth.currentUser
        let credential = EmailAuthProvider.credential(withEmail: user?.email ?? "", password: currentPassword)
        
        user?.reauthenticate(with: credential) { [weak self] result, error in
            guard let self = self else { return }
            if let error = error {
                Task { @MainActor in
                    self.showAlert(title: "Error", message: error.localizedDescription)
                }
                return
            }
            
            user?.updatePassword(to: newPassword) { error in
                if let error = error {
                    Task { @MainActor in
                        self.showAlert(title: "Error", message: error.localizedDescription)
                    }
                } else {
                    Task { @MainActor in
                        UserProfileManager.shared.signOutAndEndSession(
                            alertTitle: "Success",
                            alertMessage: "Password updated successfully."
                        )
                    }
                }
            }
        }
    }
}
