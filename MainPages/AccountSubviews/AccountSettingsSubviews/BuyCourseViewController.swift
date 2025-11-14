import UIKit
import StoreKit

class BuyCourseViewController: UIViewController {
    private let titleLabel = UILabel()
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private var purchaseCards: [PurchaseCard] = []

    /// Called after the controller's view is loaded into memory.
    /// Sets up the user interface and initializes the purchase cards.
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupPurchaseCards()
        
        NotificationCenter.default.addObserver(self, selector: #selector(refreshPurchaseCards), name: NSNotification.Name("PurchaseCompleted"), object: nil)
    }

    /// Configures the user interface elements, including the title label, scroll view, and content view.
    private func setupUI() {
        view.backgroundColor = UIColor.systemBackground
        
        titleLabel.text = "Buy Course"
        titleLabel.font = UIFont.boldSystemFont(ofSize: 32)
        titleLabel.textAlignment = .center
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        contentView.translatesAutoresizingMaskIntoConstraints = false
        
        scrollView.addSubview(contentView)
        view.addSubview(scrollView)
        contentView.addSubview(titleLabel)

        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            titleLabel.centerXAnchor.constraint(equalTo: contentView.centerXAnchor),
        ])
    }
    
    /// Initializes and lays out the purchase cards in the scroll view's content view.
    private func setupPurchaseCards() {
        self.purchaseCards = PurchaseCardData.getPurchaseCards()
        
        var lastView: UIView? = titleLabel
        for purchaseCard in purchaseCards {
            let cardView = createCardView(for: purchaseCard)
            contentView.addSubview(cardView)
            cardView.translatesAutoresizingMaskIntoConstraints = false
            
            NSLayoutConstraint.activate([
                cardView.topAnchor.constraint(equalTo: lastView?.bottomAnchor ?? titleLabel.bottomAnchor, constant: 20),
                cardView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
                cardView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
                cardView.heightAnchor.constraint(equalToConstant: 150)
            ])
            
            lastView = cardView
        }

        if let lastView = lastView {
            lastView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20).isActive = true
        }
    }
    
    /// Refreshes the purchase cards by removing card subviews and re-adding them.
    @objc private func refreshPurchaseCards() {
        // Keep the titleLabel; remove other subviews (card views)
        for subview in contentView.subviews where subview !== titleLabel {
            subview.removeFromSuperview()
        }
        setupPurchaseCards()
    }
    
    /// Creates a view representing a purchase card.
    /// - Parameter purchaseCard: The `PurchaseCard` object containing information about the purchase option.
    /// - Returns: A UIView configured to display the purchase card's title, subtitle, description, and a purchase button.
    private func createCardView(for purchaseCard: PurchaseCard) -> UIView {
        let cardView = UIView()
        cardView.layer.cornerRadius = 12
        cardView.backgroundColor = UIColor.systemGray6
        
        let titleLabel = UILabel()
        titleLabel.text = purchaseCard.title
        titleLabel.font = UIFont.systemFont(ofSize: 20, weight: .bold)
        
        let subTitleLabel = UILabel()
        subTitleLabel.text = purchaseCard.subTitle
        subTitleLabel.font = UIFont.systemFont(ofSize: 16, weight: .medium)
        
        let descriptionLabel = UILabel()
        descriptionLabel.text = purchaseCard.description
        descriptionLabel.font = UIFont.systemFont(ofSize: 14)
        descriptionLabel.numberOfLines = 0
        
        let button = UIButton(type: .system)
        button.setTitle(purchaseCard.isPurchased ? "Purchased" : "Buy Now", for: .normal)
        button.isEnabled = !purchaseCard.isPurchased
        button.addTarget(self, action: #selector(handlePurchaseButtonTapped(_:)), for: .touchUpInside)
        button.accessibilityLabel = purchaseCard.title
        
        let stackView = UIStackView(arrangedSubviews: [titleLabel, subTitleLabel, descriptionLabel, button])
        stackView.axis = .vertical
        stackView.spacing = 8
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        cardView.addSubview(stackView)
        
        NSLayoutConstraint.activate([
            stackView.topAnchor.constraint(equalTo: cardView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: cardView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: cardView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: cardView.bottomAnchor, constant: -20)
        ])
        
        return cardView
    }
    
    /// Handles the purchase button tap event.
    /// Initiates the purchase process for the selected course.
    /// - Parameter sender: The button that was tapped.
    @objc private func handlePurchaseButtonTapped(_ sender: UIButton) {
        guard let purchaseCardTitle = sender.accessibilityLabel else {
            print("No accessibility label found for button.")
            return
        }

        if let purchaseCard = purchaseCards.first(where: { $0.title == purchaseCardTitle }) {
            if let product = PurchaseManager.shared.product(forIdentifier: purchaseCard.productIdentifier) {
                // StoreKit 2's Product uses `displayName` instead of `localizedTitle`
                print("Attempting to purchase: \(product.displayName)")
                PurchaseManager.shared.buyProduct(product)
            } else {
                print("Product not found for identifier: \(purchaseCard.productIdentifier)")
            }
        }
    }
}
