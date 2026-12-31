import Foundation
import Observation
import PDFKit
import PhotoCore

/// Ablage aller Papiere, nur auf diesem iPhone (SOLL.md 10): ein Ordner in „Application Support“ mit
/// `index.json` (Verzeichnis) und je Papier einer PDF-Datei. Nichts wird übertragen.
@MainActor
@Observable
final class DocStore {
    /// Gratis: so viele Papiere (SOLL.md 11).
    static let freeDocuments = 15

    private(set) var index = ArchiveIndex()
    /// Das Verzeichnis ist da, lässt sich aber nicht lesen: nichts überschreiben (Hinweis auf „Akte“).
    private(set) var isUnreadable = false
    /// Eine Änderung konnte nicht gesichert werden (Hinweis, wird nach dem Anzeigen zurückgesetzt).
    var saveFailed = false
    /// So viele PDFs ließen sich beim Neuaufbau nicht öffnen (Hinweis, wird nach dem Anzeigen zurückgesetzt).
    var unopened = 0
    /// Zeitpunkt des letzten Abhakens, siehe `finish`.
    @ObservationIgnored var lastFinish: TimeInterval?
    let root: URL
    /// Zwischenablage der noch nicht abgelegten Seiten (`ScanInbox`).
    private let inbox: URL

