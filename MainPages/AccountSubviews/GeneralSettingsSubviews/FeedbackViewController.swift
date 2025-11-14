import UIKit
import FirebaseAuth

/// A view controller that allows users to submit feedback by filling out a form
/// with their email, subject, and message. The form is displayed using a table view.
class FeedbackViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UITextViewDelegate {

    /// The table view that displays the feedback form fields.
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    
    /// A text field for entering the user's email address.
    private let userEmailTextField = UITextField()
    
    /// A text field for entering the subject of the feedback.
    private let subjectTextField = UITextField()
    
    /// A text view for entering the feedback message.
    private let messageTextView = UITextView()
    
    /// A Boolean value indicating whether the email text field is editable.
    private var isEmailEditable = false
    
    /// The Firebase authentication instance used to retrieve the current user's email.
    private var auth = Auth.auth()
    
    /// A button that toggles the editability of the email text field.
    private var toggleButton: UIButton?

    /// Called after the view controller's view is loaded into memory.
    /// Sets up the user interface and retrieves the current user's email if available.
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchUserEmail()
    }
    
    /// Configures the user interface by setting up the table view and navigation items.
    private func setupUI() {
        // Set the title of the view controller
        title = NSLocalizedString("feedback", comment: "Title for the feedback screen")
        
        // Set the background color of the view
        view.backgroundColor = .systemBackground
        
        // Configure the table view
        tableView.dataSource = self
        tableView.delegate = self
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "textFieldCell")
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "textViewCell")
        tableView.estimatedRowHeight = 150
        tableView.rowHeight = UITableView.automaticDimension
        
        // Add the table view to the main view
        view.addSubview(tableView)
        
        // Set up Auto Layout constraints for the table view
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        
        // Add a Close button to the navigation bar
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            title: NSLocalizedString("close", comment: "Close button title"),
            style: .plain,
            target: self,
            action: #selector(closeButtonTapped)
        )
    }
    
    /// Fetches the current user's email address from Firebase Authentication
    /// and sets it in the email text field.
    private func fetchUserEmail() {
        if let user = auth.currentUser {
            userEmailTextField.text = user.email
        }
    }
    
    /// Returns the number of sections in the table view.
    /// - Parameter tableView: The table view requesting this information.
    /// - Returns: The number of sections in the table view.
    func numberOfSections(in tableView: UITableView) -> Int {
        return 4
    }
    
    /// Returns the number of rows in a given section of the table view.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: The index number identifying a section in `tableView`.
    /// - Returns: The number of rows in the section.
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 1
    }
    
    /// Returns the title for the header of the specified section.
    /// - Parameters:
    ///   - tableView: The table view requesting this information.
    ///   - section: The index number identifying a section in `tableView`.
    /// - Returns: A string to use as the title of the section header.
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        switch section {
        case 0: return NSLocalizedString("email", comment: "Email section header")
        case 1: return NSLocalizedString("subject", comment: "Subject section header")
        case 2: return NSLocalizedString("message", comment: "Message section header")
        default: return nil
        }
    }
    
    /// Configures and returns a cell for a particular row in a given section.
    /// - Parameters:
    ///   - tableView: The table view requesting this cell.
    ///   - indexPath: An index path locating a row in `tableView`.
    /// - Returns: An object representing a cell of the table, or `nil` if the cell is not created.
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            let cell = tableView.dequeueReusableCell(withIdentifier: "textFieldCell", for: indexPath)
            configureUserEmailCell(cell)
            return cell
        case 1:
            let cell = tableView.dequeueReusableCell(withIdentifier: "textFieldCell", for: indexPath)
            configureSubjectCell(cell)
            return cell
        case 2:
            let cell = tableView.dequeueReusableCell(withIdentifier: "textViewCell", for: indexPath)
            configureMessageCell(cell)
            return cell
        case 3:
            let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
            cell.textLabel?.text = NSLocalizedString("send_message", comment: "Send message button text")
            cell.textLabel?.textAlignment = .center
            cell.textLabel?.textColor = .accent
            return cell
        default:
            return UITableViewCell()
        }
    }
    
    /// Handles the selection of a row in the table view.
    /// - Parameters:
    ///   - tableView: The table view informing the delegate about the new row selection.
    ///   - indexPath: An index path locating the new selected row in `tableView`.
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        if indexPath.section == 3 {
            sendEmail()
        }
    }
    
    /// Configures the cell for the email text field.
    /// Adds the email text field and a toggle button for editing to the cell's content view.
    /// - Parameter cell: The cell to configure.
    private func configureUserEmailCell(_ cell: UITableViewCell) {
        // Add the email text field to the cell's content view
        cell.contentView.addSubview(userEmailTextField)
        userEmailTextField.translatesAutoresizingMaskIntoConstraints = false
        userEmailTextField.isEnabled = isEmailEditable
        userEmailTextField.placeholder = NSLocalizedString("email", comment: "Email placeholder")
        
        // Create and configure the toggle button if it doesn't exist
        if toggleButton == nil {
            toggleButton = UIButton(type: .system)
            toggleButton?.addTarget(self, action: #selector(toggleEmailEdit), for: .touchUpInside)
        }
        
        // Add the toggle button to the cell's content view and configure constraints
        if let toggleButton = toggleButton {
            cell.contentView.addSubview(toggleButton)
            toggleButton.translatesAutoresizingMaskIntoConstraints = false
            let iconName = isEmailEditable ? "checkmark" : "pencil"
            toggleButton.setImage(UIImage(systemName: iconName), for: .normal)
            toggleButton.tintColor = .accent

            NSLayoutConstraint.activate([
                userEmailTextField.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 8),
                userEmailTextField.trailingAnchor.constraint(equalTo: toggleButton.leadingAnchor, constant: -8),
                userEmailTextField.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 8),
                userEmailTextField.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -8),
                
                toggleButton.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -8),
                toggleButton.centerYAnchor.constraint(equalTo: cell.contentView.centerYAnchor)
            ])
        }
    }
    
    /// Configures the cell for the subject text field.
    /// Adds the subject text field to the cell's content view and sets up constraints.
    /// - Parameter cell: The cell to configure.
    private func configureSubjectCell(_ cell: UITableViewCell) {
        cell.contentView.addSubview(subjectTextField)
        subjectTextField.translatesAutoresizingMaskIntoConstraints = false
        subjectTextField.placeholder = NSLocalizedString("subject", comment: "Subject placeholder")
        
        NSLayoutConstraint.activate([
            subjectTextField.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 8),
            subjectTextField.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -8),
            subjectTextField.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 8),
            subjectTextField.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -8)
        ])
    }
    
    /// Configures the cell for the message text view.
    /// Adds the message text view to the cell's content view, sets its delegate, and configures constraints.
    /// - Parameter cell: The cell to configure.
    private func configureMessageCell(_ cell: UITableViewCell) {
        cell.contentView.addSubview(messageTextView)
        messageTextView.translatesAutoresizingMaskIntoConstraints = false
        messageTextView.layer.cornerRadius = 8
        messageTextView.layer.borderWidth = 1
        messageTextView.layer.borderColor = UIColor.systemGray5.cgColor
        messageTextView.delegate = self
        
        NSLayoutConstraint.activate([
            messageTextView.leadingAnchor.constraint(equalTo: cell.contentView.leadingAnchor, constant: 8),
            messageTextView.trailingAnchor.constraint(equalTo: cell.contentView.trailingAnchor, constant: -8),
            messageTextView.topAnchor.constraint(equalTo: cell.contentView.topAnchor, constant: 8),
            messageTextView.bottomAnchor.constraint(equalTo: cell.contentView.bottomAnchor, constant: -8),
            messageTextView.heightAnchor.constraint(greaterThanOrEqualToConstant: 150)
        ])
    }
    
    /// Toggles the editability of the email text field when the toggle button is pressed.
    @objc private func toggleEmailEdit() {
        isEmailEditable.toggle()
        userEmailTextField.isEnabled = isEmailEditable
        tableView.reloadData()
    }
    
    /// Dismisses the feedback view controller when the Close button is tapped.
    @objc private func closeButtonTapped() {
        dismiss(animated: true, completion: nil)
    }
    
    /// Sends the feedback email using the user's input.
    /// Validates that the subject and message fields are not empty before attempting to send the email.
    private func sendEmail() {
        let subject = subjectTextField.text ?? ""
        let message = messageTextView.text ?? ""
        
        guard !subject.isEmpty, !message.isEmpty else {
            showAlert(title: NSLocalizedString("error", comment: "Error title"), message: NSLocalizedString("empty_fields_alert", comment: "Alert message when fields are empty"))
            return
        }
        
        let subjectEncoded = subject.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) ?? ""
        let bodyEncoded = message.addingPercentEncoding(withAllowedCharacters: .urlHostAllowed) ?? ""

        let urlString = "mailto:yerkebulan.rai@gmail.com?subject=\(subjectEncoded)&body=\(bodyEncoded)"
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        } else {
            showAlert(title: NSLocalizedString("error", comment: "Error title"), message: NSLocalizedString("unable_open_email_app", comment: "Alert message when unable to open email app"))
        }
    }
}
