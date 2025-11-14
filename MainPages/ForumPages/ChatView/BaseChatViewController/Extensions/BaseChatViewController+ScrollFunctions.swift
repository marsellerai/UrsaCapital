import UIKit

extension BaseChatViewController {
    // MARK: - Section Header Methods

    func scrollViewWillBeginDragging(_ scrollView: UIScrollView) {
        showSectionHeaders()
        invalidateHeaderTimer()
    }

    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        updateScrollToBottomButtonVisibility()
        
        if scrollView.contentOffset.y != lastContentOffset {
            showSectionHeaders()
            invalidateHeaderTimer()
            lastContentOffset = scrollView.contentOffset.y
        }
    }

    func scrollViewDidEndDragging(_ scrollView: UIScrollView, willDecelerate decelerate: Bool) {
        if !decelerate {
            startHeaderHideTimer()
        }
        lastDirection = 0
        isAnimating = false
    }

    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        startHeaderHideTimer()
    }

    // MARK: - Scroll-to-bottom button

    func updateScrollToBottomButtonVisibility() {
        let visibleBottom = collectionView.contentOffset.y + collectionView.bounds.height
        let distanceToBottom = collectionView.contentSize.height - visibleBottom
        let epsilon: CGFloat = 10
        scrollToBottomButton.isHidden = distanceToBottom <= epsilon
    }

    // MARK: - Header Visibility Control

    private func showSectionHeaders() { animateSectionHeaders(toAlpha: 1.0) }
    private func hideSectionHeaders() { animateSectionHeaders(toAlpha: 0.0) }

    private func animateSectionHeaders(toAlpha alpha: CGFloat) {
        UIView.animate(withDuration: animationDuration) { [weak self] in
            self?.collectionView.visibleSupplementaryViews(ofKind: UICollectionView.elementKindSectionHeader).forEach {
                $0.alpha = alpha
            }
        }
    }

    // MARK: - Timer Handling

    private func startHeaderHideTimer() {
        invalidateHeaderTimer()
        headerTimer = Timer.scheduledTimer(withTimeInterval: headerHideDelay, repeats: false) { [weak self] _ in
            self?.hideSectionHeaders()
        }
    }

    private func invalidateHeaderTimer() {
        headerTimer?.invalidate()
        headerTimer = nil
    }
}
