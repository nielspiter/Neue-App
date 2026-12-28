import Foundation

/// Kalenderdatei (.ics, RFC 5545) mit den Übergaben als Terminen. Ortszeit ohne Zeitzone („floating“),
/// damit 16:30 im Kalender immer 16:30 bleibt.
enum CalendarExport {
    /// - Parameters:
    ///   - names: Anzeigename je Elternteil (z. B. „ich“, „Jana“).
    ///   - placeOn: Ort je Tag, wenn sich der Plan im Zeitraum ändert; sonst gilt `place`.
    ///   - durationMinutes: Länge des Termins.
    static func ics(changeovers: [Changeover], names: ParentNames, place: String,
                    placeOn: ((CivilDay) -> String)? = nil, stamp: Date = Date(), durationMinutes: Int = 30) -> String {
        var lines = [
            "BEGIN:VCALENDAR",
            "VERSION:2.0",
            "PRODID:-//nielspiter//\(Brand.name)//DE",
            "CALSCALE:GREGORIAN",
            "METHOD:PUBLISH"
        ]
        let stampText = utcStamp(stamp)
        for change in changeovers {
            let end = change.minutes + durationMinutes
            let endDay = change.day.adding(days: end / (24 * 60))
            lines.append("BEGIN:VEVENT")
            lines.append("UID:\(change.day.compact)-\(change.to.rawValue)@pendelplan")
            lines.append("DTSTAMP:\(stampText)")
            lines.append("DTSTART:\(change.day.compact)T\(clock(change.minutes))00")
            lines.append("DTEND:\(endDay.compact)T\(clock(end % (24 * 60)))00")
            let summary = T("ics.summary", names(change.from), names(change.to))
            lines.append("SUMMARY:\(escape(summary))")
            let location = placeOn?(change.day) ?? place
            if !location.isEmpty { lines.append("LOCATION:\(escape(location))") }
            lines.append("END:VEVENT")
        }
        lines.append("END:VCALENDAR")
        return lines.map(fold).joined(separator: "\r\n") + "\r\n"
    }

    /// "HHMM" aus Minuten nach Mitternacht.
    static func clock(_ minutes: Int) -> String {
        String(format: "%02d%02d", minutes / 60, minutes % 60)
    }

    static func utcStamp(_ date: Date) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = TimeZone(identifier: "UTC") ?? .current
        let p = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: date)
        return String(format: "%04d%02d%02dT%02d%02d%02dZ", p.year ?? 1970, p.month ?? 1, p.day ?? 1,
                      p.hour ?? 0, p.minute ?? 0, p.second ?? 0)
    }

    /// Sonderzeichen nach RFC 5545 maskieren.
    static func escape(_ text: String) -> String {
        text.replacingOccurrences(of: "\\", with: "\\\\")
            .replacingOccurrences(of: ";", with: "\\;")
            .replacingOccurrences(of: ",", with: "\\,")
            .replacingOccurrences(of: "\r\n", with: "\\n")
            .replacingOccurrences(of: "\n", with: "\\n")
            .replacingOccurrences(of: "\r", with: "\\n")
    }

    /// Zeilen über 75 Byte umbrechen (Fortsetzung beginnt mit Leerzeichen). Gezählt wird in Byte, wie RFC 5545 es
    /// verlangt: Umlaute und polnische Buchstaben brauchen zwei. Zeichen werden nie zerteilt.
    static func fold(_ line: String) -> String {
        guard line.utf8.count > 75 else { return line }
        var parts: [String] = []
        var current = ""
        var size = 0
        for character in line {
            let bytes = String(character).utf8.count
            if size + bytes > 75 {
                parts.append(current)
                current = " "
                size = 1
            }
            current.append(character)
            size += bytes
        }
        parts.append(current)
        return parts.joined(separator: "\r\n")
    }

    /// Schreibt die Datei in den Ordner zum Teilen und gibt die Adresse zurück.
    static func writeFile(_ text: String) -> URL? {
        Exports.write(Data(text.utf8), name: T("ics.filename") + ".ics")
    }
}
