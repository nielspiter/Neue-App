import StoreKit
import PhotoCore

/// Die beiden Angebote mit dem Preis, den Apple abbucht. Beispielpreise gibt es nur auf Bildschirmfotos.
@MainActor
struct Offers {
    struct Offer {
        let product: Product?
        let price: String
    }
    let lifetime: Offer?
    let year: Offer?

    init(_ purchases: Purchases) {
        lifetime = Self.offer(purchases.lifetime, sample: 19.99)
        year = Self.offer(purchases.yearly, sample: purchases.config.sampleYearlyPrice)
    }

    private static func offer(_ product: Product?, sample: Double) -> Offer? {
        if let product { return Offer(product: product, price: product.displayPrice) }
        return ShotArgs.isActive && !ShotArgs.has("noprice") ? Offer(product: nil, price: sample.money()) : nil
    }
}
