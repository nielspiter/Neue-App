import Foundation
import Observation

/// Ablage aller Papiere, nur auf diesem iPhone (SOLL.md 10): ein Ordner in „Application Support“ mit
/// `index.json` (Verzeichnis) und je Papier einer PDF-Datei. Nichts wird übertragen.
@MainActor
@Observable
final class DocStore {
    /// Gratis: so viele Papiere (SOLL.md 11).
    static let freeDocuments = 15

    private(set) var index = ArchiveIndex()
    let root: URL

    /// - Parameter root: Ordner der Ablage; `nil` = `Application Support/Archive` der App. Tests geben einen eigenen Ordner.
    init(root: URL? = nil) {
        if let root {
            self.root = root
        } else {
            let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
                ?? FileManager.default.temporaryDirectory
            self.root = base.appendingPathComponent("Archive", isDirectory: true)
        }
        load()
    }

    // MARK: Lesen

    var docs: [Doc] { index.docs }
    var people: [Person] { index.people }

    var indexURL: URL { root.appendingPathComponent("index.json") }

    func pdfURL(for doc: Doc) -> URL { root.appendingPathComponent(doc.fileName) }

    func docs(in folder: Folder) -> [Doc] {
        index.docs.filter { $0.folder == folder }.sorted { $0.created > $1.created }
    }

    func person(_ id: UUID?) -> Person? {
        guard let id else { return nil }
        return index.people.first { $0.id == id }
    }

    func count(for person: Person) -> Int { index.docs.filter { $0.personID == person.id }.count }

    /// Kann ein weiteres Papier abgelegt werden?
    func canAdd(hasAccess: Bool) -> Bool { hasAccess || index.docs.count < Self.freeDocuments }

    /// Alle Fristen, die noch kommen (ab heute), nach Datum.
    func upcoming(from now: Date = .now, calendar: Calendar = .current) -> [Doc] {
        let today = calendar.startOfDay(for: now)
        return index.docs.filter { ($0.deadline?.date ?? .distantPast) >= today && $0.deadline?.isDone != true }
            .sorted { ($0.deadline?.date ?? .distantFuture) < ($1.deadline?.date ?? .distantFuture) }
    }

    /// Abgehakte Fristen, zuletzt erledigte zuerst.
    var doneDeadlines: [Doc] {
        index.docs.filter { $0.deadline?.isDone == true }
            .sorted { ($0.deadline?.doneAt ?? .distantPast) > ($1.deadline?.doneAt ?? .distantPast) }
    }

    /// Frist abhaken oder zurückholen. Erinnerungen werden danach neu geplant (Aufrufer).
    func setDone(_ doc: Doc, _ done: Bool, now: Date = .now) {
        guard var d = doc.deadline else { return }
        d.doneAt = done ? now : nil
        var doc = doc
        doc.deadline = d
        update(doc)
    }

    /// Papiere, deren Frist nicht erkannt wurde und eingetragen werden sollte.
    var missingDeadlines: [Doc] { index.docs.filter(\.missingDeadline) }

    /// Suche im Titel und im erkannten Text (SOLL.md P4). Groß/klein und Akzente egal.
    func search(_ query: String) -> [Doc] {
        let q = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !q.isEmpty else { return [] }
        let words = TextFold.fold(q).split(separator: " ").map(String.init)
        return index.docs.filter { doc in
            let hay = TextFold.fold(doc.title + " " + doc.kind.title + " " + doc.folder.title + " " + doc.fullText)
            return words.allSatisfy { hay.contains($0) }
        }
        .sorted { $0.created > $1.created }
    }

    /// Fundstelle im erkannten Text für die Trefferliste (ein Stück Text um das erste Suchwort).
    func snippet(in doc: Doc, for query: String) -> String? {
        guard let word = TextFold.fold(query).split(separator: " ").first.map(String.init), !word.isEmpty else { return nil }
        for line in doc.fullText.components(separatedBy: .newlines) where TextFold.fold(line).contains(word) {
            return line.trimmingCharacters(in: .whitespaces)
        }
        return nil
    }

