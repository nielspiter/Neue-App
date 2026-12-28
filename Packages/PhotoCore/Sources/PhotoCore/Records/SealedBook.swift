import CryptoKit
import Foundation

// Unveränderliches Buch: Einträge werden nur angehängt, nie geändert oder gelöscht. Jede Zeile trägt die Prüfsumme
// der vorigen (SHA-256-Kette), so fällt jede nachträgliche Änderung bei „Kette prüfen" auf. Korrekturen sind eigene
// Zeilen mit Grund, die auf die korrigierte Zeile zeigen. Gespeichert wird nur lokal auf dem Gerät.
// Für Apps mit Nachweispflicht (z. B. Fahrtenbuch). Apps, die es nicht nutzen, merken nichts davon.

/// Eine Zeile im unveränderlichen Buch.
public struct SealedEntry: Codable, Equatable, Sendable, Identifiable {
    public enum Kind: String, Codable, Sendable {
        case entry
        case correction
    }

    /// Laufende Nummer ab 0.
    public let index: Int
    /// Zeitpunkt des Anhängens, auf Millisekunden gerundet.
    public let date: Date
    public let kind: Kind
    /// Inhalt der App (z. B. eine Fahrt als JSON).
    public let payload: Data
    /// Bei einer Korrektur: Nummer der korrigierten Zeile.
    public let corrects: Int?
    /// Bei einer Korrektur: Grund in Worten.
    public let reason: String?
    /// Prüfsumme der vorigen Zeile (bei der ersten 64 Nullen).
    public let previousHash: String
    /// Prüfsumme dieser Zeile.
    public let hash: String

    public var id: Int { index }

    /// Prüfsumme aus allen Feldern außer `hash` selbst.
    static func computeHash(index: Int, date: Date, kind: Kind, payload: Data, corrects: Int?, reason: String?,
                            previousHash: String) -> String {
        var text = previousHash
        text += "|\(index)|\(SealedChain.millis(date))|\(kind.rawValue)|\(corrects.map(String.init) ?? "-")|"
        text += (reason ?? "").replacingOccurrences(of: "|", with: "¦")
        text += "|" + payload.base64EncodedString()
        return SHA256.hash(data: Data(text.utf8)).map { String(format: "%02x", $0) }.joined()
    }
}

/// Die Kette als reiner Wert: anhängen, korrigieren, prüfen. Ohne Speicher, damit gut testbar.
public struct SealedChain: Codable, Equatable, Sendable {
    public static let genesis = String(repeating: "0", count: 64)

    public enum Problem: Error, Equatable, Sendable {
        /// Die Kette ist ab dieser Zeile verändert oder beschädigt.
        case broken(at: Int)
        /// Die zu korrigierende Zeile gibt es nicht.
        case unknownEntry(Int)
        /// Eine Korrektur braucht einen Grund.
        case reasonMissing
    }

    public private(set) var entries: [SealedEntry]

    public init(entries: [SealedEntry] = []) {
        self.entries = entries
    }

    /// Prüfsumme der letzten Zeile (Kopf-Prüfsumme, z. B. für den Fuß eines Berichts).
    public var headHash: String { entries.last?.hash ?? Self.genesis }

    /// Hängt einen Eintrag an.
    @discardableResult
    public mutating func append(_ payload: Data, at date: Date = Date()) throws -> SealedEntry {
        try add(kind: .entry, payload: payload, corrects: nil, reason: nil, date: date)
    }

    /// Hängt eine Korrektur an; die alte Zeile bleibt unverändert sichtbar.
    @discardableResult
    public mutating func correct(_ index: Int, with payload: Data, reason: String, at date: Date = Date()) throws -> SealedEntry {
        let trimmed = reason.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { throw Problem.reasonMissing }
        guard entries.indices.contains(index) else { throw Problem.unknownEntry(index) }
        return try add(kind: .correction, payload: payload, corrects: index, reason: trimmed, date: date)
    }

    /// Prüft die ganze Kette. `nil` = unverändert, sonst die erste auffällige Zeile.
    public func verify() -> Problem? {
        var previous = Self.genesis
        for (position, entry) in entries.enumerated() {
            let expected = SealedEntry.computeHash(
                index: entry.index, date: entry.date, kind: entry.kind, payload: entry.payload,
                corrects: entry.corrects, reason: entry.reason, previousHash: previous
            )
            let correctionOK = entry.kind == .entry
                ? entry.corrects == nil
                : (entry.corrects.map { $0 >= 0 && $0 < position } ?? false) && !(entry.reason ?? "").isEmpty
            guard entry.index == position, entry.previousHash == previous, entry.hash == expected, correctionOK else {
                return .broken(at: position)
            }
            previous = entry.hash
        }
        return nil
    }

    /// Gültiger Stand je ursprünglichem Eintrag: die letzte Korrektur gilt, die Kette selbst bleibt vollständig.
    /// Schlüssel ist die Nummer des ursprünglichen Eintrags.
    public func current() -> [Int: Data] {
        var result: [Int: Data] = [:]
        for entry in entries {
            switch entry.kind {
            case .entry:
                result[entry.index] = entry.payload
            case .correction:
                if let target = entry.corrects { result[root(of: target)] = entry.payload }
            }
        }
        return result
    }

    /// Alle Korrekturen zu einem ursprünglichen Eintrag, älteste zuerst (für den Anhang „Änderungsprotokoll").
    public func corrections(of index: Int) -> [SealedEntry] {
        entries.filter { $0.kind == .correction && $0.corrects.map(root(of:)) == index }
    }

