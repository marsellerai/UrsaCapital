import UIKit
import SwiftUI

/// A view controller that displays a SwiftUI view (`AuthTheme`) as its background,
/// while allowing the addition of other UIKit components or layers on top.
class CircleAnimationViewController: UIViewController {

    /// Called after the view controller's view has been loaded into memory.
    /// Sets up the background using a SwiftUI view embedded in a `UIHostingController`.
    override func viewDidLoad() {
        super.viewDidLoad()

        setupBackground()
        // You can add other UIKit components or layers on top if needed
    }

    /// Configures the view controller's background by embedding a SwiftUI view (`AuthTheme`)
    /// in a `UIHostingController` and adding it as a subview.
    private func setupBackground() {
        // Create the SwiftUI view
        let swiftUIView = AuthTheme()

        // Embed the SwiftUI view in a UIHostingController
        let hostingController = UIHostingController(rootView: swiftUIView)
        
        // Add the hosting controller's view as a subview
        addChild(hostingController)
        view.addSubview(hostingController.view)
        hostingController.didMove(toParent: self)

        // Set the SwiftUI view to fill the entire view controller's view
        hostingController.view.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            hostingController.view.topAnchor.constraint(equalTo: view.topAnchor),
            hostingController.view.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            hostingController.view.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            hostingController.view.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }
}

// Use this ViewController in your UIKit-based app
let viewController = CircleAnimationViewController()
// Add viewController to your app's window or navigation controller
