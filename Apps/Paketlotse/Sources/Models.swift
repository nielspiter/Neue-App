import Foundation
import SwiftData

/// Stand einer Sendung. Er kommt nur vom Paketdienst oder vom Nutzer (Fingertipp), nie geraten (SOLL.md 3).
enum ShipmentStatus: String, Codable, CaseIterable, Identifiable, Sendable {
    case added
    case inTransit
    case outForDelivery
    case pickupReady
    case delivered
    case problem
    /// Ausnahmen (Astra Runde 1, Punkt 3): Zustellversuch ohne Erfolg, Verzögerung.
    case attempted
    case delayed

    var id: String { rawValue }
    var titleKey: String { "status.\(rawValue)" }

    var symbol: String {
        switch self {
        case .added: return "tray.and.arrow.down"
        case .inTransit: return "shippingbox"
        case .outForDelivery: return "box.truck"
        case .pickupReady: return "building.2"
        case .delivered: return "checkmark.seal"
        case .problem: return "exclamationmark.triangle"
        case .attempted: return "door.left.hand.closed"
        case .delayed: return "clock.badge.exclamationmark"
        }
    }

    /// Reihenfolge in der Auswahl „Stand eintragen“.
    static let selectable: [ShipmentStatus] = [.inTransit, .outForDelivery, .pickupReady, .delivered, .attempted, .delayed, .problem]

    /// Ausnahme-Stände, die in der Liste unter „Problem“ erscheinen.
    var isException: Bool { self == .problem || self == .attempted || self == .delayed }
}

/// Woher ein Eintrag der Zeitleiste stammt.
enum EventSource: String, Codable, Sendable {
    case user
    case carrier
}

/// Ein Punkt der Zeitleiste.
struct TrackEvent: Codable, Hashable, Identifiable, Sendable {
    var id = UUID()
    var date: Date
    var status: ShipmentStatus
    var note: String = ""
    var source: EventSource = .user
}

/// Art des Abholorts.
enum PickupPlace: String, Codable, CaseIterable, Identifiable, Sendable {
    case packstation
    case postOffice
    case parcelShop
    case neighbour
    case other

    var id: String { rawValue }
    var titleKey: String { "place.\(rawValue)" }
    var symbol: String {
        switch self {
        case .packstation: return "square.grid.3x3.square"
        case .postOffice: return "building.columns"
        case .parcelShop: return "storefront"
        case .neighbour: return "house"
        case .other: return "mappin.and.ellipse"
        }
    }
}

/// Eine Sendung, die zum Nutzer unterwegs ist (oder abgeholt werden muss).
@Model
final class Shipment {
    var uuid: UUID = UUID()
    var number: String = ""
    var carrierID: String = "other"
    var title: String = ""
    var createdAt: Date = Date()
    var statusRaw: String = ShipmentStatus.added.rawValue
    /// Erwarteter Tag, vom Nutzer oder vom Paketdienst. Heißt in der App immer „erwartet“.
    var expectedDate: Date?
    var archived: Bool = false
    var note: String = ""
    var eventsData: Data = Data()

    // Abholen (V2)
    var pickupCode: String = ""
    var pickupPlaceRaw: String = PickupPlace.packstation.rawValue
    var pickupAddress: String = ""
    var pickupDeadline: Date?

    init(number: String, carrierID: String, title: String = "", createdAt: Date = .now) {
        self.uuid = UUID()
        self.number = Carriers.normalize(number)
        self.carrierID = carrierID
        self.title = title
        self.createdAt = createdAt
        self.events = [TrackEvent(date: createdAt, status: .added)]
    }

    var carrier: Carrier { Carriers.carrier(carrierID) }

    var status: ShipmentStatus {
        get { ShipmentStatus(rawValue: statusRaw) ?? .added }
        set { statusRaw = newValue.rawValue }
    }

    var pickupPlace: PickupPlace {
        get { PickupPlace(rawValue: pickupPlaceRaw) ?? .other }
        set { pickupPlaceRaw = newValue.rawValue }
    }

    var events: [TrackEvent] {
        get { (try? JSONDecoder().decode([TrackEvent].self, from: eventsData)) ?? [] }
        set { eventsData = (try? JSONEncoder().encode(newValue)) ?? Data() }
    }

    /// Neuer Stand mit Eintrag in der Zeitleiste. Zugestellt wandert ins Archiv.
    func record(_ status: ShipmentStatus, note: String = "", source: EventSource = .user, at date: Date = .now) {
        self.status = status
        var list = events
        list.append(TrackEvent(date: date, status: status, note: note, source: source))
        events = list
        if status == .delivered { archived = true }
    }

    /// Gestern (oder früher) im Wagen gewesen und nicht angekommen: Der Stand lässt sich für heute erneut eintragen.
    func canRepeatDelivery(now: Date = .now) -> Bool {
        guard isOpen, status == .outForDelivery, let last = events.last(where: { $0.status == .outForDelivery }) else { return false }
        return Ledger.daysUntil(last.date, from: now) < 0
    }

