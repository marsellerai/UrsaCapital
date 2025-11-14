import UIKit
import AVKit
import Photos

class MessageCell: UICollectionViewCell, UIGestureRecognizerDelegate {
    static let identifier = String(describing: MessageCell.self)
    
    enum Metrics {
        static let extraTop: CGFloat = 20
        static let normalTop: CGFloat = 1
        static let horizontalInset: CGFloat = 60
    }
   
    // MARK: - Properties
    let nameLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .headline)
        label.translatesAutoresizingMaskIntoConstraints = false
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    let messageLabel: UILabel = {
        let label = UILabel()
        label.numberOfLines = 0
        label.translatesAutoresizingMaskIntoConstraints = false
        label.layer.masksToBounds = true
        label.font = UIFont.preferredFont(forTextStyle: .body)
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    let bubbleBackgroundView: UIView = {
        let view = UIView()
        view.translatesAutoresizingMaskIntoConstraints = false
        view.layer.cornerRadius = 19
        view.layer.masksToBounds = true
        return view
    }()
    
    let timestampLabel: UILabel = {
        let label = UILabel()
        label.font = UIFont.preferredFont(forTextStyle: .footnote)
        label.textColor = .lightGray
        label.translatesAutoresizingMaskIntoConstraints = false
        label.isHidden = true
        label.alpha = 0.0
        label.adjustsFontForContentSizeCategory = true
        return label
    }()
    
    var hasExtraTopSpacing: Bool = false {
        didSet {
            updateExtraSpacing()
        }
    }
    
    var messageLabelTopToContainerConstraint: NSLayoutConstraint!
    var leadingConstraint: NSLayoutConstraint?
    var trailingConstraint: NSLayoutConstraint?
    var maximumWidthConstraint: NSLayoutConstraint!
    var bubbleTopConstraint: NSLayoutConstraint?
    var bubbleBottomConstraint: NSLayoutConstraint?
    var profileListenerUid: String?
    weak var delegate: MessageCellDelegate?
    var isCurrentUser: Bool = false
    var isAnimating: Bool = false
    var lastDirection: CGFloat = 0
    
    // MARK: - Initializer
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    // MARK: - Setup Methods
    private func setupView() {
        backgroundColor = .clear
        
        contentView.addSubview(timestampLabel)
        contentView.sendSubviewToBack(timestampLabel)
        contentView.addSubview(bubbleBackgroundView)
        
        bubbleBackgroundView.addSubview(messageLabel)
        
        setupConstraints()
    }
    
    override func prepareForReuse() {
        super.prepareForReuse()
        resetConstraints()
        resetVisibilities()
        updateExtraSpacing()
        resetDelegatesProperties()
    }
    
    func configure(
        isCurrentUser: Bool,
        hasExtraTopSpacing: Bool,
        isLastMessage: Bool,
        isAnimating: Bool = false,
        lastDirection: CGFloat = 0,
    ) {
        self.isCurrentUser = isCurrentUser
        self.hasExtraTopSpacing = hasExtraTopSpacing
        self.isAnimating = isAnimating
        self.lastDirection = lastDirection
        updateExtraSpacing()

        if isCurrentUser {
            bubbleBackgroundView.backgroundColor = UIColor(hex: "#33374D").withAlphaComponent(0.8)
                bubbleBackgroundView.layer.borderWidth = 0
                bubbleBackgroundView.layer.borderColor = nil
            } else {
                bubbleBackgroundView.backgroundColor = .systemGray3.withAlphaComponent(0.2)
                bubbleBackgroundView.layer.borderWidth = 0.5
                bubbleBackgroundView.layer.borderColor = UIColor.systemGray2.cgColor
            }
        
        setBubbleConstraints(isCurrentUser: isCurrentUser)
    }
}
