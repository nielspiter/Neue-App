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

    /// Betrag, um den es geht (obere Grenze der Spanne; bei festem Betrag dieser).
    var claimAmount: Double { amountHigh }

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

    /// Spätester Tag, an dem der Anspruch noch geltend gemacht werden kann.
    var limitation: Date? { travelDate.map { Deadlines.limitation(travel: $0) } }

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
}

/// Was man in einer Akte als Nächstes tun kann (eine Stelle für Bildschirm und Tests). Das erste Element ist der Hauptknopf.
enum CaseAction: String, Equatable {
    case letter, markSent, remind, markReminded, paid, rejected, conciliation, conciliationLink
    case openRegister, markRegistered, proceedingEnded
}

enum CaseFlow {
    /// Frist abgelaufen (nur bei laufender Frist).
    static func isOverdue(_ c: CaseFile, now: Date = .now) -> Bool {
        guard let d = c.activeDeadline else { return false }
        return Deadlines.daysLeft(until: d, now: now) < 0
    }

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
        case .waitingSecond: return overdue ? [.conciliation, .conciliationLink, .paid, .rejected] : [.paid, .rejected]
        case .conciliation: return [.paid, .conciliationLink]
        case .rejected: return [.conciliation]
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