    // MARK: Vollständigkeit (SOLL.md V3)

    struct Completeness: Equatable {
        var present: [DocKind]
        var missing: [DocKind]
        var isComplete: Bool { missing.isEmpty }
    }

    func completeness(of folder: Folder) -> Completeness {
        let kinds = Set(index.docs.filter { $0.folder == folder }.map(\.kind))
        let expected = folder.expectedKinds.filter { !index.dismissedKinds.contains($0) }
        return Completeness(present: expected.filter { kinds.contains($0) }, missing: expected.filter { !kinds.contains($0) })
    }

    // MARK: Schreiben

    /// Legt ein Papier ab: PDF schreiben, dann Verzeichnis sichern.
    @discardableResult
    func add(_ doc: Doc, pdf: Data) throws -> Doc {
        var doc = doc
        doc.serial = (index.docs.filter { $0.folder == doc.folder }.map(\.serial).max() ?? 0) + 1
        try ensureRoot()
        try pdf.write(to: pdfURL(for: doc), options: [.atomic, .completeFileProtection])
        index.docs.append(doc)
        try save()
        return doc
    }

    func update(_ doc: Doc) {
        guard let i = index.docs.firstIndex(where: { $0.id == doc.id }) else { return }
        var doc = doc
        if index.docs[i].folder != doc.folder {
            doc.serial = (index.docs.filter { $0.folder == doc.folder }.map(\.serial).max() ?? 0) + 1
        }
        index.docs[i] = doc
        try? save()
    }

    func delete(_ doc: Doc) {
        index.docs.removeAll { $0.id == doc.id }
        try? FileManager.default.removeItem(at: pdfURL(for: doc))
        try? save()
    }

    func setHousehold(_ name: String) {
        index.household = name
        try? save()
    }

    func addPerson(_ name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        index.people.append(Person(name: clean))
        try? save()
    }

    func removePerson(_ person: Person) {
        index.people.removeAll { $0.id == person.id }
        for i in index.docs.indices where index.docs[i].personID == person.id { index.docs[i].personID = nil }
        try? save()
    }

    func setContacts(_ lines: [String]) {
        index.contacts = lines.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty }
        try? save()
    }

    func toggleDismissed(_ kind: DocKind) {
        if let i = index.dismissedKinds.firstIndex(of: kind) {
            index.dismissedKinds.remove(at: i)
        } else {
            index.dismissedKinds.append(kind)
        }
        try? save()
    }

    /// Alles löschen (Ich › Alle Daten löschen).
    func wipe() {
        try? FileManager.default.removeItem(at: root)
        index = ArchiveIndex()
    }

    // MARK: Datei

    func load() {
        guard let data = try? Data(contentsOf: indexURL) else { return }
        if let loaded = try? JSONDecoder().decode(ArchiveIndex.self, from: data) { index = loaded }
    }

    func save() throws {
        try ensureRoot()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(index).write(to: indexURL, options: [.atomic, .completeFileProtection])
    }

    private func ensureRoot() throws {
        if !FileManager.default.fileExists(atPath: root.path) {
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        }
    }
}

/// Text vergleichbar machen: klein, ohne Akzente (ä → a, ł → l, ß → ss), typografische Apostrophe als '.
enum TextFold {
    static func fold(_ s: String) -> String {
        s.folding(options: [.caseInsensitive, .diacriticInsensitive], locale: Locale(identifier: "en_US_POSIX"))
            .lowercased()
            .replacingOccurrences(of: "ł", with: "l")
            .replacingOccurrences(of: "ß", with: "ss")
            .replacingOccurrences(of: "œ", with: "oe")
            .replacingOccurrences(of: "’", with: "'")
    }

    /// Suchmuster für ein Wort oder eine Wortgruppe mit Wortgrenzen (Buchstaben und Ziffern zählen als Wort).
    static func wordPattern(_ word: String) -> String {
        "(?<![\\p{L}\\p{N}])" + NSRegularExpression.escapedPattern(for: word) + "(?![\\p{L}\\p{N}])"
    }
}
