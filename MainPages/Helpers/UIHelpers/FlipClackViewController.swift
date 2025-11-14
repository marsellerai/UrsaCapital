import UIKit
import Firebase

// MARK: - Flip Clock Components

// MARK: - Flip Clock Theme
struct FlipClockTheme {
    let cardBase: UIColor
    let text: UIColor
    let divider: UIColor
    let gradientStart: UIColor
    let gradientEnd: UIColor
    let topShadeAlpha: CGFloat
    let bottomShadeAlpha: CGFloat

    static let dark = FlipClockTheme(
        cardBase: .black,
        text: .white,
        divider: UIColor(white: 1, alpha: 0.08),
        gradientStart: UIColor.white.withAlphaComponent(0.06),
        gradientEnd: UIColor.white.withAlphaComponent(0.0),
        topShadeAlpha: 0.25,
        bottomShadeAlpha: 0.35
    )

    static let milk = FlipClockTheme(
        cardBase: UIColor(white: 0.92, alpha: 1.0),
        text: UIColor(white: 0.15, alpha: 1.0),
        divider: UIColor(white: 0.0, alpha: 0.06),
        gradientStart: UIColor.white.withAlphaComponent(0.45),
        gradientEnd: UIColor.white.withAlphaComponent(0.0),
        topShadeAlpha: 0.12,
        bottomShadeAlpha: 0.18
    )
}

/// A single digit flip view (0–9) that animates exactly like a mechanical flip clock
final class FlipDigitView: UIView {
    // Public (read-only for external code)
    private(set) var digit: Int = 0

    var theme: FlipClockTheme = .milk { didSet { applyTheme() } }

    var cornerRadius: CGFloat = 14 { didSet { layer.cornerRadius = cornerRadius; cardGradient.cornerRadius = cornerRadius } }

    // Private
    private let topStaticLabel = UILabel()
    private let bottomStaticLabel = UILabel()
    private let topFlipLabel = UILabel()
    private let bottomFlipLabel = UILabel()

    private let topFlipContainer = UIView()
    private let bottomFlipContainer = UIView()

    private let topMask = CALayer()
    private let bottomMask = CALayer()

    private let topFlipMask = CALayer()
    private let bottomFlipMask = CALayer()

    private let topShade = CAGradientLayer()
    private let bottomShade = CAGradientLayer()

    private let cardGradient = CAGradientLayer()
    private let divider = UIView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        isUserInteractionEnabled = false
        clipsToBounds = true
        layer.cornerRadius = cornerRadius
        layer.cornerCurve = .continuous

        // Base gradient sheen
        cardGradient.startPoint = CGPoint(x: 0.5, y: 0)
        cardGradient.endPoint = CGPoint(x: 0.5, y: 1)
        layer.insertSublayer(cardGradient, at: 0)

        [topStaticLabel, bottomStaticLabel, topFlipLabel, bottomFlipLabel].forEach { label in
            label.textAlignment = .center
            label.adjustsFontSizeToFitWidth = true
            label.minimumScaleFactor = 0.5
            label.translatesAutoresizingMaskIntoConstraints = false
        }

        // Static halves
        addSubview(topStaticLabel)
        addSubview(bottomStaticLabel)

        // Flip halves
        topFlipContainer.layer.masksToBounds = true
        bottomFlipContainer.layer.masksToBounds = true
        addSubview(topFlipContainer)
        addSubview(bottomFlipContainer)
        topFlipContainer.addSubview(topFlipLabel)
        bottomFlipContainer.addSubview(bottomFlipLabel)

        // Divider line to emphasize the straight half split
        addSubview(divider)

        // Perspective for 3D flip
        var perspective = CATransform3DIdentity
        perspective.m34 = -1.0 / 600.0
        layer.sublayerTransform = perspective

        // Theme & initial digit
        applyTheme()
        setDigit(0, animated: false)
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        let half = bounds.height / 2

        // Dynamic font based on available height
        let fontSize = max(12, bounds.height * 0.72)
        let font = UIFont.monospacedDigitSystemFont(ofSize: fontSize, weight: .bold)
        [topStaticLabel, bottomStaticLabel, topFlipLabel, bottomFlipLabel].forEach { $0.font = font }

        // Layout static labels
        topStaticLabel.frame = CGRect(x: 0, y: 0, width: bounds.width, height: half)
        bottomStaticLabel.frame = CGRect(x: 0, y: half, width: bounds.width, height: half)

        // Layout flip containers
        topFlipContainer.frame = topStaticLabel.frame
        bottomFlipContainer.frame = bottomStaticLabel.frame
        topFlipLabel.frame = topFlipContainer.bounds
        bottomFlipLabel.frame = bottomFlipContainer.bounds

