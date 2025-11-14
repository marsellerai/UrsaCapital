import StoreKit
import Firebase
import CoreData
import UIKit

@available(iOS 15.0, *)
class PurchaseManager: NSObject {
    static let shared = PurchaseManager()

    private(set) var products: [Product] = []
    private var updatesTask: Task<Void, Never>?

    /// Initializes the `PurchaseManager` singleton instance.
    /// Starts observing StoreKit 2 transaction updates and fetches available products.
    override private init() {
        super.init()
        startObservingTransactions()
        fetchProducts()
    }

    deinit {
        updatesTask?.cancel()
        updatesTask = nil
    }

    /// Fetches available products from the App Store using StoreKit 2.
    func fetchProducts() {
        Task {
            do {
                let identifiers = ["basic", "premium"]
                let fetched = try await Product.products(for: identifiers)
                // Keep the order consistent with identifiers if desired
                self.products = identifiers.compactMap { id in
                    fetched.first(where: { $0.id == id })
                }
                for product in self.products {
                    print("Product fetched: \(product.id) - \(product.displayName)")
                }
            } catch {
                print("Failed to fetch products: \(error.localizedDescription)")
            }
        }
    }

    /// Initiates the purchase of a specified product (StoreKit 2).
    /// - Parameter product: The StoreKit 2 product to be purchased.
    func buyProduct(_ product: Product) {
        Task {
            do {
                let result = try await product.purchase()
                switch result {
                case .success(let verification):
                    // Verify the transaction
                    let transaction = try PurchaseManager.checkVerified(verification)
                    let productIdentifier = transaction.productID
                    print("Purchase successful for product: \(productIdentifier)")

                    // Update your user state and notify UI
                    PurchaseManager.updateUserStatus(for: productIdentifier)

                    DispatchQueue.main.async {
                        NotificationCenter.default.post(
                            name: NSNotification.Name("PurchaseCompleted"),
                            object: nil,
                            userInfo: ["productIdentifier": productIdentifier]
                        )

                        let alert = UIAlertController(
                            title: "Purchase Successful",
                            message: "You have successfully purchased the \(productIdentifier).",
                            preferredStyle: .alert
                        )
                        alert.addAction(UIAlertAction(title: "OK", style: .default))
                        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                           let rootViewController = windowScene.windows.first?.rootViewController {
                            rootViewController.present(alert, animated: true)
                        }
                    }

                    // Finish the transaction in StoreKit 2
                    await transaction.finish()

                case .pending:
                    print("Purchase pending for product: \(product.id)")

                case .userCancelled:
                    print("User cancelled purchase for product: \(product.id)")

                @unknown default:
                    print("Unknown purchase result for product: \(product.id)")
                }
            } catch {
                DispatchQueue.main.async {
                    let alert = UIAlertController(
                        title: "Purchase Failed",
                        message: error.localizedDescription,
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let rootViewController = windowScene.windows.first?.rootViewController {
                        rootViewController.present(alert, animated: true)
                    }
                }
            }
        }
    }

    /// Restores previously completed purchases for the current user using StoreKit 2.
    /// This triggers Transaction.updates and also iterates current entitlements to update state.
    func restorePurchases() {
        Task {
            do {
                try await AppStore.sync()

                // Optionally evaluate current entitlements after sync
                for await result in Transaction.currentEntitlements {
                    if let transaction = try? PurchaseManager.checkVerified(result) {
                        let productIdentifier = transaction.productID
                        // Optional: Validate against your backend/Firestore if you want parity with previous logic
                        PurchaseManager.updateUserStatus(for: productIdentifier)
                        DispatchQueue.main.async {
                            NotificationCenter.default.post(
                                name: NSNotification.Name("PurchaseRestored"),
                                object: nil,
                                userInfo: ["productIdentifier": productIdentifier]
                            )
                            PurchaseManager.showRestoreSuccessAlert(for: productIdentifier)
                        }
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    let alert = UIAlertController(
                        title: "Restore Failed",
                        message: error.localizedDescription,
                        preferredStyle: .alert
                    )
                    alert.addAction(UIAlertAction(title: "OK", style: .default))
                    if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                       let rootViewController = windowScene.windows.first?.rootViewController {
                        rootViewController.present(alert, animated: true)
                    }
                }
            }
        }
    }

    /// Starts observing StoreKit 2 transaction updates.
    private func startObservingTransactions() {
        updatesTask = Task.detached(priority: .background) {
            for await update in Transaction.updates {
                do {
                    let transaction = try PurchaseManager.checkVerified(update)
                    let productIdentifier = transaction.productID
                    print("Transaction update received for product: \(productIdentifier)")

                    // Update user state and notify UI for any completed transaction
                    PurchaseManager.updateUserStatus(for: productIdentifier)
                    await transaction.finish()

                    DispatchQueue.main.async {
                        NotificationCenter.default.post(
                            name: NSNotification.Name("PurchaseCompleted"),
                            object: nil,
                            userInfo: ["productIdentifier": productIdentifier]
                        )
                    }
                } catch {
                    print("Unverified transaction update: \(error.localizedDescription)")
                }
            }
        }
    }

    /// Shows an alert indicating the successful restoration of a purchase.
    /// - Parameter productIdentifier: The identifier of the restored product.
    private static func showRestoreSuccessAlert(for productIdentifier: String) {
        let alert = UIAlertController(
            title: "Restore Successful",
            message: "Your previous purchase has been restored.",
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(title: "OK", style: .default))

        if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
           let rootViewController = windowScene.windows.first?.rootViewController {
            rootViewController.present(alert, animated: true)
        }
    }

    /// Handles failed purchase transactions (StoreKit 2 path uses thrown errors).
    /// This helper can be used if you centralize error presentation.
    private static func showPurchaseFailureAlert(message: String) {
        DispatchQueue.main.async {
            let alert = UIAlertController(title: "Purchase Failed", message: message, preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            if let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
               let rootViewController = windowScene.windows.first?.rootViewController {
                rootViewController.present(alert, animated: true)
            }
        }
    }

    /// Updates the user's status and records the purchased product.
    /// Updates both Firestore and Core Data with the new status.
    /// - Parameter productIdentifier: The identifier of the purchased product.
    private static func updateUserStatus(for productIdentifier: String) {
        var newStatus: String?
        if productIdentifier == "basic" {
            newStatus = "basic"
        } else if productIdentifier == "premium" {
            newStatus = "premium"
        }

        if let newStatus = newStatus, let uid = Auth.auth().currentUser?.uid {
            let db = Firestore.firestore()
            db.collection("users").document(uid).updateData([
                "userStatus": newStatus,
                "purchasedProducts": FieldValue.arrayUnion([productIdentifier])
            ]) { error in
                if let error = error {
                    print("Error updating userStatus in Firestore: \(error)")
                } else {
                    print("UserStatus and purchased products updated successfully in Firestore.")
                }
            }

            // Update Core Data
            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else { return }
            let managedContext = appDelegate.persistentContainer.viewContext
            let fetchRequest: NSFetchRequest<NSManagedObject> = NSFetchRequest(entityName: "User")

            do {
                let users = try managedContext.fetch(fetchRequest)
                if let user = users.first {
                    user.setValue(newStatus, forKey: "userStatus")
                    try managedContext.save()
                    print("UserStatus updated successfully in Core Data.")
                }
            } catch let error as NSError {
                print("Could not fetch or save. \(error), \(error.userInfo)")
            }
        }
    }

    /// Retrieves a product by its identifier.
    /// - Parameter identifier: The product identifier.
    /// - Returns: The product matching the identifier, or `nil` if not found.
    func product(forIdentifier identifier: String) -> Product? {
        return products.first(where: { $0.id == identifier })
    }
}

@available(iOS 15.0, *)
private extension PurchaseManager {
    // Verify StoreKit 2 transaction
    static func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .unverified(_, let error):
            throw error
        case .verified(let safe):
            return safe
        }
    }
}

/// Non-StoreKit data used elsewhere in the UI
struct PurchaseCard {
    let title: String
    let subTitle: String
    let description: String
    let productIdentifier: String
    let isPurchased: Bool
    let action: () -> Void
}
