import Foundation

/// WW-0196 (Inhaber-Video 9.12.2026, Punkt A3): Zahlen für die Übersicht oben – Anzahl und Wert je Stand, nur aus den
/// eigenen Daten. Wert heißt: bei offenen Teilen der eigene, bestätigte Preis (kein Marktwert, keine Orientierung), bei
/// verkauften der eingetragene Erlös. `fromBoerse` zählt, wie viele davon eine Börse selbst gemeldet hat („laut eBay“);
/// alles andere hat der Nutzer bestätigt. Die Ansicht folgt nach der Wahl des Inhabers unter den Entwürfen.
struct StandOverview: Equatable {
    struct Bucket: Equatable {
        var count = 0
        var value: Double = 0
        /// Teile, deren Stand eine Börse gemeldet hat (Rest: von dir bestätigt bzw. eingetragen).
        var fromBoerse = 0
    }

    /// In Wiederwert, noch an keine Börse übergeben.
    var prepared = Bucket()
    /// An mindestens eine Börse übergeben, online nicht bestätigt.
    var handedOver = Bucket()
    /// Bei mindestens einer Börse online (bestätigt oder gemeldet).
    var online = Bucket()
    /// Verkauft.
    var sold = Bucket()

    struct Entry {
        let best: BoerseStand
        let isSold: Bool
        /// Eigener bestätigter Preis × Stückzahl; `nil` = keiner.
        let ownValue: Double?
        let soldPrice: Double
    }

    static func make(_ entries: [Entry]) -> StandOverview {
        var result = StandOverview()
        for entry in entries {
            let fromBoerse = entry.best.source == .boerse && entry.best.kind >= .online ? 1 : 0
            if entry.isSold {
                result.sold.count += 1
                result.sold.value += max(entry.soldPrice, 0)
                result.sold.fromBoerse += entry.best.kind == .sold ? fromBoerse : 0
                continue
            }
            let value = entry.ownValue ?? 0
            switch entry.best.kind {
            case .online, .sold:
                result.online.count += 1; result.online.value += value; result.online.fromBoerse += fromBoerse
            case .handedOver:
                result.handedOver.count += 1; result.handedOver.value += value
            case .none, .prepared, .removed:
                result.prepared.count += 1; result.prepared.value += value
            }
        }
        return result
    }

    static func make(_ items: [ClosetItem], newSurface: Bool = NewSurface.isOn) -> StandOverview {
        make(items.map { item in
            Entry(best: item.bestStand, isSold: item.stage.isSold,
                  ownValue: Selling.stackPrice(of: item).map { $0.price * Double(ItemQuantity.units(of: item, newSurface: newSurface)) },
                  soldPrice: item.soldPrice)
        })
    }
}

extension ClosetItem {
    /// WW-0196: weitester Stand über alle Börsen („entfernt“ zählt nicht). Älterer Bestand ohne jeden Börsen-Vermerk,
    /// aber „Im Verkauf“: online, von dir bestätigt.
    var bestStand: BoerseStand {
        let stands = Boerse.ID.allCases.map { stand(on: $0) }.filter { $0.kind != .removed }
        if let best = stands.max(by: { $0.kind < $1.kind }), best.kind != .none { return best }
        if stage >= .listed { return BoerseStand(kind: stage.isSold ? .sold : .online, source: .user) }
        return .none
    }
}
