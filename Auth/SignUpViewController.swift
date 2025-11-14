import UIKit
import CoreData
import FirebaseAuth
import FirebaseFirestore

@MainActor
class SignUpViewController: UIViewController {

    /// The main scroll view that contains all other subviews.
    private let scrollView = UIScrollView()
    
    /// The content view that holds all UI elements inside the scroll view.
    private let contentView = UIView()
    
    /// A label displaying "Sign Up" at the top of the view.
    private let signUpLabel: UILabel = {
        let label = UILabel()
        label.text = "Sign Up"
        label.font = UIFont.systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()

    /// A text field for entering the user's first name.
    private let nameTextField: UITextField = {
        let textField = createTextField(placeholder: "First Name", keyboardType: .emailAddress)
        textField.setLeftPaddingPoints(10)
        return textField
    }()
    
    /// A text field for entering the user's last name.
    private let lastNameTextField: UITextField = {
        let textField = createTextField(placeholder: "Last Name", keyboardType: .emailAddress)
        textField.setLeftPaddingPoints(10)
        return textField
    }()
    
    /// A text field for entering the user's email address.
    private let emailTextField: UITextField = {
        let textField = createTextField(placeholder: "Email", keyboardType: .emailAddress)
        textField.setLeftPaddingPoints(10)
        return textField
    }()
    
    /// A text field for entering the user's password. The text is securely hidden.
    private let passwordTextField: UITextField = {
        let textField = createTextField(placeholder: "Password")
        textField.isSecureTextEntry = true
        textField.setLeftPaddingPoints(10)
        return textField
    }()
    
    /// A text field for confirming the user's password. The text is securely hidden.
    private let confirmPasswordTextField: UITextField = {
        let textField = createTextField(placeholder: "Confirm Password")
        textField.isSecureTextEntry = true
        textField.setLeftPaddingPoints(10)
        return textField
    }()
    
    /// A view that visually represents the strength of the password entered.
    private let passwordStrengthView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 4
        view.backgroundColor = .red // Default color for weak
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    /// A label displaying the password strength ("Very Weak", "Weak", "Medium", "Strong").
    private let passwordStrengthLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// A button that initiates the sign-up process.
    private lazy var signUpButton: CustomAuthButton = {
        let button = CustomAuthButton(type: .system)
        button.setTitle("Sign Up", for: .normal)
        button.addTarget(self, action: #selector(handleSignUp), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    /// A button that navigates the user back to the login screen.
    private lazy var loginButton: CustomAuthButton = {
        let button = CustomAuthButton(type: .system)
        button.setTitle("Login", for: .normal)
        button.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    /// A label prompting the user to log in if they already have an account.
    private let loginLabel: UILabel = {
        let label = UILabel()
        label.text = "If you already have an account"
        label.font = UIFont.systemFont(ofSize: 14)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// A horizontal stack view for organizing the password strength view and label.
    private let stackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = 4
        stackView.alignment = .center
        stackView.translatesAutoresizingMaskIntoConstraints = false
        return stackView
    }()
    
    /// Constraint for dynamically updating the width of the password strength view based on password strength.
    private var passwordStrengthViewWidthConstraint: NSLayoutConstraint!
    
    /// Called after the view has been loaded. Sets up the background, scroll view, subviews, and constraints.
    override func viewDidLoad() {
        super.viewDidLoad()

        scrollView.contentInsetAdjustmentBehavior = .never
        
        let backgroundViewController = CircleAnimationViewController()
        addChild(backgroundViewController)
        view.addSubview(backgroundViewController.view)
        backgroundViewController.didMove(toParent: self)
        
        backgroundViewController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            backgroundViewController.view.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundViewController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            backgroundViewController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundViewController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
        
        // Add Scroll View and Content View
        view.addSubview(scrollView)
        scrollView.addSubview(contentView)
        scrollView.keyboardDismissMode = .interactive
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.keyboardLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        nameTextField.applyCustomStyle()
        lastNameTextField.applyCustomStyle()
        emailTextField.applyCustomStyle()
        passwordTextField.applyCustomStyle()
        confirmPasswordTextField.applyCustomStyle()
        
        passwordTextField.addTarget(self, action: #selector(passwordTextChanged), for: .editingChanged)
        
        // Add all subviews to the content view
        contentView.addSubview(signUpLabel)
        contentView.addSubview(nameTextField)
        contentView.addSubview(lastNameTextField)
        contentView.addSubview(emailTextField)
        contentView.addSubview(passwordTextField)
        contentView.addSubview(confirmPasswordTextField)
        contentView.addSubview(passwordStrengthView)
        contentView.addSubview(signUpButton)
        contentView.addSubview(loginLabel)
        contentView.addSubview(loginButton)
        
        setupConstraints()
    }
    
    /// Sets up the layout constraints for the subviews within the content view.
    private func setupConstraints() {
        passwordStrengthViewWidthConstraint = passwordStrengthView.widthAnchor.constraint(equalToConstant: 0)
        
        NSLayoutConstraint.activate([
            signUpLabel.topAnchor.constraint(equalTo: contentView.safeAreaLayoutGuide.topAnchor),
            signUpLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            nameTextField.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            nameTextField.topAnchor.constraint(equalTo: signUpLabel.bottomAnchor, constant: 40),
            nameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            nameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            lastNameTextField.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            lastNameTextField.topAnchor.constraint(equalTo: nameTextField.bottomAnchor, constant: 20),
            lastNameTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            lastNameTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            emailTextField.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            emailTextField.topAnchor.constraint(equalTo: lastNameTextField.bottomAnchor, constant: 20),
            emailTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            emailTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            passwordTextField.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            passwordTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20),
            passwordTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            passwordTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            confirmPasswordTextField.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            confirmPasswordTextField.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 20),
            confirmPasswordTextField.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            confirmPasswordTextField.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            passwordStrengthView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            passwordStrengthView.topAnchor.constraint(equalTo: confirmPasswordTextField.bottomAnchor, constant: 10),
            passwordStrengthView.heightAnchor.constraint(equalToConstant: 8),
            passwordStrengthViewWidthConstraint,
            
            signUpButton.topAnchor.constraint(equalTo: passwordStrengthView.bottomAnchor, constant: 20),
            signUpButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            signUpButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            
            loginLabel.topAnchor.constraint(equalTo: signUpButton.bottomAnchor, constant: 30),
            loginLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            
            loginButton.topAnchor.constraint(equalTo: loginLabel.bottomAnchor, constant: 10),
            loginButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            loginButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            loginButton.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
            loginButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20) // This ensures the button is last and the content height adjusts
        ])
    }
    
    /// Called when the user changes the text in the password text field. Updates the password strength indicator.
    @objc private func passwordTextChanged(_ textField: UITextField) {
        guard let password = textField.text else {
            updatePasswordStrength(0)
            return
        }
        let strength = evaluatePasswordStrength(password)
        updatePasswordStrength(strength)
    }
    
    /// Evaluates the strength of the given password.
    /// - Parameter password: The password to evaluate.
    /// - Returns: An integer representing the password strength, where higher values indicate stronger passwords.
    private func evaluatePasswordStrength(_ password: String) -> Int {
        let length = password.count
        let capitalLetterRegEx  = ".*[A-Z]+.*"
        let numberRegEx  = ".*[0-9]+.*"
        let specialCharacterRegEx  = ".*[!@#$&*]+.*"
        
        let capitalLetterTest = NSPredicate(format:"SELF MATCHES %@", capitalLetterRegEx)
        let numberTest = NSPredicate(format:"SELF MATCHES %@", numberRegEx)
        let specialCharacterTest = NSPredicate(format:"SELF MATCHES %@", specialCharacterRegEx)
        
        var strength = 0
        
        if length >= 8 { strength += 1 }
        if capitalLetterTest.evaluate(with: password) { strength += 1 }
        if numberTest.evaluate(with: password) { strength += 1 }
        if specialCharacterTest.evaluate(with: password) { strength += 1 }
        
        return strength
    }
    
    /// Updates the password strength view based on the evaluated strength.
    /// - Parameter strength: The evaluated strength of the password.
    private func updatePasswordStrength(_ strength: Int) {
        var strengthColor: UIColor
        var strengthWidthMultiplier: CGFloat
        var strengthText: String
        
        switch strength {
        case 4:
            strengthColor = .green
            strengthWidthMultiplier = 1.0
            strengthText = "Strong"
        case 3:
            strengthColor = .yellow
            strengthWidthMultiplier = 0.75
            strengthText = "Medium"
        case 2:
            strengthColor = .orange
            strengthWidthMultiplier = 0.5
            strengthText = "Weak"
        default:
            strengthColor = .red
            strengthWidthMultiplier = 0.25
            strengthText = "Very Weak"
        }
        
        UIView.animate(withDuration: 0.3) {
            self.passwordStrengthView.backgroundColor = strengthColor
            self.passwordStrengthLabel.text = strengthText
            self.passwordStrengthViewWidthConstraint.constant = (self.view.frame.width - 40) * strengthWidthMultiplier
            self.view.layoutIfNeeded()
        }
    }
    
    /// Handles the sign-up button tap, validating user input and creating a new account with Firebase Authentication.
    @objc private func handleSignUp() {
        guard let name = nameTextField.text, !name.isEmpty,
              let lastName = lastNameTextField.text, !lastName.isEmpty,
              let email = emailTextField.text, !email.isEmpty,
              let password = passwordTextField.text, !password.isEmpty,
              let confirmPassword = confirmPasswordTextField.text, !confirmPassword.isEmpty else {
            showAlert(title: "Error", message: "Please fill in all fields.")
            return
        }
        
        guard isValidEmail(email) else {
            showAlert(title: "Invalid Email", message: "Please enter a valid email address.")
            return
        }
        
        guard password == confirmPassword else {
            showAlert(title: "Password Mismatch", message: "Passwords do not match.")
            return
        }
        
        guard isPasswordValid(password) else {
            showAlert(title: "Password Error", message: "Password does not meet the criteria.")
            return
        }
        
        Auth.auth().createUser(withEmail: email, password: password) { [weak self] authResult, error in
            guard let self = self else { return }
            if let error = error {
                Task { @MainActor [weak self] in
                    self?.showAlert(title: "Sign Up Error", message: error.localizedDescription)
                }
                return
            }
            
            guard let user = authResult?.user else { return }
            let db = Firestore.firestore()
            db.collection("users").document(user.uid).setData([
                "name": name,
                "lastName": lastName,
                "email": email,
                "userType": "student",
                "userStatus": "active"
            ]) { error in
                if let error = error {
                    Task { @MainActor [weak self] in
                        self?.showAlert(title: "Database Error", message: error.localizedDescription)
                    }
                    user.delete { deleteError in
                        if let deleteError = deleteError {
                            print("Error deleting user after Firestore failure: \(deleteError)")
                        }
                    }
                    return
                } else {
                    Task { @MainActor [weak self] in
                        guard let self = self else { return }
                        self.saveUserToCoreData(uid: user.uid, name: name, lastName: lastName, email: email)
                        self.navigateToHomePage()
                    }
                }
            }
        }
    }
    
    /// Handles the login button tap, navigating the user back to the login view.
    @objc private func handleLogin() {
        navigationController?.popViewController(animated: true)
    }
    
    /// Validates the given email address against a regular expression pattern.
    /// - Parameter email: The email address to validate.
    /// - Returns: `true` if the email is valid, `false` otherwise.
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegEx).evaluate(with: email)
    }
    
