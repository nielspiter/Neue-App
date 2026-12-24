import Foundation
import SwiftData

/// Art einer Akte: eigener Anspruch (Flug, Bahn, Fernbus) oder Anmeldung zu einem Verbandsverfahren.
enum CaseKind: String, Codable, CaseIterable {
    case flight, rail, bus, proceeding

    var symbol: String {
        switch self {
        case .flight: return "airplane"
        case .rail: return "tram"
        case .bus: return "bus"
        case .proceeding: return "person.3"
        }
    }
}

/// Eine Akte (SOLL.md 14): alles bleibt auf dem iPhone (SwiftData, kein Konto, kein Server).
@Model
final class CaseFile {
    var uuid: UUID = UUID()
    var createdAt: Date = Date.now
    var kindRaw: String = CaseKind.flight.rawValue
    /// Gegenseite, z. B. „Lufthansa“ oder „Hansewerk Natur“.
    var counterparty: String = ""
    /// Flugnummer, Zugnummer oder Verfahrens-Kennung.
    var reference: String = ""
    var origin: String = ""
    var destination: String = ""
    var travelDate: Date?
    var passengerName: String = ""
    var bookingCode: String = ""
    /// Spanne aus der Prüfung (Euro).
    var amountLow: Double = 0
    var amountHigh: Double = 0
    /// Begründung aus der Prüfung (Textschlüssel, mit „|“ getrennt) und Rechtsgrundlage.
    var reasonKeysRaw: String = ""
    var sourceKey: String = ""
    var stageRaw: String = Deadlines.Stage.draft.rawValue
    var sentAt: Date?
    var remindedAt: Date?
    var conciliationAt: Date?
    var paidAt: Date?
    var paidAmount: Double = 0
    var rejectedAt: Date?
    /// Bei Verbandsverfahren: Kennung im Katalog (Resources/verfahren.json).
    var proceedingID: String = ""
    /// Bei Verbandsverfahren: eigene Anschrift und Kunden- oder Vertragsnummer für die Anmeldung im Register (nur auf dem iPhone).
    var address: String = ""
    var customerNumber: String = ""
    /// Bei Verbandsverfahren: Tag der Anmeldung im Register (vom Nutzer bestätigt).
    var registeredAt: Date?
    var notes: String = ""
    // Seit 24.12.2026, alle mit Vorgabe (ältere Akten bleiben lesbar):
    /// Reisetag als „JJJJ-MM-TT“: derselbe Tag in jeder Zeitzone.
    var travelDay: String = ""
    /// Umsteigen über, z. B. „MUC“.
    var via: String = ""
    var disruptionRaw: String = ""
    var delayMinutes: Int?
    var ticketPrice: Double = 0
    var ticketKindRaw: String = ""
    /// Reisende einschließlich der eigenen Person (nur Flug: der Betrag gilt je Person) und Namen der übrigen.
    var persons: Int = 1
    var coTravellers: String = ""
    var iban: String = ""
    /// Wortlaut, wie er verschickt wurde.
    var letterText: String = ""
    var reminderText: String = ""

    init(kind: CaseKind, counterparty: String, reference: String = "", createdAt: Date = .now) {
        self.kindRaw = kind.rawValue
        self.counterparty = counterparty
        self.reference = reference
        self.createdAt = createdAt
    }

    var kind: CaseKind {
        get { CaseKind(rawValue: kindRaw) ?? .flight }
        set { kindRaw = newValue.rawValue }
    }

    var stage: Deadlines.Stage {
        get { Deadlines.Stage(rawValue: stageRaw) ?? .draft }
        set { stageRaw = newValue.rawValue }
    }

    var reasonKeys: [String] {
        get { reasonKeysRaw.split(separator: "|").map(String.init) }
        set { reasonKeysRaw = newValue.joined(separator: "|") }
    }

    /// Betrag, um den es geht (obere Grenze der Spanne; bei festem Betrag dieser), beim Flug für alle Reisenden zusammen.
    var claimAmount: Double { kind == .flight ? amountHigh * Double(max(persons, 1)) : amountHigh }

    /// Reisetag (Mittag). Neue Akten speichern den Tag als Text; ältere nur den Zeitpunkt.
    var travel: Date? {
        get { DayKey.date(travelDay) ?? travelDate }
        set {
            travelDate = newValue
            travelDay = newValue.map { DayKey.string($0) } ?? ""
        }
    }

