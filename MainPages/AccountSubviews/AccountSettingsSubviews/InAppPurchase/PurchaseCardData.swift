import Foundation

/// A class responsible for generating and providing purchase card data.
class PurchaseCardData {
    
    /// Retrieves a list of purchase cards, each representing a course that can be purchased.
    /// - Returns: An array of `PurchaseCard` objects, each containing information about a course.
    static func getPurchaseCards() -> [PurchaseCard] {
        let purchaseManager = PurchaseManager.shared
        let isBasicPurchased = UserDefaults.standard.bool(forKey: "basic")
        let isPremiumPurchased = UserDefaults.standard.bool(forKey: "premium")
        
        return [
            PurchaseCard(
                title: "Basic Course",
                subTitle: "149$",
                description: "Basic course description here.",
                productIdentifier: "basic",
                isPurchased: isBasicPurchased,
                action: {
                    if let product = purchaseManager.product(forIdentifier: "basic") {
                        purchaseManager.buyProduct(product)
                    }
                }
            ),
            PurchaseCard(
                title: "Premium Course",
                subTitle: "449$",
                description: "Premium course description here.",
                productIdentifier: "premium",
                isPurchased: isPremiumPurchased,
                action: {
                    if let product = purchaseManager.product(forIdentifier: "premium") {
                        purchaseManager.buyProduct(product)
                    }
                }
            )
        ]
    }
}
