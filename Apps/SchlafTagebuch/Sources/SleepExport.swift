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

    /// Protokoll und Tabelle frisch schreiben. Ohne Nächte wird der Ordner geleert, damit nichts Gelöschtes liegen bleibt.
    static func prepare(_ nights: [Night]) -> (log: URL?, table: URL?) {
        guard !nights.isEmpty else {
            clear()
            return (nil, nil)
        }
        return (SleepProtocol.file(nights.map(\.facts)), NightTable.file(nights))
    }

    static func clear() { try? FileManager.default.removeItem(at: folder) }
}

/// Alle Nächte als Tabelle (CSV), gratis: Die Einträge gehören dem Nutzer.
enum NightTable {
    static func csv(_ nights: [Night], timeZone: TimeZone = .current) -> String {
        let format = DateFormatter()
        format.locale = Locale(identifier: "en_US_POSIX")
        format.timeZone = timeZone
        format.dateFormat = "yyyy-MM-dd HH:mm"
        var lines = [[T("pdf.col.bed"), T("pdf.col.wake"), T("csv.inbed"), T("pdf.col.feeling"), T("morning.latency"),
                      T("morning.wakeups"), T("morning.evening"), T("morning.memo")]]
        for night in nights.sorted(by: { $0.bedtime < $1.bedtime }) {
            lines.append([
                format.string(from: night.bedtime),
                night.wakeTime.map { format.string(from: $0) } ?? "",
                night.inBed.map { String(Int(($0 / 60).rounded())) } ?? "",
                night.feeling > 0 ? String(night.feeling) : "",
                night.latency == .unknown ? "" : night.latency.title,
                night.wakeupCount.map { String($0) } ?? "",
                night.notes.map(\.title).joined(separator: ", "),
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
        ShareFiles.write(Data("\u{FEFF}".utf8) + Data(csv(nights).utf8), name: "Tintono.csv")
    }
}
