import UIKit

extension MessageCell {
    func setupConstraints() {
        messageLabelTopToContainerConstraint = messageLabel.topAnchor.constraint(
            equalTo: bubbleBackgroundView.topAnchor,
            constant: 10
        )
        
        NSLayoutConstraint.activate([
            messageLabel.leadingAnchor.constraint(equalTo: bubbleBackgroundView.leadingAnchor, constant: 10),
            messageLabel.trailingAnchor.constraint(equalTo: bubbleBackgroundView.trailingAnchor, constant: -10),
            messageLabel.bottomAnchor.constraint(equalTo: bubbleBackgroundView.bottomAnchor, constant: -10),

            // Метки/иконки (если используются)
            timestampLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 10),
            timestampLabel.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),

            // Ограничения размеров пузыря
            bubbleBackgroundView.heightAnchor.constraint(greaterThanOrEqualToConstant: 40)
        ])
        
        bubbleTopConstraint = bubbleBackgroundView.topAnchor.constraint(
            equalTo: contentView.topAnchor,
            constant: Metrics.normalTop // 1
        )
        bubbleBottomConstraint = bubbleBackgroundView.bottomAnchor.constraint(
            equalTo: contentView.bottomAnchor,
            constant: -1
        )
        bubbleTopConstraint?.isActive = true
        bubbleBottomConstraint?.isActive = true

        leadingConstraint  = bubbleBackgroundView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 4)
        trailingConstraint = bubbleBackgroundView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -4)
        
        maximumWidthConstraint = bubbleBackgroundView.widthAnchor.constraint(
            lessThanOrEqualTo: contentView.widthAnchor,
            multiplier: 0.75
        )
        maximumWidthConstraint.isActive = true
    }

    func setBubbleConstraints(isCurrentUser: Bool) {
        leadingConstraint?.isActive  = !isCurrentUser
        trailingConstraint?.isActive =  isCurrentUser
    }

    // MARK: - reuse helper
    func resetConstraints() {
        NSLayoutConstraint.deactivate([leadingConstraint, trailingConstraint].compactMap { $0 })
    }
}
