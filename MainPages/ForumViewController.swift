import UIKit
import FirebaseAuth
import FirebaseFirestore

class ForumViewController: UIViewController, UIGestureRecognizerDelegate {
    private let margin: CGFloat = 20.0
    private let spacing: CGFloat = 20.0
    private var userType: String?

    private let countrySegmentedControl: UISegmentedControl = {
        let segmentedControl = UISegmentedControl(items: [
            NSLocalizedString("country.usa", comment: "USA country option"),
            NSLocalizedString("country.kazakhstan", comment: "Kazakhstan country option"),
            NSLocalizedString("country.russia", comment: "Russia country option"),
            NSLocalizedString("country.other", comment: "Other country option")
        ])
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.accessibilityLabel = NSLocalizedString("select.country", comment: "Label for country selector")
        return segmentedControl
    }()
    
    private let categorySegmentedControl: UISegmentedControl = {
        let segmentedControl = UISegmentedControl(items: [
            NSLocalizedString("category.stocks", comment: "Stocks category"),
            NSLocalizedString("category.options", comment: "Options category"),
            NSLocalizedString("category.futures", comment: "Futures category"),
            NSLocalizedString("category.other", comment: "Other category")
        ])
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.accessibilityLabel = NSLocalizedString("select.category", comment: "Label for category selector")
        return segmentedControl
    }()
    
