import CryptoKit
import Foundation

/// „Sichern und Einlesen“: alle Dokumente, Kunden, Artikel, Firmendaten, Bilder und gesendeten Rechnungen in einer Datei, die
/// der Nutzer selbst ablegt. Beim Einlesen kommt nur dazu, was fehlt: Vorhandenes wird nie überschrieben, keine
/// Rechnungsnummer doppelt vergeben, und eine beschädigte Datei wird abgelehnt, bevor sich etwas ändert.
struct BusinessBackup: Sendable {
    struct SentFile: Codable, Equatable, Sendable {
        var document: UUID
        var name: String
        var content: Data
    }

    enum Problem: Error, Equatable {
        /// Keine Metriva-Sicherung, abgeschnitten oder verändert.
        case damaged
        /// Von einer neueren Fassung der App geschrieben.
        case newer
        /// Die gewählte Datei selbst ließ sich nicht öffnen, zum Beispiel weil sie noch in iCloud liegt.
        case unopened
        /// Ein Bild oder eine gesendete Datei ließ sich nicht lesen: lieber keine Sicherung als eine unvollständige.
        case unreadable
        /// Kein Platz zum Schreiben.
        case notSaved
        /// Die Daten der App sind gerade selbst nicht erreichbar.
        case unavailable
    }

    static let format = "metriva-backup"
    static let version = 1
    static let fileExtension = "metriva"

    var createdAt: Date
    var billing: BillingData
    var images: [String: Data] = [:]
    var sent: [SentFile] = []

    // MARK: Datei

    private struct Envelope: Codable {
        var format: String
        var version: Int
        var checksum: Data
        var payload: Data
    }

    private struct Payload: Codable {
        var createdAt: Date
        var billing: Data
        var images: [String: Data]
        var sent: [SentFile]
    }

    static func fileName(_ date: Date) -> String {
        let day = Calendar.inApp.dateComponents([.year, .month, .day], from: date)
        return String(format: "Metriva-Sicherung-%04d-%02d-%02d.", day.year ?? 0, day.month ?? 0, day.day ?? 0) + fileExtension
    }

    /// Öffnet und prüft eine gewählte Datei. Nicht zu öffnen ist etwas anderes als beschädigt.
    static func open(_ url: URL) throws -> BusinessBackup {
        guard let content = try? Data(contentsOf: url) else { throw Problem.unopened }
        return try read(content)
    }

    /// Sammelt Daten, Bilder und gesendete Dateien vom Gerät.
    static func collect(_ data: BillingData, date: Date = .now) throws -> BusinessBackup {
        var backup = BusinessBackup(createdAt: date, billing: data)
        let files = FileManager.default
        for name in imageNames(of: data.documents) + [data.company.logoFileName] where isPlain(name) {
            guard let url = ImageStore.directory?.appendingPathComponent(name), files.fileExists(atPath: url.path) else { continue }
            guard let content = try? Data(contentsOf: url) else { throw Problem.unreadable }
            backup.images[name] = content
        }
        for doc in data.documents {
            for type in ["pdf", "xml"] {
                guard let url = SentArchive.file(type, for: doc.id) else { continue }
                guard let content = try? Data(contentsOf: url) else { throw Problem.unreadable }
                backup.sent.append(SentFile(document: doc.id, name: url.lastPathComponent, content: content))
            }
        }
        return backup
    }

    /// Der Inhalt der Datei, mit Prüfsumme.
    func encoded() throws -> Data {
        let writer = PropertyListEncoder()
        writer.outputFormat = .binary
        let payload = try writer.encode(Payload(createdAt: createdAt, billing: Self.json().encode(billing), images: images, sent: sent))
        return try writer.encode(Envelope(format: Self.format, version: Self.version, checksum: Self.checksum(payload), payload: payload))
    }