    /// Validates the given password against specific criteria (at least one uppercase letter, one number, one special character, and a minimum length of 8).
    /// - Parameter password: The password to validate.
    /// - Returns: `true` if the password meets the criteria, `false` otherwise.
    private func isPasswordValid(_ password: String) -> Bool {
        let passwordTest = NSPredicate(format: "SELF MATCHES %@", "^(?=.*[A-Z])(?=.*[0-9])(?=.*[!@#$&*]).{8,}$")
        return passwordTest.evaluate(with: password)
    }
    
    /// Saves the user's data to Core Data after successful sign-up and Firestore entry.
    /// - Parameters:
    ///   - uid: The user's unique identifier from Firebase Authentication.
    ///   - name: The user's first name.
    ///   - lastName: The user's last name.
    ///   - email: The user's email address.
    private func saveUserToCoreData(uid: String, name: String, lastName: String, email: String) {
        guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
        let managedContext = appDelegate.persistentContainer.viewContext

        let entity = NSEntityDescription.entity(forEntityName: "User", in: managedContext)!
        let user = NSManagedObject(entity: entity, insertInto: managedContext)

        user.setValue(uid, forKeyPath: "uid")
        user.setValue(name, forKeyPath: "name")
        user.setValue(lastName, forKeyPath: "lastName")
        user.setValue(email, forKeyPath: "email")
        user.setValue("student", forKeyPath: "userType")
        user.setValue("active", forKeyPath: "userStatus")

        do {
            try managedContext.save()
            print("User saved to Core Data: \(uid), \(name), \(lastName), \(email)")
        } catch let error as NSError {
            print("Could not save. \(error), \(error.userInfo)")
            self.showAlert(title: "Save Error", message: "Could not save user data.")
        }
    }
    
