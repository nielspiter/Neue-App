import Foundation

// Angebote und Rechnungen: reine Rechenlogik ohne Oberfläche (testbar, nur Foundation).
// Beträge in Cent (Int), Mengen in Tausendsteln (Int), damit nie mit Kommazahlen gerundet wird.

enum TaxCategory: String, Codable, CaseIterable, Sendable {
    /// Normaler oder ermäßigter Satz (19 %, 7 %).
    case standard = "S"
    /// 0 % (z. B. Photovoltaik nach § 12 Abs. 3 UStG).
    case zeroRated = "Z"
    /// Steuerfrei, z. B. Kleinunternehmer nach § 19 UStG.
    case exempt = "E"
    /// Steuerschuldnerschaft des Leistungsempfängers (§ 13b UStG, Bauleistungen).
    case reverseCharge = "AE"
}

struct TaxRate: Codable, Hashable, Sendable {
    var category: TaxCategory
    /// Prozent in Hundertsteln: 1900 = 19 %.
    var basisPoints: Int

    static let full = TaxRate(category: .standard, basisPoints: 1900)
    static let reduced = TaxRate(category: .standard, basisPoints: 700)
    static let zero = TaxRate(category: .zeroRated, basisPoints: 0)
    static let smallBusiness = TaxRate(category: .exempt, basisPoints: 0)
    static let reverseCharge = TaxRate(category: .reverseCharge, basisPoints: 0)

    var percentText: String {
        let whole = basisPoints / 100, frac = basisPoints % 100
        return frac == 0 ? "\(whole)" : String(format: "%d.%02d", whole, frac)
    }

    /// Kurz für die Spalte „MwSt.“ auf dem Papier: der Satz, auch 0 %, sonst der Paragraf, warum keine Steuer berechnet wird.
    var shortText: String {
        switch category {
        case .standard, .zeroRated: percentText + " %"
        case .reverseCharge: "§ 13b"
        case .exempt: "§ 19"
        }
    }
}

/// Skonto: So viel Prozent darf der Kunde abziehen, wenn er innerhalb so vieler Tage ab Rechnungsdatum zahlt.
struct Skonto: Codable, Hashable, Sendable {
    /// Prozent in Hundertsteln: 200 = 2 %.
    var basisPoints = 200
    var days = 10

    var isValid: Bool { (1..<10_000).contains(basisPoints) && (1...365).contains(days) }
    /// „2.00“, wie es die XRechnung verlangt (Regel BR-DE-18).
    var percentXML: String { String(format: "%d.%02d", basisPoints / 100, basisPoints % 100) }
    /// „2“ oder „2,5“ für Menschen.
    var percentText: String { Input.text(milli: basisPoints * 10) }

    func cents(of due: Int) -> Int { Money.roundDiv(due * basisPoints, 10_000) }
    /// Vorschlag beim Einschalten: 2 % bei zehn Tagen, aber nie länger als das Zahlungsziel.
    static func suggested(for doc: BillingDocument) -> Skonto {
        let calendar = Calendar.current
        let term = doc.dueDate.flatMap {
            calendar.dateComponents([.day], from: calendar.startOfDay(for: doc.issueDate), to: calendar.startOfDay(for: $0)).day
        } ?? 10
        return Skonto(basisPoints: 200, days: max(1, min(10, term)))
    }

    func lastDay(from issueDate: Date) -> Date { Calendar.current.date(byAdding: .day, value: days, to: issueDate) ?? issueDate }
}

/// Einheiten mit den Kennungen der UN/ECE-Empfehlung 20 (für die E-Rechnung).
enum BillingUnit: String, Codable, CaseIterable, Sendable {
    case piece = "H87", hour = "HUR", squareMetre = "MTK", metre = "MTR", lumpSum = "LS", cubicMetre = "MTQ", kilogram = "KGM"
}

struct LineItem: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var title: String
    var detail: String = ""
    /// Menge in Tausendsteln: 2500 = 2,5.
    var quantityMilli: Int = 1000
    var unit: BillingUnit = .piece
    /// Netto-Einzelpreis in Cent.
    var unitPriceCents: Int
    var tax: TaxRate = .full
    /// Kam aus dem KI-Vorschlag „Aus Foto“ und ist noch nicht vom Nutzer bestätigt.
    var isSuggestion = false
    /// Steuersatz, bevor der Betrieb Kleinunternehmer wurde; kommt beim Ausschalten zurück.
    var regularTax: TaxRate?
    /// Arbeits-, Fahrt- oder Maschinenkosten (für den Steuerbonus privater Kunden, § 35a EStG). `nil` = nach der Einheit: Stunden ja.
    var isLabour: Bool?
    /// Aufmaß, aus dem die Menge stammt (nur für die Skizze in der App; steht nicht in PDF und E-Rechnung).
    var measurement: SiteMeasurement?

    /// Das Aufmaß, solange es noch zur Menge passt (jemand kann die Menge danach von Hand ändern).
    var sketch: SiteMeasurement? {
        guard let measurement, measurement.mode.isArea, measurement.quantityMilli == quantityMilli else { return nil }
        return measurement
    }

    var countsAsLabour: Bool { isLabour ?? (unit == .hour) }

    /// Kleinunternehmer berechnen keine Umsatzsteuer; wer keiner (mehr) ist, berechnet wieder den früheren Satz (sonst 19 %).
    mutating func setSmallBusiness(_ on: Bool) {
        if on, tax.category != .exempt {
            regularTax = tax
            tax = .smallBusiness
        } else if !on, tax.category == .exempt {
            tax = regularTax ?? .full
            regularTax = nil
        }
    }

    /// Netto der Zeile, kaufmännisch auf Cent gerundet.
    var netCents: Int { Money.roundDiv(quantityMilli * unitPriceCents, 1000) }
}

enum Money {
    /// Ganzzahlige Division mit kaufmännischer Rundung (0,5 weg von null).
    static func roundDiv(_ value: Int, _ divisor: Int) -> Int {
        precondition(divisor > 0)
        let half = divisor / 2
        return value >= 0 ? (value + half) / divisor : -((-value + half) / divisor)
    }

    /// „1.234,56“ (ohne Währungszeichen) für Anzeige und PDF auf Deutsch.
    static func germanText(_ cents: Int) -> String {
        let sign = cents < 0 ? "-" : ""
        let abs = Swift.abs(cents)
        var euros = String(abs / 100)
        var grouped = ""
        while euros.count > 3 {
            grouped = "." + euros.suffix(3) + grouped
            euros.removeLast(3)
        }
        return sign + euros + grouped + "," + String(format: "%02d", abs % 100)
    }

