import UIKit

/// A custom UIButton subclass that features a gradient background and gradient border styling.
class CustomAuthButton: UIButton {

    /// A CAGradientLayer used to create a gradient border around the button.
    private let gradientBorderLayer = CAGradientLayer()

    /// Initializes the button with the specified frame.
    /// - Parameter frame: The frame rectangle for the button, measured in points.
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButtonStyle()
    }

    /// Initializes the button from data in a given unarchiver.
    /// - Parameter coder: An unarchiver object.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButtonStyle()
    }

    /// Configures the button's style, including its background gradient and content insets.
    private func setupButtonStyle() {
        var config = UIButton.Configuration.filled()

        // Set background color as a gradient using an image
        if let gradientImage = createGradientImage() {
            config.background.image = gradientImage
            config.background.imageContentMode = .scaleToFill
        }

        // Set content insets and other button properties
        config.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        config.baseForegroundColor = .white
        config.cornerStyle = .capsule

        self.configuration = config
    }

    /// Called to notify the button that its subviews have been laid out.
    /// This method is overridden to set up the gradient border layer after the layout is complete.
    override func layoutSubviews() {
        super.layoutSubviews()
        setupGradientBorder()
        gradientBorderLayer.frame = self.bounds
        gradientBorderLayer.cornerRadius = self.frame.height / 2
        if let shapeLayer = gradientBorderLayer.mask as? CAShapeLayer {
            shapeLayer.path = UIBezierPath(roundedRect: self.bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: self.frame.height / 2).cgPath
        }
    }

    /// Configures the gradient border for the button.
    /// If the button's bounds are valid, the gradient border is added with specified colors and shape.
    private func setupGradientBorder() {
        guard self.bounds.width > 0 && self.bounds.height > 0 else {
            print("Invalid bounds detected in setupGradientBorder")
            return
        }

        // Set up the gradient layer with colors and start/end points
        gradientBorderLayer.frame = self.bounds
        gradientBorderLayer.colors = [UIColor.white.cgColor, UIColor.black.cgColor]
        gradientBorderLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientBorderLayer.endPoint = CGPoint(x: 0.5, y: 1)

        // Create and configure a shape layer for the border
        let shapeLayer = CAShapeLayer()
        shapeLayer.lineWidth = 1
        shapeLayer.path = UIBezierPath(roundedRect: self.bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: self.frame.height / 2).cgPath
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = UIColor.black.cgColor
        gradientBorderLayer.mask = shapeLayer

        // Add the gradient border layer to the button's layer hierarchy
        self.layer.addSublayer(gradientBorderLayer)
    }

    /// Creates a gradient image to be used as the button's background.
    /// - Returns: A resizable UIImage with a horizontal gradient, or `nil` if the image could not be created.
    private func createGradientImage() -> UIImage? {
        let size = CGSize(width: 1, height: 1)
        let renderer = UIGraphicsImageRenderer(size: size)
        let image = renderer.image { context in
            let colors = [UIColor(hex: "#2f3152").cgColor, UIColor(hex: "#1A1B2D").cgColor]
            let locations: [CGFloat] = [0.0, 1.0]
            let gradient = CGGradient(colorsSpace: nil, colors: colors as CFArray, locations: locations)!

            // Draw a horizontal gradient
            let startPoint = CGPoint(x: 0, y: 0)
            let endPoint = CGPoint(x: size.width, y: 0)
            context.cgContext.drawLinearGradient(gradient, start: startPoint, end: endPoint, options: [])
        }
        return image.resizableImage(withCapInsets: .zero, resizingMode: .stretch)
    }
}
