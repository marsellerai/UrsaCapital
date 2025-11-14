import UIKit
import Photos
import Firebase
import FirebaseFirestore
import FirebaseFirestoreSwift
import Combine

class BaseChatViewController: UIViewController, UIGestureRecognizerDelegate, MessageCellDelegate, UIImagePickerControllerDelegate, UITextFieldDelegate, UINavigationControllerDelegate, UICollectionViewDelegate, UITextViewDelegate, UICollectionViewDataSourcePrefetching {
    
    // MARK: - Properties
    var titleText: String?
    var country: String?
    var category: String?
    var snapshotListener: ListenerRegistration?
    let maxTextViewHeight: CGFloat = 150
    var lastContentOffset: CGFloat = 0
    var headerTimer: Timer?
    var specialistId: String?
    var userId: String?
    var messageType: Constants.MessageType = .general
    var lastDirection: CGFloat = 0
    var isAnimating = false
    var timestampPanGesture: UIPanGestureRecognizer!
    var attachmentProgress: [String: Double] = [:]
    var selectedAssetIds: [String] = []
    var pickedMedia: [PickedMedia] = []
    var previewContainer: UIView?
    var previewScroll: UIScrollView?
    var previewStack: UIStackView?
    let previewHeight: CGFloat = 160
    var barByAttachmentId: [String: UIProgressView] = [:]
    let cachingImageManager = PHCachingImageManager()
    let headerHideDelay: TimeInterval = 1.0
    let animationDuration: TimeInterval = 0.3
    var attachmentToMessageId: [String: String] = [:]
    var observedUserIds = Set<String>()
    var cancellables = Set<AnyCancellable>()
    var isInitialLoadComplete = false
    var textViewHeightConstraint: NSLayoutConstraint!
    var textViewTopWithPreviewConstraint: NSLayoutConstraint?
    var observations = NSMapTable<NSItemProvider, NSKeyValueObservation>.strongToWeakObjects()
    
    // MARK: - Minimal UIKit input (без контейнеров/эффектов)
    lazy var menuButton: UIButton = {
        let b = UIButton(type: .system)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.setImage(UIImage(systemName: "plus"), for: .normal)
        b.configuration = .clearGlass()
        b.showsMenuAsPrimaryAction = true
        return b
    }()