    /// Liest und prüft die ganze Datei, ohne etwas zu ändern.
    static func read(_ file: Data) throws -> BusinessBackup {
        let reader = PropertyListDecoder()
        guard let envelope = try? reader.decode(Envelope.self, from: file), envelope.format == format,
              checksum(envelope.payload) == envelope.checksum else { throw Problem.damaged }
        guard envelope.version <= version else { throw Problem.newer }
        guard let payload = try? reader.decode(Payload.self, from: envelope.payload) else { throw Problem.damaged }
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        // Die Prüfsumme stimmt, der Inhalt ist also unversehrt; unlesbar ist er nur für eine ältere Fassung der App.
        guard let billing = try? decoder.decode(BillingData.self, from: payload.billing) else { throw Problem.newer }
        let backup = BusinessBackup(createdAt: payload.createdAt, billing: billing, images: payload.images, sent: payload.sent)
        guard backup.isSound else { throw Problem.damaged }
        return backup
    }

    /// Jedes Dokument einmal, und kein Dateiname führt aus den Ordnern der App hinaus.
    private var isSound: Bool {
        let names = Self.imageNames(of: billing.documents) + [billing.company.logoFileName] + Array(images.keys) + sent.map(\.name)
        return Set(billing.documents.map(\.id)).count == billing.documents.count
            && names.allSatisfy { $0.isEmpty || Self.isPlain($0) }
            && sent.allSatisfy { ["pdf", "xml"].contains(($0.name as NSString).pathExtension.lowercased()) }
    }

    private static func isPlain(_ name: String) -> Bool {
        !name.isEmpty && !name.hasPrefix(".") && !name.contains("/") && !name.contains("\0")
    }

    private static func checksum(_ data: Data) -> Data { Data(SHA256.hash(data: data)) }

    private static func json() -> JSONEncoder {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .sortedKeys
        return encoder
    }

    private static func imageNames(of documents: [BillingDocument]) -> [String] {
        documents.flatMap { doc in
            doc.photoFileNames + (doc.hasSignature ? [ImageStore.signatureName(for: doc.id)] : [])
                + [doc.issuer?.logoFileName].compactMap { $0 }.filter { !$0.isEmpty }
        }
    }
}

// MARK: Einlesen

extension BusinessBackup {
    /// Was beim Einlesen geschehen ist, damit nichts still fehlt.
    struct Report: Equatable, Sendable {
        struct Renumbered: Equatable, Sendable {
            var old: String
            var new: String
        }

        var added = 0
        /// Schon genau so vorhanden.
        var unchanged = 0
        /// Auf dem iPhone anders als in der Sicherung: Der Stand auf dem iPhone bleibt.
        var kept: [String] = []
        /// Nicht übernommen, weil die Rechnungsnummer schon vergeben ist oder ein zugehöriges Dokument hier anders aussieht.
        var skipped: [String] = []
        /// Entwürfe, deren Nummer schon vergeben war.
        var renumbered: [Renumbered] = []
        var customers = 0
        var articles = 0
        var tookCompany = false
    }

    struct Merge {
        var data: BillingData
        var report: Report
        /// Dokumente, deren Bilder und gesendete Dateien aus der Sicherung stammen dürfen.
        var documents: Set<UUID>
    }

    /// Fügt eine geprüfte Sicherung hinzu. Schlägt das Schreiben fehl, ist alles wie vorher.
    @MainActor
    @discardableResult
    func restore(into store: BillingStore) throws -> Report {
        guard store.loadProblem != .unavailable else { throw Problem.unavailable }
        let merge = merged(into: store.data)
        let written = try writeFiles(for: merge)
        guard store.adopt(merge.data) else {
            for url in written { try? FileManager.default.removeItem(at: url) }
            throw Problem.notSaved
        }
        return merge.report
    }