    /// Lagerfrist als Löcher: ab dem Tag, an dem die Sendung zur Abholung lag.
    func pickupHoles(now: Date = .now) -> DayHoles? {
        DayHoles.make(start: events.last { $0.status == .pickupReady }?.date, deadline: pickupDeadline, now: now)
    }

    var isOpen: Bool { !archived && status != .delivered }
    var needsPickup: Bool { isOpen && (status == .pickupReady || !pickupCode.isEmpty) }

    /// Anzeigename: eigener Name, sonst Dienst + letzte Ziffern.
    var displayTitle: String {
        let t = title.trimmingCharacters(in: .whitespaces)
        return t.isEmpty ? "\(carrier.name) ···\(number.suffix(4))" : t
    }
}

/// Eine Rücksendung mit Fristen und erwarteter Erstattung (Rücksende-Wächter, V1).
@Model
final class ReturnCase {
    var uuid: UUID = UUID()
    var title: String = ""
    var shop: String = ""
    var amount: Double = 0
    var currency: String = "EUR"
    /// Bis wann die Ware zurück muss.
    var returnBy: Date?
    var sentAt: Date?
    var number: String = ""
    var carrierID: String = ""
    /// Bis wann die Erstattung spätestens da sein sollte (Händler-Angabe oder 14 Tage nach Eingang, § 357 BGB).
    var refundBy: Date?
    var refundedAt: Date?
    var createdAt: Date = Date()

    init(title: String, shop: String = "", amount: Double = 0, returnBy: Date? = nil, createdAt: Date = .now) {
        self.uuid = UUID()
        self.title = title
        self.shop = shop
        self.amount = amount
        self.returnBy = returnBy
        self.createdAt = createdAt
    }

    enum Phase: String, Sendable {
        /// Noch nicht abgeschickt.
        case toSend
        /// Abgeschickt, Geld noch nicht da.
        case waitingRefund
        /// Geld ist da.
        case done
    }

    var phase: Phase {
        if refundedAt != nil { return .done }
        return sentAt == nil ? .toSend : .waitingRefund
    }

    /// Noch offener Betrag (alles, was nicht erstattet ist).
    var openAmount: Double { phase == .done ? 0 : amount }
}

extension Ledger {
    /// „Alle Daten löschen“: einzeln, damit offene Listen jede Löschung mitbekommen.
    @MainActor
    static func deleteAll(in context: ModelContext) {
        for s in (try? context.fetch(FetchDescriptor<Shipment>())) ?? [] { context.delete(s) }
        for r in (try? context.fetch(FetchDescriptor<ReturnCase>())) ?? [] { context.delete(r) }
        try? context.save()
    }

    /// Dazu die Einstellungen: Sprache, Aussehen und alle Erinnerungs-Schalter wie am ersten Tag.
    static func resetSettings(_ defaults: UserDefaults = .standard) {
        let keys = [AppLang.key, Prefs.appearanceKey, Prefs.remindersKey] + ReminderPlanner.Kind.allCases.map(\.key)
        for key in keys { defaults.removeObject(forKey: key) }
    }
}

/// Betrag aus einem Textfeld: „49,95“, „1.299,00“, „1299.00“. Gilt sofort beim Tippen, nicht erst beim Verlassen des Felds.
enum MoneyInput {
    static func value(_ text: String) -> Double? {
        var t = text.filter { "0123456789.,".contains($0) }
        guard !t.isEmpty else { return nil }
        let dot = t.lastIndex(of: "."), comma = t.lastIndex(of: ",")
        if let dot, let comma {
            t = dot > comma ? t.replacingOccurrences(of: ",", with: "") : t.replacingOccurrences(of: ".", with: "").replacingOccurrences(of: ",", with: ".")
        } else if comma != nil {
            t = t.replacingOccurrences(of: ",", with: ".")
        } else if dot != nil, t.split(separator: ".").last?.count == 3 {
            t = t.replacingOccurrences(of: ".", with: "")
        }
        guard let v = Double(t), v >= 0, v < 1_000_000 else { return nil }
        return v
    }

    /// Platzhalter „0,00“ in der Schreibweise der Sprache.
    static var zero: String { 0.0.formatted(.number.precision(.fractionLength(2)).locale(AppLang.locale)) }

    /// Betrag zum Bearbeiten, leer bei null.
    static func text(_ value: Double) -> String {
        value > 0 ? value.formatted(.number.precision(.fractionLength(2)).grouping(.never).locale(AppLang.locale)) : ""
    }
}

/// „Die Lochlinie zählt“: ein Loch je Tag einer Frist, gefüllt sind die Tage, die noch bleiben.
struct DayHoles: Equatable {
    let total: Int
    let left: Int
    /// Mehr Löcher sind nicht mehr zu zählen, dann bleibt die Lochlinie neutral.
    static let most = 14

