import UIKit
import PhotosUI
import Firebase
import FirebaseStorage

enum ImageUploadError: Error {
    case failedToGetImageData
    case userNotLoggedIn
    case unknownError
}

/// A view that mimics the SwiftUI AvatarEffect modifier in UIKit.
class AvatarEffectView: UIView {
    
    // MARK: - Public Properties
    
    /// When true, the “effect” is active.
    var show: Bool = false {
        didSet {
            updateAppearance(animated: true)
        }
    }
    
    /// (Optional) Offset from dragging, if needed.
    var dragOffset: CGSize = .zero {
        didSet {
            // You could update positions based on dragOffset if needed.
        }
    }
    
    // MARK: - Subviews
    
    /// The underlying avatar image (or any content view).
    let contentView: UIImageView = {
        let iv = UIImageView()
        iv.contentMode = .scaleAspectFill
        iv.clipsToBounds = true
        return iv
    }()
    
    /// A blur effect view that sits over the content.
    let contentBlurView: UIVisualEffectView = {
        let blur = UIBlurEffect(style: .light) // approximate “blur(radius: 5)”
        let view = UIVisualEffectView(effect: blur)
        view.alpha = 0
        return view
    }()
    
    /// A view that will show a circle (drawn via a CAShapeLayer).
    let backgroundCircleView: UIView = {
        let view = UIView()
        view.alpha = 0
        return view
    }()
    
    /// A container for the background overlay.
    let backgroundOverlayView: UIView = UIView()
    
    /// A material‑effect view inside the overlay.
    let backgroundMaterialView: UIVisualEffectView = {
        // We’ll update the style when the effect toggles.
        let effect = UIBlurEffect(style: .systemUltraThinMaterial)
        return UIVisualEffectView(effect: effect)
    }()
    
    /// A custom mask view (drawing several circles) used to mask the background overlay.
    let canvasMaskView: AvatarCanvasView = {
        let view = AvatarCanvasView()
        return view
    }()
    
    /// A container for the plus button and extra action buttons.
    let plusButtonContainer: UIView = UIView()
    
