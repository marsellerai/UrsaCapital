import UIKit

class CustomButton: UIButton {

    private let gradientBorderLayer = CAGradientLayer()

    /// Initializes and returns a newly allocated button object with the specified frame rectangle.
    override init(frame: CGRect) {
        super.init(frame: frame)
        setupButtonStyle()
    }

    /// Initializes and returns a button object from data in a given unarchiver.
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setupButtonStyle()
    }

    /// Sets up the initial style and appearance of the button with a solid background and corner style.
    private func setupButtonStyle() {
        var config = UIButton.Configuration.filled()

        // Use a solid background color instead of a gradient
        config.background.backgroundColor = UIColor(hex: "#212121").withAlphaComponent(0.5)
        config.contentInsets = NSDirectionalEdgeInsets(top: 16, leading: 16, bottom: 16, trailing: 16)
        config.baseForegroundColor = .white // Text/icon color
        config.cornerStyle = .capsule

        self.configuration = config
    }

    /// Lays out subviews and updates the gradient border.
    override func layoutSubviews() {
        super.layoutSubviews()
        setupGradientBorder()
        gradientBorderLayer.frame = self.bounds
        gradientBorderLayer.cornerRadius = self.frame.height / 2
        if let shapeLayer = gradientBorderLayer.mask as? CAShapeLayer {
            shapeLayer.path = UIBezierPath(roundedRect: self.bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: self.frame.height / 2).cgPath
        }
    }

    /// Sets up a gradient border around the button, keeping the original gradient stroke.
    private func setupGradientBorder() {
        guard self.bounds.width > 0 && self.bounds.height > 0 else {
            print("Invalid bounds detected in setupGradientBorder")
            return
        }

        gradientBorderLayer.frame = self.bounds
        gradientBorderLayer.colors = [UIColor.white.cgColor, UIColor.systemGray3.cgColor] 
        gradientBorderLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientBorderLayer.endPoint = CGPoint(x: 0.5, y: 1)

        let shapeLayer = CAShapeLayer()
        shapeLayer.lineWidth = 1
        shapeLayer.path = UIBezierPath(roundedRect: self.bounds.insetBy(dx: 0.5, dy: 0.5), cornerRadius: self.frame.height / 2).cgPath
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = UIColor.black.cgColor
        gradientBorderLayer.mask = shapeLayer

        // Ensure the border layer is only added once
        if gradientBorderLayer.superlayer == nil {
            self.layer.addSublayer(gradientBorderLayer)
        }
    }
}

#if DEBUG
import SwiftUI

struct CustomButton_Previews: PreviewProvider {
    static var previews: some View {
        CustomButton(frame: CGRect(x: 0, y: 0, width: 200, height: 50))
            .toPreview()
            .frame(width: 200, height: 50)
    }
}
#endif
