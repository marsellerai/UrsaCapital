import UIKit
import FirebaseAuth
import FirebaseFirestore

/// A view controller for managing and editing account settings.
class AccountSettingsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    // MARK: - Properties

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var isEditingMode = false
    private var editableName = ""
    private var editableLastName = ""
    private var editableEmail = ""

    // MARK: - Lifecycle Methods

    /// Called after the controller's view is loaded into memory.
    /// Sets up the table view and fetches user details to display them in the UI.
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = NSLocalizedString("account_settings", comment: "")
        
        setupTableView()
        fetchAndDisplayUserDetails()
    }
    
    // MARK: - Setup Methods

    /// Configures the table view, sets its data source and delegate, and adds it to the view hierarchy.
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.register(TextFieldTableViewCell.self, forCellReuseIdentifier: "textFieldCell")
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    // MARK: - UITableViewDataSource Methods

    /// Returns the number of sections in the table view.
    func numberOfSections(in tableView: UITableView) -> Int {
        return 3
    }
    
    /// Returns the number of rows in a given section.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: The section index.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return isEditingMode ? 5 : 4
        case 1: return 1
        case 2: return 1
        default: return 0
        }
    }
    
    /// Returns the title for the header of a given section.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: The section index.
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return NSLocalizedString("personal_information", comment: "")
        case 1: return NSLocalizedString("change_email", comment: "")
        case 2: return NSLocalizedString("change_password", comment: "")
        default: return nil
        }
    }
    
    /// Configures and returns the cell for a given index path.
    /// - Parameters:
    ///   - tableView: The table view requesting the cell.
    ///   - indexPath: The index path specifying the location of the cell.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            return configurePersonalInfoCell(for: indexPath)
        } else {
            return configureActionCell(for: indexPath)
        }
    }
    
    /// Configures the cells displaying the user's personal information.
    /// - Parameter indexPath: The index path specifying the location of the cell.
    private func configurePersonalInfoCell(for indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            return configureTextFieldCell(with: NSLocalizedString("name", comment: ""), text: editableName, indexPath: indexPath)
        } else if indexPath.row == 1 {
            return configureTextFieldCell(with: NSLocalizedString("last_name", comment: ""), text: editableLastName, indexPath: indexPath)
        } else if indexPath.row == 2 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            cell.textLabel?.text = editableEmail
            cell.textLabel?.textAlignment = .left
            cell.selectionStyle = .none
            return cell
        } else if indexPath.row == 3 {
            return configureSaveOrEditCell(for: indexPath)
        } else if indexPath.row == 4 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            cell.textLabel?.text = NSLocalizedString("cancel", comment: "")
            cell.textLabel?.textColor = .systemRed
            cell.textLabel?.textAlignment = .center
            return cell
        } else {
            return UITableViewCell()
        }
    }

    /// Configures and returns a text field cell for editing personal information.
    /// - Parameters:
    ///   - placeholder: The placeholder text for the text field.
    ///   - text: The initial text displayed in the text field.
    ///   - indexPath: The index path specifying the location of the cell.
    private func configureTextFieldCell(with placeholder: String, text: String, indexPath: IndexPath) -> TextFieldTableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "textFieldCell", for: indexPath) as! TextFieldTableViewCell
        cell.configure(with: placeholder, text: text, isEditingMode: isEditingMode)
        cell.selectionStyle = .none
        cell.textChanged = { [weak self] newText in
            if indexPath.row == 0 {
                self?.editableName = newText
            } else if indexPath.row == 1 {
                self?.editableLastName = newText
            }
        }
        return cell
    }

    /// Configures and returns a cell that allows the user to save changes or enter editing mode.
    /// - Parameter indexPath: The index path specifying the location of the cell.
    private func configureSaveOrEditCell(for indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        cell.textLabel?.text = isEditingMode ? NSLocalizedString("save_changes", comment: "") : NSLocalizedString("edit", comment: "")
        cell.textLabel?.textColor = .accent
        cell.textLabel?.textAlignment = .center
        return cell
    }

    /// Configures and returns a cell for changing the user's email or password.
    /// - Parameter indexPath: The index path specifying the location of the cell.
    private func configureActionCell(for indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        if indexPath.section == 1 {
            cell.textLabel?.text = NSLocalizedString("change_email", comment: "")
        } else {
            cell.textLabel?.text = NSLocalizedString("change_password", comment: "")
        }
        cell.textLabel?.textColor = .accent
        cell.textLabel?.textAlignment = .center
        return cell
    }
    
    // MARK: - UITableViewDelegate Methods

    /// Handles selection of a row in the table view.
    /// - Parameters:
    ///   - tableView: The table view informing the delegate about the new row selection.
    ///   - indexPath: The index path specifying the new selected row.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        switch indexPath.section {
        case 0:
            if indexPath.row == 3 {
                isEditingMode ? updateUserProfile() : startEditing()
            } else if indexPath.row == 4 {
                cancelEditing()
            }
        case 1:
            changeEmailTapped()
        case 2:
            changePasswordTapped()
        default:
            break
        }
    }
    
    // MARK: - User Profile Management

    /// Fetches and displays the current user's details.
    /// If successful, the details are shown in the table view; otherwise, an error is displayed.
    private func fetchAndDisplayUserDetails() {
        guard let currentUser = Auth.auth().currentUser else {
            showAlert(title: "Error", message: "No user is currently logged in")
            return
        }
        
        let userId = currentUser.uid
        
        // Сначала синхронизируем профиль с Firestore в Core Data
        UserProfileManager.shared.synchronizeUserProfile(uid: userId) { [weak self] error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    print("Failed to sync user profile: \(error.localizedDescription)")
                    // можем не показывать алерт, а просто попробовать взять из кэша
                }
                
                if let userDetails = UserProfileManager.shared.fetchUserProfileFromCore(uid: userId) {
                    self.editableName = userDetails.name ?? ""
                    self.editableLastName = userDetails.lastName ?? ""
                    self.editableEmail = userDetails.email ?? ""
                    self.tableView.reloadData()
                } else {
                    self.showAlert(title: "Error", message: "Failed to fetch user details")
                }
            }
        }
    }
    
    /// Begins editing the user's profile, enabling text fields in the table view.
    @objc private func startEditing() {
        isEditingMode = true
        tableView.reloadData()
    }
    
    /// Updates the user's profile with the edited details.
    /// If the update is successful, the changes are saved both in Firebase and Core Data.
    private func updateUserProfile() {
        guard let user = Auth.auth().currentUser else { return }

        UserProfileManager.shared.updateUserProfile(uid: user.uid, firstName: editableName, lastName: editableLastName, email: nil) { [weak self] error in
            if let error = error {
                self?.showAlert(title: "Error", message: error.localizedDescription)
            } else {
                self?.updateCoreDataUserProfile(uid: user.uid)
            }
        }
    }

    /// Updates the user's profile in Core Data after successfully updating Firebase.
    /// If the update is successful, the UI is updated to reflect the changes.
    /// - Parameter uid: The user's unique identifier.
    private func updateCoreDataUserProfile(uid: String) {
        UserProfileManager.shared.updateUserProfile(uid: uid, firstName: editableName, lastName: editableLastName, email: nil) { [weak self] error in
            if let error = error {
                self?.showAlert(title: "Error", message: error.localizedDescription)
            } else {
                self?.showAlert(title: "Success", message: "Profile updated successfully.")
                self?.isEditingMode = false
                self?.tableView.reloadData()
            }
        }
    }
    
    /// Cancels editing and reloads the user's original profile data.
    @objc private func cancelEditing() {
        isEditingMode = false
        tableView.reloadData()
        fetchAndDisplayUserDetails()
    }
    
    // MARK: - Actions

    /// Initiates the email change process by presenting the ChangeEmailViewController.
    @objc private func changeEmailTapped() {
        let changeEmailVC = ChangeEmailViewController()
        let navController = UINavigationController(rootViewController: changeEmailVC)
        navController.modalPresentationStyle = .pageSheet
        if let sheet = navController.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
        }
        present(navController, animated: true)
    }
    
    /// Initiates the password change process by presenting the ChangePasswordViewController.
    @objc private func changePasswordTapped() {
        let changePasswordVC = ChangePasswordViewController()
        let navController = UINavigationController(rootViewController: changePasswordVC)
        navController.modalPresentationStyle = .pageSheet
        if let sheet = navController.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
        }
        present(navController, animated: true)
    }
    
    /// Initiates the account deletion process by prompting the user to confirm their password.
    @objc private func deleteAccountTapped() {
        let alert = UIAlertController(title: NSLocalizedString("delete_alert", comment: ""),
                                      message: NSLocalizedString("delete_confirmation", comment: ""),
                                      preferredStyle: .alert)
        alert.addTextField { textField in
            textField.placeholder = NSLocalizedString("current_password", comment: "")
            textField.isSecureTextEntry = true
        }
        alert.addAction(UIAlertAction(title: NSLocalizedString("delete", comment: ""), style: .destructive) { _ in
            guard let password = alert.textFields?.first?.text else { return }
            self.deleteUserAccount(password: password)
        })
        alert.addAction(UIAlertAction(title: NSLocalizedString("cancel", comment: ""), style: .cancel, handler: nil))
        present(alert, animated: true, completion: nil)
    }
    
    /// Deletes the user's account after re-authenticating them with their password.
    /// If the deletion is successful, the user is signed out and returned to the root view controller.
    /// - Parameter password: The current password of the user.
    private func deleteUserAccount(password: String) {
        guard let user = Auth.auth().currentUser else { return }
        let credential = EmailAuthProvider.credential(withEmail: user.email ?? "", password: password)

        user.reauthenticate(with: credential) { [weak self] result, error in
            guard let self = self else { return }
            if let error = error {
                self.showAlert(title: "Error", message: error.localizedDescription)
                return
            }

            UserProfileManager.shared.deleteUserProfile(uid: user.uid) { error in
                if let error = error {
                    self.showAlert(title: "Error", message: error.localizedDescription)
                } else {
                    user.delete { error in
                        if let error = error {
                            self.showAlert(title: "Error", message: error.localizedDescription)
                        } else {
                            self.showAlert(title: "Success", message: "Account deleted successfully.")
                            self.navigationController?.popToRootViewController(animated: true)
                        }
                    }
                }
            }
        }
    }
}