    /// Was passiert ist; bei älteren Akten aus den Gründen der Prüfung.
    var disruption: Disruption? {
        if let d = Disruption(rawValue: disruptionRaw) { return d }
        if reasonKeys.contains("why.flight.denied") { return .deniedBoarding }
        if reasonKeys.contains(where: { $0.hasPrefix("why.flight.cancel") || $0 == "why.flight.notice14" }) { return .cancellation }
        if reasonKeys.contains("why.flight.over3h") || (kind == .rail && !reasonKeys.isEmpty) { return .delay }
        return nil
    }

    var ticketKind: TicketKind { TicketKind(rawValue: ticketKindRaw) ?? .single }

    /// Bezug zu Deutschland: Flug von oder nach Deutschland oder deutsche Gesellschaft; Bahn/Bus mit bekanntem deutschem Unternehmen.
    var isGerman: Bool {
        switch kind {
        case .proceeding: return true
        case .flight:
            return Airports.find(origin)?.country == "DE" || Airports.find(destination)?.country == "DE" || Carriers.isGerman(counterparty)
        case .rail, .bus:
            let name = Airports.fold(counterparty)
            return name == "db" || ["deutsche bahn", "db ", "flix"].contains { name.hasPrefix($0) }
        }
    }

    var isOpen: Bool { stage != .paid && stage != .rejected }

    var title: String {
        reference.isEmpty ? counterparty : "\(counterparty) · \(reference)"
    }

    /// Nächste Frist, die gerade läuft (nil, wenn noch nichts gesendet oder erledigt).
    var activeDeadline: Date? {
        // Verbandsklagen haben nie eine Frist für die Gegenseite (auch nicht in Akten älterer Fassungen).
        guard kind != .proceeding else { return nil }
        switch stage {
        case .waitingFirst: return sentAt.map { Deadlines.firstDeadline(sent: $0) }
        case .waitingSecond: return remindedAt.map { Deadlines.secondDeadline(reminded: $0) }
        case .draft, .conciliation, .paid, .rejected, .registered: return nil
        }
    }

    /// Kurzer Name für Listen (einzeilig): bei Verbandsklagen der Name der Klage, sonst Gegenseite und Kennung.
    var shortTitle: String {
        kind == .proceeding && !reference.isEmpty ? reference : title
    }

    /// Wie lange man fordern kann, je nach Verkehrsmittel und Reisetag.
    struct Limit: Equatable {
        /// `case.limit.<key>` und `remind.limit.<key>`.
        enum Kind: String { case german, abroad, ninemonths, rail, bus }
        let kind: Kind
        let date: Date
        /// Tag der Erinnerung.
        let remindAt: Date
    }

    func limit(calendar: Calendar = .current) -> Limit? {
        guard kind != .proceeding, let travel = DayKey.date(travelDay, calendar: calendar) ?? travelDate else { return nil }
        func before(_ date: Date, _ days: Int) -> Date { calendar.date(byAdding: .day, value: -days, to: date) ?? date }
        if kind != .flight {
            let date = Deadlines.groundLimit(travel: travel, calendar: calendar)
            return Limit(kind: kind == .rail ? .rail : .bus, date: date, remindAt: before(date, 14))
        }
        if FlightLaw.on(DayKey.string(travel, calendar: calendar)) == .eu2026 {
            let date = Deadlines.newFlightLimit(travel: travel, calendar: calendar)
            return Limit(kind: .ninemonths, date: date, remindAt: before(date, 30))
        }
        let date = Deadlines.limitation(travel: travel, calendar: calendar)
        if isGerman { return Limit(kind: .german, date: date, remindAt: before(date, 60)) }
        // Anderes Land: In manchen Staaten verfällt der Anspruch schon nach etwa einem Jahr. Darum nach 300 Tagen erinnern.
        return Limit(kind: .abroad, date: date, remindAt: calendar.date(byAdding: .day, value: 300, to: travel) ?? date)
    }

    /// Ab wann die Schlichtung möglich ist: nach einer Absage sofort, ohne Antwort nach mehr als zwei Monaten.
    var conciliationFrom: Date? {
        if rejectedAt != nil { return rejectedAt }
        return sentAt.map { Deadlines.conciliationEarliest(sent: $0) }
    }

    // MARK: Schritte (eine Stelle für alle Bildschirme)