    /// The main “plus” button.
    let plusButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "plus"), for: .normal)
        return btn
    }()
    
    /// Additional buttons that appear when active.
    let photoButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "photo"), for: .normal)
        btn.tintColor = .green
        return btn
    }()
    
    let signOutButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "rectangle.portrait.and.arrow.right.fill"), for: .normal)
        btn.tintColor = .red
        return btn
    }()
    
    let editButton: UIButton = {
        let btn = UIButton(type: .system)
        btn.setImage(UIImage(systemName: "square.and.pencil"), for: .normal)
        btn.tintColor = .blue
        return btn
    }()
    
    // MARK: - Initialization
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }
    
    private func commonInit() {
        // Add the avatar (content) and its blur overlay.
        addSubview(contentView)
        addSubview(contentBlurView)
        
        // Set up the background circle.
        addSubview(backgroundCircleView)
        // Create a circle layer (208×208) inside backgroundCircleView.
        let circleLayer = CAShapeLayer()
        circleLayer.path = UIBezierPath(ovalIn: CGRect(x: 0, y: 0, width: 208, height: 208)).cgPath
        circleLayer.fillColor = UIColor.clear.cgColor  // No stroke (lineWidth 0)
        backgroundCircleView.layer.addSublayer(circleLayer)
        
        // Set up the background overlay.
        backgroundOverlayView.addSubview(backgroundMaterialView)
        // Add a color overlay (using the hex color "#252B24").
        let colorOverlay = UIView()
        colorOverlay.backgroundColor = UIColor(hex: "#252B24")
        backgroundMaterialView.contentView.addSubview(colorOverlay)
        colorOverlay.frame = backgroundOverlayView.bounds
        colorOverlay.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        // Apply the canvas mask.
        backgroundOverlayView.mask = canvasMaskView
        // Add shadow(s) to the overlay.
        backgroundOverlayView.layer.shadowColor = UIColor(hex: "#1e241d").cgColor
        backgroundOverlayView.layer.shadowOpacity = 0.9
        backgroundOverlayView.layer.shadowRadius = 5
        backgroundOverlayView.layer.shadowOffset = CGSize(width: 4, height: 4)
        addSubview(backgroundOverlayView)
        
        // Set up the plus button overlay.
        addSubview(plusButtonContainer)
        plusButtonContainer.addSubview(plusButton)
        plusButtonContainer.addSubview(photoButton)
        plusButtonContainer.addSubview(signOutButton)
        plusButtonContainer.addSubview(editButton)
        
        // Set the initial appearance for the additional buttons.
        photoButton.alpha = 0
        signOutButton.alpha = 0
        editButton.alpha = 0
        photoButton.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        signOutButton.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        editButton.transform = CGAffineTransform(scaleX: 0.5, y: 0.5)
        
        // Add tap actions.
        plusButton.addTarget(self, action: #selector(plusButtonTapped), for: .touchUpInside)
        photoButton.addTarget(self, action: #selector(photoButtonTapped), for: .touchUpInside)
        signOutButton.addTarget(self, action: #selector(signOutButtonTapped), for: .touchUpInside)
        editButton.addTarget(self, action: #selector(editButtonTapped), for: .touchUpInside)
    }
    
    // MARK: - Layout
    
    override func layoutSubviews() {
        super.layoutSubviews()
        
        // Fill the entire view.
        contentView.frame = bounds
        contentBlurView.frame = bounds
        backgroundOverlayView.frame = bounds
        backgroundMaterialView.frame = backgroundOverlayView.bounds
        canvasMaskView.frame = backgroundOverlayView.bounds
        plusButtonContainer.frame = bounds
        
        // Position the plus button at the bottom‑trailing (offset by –28, –29.5; assuming a 30×30 size).
        let containerSize = plusButtonContainer.bounds.size
        plusButton.frame = CGRect(x: containerSize.width - 30 - 28,
                                  y: containerSize.height - 30 - 29.5,
                                  width: 30, height: 30)
        
        // Position the extra buttons with their given offsets (assuming 30×30 size):
        photoButton.frame = CGRect(x: containerSize.width - 30 - 27.7,
                                   y: containerSize.height - 30 - 145,
                                   width: 30, height: 30)
        signOutButton.frame = CGRect(x: containerSize.width - 30 - 143,
                                     y: containerSize.height - 30 - 29.5,
                                     width: 30, height: 30)
        editButton.frame = CGRect(x: containerSize.width - 30 - 113,
                                  y: containerSize.height - 30 - 114.5,
                                  width: 30, height: 30)
        
        // Position the background circle view.
        let circleWidth: CGFloat = 208
        backgroundCircleView.frame = CGRect(x: containerSize.width - circleWidth + 60,
                                            y: containerSize.height - circleWidth + 60,
                                            width: circleWidth,
                                            height: circleWidth)
    }
    
    // MARK: - Actions
    
    @objc private func plusButtonTapped() {
        // Animate the toggle (using a spring animation similar to SwiftUI).
        UIView.animate(withDuration: 0.6,
                       delay: 0,
                       usingSpringWithDamping: 0.6,
                       initialSpringVelocity: 0,
                       options: [],
                       animations: {
                        self.show.toggle()
                        self.updateAppearance(animated: false)
                       }, completion: nil)
    }
    
    @objc private func photoButtonTapped() {
        // Implement your photo action here.
    }
    
    @objc private func signOutButtonTapped() {
        // Call your sign‑out action (e.g. via a delegate or closure).
    }
    
    @objc private func editButtonTapped() {
        // Implement your edit action here.
    }
    
    // MARK: - Appearance Update
    
    private func updateAppearance(animated: Bool) {
        // Update the content blur (mimicking .blur(radius: show ? 5 : 0)).
        contentBlurView.alpha = show ? 1 : 0
        
        // Show or hide the background circle.
        backgroundCircleView.alpha = show ? 1 : 0
        
        // Update the material effect in the background overlay.
        let effectStyle: UIBlurEffect.Style = show ? .systemUltraThinMaterial : .systemUltraThinMaterial
        backgroundMaterialView.effect = UIBlurEffect(style: effectStyle)
        
        // Inform the canvas mask view of the show state.
        canvasMaskView.show = show
        canvasMaskView.setNeedsDisplay()
        
        // Rotate the plus button.
        let angle = show ? CGFloat(45 * Double.pi / 180) : 0
        plusButton.transform = CGAffineTransform(rotationAngle: angle)
        
        // Animate the additional buttons (opacity and scale).
        let additionalAlpha: CGFloat = show ? 1 : 0
        let additionalScale: CGFloat = show ? 1 : 0.5
        photoButton.alpha = additionalAlpha
        signOutButton.alpha = additionalAlpha
        editButton.alpha = additionalAlpha
        photoButton.transform = CGAffineTransform(scaleX: additionalScale, y: additionalScale)
        signOutButton.transform = CGAffineTransform(scaleX: additionalScale, y: additionalScale)
        editButton.transform = CGAffineTransform(scaleX: additionalScale, y: additionalScale)
    }
}

/// A custom UIView that draws a “canvas” mask similar to the SwiftUI Canvas.
/// It draws several circles whose positions change when “show” is true.
class AvatarCanvasView: UIView {
    
    /// When true, use offset values; when false, use zero offsets.
    var show: Bool = false {
        didSet {
            setNeedsDisplay()
        }
    }
    
    override func draw(_ rect: CGRect) {
        guard let context = UIGraphicsGetCurrentContext() else { return }
        let circleSize: CGFloat = 76
        // Use a base point roughly at the bottom‑trailing (offset from rect).
        let baseX = rect.width - 44 - circleSize / 2
        let baseY = rect.height - 44 - circleSize / 2
        
        // Draw “symbol” with tag 1: a black circle.
        let circle1Rect = CGRect(x: baseX, y: baseY, width: circleSize, height: circleSize)
        context.setFillColor(UIColor.black.cgColor)
        context.fillEllipse(in: circle1Rect)
        
        // Symbol tag 3: red circle, vertical offset.
        let offsetY = show ? -115 : 0
        let circle3Rect = CGRect(x: baseX, y: baseY + CGFloat(offsetY), width: circleSize, height: circleSize)
        context.setFillColor(UIColor.red.cgColor)
        context.fillEllipse(in: circle3Rect)
        
        // Symbol tag 4: black circle, horizontal offset.
        let offsetX = show ? -115 : 0
        let circle4Rect = CGRect(x: baseX + CGFloat(offsetX), y: baseY, width: circleSize, height: circleSize)
        context.setFillColor(UIColor.black.cgColor)
        context.fillEllipse(in: circle4Rect)
        
        // Symbol tag 5: black circle, both horizontal and vertical offsets.
        let offsetX5 = show ? -85 : 0
        let offsetY5 = show ? -85 : 0
        let circle5Rect = CGRect(x: baseX + CGFloat(offsetX5), y: baseY + CGFloat(offsetY5), width: circleSize, height: circleSize)
        context.setFillColor(UIColor.black.cgColor)
        context.fillEllipse(in: circle5Rect)
    }
}

// MARK: - UIImage Extension

extension UIImage {
    func resized(toWidth width: CGFloat) -> UIImage? {
        let canvasSize = CGSize(width: width, height: CGFloat(ceil(width / size.width * size.height)))
        UIGraphicsBeginImageContextWithOptions(canvasSize, false, scale)
        defer { UIGraphicsEndImageContext() }
        draw(in: CGRect(origin: .zero, size: canvasSize))
        return UIGraphicsGetImageFromCurrentImageContext()
    }
}