    /// Navigates to the home page after a successful sign-up or login.
    /// - Parameters:
    ///   - alertTitle: The title of an optional alert to show after navigating.
    ///   - alertMessage: The message of an optional alert to show after navigating.
    private func navigateToHomePage(alertTitle: String? = nil, alertMessage: String? = nil) {
        if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
                sceneDelegate.checkAuthenticationStatus(alertTitle: alertTitle, alertMessage: alertMessage)
        }
    }
}

// MARK: - Utility Functions

/// Creates a configured text field with a specified placeholder and keyboard type.
/// - Parameters:
///   - placeholder: The placeholder text to display when the text field is empty.
///   - keyboardType: The type of keyboard to display when the text field is active.
/// - Returns: A configured `UITextField` instance.
func createTextField(placeholder: String, keyboardType: UIKeyboardType = .default) -> UITextField {
    let textField = UITextField()
    textField.placeholder = placeholder
    textField.borderStyle = .roundedRect
    textField.autocapitalizationType = .none
    textField.keyboardType = keyboardType
    textField.adjustsFontForContentSizeCategory = true
    textField.translatesAutoresizingMaskIntoConstraints = false
    textField.accessibilityLabel = placeholder
    return textField
}

/// Creates a configured button with a specified title and action.
/// - Parameters:
///   - title: The title to display on the button.
///   - action: The action to trigger when the button is tapped.
/// - Returns: A configured `UIButton` instance.
func createButton(title: String, action: Selector) -> UIButton {
    let button = UIButton(type: .system)
    button.setTitle(title, for: .normal)
    button.addTarget(nil, action: action, for: .touchUpInside)
    button.titleLabel?.adjustsFontForContentSizeCategory = true
    button.translatesAutoresizingMaskIntoConstraints = false
    button.accessibilityLabel = title
    return button
}