    /// „1234.56“ für die E-Rechnung.
    static func xml(_ cents: Int) -> String {
        let sign = cents < 0 ? "-" : ""
        let abs = Swift.abs(cents)
        return sign + String(abs / 100) + "." + String(format: "%02d", abs % 100)
    }

    static func quantityXML(_ milli: Int) -> String {
        let sign = milli < 0 ? "-" : ""
        let abs = Swift.abs(milli)
        return sign + String(abs / 1000) + "." + String(format: "%03d", abs % 1000)
    }
}

struct Party: Codable, Hashable, Sendable {
    var name: String = ""
    var contactPerson: String = ""
    var street: String = ""
    var postcode: String = ""
    var city: String = ""
    var countryCode: String = "DE"
    var email: String = ""
    var phone: String = ""
    /// USt-IdNr. (z. B. DE123456789).
    var vatID: String = ""
    /// Steuernummer beim Finanzamt.
    var taxNumber: String = ""
}

struct Company: Codable, Hashable, Sendable {
    var party = Party()
    var iban: String = ""
    var bic: String = ""
    var bankName: String = ""
    /// Kleinunternehmer nach § 19 UStG: keine Umsatzsteuer auf der Rechnung.
    var isSmallBusiness = false
    var paymentDays = 14
    /// Firmenlogo für das PDF (Datei in `ImageStore`), leer = kein Logo.
    var logoFileName = ""
    /// Aus dem Fragebogen („Firmen und Behörden“): Neue Rechnungen bekommen die XRechnung gleich dazu.
    var prefersEInvoice = false
}

extension Company {
    private enum CodingKeys: String, CodingKey { case party, iban, bic, bankName, isSmallBusiness, paymentDays, logoFileName, prefersEInvoice }

    /// Fehlende Felder (ältere gespeicherte Daten) bekommen ihren Standardwert.
    init(from decoder: Decoder) throws {
        let c = try decoder.container(keyedBy: CodingKeys.self)
        party = try c.decodeIfPresent(Party.self, forKey: .party) ?? Party()
        iban = try c.decodeIfPresent(String.self, forKey: .iban) ?? ""
        bic = try c.decodeIfPresent(String.self, forKey: .bic) ?? ""
        bankName = try c.decodeIfPresent(String.self, forKey: .bankName) ?? ""
        isSmallBusiness = try c.decodeIfPresent(Bool.self, forKey: .isSmallBusiness) ?? false
        paymentDays = try c.decodeIfPresent(Int.self, forKey: .paymentDays) ?? 14
        logoFileName = try c.decodeIfPresent(String.self, forKey: .logoFileName) ?? ""
        prefersEInvoice = try c.decodeIfPresent(Bool.self, forKey: .prefersEInvoice) ?? false
    }
}

enum DocumentKind: String, Codable, Sendable {
    case offer, invoice, partialInvoice, finalInvoice

    var isInvoice: Bool { self != .offer }
    /// Rechnungsart nach UNTDID 1001: 380 Rechnung, 875 Abschlagsrechnung (Bau), 877 Schlussrechnung (Bau).
    var typeCode: String {
        switch self {
        case .offer, .invoice: "380"
        case .partialInvoice: "875"
        case .finalInvoice: "877"
        }
    }
}

enum OfferDecision: String, Codable, Sendable {
    case accepted, declined
}

struct Payment: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var date: Date
    var amountCents: Int
    var note: String = ""
    /// Mit dieser Zahlung gewährter Skonto, brutto: Er gilt als beglichen, ist aber kein Geldeingang. `nil` = keiner.
    var skontoCents: Int?
}

/// Ein Abschlag, den die Schlussrechnung einzeln absetzt: Nummer, Datum, Netto und Steuer je Steuersatz
/// (§ 14 Abs. 5 UStG verlangt Entgelt UND Steuerbetrag). Festgeschrieben beim Umwandeln.
struct Deduction: Codable, Hashable, Sendable {
    struct Part: Codable, Hashable, Sendable {
        var rate: TaxRate
        var netCents: Int
        var taxCents: Int
    }

    var number: String
    var issueDate: Date
    var parts: [Part]

    var netCents: Int { parts.reduce(0) { $0 + $1.netCents } }
    var taxCents: Int { parts.reduce(0) { $0 + $1.taxCents } }
    var grossCents: Int { netCents + taxCents }

    init(number: String, issueDate: Date, parts: [Part]) {
        self.number = number
        self.issueDate = issueDate
        self.parts = parts
    }

    /// Aus einer gestellten Abschlagsrechnung.
    init(partial: BillingDocument) {
        self.init(number: partial.number, issueDate: partial.issueDate,
                  parts: partial.totals.breakdown.map { Part(rate: $0.rate, netCents: $0.basisCents, taxCents: $0.taxCents) })
    }
}

