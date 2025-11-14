import UIKit
import Firebase

@MainActor
class MainPageViewController: UIViewController {
    
    // MARK: - UI Elements
    
    /// A label that greets the user.
    private let greetingLabel: UILabel = {
        let label = UILabel()
        label.text = "Hello, Guest!" // Default text until user details are fetched
        label.font = UIFont.systemFont(ofSize: 28, weight: .bold)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// A sub-greeting or motivational message.
    private let subGreetingLabel: UILabel = {
        let label = UILabel()
        label.text = "Ready to enhance your trading skills?"
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// A divider view used for separating UI elements.
    private let dividerView: UIView = {
        let view = UIView()
        view.backgroundColor = .systemGray4
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    /// A label to display the progress title.
    private let progressTitleLabel: UILabel = {
        let label = UILabel()
        label.text = "Your progress:"
        label.font = UIFont.systemFont(ofSize: 20, weight: .medium)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    /// A circular progress view to display the user's lesson progress.
    private let progressView: NeumorphicCircularProgressView = {
        let view = NeumorphicCircularProgressView()
        view.progress = 0.0 // Initial progress value
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Lifecycle Methods
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchAndDisplayUserDetails()
        fetchAndCalculateProgress()
        setupProgressListener()
    }
    
    // MARK: - UI Setup
    
    private func setupUI() {
        view.addSubview(greetingLabel)
        view.addSubview(subGreetingLabel)
        view.addSubview(dividerView)
        view.addSubview(progressTitleLabel)
        view.addSubview(progressView)
        
        setupConstraints()
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // Greeting Label at the top.
            greetingLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 20),
            greetingLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            greetingLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Sub-Greeting Label below greetingLabel.
            subGreetingLabel.topAnchor.constraint(equalTo: greetingLabel.bottomAnchor, constant: 8),
            subGreetingLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            subGreetingLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Divider View below userTypeLabel.
            dividerView.topAnchor.constraint(equalTo: subGreetingLabel.bottomAnchor, constant: 16),
            dividerView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            dividerView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            dividerView.heightAnchor.constraint(equalToConstant: 1),
            
            // Progress Title Label below dividerView.
            progressTitleLabel.topAnchor.constraint(equalTo: dividerView.bottomAnchor, constant: 16),
            progressTitleLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            progressTitleLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            
            // Progress View below progressTitleLabel.
            progressView.topAnchor.constraint(equalTo: progressTitleLabel.bottomAnchor, constant: 16),
            progressView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            progressView.widthAnchor.constraint(equalToConstant: 250),
            progressView.heightAnchor.constraint(equalToConstant: 250)
        ])
    }
    
    // MARK: - User Data Fetching
    
    /// Fetches the current user's details and updates the greeting and user type labels.
    private func fetchAndDisplayUserDetails() {
        guard let currentUser = Auth.auth().currentUser else {
            greetingLabel.text = "Hello, Guest!"
            return
        }
        
        let userId = currentUser.uid
        
        UserProfileManager.shared.synchronizeUserProfile(uid: userId) { [weak self] error in
            guard let self = self else { return }
            
            DispatchQueue.main.async {
                if let error = error {
                    print("Failed to sync user profile: \(error.localizedDescription)")
                }
                
                if let userDetails = UserProfileManager.shared.fetchUserProfileFromCore(uid: userId) {
                    let firstName = userDetails.name ?? "User"
                    self.greetingLabel.text = "Hello, \(firstName)!"
                } else {
                    self.greetingLabel.text = "Hello, User!"
                    self.showAlert(title: "Error", message: "Could not load user details.")
                }
            }
        }
    }
    
    // MARK: - Progress Handling
    
    /// Sets up a real-time listener to update the lesson progress.
    private func setupProgressListener() {
        guard let currentUser = Auth.auth().currentUser else { return }
        let userId = currentUser.uid
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(userId)
        
        userRef.addSnapshotListener { [weak self] (documentSnapshot, error) in
            guard let self = self, let document = documentSnapshot else {
                print("Error fetching lesson progress: \(String(describing: error))")
                return
            }
            
            if let completedLessons = document.data()?["completedLessons"] as? [String: Bool] {
                let totalLessons = lessonSectionsData.reduce(0) { $0 + $1.lessons.count }
                let completedCount = completedLessons.filter { $0.value }.count
                let progress = Double(completedCount) / Double(totalLessons)
                DispatchQueue.main.async {
                    self.updateProgress(progress)
                }
            }
        }
    }
    
    /// Asynchronously calculates the progress and updates the progress view.
    private func fetchAndCalculateProgress() {
        Task {
            let progress = await calculateProgress()
            updateProgress(progress)
        }
    }
    
    private func calculateProgress() async -> Double {
        do {
            return try await fetchProgressFromDatabase()
        } catch {
            print("Error fetching lesson data: \(error)")
            return 0.0
        }
    }
    
    /// Fetches progress data from the database.
    private func fetchProgressFromDatabase() async throws -> Double {
        guard let currentUser = Auth.auth().currentUser else { return 0.0 }
        let userId = currentUser.uid
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(userId)
        
        let document = try await userRef.getDocument()
        if let completedLessons = document.data()?["completedLessons"] as? [String: Bool] {
            let totalLessons = lessonSectionsData.reduce(0) { $0 + $1.lessons.count }
            let completedCount = completedLessons.filter { $0.value }.count
            return Double(completedCount) / Double(totalLessons)
        } else {
            return 0.0
        }
    }
    
    /// Animates and updates the progress view.
    private func updateProgress(_ value: Double) {
        progressView.progress = value
        UIView.animate(withDuration: 0.3, animations: {
            self.progressView.transform = CGAffineTransform(scaleX: 1.1, y: 1.1)
        }) { _ in
            UIView.animate(withDuration: 0.2) {
                self.progressView.transform = .identity
            }
        }
    }
}
