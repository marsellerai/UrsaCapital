import UIKit

/// A custom `UIView` subclass that adds a gradient background using `CAGradientLayer`.
class GradientView: UIView {
    
    /// The gradient layer used to create the background gradient.
    private var gradientLayer: CAGradientLayer?
    
    /// A flag to check if the gradient has already been set to avoid unnecessary re-configuration.
    private var hasSetGradient = false

    /// Initializes the view with the specified frame.
    /// - Parameter frame: The frame rectangle for the view, measured in points.
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupGradient()
    }

    /// Initializes the view from data in a given unarchiver.
    /// - Parameter coder: An unarchiver object.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupGradient()
    }

    /// Sets up the gradient layer with specific colors and configuration.
    private func setupGradient() {
        // Create and configure the gradient layer
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(hex: "#6a5acd").cgColor,
            UIColor(hex: "#483d8b").cgColor
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0.5)
        gradientLayer.endPoint = CGPoint(x: 1, y: 0.5)
        gradientLayer.cornerRadius = 15
        
        // Insert the gradient layer at the bottom of the view's layer stack
        layer.insertSublayer(gradientLayer, at: 0)
        
        // Store a reference to the gradient layer
        self.gradientLayer = gradientLayer
    }

    /// Lays out subviews and ensures the gradient layer is correctly sized.
    /// This method checks if the gradient has been set before applying the layout.
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // Ensure the gradient layer is only set once
        guard !hasSetGradient else { return }
        
        // Set the gradient layer's frame to match the view's bounds
        gradientLayer?.frame = self.bounds
        
        // Mark that the gradient has been set
        hasSetGradient = true
    }

    /// Forces the gradient layer to be re-laid out if the view's bounds change.
    /// This method allows the gradient to adapt to any size changes in the view.
    func updateGradient() {
        hasSetGradient = false
        setNeedsLayout()
    }
}
