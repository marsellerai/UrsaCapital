import UIKit
import SwiftUI

extension UITextField {
    func setLeftPaddingPoints(_ amount: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.leftView = paddingView
        self.leftViewMode = .always
    }

    func setRightPaddingPoints(_ amount: CGFloat) {
        let paddingView = UIView(frame: CGRect(x: 0, y: 0, width: amount, height: self.frame.size.height))
        self.rightView = paddingView
        self.rightViewMode = .always
    }
}

extension UIViewController {
    func showAlert(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "OK", style: .default, handler: nil))
        present(alertController, animated: true, completion: nil)
    }
}

extension UIColor {
    convenience init(hex: String) {
        let rgba = UIColor.rgbaValues(from: hex)
        self.init(
            red: CGFloat(rgba.r) / 255,
            green: CGFloat(rgba.g) / 255,
            blue: CGFloat(rgba.b) / 255,
            alpha: CGFloat(rgba.a) / 255
        )
    }

    static func rgbaValues(from hex: String) -> (r: UInt64, g: UInt64, b: UInt64, a: UInt64) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        switch hex.count {
        case 3:
            return (r: (int >> 8) * 17, g: (int >> 4 & 0xF) * 17, b: (int & 0xF) * 17, a: 255)
        case 6:
            return (r: int >> 16, g: int >> 8 & 0xFF, b: int & 0xFF, a: 255)
        case 8:
            return (r: int >> 16 & 0xFF, g: int >> 8 & 0xFF, b: int & 0xFF, a: int >> 24)
        default:
            return (r: 0, g: 0, b: 0, a: 255)
        }
    }
}

extension Color {
    init(hex: String) {
        let rgba = UIColor.rgbaValues(from: hex)
        self.init(
            .sRGB,
            red: Double(rgba.r) / 255,
            green: Double(rgba.g) / 255,
            blue: Double(rgba.b) / 255,
            opacity: Double(rgba.a) / 255
        )
    }
}
