import Foundation
import PhotoCore

/// Paket WW-0091 (nur mit `NewSurface.isOn`): Preise für mehrere Teile auf einmal senken oder erhöhen. Reine Regeln ohne
/// Oberfläche. Ladenhüter (`Selling.staleSuggestion`, ab 14 Tagen online) bekommen ihren Vorschlag von selbst.
/// Alles bleibt am Teil auf dem Gerät; die Börse erfährt davon erst, wenn der Verkäufer den Preis dort ändert (bis WW-0086).
enum BulkPrice {
    /// Wählbare Änderungen in Prozent.
    static let steps: [Int] = [-15, -10, -5, 5, 10]

    /// Teile, deren Preis sich anpassen lässt: nicht verkauft, mit eigenem Preis größer null.
    static func candidates(_ items: [ClosetItem]) -> [ClosetItem] {
        items.filter { !$0.stage.isSold && $0.askingPrice > 0 }
    }

    /// Neuer Preis nach `percent` Prozent, freundlich gerundet (wie der Ladenhüter-Vorschlag), nie unter 1.
    static func changed(_ price: Double, percent: Int) -> Double {
        guard price > 0 else { return 0 }
        return max(Money.roundedToFriendly(price * (1 + Double(percent) / 100)), 1)
    }

    /// Vorschlag von selbst: Ladenhüter mit ihrem gesenkten Preis.
    static func suggestions(_ items: [ClosetItem], now: Date) -> [UUID: Double] {
        var result: [UUID: Double] = [:]
        for item in candidates(items) {
            if let lower = Selling.staleSuggestion(of: item, now: now) { result[item.id] = lower }
        }
        return result
    }

    /// Neuer Preis eines Teils: eigener Vorschlag (falls gewählt und vorhanden), sonst die Prozent-Änderung.
    static func newPrice(of item: ClosetItem, percent: Int?, suggestion: Double?) -> Double {
        if let suggestion { return suggestion }
        guard let percent else { return item.askingPrice }
        return changed(item.askingPrice, percent: percent)
    }

    /// WW-0106: alter Preis und alte Herkunft eines Teils, für „Rückgängig“.
    struct Before: Equatable {
        let price: Double
        let origin: String
    }

    /// WW-0106: Wie viele Preise ein Tipp auf „Übernehmen“ ändern würde (für den Bestätigungssatz).
    static func pending(in items: [ClosetItem], selected: Set<UUID>, percent: Int?, suggestions: [UUID: Double],
                        useSuggestions: Bool) -> Int {
        candidates(items).filter { item in
            guard selected.contains(item.id) else { return false }
            let price = newPrice(of: item, percent: percent, suggestion: useSuggestions ? suggestions[item.id] : nil)
            return price > 0 && price != item.askingPrice
        }.count
    }

    /// WW-0106: Stand vor dem Übernehmen merken.
    static func snapshot(_ items: [ClosetItem], selected: Set<UUID>) -> [UUID: Before] {
        Dictionary(uniqueKeysWithValues: candidates(items).filter { selected.contains($0.id) }
            .map { ($0.id, Before(price: $0.askingPrice, origin: $0.priceOrigin)) })
    }

    /// WW-0106: „Rückgängig“ stellt die gemerkten Preise wieder her.
    static func undo(_ before: [UUID: Before], in items: [ClosetItem]) {
        for item in items {
            guard let old = before[item.id] else { continue }
            item.askingPrice = old.price
            item.priceOrigin = old.origin
        }
    }

    /// Setzt die neuen Preise. Der Preis gilt danach als vom Verkäufer festgelegt (`own`), wie ein eingetippter.
    /// Gibt zurück, wie viele Teile schon online sind (dort muss der Preis auch bei der Börse geändert werden).
    @discardableResult
    static func apply(to items: [ClosetItem], selected: Set<UUID>, percent: Int?, suggestions: [UUID: Double],
                      useSuggestions: Bool) -> Int {
        var online = 0
        for item in candidates(items) where selected.contains(item.id) {
            let price = newPrice(of: item, percent: percent, suggestion: useSuggestions ? suggestions[item.id] : nil)
            guard price > 0, price != item.askingPrice else { continue }
            item.askingPrice = price
            item.priceOrigin = PriceOrigin.own.rawValue
            if item.stage == .listed { online += 1 }
        }
        return online
    }
}