        // Masks for clean halves
        topMask.frame = topStaticLabel.bounds
        topMask.backgroundColor = UIColor.black.cgColor
        topStaticLabel.layer.mask = topMask

        bottomMask.frame = bottomStaticLabel.bounds
        bottomMask.backgroundColor = UIColor.black.cgColor
        bottomStaticLabel.layer.mask = bottomMask

        topFlipMask.frame = topFlipContainer.bounds
        topFlipMask.backgroundColor = UIColor.black.cgColor
        topFlipContainer.layer.mask = topFlipMask

        bottomFlipMask.frame = bottomFlipContainer.bounds
        bottomFlipMask.backgroundColor = UIColor.black.cgColor
        bottomFlipContainer.layer.mask = bottomFlipMask

        // Divider line
        divider.frame = CGRect(x: 0, y: half - 0.5, width: bounds.width, height: 1)

        // Shades for realism
        setupShadeLayers()

        // Anchor points for flip
        topFlipContainer.layer.anchorPoint = CGPoint(x: 0.5, y: 1)
        topFlipContainer.layer.position.y = half
        bottomFlipContainer.layer.anchorPoint = CGPoint(x: 0.5, y: 0)
        bottomFlipContainer.layer.position.y = half

        // Gradient sizing
        cardGradient.frame = bounds
        cardGradient.cornerRadius = layer.cornerRadius
    }

    private func applyTheme() {
        backgroundColor = theme.cardBase
        [topStaticLabel, bottomStaticLabel, topFlipLabel, bottomFlipLabel].forEach { $0.textColor = theme.text }
        divider.backgroundColor = theme.divider
        cardGradient.colors = [theme.gradientStart.cgColor, theme.gradientEnd.cgColor]
        setNeedsLayout()
    }

    private func setupShadeLayers() {
        // Remove if already added
        topShade.removeFromSuperlayer()
        bottomShade.removeFromSuperlayer()

        // Top shade (during fall)
        topShade.frame = topFlipContainer.bounds
        topShade.colors = [UIColor.black.withAlphaComponent(0.0).cgColor, UIColor.black.withAlphaComponent(theme.topShadeAlpha).cgColor]
        topShade.startPoint = CGPoint(x: 0.5, y: 0)
        topShade.endPoint = CGPoint(x: 0.5, y: 1)
        topFlipContainer.layer.addSublayer(topShade)

        // Bottom shade (during rise)
        bottomShade.frame = bottomFlipContainer.bounds
        bottomShade.colors = [UIColor.black.withAlphaComponent(theme.bottomShadeAlpha).cgColor, UIColor.black.withAlphaComponent(0.0).cgColor]
        bottomShade.startPoint = CGPoint(x: 0.5, y: 0)
        bottomShade.endPoint = CGPoint(x: 0.5, y: 1)
        bottomFlipContainer.layer.addSublayer(bottomShade)

        // Ensure labels stay above shades
        topFlipLabel.layer.zPosition = 1
        bottomFlipLabel.layer.zPosition = 1
    }

    /// Sets the digit with optional flip animation. Safe: no recursive property writes.
    func setDigit(_ newDigit: Int, animated: Bool) {
        let clamped = (0...9).contains(newDigit) ? newDigit : 0

        // Immediate set (no animation OR offscreen OR same value)
        if !animated || window == nil || clamped == digit {
            let txt = String(clamped)
            topStaticLabel.text = txt
            bottomStaticLabel.text = txt
            topFlipLabel.text = txt
            bottomFlipLabel.text = txt
            topFlipContainer.isHidden = true
            bottomFlipContainer.isHidden = true
            topFlipContainer.layer.transform = CATransform3DIdentity
            bottomFlipContainer.layer.transform = CATransform3DIdentity
            digit = clamped
            return
        }

        // Prepare for animation from `digit` -> `clamped`
        let current = digit
        let next = clamped
        let currentTxt = String(current)
        let nextTxt = String(next)

        // Static state before flip shows CURRENT digit
        topStaticLabel.text = currentTxt
        bottomStaticLabel.text = currentTxt

        // Flip layers: top shows CURRENT top, bottom will reveal NEXT bottom
        topFlipLabel.text = currentTxt
        bottomFlipLabel.text = nextTxt

        topFlipContainer.isHidden = false
        bottomFlipContainer.isHidden = true

        // Reset transforms
        topFlipContainer.layer.transform = CATransform3DIdentity
        var bottomStart = CATransform3DIdentity
        bottomStart = CATransform3DRotate(bottomStart, CGFloat.pi / 2, 1, 0, 0) // folded back
        bottomFlipContainer.layer.transform = bottomStart

        // Animate top half falling: 0 -> -90°
        let durationTop: CFTimeInterval = 0.28
        let durationBottom: CFTimeInterval = 0.28

        var topEnd = CATransform3DIdentity
        topEnd = CATransform3DRotate(topEnd, -CGFloat.pi / 2, 1, 0, 0)

        let topAnim = CABasicAnimation(keyPath: "transform")
        topAnim.fromValue = NSValue(caTransform3D: CATransform3DIdentity)
        topAnim.toValue = NSValue(caTransform3D: topEnd)
        topAnim.duration = durationTop
        topAnim.timingFunction = CAMediaTimingFunction(name: .easeIn)
        topAnim.fillMode = .forwards
        topAnim.isRemovedOnCompletion = false

        CATransaction.begin()
        CATransaction.setCompletionBlock { [weak self] in
            guard let self = self else { return }
            // After top finishes, switch static labels to NEXT digit
            self.topStaticLabel.text = nextTxt
            self.bottomStaticLabel.text = nextTxt

            self.topFlipContainer.isHidden = true
            self.bottomFlipContainer.isHidden = false

            // Animate bottom half rising: +90° -> 0°
            let bottomAnim = CABasicAnimation(keyPath: "transform")
            bottomAnim.fromValue = NSValue(caTransform3D: bottomStart)
            bottomAnim.toValue = NSValue(caTransform3D: CATransform3DIdentity)
            bottomAnim.duration = durationBottom
            bottomAnim.timingFunction = CAMediaTimingFunction(name: .easeOut)
            bottomAnim.fillMode = .forwards
            bottomAnim.isRemovedOnCompletion = false

            CATransaction.begin()
            CATransaction.setCompletionBlock { [weak self] in
                guard let self = self else { return }
                self.bottomFlipContainer.isHidden = true
                self.bottomFlipContainer.layer.transform = CATransform3DIdentity
                self.digit = next // Safe: no didSet recursion
            }
            self.bottomFlipContainer.layer.add(bottomAnim, forKey: "bottomFlip")
            CATransaction.commit()
        }
        topFlipContainer.layer.add(topAnim, forKey: "topFlip")
        CATransaction.commit()
    }
}