struct BillingDocument: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var kind: DocumentKind
    var number: String
    var issueDate: Date
    /// Leistungsdatum (Pflichtangabe auf jeder Rechnung).
    var serviceDate: Date?
    /// Letzter Tag, wenn die Leistung mehrere Tage dauerte (Leistungszeitraum). `nil` = nur ein Tag.
    var serviceEnd: Date?
    /// Abschlag vor der Arbeit: Es gibt noch kein Leistungsdatum, und das Dokument sagt genau das.
    var servicePending: Bool?
    var dueDate: Date?
    /// Skonto für schnelles Bezahlen. `nil` = keins.
    var skonto: Skonto?
    var customer = Party()
    /// Leitweg-ID bei Behörden oder Bestell-/Kundennummer bei Firmen (Käuferreferenz der E-Rechnung).
    var buyerReference: String = ""
    var items: [LineItem] = []
    /// Rabatt auf alles in Hundertstel-Prozent (500 = 5 %).
    var discountBasisPoints: Int = 0
    var note: String = ""
    var payments: [Payment] = []
    /// Bereits gestellte Abschläge (bei Schlussrechnung abzuziehen), brutto in Cent.
    var prepaidCents: Int = 0
    /// Dieselben Abschläge einzeln (Nummer, Netto, Steuer). `nil` bei Dokumenten aus älteren Fassungen.
    var deductions: [Deduction]?
    var sentAt: Date?
    var convertedFrom: UUID?
    var photoFileNames: [String] = []
    var hasSignature = false
    /// XRechnung beilegen? `nil` = noch nicht gewählt, dann `EInvoiceDefault.suggested`.
    var wantsEInvoice: Bool?
    /// Storno-Rechnung: Nummer der Rechnung, die sie aufhebt (E-Rechnung Typ 381 mit Verweis, BT-25).
    var cancelsNumber: String?
    /// Ursprüngliche Rechnung: Nummer der Storno-Rechnung, die sie aufgehoben hat.
    var cancelledByNumber: String?
    /// Nur bei Angeboten: angenommen oder abgelehnt (nil = noch offen).
    var decision: OfferDecision?
    /// Firmendaten zum Zeitpunkt des Versands (Astra Runde 2): ausgestellte Dokumente ändern sich nicht mehr,
    /// wenn später Firma, Bank oder Steuernummer geändert werden. nil = Entwurf, es gelten die aktuellen Firmendaten.
    var issuer: Company?
    /// Zahlungen, die beim Versand schon auf der Rechnung standen. Spätere ändern die gesendete Rechnung nicht mehr.
    var issuedPayments: [Payment]?
    /// „Als neue Rechnung kopieren“: aus welcher Rechnung diese Kopie entstand.
    var copiedFrom: UUID?
    /// Hinweise für Privatkunden (Aufbewahrung, enthaltene Arbeitskosten). `nil` = noch nicht gewählt, dann `suggestsHomeownerHints`.
    var homeownerHints: Bool?
    /// Die Nummer, unter der dieses Dokument vergeben ist (gesendet oder bezahlt). Jede andere je vergebene Nummer ist gesperrt.
    var registeredNumber: String?

    /// Die Leistung ist noch nicht erbracht (nur solange kein Datum eingetragen ist).
    var isServicePending: Bool { servicePending == true && serviceDate == nil }

    /// Der Leistungszeitraum, wenn es mehr als ein Tag ist.
    var servicePeriod: (start: Date, end: Date)? {
        guard let serviceDate, let serviceEnd, !Calendar.current.isDate(serviceDate, inSameDayAs: serviceEnd) else { return nil }
        return (serviceDate, serviceEnd)
    }

    /// „Rückgängig“ nach dem Löschen einer Position: zurück an ihren Platz.
    mutating func restoreItem(_ item: LineItem, at index: Int) {
        guard !items.contains(where: { $0.id == item.id }) else { return }
        items.insert(item, at: min(max(0, index), items.count))
    }

    /// Leistungstag oder Zeitraum als Text; `date` schreibt den Tag.
    func serviceText(_ date: (Date) -> String) -> String? {
        if let period = servicePeriod { return date(period.start) + " – " + date(period.end) }
        return serviceDate.map(date)
    }

    /// Das Skonto, wenn es auf dieser Rechnung gilt: nicht beim Storno und nur, solange etwas zu zahlen ist.
    var activeSkonto: Skonto? {
        guard kind.isInvoice, cancelsNumber == nil, let skonto, skonto.isValid, totals.dueCents > 0 else { return nil }
        return skonto
    }

    /// Das Skonto als Satz auf dem Papier, mit Tag, Betrag und dem, was dann zu zahlen ist.
    func skontoText(money: (Int) -> String, date: (Date) -> String) -> String? {
        guard let skonto = activeSkonto else { return nil }
        let due = totals.dueCents, off = skonto.cents(of: due)
        return T("pdf.skonto", date(skonto.lastDay(from: issueDate)), skonto.percentText, money(off), money(due - off))
    }

    /// Die Notiz spricht von Skonto („kein Skonto“ zählt nicht).
    var noteMentionsSkonto: Bool {
        let text = note.lowercased()
        let words = ["skonto", "escompte", "cash discount", "early payment discount", "pronto pago", "pronto pagamento", "betalingskorting"]
        return words.contains { word in
            text.contains(word) && !["kein \(word)", "keinen \(word)", "ohne \(word)", "no \(word)", "sans \(word)"].contains(where: text.contains)
        }
    }

    /// Skonto steht nur frei in der Notiz: Die E-Rechnung kann es dann nicht lesen.
    var hasSkontoOnlyInNote: Bool { kind.isInvoice && cancelsNumber == nil && skonto == nil && noteMentionsSkonto }

    /// Grund für den Steuersatz 0 % (§ 12 Abs. 3 UStG), wenn er vorkommt und nicht schon in der Notiz steht.
    var zeroRateText: String? {
        guard items.contains(where: { !$0.isSuggestion && $0.tax.category == .zeroRated }),
              !note.filter({ !$0.isWhitespace }).contains("§12") else { return nil }
        return T("note.zeroRated")
    }

    /// Alle Sätze, die die App selbst unter das Dokument schreibt: 0 %, Skonto, Hinweise für Privatkunden.
    func addedTexts(money: (Int) -> String, date: (Date) -> String) -> [String] {
        [zeroRateText, skontoText(money: money, date: date)].compactMap { $0 } + hintTexts(money)
    }

    /// Ein Entwurf (oder ein nie gesendetes Angebot), der ein früheres Datum trägt als der Tag, an dem er hinausgeht.
    func hasOldDate(today: Date) -> Bool {
        sentAt == nil && !isLocked && issueDate < Calendar.current.startOfDay(for: today)
    }

    /// Setzt das Datum auf `day`; die Frist (Zahlungsziel oder Gültigkeit) bleibt gleich lang. Nummer und Leistungsdatum bleiben.
    mutating func moveDate(to day: Date, paymentDays: Int) {
        let calendar = Calendar.current, day = Day.noon(day)
        if let dueDate {
            let term = calendar.dateComponents([.day], from: calendar.startOfDay(for: issueDate), to: calendar.startOfDay(for: dueDate)).day ?? paymentDays
            self.dueDate = calendar.date(byAdding: .day, value: term < 0 ? paymentDays : term, to: day)
        }
        issueDate = day
    }

    /// Der Kunde sieht nach Privatkunde aus: keine USt-IdNr., keine Käuferreferenz, keine E-Rechnung gewählt.
    var suggestsHomeownerHints: Bool {
        customer.vatID.isEmpty && buyerReference.isEmpty && wantsEInvoice != true
    }

    /// Eine schon gesendete Rechnung aus einer älteren Fassung bekommt nachträglich keine neuen Sätze.
    var showsHomeownerHints: Bool {
        guard kind.isInvoice, cancelsNumber == nil else { return false }
        return homeownerHints ?? (sentAt == nil && suggestsHomeownerHints)
    }

    /// Brutto der Arbeits-, Fahrt- und Maschinenkosten nach Rabatt.
    var labourGrossCents: Int {
        Totals(items: items.filter { !$0.isSuggestion && $0.countsAsLabour }, discountBasisPoints: discountBasisPoints, prepaidCents: 0).grossCents
    }

    /// Fertige Sätze unter der Rechnung. Aufbewahrung: § 14 Abs. 4 Nr. 9 mit § 14b Abs. 1 Satz 5 UStG (nur bei berechneter Steuer).
    var homeownerHintTexts: [String] { hintTexts { Money.germanText($0) + " €" } }

    /// Dieselben Sätze; `money` schreibt den Betrag. Die E-Rechnung nimmt immer `homeownerHintTexts`.
    func hintTexts(_ money: (Int) -> String) -> [String] {
        guard showsHomeownerHints else { return [] }
        var texts: [String] = []
        if items.contains(where: { !$0.isSuggestion && [.standard, .zeroRated].contains($0.tax.category) }) { texts.append(T("hint.retention")) }
        let labour = labourGrossCents
        if labour > 0 { texts.append(T("hint.labour", money(labour))) }
        return texts
    }

    /// So, wie die Rechnung den Kunden erreicht hat: ohne spätere Zahlungen und ohne späteren Storno-Vermerk.
    /// Entwürfe und Angebote bleiben, wie sie sind.
    var asIssued: BillingDocument {
        guard kind.isInvoice, let sentAt else { return self }
        var copy = self
        copy.payments = issuedPayments ?? payments.filter { $0.date < sentAt }
        // Ein später gewährter Skonto gehört nie auf die gestellte Rechnung.
        for index in copy.payments.indices { copy.payments[index].skontoCents = nil }
        copy.cancelledByNumber = nil
        return copy
    }

    var totals: Totals { Totals(items: items.filter { !$0.isSuggestion }, discountBasisPoints: discountBasisPoints, prepaidCents: prepaidCents + paidCents + grantedSkontoCents) }

    /// Eingegangene Zahlungen (ohne Abschläge).
    var paidCents: Int { payments.reduce(0) { $0 + $1.amountCents } }

    /// Rechnungsbetrag nach Abzug der Abschläge, vor Zahlungen.
    var claimCents: Int { totals.grossCents - prepaidCents }

    /// Ausgestellte Rechnungen sind fest: nicht mehr ändern oder löschen, nur stornieren oder kopieren.
    /// Auch eine Stornorechnung ist fest, denn sie muss genau zum Original passen, und eine Rechnung, auf die schon Geld
    /// eingegangen ist. Angebote bleiben änderbar.
    var isLocked: Bool {
        kind.isInvoice && (sentAt != nil || cancelsNumber != nil || cancelledByNumber != nil || !payments.isEmpty)
    }

    /// Wirklich ausgestellt (gesendet oder Teil eines Stornos), nicht nur durch eine Zahlung gesperrt.
    var isIssued: Bool { sentAt != nil || cancelsNumber != nil || cancelledByNumber != nil }

    /// Gleicht die Steuersätze an den Betrieb an (Kleinunternehmer an oder aus) und tauscht dabei die fertigen Steuerhinweise.
    /// `updatesNote`: auch dann, wenn sich kein Satz geändert hat (beim Umschalten).
    mutating func applyTaxStatus(of company: Company, updatesNote: Bool = false) {
        let before = items
        for index in items.indices { items[index].setSmallBusiness(company.isSmallBusiness) }
        guard updatesNote || items != before else { return }
        for note in TaxNote.allCases where !TaxNote.required(for: self, company: company).contains(note) { removeNote(note) }
        for missing in TaxNote.missing(in: self, company: company) { addNote(T(missing.textKey)) }
    }

    /// Ein abgezogener Abschlag hat Umsatzsteuer berechnet, diese Rechnung nicht (oder umgekehrt), weil der Betrieb
    /// inzwischen Kleinunternehmer wurde oder es nicht mehr ist.
    var hasMixedTaxStatus: Bool {
        guard let deductions, !isLocked else { return false }
        let own = Set(items.filter { !$0.isSuggestion }.map { $0.tax.category == .exempt })
        return deductions.flatMap(\.parts).contains { !own.contains($0.rate.category == .exempt) }
    }

    /// Entfernt den fertigen Hinweistext (in jeder Sprache der App); eigene Sätze des Nutzers bleiben stehen.
    private mutating func removeNote(_ tax: TaxNote) {
        let standard = Set(tax.knownTextKeys.flatMap(allTexts))
        let lines = note.components(separatedBy: "\n")
        let kept = lines.filter { !standard.contains($0.trimmingCharacters(in: .whitespaces)) }
        if kept.count != lines.count { note = kept.joined(separator: "\n") }
    }

    /// Ein neues Dokument, in das der Nutzer noch nichts eingetragen hat; nur ein solches verschwindet beim Verlassen von selbst.
    /// Der Steuerhinweis, den die App selbst einsetzt, zählt nicht als Eingabe.
    var isUntouchedDraft: Bool {
        guard sentAt == nil, payments.isEmpty, items.isEmpty, customer == Party() else { return false }
        guard photoFileNames.isEmpty, !hasSignature, buyerReference.isEmpty else { return false }
        var copy = self
        for tax in TaxNote.allCases { copy.removeNote(tax) }
        return !FieldFormat.isFilled(copy.note)
    }

    /// Hängt einen Hinweis als eigene Zeile an die Notiz.
    mutating func addNote(_ text: String) {
        let own = note.trimmingCharacters(in: .whitespacesAndNewlines)
        note = own.isEmpty ? text : own + "\n" + text
    }

    /// Rest je Steuersatz nach Abzug der einzelnen Abschläge (für Schlussrechnung und CSV).
    var remainder: [Deduction.Part] {
        let deducted = (deductions ?? []).flatMap(\.parts)
        var parts = totals.breakdown.map { Deduction.Part(rate: $0.rate, netCents: $0.basisCents, taxCents: $0.taxCents) }
        for part in deducted {
            // Steuersatz, den es nur im Abschlag gab: bleibt als eigener (negativer) Rest sichtbar.
            let index = parts.firstIndex { $0.rate == part.rate } ?? {
                parts.append(Deduction.Part(rate: part.rate, netCents: 0, taxCents: 0))
                return parts.count - 1
            }()
            parts[index].netCents -= part.netCents
            parts[index].taxCents -= part.taxCents
        }
        return parts
    }
}

