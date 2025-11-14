import UIKit
import Firebase

extension BaseChatViewController {
    
    // MARK: - UITextViewDelegate
    func textViewDidChange(_ textView: UITextView) {
        adjustTextViewHeight()
        placeholderLabel.isHidden = !textView.text.isEmpty
        updateSendButtonVisibility(animated: true)
    }

    func textView(_ textView: UITextView,
                  shouldChangeTextIn range: NSRange,
                  replacementText text: String) -> Bool {
        if text == "\n" {
            let trimmed = textView.text.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty {
                sendButtonTapped()
                return false
            }
        }
        return true
    }

    @MainActor
    func adjustTextViewHeight() {
        view.layoutIfNeeded()
        guard textView.bounds.width > 0 else { return }

        let target = CGSize(width: textView.bounds.width, height: .greatestFiniteMagnitude)
        let fitting = textView.sizeThatFits(target).height

        let minH: CGFloat = 36
        let maxH: CGFloat = maxTextViewHeight      
        let clamped = min(max(fitting, minH), maxH)

        textView.isScrollEnabled = fitting > maxH + 1
        textViewHeightConstraint.constant = clamped

        UIView.animate(withDuration: 0.15) {
            self.view.layoutIfNeeded()
        }
    }

    func createLayout() -> UICollectionViewCompositionalLayout {
        let configuration = UICollectionViewCompositionalLayoutConfiguration()
        configuration.scrollDirection = .vertical
        
        return UICollectionViewCompositionalLayout(sectionProvider: { sectionIndex, environment in
            let itemSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(80)
            )
            let item = NSCollectionLayoutItem(layoutSize: itemSize)
            
            let groupSize = NSCollectionLayoutSize(
                widthDimension: .fractionalWidth(1.0),
                heightDimension: .estimated(80)
            )
            let group = NSCollectionLayoutGroup.horizontal(layoutSize: groupSize, subitems: [item])
            
            let section = NSCollectionLayoutSection(group: group)
            section.interGroupSpacing = 0
            section.contentInsets = NSDirectionalEdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0)
            
            return section
        }, configuration: configuration)
    }
    
    func updateSendButtonVisibility(animated: Bool = true) {
        let hasText = !(textView.text?.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ?? true)
        let hasMedia = !pickedMedia.isEmpty
        let shouldShow = hasText || hasMedia
        
        guard sendButton.isHidden == shouldShow else { return }
        
        if animated {
            if shouldShow {
                sendButton.isHidden = false
                UIView.animate(withDuration: 0.3, delay: 0, options: [.curveEaseOut]) {
                    self.sendButton.alpha = 1
                    self.sendButton.transform = CGAffineTransform(scaleX: 1.0, y: 1.0)
                }
            } else {
                UIView.animate(withDuration: 0.2, delay: 0, options: [.curveEaseIn]) {
                    self.sendButton.alpha = 0
                    self.sendButton.transform = CGAffineTransform(scaleX: 0.8, y: 0.8)
                } completion: { _ in
                    self.sendButton.isHidden = true
                    self.sendButton.transform = .identity
                }
            }
        } else {
            sendButton.isHidden = !shouldShow
            sendButton.alpha = shouldShow ? 1 : 0
        }
    }
}