/// A blinking colon between groups
final class FlipColonView: UIView {
    var color: UIColor = .white { didSet { dotTop.backgroundColor = color; dotBottom.backgroundColor = color } }
    private let dotTop = UIView()
    private let dotBottom = UIView()
    private var timer: Timer?

    override init(frame: CGRect) {
        super.init(frame: frame)
        isUserInteractionEnabled = false
        [dotTop, dotBottom].forEach { v in
            v.backgroundColor = color
            v.layer.cornerRadius = 5
            addSubview(v)
        }
    }
    required init?(coder: NSCoder) { super.init(coder: coder) }

    override func layoutSubviews() {
        super.layoutSubviews()
        let size = min(bounds.width, bounds.height) * 0.18
        let spacing = size * 1.8
        dotTop.bounds.size = CGSize(width: size, height: size)
        dotBottom.bounds.size = CGSize(width: size, height: size)
        dotTop.center = CGPoint(x: bounds.midX, y: bounds.midY - spacing/2)
        dotBottom.center = CGPoint(x: bounds.midX, y: bounds.midY + spacing/2)
    }

    func startBlinking() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.8, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            let hidden = self.dotTop.isHidden
            self.dotTop.isHidden = !hidden
            self.dotBottom.isHidden = !hidden
        }
    }

    func stopBlinking() { timer?.invalidate(); timer = nil }
}

/// A full HH:MM:SS flip clock view
final class FlipClockView: UIView {
    private let hTens = FlipDigitView()
    private let hOnes = FlipDigitView()
    private let colon1 = FlipColonView()
    private let mTens = FlipDigitView()
    private let mOnes = FlipDigitView()
    private let colon2 = FlipColonView()
    private let sTens = FlipDigitView()
    private let sOnes = FlipDigitView()

    var uses24h: Bool = true
    var theme: FlipClockTheme = .milk { didSet { applyTheme() } }

    private var timer: Timer?
    private let stack = UIStackView()

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        isUserInteractionEnabled = false
        stack.axis = .horizontal
        stack.alignment = .fill
        stack.distribution = .fill // avoid equal-width constraints from UIStackView
        stack.spacing = 10
        addSubview(stack)

