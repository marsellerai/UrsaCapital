import UIKit

// MARK: – Внутренняя «карточка»
private final class MediaCardView: UIView {
    private let imageView: UIImageView
        
    init(image: UIImage, size: CGSize) {
        imageView = UIImageView(image: image)
        super.init(frame: .init(origin: .zero, size: size))
        
        imageView.translatesAutoresizingMaskIntoConstraints = false
        imageView.contentMode = .scaleAspectFill
        imageView.clipsToBounds = true
        imageView.layer.cornerRadius = 20
        addSubview(imageView)
        NSLayoutConstraint.activate([
            imageView.leadingAnchor.constraint(equalTo: leadingAnchor),
            imageView.trailingAnchor.constraint(equalTo: trailingAnchor),
            imageView.topAnchor.constraint(equalTo: topAnchor),
            imageView.bottomAnchor.constraint(equalTo: bottomAnchor)
        ])
//        configureShadow()
    }
        
//    private func configureShadow() {
//        layer.shadowColor = UIColor.black.withAlphaComponent(0.25).cgColor
//        layer.shadowOpacity = 1
//        layer.shadowRadius = 5
//        layer.shadowOffset = .init(width: 5, height: 5)
//        layer.shouldRasterize = true
//        layer.rasterizationScale = traitCollection.displayScale
//    }
        
    func updateImage(_ image: UIImage) {
        imageView.image = image
    }
        
    @available(*, unavailable) required init?(coder: NSCoder) { fatalError() }
}

// MARK: – Карусель
final class MediaCarouselView: UIView, UIGestureRecognizerDelegate {
    private enum Metrics {
        // Use contextual screen via helpers; keep only constants here.
        static let trailingCards: Int = 3
        static let cardOffset: CGFloat = 14
        static let scaleDenominator: CGFloat = 14
        static let cardRotation: CGFloat = 3 // ° на карту
        static let swipeThreshold: CGFloat = 110

        // Size policy
        static let widthFraction: CGFloat = 0.6
        static let heightFraction: CGFloat = 0.4
        static let maxCardWidth: CGFloat = 220
        static let maxCardHeight: CGFloat = 300
    }
        
    private var items: [UIImage] = []
    private var cardViews: [MediaCardView] = []
    private var currentIndex = 0
    private var offsetX: CGFloat = .zero

    // Helpers to use contextual screen safely
    private var screenBounds: CGRect {
        // Preferred: the screen associated with our current window scene.
        if let screen = window?.windowScene?.screen {
            return screen.bounds
        }
        // If we're inside a view hierarchy but not yet in a window, use superview bounds.
        if let superview, !superview.bounds.isEmpty {
            return superview.bounds
        }
        // Fall back to any active UIWindowScene's screen via UIApplication context.
        if let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first {
            return scene.screen.bounds
        }
        // If we have our own bounds set, use them.
        if !bounds.isEmpty {
            return bounds
        }
        // Final conservative default to avoid deprecated UIScreen.main.
        // This will be corrected once we get real layout/screen info.
        return CGRect(x: 0, y: 0, width: 390, height: 844)
    }

    private func cardSize() -> CGSize {
        let screen = screenBounds
        let width = min(screen.width * Metrics.widthFraction, Metrics.maxCardWidth)
        let height = min(screen.height * Metrics.heightFraction, Metrics.maxCardHeight)
        return CGSize(width: width, height: height)
    }
        
    override init(frame: CGRect) {
        super.init(frame: frame)
        let pan = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        pan.delegate = self
        addGestureRecognizer(pan)
    }
        
    @available(*, unavailable) required init?(coder: NSCoder) { fatalError() }
        
    func configure(with images: [UIImage]) {
        items = Array(images.prefix(5)) // Ограничиваем 5-ю
        let neededCards = items.count
        let currentCards = cardViews.count
            
        // Fix: Переиспользуем существующие карты
        if currentCards > neededCards {
            cardViews.suffix(currentCards - neededCards).forEach { $0.removeFromSuperview() }
            cardViews = Array(cardViews.prefix(neededCards))
        } else if currentCards < neededCards {
            for i in currentCards..<neededCards {
                let card = MediaCardView(image: items[i], size: cardSize())
                cardViews.append(card)
                addSubview(card)
            }
        }
            
        // Обновляем изображения в существующих картах
        for (index, card) in cardViews.enumerated() {
            card.updateImage(items[index])
        }
            
        layoutCards(animated: false)
    }

