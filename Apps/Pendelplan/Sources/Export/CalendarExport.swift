import Foundation

/// Kalenderdatei (.ics, RFC 5545) mit den Übergaben und auf Wunsch den Terminen der Kinder. Ortszeit ohne Zeitzone („floating“),
/// damit 16:30 im Kalender immer 16:30 bleibt.
enum CalendarExport {
    /// - Parameters:
    ///   - names: Anzeigename je Elternteil (z. B. „ich“, „Jana“).
    ///   - placeOn: Ort je Tag, wenn sich der Plan im Zeitraum ändert; sonst gilt `place`.
    ///   - events: Termine; eine Reihe steht als einzelne Tage darin. Nur Titel, Tag, Uhrzeit, Kinder und wer sich kümmert,
    ///     nie Notiz oder Mitgabe.
    ///   - children: Kinder; ihre Vornamen stehen im Titel der Einträge.
    ///   - durationMinutes: Länge des Termins.
    static func ics(changeovers: [Changeover], names: ParentNames, place: String,
                    placeOn: ((CivilDay) -> String)? = nil, events: [FamilyEvent] = [], children: [Child] = [], stamp: Date = Date(), durationMinutes: Int = 30) -> String {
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
            let handover = T("ics.summary", names(change.from), names(change.to))
            let summary = title(handover, children: children, ids: nil, parents: [])
            lines.append("SUMMARY:\(escape(summary))")
            let location = placeOn?(change.day) ?? place
            if !location.isEmpty { lines.append("LOCATION:\(escape(location))") }
            lines.append("END:VEVENT")
        }
        for event in events {
            let parents: [String] = event.attending.map { names($0) }
            let summary = title(event.title, children: children, ids: event.childIDs, parents: parents)
            lines += entry(event, summary: summary, stamp: stampText)
        }
        lines.append("END:VCALENDAR")
        return lines.map(fold).joined(separator: "\r\n") + "\r\n"
    }

    /// „Elternabend · Mia · Jana“: Titel, Kinder (ohne Auswahl alle) und wer sich kümmert. Namen, die schon im Titel stehen,
    /// kommen nicht noch einmal.
    static func title(_ title: String, children: [Child], ids: [UUID]?, parents: [String]) -> String {
        let wanted = Set(ids ?? [])
        let kids: [String] = children.filter { wanted.isEmpty || wanted.contains($0.id) }
            .map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines) }
        var parts = [title]
        for group in [kids, parents] {
            let missing = group.filter { !$0.isEmpty && !title.localizedCaseInsensitiveContains($0) }
            if !missing.isEmpty { parts.append(Fmt.list(missing)) }
        }
        return parts.joined(separator: " · ")
    }

    /// Ein Termin: ganztägig als Datum (das Ende ist der Tag danach), sonst mit Uhrzeit. Ohne Ende gilt eine Stunde, bei mehreren
    /// Tagen das Ende des letzten Tages.
    private static func entry(_ event: FamilyEvent, summary: String, stamp: String) -> [String] {
        var lines = ["BEGIN:VEVENT", "UID:\(event.id.uuidString)-\(event.day.compact)@pendelplan", "DTSTAMP:\(stamp)"]
        let last = event.range.end
        if let start = event.startMinutes {
            let given = event.endMinutes.flatMap { last > event.day || $0 > start ? $0 : nil }
            let end = given ?? (last > event.day ? 24 * 60 - 1 : start + 60)
            lines.append("DTSTART:\(event.day.compact)T\(clock(start))00")
            lines.append("DTEND:\(last.adding(days: end / (24 * 60)).compact)T\(clock(end % (24 * 60)))00")
        } else {
            lines.append("DTSTART;VALUE=DATE:\(event.day.compact)")
            lines.append("DTEND;VALUE=DATE:\(last.adding(days: 1).compact)")
        }
        lines.append("SUMMARY:\(escape(summary))")
        lines.append("END:VEVENT")
        return lines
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
    static func writeFile(_ text: String, name: String = T("ics.filename")) -> URL? {
        Exports.write(Data(text.utf8), name: name + ".ics")
    }
}