    /// Anschreiben gesendet: Frist 1 läuft. Bei Verbandsklagen gibt es kein Anschreiben und keine Zahlfrist –
    /// dort heißt der Schritt „im Register angemeldet“.
    func markSent(_ date: Date = .now) {
        if kind == .proceeding { markRegistered(date); return }
        sentAt = date
        stage = .waitingFirst
    }

    /// Ältere Fassungen führten eine Verbandsklage nach „Als gesendet“ wie einen Brief mit Zahlfrist.
    /// Solche Akten werden „angemeldet“ (mit dem damaligen Tag) bzw. wieder „vorbereiten“, wenn nie gesendet. Gibt zurück, ob sich etwas geändert hat.
    @discardableResult
    func migrateLegacyProceeding() -> Bool {
        guard kind == .proceeding, [.waitingFirst, .waitingSecond, .conciliation].contains(stage) else { return false }
        if let sent = sentAt ?? remindedAt { markRegistered(sent) } else { stage = .draft }
        remindedAt = nil
        conciliationAt = nil
        return true
    }

    /// Im Verbandsklageregister angemeldet (nur Verbandsklagen): keine Frist für die Gegenseite.
    func markRegistered(_ date: Date = .now) {
        registeredAt = date
        sentAt = nil
        stage = .registered
    }

    func markReminded(_ date: Date = .now) {
        remindedAt = date
        stage = .waitingSecond
    }

    func markConciliation(_ date: Date = .now) {
        conciliationAt = date
        stage = .conciliation
    }

    func markPaid(amount: Double, _ date: Date = .now) {
        paidAmount = amount
        paidAt = date
        stage = .paid
    }

    func markRejected(_ date: Date = .now) {
        rejectedAt = date
        stage = .rejected
    }

    /// Welcher Stand vor dem jetzigen lag (nil = nichts zurückzunehmen).
    var previousStage: Deadlines.Stage? {
        func open() -> Deadlines.Stage {
            if kind == .proceeding { return registeredAt == nil ? .draft : .registered }
            if conciliationAt != nil { return .conciliation }
            if remindedAt != nil { return .waitingSecond }
            return sentAt == nil ? .draft : .waitingFirst
        }
        switch stage {
        case .draft: return nil
        case .waitingFirst, .registered: return .draft
        case .waitingSecond: return .waitingFirst
        case .conciliation: return rejectedAt != nil ? .rejected : remindedAt != nil ? .waitingSecond : sentAt != nil ? .waitingFirst : .draft
        case .rejected, .paid: return stage == .paid && rejectedAt != nil && conciliationAt == nil ? .rejected : open()
        }
    }

    /// Nimmt den letzten Schritt zurück (vertippt, zu früh, doch noch offen). Der Brieftext bleibt erhalten.
    func stepBack() {
        guard let previous = previousStage else { return }
        switch stage {
        case .draft: return
        case .waitingFirst: sentAt = nil
        case .registered: registeredAt = nil; sentAt = nil
        case .waitingSecond: remindedAt = nil
        case .conciliation: conciliationAt = nil
        case .rejected: rejectedAt = nil
        case .paid: paidAt = nil; paidAmount = 0
        }
        stage = previous
    }
}

/// Was man in einer Akte als Nächstes tun kann (eine Stelle für Bildschirm und Tests). Das erste Element ist der Hauptknopf.
enum CaseAction: String, Equatable {
    case letter, markSent, remind, markReminded, paid, rejected, conciliation, conciliationLink, conciliationAbroad
    case openRegister, markRegistered, proceedingEnded
}

enum CaseFlow {
    /// Frist abgelaufen (nur bei laufender Frist).
    static func isOverdue(_ c: CaseFile, now: Date = .now) -> Bool {
        guard let d = c.activeDeadline else { return false }
        return Deadlines.daysLeft(until: d, now: now) < 0
    }

    /// Ohne Antwort erst nach mehr als zwei Monaten (§ 57b Abs. 2 LuftVG).
    static func canConciliate(_ c: CaseFile, now: Date = .now) -> Bool {
        guard let from = c.conciliationFrom else { return false }
        return Deadlines.daysLeft(until: from, now: now) <= 0
    }

    /// Deutsche Schlichtungsstelle nur bei Bezug zu Deutschland, sonst die Übersicht der EU.
    private static func link(_ c: CaseFile) -> CaseAction { c.isGerman ? .conciliationLink : .conciliationAbroad }

