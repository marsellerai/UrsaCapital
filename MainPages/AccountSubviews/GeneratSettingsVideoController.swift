import UIKit

/// A view controller responsible for displaying and managing the general settings of the app.
class GeneralSettingsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {

    /// The table view that displays the settings options.
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    
    /// The currently selected language, managed through a singleton LanguageManager.
    private var selectedLanguage: String {
        get {
            return LanguageManager.shared.currentLanguage()
        }
        set {
            LanguageManager.shared.setLanguage(to: newValue)
        }
    }
    
    /// An array of supported language codes.
    private let languages = ["en", "es", "ru", "kk"]
    /// An array of supported language names corresponding to the language codes.
    private let languageNames = ["English", "Español", "Русский", "Қазақша"]
    
    /// A view displayed during the language change process.
    private var languageChangeView: UIView?
    
    /// Called after the controller's view is loaded into memory.
    /// Sets up the user interface and registers for language change notifications.
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground
        title = NSLocalizedString("general_settings", comment: "")
        
        setupTableView()
        
        NotificationCenter.default.addObserver(self, selector: #selector(languageChanged), name: NSNotification.Name("LanguageChanged"), object: nil)
    }
    
    /// Configures and adds the table view to the view hierarchy.
    private func setupTableView() {
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.register(UISwitchTableViewCell.self, forCellReuseIdentifier: "switchCell")
        
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }
    
    /// Returns the number of sections in the table view.
    /// - Parameter tableView: The table view requesting the information.
    /// - Returns: The number of sections.
    func numberOfSections(in tableView: UITableView) -> Int {
        return 6
    }
    
