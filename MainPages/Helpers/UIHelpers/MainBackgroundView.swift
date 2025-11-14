import UIKit

/// A custom `UIView` subclass that sets up a background image view to fill the entire view.
class MainBackgroundView: UIView {

    /// Initializes the view with the specified frame.
    /// - Parameter frame: The frame rectangle for the view, measured in points.
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupBackground()
    }

    /// Initializes the view from data in a given unarchiver.
    /// - Parameter coder: An unarchiver object.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupBackground()
    }

    /// Sets up the background image by adding an `UIImageView` that fills the entire view.
    private func setupBackground() {
        // Create an image view with the specified background image
        let backgroundImageView = UIImageView(image: UIImage(named: "mainBackground"))
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // Add the image view as a subview
        addSubview(backgroundImageView)
        
        // Set up constraints to make the image view fill the entire view
        NSLayoutConstraint.activate([
            backgroundImageView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            backgroundImageView.topAnchor.constraint(equalTo: self.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: self.bottomAnchor)
        ])
    }
}

class AllBackgroundView: UIView {

    /// Initializes the view with the specified frame.
    /// - Parameter frame: The frame rectangle for the view, measured in points.
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupBackground()
    }

    /// Initializes the view from data in a given unarchiver.
    /// - Parameter coder: An unarchiver object.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupBackground()
    }

    /// Sets up the background image by adding an `UIImageView` that fills the entire view.
    private func setupBackground() {
        // Create an image view with the specified background image
        let backgroundImageView = UIImageView(image: UIImage(named: "allBackground"))
        backgroundImageView.contentMode = .scaleAspectFill
        backgroundImageView.translatesAutoresizingMaskIntoConstraints = false
        
        // Add the image view as a subview
        addSubview(backgroundImageView)
        
        // Set up constraints to make the image view fill the entire view
        NSLayoutConstraint.activate([
            backgroundImageView.leadingAnchor.constraint(equalTo: self.leadingAnchor),
            backgroundImageView.trailingAnchor.constraint(equalTo: self.trailingAnchor),
            backgroundImageView.topAnchor.constraint(equalTo: self.topAnchor),
            backgroundImageView.bottomAnchor.constraint(equalTo: self.bottomAnchor)
        ])
    }
}