struct TaxBreakdown: Hashable, Sendable {
    var rate: TaxRate
    var basisCents: Int
    var taxCents: Int
    var allowanceCents: Int
}

struct Totals: Hashable, Sendable {
    let lineNetCents: Int
    let allowanceCents: Int
    let taxBasisCents: Int
    let taxCents: Int
    let grossCents: Int
    let prepaidCents: Int
    let dueCents: Int
    let breakdown: [TaxBreakdown]

    init(items: [LineItem], discountBasisPoints: Int, prepaidCents: Int) {
        var byRate: [TaxRate: Int] = [:]
        for item in items { byRate[item.tax, default: 0] += item.netCents }
        let rates = byRate.keys.sorted { ($0.basisPoints, $0.category.rawValue) > ($1.basisPoints, $1.category.rawValue) }
        var parts: [TaxBreakdown] = []
        for rate in rates {
            let net = byRate[rate] ?? 0
            let allowance = Money.roundDiv(net * discountBasisPoints, 10_000)
            let basis = net - allowance
            let tax = Money.roundDiv(basis * rate.basisPoints, 10_000)
            parts.append(TaxBreakdown(rate: rate, basisCents: basis, taxCents: tax, allowanceCents: allowance))
        }
        lineNetCents = items.reduce(0) { $0 + $1.netCents }
        allowanceCents = parts.reduce(0) { $0 + $1.allowanceCents }
        taxBasisCents = lineNetCents - allowanceCents
        taxCents = parts.reduce(0) { $0 + $1.taxCents }
        grossCents = taxBasisCents + taxCents
        self.prepaidCents = prepaidCents
        dueCents = grossCents - prepaidCents
        breakdown = parts
    }
}

