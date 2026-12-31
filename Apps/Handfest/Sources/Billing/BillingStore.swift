import Foundation
import Observation

/// Ein Kunde im Kundenverzeichnis.
struct Customer: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var party = Party()
}

/// Ein gespeicherter Artikel oder Arbeitslohn zum schnellen Einfügen in Angebote und Rechnungen.
struct Article: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var item: LineItem
}

/// Alles, was die App über den Betrieb speichert. Nur auf diesem Gerät (Application Support, JSON).
struct BillingData: Codable, Sendable {
    var documents: [BillingDocument] = []
    var customers: [Customer] = []
    var articles: [Article] = []
    var company = Company()
    /// Nummern, die schon gesendet wurden. Sie werden nie wieder vergeben, auch wenn das Dokument gelöscht wird
    /// (fortlaufende Nummern ohne Doppel; Klage über das Leitbild in Video V20).
    var usedNumbers: [String] = []
    /// Antwort auf „Welche Zahl ist das Jahr?“ je Nummernformat (Stelle der Zahl), nur wenn es sich nicht erkennen ließ.
    var numberYearGroups: [String: Int] = [:]
}

extension BillingData {
    private enum CodingKeys: String, CodingKey { case documents, customers, articles, company, usedNumbers, numberYearGroups }

    /// Ältere gespeicherte Daten ohne `usedNumbers` laden weiter.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        documents = try c.decodeIfPresent([BillingDocument].self, forKey: .documents) ?? []
        customers = try c.decodeIfPresent([Customer].self, forKey: .customers) ?? []
        articles = try c.decodeIfPresent([Article].self, forKey: .articles) ?? []
        company = try c.decodeIfPresent(Company.self, forKey: .company) ?? Company()
        usedNumbers = try c.decodeIfPresent([String].self, forKey: .usedNumbers) ?? []
        numberYearGroups = try c.decodeIfPresent([String: Int].self, forKey: .numberYearGroups) ?? [:]
    }

    /// Berichtigt, was ältere Fassungen in Entwürfen und Angeboten falsch stehen ließen; ausgestellte Rechnungen bleiben,
    /// wie sie sind. Schlussrechnungen ziehen nur gesendete, nicht stornierte Abschläge einzeln ab (früher auch
    /// stornierte und nicht gesendete, und nur als Summe); passt eine alte Summe nicht zu den Abschlägen, bleibt sie.
    /// Steuersätze folgen dem Betrieb (Kleinunternehmer oder nicht).
    func migrated() -> BillingData {
        var copy = self
        for index in copy.articles.indices { copy.articles[index].item.setSmallBusiness(company.isSmallBusiness) }
        for index in copy.documents.indices where !copy.documents[index].isLocked {
            copy.documents[index].applyTaxStatus(of: company)
            copy.documents[index].followTaxStatus(of: company)
            let doc = copy.documents[index]
            guard let offerID = doc.convertedFrom, doc.kind == .invoice || doc.kind == .finalInvoice else { continue }
            let partials = documents.filter { $0.convertedFrom == offerID && $0.kind == .partialInvoice }
            if doc.deductions == nil, doc.prepaidCents > 0 {
                guard !partials.isEmpty, partials.reduce(0, { $0 + $1.totals.grossCents }) == doc.prepaidCents else { continue }
            }
            copy.documents[index].deduct(partials.filter(\.countsAsDeduction))
        }
        return copy
    }
}

extension BillingDocument {
    /// Zieht die Abschläge einzeln ab (macht daraus die Schlussrechnung); ohne Abschläge ist es eine normale Rechnung.
    mutating func deduct(_ partials: [BillingDocument]) {
        kind = partials.isEmpty ? .invoice : .finalInvoice
        deductions = partials.isEmpty ? nil : partials.map(Deduction.init(partial:))
        prepaidCents = deductions?.reduce(0) { $0 + $1.grossCents } ?? 0
    }

    /// Ein gesendetes Angebot, dessen Steuer sich mit dem Betrieb geändert hat, zeigt auch dessen heutigen Briefkopf.
    mutating func followTaxStatus(of company: Company) {
        if let issuer, issuer.isSmallBusiness != company.isSmallBusiness { self.issuer = company }
    }

    /// Ein Abschlag zählt nur, wenn er gesendet und nicht storniert ist.
    var countsAsDeduction: Bool { kind == .partialInvoice && sentAt != nil && cancelledByNumber == nil }
}

/// Daten eines Dokuments sind Tage, keine Zeitpunkte: Mittags gespeichert, bleibt es derselbe Tag, auch wenn das iPhone
/// kurz in eine andere Zeitzone reist.
enum Day {
    static func noon(_ date: Date) -> Date { Calendar.inApp.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date }
}

/// Speicher für Angebote, Rechnungen, Kunden, Artikel und Firmendaten.
/// `fileURL == nil` hält alles nur im Speicher (Tests, Vorschau).
@MainActor
@Observable
final class BillingStore {
    private(set) var data: BillingData
    private let fileURL: URL?

    /// Warum die gespeicherten Daten nicht da sind (für den Hinweis in der App).
    enum LoadProblem: Equatable, Sendable {
        /// Die Datei ist da, lässt sich gerade aber nicht lesen. Bis das klappt, wird nichts geschrieben.
        case unavailable
        /// Die Datei ist beschädigt oder aus einer neueren Fassung. Sie liegt unverändert als Kopie bereit, die App beginnt leer.
        case damaged(backup: URL)
    }

    private(set) var loadProblem: LoadProblem?
    /// Der Tag, nach dem „überfällig“, „heute“ und „dieser Monat“ gerechnet werden. Ansichten lesen ihn von hier, damit
    /// eine App, die über Nacht offen war, am Morgen den neuen Tag zeigt.
    private(set) var today: Date = .now

    /// Beim Zurückkehren in die App und um Mitternacht aufrufen.
    func refreshDay(_ now: Date = .now) {
        if !Calendar.inApp.isDate(now, inSameDayAs: today) { today = now }
    }

    /// Gesendetes Angebot ohne Antwort, dessen „gültig bis“ vorbei ist.
    func isExpired(_ offer: BillingDocument) -> Bool {
        guard offer.kind == .offer, offer.sentAt != nil, offer.decision == nil, let end = offer.dueDate else { return false }
        return end < Calendar.inApp.startOfDay(for: today)
    }

