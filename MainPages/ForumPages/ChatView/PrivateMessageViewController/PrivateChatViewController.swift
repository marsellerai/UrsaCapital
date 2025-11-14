import UIKit
import Firebase
import Combine

class PrivateChatViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private var tableView: UITableView!
    private var usersWithMessages: [(user: User, lastMessage: String, lastMessageTimestamp: Date)] = []
    private var cancellables = Set<AnyCancellable>()
    private var messagesListener: ListenerRegistration?

    private let messagesSubject = PassthroughSubject<[(User, String, Date)], Never>()

    private var usersWithMessagesPublisher: AnyPublisher<[(User, String, Date)], Never> {
        messagesSubject.eraseToAnyPublisher()
    }

    init() {
        super.init(nibName: nil, bundle: nil)
    }
    
    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        view.backgroundColor = .systemBackground
        title = "Private Chat"
        
        setupTableView()
        bindToDataStream()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        attachRealtimeListener()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        detachRealtimeListener()
    }
    
    private func setupTableView() {
        tableView = UITableView(frame: .zero, style: .plain)
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.delegate = self
        tableView.dataSource = self
        tableView.register(UserCell.self, forCellReuseIdentifier: "UserCell")
        view.addSubview(tableView)
        
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func bindToDataStream() {
        usersWithMessagesPublisher
            .receive(on: DispatchQueue.main)
            .sink { [weak self] usersWithMessages in
                guard let self = self else { return }
                self.usersWithMessages = usersWithMessages
                self.tableView.reloadData()
            }
            .store(in: &cancellables)
    }

    private func attachRealtimeListener() {
        if messagesListener != nil {
            return
        }

        let db = Firestore.firestore()
        guard let specialistId = Auth.auth().currentUser?.uid else {
            print("Specialist ID not found")
            return
        }

        messagesListener = db.collection("messages")
            .whereField("messageType", isEqualTo: "privateMessage")
            .addSnapshotListener { [weak self] snapshot, error in
                guard let self = self else { return }

                if let error = error {
                    self.showAlert(title: "Error", message: "Failed to fetch messages: \(error.localizedDescription)")
                    return
                }

                guard let documents = snapshot?.documents else { return }

                var userMessages: [String: (user: User, lastMessage: String, lastMessageTimestamp: Date)] = [:]
                var processedUserIds: Set<String> = []

                let dispatchGroup = DispatchGroup()

                for document in documents {
                    let data = document.data()

                    guard let senderId = data["senderId"] as? String,
                          let receiverId = data["receiverId"] as? String,
                          let text = data["text"] as? String,
                          let timestamp = data["timestamp"] as? Timestamp else {
                        continue
                    }

                    let messageDate = timestamp.dateValue()
                    let otherUserId: String
                    if senderId == specialistId {
                        otherUserId = receiverId
                    } else if receiverId == specialistId {
                        otherUserId = senderId
                    } else {
                        continue
                    }

                    processedUserIds.insert(otherUserId)

                    if let existingUserMessage = userMessages[otherUserId] {
                        if existingUserMessage.lastMessageTimestamp < messageDate {
                            userMessages[otherUserId]?.lastMessage = text
                            userMessages[otherUserId]?.lastMessageTimestamp = messageDate
                        }
                    } else {
                        dispatchGroup.enter()
                        UserProfileManager.shared.fetchUserProfile(uid: otherUserId) { [weak self] user, error in
                            guard self != nil else {
                                dispatchGroup.leave()
                                return
                            }
                            if let error = error {
                                print("Failed to fetch user profile for \(otherUserId): \(error.localizedDescription)")
                                dispatchGroup.leave()
                                return
                            }
                            if let user = user {
                                userMessages[otherUserId] = (user: user, lastMessage: text, lastMessageTimestamp: messageDate)
                            } else {
                                print("No user profile found for \(otherUserId)")
                            }
                            dispatchGroup.leave()
                        }
                    }
                }

                dispatchGroup.notify(queue: .main) {
                    let updatedMessages = Array(userMessages.values)
                    self.messagesSubject.send(updatedMessages)
                }
            }
    }

    private func detachRealtimeListener() {
        messagesListener?.remove()
        messagesListener = nil
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return usersWithMessages.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "UserCell", for: indexPath) as! UserCell
        let userWithMessage = usersWithMessages[indexPath.row]
        
        let userId = userWithMessage.user.uid ?? ""
        let userColor = generateColor(for: userId)

        cell.configure(with: userWithMessage.user, lastMessage: userWithMessage.lastMessage, timestamp: userWithMessage.lastMessageTimestamp, color: userColor)
        return cell
    }

    private func generateColor(for uid: String) -> UIColor {
        let hash = uid.hash
        var red = CGFloat((hash & 0xFF0000) >> 16) / 255.0
        var green = CGFloat((hash & 0x00FF00) >> 8) / 255.0
        var blue = CGFloat(hash & 0x0000FF) / 255.0

        let minComponent: CGFloat = 0.2
        let maxComponent: CGFloat = 0.8

        red = max(minComponent, min(red, maxComponent))
        green = max(minComponent, min(green, maxComponent))
        blue = max(minComponent, min(blue, maxComponent))

        return UIColor(red: red, green: green, blue: blue, alpha: 1.0)
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        
        let selectedUser = usersWithMessages[indexPath.row].user
        
        let specialistChatVC = SpecialistChatViewController()
        specialistChatVC.specialistId = Auth.auth().currentUser?.uid
        specialistChatVC.userId = selectedUser.uid
        
        navigationController?.pushViewController(specialistChatVC, animated: true)
    }
}