    lazy var sendButton: UIButton = {
        let b = UIButton(type: .system)
        b.translatesAutoresizingMaskIntoConstraints = false
        b.setImage(UIImage(systemName: "paperplane.fill"), for: .normal)
        b.addTarget(self, action: #selector(sendButtonTapped), for: .touchUpInside)
        b.configuration = .prominentGlass()
        b.alpha = 0
        b.isHidden = true
        return b
    }()

    lazy var textView: UITextView = {
        let tv = UITextView()
        tv.translatesAutoresizingMaskIntoConstraints = false
        tv.isScrollEnabled = false
        tv.backgroundColor = .clear
        tv.textContainerInset = UIEdgeInsets(top: 8, left: 10, bottom: 8, right: 8)
        tv.font = UIFont.preferredFont(forTextStyle: .body)
        tv.adjustsFontForContentSizeCategory = true
        tv.delegate = self
        tv.showsVerticalScrollIndicator = false
        return tv
    }()
    
    lazy var placeholderLabel: UILabel = {
        let label = UILabel()
        label.text = "Напишите сообщение..."
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.textColor = .placeholderText  // Серый для placeholder
        label.translatesAutoresizingMaskIntoConstraints = false
        return label
    }()
    
    lazy var glassEffectView: UIVisualEffectView = {
        let glassEffect = UIGlassEffect(style: .clear)
        glassEffect.isInteractive = true
        let effectView = UIVisualEffectView(effect: glassEffect)
        effectView.translatesAutoresizingMaskIntoConstraints = false
        effectView.cornerConfiguration = .capsule(maximumRadius: 20)
        effectView.layer.masksToBounds = true
        return effectView
    }()

    lazy var glassContainerView: UIVisualEffectView = {
        let containerEffect = UIGlassContainerEffect()
        containerEffect.spacing = 8
        let containerView = UIVisualEffectView(effect: containerEffect)
        containerView.translatesAutoresizingMaskIntoConstraints = false
//        containerView.alpha = 0
//        containerView.layer.masksToBounds = true
        return containerView
    }()
    
    let spinnerView: UIActivityIndicatorView = {
        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.translatesAutoresizingMaskIntoConstraints = false
        spinner.hidesWhenStopped = true
        return spinner
    }()
    
    lazy var verticalMenuStackView: UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.distribution = .fill
        stackView.spacing = 14
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        let icons = ["photo.artframe.circle", "camera.circle", "waveform.circle", "folder.circle", "circle.hexagongrid.circle"]
        let titles = ["Photos", "Camera", "Audio", "Files", "Stickers"]
        
        for (index, iconName) in icons.enumerated() {
            let button = UIButton(type: .system)
            
            var config = UIButton.Configuration.plain()
            let configuration = UIImage.SymbolConfiguration(pointSize: 30, weight: .thin)
            let image = UIImage(systemName: iconName)?.applyingSymbolConfiguration(configuration)
            let paletteConfiguration = UIImage.SymbolConfiguration(paletteColors: [.white, .systemCyan])
            let coloredImage = image?.applyingSymbolConfiguration(paletteConfiguration)
            config.image = coloredImage
            config.imagePlacement = .leading
            config.imagePadding = 8
            
            var container = AttributeContainer()
            container.font = UIFont.systemFont(ofSize: 16)
            config.attributedTitle = AttributedString(titles[index], attributes: container)
            
            config.titleAlignment = .leading
            
            button.configuration = config
            
            button.contentHorizontalAlignment = .left
            
            stackView.addArrangedSubview(button)
        }
        
        return stackView
    }()
    
    lazy var collectionView: UICollectionView = {
        let layout = createLayout()
        let cv = UICollectionView(frame: .zero, collectionViewLayout: layout)
        cv.translatesAutoresizingMaskIntoConstraints = false
        cv.register(MessageCell.self, forCellWithReuseIdentifier: "MessageCell")
        cv.delegate = self
        return cv
    }()
    
    lazy var trashButton: UIButton = {
        let button = UIButton(type: .system)
        let image = UIImage(systemName: "trash.circle.fill")?
            .withConfiguration(UIImage.SymbolConfiguration(pointSize: 25, weight: .thin))
            .withTintColor(.systemRed, renderingMode: .alwaysOriginal)
        button.setImage(image, for: .normal)
        button.translatesAutoresizingMaskIntoConstraints = false
        return button
    }()
    
    lazy var scrollToBottomButton: UIButton = {
        let button = UIButton(type: .system)
        let image = UIImage(systemName: "chevron.down")
        button.setImage(image, for: .normal)
        button.configuration = .prominentClearGlass()
        button.translatesAutoresizingMaskIntoConstraints = false
        button.addTarget(self, action: #selector(scrollToBottomTapped), for: .touchUpInside)
        return button
    }()
    
    lazy var backdrop: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        return view
    }()
    
    // MARK: - Lifecycle Methods
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupCollectionView()
        setupChat()
        configureUIComponents()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        adjustContentInsetForBackdrop()
        previewContainerHeght()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        
    }
    
    func setupChat() {
        title = titleText ?? (messageType == .general ? "General Chat" : "Private Chat")
    }
    
}

class ChatViewController: BaseChatViewController {
    override func setupChat() {
        messageType = .general
        title = titleText ?? "General Chat"
        super.setupChat()
    }
}

class SpecialistChatViewController: BaseChatViewController {
    override func setupChat() {
        messageType = .privateMessage
        title = titleText ?? "Private Chat"
        super.setupChat()
    }
}