    func status(of doc: BillingDocument) -> DocumentStatus { DocumentStatus.of(doc, today: today) }

    /// Die letzte Änderung ließ sich nicht sichern (z. B. voller Speicher); sie steht bis zum nächsten Versuch nur im Arbeitsspeicher.
    private(set) var saveFailed = false

    init(fileURL: URL? = BillingStore.defaultURL) {
        self.fileURL = fileURL
        data = BillingData()
        load()
    }

    /// Liest die gespeicherten Daten. Eine unlesbare Datei wird nie überschrieben, ohne vorher vollständig kopiert zu sein.
    func load() {
        loadProblem = nil
        guard let fileURL, FileManager.default.fileExists(atPath: fileURL.path) else { return }
        guard let raw = try? Data(contentsOf: fileURL) else {
            loadProblem = .unavailable
            return
        }
        if let decoded = try? BillingStore.decoder.decode(BillingData.self, from: raw) {
            data = decoded.migrated()
            saveFailed = false
            return
        }
        guard let backup = BillingStore.keepBackup(of: raw, for: fileURL) else {
            loadProblem = .unavailable
            return
        }
        data = BillingData()
        // Die Nummern aus der alten Datei bleiben vergeben, damit keine Rechnungsnummer doppelt entsteht.
        data.usedNumbers = BillingStore.numbers(in: raw)
        loadProblem = .damaged(backup: backup)
    }

    /// Noch einmal lesen, wenn die Datei vorhin nicht erreichbar war (App wieder vorn, iPhone entsperrt).
    func retryLoading() {
        if loadProblem == .unavailable { load() }
    }

    /// Der Nutzer hat den Hinweis auf die beschädigte Datei gelesen.
    func acknowledgeLoadProblem() {
        if loadProblem != .unavailable { loadProblem = nil }
    }

    /// Noch einmal sichern, nachdem es nicht geklappt hat.
    func retrySaving() { persist() }

    nonisolated static func backupURL(for url: URL, number: Int = 1) -> URL {
        url.deletingPathExtension().appendingPathExtension(number == 1 ? "gesichert.json" : "gesichert-\(number).json")
    }

    /// Alle beiseitegelegten Dateien, älteste zuerst.
    nonisolated static func backups(for url: URL) -> [URL] {
        var found: [URL] = []
        while FileManager.default.fileExists(atPath: backupURL(for: url, number: found.count + 1).path) {
            found.append(backupURL(for: url, number: found.count + 1))
        }
        return found
    }

    /// Je Lesefehler eine eigene Kopie; dieselbe Datei wird nicht zweimal abgelegt. `nil`, wenn das Kopieren nicht gelang.
    nonisolated private static func keepBackup(of raw: Data, for url: URL) -> URL? {
        let existing = backups(for: url)
        if let same = existing.first(where: { (try? Data(contentsOf: $0)) == raw }) { return same }
        let target = backupURL(for: url, number: existing.count + 1)
        guard (try? raw.write(to: target, options: [.atomic, .completeFileProtection])) != nil,
              (try? Data(contentsOf: target)) == raw else { return nil }
        return target
    }

