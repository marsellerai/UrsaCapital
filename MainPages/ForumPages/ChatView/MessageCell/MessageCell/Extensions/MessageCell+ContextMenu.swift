import UIKit
import Firebase

// MARK: - UIContextMenuInteractionDelegate

extension MessageCell: UIContextMenuInteractionDelegate {
    func contextMenuInteraction(_ interaction: UIContextMenuInteraction, configurationForMenuAtLocation location: CGPoint) -> UIContextMenuConfiguration? {
        return UIContextMenuConfiguration(identifier: nil, previewProvider: nil) { _ in
            var actions: [UIAction] = []
            
            let replyAction = UIAction(title: "Reply", image: UIImage(systemName: "arrowshape.turn.up.left")) { [weak self] _ in
                guard self != nil else { return }
                
            }
            actions.append(replyAction)
            
            if self.isCurrentUser {
                let editAction = UIAction(title: "Edit", image: UIImage(systemName: "pencil")) { _ in
                    // Handle edit action
                }
                actions.append(editAction)
            } else {
                let reportAction = UIAction(title: "Report", image: UIImage(systemName: "exclamationmark.bubble.fill")) { _ in
                    // Handle report action
                }
                actions.append(reportAction)
            }
            
            let copyAction = UIAction(title: "Copy", image: UIImage(systemName: "doc.on.doc")) { [weak self] _ in
                guard let self = self else { return }
                UIPasteboard.general.string = self.messageLabel.text
            }
            actions.append(copyAction)
            
            if self.isCurrentUser {
                        let selectAction = UIAction(title: "Select", image: UIImage(systemName: "checkmark.circle")) { [weak self] _ in
                            guard self != nil else { return }
                            
                        }
                        actions.append(selectAction)
                    }
            
            if self.isCurrentUser {
                let deleteAction = UIAction(title: "Delete", image: UIImage(systemName: "trash"), attributes: .destructive) { [weak self] _ in
                    guard let self = self else { return }
                    self.showDeleteConfirmationAlert()
                }
                actions.append(deleteAction)
            }
            let senderName = self.nameLabel.text ?? "Unknown"
            return UIMenu(
                title: "Message from \(senderName)",
                options: .displayInline,
                children: actions
            )
        }
    }
    
    private func showDeleteConfirmationAlert() {
        let alert = UIAlertController(title: "Delete Message", message: "Are you sure you want to delete this message?", preferredStyle: .alert)
        let deleteAction = UIAlertAction(title: "Delete", style: .destructive) { [weak self] _ in
            guard self != nil else { return }
            
        }
        let cancelAction = UIAlertAction(title: "Cancel", style: .cancel, handler: nil)
        
        alert.addAction(deleteAction)
        alert.addAction(cancelAction)
        
        if let viewController = findViewController() {
            viewController.present(alert, animated: true, completion: nil)
        } else {
            print("Unable to find view controller to present alert")
        }
    }
}
