import Foundation
import UIKit

struct Constants {
    enum MessageType: String { case general, privateMessage }
    
    enum UserType: String {
        case specialist = "specialist"
        case regular = "regular"
    }
    enum UserStatus: String {
        case active = "active"
        case inactive = "inactive"
    }
}

extension Notification.Name {
    static let userProfileDidUpdate = Notification.Name("userProfileDidUpdate")
}
