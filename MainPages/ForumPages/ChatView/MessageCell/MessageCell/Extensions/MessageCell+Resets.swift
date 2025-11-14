import UIKit

extension MessageCell {
    func resetVisibilities() {
        messageLabel.text = ""
        timestampLabel.text = ""
    }
    
    func resetDelegatesProperties() {
        delegate = nil
        isCurrentUser = false
        hasExtraTopSpacing = false
        profileListenerUid = nil
        bubbleBackgroundView.layer.borderWidth = 0
            bubbleBackgroundView.layer.borderColor = nil
    }
}
