import UIKit

/// A custom UIView that displays a circular progress indicator with a neumorphic design.
class NeumorphicCircularProgressView: UIView {
    
    /// The current progress value, ranging from 0.0 to 1.0. The view updates automatically when this value changes.
    var progress: Double = 0.0 {
        didSet {
            setNeedsLayout()
        }
    }
    
    /// The layer that displays the progress of the circular progress view.
    private let progressLayer = CAShapeLayer()
    
    /// The layer that displays the background of the circular progress view.
    private let backgroundLayer = CAShapeLayer()
    
    /// The label that displays the percentage of the current progress.
    private let progressLabel = UILabel()
    
    /// The base color of the circular progress view's background.
    var baseColor: UIColor = UIColor(red: 0.14, green: 0.17, blue: 0.14, alpha: 1.0)
    
    /// The color of the progress arc.
    var progressColor: UIColor = .systemPink
    
    /// The color of the progress label text.
    var textColor: UIColor = .systemTeal
    
    /// Initializes the progress view with a specified frame.
    /// - Parameter frame: The frame rectangle for the view, measured in points.
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupView()
    }
    
    /// Initializes the progress view from data in a given unarchiver.
    /// - Parameter coder: An unarchiver object.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupView()
    }
    
    /// Sets up the view by configuring the layers and label.
    private func setupView() {
        // Configure the background layer
        backgroundLayer.lineWidth = 30
        backgroundLayer.fillColor = UIColor.clear.cgColor
        backgroundLayer.strokeColor = baseColor.cgColor
        layer.addSublayer(backgroundLayer)
        
        // Configure the progress layer
        progressLayer.lineWidth = 25
        progressLayer.fillColor = UIColor.clear.cgColor
        progressLayer.strokeColor = progressColor.cgColor
        progressLayer.lineCap = .round
        layer.addSublayer(progressLayer)
        
        // Configure the progress label
        progressLabel.textAlignment = .center
        progressLabel.font = UIFont.systemFont(ofSize: 46, weight: .bold)
        progressLabel.textColor = textColor
        addSubview(progressLabel)
    }
    
    /// Lays out subviews and updates the circular path and progress label.
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // Calculate the radius and center point of the circular path
        let radius = min(bounds.width, bounds.height) / 2 - backgroundLayer.lineWidth / 2
        let center = CGPoint(x: bounds.midX, y: bounds.midY)
        
        // Create the circular path
        let circularPath = UIBezierPath(arcCenter: center, radius: radius, startAngle: -.pi / 2, endAngle: 3 * .pi / 2, clockwise: true)
        
        // Set the paths for the background and progress layers
        backgroundLayer.path = circularPath.cgPath
        progressLayer.path = circularPath.cgPath
        
        // Animate the progress change
        animateProgressChange()
        
        // Update the progress label text
        progressLabel.text = String(format: "%.0f%%", progress * 100)
        progressLabel.frame = bounds
    }
    
    /// Animates the change in progress by updating the stroke end of the progress layer.
    private func animateProgressChange() {
        let animation = CABasicAnimation(keyPath: "strokeEnd")
        animation.fromValue = progressLayer.presentation()?.strokeEnd ?? 0
        animation.toValue = progress
        animation.duration = 0.5
        progressLayer.strokeEnd = CGFloat(progress)
        progressLayer.add(animation, forKey: "progressAnimation")
    }
}