    /// Eine Korrektur einer Korrektur zählt zum ursprünglichen Eintrag.
    private func root(of index: Int) -> Int {
        var current = index
        while entries.indices.contains(current), let target = entries[current].corrects { current = target }
        return current
    }

    private mutating func add(kind: SealedEntry.Kind, payload: Data, corrects: Int?, reason: String?, date: Date) throws -> SealedEntry {
        if let problem = verify() { throw problem }
        let rounded = Date(timeIntervalSince1970: Double(Self.millis(date)) / 1000)
        let index = entries.count
        let previous = headHash
        let entry = SealedEntry(
            index: index, date: rounded, kind: kind, payload: payload, corrects: corrects, reason: reason,
            previousHash: previous,
            hash: SealedEntry.computeHash(index: index, date: rounded, kind: kind, payload: payload, corrects: corrects,
                                          reason: reason, previousHash: previous)
        )
        entries.append(entry)
        return entry
    }

    static func millis(_ date: Date) -> Int64 {
        Int64((date.timeIntervalSince1970 * 1000).rounded())
    }
}

/// Warum ein Buch gerade nicht geschrieben werden kann.
public enum SealedBookError: Error, Equatable, Sendable {
    /// Die Datei ist da, lässt sich aber nicht lesen (iPhone seit dem Einschalten noch nicht entsperrt).
    case locked
}

/// Speichert ein unveränderliches Buch lokal (Ordner „Application Support",
/// nie auf einem Server). Hängt nur an, wenn die gespeicherte Kette unverändert ist.
@MainActor
public final class SealedBook {
    /// Zustand der Datei beim letzten Lesen.
    public enum FileState: Equatable, Sendable {
        case ready
        /// Datei vorhanden, aber gerade nicht lesbar. Es wird nichts geschrieben, bis `reload()` gelingt.
        case locked
        /// Datei war unlesbar beschädigt. Sie wurde unter anderem Namen aufgehoben, das Buch beginnt leer.
        case damaged
    }

    public private(set) var chain = SealedChain()
    public private(set) var fileState: FileState = .ready
    private let url: URL
    private let protection: Data.WritingOptions

    /// - Parameters:
    ///   - name: Dateiname ohne Endung, z. B. „fahrten".
    ///   - protection: Dateischutz. Standard wie bisher: nur bei entsperrtem iPhone lesbar. Apps, die im Hintergrund
    ///     schreiben (z. B. Fahrterkennung), nehmen `.completeFileProtectionUntilFirstUserAuthentication`.
    public init(name: String, directory: URL? = nil, protection: Data.WritingOptions = .completeFileProtection) {
        let base = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("SealedBooks", isDirectory: true)
        url = base.appendingPathComponent(name).appendingPathExtension("json")
        self.protection = protection
        reload()
    }

    /// Liest die Datei neu (z. B. nach dem Entsperren). `true`, wenn das Buch danach benutzbar ist.
    @discardableResult
    public func reload() -> Bool {
        guard FileManager.default.fileExists(atPath: url.path) else {
            chain = SealedChain()
            fileState = .ready
            return true
        }
        guard let data = try? Data(contentsOf: url) else {
            fileState = .locked
            return false
        }
        if let stored = try? JSONDecoder().decode(SealedChain.self, from: data) {
            chain = stored
            fileState = .ready
            return true
        }
        // Beschädigt: nie überschreiben, sondern aufheben.
        let aside = url.deletingPathExtension().appendingPathExtension("beschaedigt-\(Int(Date().timeIntervalSince1970)).json")
        guard (try? FileManager.default.moveItem(at: url, to: aside)) != nil else {
            fileState = .locked
            return false
        }
        chain = SealedChain()
        fileState = .damaged
        return true
    }

    /// Ergebnis von „Kette prüfen": `nil` = unverändert.
    public func verify() -> SealedChain.Problem? { chain.verify() }

    public var headHash: String { chain.headHash }

    @discardableResult
    public func append<T: Encodable>(_ value: T, at date: Date = Date()) throws -> SealedEntry {
        try requireReadable()
        var next = chain
        let entry = try next.append(Self.encode(value), at: date)
        try save(next)
        return entry
    }

    @discardableResult
    public func correct<T: Encodable>(_ index: Int, with value: T, reason: String, at date: Date = Date()) throws -> SealedEntry {
        try requireReadable()
        var next = chain
        let entry = try next.correct(index, with: Self.encode(value), reason: reason, at: date)
        try save(next)
        return entry
    }

    /// Setzt eine Kette aus einer Datensicherung ein. Nur mit unveränderter Kette; ersetzt den bisherigen Inhalt.
    public func restore(_ restored: SealedChain) throws {
        try requireReadable()
        if let problem = restored.verify() { throw problem }
        try save(restored)
        fileState = .ready
    }

    /// Gültiger Stand je Eintrag, entschlüsselt in den Typ der App.
    public func current<T: Decodable>(_ type: T.Type) -> [Int: T] {
        chain.current().compactMapValues { try? JSONDecoder().decode(T.self, from: $0) }
    }

    /// Solange die Datei nicht gelesen werden konnte, darf nichts geschrieben werden: Das würde das Buch ersetzen.
    private func requireReadable() throws {
        guard fileState == .locked else { return }
        if !reload() { throw SealedBookError.locked }
    }

    private func save(_ next: SealedChain) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(next)
        try data.write(to: url, options: [.atomic, protection])
        chain = next
    }

    static func encode<T: Encodable>(_ value: T) throws -> Data {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.sortedKeys]
        encoder.dateEncodingStrategy = .millisecondsSince1970
        return try encoder.encode(value)
    }
}
