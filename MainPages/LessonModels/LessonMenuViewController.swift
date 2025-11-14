import UIKit
import Firebase

protocol LessonMenuDelegate: AnyObject {
    func didSelectLesson(_ lesson: Lesson)
}

@MainActor
class LessonMenuViewController: UIViewController, UITableViewDelegate, UITableViewDataSource {

    // MARK: - Properties

    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private var lessonSections: [LessonSection] = lessonSectionsData
    weak var delegate: LessonMenuDelegate?
    
    private var menuBackground: UIVisualEffectView = {
        let glassEffect = UIGlassEffect(style: .clear)
            let view = UIVisualEffectView(effect: glassEffect)
            view.translatesAutoresizingMaskIntoConstraints = false
            view.layer.cornerRadius = 20
            view.layer.cornerCurve = .continuous
            view.clipsToBounds = true
            return view
        }()
    
    private let containerView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private var completedLessons: Set<String> = []
    private var userStatus: String = "Active"
    
    // MARK: - Lifecycle Methods

    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        fetchUserStatusAndCompletedLessons()
        setupFirestoreListener()
    }
   
    // MARK: - UI Setup
    
    private func setupUI() {
        setupBackgroundView()
        setupContainerView()
        setupTableView()
    }
    
    private func setupBackgroundView() {
        view.addSubview(menuBackground)
        NSLayoutConstraint.activate([
            menuBackground.topAnchor.constraint(equalTo: view.topAnchor),
            menuBackground.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            menuBackground.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            menuBackground.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func setupContainerView() {
        menuBackground.contentView.addSubview(containerView)
        NSLayoutConstraint.activate([
            containerView.topAnchor.constraint(equalTo: menuBackground.contentView.topAnchor),
            containerView.leadingAnchor.constraint(equalTo: menuBackground.contentView.leadingAnchor),
            containerView.trailingAnchor.constraint(equalTo: menuBackground.contentView.trailingAnchor),
            containerView.bottomAnchor.constraint(equalTo: menuBackground.contentView.bottomAnchor)
        ])
    }
    
    private func setupTableView() {
        tableView.delegate = self
        tableView.dataSource = self
        tableView.backgroundColor = .clear
        tableView.translatesAutoresizingMaskIntoConstraints = false
        containerView.addSubview(tableView)
        tableView.register(UITableViewCell.self, forCellReuseIdentifier: "LessonCell")
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: containerView.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor)
        ])
    }
    
    // MARK: - Data Fetching
    
    private func fetchUserStatusAndCompletedLessons() {
        Task {
            do {
                try await fetchUserStatus()
                try await fetchCompletedLessons()
                tableView.reloadData()
            } catch {
                handleError(error, message: "Error fetching user data")
                showAlert(title: "Error", message: "Unable to fetch your data. Please try again.")
            }
        }
    }
    
    private func fetchUserStatus() async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(userId)
        let document = try await userRef.getDocument()
        
        if let status = document.data()?["userStatus"] as? String {
            userStatus = status
        }
    }
    
    private func fetchCompletedLessons() async throws {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(userId)
        let document = try await userRef.getDocument()
        
        if let completedLessonsData = document.data()?["completedLessons"] as? [String: Bool] {
            completedLessons = Set(completedLessonsData.filter { $0.value }.map { $0.key })
        }
    }
    
    private func setupFirestoreListener() {
        guard let userId = Auth.auth().currentUser?.uid else { return }
        let db = Firestore.firestore()
        let userRef = db.collection("users").document(userId)
        
        userRef.addSnapshotListener { [weak self] (documentSnapshot, error) in
            guard let self = self, let document = documentSnapshot else {
                self?.handleError(error, message: "Error fetching real-time updates for completed lessons")
                return
            }
            
            if let completedLessonsData = document.data()?["completedLessons"] as? [String: Bool] {
                self.completedLessons = Set(completedLessonsData.filter { $0.value }.map { $0.key })
                self.tableView.reloadData()
            }
        }
    }
    
    // MARK: - Error Handling
    
    private func handleError(_ error: Error?, message: String) {
        print("\(message): \(String(describing: error))")
    }
    
    // MARK: - UITableViewDataSource
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return lessonSections.count
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return lessonSections[section].lessons.count
    }
    
    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        return lessonSections[section].title
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "LessonCell", for: indexPath)
        let lesson = lessonSections[indexPath.section].lessons[indexPath.row]
        
        configureCell(cell, with: lesson, at: indexPath)
        
        return cell
    }
    
    private func configureCell(_ cell: UITableViewCell, with lesson: Lesson, at indexPath: IndexPath) {
        cell.textLabel?.text = lesson.title
        cell.textLabel?.font = UIFont.preferredFont(forTextStyle: .caption1)
        
        let symbolConfig = UIImage.SymbolConfiguration(textStyle: .caption1)
        let bookIcon = UIImage(systemName: "book.fill", withConfiguration: symbolConfig)
        cell.imageView?.image = bookIcon
        cell.imageView?.tintColor = .accent
        
        if shouldEnableLesson(lesson, at: indexPath) {
            cell.isUserInteractionEnabled = true
            cell.textLabel?.textColor = .accent
        } else {
            cell.isUserInteractionEnabled = true
            cell.textLabel?.textColor = .systemGray3
        }
    }
    
    private func shouldEnableLesson(_ lesson: Lesson, at indexPath: IndexPath) -> Bool {
        switch userStatus {
        case "Active":
            return indexPath.section == 0 && indexPath.row == 0
        case "basic":
            return !lesson.isAdvanced
        case "premium":
            return true
        default:
            return false
        }
    }
    
    // MARK: - UITableViewDelegate
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedLesson = lessonSections[indexPath.section].lessons[indexPath.row]
        
        if shouldEnableLesson(selectedLesson, at: indexPath) {
            delegate?.didSelectLesson(selectedLesson)
        } else {
            handleLessonSelection(lesson: selectedLesson)
        }
    }
    
    private func handleLessonSelection(lesson: Lesson) {
        let courseType = lesson.isAdvanced ? "Premium" : "Basic"
        showPurchaseAlert(for: courseType)
    }
    
    private func showPurchaseAlert(for courseType: String) {
        let message = courseType == "Premium" ? "You have to buy the Premium course to access this lesson." : "You have to buy the Basic course to access this lesson."
        let alert = UIAlertController(title: "Purchase Required", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default))
        
        present(alert, animated: true)
    }
}