class UserCell: UITableViewCell {
    private let avatarView: UIView = {
        let view = UIView()
        view.layer.cornerRadius = 20
        view.layer.masksToBounds = true
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    private let initialsLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 24, weight: .regular)
        label.textColor = .white
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 16, weight: .bold)
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let lastMessageLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 14)
        label.textColor = .gray
        label.numberOfLines = 1
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    private let timestampLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.systemFont(ofSize: 12)
        label.textColor = .gray
        label.textAlignment = .right
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        setupUI()
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    private func setupUI() {
        contentView.addSubview(avatarView)
        avatarView.addSubview(initialsLabel)
        contentView.addSubview(nameLabel)
        contentView.addSubview(lastMessageLabel)
        contentView.addSubview(timestampLabel)

        NSLayoutConstraint.activate([
            avatarView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 15),
            avatarView.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            avatarView.widthAnchor.constraint(equalToConstant: 40),
            avatarView.heightAnchor.constraint(equalToConstant: 40),

            initialsLabel.centerXAnchor.constraint(equalTo: avatarView.centerXAnchor),
            initialsLabel.centerYAnchor.constraint(equalTo: avatarView.centerYAnchor),

            timestampLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            timestampLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -15),
            timestampLabel.widthAnchor.constraint(equalToConstant: 80),

            nameLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            nameLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 10),
            nameLabel.trailingAnchor.constraint(equalTo: timestampLabel.leadingAnchor, constant: -10),

            lastMessageLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 5),
            lastMessageLabel.leadingAnchor.constraint(equalTo: avatarView.trailingAnchor, constant: 10),
            lastMessageLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -15),
            lastMessageLabel.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -10)
        ])
    }
    
    func configure(with user: User, lastMessage: String, timestamp: Date, color: UIColor) {
        nameLabel.text = "\(user.name ?? "") \(user.lastName ?? "")"
        lastMessageLabel.text = lastMessage

        let dateFormatter = DateFormatter()
        dateFormatter.timeStyle = .short
        timestampLabel.text = dateFormatter.string(from: timestamp)

        let initials = "\(user.name?.first?.uppercased() ?? "")\(user.lastName?.first?.uppercased() ?? "")"
        initialsLabel.text = initials

        avatarView.backgroundColor = color
    }
}