    /// Das Ergebnis des Einlesens, ohne etwas zu speichern.
    @MainActor
    func merged(into current: BillingData) -> Merge {
        var report = Report()
        let mine = Dictionary(current.documents.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let theirs = Dictionary(billing.documents.map { ($0.id, $0) }, uniquingKeysWith: { first, _ in first })
        let myIssued = Self.issued(in: current), theirIssued = Self.issued(in: billing)
        let myInvoiceNumbers = Set(current.documents.filter { $0.kind.isInvoice && myIssued.contains($0.id) }.flatMap(Self.numbers))

        // Was zusammengehört (Angebot, Abschläge, Schlussrechnung, Storno), kommt ganz oder gar nicht.
        var added: Set<UUID> = [], same: Set<UUID> = [], leftOut: [String] = []
        for group in Self.groups(of: billing.documents) {
            let new = group.filter { mine[$0.id] == nil }
            var differs = false
            for doc in group {
                guard let own = mine[doc.id] else { continue }
                if Self.content(own) == Self.content(doc) {
                    same.insert(doc.id)
                } else {
                    differs = true
                    report.kept.append(own.number)
                }
            }
            let collides = new.contains {
                $0.kind.isInvoice && theirIssued.contains($0.id) && !myInvoiceNumbers.isDisjoint(with: Self.numbers(of: $0))
            }
            if differs || collides {
                report.skipped += new.map(\.number)
                leftOut += new.filter { theirIssued.contains($0.id) }.flatMap(Self.numbers)
            } else {
                added.formUnion(new.map(\.id))
            }
        }
        report.added = added.count
        report.unchanged = same.count

        var data = current
        let incoming = billing.documents.filter { added.contains($0.id) }
        // Das eigene Nummernformat richtet sich nach dem letzten Dokument der Liste: Das jüngere bleibt hinten.
        let newestMine = current.documents.map(\.issueDate).max() ?? .distantPast
        let newestIncoming = incoming.map(\.issueDate).max() ?? .distantPast
        data.documents = newestMine >= newestIncoming ? incoming + current.documents : current.documents + incoming
        // Auch die Nummern ausgelassener Rechnungen sind vergeben: Der Kunde hat sie schon auf Papier.
        for number in billing.usedNumbers + leftOut where !data.usedNumbers.contains(number) { data.usedNumbers.append(number) }
        data.numberYearGroups.merge(billing.numberYearGroups) { own, _ in own }
        report.customers = Self.addCustomers(billing.customers, to: &data)
        report.articles = Self.addArticles(billing.articles, to: &data)
        if current.company.isBlank, !billing.company.isBlank {
            data.company = billing.company
            report.tookCompany = true
        }

        // Entwürfe weichen einer schon vergebenen Nummer aus; ausgestellte Rechnungen behalten ihre immer.
        let myNumbers = Set(current.documents.flatMap(Self.numbers) + current.usedNumbers.map(Self.trimmed))
        let theirNumbers = Set(incoming.filter { theirIssued.contains($0.id) }.flatMap(Self.numbers) + (billing.usedNumbers + leftOut).map(Self.trimmed))
        for index in data.documents.indices {
            let doc = data.documents[index], number = Self.trimmed(doc.number)
            let isTaken: Bool
            if added.contains(doc.id) {
                isTaken = !theirIssued.contains(doc.id) && myNumbers.contains(number)
            } else {
                // Steht derselbe Entwurf mit derselben Nummer in der Sicherung, ist es kein Doppel.
                isTaken = !myIssued.contains(doc.id) && theirNumbers.contains(number) && theirs[doc.id].map { Self.trimmed($0.number) } != number
            }
            guard isTaken else { continue }
            let probe = BillingStore(fileURL: nil)
            probe.replaceAll(with: data)
            data.documents[index].number = probe.nextNumber(for: doc.kind, date: doc.issueDate)
            report.renumbered.append(Report.Renumbered(old: doc.number, new: data.documents[index].number))
        }
        return Merge(data: data.migrated(), report: report, documents: added.union(same))
    }

    /// Schreibt fehlende Bilder und gesendete Dateien; was es schon gibt, bleibt unberührt.
    private func writeFiles(for merge: Merge) throws -> [URL] {
        var written: [URL] = []
        let files = FileManager.default
        func add(_ content: Data, to url: URL) throws {
            guard !files.fileExists(atPath: url.path) else { return }
            try files.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try content.write(to: url, options: [.atomic, .completeFileProtection])
            written.append(url)
        }
        do {
            var names = Self.imageNames(of: billing.documents.filter { merge.documents.contains($0.id) })
            if merge.report.tookCompany { names.append(billing.company.logoFileName) }
            for name in names {
                guard let content = images[name], let folder = ImageStore.directory else { continue }
                try add(content, to: folder.appendingPathComponent(name))
            }
            for file in sent where merge.documents.contains(file.document) {
                let type = (file.name as NSString).pathExtension.lowercased()
                guard SentArchive.file(type, for: file.document) == nil, let folder = SentArchive.directory else { continue }
                try add(file.content, to: folder.appendingPathComponent(file.document.uuidString, isDirectory: true).appendingPathComponent(file.name))
            }
        } catch {
            for url in written { try? files.removeItem(at: url) }
            throw Problem.notSaved
        }
        return written
    }

    // MARK: Vergleichen

    private static func trimmed(_ number: String) -> String { number.trimmingCharacters(in: .whitespacesAndNewlines) }

    private static func numbers(of doc: BillingDocument) -> [String] {
        ([doc.number] + [doc.registeredNumber].compactMap { $0 }).map(trimmed)
    }

    /// Zwei Dokumente sind gleich, wenn sie gleich gespeichert würden.
    private static func content(_ doc: BillingDocument) -> Data? { try? json().encode(doc) }

    /// Dokumente, deren Nummer vergeben ist: gesendet, bezahlt, storniert oder von einer anderen Rechnung genannt.
    private static func issued(in data: BillingData) -> Set<UUID> {
        let named = Set(data.documents.flatMap(references))
        return Set(data.documents.filter {
            $0.isLocked || $0.sentAt != nil || $0.registeredNumber != nil || ($0.kind.isInvoice && named.contains(trimmed($0.number)))
        }.map(\.id))
    }

    private static func references(of doc: BillingDocument) -> [String] {
        ([doc.cancelsNumber, doc.cancelledByNumber].compactMap { $0 } + (doc.deductions ?? []).map(\.number)).map(trimmed)
    }

    /// Dokumente, die aufeinander verweisen, in einer Gruppe.
    private static func groups(of documents: [BillingDocument]) -> [[BillingDocument]] {
        var parent = Array(documents.indices)
        func root(_ start: Int) -> Int {
            var index = start
            while parent[index] != index { index = parent[index] }
            return index
        }
        var byID: [UUID: Int] = [:], byNumber: [String: [Int]] = [:]
        for (index, doc) in documents.enumerated() {
            byID[doc.id] = index
            if doc.kind.isInvoice { byNumber[trimmed(doc.number), default: []].append(index) }
        }
        for (index, doc) in documents.enumerated() {
            var linked = references(of: doc).flatMap { byNumber[$0] ?? [] }
            if let source = doc.convertedFrom, let offer = byID[source] { linked.append(offer) }
            for other in linked {
                let from = root(other), to = root(index)
                parent[from] = to
            }
        }
        var found: [Int: [BillingDocument]] = [:], order: [Int] = []
        for (index, doc) in documents.enumerated() {
            let key = root(index)
            if found[key] == nil { order.append(key) }
            found[key, default: []].append(doc)
        }
        return order.compactMap { found[$0] }
    }

    private static func addCustomers(_ customers: [Customer], to data: inout BillingData) -> Int {
        var count = 0
        for customer in customers {
            let isKnown = data.customers.contains {
                $0.id == customer.id || ($0.party.isSameName(as: customer.party) && $0.party.fitsAddress(of: customer.party))
            }
            guard !isKnown else { continue }
            data.customers.append(customer)
            count += 1
        }
        return count
    }

    private static func addArticles(_ articles: [Article], to data: inout BillingData) -> Int {
        var count = 0
        for article in articles {
            let isKnown = data.articles.contains {
                $0.id == article.id || ($0.item.title == article.item.title && $0.item.unit == article.item.unit
                    && $0.item.unitPriceCents == article.item.unitPriceCents && $0.item.detail == article.item.detail)
            }
            guard !isKnown else { continue }
            data.articles.append(article)
            count += 1
        }
        return count
    }
}

extension Company {
    /// Noch keine Firmendaten eingetragen (nur dann kommen sie aus einer Sicherung).
    var isBlank: Bool {
        [party.name, party.street, party.taxNumber, party.vatID, iban, logoFileName].allSatisfy { !FieldFormat.isFilled($0) }
    }
}
