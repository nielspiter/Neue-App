import Foundation

/// Kassenzettel „diese Woche verkauft“ auf dem Start (Design-Abstimmung 14.12.2026, Platz 1 Start „Laufband und Etiketten“,
/// eigenes Markenzeichen): die Verkäufe der letzten 7 Tage als Zeilen „Teil · Börse … Preis“, neueste oben, höchstens 5.
/// Nur Anzeige aus den Daten auf diesem iPhone; nur hinter der neuen Oberfläche und dem Grundstil mit eigenen Schriften.
enum SoldReceipt {
    struct Line: Equatable {
        let title: String
        let place: String
        let price: Double
    }

    static let window: TimeInterval = 7 * 24 * 60 * 60
    static let maxLines = 5

    /// Verkauft in den letzten 7 Tagen (nicht in der Zukunft).
    static func isThisWeek(_ soldAt: Date?, now: Date) -> Bool {
        guard let soldAt else { return false }
        return soldAt <= now && now.timeIntervalSince(soldAt) < window
    }

    /// Name der Börse des Verkaufs: zuerst die angegebene, sonst der gewählte Marktplatz; unbekannt = leer.
    static func place(soldPlatformRaw: String, marketplace: String) -> String {
        let raw = soldPlatformRaw.isEmpty ? marketplace : soldPlatformRaw
        guard let id = Boerse.ID(rawValue: raw) else { return "" }
        return Boerse.find(id).name
    }

    static func lines(_ items: [ClosetItem], now: Date) -> [Line] {
        items.filter { $0.stage.isSold && isThisWeek($0.soldAt, now: now) }
            .sorted { ($0.soldAt ?? .distantPast) > ($1.soldAt ?? .distantPast) }
            .prefix(maxLines)
            .map { Line(title: Selling.safeTitle(of: $0), place: place(soldPlatformRaw: $0.soldPlatformRaw, marketplace: $0.marketplace),
                        price: $0.soldPrice) }
    }
}