    /// Returns the number of rows in a given section of the table view.
    /// - Parameters:
    ///   - tableView: The table view requesting the information.
    ///   - section: The index number of the section.
    /// - Returns: The number of rows in the section.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0: return 1
        case 1: return 1
        case 2: return 1
        case 3: return 4
        case 4: return 2
        case 5: return 1
        default: return 0
        }
    }
    
    /// Returns the title for the header of a given section.
    /// - Parameters:
    ///   - tableView: The table view requesting the information.
    ///   - section: The index number of the section.
    /// - Returns: The title of the header, or `nil` if there is no title.
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return NSLocalizedString("notifications", comment: "")
        case 1: return NSLocalizedString("language", comment: "")
        case 2: return NSLocalizedString("feedback_support", comment: "")
        case 3: return NSLocalizedString("app_legal", comment: "")
        case 4: return nil
        case 5: return NSLocalizedString("storage", comment: "")
        default: return nil
        }
    }
    
    /// Configures and returns the cell for the specified row in the table view.
    /// - Parameters:
    ///   - tableView: The table view requesting the cell.
    ///   - indexPath: The index path specifying the row and section of the table view.
    /// - Returns: A configured UITableViewCell object.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            let cell = tableView.dequeueReusableCell(withIdentifier: "switchCell", for: indexPath) as! UISwitchTableViewCell
            cell.configure(with: NSLocalizedString("enable_notifications", comment: ""), isOn: UserDefaults.standard.bool(forKey: "isNotificationTurnedOn")) { isOn in
                UserDefaults.standard.set(isOn, forKey: "isNotificationTurnedOn")
            }
            return cell
            
        case 1:
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            cell.textLabel?.text = NSLocalizedString("language", comment: "")
            cell.detailTextLabel?.text = languageNames[languages.firstIndex(of: selectedLanguage) ?? 0]
            cell.accessoryType = .disclosureIndicator
            return cell
            
        case 2:
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            cell.textLabel?.text = NSLocalizedString("submit_feedback", comment: "")
            cell.accessoryType = .disclosureIndicator
            return cell
            
        case 3:
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            switch indexPath.row {
            case 0:
                cell.textLabel?.text = NSLocalizedString("about_app", comment: "")
                cell.accessoryType = .disclosureIndicator
            case 1:
                cell.textLabel?.text = NSLocalizedString("privacy_policy", comment: "")
                cell.accessoryType = .disclosureIndicator
            case 2:
                cell.textLabel?.text = NSLocalizedString("term_use", comment: "")
                cell.accessoryType = .disclosureIndicator
            case 3:
                cell.textLabel?.text = "\(NSLocalizedString("app_version", comment: ""))"
                cell.accessoryType = .none
                cell.selectionStyle = .none
            default: break
            }
            return cell
            
        case 4:
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            switch indexPath.row {
            case 0:
                cell.textLabel?.text = NSLocalizedString("account_settings", comment: "")
            case 1:
                cell.textLabel?.text = NSLocalizedString("privacy_settings", comment: "")
            default: break
            }
            cell.accessoryType = .disclosureIndicator
            return cell
            
        case 5:
                    let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
                    cell.textLabel?.text = NSLocalizedString("manage_storage", comment: "")
                    cell.accessoryType = .disclosureIndicator
                    return cell
            
        default:
            return UITableViewCell()
        }
    }
    
    /// Handles the selection of a row in the table view.
    /// - Parameters:
    ///   - tableView: The table view informing the delegate about the new row selection.
    ///   - indexPath: The index path of the selected row.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        switch indexPath.section {
        case 1:
            showLanguagePicker()
        case 2:
            showFeedbackForm()
        case 3:
            showLegalInfo(at: indexPath.row)
        case 4:
            showAccountSettings(at: indexPath.row)
        case 5:
                    showManageStorage()
        default: break
        }
    }
    
    private func showManageStorage() {
            let manageStorageVC = ManageStorageViewController()
            navigationController?.pushViewController(manageStorageVC, animated: true)
        }
    
    /// Displays a language picker using an action sheet.
    private func showLanguagePicker() {
        let alertController = UIAlertController(title: NSLocalizedString("language", comment: ""), message: nil, preferredStyle: .actionSheet)
        
        for (index, language) in languages.enumerated() {
            alertController.addAction(UIAlertAction(title: languageNames[index], style: .default, handler: { _ in
                self.showLanguageChangeIndicator()
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    self.selectedLanguage = language
                    self.dismissLanguageChangeIndicator()
                    self.showLanguageChangeAlert()
                    self.tableView.reloadData()
                }
            }))
        }
        
        alertController.addAction(UIAlertAction(title: NSLocalizedString("cancel", comment: ""), style: .cancel, handler: nil))
        present(alertController, animated: true, completion: nil)
    }
    
    /// Displays a loading indicator during the language change process.
    private func showLanguageChangeIndicator() {
        let indicatorView = UIView(frame: CGRect(x: 0, y: 0, width: 200, height: 100))
        indicatorView.backgroundColor = UIColor.black.withAlphaComponent(0.8)
        indicatorView.layer.cornerRadius = 10
        
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.color = .white
        activityIndicator.startAnimating()
        
        let label = UILabel()
        label.text = NSLocalizedString("changing_language", comment: "")
        label.textColor = .white
        label.textAlignment = .center
        
        indicatorView.addSubview(activityIndicator)
        indicatorView.addSubview(label)
        
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        label.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: indicatorView.centerXAnchor),
            activityIndicator.topAnchor.constraint(equalTo: indicatorView.topAnchor, constant: 20),
            
            label.centerXAnchor.constraint(equalTo: indicatorView.centerXAnchor),
            label.topAnchor.constraint(equalTo: activityIndicator.bottomAnchor, constant: 10)
        ])
        
        indicatorView.center = view.center
        view.addSubview(indicatorView)
        
        indicatorView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            indicatorView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            indicatorView.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            indicatorView.widthAnchor.constraint(equalToConstant: 200),
            indicatorView.heightAnchor.constraint(equalToConstant: 100)
        ])
        
        languageChangeView = indicatorView
        UIView.animate(withDuration: 0.3) {
            self.view.alpha = 0.7
        }
    }
    
    /// Dismisses the language change loading indicator.
    private func dismissLanguageChangeIndicator() {
        languageChangeView?.removeFromSuperview()
        UIView.animate(withDuration: 0.3) {
            self.view.alpha = 1.0
        }
    }
    
    /// Displays an alert informing the user that the language has been changed.
    private func showLanguageChangeAlert() {
        let alertController = UIAlertController(
            title: NSLocalizedString("language_changed_title", comment: "Language Changed"),
            message: NSLocalizedString("language_changed_message", comment: "Please restart the app to apply the new language settings."),
            preferredStyle: .alert
        )
        alertController.addAction(UIAlertAction(title: NSLocalizedString("ok", comment: "OK"), style: .default, handler: nil))
        present(alertController, animated: true, completion: nil)
    }
    
    /// Called when the app's language setting has been changed.
    /// Updates the title and reloads the table view to reflect the new language.
    @objc private func languageChanged() {
        title = NSLocalizedString("general_settings", comment: "")
        tableView.reloadData()
    }
    
    /// Displays the feedback form to allow the user to submit feedback.
    private func showFeedbackForm() {
        let feedbackVC = FeedbackViewController()
        let navController = UINavigationController(rootViewController: feedbackVC)
        navController.modalPresentationStyle = .pageSheet
        if let sheet = navController.sheetPresentationController {
            sheet.detents = [.medium(), .large()]
        }
        present(navController, animated: true)
    }
    
    /// Displays legal information based on the selected row in the "App Legal" section.
    /// - Parameter index: The index of the selected row.
    private func showLegalInfo(at index: Int) {
        if index == 0 {
            let aboutVC = AboutViewController()
            navigationController?.pushViewController(aboutVC, animated: true)
        } else {
            // Handle other legal info pages
        }
    }
    
    /// Navigates to account or privacy settings based on the selected row in the "Account Settings" section.
    /// - Parameter index: The index of the selected row.
    private func showAccountSettings(at index: Int) {
        if index == 0 {
            let accountSettingsVC = AccountSettingsViewController()
            navigationController?.pushViewController(accountSettingsVC, animated: true)
        } else if index == 1 {
            let privacySettingsVC = PrivacyViewController()
            navigationController?.pushViewController(privacySettingsVC, animated: true)
        }
    }
}

