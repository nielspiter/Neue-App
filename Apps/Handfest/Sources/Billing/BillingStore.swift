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
}

extension BillingData {
    private enum CodingKeys: String, CodingKey { case documents, customers, articles, company, usedNumbers }

    /// Ältere gespeicherte Daten ohne `usedNumbers` laden weiter.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        documents = try c.decodeIfPresent([BillingDocument].self, forKey: .documents) ?? []
        customers = try c.decodeIfPresent([Customer].self, forKey: .customers) ?? []
        articles = try c.decodeIfPresent([Article].self, forKey: .articles) ?? []
        company = try c.decodeIfPresent(Company.self, forKey: .company) ?? Company()
        usedNumbers = try c.decodeIfPresent([String].self, forKey: .usedNumbers) ?? []
    }
}

/// Speicher für Angebote, Rechnungen, Kunden, Artikel und Firmendaten.
/// `fileURL == nil` hält alles nur im Speicher (Tests, Vorschau).
@MainActor
@Observable
final class BillingStore {
    private(set) var data: BillingData
    private let fileURL: URL?

    init(fileURL: URL? = BillingStore.defaultURL) {
        self.fileURL = fileURL
        if let fileURL, let raw = try? Data(contentsOf: fileURL),
           let decoded = try? BillingStore.decoder.decode(BillingData.self, from: raw) {
            data = decoded
        } else {
            data = BillingData()
        }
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
        do {
            try FileManager.default.createDirectory(at: fileURL.deletingLastPathComponent(), withIntermediateDirectories: true)
            try BillingStore.encoder.encode(data).write(to: fileURL, options: [.atomic, .completeFileProtection])
        } catch {
            // Schreibfehler (z. B. voller Speicher): Daten bleiben im Speicher und werden beim nächsten Sichern erneut geschrieben.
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

    func document(_ id: UUID) -> BillingDocument? { data.documents.first { $0.id == id } }

    /// Anzahl Dokumente, die schon geschrieben wurden (für die Gratis-Grenze).
    var documentCount: Int { data.documents.count }

    // MARK: Nummern

    static func prefix(for kind: DocumentKind) -> String { kind == .offer ? "AN" : "RE" }

    func nextNumber(for kind: DocumentKind, date: Date = .now) -> String {
        let prefix = BillingStore.prefix(for: kind)
        let year = Calendar.current.component(.year, from: date)
        return Numbering.next(prefix: prefix, year: year, existing: data.documents.map(\.number) + data.usedNumbers)
    }

    // MARK: Anlegen

    /// Neue leere Rechnung oder neues leeres Angebot (noch nicht gespeichert).
    func draft(_ kind: DocumentKind, date: Date = .now) -> BillingDocument {
        var doc = BillingDocument(kind: kind, number: nextNumber(for: kind, date: date), issueDate: date)
        if kind.isInvoice {
            doc.serviceDate = date
            doc.dueDate = Calendar.current.date(byAdding: .day, value: company.paymentDays, to: date)
        } else {
            // Angebote gelten üblicherweise 30 Tage.
            doc.dueDate = Calendar.current.date(byAdding: .day, value: 30, to: date)
        }
        if company.isSmallBusiness { doc.note = T("note.smallBusiness") }
        return doc
    }

    /// Speichert ein neues oder geändertes Dokument. Kunden ohne Eintrag landen im Kundenverzeichnis.
    func save(_ doc: BillingDocument) {
        var doc = doc
        if company.isSmallBusiness {
            for i in doc.items.indices { doc.items[i].tax = .smallBusiness }
        }
        if let index = data.documents.firstIndex(where: { $0.id == doc.id }) {
            data.documents[index] = doc
        } else {
            data.documents.append(doc)
        }
        rememberCustomer(doc.customer)
        persist()
    }

    func delete(_ id: UUID) {
        let removed = document(id)
        data.documents.removeAll { $0.id == id }
        persist()
        // Bilder nur löschen, wenn kein anderes Dokument sie noch nutzt (Angebot → Rechnung teilt die Fotos).
        guard fileURL != nil, let removed else { return }
        let stillUsed = Set(data.documents.flatMap(\.photoFileNames))
        for name in removed.photoFileNames where !stillUsed.contains(name) { ImageStore.delete(name) }
        if removed.hasSignature { ImageStore.delete(ImageStore.signatureName(for: removed.id)) }
    }

    /// Ein Tipp: aus dem Angebot wird eine Rechnung (das Angebot gilt danach als angenommen).
    @discardableResult
    func convertToInvoice(_ offerID: UUID, date: Date = .now) -> BillingDocument? {
        guard let offer = document(offerID) else { return nil }
        // Kein doppeltes Abrechnen (Astra Runde 2): gibt es schon die Rechnung zum Angebot, wird sie geöffnet statt neu erzeugt.
        if let existing = finalInvoice(for: offerID) { return existing }
        var invoice = Conversion.invoice(from: offer, number: nextNumber(for: .invoice, date: date), date: date, paymentDays: company.paymentDays)
        // Gab es Abschläge, wird daraus die Schlussrechnung: bereits gestellte Abschläge (brutto) werden abgezogen.
        let partials = partialInvoices(for: offerID)
        if !partials.isEmpty {
            invoice.kind = .finalInvoice
            invoice.prepaidCents = partials.reduce(0) { $0 + $1.totals.grossCents }
        }
        data.documents.append(invoice)
        setDecision(.accepted, for: offerID)
        persist()
        return invoice
    }

    /// Rechnung oder Schlussrechnung, die schon aus diesem Angebot entstanden ist.
    func finalInvoice(for offerID: UUID) -> BillingDocument? {
        data.documents.first { $0.convertedFrom == offerID && ($0.kind == .invoice || $0.kind == .finalInvoice) }
    }

    /// Abschlagsrechnungen zu diesem Angebot.
    func partialInvoices(for offerID: UUID) -> [BillingDocument] {
        data.documents.filter { $0.convertedFrom == offerID && $0.kind == .partialInvoice }
    }

    /// Abschlagsrechnung über einen Anteil des Angebots (z. B. 30 %). Nach der Schlussrechnung kein weiterer Abschlag.
    @discardableResult
    func partialInvoice(from offerID: UUID, basisPoints: Int, date: Date = .now) -> BillingDocument? {
        guard let offer = document(offerID), finalInvoice(for: offerID) == nil else { return nil }
        let invoice = Conversion.partial(from: offer, basisPoints: basisPoints, number: nextNumber(for: .invoice, date: date),
                                         date: date, paymentDays: company.paymentDays)
        data.documents.append(invoice)
        setDecision(.accepted, for: offerID)
        persist()
        return invoice
    }

    /// Kopie mit neuer Nummer und heutigem Datum.
    @discardableResult
    /// Storniert eine gesendete Rechnung: neue Storno-Rechnung mit eigener Nummer, gleichen Positionen und Verweis auf
    /// das Original; das Original gilt danach als storniert. Nichts wird gelöscht (fortlaufende Nummern bleiben lückenlos).
    @discardableResult
    func cancel(_ id: UUID, date: Date = .now) -> BillingDocument? {
        guard let index = data.documents.firstIndex(where: { $0.id == id }) else { return nil }
        let original = data.documents[index]
        guard original.kind.isInvoice, original.sentAt != nil,
              original.cancelledByNumber == nil, original.cancelsNumber == nil else { return nil }
        var storno = BillingDocument(kind: .invoice, number: nextNumber(for: .invoice, date: date), issueDate: date)
        storno.customer = original.customer
        storno.buyerReference = original.buyerReference
        storno.serviceDate = original.serviceDate ?? original.issueDate
        storno.dueDate = date
        storno.items = original.items.filter { !$0.isSuggestion }.map { var item = $0; item.id = UUID(); return item }
        storno.discountBasisPoints = original.discountBasisPoints
        storno.cancelsNumber = original.number
        storno.wantsEInvoice = original.wantsEInvoice
        storno.issuer = original.issuer
        data.documents[index].cancelledByNumber = storno.number
        data.documents.append(storno)
        persist()
        return storno
    }

    func duplicate(_ id: UUID, date: Date = .now) -> BillingDocument? {
        guard let source = document(id) else { return nil }
        var copy = draft(source.kind, date: date)
        copy.customer = source.customer
        copy.buyerReference = source.buyerReference
        copy.items = source.items.map { var item = $0; item.id = UUID(); return item }
        copy.discountBasisPoints = source.discountBasisPoints
        copy.note = source.note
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

    func markSent(_ id: UUID, date: Date = .now) {
        guard let index = data.documents.firstIndex(where: { $0.id == id }) else { return }
        data.documents[index].sentAt = date
        if data.documents[index].issuer == nil { data.documents[index].issuer = company }
        let number = data.documents[index].number
        if !data.usedNumbers.contains(number) { data.usedNumbers.append(number) }
        persist()
    }

    func addPayment(_ payment: Payment, to id: UUID) {
        guard let index = data.documents.firstIndex(where: { $0.id == id }) else { return }
        data.documents[index].payments.append(payment)
        persist()
    }

    /// Restbetrag als bezahlt erfassen.
    func markPaid(_ id: UUID, date: Date = .now) {
        guard let doc = document(id) else { return }
        let due = doc.totals.dueCents
        guard due > 0 else { return }
        addPayment(Payment(date: date, amountCents: due), to: id)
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

    private func rememberCustomer(_ party: Party) {
        let name = party.name.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else { return }
        if let index = data.customers.firstIndex(where: { $0.party.name.caseInsensitiveCompare(name) == .orderedSame }) {
            data.customers[index].party = party
        } else {
            data.customers.append(Customer(party: party))
        }
    }

    /// Dokumente eines Kunden (nach Name), neueste zuerst.
    func documents(for customer: Customer) -> [BillingDocument] {
        data.documents.filter { $0.customer.name.caseInsensitiveCompare(customer.party.name) == .orderedSame }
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

    func deleteArticle(_ id: UUID) {
        data.articles.removeAll { $0.id == id }
        persist()
    }

    func saveCompany(_ company: Company) {
        data.company = company
        persist()
    }

    /// Löscht alles (Profil › Alle Daten löschen).
    func deleteAll() {
        data = BillingData()
        persist()
        if fileURL != nil { ImageStore.deleteAll() }
    }

    /// Ersetzt alles durch Beispieldaten (nur für Bildschirmfotos).
    func replaceAll(with sample: BillingData) {
        data = sample
        persist()
    }

    // MARK: Übersicht

    /// Summen für die Karte „Noch offen / Überfällig“ (nur gesendete Rechnungen).
    func openSummary(today: Date = .now) -> (open: Int, overdue: Int) {
        var open = 0, overdue = 0
        for doc in invoices {
            switch DocumentStatus.of(doc, today: today) {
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
    func paidThisMonth(today: Date = .now) -> Int {
        let cal = Calendar.current
        return data.documents.filter(\.kind.isInvoice).flatMap(\.payments)
            .filter { cal.isDate($0.date, equalTo: today, toGranularity: .month) }
            .reduce(0) { $0 + $1.amountCents }
    }

    /// Bezahlte Beträge im laufenden Jahr (Mehr › Übersicht).
    func paidThisYear(today: Date = .now) -> Int {
        let year = Calendar.current.component(.year, from: today)
        return data.documents.filter(\.kind.isInvoice).flatMap(\.payments)
            .filter { Calendar.current.component(.year, from: $0.date) == year }
            .reduce(0) { $0 + $1.amountCents }
    }
}

extension Conversion {
    /// Abschlagsrechnung: je Steuersatz eine Zeile mit dem Anteil am Netto des Angebots (nach Rabatt).
    static func partial(from offer: BillingDocument, basisPoints: Int, number: String, date: Date, paymentDays: Int) -> BillingDocument {
        var invoice = BillingDocument(kind: .partialInvoice, number: number, issueDate: date)
        invoice.serviceDate = offer.serviceDate ?? date
        invoice.dueDate = Calendar.current.date(byAdding: .day, value: paymentDays, to: date)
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
