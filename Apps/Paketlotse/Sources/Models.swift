import Foundation
import PhotoCore
import SwiftData
import PhotoCoreShared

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
}

/// Was im Blatt „Angaben ändern“ steht.
struct Abholangaben: Equatable {
    var code: String
    var ort: PickupPlace
    var adresse: String
    var frist: Date?

    init(_ s: Shipment) {
        code = s.pickupCode
        ort = s.pickupPlace
        adresse = s.pickupAddress
        frist = s.pickupDeadline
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

    var isOpen: Bool { !archived && status != .delivered }
    var needsPickup: Bool { isOpen && (status == .pickupReady || !pickupCode.isEmpty) }

    var hasName: Bool { !title.trimmingCharacters(in: .whitespaces).isEmpty }

    /// Anzeigename: eigener Name, sonst Dienst + letzte Ziffern.
    var displayTitle: String {
        hasName ? title.trimmingCharacters(in: .whitespaces) : "\(carrier.displayName) ···\(number.suffix(4))"
    }

    /// Der letzte Eintrag vor „Zugestellt“. Dorthin führt „Wiederherstellen“. `nil`, wenn es keinen gibt.
    var letzterVorZustellung: TrackEvent? { events.last { $0.status != .delivered } }

    /// Alles, was „Zugestellt“ ändert, damit „Rückgängig“ genau den Stand von vorher herstellt.
    struct Snapshot {
        let statusRaw: String
        let archived: Bool
        let eventsData: Data
    }

    var snapshot: Snapshot { Snapshot(statusRaw: statusRaw, archived: archived, eventsData: eventsData) }

    func restore(_ s: Snapshot) {
        statusRaw = s.statusRaw
        archived = s.archived
        eventsData = s.eventsData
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

}

extension Ledger {
    /// „Alle Daten löschen“: einzeln, damit offene Listen jede Löschung mitbekommen.
    /// `false`: Es ließ sich nicht löschen, alles steht noch da.
    @MainActor
    @discardableResult
    static func deleteAll(in context: ModelContext, durch schreiben: ((ModelContext) throws -> Void)? = nil) -> Bool {
        // Auch wenn sich die Liste nicht lesen lässt, ist nichts gelöscht.
        context.sichern(durch: { context in
            for s in try context.fetch(FetchDescriptor<Shipment>()) { context.delete(s) }
            for r in try context.fetch(FetchDescriptor<ReturnCase>()) { context.delete(r) }
            if let schreiben { try schreiben(context) } else { try context.save() }
        })
    }

    /// Aus Mail, Shop oder Safari geteilte Nummern in die Liste übernehmen. Was schon offen in der Liste steht, kommt nicht doppelt;
    /// was über die Gratis-Plätze hinausgeht, bleibt liegen, bis wieder einer frei ist. Gibt die neuen Sendungen zurück.
    @MainActor
    @discardableResult
    static func uebernimmGeteiltes(in context: ModelContext, plus: Bool, store: SharedSnapshot = Eingang.store) -> [Shipment] {
        let wartend = Eingang.lesen(store)
        guard !wartend.isEmpty, let alle = try? context.fetch(FetchDescriptor<Shipment>()) else { return [] }
        var offen = alle.filter(\.isOpen), neue: [Shipment] = [], erledigt: Set<UUID> = []
        for eintrag in wartend {
            if offen.contains(where: { $0.number == Carriers.normalize(eintrag.number) }) {
                erledigt.insert(eintrag.id)
            } else if canAdd(openCount: offen.count, hasAccess: plus) {
                let s = Shipment(number: eintrag.number, carrierID: eintrag.carrierID, createdAt: eintrag.date)
                context.insert(s)
                offen.append(s)
                neue.append(s)
                erledigt.insert(eintrag.id)
            }
        }
        // Nicht gesichert: Die Nummern bleiben in der Ablage und kommen beim nächsten Öffnen.
        guard context.sichern() else { return [] }
        if !erledigt.isEmpty { Eingang.entfernen(erledigt, store) }
        return neue
    }

    /// Steht diese Nummer schon offen in der Liste? Dann käme jedes „heute“ und jede Erinnerung doppelt.
    static func schonOffen(_ nummer: String, in alle: [Shipment]) -> Shipment? {
        let n = Carriers.normalize(nummer)
        return n.isEmpty ? nil : alle.first { $0.isOpen && $0.number == n }
    }

    /// Freie Gratis-Plätze für „Teilen“; `nil` mit Plus.
    static func freiePlaetze(offen: Int, plus: Bool) -> Int? { plus ? nil : max(0, freeOpenShipments - offen) }

    /// Frühere Fassungen setzten ungefragt „in sieben Tagen“ als Abholfrist, im selben Augenblick wie „Liegt zur Abholung“.
    /// Genau diese angenommenen Fristen werden einmal entfernt; von Hand eingetragene Tage bleiben stehen.
    @MainActor
    static func dropAssumedDeadlines(in context: ModelContext, defaults: UserDefaults = .standard, calendar: Calendar = TextLanguage.calendar) {
        guard !defaults.bool(forKey: Prefs.deadlinesCheckedKey) else { return }
        for s in (try? context.fetch(FetchDescriptor<Shipment>())) ?? [] where isAssumed(s, calendar: calendar) { s.pickupDeadline = nil }
        guard context.sichern(meldet: false) else { return }
        defaults.set(true, forKey: Prefs.deadlinesCheckedKey)
    }

    static func isAssumed(_ s: Shipment, calendar: Calendar = TextLanguage.calendar) -> Bool {
        guard let deadline = s.pickupDeadline else { return false }
        return s.events.contains { event in
            guard event.status == .pickupReady, let guess = calendar.date(byAdding: .day, value: 7, to: event.date) else { return false }
            return abs(guess.timeIntervalSince(deadline)) < 10
        }
    }

    /// Dazu die Einstellungen: Sprache, Aussehen und alle Erinnerungs-Schalter wie am ersten Tag.
    static func resetSettings(_ defaults: UserDefaults = .standard) {
        for key in Prefs.vomNutzer { defaults.removeObject(forKey: key) }
        // Nur in Testversionen gesetzt.
        defaults.removeObject(forKey: LookVariant.storageKey)
    }

    /// Satz unter „Aktive Sendungen“: Nach dem Ende von Plus können mehr offen sein als gratis; eine Ankunft macht dann noch keinen Platz frei.
    static func platzSatz(offen: Int) -> String {
        offen > freeOpenShipments ? T("me.plan.over", freeOpenShipments) : T("me.plan.free")
    }

    /// Leere Abholseite: Ist nichts unterwegs, gibt es nichts auszuwählen, dann führen Satz und Knopf zum Hinzufügen.
    static func abholLeer(unterwegs: Bool) -> (satz: String, knopf: String) {
        unterwegs ? (T("pickup.empty.text"), T("pickup.choose")) : (T("pickup.empty.none"), T("add.title"))
    }
}

/// Betrag aus einem Textfeld: „49,95“, „1.299,00“, „1299.00“, „1’299.50“. Gilt sofort beim Tippen, nicht erst beim Verlassen des Felds.
enum MoneyInput {
    /// Ein leeres Feld ist in Ordnung (kein Betrag). Alles andere muss sich lesen lassen, sonst lässt es sich nicht speichern.
    static func lesbar(_ text: String) -> Bool {
        text.allSatisfy(\.isWhitespace) || value(text) != nil
    }

    /// `nil`, wenn das Feld leer ist oder nicht eindeutig ein Betrag darin steht.
    static func value(_ text: String) -> Double? {
        let ohneWaehrung = text.replacingOccurrences(of: "EUR", with: "", options: .caseInsensitive).replacingOccurrences(of: "€", with: "")
        // Schmale und feste Leerzeichen (Frankreich, Polen, Österreich) und Hochkommas (Schweiz) trennen Tausender.
        var t = String(ohneWaehrung.trimmingCharacters(in: .whitespacesAndNewlines).map { (z: Character) -> Character in
            z.isWhitespace || z == "'" || z == "’" || z == "´" ? " " : z
        })
        // „49,-“ und „49.–“ auf Preisschildern: keine Cent.
        for ende in [",-", ",–", ".-", ".–"] where t.hasSuffix(ende) { t = String(t.dropLast(ende.count)) }
        guard !t.isEmpty, t.allSatisfy({ "0123456789., ".contains($0) }) else { return nil }

        var ganz = t, bruch = ""
        if let stelle = dezimalstelle(t) {
            ganz = String(t[..<stelle])
            bruch = String(t[t.index(after: stelle)...])
        }
        guard bruch.count <= 2, bruch.allSatisfy(\.isNumber), let ziffern = ohneTausender(ganz), !(ziffern + bruch).isEmpty else { return nil }
        guard let v = Double("0" + ziffern + "." + bruch + "0"), v < 1_000_000 else { return nil }
        return v
    }

    /// Wo die Nachkommastellen beginnen. Kommen Punkt und Komma vor, ist es das letzte Zeichen; steht nur eines da, zählt es bei genau
    /// drei Ziffern dahinter als Tausender („1.299“, „1,299“), außer nach einer Null. Mehr als zwei Nachkommastellen sind kein Betrag
    /// („0,125“, „1.29900“): Da fehlt ein Komma, und das soll niemand raten.
    private static func dezimalstelle(_ t: String) -> String.Index? {
        guard let letztes = t.lastIndex(where: { $0 == "." || $0 == "," }) else { return nil }
        let gleiche = t.filter { $0 == t[letztes] }.count
        let andere = t.filter { $0 == "." || $0 == "," }.count - gleiche
        if gleiche > 1 { return nil }
        if andere > 0 { return letztes }
        let davor = t[..<letztes], danach = t[t.index(after: letztes)...]
        let tausender = danach.count == 3 && (1...3).contains(davor.count) && !davor.hasPrefix("0")
        return tausender ? nil : letztes
    }

    /// „1.299“ → „1299“. `nil`, wenn die Gruppen nicht stimmen („49,,95“, „1.2.3“).
    private static func ohneTausender(_ t: String) -> String? {
        guard let trenner = t.first(where: { !$0.isNumber }) else { return t }
        let gruppen = t.split(separator: trenner, omittingEmptySubsequences: false)
        guard gruppen.allSatisfy({ $0.allSatisfy(\.isNumber) }), (1...3).contains(gruppen[0].count),
              gruppen.dropFirst().allSatisfy({ $0.count == 3 }) else { return nil }
        return gruppen.joined()
    }

    /// Platzhalter „0,00“ in der Schreibweise der Sprache.
    static var zero: String { 0.0.formatted(.number.precision(.fractionLength(2)).locale(AppLang.numbers)) }

    /// Betrag zum Bearbeiten, leer bei null.
    static func text(_ value: Double, locale: Locale = AppLang.numbers) -> String {
        value > 0 ? value.formatted(.number.precision(.fractionLength(2)).grouping(.never).locale(locale)) : ""
    }
}

/// Rechnungen für den Rücksende-Wächter und die Liste, ohne Ansicht (testbar).
enum Ledger {
    /// Geld, das noch kommt: abgeschickt, aber nicht erstattet.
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
    static func defaultRefundBy(sentAt: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        noon(calendar.date(byAdding: .day, value: 14, to: noon(sentAt, calendar: calendar)) ?? sentAt, calendar: calendar)
    }

    /// Ist dieser Geldtag der gerechnete? Verglichen wird der Tag, mit Luft für eine Reise in eine andere Zeitzone.
    static func geschaetzt(_ refundBy: Date, sentAt: Date) -> Bool {
        abs(refundBy.timeIntervalSince(defaultRefundBy(sentAt: sentAt))) < 20 * 3600
    }

    /// Geldtag nach einem neuen Absendetag: Eine Schätzung rechnet mit, ein selbst eingetragener Tag bleibt.
    static func refundBy(bisher: Date, alterVersand: Date, neuerVersand: Date) -> Date {
        geschaetzt(bisher, sentAt: alterVersand) ? defaultRefundBy(sentAt: neuerVersand) : bisher
    }

    /// Ganze Tage bis zu einem Datum (heute = 0, gestern = -1). Gezählt von Mittag zu Mittag: In manchen Ländern beginnt der Tag
    /// der Zeitumstellung erst um 1 Uhr, von Tagesbeginn zu Tagesbeginn fehlte dort ein Tag.
    static func daysUntil(_ date: Date, from now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Int {
        calendar.dateComponents([.day], from: noon(now, calendar: calendar), to: noon(date, calendar: calendar)).day ?? 0
    }

    /// Ein vom Nutzer gewählter Tag, immer mittags: So bleibt es auf Reisen derselbe Tag. Ausnahme: In Mitteleuropa eingetragen, rückt er
    /// in Neuseeland, Samoa und Tonga (im Winter 12 oder mehr Stunden voraus) auf den Folgetag; zu Hause stimmt er wieder.
    static func noon(_ date: Date, calendar: Calendar = TextLanguage.calendar) -> Date {
        calendar.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date
    }

    /// Gruppen der Startseite.
    enum Group: String, CaseIterable, Sendable {
        case overdue, today, pickup, onTheWay, problem
    }

    static func group(of s: Shipment, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Group {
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
