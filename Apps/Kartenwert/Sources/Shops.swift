import Foundation
import PhotoCore

/// Marktplätze passend zum Land des iPhones: Wer in Frankreich verkauft, landet nicht auf der deutschen Seite. Gibt es für ein Land keine
/// eigene Seite, zählt die Sprache der App.
enum Shops {
    private static let ebayByRegion = [
        "DE": "ebay.de", "AT": "ebay.at", "CH": "ebay.ch", "GB": "ebay.co.uk", "IE": "ebay.ie", "FR": "ebay.fr", "ES": "ebay.es",
        "IT": "ebay.it", "NL": "ebay.nl", "PL": "ebay.pl", "US": "ebay.com", "CA": "ebay.ca", "AU": "ebay.com.au"
    ]
    private static let ebayByLanguage = ["de": "ebay.de", "fr": "ebay.fr", "es": "ebay.es", "it": "ebay.it", "nl": "ebay.nl", "pl": "ebay.pl"]

    static var region: String? { Locale.current.region?.identifier }

    static func ebayHost(region: String?, language: String) -> String {
        region.flatMap { ebayByRegion[$0] } ?? ebayByLanguage[language] ?? "ebay.com"
    }

    static func ebay(region: String? = Shops.region, language: String = AppLang.current()) -> Marketplace {
        let base = Marketplaces.ebay, host = "https://www." + ebayHost(region: region, language: language)
        return Marketplace(id: base.id, name: base.name, systemImage: base.systemImage, tint: base.tint, fee: base.fee,
                           buyerPaysShipping: base.buyerPaysShipping,
                           searchURLTemplate: host + "/sch/i.html?_nkw={q}&LH_Sold=1&LH_Complete=1", sellURL: URL(string: host + "/sl/sell"))
    }

    /// Cardmarket gibt es in fünf Sprachen, sonst auf Englisch.
    static func cardmarket(language: String = AppLang.current()) -> Marketplace {
        let base = Marketplaces.cardmarket, page = ["de", "en", "fr", "es", "it"].contains(language) ? language : "en"
        return Marketplace(id: base.id, name: base.name, systemImage: base.systemImage, tint: base.tint, fee: base.fee,
                           buyerPaysShipping: base.buyerPaysShipping,
                           searchURLTemplate: "https://www.cardmarket.com/" + page + "/Search?searchString={q}")
    }

    /// Wo man eine Karte anbieten kann. Kleinanzeigen gibt es nur in Deutschland.
    static func forCards(region: String? = Shops.region, language: String = AppLang.current()) -> [Marketplace] {
        [cardmarket(language: language), ebay(region: region, language: language)] + (region == "DE" ? [Marketplaces.kleinanzeigen] : [])
    }
}
