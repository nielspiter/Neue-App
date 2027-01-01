import Foundation

/// Dateien zum Teilen liegen in einem eigenen Zwischenordner und werden beim Löschen aller Daten mit entfernt.
enum ShareFiles {
    static var folder: URL { FileManager.default.temporaryDirectory.appendingPathComponent("teilen", isDirectory: true) }

    static func write(_ data: Data, name: String) -> URL? {
        do {
            try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
            let url = folder.appendingPathComponent(name)
            try data.write(to: url, options: .atomic)
            return url
        } catch {
            return nil
        }
    }

    /// Protokoll und Tabelle frisch schreiben. Das Protokoll enthält nur bestätigte Nächte, die Tabelle alles. Ohne Einträge wird der Ordner geleert, damit nichts Gelöschtes liegen bleibt.
    static func prepare(_ nights: [Night]) -> (log: URL?, table: URL?) {
        guard !nights.isEmpty else {
            clear()
            return (nil, nil)
        }
        let counted = nights.counted.map(\.facts)
        // Kein altes Protokoll liegen lassen, wenn die letzte ganze Nacht gelöscht ist.
        if counted.isEmpty { clear() }
        return (counted.isEmpty ? nil : SleepProtocol.file(counted, left: SleepProtocol.left(nights)), NightTable.file(nights))
    }

    /// Was in den Dateien steht. Ändert sich davon etwas, müssen sie neu geschrieben werden, auch wenn die Zahl der Nächte gleich bleibt.
    struct Entry: Equatable {
        let id: UUID
        let facts: NightFacts
        let bedtimeIsOpen: Bool
        let wakeTimeIsOpen: Bool
        let memo: String
    }

    static func contents(_ nights: [Night]) -> [Entry] {
        nights.map { night in
            Entry(id: night.id, facts: night.facts, bedtimeIsOpen: night.bedtimeIsOpen, wakeTimeIsOpen: night.wakeTimeIsOpen, memo: night.memo)
        }
    }

    /// Was die Protokoll-Zeile unter „Ich“ tut. `failed` = mit Plus, aber die Datei fehlt: noch einmal versuchen und es sagen, nie zur Bezahlseite.
    enum LogRow: Equatable { case empty, share(URL), failed, locked }

    static func logRow(hasNights: Bool, hasAccess: Bool, file: URL?) -> LogRow {
        guard hasNights else { return .empty }
        guard hasAccess else { return .locked }
        return file.map { .share($0) } ?? .failed
    }

    static func clear() { try? FileManager.default.removeItem(at: folder) }
}

/// Alle Einträge als Tabelle (CSV), gratis: Sie gehören dem Nutzer. Auch Schläfchen und unvollständige Nächte stehen darin; was die App nur
/// vermutet, bleibt leer. Uhrzeiten gelten am Ort der Nacht.
enum NightTable {
    static func csv(_ nights: [Night], timeZone: TimeZone = .current) -> String {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.calendar = Calendar(identifier: .gregorian)
        format.dateFormat = "yyyy-MM-dd HH:mm"
        func clock(_ date: Date, _ zone: TimeZone?) -> String {
            format.timeZone = zone ?? timeZone
            return format.string(from: date)
        }
        var lines = [[T("pdf.col.bed"), T("pdf.col.wake"), T("csv.inbed"), T("pdf.col.feeling"), T("morning.latency"),
                      T("morning.wakeups"), T("morning.evening"), T("csv.kind"), T("csv.zone"), T("morning.memo")]]
        let naps = nights.napIDs
        for night in nights.sorted(by: { $0.bedtime < $1.bedtime }) {
            let facts = night.facts
            let bed = night.bedtimeIsOpen ? "" : clock(night.bedtime, facts.bedZone)
            let wake = night.wakeTimeIsOpen ? "" : night.wakeTime.map { clock($0, facts.wakeZone) } ?? ""
            let inBed = night.isOpen ? "" : night.inBed.map { String(Int(($0 / 60).rounded())) } ?? ""
            var zones: [String] = []
            for zone in [facts.bedZone ?? timeZone, facts.wakeZone ?? timeZone] where !zones.contains(zone.identifier) { zones.append(zone.identifier) }
            lines.append([
                bed,
                wake,
                inBed,
                night.feeling > 0 ? String(night.feeling) : "",
                night.latency == .unknown ? "" : night.latency.title,
                night.wakeupCount.map { String($0) } ?? "",
                night.notes.map(\.title).joined(separator: ", "),
                T(naps.contains(night.id) ? "kind.nap" : "kind.night"),
                zones.joined(separator: " – "),
                night.memo
            ])
        }
        return lines.map { $0.map(quoted).joined(separator: ";") }.joined(separator: "\r\n") + "\r\n"
    }

    /// Anführungszeichen verdoppeln; ein führendes Rechenzeichen würde Excel als Formel lesen.
    static func quoted(_ text: String) -> String {
        let safe = text.first.map { "=+-@".contains($0) } == true ? "'" + text : text
        return "\"" + safe.replacingOccurrences(of: "\"", with: "\"\"") + "\""
    }

    static func file(_ nights: [Night]) -> URL? {
        // Mit Kennzeichen am Anfang, damit Excel Umlaute richtig liest.
        ShareFiles.write(Data("\u{FEFF}".utf8) + Data(TableRegion.adapted(csv(nights)).utf8), name: "Tintono.csv")
    }
}