    /// - Parameter root: Ordner der Ablage; `nil` = `Application Support/Archive` der App. Tests geben eigene Ordner.
    init(root: URL? = nil, inbox: URL = ScanInbox.directory) {
        self.inbox = inbox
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

    /// Kopien unlesbarer Verzeichnisse, älteste zuerst: `index.bak`, `index.2.bak`, … Keine wird je überschrieben.
    var backupURLs: [URL] {
        var out: [URL] = []
        while FileManager.default.fileExists(atPath: backupURL(out.count + 1).path) { out.append(backupURL(out.count + 1)) }
        return out
    }

    private func backupURL(_ n: Int) -> URL { root.appendingPathComponent(n == 1 ? "index.bak" : "index.\(n).bak") }

    func pdfURL(for doc: Doc) -> URL { root.appendingPathComponent(doc.fileName) }
    func pdfURL(_ id: UUID) -> URL { root.appendingPathComponent(id.uuidString + ".pdf") }

    /// Lässt sich die PDF lesen? Fehlt sie oder ist sie beschädigt, sagt das Papier es beim Öffnen.
    nonisolated static func opens(_ url: URL) -> Bool {
        guard let pdf = PDFDocument(url: url) else { return false }
        return pdf.pageCount > 0
    }

    /// Das zuletzt abgelegte Papier außer diesem.
    func newest(except id: UUID) -> Doc? { docs.filter { $0.id != id }.max { $0.created < $1.created } }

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
    func upcoming(from now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [Doc] {
        let today = calendar.startOfDay(for: now)
        return index.docs.filter { ($0.deadline?.date ?? .distantPast) >= today && $0.deadline?.isDone != true }
            .sorted { ($0.deadline?.date ?? .distantFuture) < ($1.deadline?.date ?? .distantFuture) }
    }

    /// Fristen, deren Tag vorbei ist und die niemand abgehakt hat, die jüngste zuerst. Sie verschwinden nicht still.
    func overdue(from now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar) -> [Doc] {
        let today = calendar.startOfDay(for: now)
        return index.docs.filter { ($0.deadline?.date ?? .distantFuture) < today && $0.deadline?.isDone != true }
            .sorted { ($0.deadline?.date ?? .distantPast) > ($1.deadline?.date ?? .distantPast) }
    }

    /// Abgehakte Fristen, zuletzt erledigte zuerst.
    var doneDeadlines: [Doc] {
        index.docs.filter { $0.deadline?.isDone == true }
            .sorted { ($0.deadline?.doneAt ?? .distantPast) > ($1.deadline?.doneAt ?? .distantPast) }
    }

    /// Frist abhaken oder zurückholen. Erinnerungen werden danach neu geplant (Aufrufer).
    func setDone(_ doc: Doc, _ done: Bool, now: Date = AppClock.now) {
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

    struct SearchHit: Equatable {
        /// Die ganze gedruckte Zeile.
        var line: String
        var page: Int
    }

    /// Zeile im Papier, in der das Gesuchte steht: am liebsten eine mit allen Suchwörtern, sonst die erste mit einem davon. `nil`, wenn
    /// nur Titel oder Mappe passen.
    func hit(in doc: Doc, for query: String) -> SearchHit? {
        let words = TextFold.fold(query).split { $0.isWhitespace }.map(String.init)
        guard !words.isEmpty else { return nil }
        var some: SearchHit?
        for (i, text) in doc.pageTexts.enumerated() {
            for line in text.components(separatedBy: .newlines) {
                let folded = TextFold.fold(line)
                let count = words.filter { folded.contains($0) }.count
                guard count > 0 else { continue }
                // Am Zeilenende bleibt oft ein loses Komma stehen („Jana Berger,“).
                let clean = line.trimmingCharacters(in: .whitespaces.union(CharacterSet(charactersIn: ",;:")))
                let found = SearchHit(line: clean, page: i + 1)
                if count == words.count { return found }
                if some == nil { some = found }
            }
        }
        return some
    }

    // MARK: Vollständigkeit (SOLL.md V3)

    struct Completeness: Equatable {
        var present: [DocKind]
        var missing: [DocKind]
        /// Vorhanden, aber in einer anderen Mappe (z. B. die Hausratversicherung unter „Wohnen“).
        var elsewhere: [DocKind: Folder] = [:]
        var isComplete: Bool { missing.isEmpty }
    }

    /// Was von den üblichen Papieren einer Mappe da ist. Gezählt wird nach dem Inhalt, nicht nach dem Etikett: Eine
    /// Hausratversicherung ist auch dann da, wenn sie als „Versicherungsschein“ oder in einer anderen Mappe abgelegt wurde.
    func completeness(of folder: Folder) -> Completeness {
        let expected = folder.expectedKinds.filter { !index.dismissedKinds.contains($0) }
        guard !expected.isEmpty else { return Completeness(present: [], missing: []) }
        var home: [DocKind: Folder] = [:]
        for doc in index.docs {
            for kind in doc.covers where home[kind] != folder { home[kind] = doc.folder }
        }
        return Completeness(present: expected.filter { home[$0] != nil }, missing: expected.filter { home[$0] == nil },
                            elsewhere: home.filter { expected.contains($0.key) && $0.value != folder })
    }

    /// Stand einer Mappe, überall mit denselben Worten (Start, Mappe). Eine fehlende Frist zählt wie ein fehlendes Papier.
    struct FolderState: Equatable {
        var count: Int
        var missing: [DocKind]
        var missingDeadlines: Int

        var isOpen: Bool { !missing.isEmpty || missingDeadlines > 0 }
        var isComplete: Bool { count > 0 && !isOpen }
        /// Rot steht nur für Fristen.
        var isWarning: Bool { missingDeadlines > 0 }

        var text: String {
            if missingDeadlines > 0 { return T("folder.deadlines", count: missingDeadlines) }
            if missing.count == 1, let only = missing.first { return T("folder.gap.named", only.title) }
            if !missing.isEmpty { return T("folder.gaps", count: missing.count) }
            return count > 0 ? T("folder.complete") : T("folder.empty")
        }
    }

    func state(of folder: Folder) -> FolderState {
        let docs = docs(in: folder)
        return FolderState(count: docs.count, missing: completeness(of: folder).missing,
                           missingDeadlines: docs.filter(\.missingDeadline).count)
    }

    /// Übliche Papiere, die in diesen Mappen fehlen (Hinweis in der Notfallmappe).
    func missingKinds(in folders: [Folder]) -> [DocKind] { folders.flatMap { completeness(of: $0).missing } }

    // MARK: Schreiben

    enum StoreError: Error { case unreadable, badPDF, missing }

    /// Legt ein Papier ab: PDF schreiben, dann Verzeichnis sichern. Erst wenn beides geklappt hat, steht es in der Akte.
    @discardableResult
    func add(_ doc: Doc, pdf: Data) throws -> Doc {
        guard !isUnreadable else { throw StoreError.unreadable }
        var doc = doc
        doc.serial = nextSerial(in: doc.folder)
        try ensureRoot()
        // Vor der ersten PDF ein leeres Verzeichnis: Endet die App dazwischen, gilt die Akte sonst als unlesbar.
        if !FileManager.default.fileExists(atPath: indexURL.path) { try write(index) }
        // Früher gelöscht und jetzt wieder abgelegt: Ab hier darf kein Start die PDF mehr entfernen.
        if index.trashed?.contains(doc.id) == true {
            var kept = index
            kept.trashed?.removeAll { $0 == doc.id }
            try write(kept)
            index = kept
        }
        let url = pdfURL(for: doc)
        // Lag die PDF schon da (Ablegen war unterbrochen), ist sie vielleicht das einzige Exemplar.
        let wasThere = FileManager.default.fileExists(atPath: url.path)
        try pdf.write(to: url, options: [.atomic, .completeFileProtection])
        var next = pruned(index)
        next.docs.append(doc)
        do {
            try write(next)
        } catch {
            if !wasThere { try? FileManager.default.removeItem(at: url) }
            throw error
        }
        index = next
        return doc
    }

    /// `false`, wenn sich die Änderung nicht sichern ließ. Dann gilt weiter der alte Stand.
    @discardableResult
    func update(_ doc: Doc) -> Bool {
        guard let i = index.docs.firstIndex(where: { $0.id == doc.id }), index.docs[i] != doc else { return true }
        var doc = doc
        let old = index.docs[i]
        if old.folder != doc.folder { doc.serial = nextSerial(in: doc.folder) }
        // Was der Nutzer ändert, während der Text noch gelesen wird, darf die Erkennung danach nicht überschreiben.
        doc.openFields = doc.openFields?.filter { field in
            switch field {
            case .title: return old.title == doc.title
            case .kind: return old.kind == doc.kind
            case .folder: return old.folder == doc.folder
            case .person: return old.personID == doc.personID
            case .deadline: return old.deadline == doc.deadline && old.noDeadline == doc.noDeadline
            }
        }
        return change { $0.docs[i] = doc }
    }

    /// `false`: Es ließ sich nicht löschen und ist unverändert da.
    @discardableResult
    func delete(_ doc: Doc) -> Bool {
        // Erst das Verzeichnis: Scheitert es, bleibt auch die PDF. Scheitert danach die PDF, holt das nächste Lesen es nach.
        let isGone = change { next in
            next.docs.removeAll { $0.id == doc.id }
            next.trashed = (next.trashed ?? []) + [doc.id]
        }
        guard isGone else { return false }
        removeFiles(of: doc.id)
        // Liegen seine Seiten noch in der Zwischenablage, käme es sonst zurück.
        ScanInbox.queue.async { [inbox] in ScanInbox.clear(doc.id, in: inbox) }
        return true
    }

    // MARK: Seiten ändern

    /// Neue Seiten für ein abgelegtes Papier. Die neue Fassung wird als eigene Datei geschrieben und gilt erst, wenn das Verzeichnis sie nennt.
    /// Scheitert oder endet etwas davor, bleibt alles, wie es war. Die alte Fassung bleibt als `previous` liegen.
    /// - Parameters:
    ///   - origins: je neuer Seite ihre alte Nummer (ab 0), `nil` bei hinzugefügten Seiten.
    ///   - rereads: Der Text muss neu gelesen werden (neue oder gedrehte Seiten); das macht danach `readText(of:)`.
    @discardableResult
    func setPages(of id: UUID, pdf: Data, origins: [Int?], rereads: Bool) throws -> Doc {
        guard !isUnreadable else { throw StoreError.unreadable }
        guard let i = index.docs.firstIndex(where: { $0.id == id }) else { throw StoreError.missing }
        guard !origins.isEmpty, PDFMaker.pageCount(pdf) == origins.count else { throw StoreError.badPDF }
        let old = index.docs[i]
        var doc = old
        doc.pageCount = origins.count
        if !old.pageTexts.isEmpty {
            doc.pageTexts = origins.map { origin in
                guard let origin, old.pageTexts.indices.contains(origin) else { return "" }
                return old.pageTexts[origin]
            }
        }
        // Die Frist bleibt. Ihre Fundstelle wandert mit der Seite; ist die Seite weg, gibt es keine Stelle mehr zu zeigen.
        if let page = old.deadline?.page {
            if let now = origins.firstIndex(of: page - 1) { doc.deadline?.page = now + 1 } else { doc.deadline?.loseQuote() }
        }
        // Eine Frist auf den neuen Seiten darf die Erkennung eintragen, wenn noch keine da ist.
        if rereads, old.openFields == nil { doc.openFields = old.deadline == nil && old.noDeadline != true ? [.deadline] : [] }
        doc.previous = old.version
        return try switchVersion(to: doc, pdf: pdf, from: old, at: i)
    }

    /// Die vorherige Fassung gilt wieder; die jetzige wird zur vorherigen. So lässt sich auch das Zurückholen zurücknehmen.
    @discardableResult
    func restorePrevious(of id: UUID) throws -> Doc {
        guard !isUnreadable else { throw StoreError.unreadable }
        guard let i = index.docs.firstIndex(where: { $0.id == id }), let before = index.docs[i].previous else { throw StoreError.missing }
        let old = index.docs[i]
        let pdf = try Data(contentsOf: root.appendingPathComponent(Doc.fileName(id, before.revision)))
        guard PDFMaker.pageCount(pdf) == before.pageCount else { throw StoreError.badPDF }
        var doc = old
        doc.pageCount = before.pageCount
        doc.pageTexts = before.pageTexts
        // Diese Fassung wurde abgelöst, bevor ihr Text gelesen war.
        if before.pageTexts.contains(""), old.openFields == nil { doc.openFields = [] }
        if var now = old.deadline {
            if let then = before.deadline, then.kind == now.kind, DateScan.calendar.isDate(then.date, inSameDayAs: now.date) {
                // Dieselbe Frist: Die Fundstelle kommt zurück, Haken und Erinnerung bleiben, wie sie jetzt sind.
                now.quote = then.quote
                now.page = then.page
                now.line = then.line
                if now.certainty == .manual { now.certainty = then.certainty }
            } else if now.quote != nil {
                now.loseQuote()
            }
            doc.deadline = now
        }
        doc.previous = old.version
        return try switchVersion(to: doc, pdf: pdf, from: old, at: i)
    }

    /// Die vorherige Fassung endgültig löschen.
    func dropPrevious(of id: UUID) {
        guard let doc = index.docs.first(where: { $0.id == id }), let before = doc.previous else { return }
        let isDone = change { next in
            if let i = next.docs.firstIndex(where: { $0.id == id }) { next.docs[i].previous = nil }
        }
        if isDone { try? FileManager.default.removeItem(at: root.appendingPathComponent(Doc.fileName(id, before.revision))) }
    }

    /// Erst die Datei, dann das Verzeichnis, dann erst weg mit der vorletzten Fassung.
    private func switchVersion(to new: Doc, pdf: Data, from old: Doc, at i: Int) throws -> Doc {
        var doc = new
        doc.revision = (files(of: old.id).compactMap { $0.revision }.max() ?? 0) + 1
        let url = pdfURL(for: doc)
        try pdf.write(to: url, options: [.atomic, .completeFileProtection])
        var next = pruned(index)
        next.docs[i] = doc
        do {
            try write(next)
        } catch {
            try? FileManager.default.removeItem(at: url)
            throw error
        }
        index = next
        if let last = old.previous { try? FileManager.default.removeItem(at: root.appendingPathComponent(Doc.fileName(old.id, last.revision))) }
        return doc
    }

    /// PDFs ohne Eintrag: Die App endete zwischen dem Schreiben der PDF und dem Verzeichnis. Sie erscheinen wieder zum Ablegen (`Recovery`).
    /// Gelöschte Papiere zählen nicht dazu.
    var orphans: [UUID] {
        guard !isUnreadable else { return [] }
        let known = Set(index.docs.map(\.id)).union(index.trashed ?? [])
        return storedPDFs.filter { !known.contains($0) }.sorted { $0.uuidString < $1.uuidString }
    }

    /// Der Nutzer hat ein solches Papier verworfen. Abgelegte Papiere rührt das nicht an.
    func dropOrphan(_ id: UUID) {
        guard orphans.contains(id) else { return }
        removeFiles(of: id)
    }

    /// Gelöschte, deren PDF wirklich weg ist, muss sich das Verzeichnis nicht mehr merken.
    private func pruned(_ index: ArchiveIndex) -> ArchiveIndex {
        var out = index
        let left = (index.trashed ?? []).filter { !files(of: $0).isEmpty }
        out.trashed = left.isEmpty ? nil : left
        return out
    }

    func setHousehold(_ name: String) { change { $0.household = name } }

    func addPerson(_ name: String) {
        let clean = name.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !clean.isEmpty else { return }
        change { $0.people.append(Person(name: clean)) }
    }

    /// Eine entfernte Person samt Platz und ihren Papieren, damit „Rückgängig“ alles wiederherstellt.
    struct RemovedPerson: Equatable {
        var person: Person
        var position: Int
        var docIDs: Set<UUID>
    }

    /// `nil`, wenn es die Person nicht gibt oder sich nichts sichern ließ.
    @discardableResult
    func removePerson(_ person: Person) -> RemovedPerson? {
        guard let position = index.people.firstIndex(where: { $0.id == person.id }) else { return nil }
        let removed = RemovedPerson(person: index.people[position], position: position,
                                    docIDs: Set(index.docs.filter { $0.personID == person.id }.map(\.id)))
        let isSaved = change { next in
            next.people.removeAll { $0.id == person.id }
            for i in next.docs.indices where next.docs[i].personID == person.id { next.docs[i].personID = nil }
        }
        return isSaved ? removed : nil
    }

    /// Person und Zuordnungen zurückholen. Was inzwischen jemand anderem gehört, bleibt dort.
    @discardableResult
    func restorePerson(_ removed: RemovedPerson) -> Bool {
        change { next in
            guard !next.people.contains(where: { $0.id == removed.person.id }) else { return }
            next.people.insert(removed.person, at: min(removed.position, next.people.count))
            for i in next.docs.indices where removed.docIDs.contains(next.docs[i].id) && next.docs[i].personID == nil {
                next.docs[i].personID = removed.person.id
            }
        }
    }

    /// `false`, wenn sie sich nicht sichern ließen.
    @discardableResult
    func setContacts(_ lines: [String]) -> Bool {
        change { $0.contacts = lines.map { $0.trimmingCharacters(in: .whitespaces) }.filter { !$0.isEmpty } }
    }

    func toggleDismissed(_ kind: DocKind) {
        change { next in
            if let i = next.dismissedKinds.firstIndex(of: kind) {
                next.dismissedKinds.remove(at: i)
            } else {
                next.dismissedKinds.append(kind)
            }
        }
    }

    /// Alles löschen (Ich › Alle Daten löschen). `false` = es liegt noch etwas auf dem iPhone; dann zeigt die Akte den
    /// Rest, statt so zu tun, als wäre sie leer.
    @discardableResult
    func wipe() -> Bool {
        try? FileManager.default.removeItem(at: root)
        guard !FileManager.default.fileExists(atPath: root.path) else {
            load()
            return false
        }
        index = ArchiveIndex()
        isUnreadable = false
        return true
    }

    private func nextSerial(in folder: Folder) -> Int {
        (index.docs.filter { $0.folder == folder }.map(\.serial).max() ?? 0) + 1
    }

    /// Ändert das Verzeichnis: erst sichern, dann übernehmen. Scheitert das Sichern, bleibt alles, wie es war.
    @discardableResult
    private func change(_ edit: (inout ArchiveIndex) -> Void) -> Bool {
        var next = pruned(index)
        edit(&next)
        do {
            try write(next)
            index = next
            return true
        } catch {
            saveFailed = true
            return false
        }
    }

    // MARK: Datei

    /// Liest das Verzeichnis. Lässt es sich nicht lesen, bleibt die Datei unberührt (Kopie, siehe `backupURLs`) und es wird
    /// nichts mehr geschrieben, bis das Lesen klappt oder der Nutzer neu aufbauen lässt.
    func load() {
        guard FileManager.default.fileExists(atPath: indexURL.path) else {
            // Ohne Verzeichnis, aber mit PDFs: nicht so tun, als wäre die Akte leer.
            isUnreadable = !storedPDFs.isEmpty
            return
        }
        do {
            index = try JSONDecoder().decode(ArchiveIndex.self, from: try Data(contentsOf: indexURL))
            isUnreadable = false
            // Gelöscht, aber die PDF blieb liegen. Was in der Akte steht, behält seine PDF immer.
            let filed = Set(index.docs.map(\.id))
            for id in index.trashed ?? [] where !filed.contains(id) { removeFiles(of: id) }
            removeStrayVersions()
        } catch {
            isUnreadable = true
            try? backUpIndex()
        }
    }

    /// Kopiert das unlesbare Verzeichnis. Jede Fassung bekommt eine eigene Kopie; dieselbe wird nicht doppelt gesichert.
    private func backUpIndex() throws {
        let existing = backupURLs
        if let broken = try? Data(contentsOf: indexURL), existing.contains(where: { (try? Data(contentsOf: $0)) == broken }) { return }
        try FileManager.default.copyItem(at: indexURL, to: backupURL(existing.count + 1))
    }

    /// Alle PDF-Dateien der Ablage (Name = Kennung des Papiers).
    private var storedPDFs: [UUID] {
        Set(fileNames.compactMap { Self.parse($0)?.id }).sorted { $0.uuidString < $1.uuidString }
    }

    /// „<Kennung>.pdf“ oder „<Kennung>.r3.pdf“ → Kennung und Fassung; `nil` bei allem anderen.
    static func parse(_ name: String) -> (id: UUID, revision: Int?)? {
        let parts = name.components(separatedBy: ".")
        guard parts.last == "pdf", let id = UUID(uuidString: parts[0]) else { return nil }
        if parts.count == 2 { return (id, nil) }
        guard parts.count == 3, parts[1].hasPrefix("r"), let n = Int(parts[1].dropFirst()) else { return nil }
        return (id, n)
    }

    /// Alle Dateien eines Papiers: jede Fassung seiner PDF, die älteste zuerst.
    private func files(of id: UUID) -> [(name: String, revision: Int?)] {
        var out: [(name: String, revision: Int?)] = []
        for name in fileNames {
            guard name.hasPrefix(id.uuidString), let found = Self.parse(name) else { continue }
            out.append((name: name, revision: found.revision))
        }
        return out.sorted { ($0.revision ?? 0) < ($1.revision ?? 0) }
    }

    private var fileNames: [String] { (try? FileManager.default.contentsOfDirectory(atPath: root.path)) ?? [] }

    private func removeFiles(of id: UUID) {
        for file in files(of: id) { try? FileManager.default.removeItem(at: root.appendingPathComponent(file.name)) }
    }

    /// Fassungen, die das Verzeichnis nicht kennt: Die App endete beim Ändern der Seiten. Die gültige und die vorherige bleiben immer.
    private func removeStrayVersions() {
        let names = Set(fileNames)
        var kept: [UUID: Set<String>] = [:]
        // Fehlt die gültige Datei, wird nichts gelöscht: Eine andere Fassung ist dann vielleicht das einzige Exemplar.
        for doc in index.docs where names.contains(doc.fileName) {
            var own: Set<String> = [doc.fileName]
            if let before = doc.previous { own.insert(Doc.fileName(doc.id, before.revision)) }
            kept[doc.id] = own
        }
        for name in names {
            guard let id = Self.parse(name)?.id, let own = kept[id], !own.contains(name) else { continue }
            try? FileManager.default.removeItem(at: root.appendingPathComponent(name))
        }
    }

    /// Verzeichnis aus den vorhandenen PDFs neu anlegen (nur auf Wunsch, wenn es unlesbar bleibt). Text, Art, Mappe
    /// und Frist liest danach `recognizePending()` neu. Das alte Verzeichnis bleibt als Kopie liegen; lässt es sich nicht
    /// sichern, wird auch nichts überschrieben. PDFs, die sich nicht öffnen lassen, bleiben liegen und werden gemeldet (`unopened`).
    func rebuild() throws {
        guard isUnreadable else { return }
        if FileManager.default.fileExists(atPath: indexURL.path) { try backUpIndex() }
        var next = ArchiveIndex()
        var skipped = 0
        for id in storedPDFs {
            // Die jüngste Fassung ist immer die gültige (`setPages`, `restorePrevious`).
            let revision = files(of: id).last?.revision
            let url = root.appendingPathComponent(Doc.fileName(id, revision))
            guard let pdf = PDFDocument(url: url), pdf.pageCount > 0 else {
                skipped += 1
                continue
            }
            let created = (try? FileManager.default.attributesOfItem(atPath: url.path))?[.creationDate] as? Date
            var doc = Doc(id: id, title: DocKind.other.title, kind: .other, folder: .home, created: created ?? .now,
                          pageCount: pdf.pageCount, pageTexts: [], serial: next.docs.count + 1, openFields: Doc.OpenField.allCases)
            doc.revision = revision
            next.docs.append(doc)
        }
        try ensureRoot()
        isUnreadable = false
        do {
            try write(next)
            index = next
            unopened = skipped
        } catch {
            isUnreadable = true
            throw error
        }
    }

    private func write(_ next: ArchiveIndex) throws {
        guard !isUnreadable else { throw StoreError.unreadable }
        try ensureRoot()
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        try encoder.encode(next).write(to: indexURL, options: [.atomic, .completeFileProtection])
    }

    private func ensureRoot() throws {
        if !FileManager.default.fileExists(atPath: root.path) {
            try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        }
    }
}

/// Wo das Gesuchte in einer Zeile steht. Vergleicht wie die Suche selbst (`TextFold`): „lodz“ trifft „Łódź“.
enum SearchMark {
    struct Piece: Equatable {
        var text: String
        var isHit: Bool
    }

    /// Die Zeile in Stücken, das Gesuchte einzeln.
    static func pieces(_ text: String, query: String) -> [Piece] {
        let letters = Array(text), hits = marks(letters, query: query)
        var out: [Piece] = []
        for (i, letter) in letters.enumerated() {
            let isHit = hits.contains(i)
            if out.last?.isHit == isHit { out[out.count - 1].text.append(letter) } else { out.append(Piece(text: String(letter), isHit: isHit)) }
        }
        return out
    }

    /// Lange Zeilen beginnen kurz vor dem Treffer, am Anfang eines Worts, damit er in einer Zeile zu sehen ist.
    static func excerpt(_ line: String, query: String, room: Int = 38, lead: Int = 14) -> String {
        let letters = Array(line)
        guard letters.count > room, let hit = marks(letters, query: query).min(), hit > lead else { return line }
        let before = hit - lead
        let start = letters[before..<hit].firstIndex(of: " ").map { $0 + 1 } ?? hit
        return "…\u{00A0}" + String(letters[start...])
    }

    private static func marks(_ letters: [Character], query: String) -> Set<Int> {
        var folded: [Character] = [], owner: [Int] = []
        for (i, letter) in letters.enumerated() {
            for part in TextFold.fold(String(letter)) {
                folded.append(part)
                owner.append(i)
            }
        }
        var out = Set<Int>()
        for word in TextFold.fold(query).split(whereSeparator: { $0.isWhitespace }).map(Array.init) where word.count <= folded.count {
            for at in 0...(folded.count - word.count) where folded[at..<(at + word.count)].elementsEqual(word) {
                out.formUnion(owner[at..<(at + word.count)])
            }
        }
        return out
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