enum DocumentStatus: String, Sendable {
    case draft, sent, overdue, partlyPaid, paid, accepted, declined, cancelled

    static func of(_ doc: BillingDocument, today: Date = .now) -> DocumentStatus {
        let totals = doc.totals
        if doc.kind == .offer {
            switch doc.decision {
            case .accepted: return .accepted
            case .declined: return .declined
            case nil: return doc.sentAt == nil ? .draft : .sent
            }
        }
        // Storno (Abgleich mit 46 Videos, Nr. 8): Original und Storno-Rechnung zählen nicht mehr als offen.
        if doc.cancelledByNumber != nil || doc.cancelsNumber != nil { return .cancelled }
        // Ein Entwurf bleibt Entwurf, auch wenn Abschläge schon alles decken.
        if totals.grossCents > 0, totals.dueCents <= 0, doc.sentAt != nil || !doc.payments.isEmpty { return .paid }
        guard doc.sentAt != nil else { return .draft }
        if let due = doc.dueDate, due < Calendar.current.startOfDay(for: today) { return .overdue }
        return doc.payments.isEmpty ? .sent : .partlyPaid
    }
}

enum Numbering {
    /// Nächste fortlaufende Nummer im Format PREFIX-JAHR-NNN (z. B. RE-2026-014). Lücken werden nie neu vergeben.
    static func next(prefix: String, year: Int, existing: [String]) -> String {
        let head = "\(prefix)-\(year)-"
        let used = existing.map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .compactMap { $0.hasPrefix(head) ? Int($0.dropFirst(head.count)) : nil }
        return head + String(format: "%03d", (used.max() ?? 0) + 1)
    }

    /// Zählt das eigene Format des Betriebs weiter: „2026/17“ → „2026/18“, im neuen Jahr „2027/1“. `lastYear` ist das Jahr des
    /// Dokuments mit der Nummer `last`, `yearGroup` die Stelle der Zahl, die das Jahr ist (sonst die erste mögliche);
    /// mit `hasYear: false` steht darin kein Jahr. `nil`, wenn sich darin nichts zählen lässt.
    static func next(after last: String, lastYear: Int, year: Int, existing: [String], yearGroup: Int? = nil, hasYear: Bool = true) -> String? {
        let last = last.trimmingCharacters(in: .whitespacesAndNewlines)
        let groups = digitGroups(in: last)
        guard !groups.isEmpty else { return nil }
        let possible = hasYear ? possibleYears(in: last, year: lastYear) : []
        let yearGroup = yearGroup.flatMap { possible.contains($0) ? $0 : nil } ?? possible.first
        let long = yearGroup.flatMap { last[groups[$0]].count == 4 ? $0 : nil }
        // Wer im Dezember schon „2027/1“ schreibt, bleibt im selben Jahr dabei.
        let year = year + (long.flatMap { Int(last[groups[$0]]) }.map { $0 - lastYear } ?? 0)
        guard let counter = groups.indices.last(where: { $0 != yearGroup }), last[groups[counter]].count <= 15 else { return nil }
        func pattern(year text: String?) -> (head: String, tail: String) {
            var head = String(last[..<groups[counter].lowerBound]), tail = String(last[groups[counter].upperBound...])
            if let yearGroup, let text {
                if yearGroup < counter {
                    head = String(last[..<groups[yearGroup].lowerBound]) + text + last[groups[yearGroup].upperBound..<groups[counter].lowerBound]
                } else {
                    tail = String(last[groups[counter].upperBound..<groups[yearGroup].lowerBound]) + text + last[groups[yearGroup].upperBound...]
                }
            }
            return (head, tail)
        }
        let all = (existing + [last]).map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        func counters(_ pattern: (head: String, tail: String)) -> [String] {
            all.filter { $0.count > pattern.head.count + pattern.tail.count && $0.hasPrefix(pattern.head) && $0.hasSuffix(pattern.tail) }
                .map { String($0.dropFirst(pattern.head.count).dropLast(pattern.tail.count)) }
                .filter { $0.count <= 15 && $0.allSatisfy { $0.isASCII && $0.isNumber } }
        }
        let target = pattern(year: long != nil ? String(format: "%04d", year) : String(format: "%02d", year % 100))
        // Aufgefüllt wird nur, wenn der Betrieb selbst Nullen voranstellt („017“).
        let width = (counters(pattern(year: nil)) + counters(target)).filter { $0.hasPrefix("0") }.map(\.count).max() ?? 1
        let number = String((counters(target).compactMap { Int($0) }.max() ?? 0) + 1)
        return target.head + String(repeating: "0", count: max(0, width - number.count)) + number + target.tail
    }