    /// `nil`, wenn Anfang oder Ende unbekannt, die Frist vorbei oder zu lang zum Zählen ist. Am letzten Tag bleibt ein Loch.
    static func make(start: Date?, deadline: Date?, now: Date = .now) -> DayHoles? {
        guard let start, let deadline else { return nil }
        let left = Ledger.daysUntil(deadline, from: now)
        guard left >= 0 else { return nil }
        let total = max(1, left, Ledger.daysUntil(deadline, from: start))
        return total <= most ? DayHoles(total: total, left: max(1, left)) : nil
    }
}

/// Rechnungen für den Rücksende-Wächter und die Liste, ohne Ansicht (testbar).
enum Ledger {
    /// Summe „noch offen“ über alle Rücksendungen.
    static func openSum(_ cases: [ReturnCase]) -> Double {
        cases.reduce(0) { $0 + $1.openAmount }
    }

    /// Noch zurückzuschicken (nicht abgeschickt) und Erstattung ausstehend (abgeschickt, Geld nicht da) – getrennt (Astra Runde 1, Punkt 5).
    static func toSendSum(_ cases: [ReturnCase]) -> Double {
        cases.filter { $0.phase == .toSend }.reduce(0) { $0 + $1.amount }
    }

    static func refundPendingSum(_ cases: [ReturnCase]) -> Double {
        cases.filter { $0.phase == .waitingRefund }.reduce(0) { $0 + $1.amount }
    }

    /// Nächste Handlung je Rücksendung.
    enum NextStep: Equatable {
        case sendBy(Date), sendLate(Date), checkRefund(Date), refundLate, setDeadline, none
    }

    static func nextStep(_ r: ReturnCase, now: Date = .now) -> NextStep {
        switch r.phase {
        case .toSend:
            guard let by = r.returnBy else { return .setDeadline }
            return daysUntil(by, from: now) < 0 ? .sendLate(by) : .sendBy(by)
        case .waitingRefund:
            guard let by = r.refundBy else { return .none }
            return daysUntil(by, from: now) < 0 ? .refundLate : .checkRefund(by)
        case .done:
            return .none
        }
    }

    /// Spätester Erstattungstag, wenn der Händler nichts angibt: 14 Tage nach Absenden (Widerrufsrecht, § 357 Abs. 1 BGB:
    /// 14 Tage nach Zugang des Widerrufs; das Absenden ist ein vorsichtiger Näherungswert).
    static func defaultRefundBy(sentAt: Date, calendar: Calendar = .current) -> Date {
        calendar.date(byAdding: .day, value: 14, to: calendar.startOfDay(for: sentAt)) ?? sentAt
    }

    /// Ganze Tage bis zu einem Datum (heute = 0, gestern = -1).
    static func daysUntil(_ date: Date, from now: Date = .now, calendar: Calendar = .current) -> Int {
        calendar.dateComponents([.day], from: calendar.startOfDay(for: now), to: calendar.startOfDay(for: date)).day ?? 0
    }

    /// Gruppen der Startseite.
    enum Group: String, CaseIterable, Sendable {
        case overdue, today, pickup, onTheWay, problem
    }

    static func group(of s: Shipment, now: Date = .now, calendar: Calendar = .current) -> Group {
        if s.status.isException { return .problem }
        if s.needsPickup { return .pickup }
        // Heute als „In Zustellung“ eingetragen: Es kommt heute, auch wenn der alte Termin gestern war.
        if s.status == .outForDelivery, let last = s.events.last(where: { $0.status == .outForDelivery }) {
            if daysUntil(last.date, from: now, calendar: calendar) == 0 { return .today }
            // Älterer Eintrag: Ein neuer Termin (heute oder später) geht vor, sonst ist das Paket überfällig.
            guard let e = s.expectedDate, daysUntil(e, from: now, calendar: calendar) >= 0 else { return .overdue }
        }
        // Ein verstrichener Termin zählt nicht als heute: Der Nutzer soll den Stand nachsehen.
        if let e = s.expectedDate {
            let days = daysUntil(e, from: now, calendar: calendar)
            if days < 0 { return .overdue }
            if days == 0 { return .today }
        }
        return .onTheWay
    }

    /// Ohne Plus: so viele offene Sendungen gleichzeitig (SOLL.md 9).
    static let freeOpenShipments = 5

    static func canAdd(openCount: Int, hasAccess: Bool) -> Bool {
        hasAccess || openCount < freeOpenShipments
    }

    /// Ohne Plus: so viele offene Rücksendungen gleichzeitig.
    static let freeOpenReturns = 2

    static func canAddReturn(openCount: Int, hasAccess: Bool) -> Bool {
        hasAccess || openCount < freeOpenReturns
    }
}
