import Foundation

/// WW-0157 (F8, A19): Sicherung einlesen, ohne die ganze Datei samt aller Fotos auf einmal zu dekodieren.
/// Die Datei wird nur abgebildet (nicht kopiert), ihr Aufbau einmal durchlaufen; jedes Teil wird erst beim Anlegen
/// einzeln dekodiert. Kopf (App, Fassung) wird vor dem ersten Teil geprüft, egal an welcher Stelle er in der Datei steht.
extension StackBackup {
    struct Scan: Equatable {
        var app: String
        var version: Int
        /// Byte-Bereiche der einzelnen Teile in `items`.
        var items: [Range<Int>]
    }

    /// Aufbau der Datei lesen: oberste Schlüssel, Teile nur als Bereiche. Wirft `Failure.unreadable` / `.tooNew` wie `decode`.
    static func scan(_ data: Data) throws -> Scan {
        return try data.withUnsafeBytes { raw -> Scan in
            guard let base = raw.bindMemory(to: UInt8.self).baseAddress else { throw Failure.unreadable }
            var scanner = JSONScanner(base: base, count: raw.count)
            var header: [String: Range<Int>] = [:]
            var items: [Range<Int>]?
            scanner.skipSpace()
            guard scanner.take(UInt8(ascii: "{")) else { throw Failure.unreadable }
            scanner.skipSpace()
            if !scanner.take(UInt8(ascii: "}")) {
                while true {
                    scanner.skipSpace()
                    let key = try scanner.string()
                    scanner.skipSpace()
                    guard scanner.take(UInt8(ascii: ":")) else { throw Failure.unreadable }
                    scanner.skipSpace()
                    if key == "items" {
                        items = try scanner.arrayElements()
                    } else {
                        header[key] = try scanner.valueRange()
                    }
                    scanner.skipSpace()
                    if scanner.take(UInt8(ascii: ",")) { continue }
                    guard scanner.take(UInt8(ascii: "}")) else { throw Failure.unreadable }
                    break
                }
            }
            func value<T: Decodable>(_ key: String, _ type: T.Type) throws -> T {
                guard let range = header[key],
                      let decoded = try? JSONDecoder().decode(T.self, from: data.subdata(in: range)) else { throw Failure.unreadable }
                return decoded
            }
            let app = try value("app", String.self)
            let fileVersion = try value("version", Int.self)
            guard app == appName, let items else { throw Failure.unreadable }
            guard fileVersion <= version else { throw Failure.tooNew }
            return Scan(app: app, version: fileVersion, items: items)
        }
    }

    /// Ein Teil aus seinem Bereich dekodieren.
    static func item(in data: Data, range: Range<Int>) throws -> Item {
        guard let item = try? JSONDecoder().decode(Item.self, from: data.subdata(in: range)) else { throw Failure.unreadable }
        return item
    }

    /// Wie `restoreStreaming`, aber jedes Teil wird erst hier dekodiert und gleich wieder losgelassen.
    static func restoreScanned(_ data: Data, scan: Scan, existing: Set<UUID>, chunk: Int = chunkSize,
                               insert: (Item) -> Void, commit: () throws -> Void) throws -> Outcome {
        var seen = existing
        var added = 0
        for range in scan.items {
            try autoreleasepool {
                let entry = try item(in: data, range: range)
                guard !seen.contains(entry.id) else { return }
                seen.insert(entry.id)
                insert(entry)
                added += 1
                if added % max(chunk, 1) == 0 { try commit() }
            }
        }
        if added % max(chunk, 1) != 0 { try commit() }
        return Outcome(added: added, skipped: scan.items.count - added)
    }
}

/// Kleiner Durchlauf über JSON-Bytes: findet nur Grenzen von Werten (Zeichenketten mit Escapes, verschachtelte
/// Objekte und Listen), dekodiert nichts.
private struct JSONScanner {
    let base: UnsafePointer<UInt8>
    let count: Int
    var index = 0

    init(base: UnsafePointer<UInt8>, count: Int) {
        self.base = base
        self.count = count
    }

    private var current: UInt8? { index < count ? base[index] : nil }

    mutating func skipSpace() {
        while let byte = current, byte == 0x20 || byte == 0x0A || byte == 0x0D || byte == 0x09 { index += 1 }
    }

    mutating func take(_ byte: UInt8) -> Bool {
        guard current == byte else { return false }
        index += 1
        return true
    }

    /// Zeichenkette ab `"` bis zum schließenden `"`; gibt den Inhalt zurück (für Schlüssel, Escapes nur übersprungen).
    mutating func string() throws -> String {
        let start = index
        try skipString()
        guard let text = String(bytes: UnsafeBufferPointer(start: base + start + 1, count: index - start - 2), encoding: .utf8)
        else { throw StackBackup.Failure.unreadable }
        return text
    }

    private mutating func skipString() throws {
        guard take(UInt8(ascii: "\"")) else { throw StackBackup.Failure.unreadable }
        while let byte = current {
            index += 1
            if byte == UInt8(ascii: "\\") { index += 1; continue }
            if byte == UInt8(ascii: "\"") { return }
        }
        throw StackBackup.Failure.unreadable
    }

    /// Bereich eines beliebigen Werts ab der aktuellen Stelle.
    mutating func valueRange() throws -> Range<Int> {
        let start = index
        guard let byte = current else { throw StackBackup.Failure.unreadable }
        switch byte {
        case UInt8(ascii: "\""):
            try skipString()
        case UInt8(ascii: "{"), UInt8(ascii: "["):
            var depth = 0
            while let next = current {
                if next == UInt8(ascii: "\"") { try skipString(); continue }
                index += 1
                if next == UInt8(ascii: "{") || next == UInt8(ascii: "[") { depth += 1 }
                if next == UInt8(ascii: "}") || next == UInt8(ascii: "]") {
                    depth -= 1
                    if depth == 0 { return start..<index }
                }
            }
            throw StackBackup.Failure.unreadable
        default:
            // Zahl, true, false, null: bis zum nächsten Trenner.
            while let next = current, next != UInt8(ascii: ","), next != UInt8(ascii: "}"), next != UInt8(ascii: "]"),
                  next != 0x20, next != 0x0A, next != 0x0D, next != 0x09 { index += 1 }
        }
        guard index > start else { throw StackBackup.Failure.unreadable }
        return start..<index
    }

    /// Elemente einer Liste ab `[` als Bereiche.
    mutating func arrayElements() throws -> [Range<Int>] {
        guard take(UInt8(ascii: "[")) else { throw StackBackup.Failure.unreadable }
        var ranges: [Range<Int>] = []
        skipSpace()
        if take(UInt8(ascii: "]")) { return ranges }
        while true {
            skipSpace()
            ranges.append(try valueRange())
            skipSpace()
            if take(UInt8(ascii: ",")) { continue }
            guard take(UInt8(ascii: "]")) else { throw StackBackup.Failure.unreadable }
            return ranges
        }
    }
}
