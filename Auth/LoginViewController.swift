import UIKit
import FirebaseAuth
import Combine

@MainActor
class LoginViewController: UIViewController {

    // MARK: - Properties
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - UI Components
    private let signInLabel: UILabel = {
        let label = UILabel()
        label.text = "Sign In"
        label.font = .systemFont(ofSize: 32, weight: .bold)
        label.textAlignment = .center
        return label
    }()
    
    private let emailTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Email"
        textField.keyboardType = .emailAddress
        textField.setLeftPaddingPoints(10)
        textField.applyCustomStyle()
        return textField
    }()
    
    private let passwordTextField: UITextField = {
        let textField = UITextField()
        textField.placeholder = "Password"
        textField.isSecureTextEntry = true
        textField.setLeftPaddingPoints(10)
        textField.applyCustomStyle()
        return textField
    }()
    
    private lazy var loginButton: CustomAuthButton = {
        let button = CustomAuthButton(type: .system)
        button.setTitle("Login", for: .normal)
        button.addTarget(self, action: #selector(handleLogin), for: .touchUpInside)
        return button
    }()
    
    private lazy var forgotPasswordButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle("Forgot Password?", for: .normal)
        button.titleLabel?.font = .systemFont(ofSize: 14, weight: .medium)
        button.tintColor = .white
        button.addTarget(self, action: #selector(handleForgotPassword), for: .touchUpInside)
        return button
    }()
    
    private lazy var createAccountButton: CustomAuthButton = {
        let button = CustomAuthButton(type: .system)
        button.setTitle("Create", for: .normal)
        button.addTarget(self, action: #selector(handleCreateAccount), for: .touchUpInside)
        return button
    }()
    
    private let createAccountLabel: UILabel = {
        let label = UILabel()
        label.text = "If you don't have an account"
        label.font = .preferredFont(forTextStyle: .footnote)
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    // MARK: - Lifecycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        setupBackground()
        setupSubviews()
        setupConstraints()
        setupBindings()
    }

    // MARK: - Setup Methods
    private func setupBackground() {
        let backgroundViewController = CircleAnimationViewController()
        addChild(backgroundViewController)
        view.addSubview(backgroundViewController.view)
        backgroundViewController.didMove(toParent: self)
        
        backgroundViewController.view.pinToSuperview()
    }

    private func setupSubviews() {
        [signInLabel, emailTextField, passwordTextField, loginButton,
         forgotPasswordButton, createAccountLabel, createAccountButton].forEach {
            view.addSubview($0)
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
    }

    private func setupConstraints() {
        let padding: CGFloat = 20
        
        NSLayoutConstraint.activate([
            signInLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: padding),
            signInLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            emailTextField.topAnchor.constraint(equalTo: signInLabel.bottomAnchor, constant: 40),
            emailTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            emailTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
            
            passwordTextField.topAnchor.constraint(equalTo: emailTextField.bottomAnchor, constant: 20),
            passwordTextField.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            passwordTextField.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
            
            loginButton.topAnchor.constraint(equalTo: passwordTextField.bottomAnchor, constant: 20),
            loginButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            loginButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
            
            forgotPasswordButton.topAnchor.constraint(equalTo: loginButton.bottomAnchor, constant: 8),
            forgotPasswordButton.trailingAnchor.constraint(equalTo: loginButton.trailingAnchor),
            
            createAccountLabel.topAnchor.constraint(equalTo: forgotPasswordButton.bottomAnchor, constant: 30),
            createAccountLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            
            createAccountButton.topAnchor.constraint(equalTo: createAccountLabel.bottomAnchor, constant: 10),
            createAccountButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: padding),
            createAccountButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -padding),
        ])
    }

    private func setupBindings() {
        let emailIsValid = emailTextField.textPublisher
            .map { [weak self] in self?.isValidEmail($0 ?? "") ?? false }
        
        let passwordIsValid = passwordTextField.textPublisher
            .map { ($0?.count ?? 0) >= 6 }
        
        Publishers.CombineLatest(emailIsValid, passwordIsValid)
            .map { $0 && $1 }
            .assign(to: \.isEnabled, on: loginButton)
            .store(in: &cancellables)
    }

    // MARK: - Action Methods
    @objc private func handleLogin() {
        guard let email = emailTextField.text, let password = passwordTextField.text else { return }
        
        // Wrapping the async task inside Task to avoid non-async context error
        Task {
            do {
                let _ = try await Auth.auth().signIn(withEmail: email, password: password)
                navigateToHomePage()
            } catch {
                showAlert(title: "Login Error", message: error.localizedDescription)
            }
        }
    }
    
    @objc private func handleForgotPassword() {
        let alertController = UIAlertController(
            title: "Forgot Password",
            message: "Enter your email address to receive password reset instructions.",
            preferredStyle: .alert
        )
        alertController.addTextField { $0.placeholder = "Email" }
        alertController.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alertController.addAction(UIAlertAction(title: "Send", style: .default) { [weak self] _ in
            guard let email = alertController.textFields?.first?.text, !email.isEmpty else { return }
            
            // Wrapping the async task inside Task
            Task {
                do {
                    try await Auth.auth().sendPasswordReset(withEmail: email)
                    self?.showAlert(title: "Success", message: "Password reset email sent.")
                } catch {
                    self?.showAlert(title: "Error", message: error.localizedDescription)
                }
            }
        })
        present(alertController, animated: true)
    }
    
    @objc private func handleCreateAccount() {
        print("Create account button tapped")
        let signUpVC = SignUpViewController()
        navigationController?.pushViewController(signUpVC, animated: true)
    }

    // MARK: - Helper Methods
    private func navigateToHomePage(alertTitle: String? = nil, alertMessage: String? = nil) {
        if let sceneDelegate = UIApplication.shared.connectedScenes.first?.delegate as? SceneDelegate {
            sceneDelegate.checkAuthenticationStatus(alertTitle: alertTitle, alertMessage: alertMessage)
        }
    }
    
    private func isValidEmail(_ email: String) -> Bool {
        let emailRegEx = "[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,64}"
        return NSPredicate(format: "SELF MATCHES %@", emailRegEx).evaluate(with: email)
    }
}


// MARK: - Extensions

extension UITextField {
    var textPublisher: AnyPublisher<String?, Never> {
        NotificationCenter.default
            .publisher(for: UITextField.textDidChangeNotification, object: self)
            .map { ($0.object as? UITextField)?.text }
            .eraseToAnyPublisher()
    }
}

extension UIView {
    func pinToSuperview() {
        guard let superview = superview else { return }
        translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            topAnchor.constraint(equalTo: superview.topAnchor),
            leadingAnchor.constraint(equalTo: superview.leadingAnchor),
            trailingAnchor.constraint(equalTo: superview.trailingAnchor),
            bottomAnchor.constraint(equalTo: superview.bottomAnchor)
        ])
    }
}

#if DEBUG
import SwiftUI

struct LoginViewController_Previews: PreviewProvider {
    static var previews: some View {
        LoginViewController().toPreview()
    }
}
#endif