/// A custom table view cell that includes a switch control.
class UISwitchTableViewCell: UITableViewCell {
    
    /// The switch control used in the cell.
    private let switchControl = UISwitch()
    /// A closure that is called when the switch value changes.
    private var switchChanged: ((Bool) -> Void)?
    
    /// Initializes the cell with the specified style and reuse identifier.
    /// - Parameters:
    ///   - style: A constant indicating a cell style. Pass `.default` for a basic cell.
    ///   - reuseIdentifier: A string used to identify the cell object if it is to be reused for drawing multiple rows of a table view.
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupSwitch()
    }
    
    /// Initializes the cell from data in an unarchiver.
    /// - Parameter coder: An unarchiver object.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupSwitch()
    }
    
    /// Sets up the switch control and adds it to the cell's accessory view.
    private func setupSwitch() {
        accessoryView = switchControl
        switchControl.addTarget(self, action: #selector(switchValueChanged), for: .valueChanged)
    }
    
    /// Configures the cell with a title and an initial switch state.
    /// - Parameters:
    ///   - title: The title to display in the cell's text label.
    ///   - isOn: The initial state of the switch.
    ///   - switchChanged: A closure that is called when the switch value changes.
    func configure(with title: String, isOn: Bool, switchChanged: @escaping (Bool) -> Void) {
        textLabel?.text = title
        switchControl.isOn = isOn
        self.switchChanged = switchChanged
    }
    
    /// Called when the switch value changes.
    /// Calls the `switchChanged` closure if it is set.
    @objc private func switchValueChanged() {
        switchChanged?(switchControl.isOn)
    }
}
