import Foundation

/// Ort eines neuen Eintrags und woher er kommt. Ohne brauchbaren Ort gibt es `nil`: Dann muss der Nutzer ihn auf der Karte wählen –
/// nie wird still ein Beispiel-Ort gespeichert.
struct EntryPlace: Equatable {
    enum Source: Equatable { case picked, stored, seat, here, mapCenter }

    var coord: Coord
    var source: Source

    /// So weit außerhalb der Grenze gilt der eigene Standort noch als „im Revier“; weiter weg (zu Hause) wird er nicht übernommen.
    static let nearMeters = 500.0

    /// Reihenfolge: im Formular gewählt · schon gespeichert · Sitz · auf der Karte gedrückt · eigener Standort (im Revier) · Kartenmitte.
    static func resolve(picked: Coord? = nil, stored: Coord? = nil, seat: Coord? = nil, pressed: Coord? = nil,
                        here: Coord?, mapCenter: Coord?, boundaries: [[Coord]]) -> EntryPlace? {
        if let picked { return EntryPlace(coord: picked, source: .picked) }
        if let stored { return EntryPlace(coord: stored, source: .stored) }
        if let seat { return EntryPlace(coord: seat, source: .seat) }
        if let pressed { return EntryPlace(coord: pressed, source: .picked) }
        if let here, isNear(here, boundaries) { return EntryPlace(coord: here, source: .here) }
        if let mapCenter { return EntryPlace(coord: mapCenter, source: .mapCenter) }
        return nil
    }

    private static func isNear(_ p: Coord, _ boundaries: [[Coord]]) -> Bool {
        let drawn = boundaries.filter { $0.count >= 3 }
        return drawn.isEmpty || drawn.contains { Geo.contains($0, p) || Geo.distance(toBoundary: $0, p) <= nearMeters }
    }

    var title: String {
        switch source {
        case .picked: return T("place.picked")
        case .stored: return T("place.stored")
        case .seat: return T("form.seat")
        case .here: return T("place.here")
        case .mapCenter: return T("place.center")
        }
    }
}

extension Coord {
    /// „50,5050° N · 9,2400° O“ in der gewählten Sprache.
    var text: String {
        let f = FloatingPointFormatStyle<Double>(locale: LanguageChoice.locale).precision(.fractionLength(4))
        return "\(abs(lat).formatted(f))° \(lat >= 0 ? WindDir.n.title : WindDir.s.title) · \(abs(lon).formatted(f))° \(lon >= 0 ? WindDir.e.title : WindDir.w.title)"
    }
}
