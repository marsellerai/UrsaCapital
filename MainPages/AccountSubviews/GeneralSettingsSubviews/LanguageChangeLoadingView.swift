import UIKit

/// A custom UIView that displays a loading indicator and a message
/// during language change operations, with a blurred background.
class LanguageChangeLoadingView: UIView {

    /// A UIVisualEffectView that provides a dark blur effect to the background.
    private let blurEffectView: UIVisualEffectView = {
        let blurEffect = UIBlurEffect(style: .dark)
        let blurEffectView = UIVisualEffectView(effect: blurEffect)
        blurEffectView.translatesAutoresizingMaskIntoConstraints = false
        return blurEffectView
    }()
    
    /// A UILabel that displays a message indicating that the language is being changed.
    private let messageLabel: UILabel = {
        let label = UILabel()
        label.translatesAutoresizingMaskIntoConstraints = false
        label.textColor = .white
        label.font = .systemFont(ofSize: 18, weight: .medium)
        label.textAlignment = .center
        label.text = NSLocalizedString("Changing language...", comment: "Message shown when the language is being changed")
        return label
    }()
    
    /// A UIActivityIndicatorView that provides a visual indication of an ongoing process.
    private let activityIndicator: UIActivityIndicatorView = {
        let activityIndicator = UIActivityIndicatorView(style: .large)
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.startAnimating()
        return activityIndicator
    }()
    
    /// Initializes a new `LanguageChangeLoadingView` with a specified frame.
    /// - Parameter frame: The frame rectangle for the view, measured in points.
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupUI()
    }
    
    /// Initializes a new `LanguageChangeLoadingView` from data in a given unarchiver.
    /// - Parameter coder: An unarchiver object.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupUI()
    }
    
    /// Configures the user interface by adding subviews and setting up constraints.
    /// This method adds the blur effect, message label, and activity indicator to the view,
    /// and sets up Auto Layout constraints to position them correctly.
    private func setupUI() {
        // Add the blur effect view, message label, and activity indicator to the view
        addSubview(blurEffectView)
        addSubview(messageLabel)
        addSubview(activityIndicator)
        
        // Activate constraints to ensure proper layout of the UI elements
        NSLayoutConstraint.activate([
            // The blur effect view covers the entire bounds of the view
            blurEffectView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurEffectView.trailingAnchor.constraint(equalTo: trailingAnchor),
            blurEffectView.topAnchor.constraint(equalTo: topAnchor),
            blurEffectView.bottomAnchor.constraint(equalTo: bottomAnchor),
            
            // The message label is centered horizontally and slightly above the center vertically
            messageLabel.centerXAnchor.constraint(equalTo: centerXAnchor),
            messageLabel.centerYAnchor.constraint(equalTo: centerYAnchor, constant: -30),
            
            // The activity indicator is centered horizontally and positioned below the message label
            activityIndicator.centerXAnchor.constraint(equalTo: centerXAnchor),
            activityIndicator.topAnchor.constraint(equalTo: messageLabel.bottomAnchor, constant: 20)
        ])
    }
    
    /// Displays the loading view by adding it to the specified view and animating its appearance.
    /// - Parameter view: The UIView in which the loading view should be displayed.
    func show(in view: UIView) {
        frame = view.bounds
        view.addSubview(self)
        alpha = 0
        UIView.animate(withDuration: 0.3) {
            self.alpha = 1
        }
    }
    
    /// Dismisses the loading view by animating its disappearance and removing it from its superview.
    func dismiss() {
        UIView.animate(withDuration: 0.3, animations: {
            self.alpha = 0
        }) { _ in
            self.removeFromSuperview()
        }
    }
}