        [hTens, hOnes, mTens, mOnes, sTens, sOnes].forEach { d in
            d.layer.cornerCurve = .continuous
            d.setContentCompressionResistancePriority(.required, for: .horizontal)
            d.setContentHuggingPriority(.defaultLow, for: .horizontal)
        }
        [colon1, colon2].forEach { c in
            c.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
            c.setContentHuggingPriority(.defaultHigh, for: .horizontal)
        }

        colon1.translatesAutoresizingMaskIntoConstraints = false
        colon2.translatesAutoresizingMaskIntoConstraints = false
        stack.translatesAutoresizingMaskIntoConstraints = false

        stack.addArrangedSubview(hTens)
        stack.addArrangedSubview(hOnes)
        stack.addArrangedSubview(colon1)
        stack.addArrangedSubview(mTens)
        stack.addArrangedSubview(mOnes)
        stack.addArrangedSubview(colon2)
        stack.addArrangedSubview(sTens)
        stack.addArrangedSubview(sOnes)

        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: topAnchor),
            stack.bottomAnchor.constraint(equalTo: bottomAnchor),
            stack.leadingAnchor.constraint(equalTo: leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: trailingAnchor)
        ])

        // Equal widths for digit cards (6 digits)
        let eq1 = hTens.widthAnchor.constraint(equalTo: hOnes.widthAnchor)
        let eq2 = hTens.widthAnchor.constraint(equalTo: mTens.widthAnchor)
        let eq3 = hTens.widthAnchor.constraint(equalTo: mOnes.widthAnchor)
        let eq4 = hTens.widthAnchor.constraint(equalTo: sTens.widthAnchor)
        let eq5 = hTens.widthAnchor.constraint(equalTo: sOnes.widthAnchor)
        NSLayoutConstraint.activate([eq1, eq2, eq3, eq4, eq5])

        // Colon widths ~ 35% of a digit (soft constraints)
        let c1 = colon1.widthAnchor.constraint(equalTo: hOnes.widthAnchor, multiplier: 0.35)
        c1.priority = .defaultHigh
        c1.isActive = true
        let c2 = colon2.widthAnchor.constraint(equalTo: hOnes.widthAnchor, multiplier: 0.35)
        c2.priority = .defaultHigh
        c2.isActive = true

        // Default theme
        applyTheme()

        // Default digits
        setTime(Date(), animated: false)
    }

    private func applyTheme() {
        [hTens, hOnes, mTens, mOnes, sTens, sOnes].forEach { $0.theme = theme }
        [colon1, colon2].forEach { $0.color = theme.text }
    }

    override var intrinsicContentSize: CGSize {
        // Approximate a nice aspect ratio
        return CGSize(width: 640, height: 140)
    }

    func start() {
        stop()
        colon1.startBlinking(); colon2.startBlinking()
        // Align to the next second boundary for smooth updates
        let now = Date()
        let next = Calendar.current.nextDate(after: now, matching: DateComponents(second: 0), matchingPolicy: .nextTime, direction: .forward) ?? now.addingTimeInterval(1)
        let delay = max(0, next.timeIntervalSince(now))
        Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            self?.tick()
            self?.timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                self?.tick()
            }
        }
        NotificationCenter.default.addObserver(self, selector: #selector(appDidBecomeActive), name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    func stop() {
        colon1.stopBlinking(); colon2.stopBlinking()
        timer?.invalidate(); timer = nil
        NotificationCenter.default.removeObserver(self)
    }

    @objc private func appDidBecomeActive() {
        // Resynchronize time after app resume
        setTime(Date(), animated: false)
    }

    private func tick() {
        let now = Date()
        // Animate only when any digit changed
        setTime(now, animated: true)
    }

    func setTime(_ date: Date, animated: Bool) {
        let cal = Calendar.current
        var hour = cal.component(.hour, from: date)
        if !uses24h { hour = hour % 12; if hour == 0 { hour = 12 } }
        let minute = cal.component(.minute, from: date)
        let second = cal.component(.second, from: date)

        let hT = hour / 10
        let hO = hour % 10
        let mT = minute / 10
        let mO = minute % 10
        let sT = second / 10
        let sO = second % 10

        hTens.setDigit(hT, animated: animated && hT != hTens.digit)
        hOnes.setDigit(hO, animated: animated && hO != hOnes.digit)
        mTens.setDigit(mT, animated: animated && mT != mTens.digit)
        mOnes.setDigit(mO, animated: animated && mO != mOnes.digit)
        sTens.setDigit(sT, animated: animated && sT != sTens.digit)
        sOnes.setDigit(sO, animated: animated && sOnes.digit != sO)
    }
}

// MARK: - Your existing MainPageViewController with integrated FlipClockView