    static func actions(_ c: CaseFile, now: Date = .now) -> [CaseAction] {
        if c.kind == .proceeding {
            switch c.stage {
            case .draft: return [.openRegister, .markRegistered]
            case .registered, .waitingFirst, .waitingSecond, .conciliation: return [.openRegister, .paid, .proceedingEnded]
            case .paid, .rejected: return []
            }
        }
        let overdue = isOverdue(c, now: now)
        switch c.stage {
        case .draft: return [.letter, .markSent]
        // Auch nach Fristende kann das Geld noch kommen oder eine Absage: Akte bleibt abschließbar.
        case .waitingFirst: return overdue ? [.remind, .markReminded, .paid, .rejected] : [.paid, .rejected]
        case .waitingSecond: return overdue && canConciliate(c, now: now) ? [.conciliation, link(c), .paid, .rejected] : [.paid, .rejected]
        case .conciliation: return [.paid, link(c), .rejected]
        case .rejected: return [.conciliation, link(c), .paid]
        case .registered: return [.paid, .rejected]
        case .paid: return []
        }
    }
}

/// Gratis-Grenzen und Zusammenfassungen (ehrliche Bezahlseite, SOLL.md V6).
enum Ledger {
    /// Prüfen ist immer gratis; ohne Plus ist eine offene Akte frei.
    static let freeOpenCases = 1

    static func canAdd(openCount: Int, hasAccess: Bool) -> Bool {
        hasAccess || openCount < freeOpenCases
    }

    /// Im Kalenderjahr zurückgeholt (ausgezahlte Akten).
    static func recovered(_ cases: [CaseFile], year: Int, calendar: Calendar = .current) -> Double {
        cases.filter { c in
            guard c.stage == .paid, let d = c.paidAt else { return false }
            return calendar.component(.year, from: d) == year
        }.reduce(0) { $0 + $1.paidAmount }
    }

    /// Jahre mit Auszahlungen und das laufende Jahr, neuestes zuerst.
    static func years(_ cases: [CaseFile], now: Date = .now, calendar: Calendar = .current) -> [Int] {
        let paid = cases.filter { $0.stage == .paid }.compactMap(\.paidAt).map { calendar.component(.year, from: $0) }
        return Array(Set(paid + [calendar.component(.year, from: now)])).sorted(by: >)
    }

    /// Eigene Angaben aus der letzten Akte (Name, Anschrift, IBAN), damit man sie nur einmal eintippt.
    static func prefill(_ c: CaseFile, from cases: [CaseFile]) {
        let earlier = cases.filter { $0 !== c }.sorted { $0.createdAt > $1.createdAt }
        guard let own = earlier.first(where: { !$0.address.isEmpty && !$0.passengerName.isEmpty }) else { return }
        // Bordkarte einer anderen Person: deren Name bleibt, fremde Kontodaten kommen nicht dazu.
        let same = c.passengerName.isEmpty || Airports.fold(c.passengerName) == Airports.fold(own.passengerName)
        guard same else { return }
        if c.passengerName.isEmpty { c.passengerName = own.passengerName }
        if c.address.isEmpty { c.address = own.address }
        if c.iban.isEmpty { c.iban = earlier.first(where: { $0.passengerName == own.passengerName && !$0.iban.isEmpty })?.iban ?? "" }
    }

    /// Offene Akten mit laufender Frist, die früheste zuerst.
    static func byDeadline(_ cases: [CaseFile]) -> [CaseFile] {
        cases.filter { $0.activeDeadline != nil }.sorted { ($0.activeDeadline ?? .distantFuture) < ($1.activeDeadline ?? .distantFuture) }
    }

    /// Stufenkurve „Treppe übers Jahr“: Summe der Auszahlungen je Monat (kumuliert, 12 Werte).
    static func staircase(_ cases: [CaseFile], year: Int, calendar: Calendar = .current) -> [Double] {
        var months = Array(repeating: 0.0, count: 12)
        for c in cases where c.stage == .paid {
            guard let d = c.paidAt, calendar.component(.year, from: d) == year else { continue }
            months[calendar.component(.month, from: d) - 1] += c.paidAmount
        }
        var sum = 0.0
        return months.map { sum += $0; return sum }
    }
}