    private lazy var chatWithSpecialistSegmentedControl: UISegmentedControl = {
        let segmentedControl = UISegmentedControl(items: [
            NSLocalizedString("chat.general", comment: "General chat option"),
            NSLocalizedString("chat.specialist", comment: "Chat with specialist option")
        ])
        segmentedControl.selectedSegmentIndex = 0
        segmentedControl.addTarget(self, action: #selector(handleChatWithSpecialistSegmentChange), for: .valueChanged)
        segmentedControl.translatesAutoresizingMaskIntoConstraints = false
        segmentedControl.accessibilityLabel = NSLocalizedString("select.chatType", comment: "Label for chat type selector")
        return segmentedControl
    }()
    
    private lazy var enterRoomButton: UIButton = {
        let button = UIButton(type: .system)
        button.setTitle(NSLocalizedString("button.enterRoom", comment: "Enter Room button title"), for: .normal)
        button.addTarget(self, action: #selector(enterRoomTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.configuration = .glass()
        return button
    }()
    
    private lazy var privateChatButton: UIButton = {
        let button = UIButton()
        button.setTitle(NSLocalizedString("button.privateChat", comment: "Private Chat button title"), for: .normal)
        button.addTarget(self, action: #selector(privateChatTapped), for: .touchUpInside)
        button.translatesAutoresizingMaskIntoConstraints = false
        button.configuration = .glass()
        button.isHidden = true
        return button
    }()
    

//    let hapticGenerator = UIImpactFeedbackGenerator(style: .light)

    init() {
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        fetchUserType()
        setupUI()
    }
    
    private func fetchUserType() {
        guard let userId = Auth.auth().currentUser?.uid else {
            print("Fetch userType failed: no userId")
            DispatchQueue.main.async { [weak self] in
                self?.showAlert(title: NSLocalizedString("error.title", comment: "Error alert title"), message: NSLocalizedString("error.notLoggedIn", comment: "User not logged in message"))
            }
            return
        }

        UserProfileManager.shared.fetchUserType(uid: userId) { [weak self] userType in
            guard let self = self else { return }
            
            if let userType = userType {
                self.userType = userType
                DispatchQueue.main.async {
                    self.updateUIForUserType()
                }
            } else {
                print("Failed to fetch userType")
                DispatchQueue.main.async {
                    self.showAlert(title: NSLocalizedString("error.title", comment: "Error alert title"), message: NSLocalizedString("error.fetchUserType", comment: "Failed to fetch user type message"))
                }
            }
        }
    }

    private func updateUIForUserType() {
        guard let userType = userType else {
            showAlert(title: NSLocalizedString("error.title", comment: "Error alert title"), message: NSLocalizedString("error.userTypeUndetermined", comment: "Unable to determine user type message"))
            return
        }

        privateChatButton.isHidden = userType != "specialist"
    }
    
    private func setupUI() {
        view.addSubview(countrySegmentedControl)
        view.addSubview(categorySegmentedControl)
        view.addSubview(chatWithSpecialistSegmentedControl)
        view.addSubview(enterRoomButton)
        view.addSubview(privateChatButton)
        
        NSLayoutConstraint.activate([
            countrySegmentedControl.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: margin),
            countrySegmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            countrySegmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),
            
            categorySegmentedControl.topAnchor.constraint(equalTo: countrySegmentedControl.bottomAnchor, constant: spacing),
            categorySegmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            categorySegmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),
            
            chatWithSpecialistSegmentedControl.topAnchor.constraint(equalTo: categorySegmentedControl.bottomAnchor, constant: spacing),
            chatWithSpecialistSegmentedControl.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            chatWithSpecialistSegmentedControl.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),
            
            enterRoomButton.topAnchor.constraint(equalTo: chatWithSpecialistSegmentedControl.bottomAnchor, constant: spacing),
            enterRoomButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            enterRoomButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),
            enterRoomButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            enterRoomButton.heightAnchor.constraint(equalToConstant: 50),
            
            privateChatButton.topAnchor.constraint(equalTo: enterRoomButton.bottomAnchor, constant: spacing),
            privateChatButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: margin),
            privateChatButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -margin),
            privateChatButton.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            privateChatButton.heightAnchor.constraint(equalToConstant: 50),
        ])
    }
    
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith otherGestureRecognizer: UIGestureRecognizer) -> Bool {
        return true
    }
    @objc private func handleChatWithSpecialistSegmentChange() {
        let isChatWithSpecialist = chatWithSpecialistSegmentedControl.selectedSegmentIndex == 1
        countrySegmentedControl.isEnabled = !isChatWithSpecialist
        categorySegmentedControl.isEnabled = !isChatWithSpecialist
    }
    
    @objc private func enterRoomTapped() {
        guard let userType = userType else {
            showAlert(title: NSLocalizedString("error.title", comment: "Error alert title"), message: NSLocalizedString("error.userTypeUndetermined", comment: "User type not determined yet message"))
            return
        }
        guard let nav = navigationController else {
            print("No navigationController for push")
            return
        }

        let selectedCountryIndex = countrySegmentedControl.selectedSegmentIndex
        let selectedCategoryIndex = categorySegmentedControl.selectedSegmentIndex

        let selectedCountry = countrySegmentedControl.titleForSegment(at: selectedCountryIndex) ?? NSLocalizedString("unknown", comment: "Unknown value")
        let selectedCategory = categorySegmentedControl.titleForSegment(at: selectedCategoryIndex) ?? NSLocalizedString("unknown", comment: "Unknown value")

        let isChatWithSpecialist = chatWithSpecialistSegmentedControl.selectedSegmentIndex == 1

        if isChatWithSpecialist {
            if userType == "student" {
                UserProfileManager.shared.fetchSpecialistId { [weak self] specialistId in
                    guard let self = self else { return }
                    guard let specialistId = specialistId else {
                        DispatchQueue.main.async {
                            self.showAlert(title: NSLocalizedString("error.title", comment: "Error alert title"), message: NSLocalizedString("error.noSpecialist", comment: "No specialist found message"))
                        }
                        return
                    }
                    DispatchQueue.main.async {
                        let specialistChatVC = SpecialistChatViewController()
                        specialistChatVC.hidesBottomBarWhenPushed = true
                        specialistChatVC.specialistId = specialistId
                        specialistChatVC.userId = Auth.auth().currentUser?.uid
                        nav.pushViewController(specialistChatVC, animated: true)
                    }
                }
            } else if userType == "specialist" {
                let specialistChatVC = SpecialistChatViewController()
                specialistChatVC.hidesBottomBarWhenPushed = true
                specialistChatVC.specialistId = Auth.auth().currentUser?.uid
                specialistChatVC.userId = Auth.auth().currentUser?.uid
                nav.pushViewController(specialistChatVC, animated: true)
            } else {
                showAlert(title: NSLocalizedString("error.accessDenied", comment: "Access Denied title"), message: NSLocalizedString("error.onlySpecialistsStudents", comment: "Only specialists or students can enter this chat message"))
            }
        } else {
            let chatVC = ChatViewController()
            chatVC.hidesBottomBarWhenPushed = true
            chatVC.titleText = "\(selectedCountry) • \(selectedCategory)"
            chatVC.country = selectedCountry
            chatVC.category = selectedCategory
            chatVC.messageType = .general
            nav.pushViewController(chatVC, animated: true)
        }
    }

    @objc private func privateChatTapped() {
        guard let nav = navigationController else {
            print("No navigationController for push")
            return
        }
        let privateChatVC = PrivateChatViewController()
        privateChatVC.hidesBottomBarWhenPushed = true
        nav.pushViewController(privateChatVC, animated: true)
    }
}
