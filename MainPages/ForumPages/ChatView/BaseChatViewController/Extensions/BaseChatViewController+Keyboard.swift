import UIKit

extension BaseChatViewController {
    
    // MARK: - Keyboard-related methods
    
    var isKeyboardDismissing: Bool {
        return collectionView.keyboardDismissMode == .interactive && collectionView.isDragging
    }
    
    func adjustContentInsetForBackdrop() {
        let newInsetBottom = backdrop.frame.height + view.keyboardLayoutGuide.layoutFrame.height
        
        // Guard: выходим если ничего не изменилось
        guard abs(collectionView.contentInset.bottom - newInsetBottom) > 0.5 else { return }
        
        let previousInsetBottom = collectionView.contentInset.bottom
        let previousOffset = collectionView.contentOffset
        
        var insets = collectionView.contentInset
        insets.bottom = newInsetBottom
        collectionView.contentInset = insets
        collectionView.scrollIndicatorInsets = insets
        
        // Компенсируем offset только если не интерактивный dismiss клавиатуры
        if !isKeyboardDismissing {
            let difference = newInsetBottom - previousInsetBottom
            collectionView.contentOffset = CGPoint(x: previousOffset.x, y: previousOffset.y + difference)
        }
    }
    
    @objc func scrollToBottomTapped() {
        
    }
    
    // MARK: - Helper
    func isUserNearBottom(threshold: CGFloat = 100) -> Bool {
        let offsetY       = collectionView.contentOffset.y
        let contentHeight = collectionView.contentSize.height
        let visibleHeight = collectionView.bounds.height
        return contentHeight - (offsetY + visibleHeight) < threshold
    }
    
    @objc func dismissKeyboard() {
        view.endEditing(true)
    }
}