    /// Stellen, an denen das Jahr stehen kann: vierstellig oder, wenn es das nicht gibt, zweistellig. Eine einzige Zahl ist
    /// immer der Zähler.
    private static func possibleYears(in number: String, year: Int) -> [Int] {
        let groups = digitGroups(in: number)
        guard groups.count > 1 else { return [] }
        func places(_ digits: Int, _ matches: (Int) -> Bool) -> [Int] {
            groups.indices.filter { number[groups[$0]].count == digits && (Int(number[groups[$0]]).map(matches) ?? false) }
        }
        let candidates = [places(4) { $0 == year }, places(4) { abs($0 - year) == 1 }, places(2) { $0 == year % 100 }]
        return candidates.first { !$0.isEmpty } ?? []
    }

    /// Wo in `number` das Jahr steht. Kommen mehrere Zahlen in Frage („26/26“), entscheiden die früheren Nummern im selben
    /// Format, die jüngste zuerst: Nach „25/26“ steht das Jahr hinten. Mehrere Stellen heißt: nicht zu unterscheiden, keine: Es steht kein Jahr darin.
    static func yearGroups(in number: String, year: Int, earlier: [(number: String, year: Int)]) -> [Int] {
        let number = number.trimmingCharacters(in: .whitespacesAndNewlines)
        let possible = possibleYears(in: number, year: year).filter { !isCounter($0, in: number, earlier: earlier) }
        guard possible.count > 1 else { return possible }
        let format = shape(number)
        for old in earlier.reversed() where shape(old.number) == format {
            let same = possibleYears(in: old.number.trimmingCharacters(in: .whitespacesAndNewlines), year: old.year).filter(possible.contains)
            if same.count == 1 { return same }
        }
        return possible
    }

    /// „A-12-25“, „A-12-26“: Lief an dieser Stelle schon der Zähler hoch, während alles andere gleich blieb, ist die 26 kein Jahr.
    /// Geprüft wird nur diese eine Reihe rückwärts; „40/25“ vor „1/26“ gehört nicht dazu, dort begann ein neues Jahr.
    private static func isCounter(_ place: Int, in number: String, earlier: [(number: String, year: Int)]) -> Bool {
        func values(_ text: String) -> [Int?] { digitGroups(in: text).map { Int(text[$0]) } }
        let format = shape(number)
        var row = values(number)
        for old in earlier.reversed() where shape(old.number) == format {
            let text = old.number.trimmingCharacters(in: .whitespacesAndNewlines), before = values(text)
            guard let value = before[place], let next = row[place], value < next,
                  before.indices.allSatisfy({ $0 == place || before[$0] == row[$0] }) else { return false }
            let digits = text[digitGroups(in: text)[place]].count
            let isYear = digits == 4 ? abs(value - old.year) <= 1 : digits == 2 && value == old.year % 100
            if !isYear { return true }
            row = before
        }
        return false
    }

    /// Das Format ohne die Zahlen selbst: „26/017“ → „#/#“.
    static func shape(_ number: String) -> String {
        let text = number.trimmingCharacters(in: .whitespacesAndNewlines)
        var result = "", rest = text.startIndex
        for group in digitGroups(in: text) {
            result += String(text[rest..<group.lowerBound]) + "#"
            rest = group.upperBound
        }
        return result + String(text[rest...])
    }

    private static func digitGroups(in text: String) -> [Range<String.Index>] {
        var groups: [Range<String.Index>] = []
        var index = text.startIndex
        while index < text.endIndex {
            guard text[index].isASCII, text[index].isNumber else { index = text.index(after: index); continue }
            let start = index
            while index < text.endIndex, text[index].isASCII, text[index].isNumber { index = text.index(after: index) }
            groups.append(start..<index)
        }
        return groups
    }

    /// Das Format der App: RE-2026-014 oder AN-2026-014.
    static func isStandard(_ number: String, prefix: String) -> Bool {
        number.trimmingCharacters(in: .whitespacesAndNewlines).range(of: "^\(prefix)-[0-9]{4}-[0-9]+$", options: .regularExpression) != nil
    }
}

/// Aus einem Angebot eine Rechnung machen (ein Knopf wie beim Leitbild).
enum Conversion {
    static func invoice(from offer: BillingDocument, number: String, date: Date, paymentDays: Int) -> BillingDocument {
        var invoice = offer
        invoice.id = UUID()
        invoice.kind = .invoice
        invoice.number = number
        invoice.issueDate = date
        invoice.serviceDate = offer.serviceDate ?? date
        invoice.dueDate = Calendar.current.date(byAdding: .day, value: paymentDays, to: date)
        invoice.items = offer.items.filter { !$0.isSuggestion }
        invoice.sentAt = nil
        invoice.payments = []
        invoice.prepaidCents = 0
        invoice.deductions = nil
        invoice.convertedFrom = offer.id
        invoice.issuer = nil
        invoice.issuedPayments = nil
        invoice.copiedFrom = nil
        invoice.homeownerHints = nil
        invoice.registeredNumber = nil
        invoice.servicePending = nil
        invoice.decision = nil
        // Die Unterschrift gehört zum Angebot (Datei je Dokument); Fotos werden mitgenommen.
        invoice.hasSignature = false
        return invoice
    }
}

/// Prüfliste der Pflichtangaben vor dem Senden (§ 14 Abs. 4 UStG und Pflichtfelder der XRechnung).
/// Allgemeine Hilfe, keine Steuerberatung.
struct ChecklistItem: Hashable, Sendable {
    enum Key: String, Sendable {
        case partialTooLate, sellerName, sellerAddress, sellerTaxID, buyerName, buyerAddress, number, serviceDate, items, taxRate, taxNote,
             sellerEmail, sellerContact, buyerEmail, buyerVatID, buyerReference, iban, dueDate, skonto
    }
    let key: Key
    let ok: Bool
    /// Nur für die E-Rechnung nötig.
    let eInvoiceOnly: Bool
}

