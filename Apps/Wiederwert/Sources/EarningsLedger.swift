import Foundation

/// WW-0200 (Inhaber-Video 9.12.2026, Punkt D; Entscheidung Wiederwert-Strang 22:14): Einnahmen als reine Rechnung, ohne
/// Sparziel. Nur aus eigenen Angaben (Verkauf eingetragen) bzw. „laut <Börse>“, wenn eine Börse den Verkauf gemeldet hat
/// (heute nur der vorbereitete eBay-Weg). Zeitangaben nur, wenn „online seit“ (`listedAt`) UND „verkauft am“ (`soldAt`)
/// beide da sind; Teile ohne beide zählen dort nicht mit. Der Sparziel-Ring bleibt, bis der Inhaber gewählt hat; die Ansicht
/// folgt danach.
struct EarningsLedger: Equatable {
    struct PerBoerse: Equatable {
        var boerse: String
        var revenue: Double = 0
        var count = 0
        /// Anzahl der Verkäufe, die die Börse gemeldet hat (Rest: von dir eingetragen).
        var fromBoerse = 0
    }

    struct Fastest: Equatable {
        var itemID: UUID
        var days: Int
    }

    var revenue: Double = 0
    var soldCount = 0
    /// Erlös je verkaufter Sache (nur Verkäufe mit Betrag); `nil` ohne solche Verkäufe.
    var averagePerItem: Double?
    /// Je Börse, größter Erlös zuerst; ohne bekannte Börse unter „“ (leer).
    var perBoerse: [PerBoerse] = []
    /// Schnellster Verkauf in Tagen von „online“ bis „verkauft“; `nil`, wenn kein Teil beide Zeitpunkte hat.
    var fastest: Fastest?

    struct Entry {
        let id: UUID
        let soldPrice: Double
        let soldAt: Date?
        let listedAt: Date?
        /// Börse des Verkaufs (`soldPlatformRaw`), leer = unbekannt.
        let boerse: String
        let reportedByBoerse: Bool
    }

    static func make(_ entries: [Entry], calendar: Calendar = .current) -> EarningsLedger {
        var ledger = EarningsLedger()
        var byBoerse: [String: PerBoerse] = [:]
        var amounts: [Double] = []
        for entry in entries {
            ledger.soldCount += 1
            let amount = max(entry.soldPrice, 0)
            ledger.revenue += amount
            amounts.append(amount)
            var row = byBoerse[entry.boerse] ?? PerBoerse(boerse: entry.boerse)
            row.revenue += amount
            row.count += 1
            if entry.reportedByBoerse { row.fromBoerse += 1 }
            byBoerse[entry.boerse] = row
            if let listed = entry.listedAt, let sold = entry.soldAt, sold >= listed,
               let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: listed),
                                                  to: calendar.startOfDay(for: sold)).day {
                if ledger.fastest.map({ days < $0.days }) ?? true { ledger.fastest = Fastest(itemID: entry.id, days: days) }
            }
        }
        // WW-0261 (Q1): dieselbe Regel wie die Kachel „Ø pro Teil“ mit `PreviewFlag.earnings` (eine Funktion).
        ledger.averagePerItem = EarningsOne.averagePerSale(amounts)
        ledger.perBoerse = byBoerse.values.sorted { ($0.revenue, $1.boerse) > ($1.revenue, $0.boerse) }
        return ledger
    }

    static func make(_ items: [ClosetItem]) -> EarningsLedger {
        make(items.filter { $0.stage.isSold }.map { item -> Entry in
            let id = Boerse.ID(rawValue: item.soldPlatformRaw)
            let reported = id.map { item.stand(on: $0) == BoerseStand(kind: .sold, source: .boerse) } ?? false
            return Entry(id: item.id, soldPrice: item.soldPrice, soldAt: item.soldAt, listedAt: item.listedAt,
                         boerse: item.soldPlatformRaw, reportedByBoerse: reported)
        })
    }

    /// „Seit n Tagen online“ nur mit `listedAt`; sonst `nil` (keine Zahl).
    static func daysOnline(listedAt: Date?, now: Date, calendar: Calendar = .current) -> Int? {
        guard let listedAt, now >= listedAt else { return nil }
        return calendar.dateComponents([.day], from: calendar.startOfDay(for: listedAt), to: calendar.startOfDay(for: now)).day
    }
}