    /// Alle Dokumentnummern, die sich in einer beschädigten Datei noch finden lassen: AN-2026-001, RE-2026-014 … und eigene
    /// Formate wie „2026/17“ (dort, wo die Datei eine Nummer nennt).
    nonisolated static func numbers(in raw: Data) -> [String] {
        let text = String(decoding: raw, as: UTF8.self)
        guard let pattern = try? NSRegularExpression(pattern: #"(?:AN|RE)-[0-9]{4}-[0-9]{1,9}"#) else { return [] }
        let found = pattern.matches(in: text, range: NSRange(text.startIndex..., in: text))
            .compactMap { Range($0.range, in: text).map { String(text[$0]) } }
        return Array(Set(found + namedNumbers(in: text))).sorted()
    }

    nonisolated private static func namedNumbers(in text: String) -> [String] {
        let string = #""(?:[^"\\]|\\.)*""#
        func matches(_ pattern: String, in text: String, group: Int) -> [String] {
            guard let regex = try? NSRegularExpression(pattern: pattern) else { return [] }
            return regex.matches(in: text, range: NSRange(text.startIndex..., in: text))
                .compactMap { Range($0.range(at: group), in: text).map { String(text[$0]) } }
        }
        let single = matches(#""(?:number|registeredNumber|cancelsNumber|cancelledByNumber)"\s*:\s*("# + string + ")", in: text, group: 1)
        let used = matches(#""usedNumbers"\s*:\s*\[([^\]]*)"#, in: text, group: 1).flatMap { matches(string, in: $0, group: 0) }
        return (single + used).compactMap { try? JSONDecoder().decode([String].self, from: Data("[\($0)]".utf8)).first }
            .filter(FieldFormat.isFilled)
    }

    nonisolated static var defaultURL: URL? {
        guard let dir = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first else { return nil }
        return dir.appendingPathComponent("handfest-billing.json")
    }

    private static let decoder: JSONDecoder = {
        let d = JSONDecoder()
        d.dateDecodingStrategy = .iso8601
        return d
    }()

    private static let encoder: JSONEncoder = {
        let e = JSONEncoder()
        e.dateEncodingStrategy = .iso8601
        return e
    }()

    private func persist() {
        guard let fileURL else { return }
        guard loadProblem != .unavailable else {
            saveFailed = true
            return
        }
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try BillingStore.encoder.encode(data).write(to: fileURL, options: [.atomic, .completeFileProtection])
            saveFailed = false
            removeUnusedImages()
        } catch {
            // Schreibfehler (z. B. voller Speicher): Daten bleiben im Arbeitsspeicher, die App sagt es und versucht es erneut.
            saveFailed = true
        }
    }

    // MARK: Lesen

    var documents: [BillingDocument] { data.documents }
    var company: Company { data.company }
    var customers: [Customer] { data.customers.sorted { $0.party.name.localizedCaseInsensitiveCompare($1.party.name) == .orderedAscending } }
    var articles: [Article] { data.articles }

    /// Rechnungen (auch Abschlags- und Schlussrechnungen), neueste zuerst.
    var invoices: [BillingDocument] {
        data.documents.filter { $0.kind.isInvoice }.sorted { ($0.issueDate, $0.number) > ($1.issueDate, $1.number) }
    }

    var offers: [BillingDocument] {
        data.documents.filter { $0.kind == .offer }.sorted { ($0.issueDate, $0.number) > ($1.issueDate, $1.number) }
    }

    /// Die ersten geschriebenen Dokumente mit Kunde und Positionen (Bezahlseite); Stornorechnungen zählen nicht.
    func firstDocuments(_ count: Int) -> [BillingDocument] {
        Array(data.documents
            .filter { $0.cancelsNumber == nil && !$0.items.isEmpty && !$0.customer.name.isEmpty }
            .sorted { ($0.issueDate, $0.number) < ($1.issueDate, $1.number) }
            .prefix(count))
    }

    func document(_ id: UUID) -> BillingDocument? { data.documents.first { $0.id == id } }

    /// Anzahl geschriebener Dokumente für die Gratis-Grenze. Eine Stornorechnung zählt nicht: Berichtigen muss immer gehen.
    var documentCount: Int { data.documents.filter { $0.cancelsNumber == nil }.count }

    /// Die Kopie ersetzt eine stornierte Rechnung und es gibt noch keinen Ersatz: Das ist eine Berichtigung und immer erlaubt.
    func isCorrection(copying id: UUID) -> Bool {
        guard var source = document(id) else { return false }
        if let number = source.cancelsNumber, let original = data.documents.first(where: { $0.number == number }) { source = original }
        guard source.cancelledByNumber != nil else { return false }
        // Den Ersatz zum selben Angebot gibt es schon: Die „Kopie“ öffnet ihn nur.
        if source.kind != .partialInvoice, let offerID = source.convertedFrom, finalInvoice(for: offerID) != nil { return true }
        return !data.documents.contains { $0.copiedFrom == source.id && $0.cancelledByNumber == nil }
    }

    // MARK: Nummern

    /// Die zuletzt vergebene Rechnungsnummer (gesendet, bezahlt oder Storno); „Alle Daten löschen“ nennt sie.
    var lastInvoiceNumber: String? { data.documents.last { $0.kind.isInvoice && $0.isLocked }?.number }

    static func prefix(for kind: DocumentKind) -> String { kind == .offer ? "AN" : "RE" }

    func nextNumber(for kind: DocumentKind, date: Date = .now) -> String {
        let prefix = BillingStore.prefix(for: kind)
        let year = Calendar.inApp.component(.year, from: date)
        // Wer zuletzt ein eigenes Format eingetragen hat („2026/17“), bekommt es weitergezählt.
        if let own = ownFormat(prefix), let next = nextNumber(own, year: year, yearGroup: own.yearGroups.first) { return next }
        return Numbering.next(prefix: prefix, year: year, existing: takenNumbers)
    }

    private var takenNumbers: [String] { data.documents.map(\.number) + data.usedNumbers }

    private struct OwnFormat {
        let key: String
        let last: String
        let lastYear: Int
        /// Wo das Jahr steht; mehrere Stellen = nicht zu unterscheiden, der Nutzer entscheidet; leer = kein Jahr.
        let yearGroups: [Int]
    }

    /// Das eigene Nummernformat, wenn das jüngste Dokument dieser Art eines hat.
    private func ownFormat(_ prefix: String) -> OwnFormat? {
        let calendar = Calendar.inApp
        let own = data.documents.filter { BillingStore.prefix(for: $0.kind) == prefix }
            .map { (number: $0.number, year: calendar.component(.year, from: $0.issueDate)) }
        guard let last = own.last, !Numbering.isStandard(last.number, prefix: prefix) else { return nil }
        let key = prefix + " " + Numbering.shape(last.number)
        var groups = Numbering.yearGroups(in: last.number, year: last.year, earlier: Array(own.dropLast()))
        if groups.count > 1, let answer = data.numberYearGroups[key], groups.contains(answer) { groups = [answer] }
        return OwnFormat(key: key, last: last.number, lastYear: last.year, yearGroups: groups)
    }

    private func nextNumber(_ own: OwnFormat, year: Int, yearGroup: Int?) -> String? {
        Numbering.next(after: own.last, lastYear: own.lastYear, year: year, existing: takenNumbers, yearGroup: yearGroup,
                       hasYear: !own.yearGroups.isEmpty)
    }

    /// „26/26“: Welche Zahl das Jahr ist, lässt sich nicht erkennen. Die App fragt einmal und merkt sich die Antwort.
    struct NumberQuestion: Equatable, Sendable {
        struct Option: Hashable, Sendable {
            var yearGroup: Int
            /// So ginge es weiter.
            var next: String
        }
        var key: String
        var number: String
        var options: [Option]
    }

    func numberQuestion(date: Date = .now) -> NumberQuestion? {
        let year = Calendar.inApp.component(.year, from: date)
        for prefix in [BillingStore.prefix(for: .invoice), BillingStore.prefix(for: .offer)] {
            guard let own = ownFormat(prefix), own.yearGroups.count > 1 else { continue }
            let options = own.yearGroups.compactMap { group in
                nextNumber(own, year: year, yearGroup: group).map { NumberQuestion.Option(yearGroup: group, next: $0) }
            }
            if options.count > 1 { return NumberQuestion(key: own.key, number: own.last, options: options) }
        }
        return nil
    }

    func answer(_ question: NumberQuestion, with option: NumberQuestion.Option) {
        data.numberYearGroups[question.key] = option.yearGroup
        persist()
    }

    // MARK: Anlegen

    /// Neue leere Rechnung oder neues leeres Angebot (noch nicht gespeichert).
    func draft(_ kind: DocumentKind, date: Date = .now) -> BillingDocument {
        let date = Day.noon(date)
        var doc = BillingDocument(kind: kind, number: nextNumber(for: kind, date: date), issueDate: date)
        if kind.isInvoice {
            doc.serviceDate = date
            doc.dueDate = Calendar.inApp.date(byAdding: .day, value: company.paymentDays, to: date)
        } else {
            // Angebote gelten üblicherweise 30 Tage.
            doc.dueDate = Calendar.inApp.date(byAdding: .day, value: 30, to: date)
        }
        if company.isSmallBusiness { doc.note = T("note.smallBusiness") }
        if kind.isInvoice, company.prefersEInvoice { doc.wantsEInvoice = true }
        return doc
    }

    /// Speichert ein neues oder geändertes Dokument. Kunden ohne Eintrag landen im Kundenverzeichnis.
    /// Ausgestellte Rechnungen sind gesperrt: Übernommen werden dort nur Zahlungen, die Wahl der Dateien zum Teilen und
    /// eine noch fehlende E-Mail des Kunden.
    func save(_ doc: BillingDocument) {
        var doc = doc
        let previous = document(doc.id)
        if let index = data.documents.firstIndex(where: { $0.id == doc.id }), isLocked(data.documents[index]) {
            // Gesperrt heißt vergeben; das bleibt vermerkt, auch wenn die letzte Zahlung wieder verschwindet.
            if data.documents[index].registeredNumber == nil { data.documents[index].registeredNumber = data.documents[index].number }
            data.documents[index].payments = doc.payments
            if !doc.payments.isEmpty { markUsed(at: index) }
            data.documents[index].wantsEInvoice = doc.wantsEInvoice
            // Die Empfänger-Adresse der E-Rechnung ist kein Rechnungsinhalt nach § 14 UStG: fehlt sie, darf sie dazu.
            if data.documents[index].customer.email.isEmpty { data.documents[index].customer.email = doc.customer.email }
            persist()
            return
        }
        if doc.registeredNumber == nil { doc.registeredNumber = previous?.registeredNumber }
        for i in doc.items.indices { doc.items[i].setSmallBusiness(company.isSmallBusiness) }
        // Die Abzüge kommen immer frisch aus den Abschlägen, nie aus einem alten Stand der Ansicht.
        if let offerID = doc.convertedFrom, doc.kind == .invoice || doc.kind == .finalInvoice, doc.deductions != nil || doc.prepaidCents == 0 {
            doc.deduct(deductiblePartials(for: offerID))
        }
        if let index = data.documents.firstIndex(where: { $0.id == doc.id }) {
            data.documents[index] = doc
        } else {
            data.documents.append(doc)
        }
        // Sobald Geld eingegangen ist, ist die Nummer vergeben.
        if doc.kind.isInvoice, !doc.payments.isEmpty, let index = data.documents.firstIndex(where: { $0.id == doc.id }) { markUsed(at: index) }
        if doc.customer != previous?.customer { rememberCustomer(doc.customer) }
        persist()
    }

    private func markUsed(at index: Int) {
        let number = data.documents[index].number
        data.documents[index].registeredNumber = number
        if !data.usedNumbers.contains(number) { data.usedNumbers.append(number) }
    }

    /// Fest wie `BillingDocument.isLocked`; dazu ein nie gesendeter Abschlag, den eine gesendete Schlussrechnung aus einer
    /// älteren Fassung schon abzieht.
    func isLocked(_ doc: BillingDocument) -> Bool { doc.isLocked || finalInvoiceBlockingCancel(of: doc.id) != nil }

    /// Was mit einem Dokument gerade erlaubt ist (Menü und Felder der Ansicht richten sich danach).
    struct Rights: Equatable, Sendable {
        var edit: Bool
        var delete: Bool
        var cancel: Bool
        /// Neue Zahlungen erst, wenn die Rechnung gesendet ist.
        var pay: Bool
    }

    func rights(for doc: BillingDocument) -> Rights {
        let locked = isLocked(doc)
        let isOpenInvoice = doc.kind.isInvoice && doc.sentAt != nil && doc.cancelledByNumber == nil && doc.cancelsNumber == nil
        return Rights(edit: !locked, delete: !locked && sentPartials(of: doc).isEmpty, cancel: isOpenInvoice, pay: isOpenInvoice && doc.totals.dueCents > 0)
    }

    /// Gesendete, nicht stornierte Abschläge dieses Angebots. Solange es sie gibt, bleibt das Angebot: Nur über das Angebot weiß
    /// die Schlussrechnung, was schon verlangt wurde.
    func sentPartials(of offer: BillingDocument) -> [BillingDocument] {
        offer.kind == .offer ? partialInvoices(for: offer.id).filter(\.countsAsDeduction) : []
    }

    /// Löscht Entwürfe und Angebote. Ausgestellte Rechnungen bleiben (nur Storno), Angebote mit gesendetem Abschlag auch; dann `false`.
    @discardableResult
    func delete(_ id: UUID) -> Bool {
        guard let removed = document(id), rights(for: removed).delete else { return false }
        data.documents.removeAll { $0.id == id }
        if removed.kind == .partialInvoice { refreshDeductions(of: removed.convertedFrom) }
        // Bilder nur löschen, wenn kein anderes Dokument sie noch nutzt (Angebot → Rechnung teilt die Fotos).
        removed.photoFileNames.forEach(discardImage)
        if removed.hasSignature { discardImage(ImageStore.signatureName(for: removed.id)) }
        persist()
        return true
    }

    /// Ein Tipp: aus dem Angebot wird eine Rechnung (das Angebot gilt danach als angenommen).
    @discardableResult
    func convertToInvoice(_ offerID: UUID, date: Date = .now) -> BillingDocument? {
        guard let offer = document(offerID) else { return nil }
        let date = Day.noon(date)
        // Kein doppeltes Abrechnen (Astra Runde 2): gibt es schon die Rechnung zum Angebot, wird sie geöffnet statt neu erzeugt.
        if let existing = finalInvoice(for: offerID) { return existing }
        var invoice = Conversion.invoice(from: offer, number: nextNumber(for: .invoice, date: date), date: date, paymentDays: company.paymentDays)
        if invoice.wantsEInvoice == nil, company.prefersEInvoice { invoice.wantsEInvoice = true }
        // Gab es Abschläge, wird daraus die Schlussrechnung: gesendete, nicht stornierte Abschläge werden einzeln abgezogen.
        invoice.deduct(deductiblePartials(for: offerID))
        data.documents.append(invoice)
        setDecision(.accepted, for: offerID)
        persist()
        return invoice
    }

    /// Ein Abschlag kommt dazu (gesendet) oder fällt weg (storniert): Eine noch nicht gesendete Schlussrechnung zieht mit.
    private func refreshDeductions(of offerID: UUID?) {
        guard let offerID, let final = finalInvoice(for: offerID), !final.isLocked,
              let index = data.documents.firstIndex(where: { $0.id == final.id }) else { return }
        data.documents[index].deduct(deductiblePartials(for: offerID))
    }

    private func deductiblePartials(for offerID: UUID) -> [BillingDocument] {
        partialInvoices(for: offerID).filter(\.countsAsDeduction)
    }

    /// Gültige Rechnung oder Schlussrechnung, die schon aus diesem Angebot entstanden ist (stornierte zählen nicht).
    func finalInvoice(for offerID: UUID) -> BillingDocument? {
        data.documents.first {
            $0.convertedFrom == offerID && ($0.kind == .invoice || $0.kind == .finalInvoice) && $0.cancelledByNumber == nil
        }
    }

    /// Abschlagsrechnungen zu diesem Angebot, auch noch nicht gesendete (stornierte zählen nicht).
    func partialInvoices(for offerID: UUID) -> [BillingDocument] {
        data.documents.filter { $0.convertedFrom == offerID && $0.kind == .partialInvoice && $0.cancelledByNumber == nil }
    }

    /// Abschläge im Entwurf: Die noch nicht gesendete Schlussrechnung zieht sie nicht ab (Hinweis dort).
    func undeductedPartials(of doc: BillingDocument) -> [BillingDocument] {
        guard let offerID = doc.convertedFrom, doc.kind == .invoice || doc.kind == .finalInvoice, !doc.isLocked else { return [] }
        return partialInvoices(for: offerID).filter { !$0.countsAsDeduction }
    }

    /// Stornierte Rechnungen desselben Auftrags, auf die schon Geld eingegangen ist: Die neue Rechnung zieht es nicht ab (Hinweis dort).
    func paidCancelledInvoices(before doc: BillingDocument) -> [BillingDocument] {
        guard doc.kind.isInvoice, !doc.isLocked else { return [] }
        return data.documents.filter {
            $0.cancelledByNumber != nil && $0.paidCents > 0
                && ($0.id == doc.copiedFrom || ($0.convertedFrom != nil && $0.convertedFrom == doc.convertedFrom))
        }
    }

    /// Die gesendete Rechnung, die diesen noch nicht gesendeten Abschlag nicht abzieht: Beides zusammen verlangte zu viel.
    func finalInvoiceBlockingSend(of doc: BillingDocument) -> BillingDocument? {
        guard doc.kind == .partialInvoice, doc.sentAt == nil, let offerID = doc.convertedFrom,
              let final = finalInvoice(for: offerID), final.isLocked, finalInvoiceBlockingCancel(of: doc.id) == nil else { return nil }
        return final
    }

    /// Prüfliste eines Dokuments mit allem, was nur der Speicher weiß (doppelte Nummer, Schlussrechnung schon gesendet).
    func checks(for doc: BillingDocument) -> [ChecklistItem] {
        guard doc.kind.isInvoice else { return Checklist.offerChecks(doc, company: issuer(for: doc)) }
        let checks = Checklist.check(doc, company: issuer(for: doc), otherNumbers: otherNumbers(than: doc.id))
        guard finalInvoiceBlockingSend(of: doc) != nil else { return checks }
        return [ChecklistItem(key: .partialTooLate, ok: false, eInvoiceOnly: false)] + checks
    }

    /// Abgezogene Abschläge, die noch nicht bezahlt sind (Hinweis an der Schlussrechnung).
    func openDeductions(of doc: BillingDocument) -> [BillingDocument] {
        guard doc.cancelsNumber == nil, doc.cancelledByNumber == nil else { return [] }
        return (doc.deductions ?? []).compactMap { part in data.documents.first { $0.number == part.number } }
            .filter { DocumentStatus.of($0) != .paid }
    }

    /// Ein Abschlag, den eine gesendete Schlussrechnung abzieht, lässt sich erst nach deren Storno stornieren.
    func finalInvoiceBlockingCancel(of id: UUID) -> BillingDocument? {
        guard let doc = document(id), doc.kind == .partialInvoice, let offerID = doc.convertedFrom,
              let final = finalInvoice(for: offerID), final.isLocked,
              final.deductions?.contains(where: { $0.number == doc.number }) ?? (final.prepaidCents > 0) else { return nil }
        return final
    }

    /// Nummern aller anderen Dokumente und jede früher vergebene Nummer (die Prüfliste meldet doppelte).
    func otherNumbers(than id: UUID) -> Set<String> {
        var numbers = Set(data.documents.filter { $0.id != id }.map(\.number))
        // Die eigene vergebene Nummer zählt nicht als fremd; ältere Fassungen haben sie nicht eigens vermerkt.
        let own = document(id).flatMap { $0.registeredNumber ?? ($0.isLocked || $0.sentAt != nil ? $0.number : nil) }
        numbers.formUnion(data.usedNumbers.filter { $0 != own })
        return numbers
    }

    /// Setzt das Datum eines alten Entwurfs auf heute; die Fälligkeit wandert mit. `nil`, wenn es nichts zu tun gibt.
    @discardableResult
    func moveToToday(_ id: UUID, today: Date = .now) -> BillingDocument? {
        guard let index = data.documents.firstIndex(where: { $0.id == id }), !isLocked(data.documents[index]),
              data.documents[index].hasOldDate(today: today) else { return nil }
        data.documents[index].moveDate(to: today, paymentDays: data.documents[index].kind == .offer ? 30 : company.paymentDays)
        persist()
        return data.documents[index]
    }

    /// Abschlagsrechnung über einen Anteil des Angebots (z. B. 30 %). Nach der Schlussrechnung kein weiterer Abschlag, und
    /// auch keiner, mit dem alle Abschläge zusammen den ganzen Betrag erreichen: Dann ist die Schlussrechnung dran.
    @discardableResult
    func partialInvoice(from offerID: UUID, basisPoints: Int, date: Date = .now) -> BillingDocument? {
        guard let offer = document(offerID), finalInvoice(for: offerID) == nil else { return nil }
        let date = Day.noon(date)
        let invoice = Conversion.partial(from: offer, basisPoints: basisPoints, number: nextNumber(for: .invoice, date: date),
                                         date: date, paymentDays: company.paymentDays)
        var probe = offer
        probe.deductions = (partialInvoices(for: offerID) + [invoice]).map(Deduction.init(partial:))
        let rest = probe.remainder
        guard rest.reduce(0, { $0 + $1.netCents }) > 0, rest.reduce(0, { $0 + $1.netCents + $1.taxCents }) > 0 else { return nil }
        data.documents.append(invoice)
        setDecision(.accepted, for: offerID)
        persist()
        return invoice
    }

    /// Storniert eine gesendete Rechnung: neue Storno-Rechnung mit eigener Nummer, gleichen Positionen und Verweis auf
    /// das Original; das Original gilt danach als storniert. Nichts wird gelöscht (fortlaufende Nummern bleiben lückenlos).
    @discardableResult
    func cancel(_ id: UUID, date: Date = .now) -> BillingDocument? {
        guard let index = data.documents.firstIndex(where: { $0.id == id }) else { return nil }
        let original = data.documents[index]
        let date = Day.noon(date)
        guard original.kind.isInvoice, original.sentAt != nil,
              original.cancelledByNumber == nil, original.cancelsNumber == nil,
              finalInvoiceBlockingCancel(of: id) == nil else { return nil }
        var storno = BillingDocument(kind: .invoice, number: nextNumber(for: .invoice, date: date), issueDate: date)
        storno.customer = original.customer
        storno.buyerReference = original.buyerReference
        storno.serviceDate = original.isServicePending ? nil : original.serviceDate ?? original.issueDate
        storno.serviceEnd = original.serviceEnd
        storno.servicePending = original.servicePending
        storno.dueDate = date
        storno.items = original.items.filter { !$0.isSuggestion }.map { var item = $0; item.id = UUID(); return item }
        storno.discountBasisPoints = original.discountBasisPoints
        // Auch die abgezogenen Abschläge: Der Storno hebt genau den Betrag auf, den das Original verlangt hat.
        storno.prepaidCents = original.prepaidCents
        storno.deductions = original.deductions
        storno.note = original.note
        for note in TaxNote.missing(in: original, company: original.issuer ?? company) { storno.addNote(T(note.textKey)) }
        storno.homeownerHints = false
        storno.cancelsNumber = original.number
        storno.wantsEInvoice = original.wantsEInvoice
        storno.issuer = original.issuer
        data.documents[index].cancelledByNumber = storno.number
        data.documents.append(storno)
        if original.kind == .partialInvoice { refreshDeductions(of: original.convertedFrom) }
        replaceWithCopy(original)
        persist()
        return storno
    }

    /// Erst kopiert, dann storniert: Die noch nicht gesendete Kopie für denselben Kunden tritt an die Stelle des Originals.
    private func replaceWithCopy(_ original: BillingDocument) {
        guard let offerID = original.convertedFrom,
              let index = data.documents.firstIndex(where: {
                  $0.copiedFrom == original.id && $0.convertedFrom == nil && !$0.isLocked && $0.customer.name == original.customer.name
              }) else { return }
        data.documents[index].takePlace(of: original, offerID: offerID, partials: deductiblePartials(for: offerID))
    }

    /// Kopie mit neuer Nummer und heutigem Datum. Ist das Original storniert, tritt die Kopie an seine Stelle: Sie gehört
    /// weiter zum Angebot und zieht dieselben Abschläge ab. Die Kopie einer gültigen Rechnung ist eine eigene, neue Rechnung.
    @discardableResult
    func duplicate(_ id: UUID, date: Date = .now) -> BillingDocument? {
        guard var source = document(id) else { return nil }
        // Kopie einer Stornorechnung: gemeint ist die Rechnung, die sie aufgehoben hat.
        if let number = source.cancelsNumber, let original = data.documents.first(where: { $0.number == number }) { source = original }
        let replaced = source.cancelledByNumber == nil ? nil : source.convertedFrom
        // Die neue Rechnung zum selben Angebot gibt es schon: öffnen statt doppelt abrechnen.
        if let replaced, source.kind != .partialInvoice, let existing = finalInvoice(for: replaced) { return existing }
        var copy = draft(source.kind == .offer ? .offer : .invoice, date: date)
        copy.customer = source.customer
        copy.buyerReference = source.buyerReference
        copy.items = source.items.map { var item = $0; item.id = UUID(); return item }
        copy.discountBasisPoints = source.discountBasisPoints
        copy.note = source.note
        copy.skonto = source.skonto
        copy.applyTaxStatus(of: company)
        if copy.wantsEInvoice == nil { copy.wantsEInvoice = source.wantsEInvoice }
        if copy.kind.isInvoice { copy.copiedFrom = source.id }
        if let replaced { copy.takePlace(of: source, offerID: replaced, partials: deductiblePartials(for: replaced)) }
        data.documents.append(copy)
        persist()
        return copy
    }

    func setDecision(_ decision: OfferDecision?, for offerID: UUID) {
        guard let index = data.documents.firstIndex(where: { $0.id == offerID }) else { return }
        data.documents[index].decision = decision
        persist()
    }

    /// Firmendaten, mit denen ein Dokument gezeigt und erzeugt wird: festgeschrieben ab dem Versand, sonst die aktuellen.
    func issuer(for doc: BillingDocument) -> Company { doc.issuer ?? company }

    /// Markiert als gesendet und schreibt damit alles fest: Firmendaten, Zahlungen bis dahin und die verschickten Dateien
    /// (`files`), die später genau so wieder herauskommen. `false`, wenn der Abschlag nicht mehr gesendet werden darf.
    @discardableResult
    func markSent(_ id: UUID, date: Date = .now, files: [URL] = []) -> Bool {
        guard let index = data.documents.firstIndex(where: { $0.id == id }) else { return false }
        let doc = data.documents[index]
        guard finalInvoiceBlockingSend(of: doc) == nil else { return false }
        guard doc.kind == .offer || doc.sentAt == nil else { return true }
        data.documents[index].number = doc.number.trimmingCharacters(in: .whitespacesAndNewlines)
        data.documents[index].sentAt = date
        if doc.issuer == nil { data.documents[index].issuer = company }
        // Was der Kunde bekommen hat, steht fest: auch die Hinweise für Privatkunden.
        data.documents[index].homeownerHints = doc.showsHomeownerHints
        markUsed(at: index)
        if doc.kind.isInvoice {
            data.documents[index].issuedPayments = doc.payments
            SentArchive.keep(files, for: id)
        }
        if doc.kind == .partialInvoice { refreshDeductions(of: doc.convertedFrom) }
        persist()
        return true
    }

    func addPayment(_ payment: Payment, to id: UUID) {
        guard let index = data.documents.firstIndex(where: { $0.id == id }) else { return }
        data.documents[index].payments.append(payment)
        if data.documents[index].kind.isInvoice { markUsed(at: index) }
        persist()
    }

    /// „Rückgängig“ gleich nach dem Erfassen: nimmt genau diese Zahlung wieder heraus. Die Rechnung selbst bleibt, wie sie ist.
    @discardableResult
    func removePayment(_ paymentID: UUID, from id: UUID) -> Bool {
        guard let index = data.documents.firstIndex(where: { $0.id == id }),
              data.documents[index].payments.contains(where: { $0.id == paymentID }) else { return false }
        if data.documents[index].registeredNumber == nil { data.documents[index].registeredNumber = data.documents[index].number }
        data.documents[index].removePayments([paymentID])
        persist()
        return true
    }

    /// Übernimmt geänderte Zahlungen; alles andere an der Rechnung bleibt.
    func setPayments(_ payments: [Payment], of id: UUID) {
        guard let index = data.documents.firstIndex(where: { $0.id == id }) else { return }
        data.documents[index].payments = payments
        if data.documents[index].kind.isInvoice, !payments.isEmpty { markUsed(at: index) }
        persist()
    }

    /// Restbetrag als bezahlt erfassen, ganz oder mit dem vereinbarten Abzug.
    func markPaid(_ id: UUID, date: Date = .now, withSkonto: Bool = false) {
        guard var doc = document(id), doc.totals.dueCents > 0 else { return }
        doc.settle(withSkonto: withSkonto, on: date)
        setPayments(doc.payments, of: id)
    }

    /// „Als bezahlt markieren“ mit einem Tipp: bucht nur, wenn Betrag und Tag eindeutig sind. `false` heißt: das Zahlungsblatt öffnen.
    func markPaidIfClear(_ id: UUID, date: Date = .now) -> Bool {
        guard document(id)?.asksBeforePaid != true else { return false }
        markPaid(id, date: date)
        return true
    }

    // MARK: Kunden, Artikel, Firma

    func saveCustomer(_ customer: Customer) {
        if let index = data.customers.firstIndex(where: { $0.id == customer.id }) {
            data.customers[index] = customer
        } else {
            data.customers.append(customer)
        }
        persist()
    }

    func deleteCustomer(_ id: UUID) {
        data.customers.removeAll { $0.id == id }
        persist()
    }

    /// „Rückgängig“ nach dem Löschen.
    func restoreCustomer(_ customer: Customer) {
        guard !data.customers.contains(where: { $0.id == customer.id }) else { return }
        data.customers.append(customer)
        persist()
    }

    /// Trägt einen neuen Kunden ins Verzeichnis ein oder ergänzt dort Leeres. Was im Verzeichnis steht, ändert nur der Nutzer
    /// selbst dort. Gleicher Name mit anderer Anschrift ist ein anderer Kunde.
    private func rememberCustomer(_ party: Party) {
        guard FieldFormat.isFilled(party.name) else { return }
        if let index = data.customers.firstIndex(where: { $0.party.isSameName(as: party) && $0.party.fitsAddress(of: party) }) {
            data.customers[index].party.fillBlanks(from: party)
        } else {
            data.customers.append(Customer(party: party))
        }
    }

    /// Dokumente eines Kunden, neueste zuerst: nach Name; gibt es den Namen mehrfach, entscheidet die Anschrift.
    func documents(for customer: Customer) -> [BillingDocument] {
        let isUnique = data.customers.filter { $0.party.isSameName(as: customer.party) }.count < 2
        return data.documents
            .filter { $0.customer.isSameName(as: customer.party) && (isUnique || $0.customer.fitsAddress(of: customer.party)) }
            .sorted { $0.issueDate > $1.issueDate }
    }

    func saveArticle(_ article: Article) {
        if let index = data.articles.firstIndex(where: { $0.id == article.id }) {
            data.articles[index] = article
        } else {
            data.articles.append(article)
        }
        persist()
    }

    /// „Rückgängig“ nach dem Löschen: zurück an seinen Platz.
    func restoreArticle(_ article: Article, at index: Int) {
        guard !data.articles.contains(where: { $0.id == article.id }) else { return }
        data.articles.insert(article, at: min(max(0, index), data.articles.count))
        persist()
    }

    func deleteArticle(_ id: UUID) {
        data.articles.removeAll { $0.id == id }
        persist()
    }

    /// Sichert die Firmendaten. Wird „Kleinunternehmer“ umgeschaltet, ziehen Artikel, Angebote und Entwürfe mit;
    /// ausgestellte Rechnungen bleiben, wie sie sind.
    func saveCompany(_ company: Company) {
        let switched = company.isSmallBusiness != data.company.isSmallBusiness
        data.company = company
        if switched {
            for index in data.articles.indices { data.articles[index].item.setSmallBusiness(company.isSmallBusiness) }
            for index in data.documents.indices where !isLocked(data.documents[index]) {
                data.documents[index].applyTaxStatus(of: company, updatesNote: true)
                data.documents[index].followTaxStatus(of: company)
            }
        }
        persist()
    }

    /// Entfernte Bilder. Ihre Dateien verschwinden erst, wenn gesichert ist, dass kein Dokument und keine Firmendaten sie mehr zeigen.
    /// Sonst fehlten sie nach einem gescheiterten Sichern beim nächsten Start.
    @ObservationIgnored private var unusedImages: Set<String> = []

    /// Vor der Änderung aufrufen, die das Foto, die Unterschrift oder das Logo entfernt; das nächste Sichern räumt die Datei weg.
    func discardImage(_ name: String) {
        if !name.isEmpty { unusedImages.insert(name) }
    }

    /// Unter diesem Namen liegt wieder ein neues Bild (neue Unterschrift).
    func keepImage(_ name: String) { unusedImages.remove(name) }

    private func removeUnusedImages() {
        guard !unusedImages.isEmpty else { return }
        var used: Set<String> = [data.company.logoFileName]
        for doc in data.documents {
            used.formUnion(doc.photoFileNames)
            if doc.hasSignature { used.insert(ImageStore.signatureName(for: doc.id)) }
            if let logo = doc.issuer?.logoFileName { used.insert(logo) }
        }
        let gone = unusedImages.subtracting(used)
        gone.forEach(ImageStore.delete)
        unusedImages.subtract(gone)
    }

    func isLogoInUse(_ name: String) -> Bool { data.documents.contains { $0.issuer?.logoFileName == name } }

    /// Löscht alles (Profil › Alle Daten löschen). `false`: Es ging nicht, und alles ist noch da.
    @discardableResult
    func deleteAll() -> Bool {
        let before = data, problem = loadProblem
        data = BillingData()
        if fileURL != nil { loadProblem = nil }
        persist()
        // Bei vollem Speicher lässt sich nichts schreiben, die alte Datei aber noch entfernen.
        if saveFailed, let fileURL, (try? FileManager.default.removeItem(at: fileURL)) != nil { saveFailed = false }
        guard !saveFailed else {
            data = before
            loadProblem = problem
            return false
        }
        if let fileURL {
            // Auch beiseitegelegte alte Fassungen, gesendete Rechnungen und geteilte Zwischendateien (PDF, XML, CSV) verschwinden.
            for backup in BillingStore.backups(for: fileURL) { try? FileManager.default.removeItem(at: backup) }
            SentArchive.deleteAll()
            ImageStore.deleteAll()
            SharedFiles.removeAll()
            unusedImages = []
        }
        return true
    }

    /// Übernimmt das Ergebnis des Einlesens (`BusinessBackup`). Lässt es sich nicht sichern, bleibt alles wie vorher: `false`.
    func adopt(_ merged: BillingData) -> Bool {
        guard loadProblem != .unavailable else { return false }
        let before = data, hadFailed = saveFailed
        data = merged
        persist()
        guard fileURL != nil, saveFailed else { return true }
        data = before
        saveFailed = hadFailed
        return false
    }

    /// Ersetzt alles durch Beispieldaten (nur für Bildschirmfotos).
    func replaceAll(with sample: BillingData) {
        data = sample
        persist()
    }

    // MARK: Übersicht

    /// Summen für die Karte „Noch offen / Überfällig“ (nur gesendete Rechnungen).
    func openSummary(today: Date? = nil) -> (open: Int, overdue: Int) {
        var open = 0, overdue = 0
        for doc in invoices {
            switch DocumentStatus.of(doc, today: today ?? self.today) {
            case .sent, .partlyPaid: open += doc.totals.dueCents
            case .overdue:
                open += doc.totals.dueCents
                overdue += doc.totals.dueCents
            default: break
            }
        }
        return (open, overdue)
    }

    /// Bezahlte Beträge im laufenden Monat (Start › „Zuletzt bezahlt“).
    func paidThisMonth(today: Date? = nil) -> Int {
        let cal = Calendar.inApp
        return data.documents.filter(\.kind.isInvoice).flatMap(\.payments)
            .filter { cal.isDate($0.date, equalTo: today ?? self.today, toGranularity: .month) }
            .reduce(0) { $0 + $1.amountCents }
    }

    /// Bezahlte Beträge im laufenden Jahr (Mehr › Übersicht).
    func paidThisYear(today: Date? = nil) -> Int {
        let year = Calendar.inApp.component(.year, from: today ?? self.today)
        return data.documents.filter(\.kind.isInvoice).flatMap(\.payments)
            .filter { Calendar.inApp.component(.year, from: $0.date) == year }
            .reduce(0) { $0 + $1.amountCents }
    }
}

extension Conversion {
    /// Abschlagsrechnung: je Steuersatz eine Zeile mit dem Anteil am Netto des Angebots (nach Rabatt).
    static func partial(from offer: BillingDocument, basisPoints: Int, number: String, date: Date, paymentDays: Int) -> BillingDocument {
        var invoice = BillingDocument(kind: .partialInvoice, number: number, issueDate: date)
        // Ein Abschlag geht oft vor der Arbeit hinaus: ohne Datum im Angebot sagt er „noch nicht erbracht“, statt eines zu erfinden.
        invoice.serviceDate = offer.serviceDate
        invoice.serviceEnd = offer.serviceEnd
        invoice.servicePending = offer.serviceDate == nil ? true : nil
        invoice.dueDate = Calendar.inApp.date(byAdding: .day, value: paymentDays, to: date)
        invoice.customer = offer.customer
        invoice.buyerReference = offer.buyerReference
        invoice.note = offer.note
        invoice.convertedFrom = offer.id
        let percent = basisPoints % 100 == 0 ? "\(basisPoints / 100)" : String(format: "%.2f", Double(basisPoints) / 100)
        for part in offer.totals.breakdown {
            let amount = Money.roundDiv(part.basisCents * basisPoints, 10_000)
            invoice.items.append(LineItem(title: T("partial.line", percent, offer.number), quantityMilli: 1000, unit: .lumpSum,
                                          unitPriceCents: amount, tax: part.rate))
        }
        return invoice
    }
}

extension BillingDocument {
    /// Tritt an die Stelle einer stornierten Rechnung desselben Angebots.
    mutating func takePlace(of original: BillingDocument, offerID: UUID, partials: [BillingDocument]) {
        convertedFrom = offerID
        if original.kind == .partialInvoice {
            kind = .partialInvoice
            if original.isServicePending { (serviceDate, serviceEnd, servicePending) = (nil, nil, true) }
        } else {
            deduct(partials)
        }
    }
}

extension Party {
    private static func key(_ text: String) -> String { text.lowercased().filter { !$0.isWhitespace } }

    func isSameName(as other: Party) -> Bool { Party.key(name) == Party.key(other.name) }

    /// Straße, PLZ und Ort widersprechen sich nicht (gleich oder auf einer Seite noch leer).
    func fitsAddress(of other: Party) -> Bool {
        [\Party.street, \Party.postcode, \Party.city].allSatisfy { path in
            let mine = Party.key(self[keyPath: path]), theirs = Party.key(other[keyPath: path])
            return mine.isEmpty || theirs.isEmpty || mine == theirs
        }
    }

    /// Übernimmt nur, was hier noch leer ist.
    mutating func fillBlanks(from other: Party) {
        if street.isEmpty && postcode.isEmpty && city.isEmpty { countryCode = other.countryCode }
        for path in [\Party.contactPerson, \.street, \.postcode, \.city, \.email, \.phone, \.vatID, \.taxNumber]
        where !FieldFormat.isFilled(self[keyPath: path]) {
            self[keyPath: path] = other[keyPath: path]
        }
    }
}
