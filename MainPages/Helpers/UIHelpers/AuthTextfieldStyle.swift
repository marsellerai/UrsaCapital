import UIKit

extension UITextField {
    
    /// Applies a custom style to the text field, including setting a height constraint,
    /// background color, corner radius, and a subtle border.
    func applyCustomStyle() {
        // Set the height constraint to 50 points
        self.heightAnchor.constraint(equalToConstant: 50).isActive = true
        
        // Set the background color and corner radius for a rounded effect
        self.backgroundColor = UIColor(hex: "1A1B2D")
        self.layer.cornerRadius = 25 // Half of the height for a circular effect
        self.layer.masksToBounds = true
        
        // Add a border with a slight stroke
        self.layer.borderColor = UIColor.gray.cgColor
        self.layer.borderWidth = 0.2
    }
}
