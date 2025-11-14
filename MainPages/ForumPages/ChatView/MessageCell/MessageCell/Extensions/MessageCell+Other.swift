import UIKit

extension MessageCell {
    func formatTimestamp(_ date: Date?) -> String {
        guard let date = date else { return "" }
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "en_US_POSIX")
        return formatter.string(from: date)
    }
    
    func setupLabel(_ label: UILabel, withText text: String?, fontStyle: UIFont.TextStyle, textColor: UIColor = .black) {
        label.text = text
        label.font = UIFont.preferredFont(forTextStyle: fontStyle)
        label.textColor = textColor
    }
    
    func updateExtraSpacing() {
        let spacing = hasExtraTopSpacing ? Metrics.extraTop : Metrics.normalTop
            bubbleTopConstraint?.constant = spacing
        bubbleTopConstraint?.constant = spacing
        setNeedsLayout()
    }
    
    func findViewController() -> UIViewController? {
            var responder: UIResponder? = self
            while !(responder is UIViewController) {
                responder = responder?.next
                if responder == nil {
                    break
                }
            }
            return responder as? UIViewController
        }
}