/// A custom table view cell containing a text field for user input.
class TextFieldTableViewCell: UITableViewCell {

    // MARK: - Properties

    private let textField = UITextField()
    var textChanged: ((String) -> Void)?

    // MARK: - Initializers

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupTextField()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupTextField()
    }

    // MARK: - Setup Methods

    /// Configures the text field and adds it to the cell's content view.
    private func setupTextField() {
        textField.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(textField)

        NSLayoutConstraint.activate([
            textField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 16),
            textField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -16),
            textField.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 8),
            textField.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -8)
        ])

        textField.addTarget(self, action: #selector(textFieldDidChange), for: .editingChanged)
    }

    // MARK: - Configuration

    /// Configures the text field with a placeholder, initial text, and editing mode.
    /// - Parameters:
    ///   - placeholder: The placeholder text to display when the text field is empty.
    ///   - text: The initial text to display in the text field.
    ///   - isEditingMode: A Boolean value indicating whether the text field should be editable.
    func configure(with placeholder: String, text: String, isEditingMode: Bool) {
        textField.placeholder = placeholder
        textField.autocorrectionType = .no
        textField.text = text
        textField.isEnabled = isEditingMode
    }

    // MARK: - Actions

    /// Called when the text in the text field changes.
    /// Notifies the `textChanged` closure of the new text value.
    @objc private func textFieldDidChange() {
        textChanged?(textField.text ?? "")
    }
    
    // MARK: - Cell Lifecycle

    /// Prepares the cell for reuse by resetting the text field's text.
    override func prepareForReuse() {
        super.prepareForReuse()
        textField.text = ""
    }
}
