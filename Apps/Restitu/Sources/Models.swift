import Foundation
import SwiftData
import PhotoCore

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
    // Seit 27.12.2026, alle mit Vorgabe:
    /// Alle Antworten der Prüfung (JSON von `CheckInput`), damit jede Änderung neu gerechnet werden kann. Leer bei älteren Akten.
    var inputRaw: String = ""
    /// Tag der letzten Änderung an Reise oder Vorfall.
    var changedAt: Date?
    /// Anschrift des Unternehmens, wenn der Nutzer sie einträgt.
    var companyAddress: String = ""
    /// Sprache des Briefs ("" = wie die App).
    var letterLang: String = ""
    /// Angaben, auf denen der verschickte Brief beruht (`claimStamp`), und das Datum, das im Brief steht.
    var letterStamp: String = ""
    var reminderStamp: String = ""
    var letterDay: Date?
    var reminderDay: Date?
    /// Geteilter oder kopierter, noch nicht als gesendet bestätigter Brief (JSON von `SharedLetter`).
    var sharedRaw: String = ""
    /// Der als gesendet bestätigte Wortlaut wurde vorher geteilt oder kopiert (sonst schrieb ihn die App beim Bestätigen).
    var letterWasShared: Bool = false
    var reminderWasShared: Bool = false
    /// Frühere, durch einen neuen Brief ersetzte Schreiben (JSON von `[SentLetter]`), die ältesten zuerst.
    var oldLettersRaw: String = ""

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

    func limit(calendar: Calendar = TextLanguage.calendar) -> Limit? {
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
        case .waitingFirst: return oldLetters.last.flatMap { Deadlines.Stage(rawValue: $0.stage) } ?? .draft
        case .registered: return .draft
        case .waitingSecond: return .waitingFirst
        case .conciliation: return rejectedAt != nil ? .rejected : remindedAt != nil ? .waitingSecond : sentAt != nil ? .waitingFirst : .draft
        // Erst nach der Schlichtung abgelehnt, dann aus Versehen „Geld ist da“: zurück zu „Abgelehnt“, nicht zur Schlichtung.
        case .paid where (rejectedAt ?? .distantPast) > (conciliationAt ?? .distantFuture): return .rejected
        case .rejected, .paid: return stage == .paid && rejectedAt != nil && conciliationAt == nil ? .rejected : open()
        }
    }

    /// Nimmt den letzten Schritt zurück (vertippt, zu früh, doch noch offen). Der Brieftext bleibt erhalten.
    func stepBack() {
        guard let previous = previousStage else { return }
        switch stage {
        case .draft: return
        case .waitingFirst:
            // Was geteilt wurde, bleibt der Beleg, auch wenn der Tag gleich anders bestätigt wird.
            sharedRaw = letterWasShared ? handedOver(letterText, letterDay ?? sentAt, letterStamp, isReminder: false) : ""
            letterWasShared = false
            // War es ein neuer Brief nach geänderten Angaben, gilt wieder der Stand davor.
            if restoreOldLetter() { return }
            sentAt = nil
        case .registered: registeredAt = nil; sentAt = nil
        case .waitingSecond:
            sharedRaw = reminderWasShared ? handedOver(reminderText, reminderDay ?? remindedAt, reminderStamp, isReminder: true) : ""
            reminderWasShared = false
            remindedAt = nil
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
    /// Der verschickte Brief passt nicht mehr zu den Angaben: neuen Brief schreiben.
    case letterAgain
}

extension TransportMode {
    /// Art der Akte zu diesem Verkehrsmittel.
    var caseKind: CaseKind {
        switch self {
        case .flight: return .flight
        case .rail: return .rail
        case .bus: return .bus
        }
    }
}

enum CaseFlow {
    /// Der Hauptschritt: eine Stelle für den Knopf in der Akte, den auf „Fristen“ und die Mitteilung. Ein überholter Brief geht vor;
    /// bei der Schlichtung zählt zuerst die Seite der Stelle, dann das Bestätigen des Antrags.
    static func main(_ c: CaseFile, now: Date = .now) -> CaseAction? {
        let list = actions(c, now: now)
        guard list.first != .letterAgain, c.stage != .conciliation else { return list.first }
        return list.first { $0 == .conciliationLink || $0 == .conciliationAbroad } ?? list.first
    }

    /// Der Hauptschritt nach abgelaufener Frist, wenn es mehr zu tun gibt, als die Antwort einzutragen.
    static func overdueStep(_ c: CaseFile, now: Date = .now) -> CaseAction? {
        guard isOverdue(c, now: now) else { return nil }
        return main(c, now: now).flatMap { [.paid, .rejected].contains($0) ? nil : $0 }
    }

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
        // Ein überholter Brief wird nicht angemahnt, sondern durch einen neuen ersetzt.
        if c.stage == .waitingFirst, c.letterIsOutdated { return (c.hasNoClaim ? [] : [.letterAgain]) + [.paid, .rejected] }
        if c.letterIsOutdated, !c.hasNoClaim, [.waitingSecond, .conciliation, .rejected].contains(c.stage) {
            return [.letterAgain] + settled(c, overdue: overdue, now: now)
        }
        return settled(c, overdue: overdue, now: now)
    }

    private static func settled(_ c: CaseFile, overdue: Bool, now: Date) -> [CaseAction] {
        // Ohne Anspruch gibt es nichts anzumahnen und nichts zu schlichten; nur die Antwort lässt sich noch eintragen.
        if c.hasNoClaim, [.waitingFirst, .waitingSecond].contains(c.stage) { return [.paid, .rejected] }
        if c.hasNoClaim, c.stage == .rejected { return [.paid] }
        switch c.stage {
        case .draft: return c.hasNoClaim ? [] : [.letter, .markSent]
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

    /// Akten, die den Gratis-Platz belegen: offene, ohne angemeldete Klagen. Dort ist nichts mehr zu tun, und sie laufen oft Jahre.
    static func occupied(_ cases: [CaseFile]) -> Int {
        cases.filter { $0.isOpen && !($0.kind == .proceeding && $0.stage == .registered) }.count
    }

    static func canAdd(openCount: Int, hasAccess: Bool) -> Bool {
        hasAccess || openCount < freeOpenCases
    }

    /// Im Kalenderjahr zurückgeholt (ausgezahlte Akten).
    static func recovered(_ cases: [CaseFile], year: Int, calendar: Calendar = TextLanguage.calendar) -> Double {
        cases.filter { c in
            guard c.stage == .paid, let d = c.paidAt else { return false }
            return calendar.component(.year, from: d) == year
        }.reduce(0) { $0 + $1.paidAmount }
    }

    /// Jahre mit Auszahlungen und das laufende Jahr, neuestes zuerst.
    static func years(_ cases: [CaseFile], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Int] {
        let paid = cases.filter { $0.stage == .paid }.compactMap(\.paidAt).map { calendar.component(.year, from: $0) }
        return Array(Set(paid + [calendar.component(.year, from: now)])).sorted(by: >)
    }

    /// Jüngste Akte mit Name und Anschrift: der Absender des nächsten Briefs.
    static func sender(_ cases: [CaseFile]) -> CaseFile? {
        cases.sorted { $0.createdAt > $1.createdAt }.first { !$0.address.isEmpty && !$0.passengerName.isEmpty }
    }

    /// Eigene Angaben aus der letzten Akte (Name, Anschrift, IBAN), damit man sie nur einmal eintippt.
    static func prefill(_ c: CaseFile, from cases: [CaseFile]) {
        let earlier = cases.filter { $0 !== c }.sorted { $0.createdAt > $1.createdAt }
        guard let own = sender(earlier) else { return }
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
}

// MARK: - Ändern, neu rechnen, Belege (27.12.2026)

/// Ein verschicktes Schreiben mit seinem Stand, bevor ein neues es ersetzt hat. Bleibt unverändert als Beleg.
struct SentLetter: Codable, Equatable {
    var stage: String
    var sentAt: Date?
    var remindedAt: Date?
    var conciliationAt: Date?
    var rejectedAt: Date?
    var letterText: String
    var reminderText: String
    var letterStamp: String
    var reminderStamp: String
    var letterDay: Date?
    var reminderDay: Date?
    /// Erst seit dem 27.12.2026 (Lauf 2), darum ohne Pflicht.
    var letterWasShared: Bool?
    var reminderWasShared: Bool?
}

/// Der Wortlaut, der die App verlassen hat, mit dem Tag, der darin steht.
struct SharedLetter: Codable, Equatable {
    var text: String
    var day: Date
    var stamp: String
    var isReminder: Bool
}

enum Pack {
    static func string<T: Encodable>(_ value: T) -> String {
        (try? JSONEncoder().encode(value)).map { String(decoding: $0, as: UTF8.self) } ?? ""
    }

    static func value<T: Decodable>(_ type: T.Type, _ raw: String) -> T? {
        raw.isEmpty ? nil : try? JSONDecoder().decode(type, from: Data(raw.utf8))
    }
}

extension CaseFile {
    /// Gerechnet, aber ohne Betrag, den man fordern kann (Akten ohne Prüfung zählen nicht dazu).
    var hasNoClaim: Bool { !reasonKeys.isEmpty && (amountHigh <= 0 || reasonKeys.contains("why.rail.collect")) }

    var oldLetters: [SentLetter] {
        get { Pack.value([SentLetter].self, oldLettersRaw) ?? [] }
        set { oldLettersRaw = newValue.isEmpty ? "" : Pack.string(newValue) }
    }

    /// Antwort beim Bus auf „Wahl zwischen Weiterfahrt und Erstattung?“; nil, wenn sie in einer älteren Akte nicht mehr feststeht.
    var choiceOffered: Answer? { storedInput().choiceOffered }

    /// Alles, was im Brief als Tatsache oder Forderung steht. Anschrift und IBAN ändern den Anspruch nicht und fehlen hier mit Absicht.
    var claimStamp: String {
        var parts = [counterparty, reference, origin, destination, via, travel.map { DayKey.string($0) } ?? "", disruption?.rawValue ?? "",
                     delayMinutes.map { String($0) } ?? "", String(ticketPrice), ticketKind.rawValue, String(claimAmount), sourceKey,
                     passengerName, bookingCode, String(persons), persons > 1 ? coTravellers : ""]
        if kind == .bus { parts.append(choiceOffered?.rawValue ?? "") }
        return parts.joined(separator: "|")
    }

    /// Der verschickte Brief nennt andere Angaben als die Akte jetzt.
    var letterIsOutdated: Bool { kind != .proceeding && stage != .draft && !letterStamp.isEmpty && letterStamp != claimStamp }
    var reminderIsOutdated: Bool { kind != .proceeding && stage != .draft && !reminderStamp.isEmpty && reminderStamp != claimStamp }

    /// Vor jeder Änderung: Bei Briefen älterer Fassungen festhalten, worauf sie beruhen.
    func keepStamps() {
        if letterStamp.isEmpty, !letterText.isEmpty { letterStamp = claimStamp }
        if reminderStamp.isEmpty, !reminderText.isEmpty { reminderStamp = claimStamp }
    }

    /// Neue Angaben zu Reise oder Vorfall: Betrag, Gründe, Frist und Brief folgen daraus. Fehlt eine Angabe oder gehört die Eingabe zu
    /// einem anderen Verkehrsmittel, ändert sich nichts.
    @discardableResult
    func update(from input: CheckInput, now: Date = .now) -> Bool {
        guard kind == input.mode.caseKind, let result = input.assess(now: now) else { return false }
        keepStamps()
        input.fill(self, result, now: now)
        changedAt = now
        return true
    }

    /// Die Antworten der Prüfung zum Ändern. Ältere Akten: soweit sie aus den Feldern und Gründen sicher hervorgehen; der Rest wird gefragt.
    func storedInput() -> CheckInput {
        var i = Pack.value(CheckInput.self, inputRaw) ?? rebuiltInput()
        if let travel { i.date = travel }
        i.passengerName = passengerName
        i.bookingCode = bookingCode
        return i
    }

    private func rebuiltInput() -> CheckInput {
        var i = CheckInput()
        i.mode = kind == .rail ? .rail : kind == .bus ? .bus : .flight
        i.carrier = counterparty
        i.flightNumber = reference
        // „LH 1172“ bei „Lufthansa“: Kürzel und Nummer wieder trennen.
        let words = reference.split(separator: " ", maxSplits: 1).map(String.init)
        if kind == .flight, words.count == 2, Carriers.name(words[0]) == counterparty { i.carrier = words[0]; i.flightNumber = words[1] }
        i.from = origin; i.to = destination; i.via = via
        if let disruption { i.disruption = disruption }
        i.delayMinutes = delayMinutes
        i.ticketPrice = ticketPrice; i.ticket = ticketKind
        // Art der Zeitkarte: Jeder feste Betrag gehört zu genau einer.
        if kind == .rail, ticketKind == .season, let rate = SeasonRate.allCases.first(where: { abs($0.amount - amountHigh) < 0.005 }) { i.seasonRate = rate }
        let keys = Set(reasonKeys)
        if keys.contains("why.flight.notice14") { i.notice = .days14 }
        if keys.contains("why.flight.cancelUnknownNotice") { i.notice = .unknown }
        if keys.contains("why.flight.rerouteUnknown") { i.rerouteOffered = .unknown }
        if keys.contains("why.cause.airline") { i.cause = .airlineFault }
        if keys.contains("why.cause.extraordinary") || keys.contains("why.rail.forceMajeure") { i.cause = .extraordinary }
        if kind == .bus, keys.contains("why.bus.50") {
            i.busLong = keys.contains("why.bus.distanceUnknown") ? .unknown : .yes
            i.choiceOffered = keys.contains("why.bus.choiceUnknown") ? .unknown : .no
        }
        return i
    }

    // MARK: Verschickte Briefe

    var shared: SharedLetter? { Pack.value(SharedLetter.self, sharedRaw) }

    /// Der Brief wurde geteilt oder kopiert: Genau dieser Wortlaut gilt später als verschickt.
    func rememberShared(_ text: String, reminder: Bool, day: Date) {
        sharedRaw = Pack.string(SharedLetter(text: text, day: day, stamp: claimStamp, isReminder: reminder))
    }

    private func handedOver(_ text: String, _ day: Date?, _ stamp: String, isReminder: Bool) -> String {
        guard !text.isEmpty, let day else { return "" }
        return Pack.string(SharedLetter(text: text, day: day, stamp: stamp, isReminder: isReminder))
    }

    /// Hält Wortlaut, Briefdatum und Grundlage des verschickten Schreibens fest.
    func keepSentText(reminder: Bool, day: Date) {
        let handed = shared.flatMap { $0.isReminder == reminder ? $0 : nil }
        let text = handed?.text ?? LetterBuilder.full(self, reminder: reminder, now: day)
        let written = handed?.day ?? day, stamp = handed?.stamp ?? claimStamp
        if reminder {
            reminderText = text; reminderDay = written; reminderStamp = stamp; reminderWasShared = handed != nil
        } else {
            // Ein neuer Brief ersetzt den verschickten; der alte bleibt als Beleg liegen.
            if stage != .draft { archiveLetter() }
            letterText = text; letterDay = written; letterStamp = stamp; letterWasShared = handed != nil
        }
        sharedRaw = ""
    }

    private func archiveLetter() {
        oldLetters.append(SentLetter(stage: stageRaw, sentAt: sentAt, remindedAt: remindedAt, conciliationAt: conciliationAt, rejectedAt: rejectedAt,
                                     letterText: letterText, reminderText: reminderText, letterStamp: letterStamp, reminderStamp: reminderStamp,
                                     letterDay: letterDay, reminderDay: reminderDay, letterWasShared: letterWasShared, reminderWasShared: reminderWasShared))
        remindedAt = nil; conciliationAt = nil; rejectedAt = nil
        reminderText = ""; reminderStamp = ""; reminderDay = nil; reminderWasShared = false
    }

    private func restoreOldLetter() -> Bool {
        guard let old = oldLetters.popLast() else { return false }
        stageRaw = old.stage
        sentAt = old.sentAt; remindedAt = old.remindedAt; conciliationAt = old.conciliationAt; rejectedAt = old.rejectedAt
        letterText = old.letterText; reminderText = old.reminderText
        letterStamp = old.letterStamp; reminderStamp = old.reminderStamp
        letterDay = old.letterDay; reminderDay = old.reminderDay
        letterWasShared = old.letterWasShared ?? false; reminderWasShared = old.reminderWasShared ?? false
        return true
    }
}