enum Checklist {
    /// `otherNumbers`: Nummern der übrigen Dokumente; eine doppelte Nummer gilt als fehlend.
    static func check(_ doc: BillingDocument, company: Company, otherNumbers: Set<String> = []) -> [ChecklistItem] {
        let s = company.party, b = doc.customer
        let filled = FieldFormat.isFilled
        // Straße, PLZ und Ort; dazu ein Land, das es gibt (Regel BR-CL-14).
        func address(_ p: Party) -> Bool { filled(p.street) && filled(p.postcode) && filled(p.city) && FieldFormat.isCountry(p.countryCode) }
        let numbers = Set(otherNumbers.map(FieldFormat.compact))
        let vatOK = !filled(s.vatID) || FieldFormat.isVatID(s.vatID)
        // § 13b: Ohne USt-IdNr. des Kunden ist die E-Rechnung ungültig (EN 16931, Regel BR-AE-02).
        let reverse = !company.isSmallBusiness && doc.items.contains { !$0.isSuggestion && $0.tax.category == .reverseCharge }
        let buyerVatOK = filled(b.vatID) ? FieldFormat.isVatID(b.vatID) : !reverse
        // Ein Abschlag vor der Arbeit sagt „noch nicht erbracht“; ein Zeitraum darf nicht rückwärts laufen.
        let calendar = Calendar.current
        let periodOK = doc.serviceDate.map { start in doc.serviceEnd.map { calendar.startOfDay(for: $0) >= calendar.startOfDay(for: start) } ?? true }
        let list = [
            ChecklistItem(key: .sellerName, ok: filled(s.name), eInvoiceOnly: false),
            ChecklistItem(key: .sellerAddress, ok: address(s), eInvoiceOnly: false),
            ChecklistItem(key: .sellerTaxID, ok: (filled(s.vatID) || filled(s.taxNumber)) && vatOK, eInvoiceOnly: false),
            ChecklistItem(key: .buyerName, ok: filled(b.name), eInvoiceOnly: false),
            ChecklistItem(key: .buyerAddress, ok: address(b), eInvoiceOnly: false),
            ChecklistItem(key: .number, ok: filled(doc.number) && !numbers.contains(FieldFormat.compact(doc.number)), eInvoiceOnly: false),
            ChecklistItem(key: .serviceDate, ok: periodOK ?? doc.isServicePending, eInvoiceOnly: false),
            ChecklistItem(key: .items, ok: itemsOK(doc.items), eInvoiceOnly: false),
            ChecklistItem(key: .taxRate, ok: ratesOK(doc.items, company: company), eInvoiceOnly: false),
            ChecklistItem(key: .taxNote, ok: TaxNote.missing(in: doc, company: company).isEmpty && !TaxNote.contradicts(doc, company: company),
                          eInvoiceOnly: false),
            ChecklistItem(key: .sellerEmail, ok: FieldFormat.isEmail(s.email), eInvoiceOnly: true),
            ChecklistItem(key: .sellerContact, ok: filled(s.contactPerson) && FieldFormat.isPhone(s.phone), eInvoiceOnly: true),
            // Elektronische Adresse des Empfängers: Pflicht der XRechnung (Regel PEPPOL-EN16931-R010).
            ChecklistItem(key: .buyerEmail, ok: FieldFormat.isEmail(b.email), eInvoiceOnly: true),
            ChecklistItem(key: .buyerVatID, ok: buyerVatOK, eInvoiceOnly: true),
            ChecklistItem(key: .buyerReference, ok: filled(doc.buyerReference), eInvoiceOnly: true),
            // Ohne IBAN geht nur die E-Rechnung nicht; eine falsche IBAN darf auch auf kein PDF (samt Zahlcode).
            ChecklistItem(key: .iban, ok: FieldFormat.isIBAN(company.iban), eInvoiceOnly: !filled(company.iban)),
            ChecklistItem(key: .dueDate, ok: doc.dueDate != nil, eInvoiceOnly: true)
        ]
        guard doc.kind.isInvoice, doc.cancelsNumber == nil, let skonto = doc.skonto else { return list }
        return list + [ChecklistItem(key: .skonto, ok: skontoOK(skonto, in: doc), eInvoiceOnly: false)]
    }

    /// Prozent und Tage ergeben Sinn, und das Skonto endet nicht erst nach dem Zahlungsziel.
    private static func skontoOK(_ skonto: Skonto, in doc: BillingDocument) -> Bool {
        guard skonto.isValid else { return false }
        guard let due = doc.dueDate else { return true }
        let calendar = Calendar.current
        return calendar.startOfDay(for: skonto.lastDay(from: doc.issueDate)) <= calendar.startOfDay(for: due)
    }

    /// Ein Angebot braucht kein § 14 UStG, aber einen Absender und mindestens eine übernommene Position.
    static func offerChecks(_ doc: BillingDocument, company: Company) -> [ChecklistItem] {
        [
            ChecklistItem(key: .sellerName, ok: FieldFormat.isFilled(company.party.name), eInvoiceOnly: false),
            ChecklistItem(key: .items, ok: doc.items.contains { !$0.isSuggestion && FieldFormat.isFilled($0.title) }, eInvoiceOnly: false)
        ]
    }

    private static func itemsOK(_ items: [LineItem]) -> Bool {
        !items.isEmpty && items.allSatisfy { !$0.isSuggestion && FieldFormat.isFilled($0.title) }
    }

    /// Kleinunternehmer: nur steuerfreie Positionen; alle anderen: keine.
    private static func ratesOK(_ items: [LineItem], company: Company) -> Bool {
        items.allSatisfy { ($0.tax.category == .exempt) == company.isSmallBusiness }
    }

    static func readyForPDF(_ doc: BillingDocument, company: Company) -> Bool {
        check(doc, company: company).allSatisfy { $0.ok || $0.eInvoiceOnly }
    }

    static func readyForEInvoice(_ doc: BillingDocument, company: Company) -> Bool {
        check(doc, company: company).allSatisfy(\.ok)
    }
}

/// Form von Angaben, an denen die E-Rechnung sonst scheitert (nur die Form, nicht ob es die Angabe wirklich gibt).
enum FieldFormat {
    static func compact(_ text: String) -> String {
        text.filter { !$0.isWhitespace }.uppercased()
    }

