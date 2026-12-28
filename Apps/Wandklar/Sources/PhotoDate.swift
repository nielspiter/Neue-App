import Foundation

/// Aufnahmedatum eines Fotos mit seiner Herkunft. Ohne Herkunft ist nur bekannt, wann das Foto gespeichert wurde.
struct PhotoDate: Equatable {
    enum Source: String {
        /// Gerade eben aufgenommen, vom Nutzer bestätigt.
        case camera
        /// Aus den Angaben im Foto gelesen und dem Nutzer gezeigt.
        case exif
        /// Vom Nutzer eingetragen.
        case user
    }

    var date: Date
    var source: Source

    /// Liest das Datum aus den Angaben im Foto („2026:10:12 18:03:20“, dazu falls vorhanden „+02:00“).
    /// Unmögliche Angaben (Zukunft, vor 2000) gelten als fehlend: Dann fragt die App.
    init?(original: String?, offset: String? = nil, now: Date = .now, timeZone: TimeZone = .current) {
        guard let original else { return nil }
        let parser = DateFormatter()
        parser.locale = Locale(identifier: "en_US_POSIX")
        parser.calendar = Calendar(identifier: .gregorian)
        parser.timeZone = timeZone
        parser.isLenient = false
        parser.dateFormat = "yyyy:MM:dd HH:mm:ss"
        var text = original.trimmingCharacters(in: .whitespacesAndNewlines)
        if let offset = offset?.trimmingCharacters(in: .whitespaces), !offset.isEmpty {
            parser.dateFormat = "yyyy:MM:dd HH:mm:ssxxx"
            text += offset
        }
        guard let date = parser.date(from: text), date <= now.addingTimeInterval(3600), date.timeIntervalSince1970 > 946_684_800 else { return nil }
        self.init(date: date, source: .exif)
    }

    /// Vom Nutzer gewählter Tag. Erst die Wahl selbst ergibt ein Datum; „an einem anderen Tag“ allein trägt nichts ein.
    static func chosen(_ day: Date?) -> PhotoDate? { day.map { PhotoDate(date: $0, source: .user) } }

    init(date: Date, source: Source) {
        self.date = date
        self.source = source
    }
}