    override func gestureRecognizerShouldBegin(_ g: UIGestureRecognizer) -> Bool {
        guard let pan = g as? UIPanGestureRecognizer else { return true }
        let v = pan.velocity(in: self)
        return abs(v.x) > abs(v.y)
    }
        
    func gestureRecognizer(_ g: UIGestureRecognizer, shouldRecognizeSimultaneouslyWith other: UIGestureRecognizer) -> Bool {
        return !(other.view is UIScrollView)
    }

    private func layoutCards(animated: Bool) {
        let centerPoint = CGPoint(x: bounds.midX, y: bounds.midY)
        let screenW = screenBounds.width
        let progress = max(min(offsetX / screenW, 1), -1)
        let size = cardSize()
            
        for (index, card) in cardViews.enumerated() {
            // Ensure card size follows current policy (rotation/size class changes)
            if card.bounds.size != size {
                card.bounds = CGRect(origin: .zero, size: size)
            }

            let relative = CGFloat(index - currentIndex)
            let effectiveRel = relative + progress
            let clampedRel = max(min(effectiveRel, CGFloat(Metrics.trailingCards)), -CGFloat(Metrics.trailingCards))
                
            let baseTx = clampedRel * Metrics.cardOffset
            let tx = (index == currentIndex) ? offsetX : baseTx
            let stackScale: CGFloat = clampedRel > 0 ? 1 - clampedRel / Metrics.scaleDenominator : 1 + clampedRel / Metrics.scaleDenominator
            let gestureScale: CGFloat = (index == currentIndex) ? max(1 - abs(offsetX) / screenW, 0.75) : 1
            var angle = clampedRel * Metrics.cardRotation * .pi / 180
            if index == currentIndex {
                angle += (offsetX / screenW) * 30 * .pi / 180
            }
                
            let transform = CGAffineTransform.identity
                .translatedBy(x: tx, y: 0)
                .rotated(by: angle)
                .scaledBy(x: stackScale * gestureScale, y: stackScale * gestureScale)
                
            card.layer.zPosition = zPosition(for: index, progress: progress)
                
            let apply = {
                card.center = centerPoint
                card.transform = transform
            }
                
            if animated {
                UIView.animate(withDuration: 0.45, delay: 0, usingSpringWithDamping: 0.80, initialSpringVelocity: 1.2, options: [.curveEaseOut, .allowUserInteraction, .beginFromCurrentState], animations: apply)
            } else {
                apply()
            }
        }
    }

    @objc private func handlePan(_ g: UIPanGestureRecognizer) {
        let translationX = g.translation(in: self).x
            
        switch g.state {
        case .began:
            cardViews.forEach { $0.layer.removeAllAnimations() }
        case .changed:
            offsetX = translationX
            layoutCards(animated: false)
        case .ended, .cancelled, .failed:
            finishSwipe(with: translationX)
        default: break
        }
    }
        
    private func finishSwipe(with translation: CGFloat) {
        if translation < -Metrics.swipeThreshold, currentIndex < items.count - 1 {
            currentIndex += 1
        } else if translation > Metrics.swipeThreshold, currentIndex > 0 {
            currentIndex -= 1
        }
        offsetX = .zero
        layoutCards(animated: true)
    }
        
    private func zPosition(for index: Int, progress: CGFloat) -> CGFloat {
        if index == currentIndex { return 100 }
        if progress > 0, index == currentIndex - 1 { return 95 }
        if progress < 0, index == currentIndex + 1 { return 95 }
        return index > currentIndex ? 60 - CGFloat(index - currentIndex) : 60 - CGFloat(currentIndex - index)
    }
        
    override func layoutSubviews() {
        super.layoutSubviews()
        layoutCards(animated: false)
    }
}