    /// Ohne Steuerzeichen, die in XML verboten sind, und ohne Leerraum am Rand.
    static func clean(_ text: String) -> String {
        String(String.UnicodeScalarView(text.unicodeScalars.filter(isXMLCharacter))).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    static func isXMLCharacter(_ scalar: Unicode.Scalar) -> Bool {
        (scalar.value >= 0x20 || scalar == "\n" || scalar == "\t") && scalar.value != 0xFFFE && scalar.value != 0xFFFF
    }

    /// Steht wirklich etwas Sichtbares da? Eingefügter Text kann nur aus unsichtbaren Zeichen bestehen.
    static func isFilled(_ text: String) -> Bool {
        text.unicodeScalars.contains { scalar in
            switch scalar.properties.generalCategory {
            case .control, .format, .spaceSeparator, .lineSeparator, .paragraphSeparator, .nonspacingMark, .unassigned, .privateUse, .surrogate: false
            default: true
            }
        }
    }

    /// Länderkürzel der Regeln BR-CL-14 (ISO 3166-1); USt-IdNrn. dürfen dazu mit „EL“ (Griechenland) beginnen.
    private static let countries = Set("""
        1A AD AE AF AG AI AL AM AN AO AQ AR AS AT AU AW AX AZ BA BB BD BE BF BG BH BI BJ BL BM BN BO BQ BR BS BT BV BW BY BZ CA CC CD CF CG CH CI \
        CK CL CM CN CO CR CU CV CW CX CY CZ DE DJ DK DM DO DZ EC EE EG EH ER ES ET FI FJ FK FM FO FR GA GB GD GE GF GG GH GI GL GM GN GP GQ GR GS \
        GT GU GW GY HK HM HN HR HT HU ID IE IL IM IN IO IQ IR IS IT JE JM JO JP KE KG KH KI KM KN KP KR KW KY KZ LA LB LC LI LK LR LS LT LU LV LY \
        MA MC MD ME MF MG MH MK ML MM MN MO MP MQ MR MS MT MU MV MW MX MY MZ NA NC NE NF NG NI NL NO NP NR NU NZ OM PA PE PF PG PH PK PL PM PN PR \
        PS PT PW PY QA RE RO RS RU RW SA SB SC SD SE SG SH SI SJ SK SL SM SN SO SR ST SV SX SY SZ TC TD TF TG TH TJ TK TL TM TN TO TR TT TV TW TZ \
        UA UG UM US UY UZ VA VC VE VG VI VN VU WF WS XI YE YT ZA ZM ZW
        """.split(separator: " ").map(String.init))

    static func isCountry(_ code: String) -> Bool { countries.contains(code) }

    static func isEmail(_ text: String) -> Bool {
        text.trimmingCharacters(in: .whitespacesAndNewlines)
            .range(of: #"^[^@\s]+@([^@.\s]+\.)+[^@.\s]{2,}$"#, options: .regularExpression) != nil
    }

    /// Mindestens drei Ziffern (Regel BR-DE-27).
    static func isPhone(_ text: String) -> Bool { text.filter { $0.isASCII && $0.isNumber }.count >= 3 }

    /// Vorn ein Länderkürzel, das es gibt (Regel BR-CO-09); bei „DE“ genau neun Ziffern.
    static func isVatID(_ text: String) -> Bool {
        let id = compact(text)
        guard id.hasPrefix("EL") || countries.contains(String(id.prefix(2))) else { return false }
        let pattern = id.hasPrefix("DE") ? "^DE[0-9]{9}$" : "^[A-Z]{2}[0-9A-Z+*]{2,13}$"
        return id.range(of: pattern, options: .regularExpression) != nil
    }

    /// Länge und Prüfziffer nach ISO 13616 (Modulo 97 = 1).
    static func isIBAN(_ text: String) -> Bool {
        let iban = compact(text)
        guard iban.range(of: "^[A-Z]{2}[0-9]{2}[0-9A-Z]{11,30}$", options: .regularExpression) != nil,
              !iban.hasPrefix("DE") || iban.count == 22 else { return false }
        var rest = 0
        for character in iban.dropFirst(4) + iban.prefix(4) {
            guard let value = Int(String(character), radix: 36) else { return false }
            rest = (rest * (value > 9 ? 100 : 10) + value) % 97
        }
        return rest == 1
    }
}

/// Steuerhinweise, die auf der Rechnung stehen müssen (§ 19 und § 13b UStG).
enum TaxNote: CaseIterable, Sendable {
    case smallBusiness, reverseCharge

    /// Schlüssel des fertigen Hinweistexts.
    var textKey: String {
        switch self {
        case .smallBusiness: "note.smallBusiness"
        case .reverseCharge: "note.reverseCharge"
        }
    }

    /// Auch frühere Fassungen des Satzes, damit sie beim Umschalten wieder verschwinden.
    var knownTextKeys: [String] { self == .smallBusiness ? [textKey, "note.smallBusiness.old"] : [textKey] }

    /// Welche Hinweise dieses Dokument braucht.
    static func required(for doc: BillingDocument, company: Company) -> [TaxNote] {
        if company.isSmallBusiness { return [.smallBusiness] }
        return doc.items.contains { !$0.isSuggestion && $0.tax.category == .reverseCharge } ? [.reverseCharge] : []
    }

    /// Welche davon noch nicht in der Notiz stehen (der Paragraf muss genannt sein, „Danke für den Auftrag“ genügt nicht).
    static func missing(in doc: BillingDocument, company: Company) -> [TaxNote] {
        required(for: doc, company: company).filter { !$0.isMentioned(in: doc.note) }
    }

    /// Die Notiz sagt „ohne Umsatzsteuer nach § 19“, berechnet wird sie aber (Kleinunternehmer ausgeschaltet).
    static func contradicts(_ doc: BillingDocument, company: Company) -> Bool {
        guard !company.isSmallBusiness else { return false }
        let text = doc.note.lowercased().filter { !$0.isWhitespace }
        return text.contains("section19") || (text.contains("ustg") && text.range(of: "§19(?![0-9])", options: .regularExpression) != nil)
    }

    private func isMentioned(in note: String) -> Bool {
        let text = note.lowercased().filter { !$0.isWhitespace }
        switch self {
        case .smallBusiness: return text.contains("§19") || text.contains("section19") || text.contains("kleinunternehmer")
        case .reverseCharge: return text.contains("13b") || text.contains("steuerschuldnerschaft") || text.contains("reversecharge")
        }
    }
}

/// Vorschlag, ob einer Rechnung eine XRechnung beiliegt: bei Firmen und Behörden ja, bei Privatkunden nein.
enum EInvoiceDefault {
    static func suggested(for doc: BillingDocument) -> Bool {
        doc.kind.isInvoice && (!doc.buyerReference.isEmpty || !doc.customer.vatID.isEmpty)
    }
}

/// Abschlag in Prozent (Abgleich mit 46 Videos: frei wählbar 10–50 %, Leitbild V21/V22), nur lokal gespeichert.
enum DepositSetting {
    static let key = "handfest.depositPercent"
    static var percent: Int {
        let value = UserDefaults.standard.integer(forKey: key)
        return value == 0 ? 30 : min(max(value, 5), 90)
    }
    static var basisPoints: Int { percent * 100 }
}
