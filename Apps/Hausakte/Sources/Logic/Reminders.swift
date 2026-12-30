import Foundation
import UserNotifications
import LocalAuthentication
import PhotoCore

/// Zugriff auf die Mitteilungen des iPhones (in Tests durch eine Attrappe ersetzt).
protocol ReminderCenter: Sendable {
    func isAuthorized() async -> Bool
    func requestPermission() async -> Bool
    func pendingIDs() async -> [String]
    func remove(_ ids: [String])
    /// Schon zugestellte Mitteilungen, die noch in der Mitteilungszentrale und auf dem Sperrbildschirm stehen.
    func delivered() async -> [DeliveredReminder]
    func removeDelivered(_ ids: [String])
    func schedule(_ plan: ReminderPlanner.Plan) async
}

struct DeliveredReminder: Equatable, Sendable {
    let id: String
    let title: String
    /// Frist, von der sie spricht (`ReminderPlanner.about`); `nil` bei Mitteilungen früherer Fassungen.
    let about: String?
}

struct SystemReminderCenter: ReminderCenter {
    func isAuthorized() async -> Bool { await Reminders.isAuthorized() }
    func requestPermission() async -> Bool {
        // Beispiel-Akte (nur Testbau): keine Systemfrage, sie läge auf jedem Bildschirmfoto.
        if AppClock.isDemo { return false }
        return await Reminders.requestPermission()
    }
    func pendingIDs() async -> [String] {
        await UNUserNotificationCenter.current().pendingNotificationRequests().map(\.identifier)
    }
    func remove(_ ids: [String]) { Reminders.cancel(ids) }
    func delivered() async -> [DeliveredReminder] {
        await UNUserNotificationCenter.current().deliveredNotifications().map { note in
            let content = note.request.content
            return DeliveredReminder(id: note.request.identifier, title: content.title, about: content.userInfo[Self.aboutKey] as? String)
        }
    }
    func removeDelivered(_ ids: [String]) {
        UNUserNotificationCenter.current().removeDeliveredNotifications(withIdentifiers: ids)
    }

    /// Wie `Reminders.scheduleOnce` im Kern, dazu die Frist als Merkmal: Daran ist später zu erkennen, ob die zugestellte Mitteilung noch stimmt.
    func schedule(_ plan: ReminderPlanner.Plan) async {
        guard plan.date > Date() else { return }
        let content = UNMutableNotificationContent()
        content.title = plan.title
        content.body = plan.body
        content.sound = .default
        content.userInfo = [Self.aboutKey: plan.about]
        // Kalender ausdrücklich mitgeben: Jahr und Monat dürfen nie in einem anderen Kalender gelesen werden.
        var parts = DateScan.calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: plan.date)
        parts.calendar = DateScan.calendar
        let trigger = UNCalendarNotificationTrigger(dateMatching: parts, repeats: false)
        try? await UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: plan.id, content: content, trigger: trigger))
    }

    private static let aboutKey = "frist"
}

/// Ob Erinnerungen gerade wirklich kommen. Nur bei `on` dürfen Anzeigen ein Erinnerungsdatum nennen.
enum ReminderStatus {
    case on
    /// Schalter unter „Ich“ ist aus.
    case off
    /// Mitteilungen wurden noch nicht erlaubt.
    case notAsked
    /// Mitteilungen sind in den iPhone-Einstellungen aus.
    case denied

    static func current(defaults: UserDefaults = .standard) async -> ReminderStatus {
        #if DEBUG
        // Nur für Bildschirmfotos der CI (der Simulator kann Mitteilungen nicht ohne Tippen erlauben).
        if defaults.bool(forKey: "shotReminders") { return .on }
        #endif
        return resolve(isWanted: ReminderPlanner.isWanted(defaults), promise: await Reminders.promise())
    }

    static func resolve(isWanted: Bool, promise: Reminders.Promise) -> ReminderStatus {
        guard isWanted else { return .off }
        switch promise {
        case .sure: return .on
        case .ifAllowed: return .notAsked
        case .none: return .denied
        }
    }
}

/// Lokale Erinnerungen an Fristen (SOLL.md P6). Alles bleibt auf dem iPhone, kein Server.
enum ReminderPlanner {
    static let prefix = "akte."
    /// iOS hält höchstens 64 geplante Mitteilungen je App; die nächsten 60 reichen.
    static let limit = 60
    /// Schon geplante Erinnerungen (Papier + Frist + Vorlauf → Zeitpunkt), damit eine nachgeholte nur einmal kommt.
    static let ledgerKey = "akte.reminded"

    struct Plan: Equatable, Sendable {
        let id: String
        let key: String
        let about: String
        let date: Date
        let title: String
        let body: String
    }

    /// Schalter „Erinnerungen an Fristen“ unter „Ich“ (Standard: an).
    static func isWanted(_ defaults: UserDefaults = .standard) -> Bool {
        defaults.object(forKey: Prefs.remindersKey) as? Bool ?? true
    }

    /// So viele Erinnerungen kommen wirklich (0, solange sie aus oder nicht erlaubt sind).
    static func activeCount(docs: [Doc], status: ReminderStatus, now: Date = AppClock.now, ledger: [String: Date] = [:]) -> Int {
        status == .on ? plans(docs: docs, now: now, ledger: ledger).count : 0
    }

    static func key(_ docID: UUID, _ d: Deadline) -> String {
        "\(docID.uuidString)|\(DayCode.string(d.date))|\(d.leadDays)"
    }

    /// Art und Tag der Frist, unabhängig von Sprache und Vorlauf.
    static func about(_ d: Deadline) -> String { d.kind.rawValue + "|" + DayCode.string(d.date) }

    /// Stimmt eine zugestellte Mitteilung nicht mehr? Papier gelöscht, Frist entfernt oder erledigt, Titel, Art oder Datum geändert.
    /// Wird der Text des Papiers gerade erst (wieder) gelesen, ist das noch offen: Dann bleibt sie stehen.
    static func isOutdated(_ note: DeliveredReminder, docs: [Doc]) -> Bool {
        guard let doc = docs.first(where: { prefix + $0.id.uuidString == note.id }) else { return true }
        guard let d = doc.deadline else { return !doc.awaitsDeadline }
        if d.isDone || note.title != doc.title { return true }
        return note.about.map { $0 != about(d) } ?? false
    }

    static func ledger(_ defaults: UserDefaults = .standard) -> [String: Date] {
        defaults.dictionary(forKey: ledgerKey) as? [String: Date] ?? [:]
    }

    /// Wann wirklich erinnert wird: am gewünschten Tag um 9 Uhr. Ist der schon vorbei, am nächsten Tag um 9 Uhr
    /// (einmal, spätestens am Tag der Frist). `nil` = dafür ist es zu spät oder es wurde schon erinnert.
    static func date(for d: Deadline, docID: UUID, now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar,
                     ledger: [String: Date] = [:]) -> Date? {
        guard d.remind, !d.isDone else { return nil }
        let wanted = d.reminderDate(calendar: calendar)
        if wanted > now { return wanted }
        if let planned = ledger[key(docID, d)] { return planned > now ? planned : nil }
        let last = calendar.startOfDay(for: d.date)
        let tomorrow = calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: now)) ?? now
        // Frist ist schon heute: höchstens noch heute um 9 Uhr.
        let day = min(tomorrow, last)
        guard let at = calendar.date(bySettingHour: 9, minute: 0, second: 0, of: day), at > now else { return nil }
        return at
    }

    /// Unklar gelesene Daten werden trotzdem erinnert (eine stumme App wäre bei einer echten Frist schlimmer), aber nie als
    /// sicher ausgegeben.
    static func body(for d: Deadline) -> String {
        T(d.certainty == .likely ? "remind.body.check" : "remind.body", d.kind.label, d.date.numeric)
    }

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar).
    static func plans(docs: [Doc], now: Date = AppClock.now, calendar: Calendar = TextLanguage.calendar, ledger: [String: Date] = [:]) -> [Plan] {
        docs.compactMap { doc -> Plan? in
            guard let d = doc.deadline, let at = date(for: d, docID: doc.id, now: now, calendar: calendar, ledger: ledger)
            else { return nil }
            return Plan(id: prefix + doc.id.uuidString, key: key(doc.id, d), about: about(d), date: at, title: doc.title,
                        body: body(for: d))
        }
        .sorted { $0.date < $1.date }
        .prefix(limit)
        .map { $0 }
    }

    /// Läufe nacheinander, damit ein älterer Stand nie nach einem neueren plant.
    @MainActor private static var last: Task<Void, Never>?

    /// Alle Erinnerungen der Akte neu planen (nach jeder Änderung und bei der Rückkehr in die App). Ohne Erlaubnis passiert
    /// nichts. Ist das Verzeichnis gerade unlesbar, bleibt Geplantes stehen: Die leere Liste heißt nicht „keine Fristen“.
    @MainActor
    static func refresh(store: DocStore, center: ReminderCenter = SystemReminderCenter(), defaults: UserDefaults = .standard) async {
        guard !store.isUnreadable || !isWanted(defaults) else { return }
        await refresh(docs: store.docs, center: center, defaults: defaults, keepLedger: store.isUnreadable)
    }

    @MainActor
    private static func refresh(docs: [Doc], center: ReminderCenter = SystemReminderCenter(), defaults: UserDefaults = .standard,
                                keepLedger: Bool = false) async {
        await inOrder { await run(docs: docs, center: center, defaults: defaults, keepLedger: keepLedger) }
    }

    @MainActor
    private static func inOrder(_ work: @escaping @MainActor () async -> Void) async {
        let before = last
        let task = Task { @MainActor in
            await before?.value
            await work()
        }
        last = task
        await task.value
    }

    /// „Alle Daten löschen“: nichts Geplantes, nichts Zugestelltes und kein Merkzettel bleibt. Mitteilungen anderer Herkunft bleiben.
    @MainActor
    static func forgetAll(center: ReminderCenter = SystemReminderCenter(), defaults: UserDefaults = .standard) async {
        await inOrder {
            center.remove(await center.pendingIDs().filter { $0.hasPrefix(prefix) })
            center.removeDelivered(await center.delivered().map(\.id).filter { $0.hasPrefix(prefix) })
            defaults.removeObject(forKey: ledgerKey)
        }
    }

    @MainActor
    private static func run(docs: [Doc], center: ReminderCenter, defaults: UserDefaults, keepLedger: Bool) async {
        center.remove(await center.pendingIDs().filter { $0.hasPrefix(prefix) })
        guard !keepLedger else { return }
        // Zugestellte liegen auch auf dem Sperrbildschirm: Was nicht mehr stimmt, verschwindet dort.
        let outdated = await center.delivered().filter { $0.id.hasPrefix(prefix) && isOutdated($0, docs: docs) }
        if !outdated.isEmpty { center.removeDelivered(outdated.map(\.id)) }
        let now = AppClock.now
        // Schon Erinnertes merken, noch Geplantes neu eintragen, Gelöschtes vergessen.
        let live = Set(docs.compactMap { doc in doc.deadline.map { key(doc.id, $0) } })
        // Nach „Neu aufbauen“ fehlt die Frist, bis der Text wieder gelesen ist; bis dahin gilt sie nicht als gelöscht.
        let reading = Set(docs.filter(\.awaitsDeadline).map(\.id.uuidString))
        let known = ledger(defaults).filter { live.contains($0.key) || reading.contains(String($0.key.prefix(36))) }
        var next = known.filter { $0.value <= now }
        if isWanted(defaults), await center.isAuthorized() {
            for plan in plans(docs: docs, now: now, ledger: known) {
                await center.schedule(plan)
                next[plan.key] = plan.date
            }
        }
        if next.isEmpty { defaults.removeObject(forKey: ledgerKey) } else { defaults.set(next, forKey: ledgerKey) }
    }

    /// Um Erlaubnis bitten und danach sofort planen: Die erste Erinnerung soll nicht erst beim nächsten Start entstehen.
    @MainActor
    static func askAndPlan(store: DocStore, center: ReminderCenter = SystemReminderCenter(),
                           defaults: UserDefaults = .standard) async {
        // Wer Erinnerungen unter „Ich“ ausgeschaltet hat, wird nicht gefragt.
        if isWanted(defaults) { _ = await center.requestPermission() }
        await refresh(store: store, center: center, defaults: defaults)
    }
}

extension ReminderPlanner {
    /// Der eine Schritt, damit Erinnerungen wirklich kommen: Schalter an, um Erlaubnis bitten oder in die iPhone-Einstellungen.
    /// Zurück kommt der Stand danach; Schalter in der App zeigen nur ihn.
    @MainActor
    static func enable(_ status: ReminderStatus, store: DocStore, center: ReminderCenter = SystemReminderCenter(),
                       defaults: UserDefaults = .standard, openSettings: () -> Void) async -> ReminderStatus {
        defaults.set(true, forKey: Prefs.remindersKey)
        if status == .denied { openSettings() } else { await askAndPlan(store: store, center: center, defaults: defaults) }
        return await ReminderStatus.current(defaults: defaults)
    }
}

/// Zeile zur Erinnerung einer Frist: der Tag, an dem wirklich erinnert wird, sonst ehrlich „Keine Erinnerung“ oder „zu spät“.
/// Ohne Erlaubnis oder bei ausgeschaltetem Schalter nennt sie nie ein Datum.
func reminderText(_ d: Deadline, docID: UUID, status: ReminderStatus) -> String {
    guard status == .on, d.remind else { return T("remind.off") }
    let ledger = ReminderPlanner.ledger()
    if let at = ReminderPlanner.date(for: d, docID: docID, ledger: ledger) { return T("remind.on", at.plainDay()) }
    if let sent = ledger[ReminderPlanner.key(docID, d)] { return T("remind.on", sent.plainDay()) }
    return T("remind.tooLate")
}

/// Sperre mit Face ID (SOLL.md P8). Fällt auf den iPhone-Code zurück, wenn Face ID nicht geht.
enum AppLock {
    /// So öffnet dieses iPhone die Akte; danach heißt der Knopf auf dem Sperrbild.
    enum Method { case faceID, touchID, code }

    static var method: Method {
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else { return .code }
        switch context.biometryType {
        case .faceID: return .faceID
        case .touchID: return .touchID
        default: return .code
        }
    }

    static var isAvailable: Bool {
        LAContext().canEvaluatePolicy(.deviceOwnerAuthentication, error: nil)
    }

    static func unlock() async -> Bool {
        let context = LAContext()
        guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: nil) else { return true }
        return (try? await context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: T("lock.reason"))) ?? false
    }
}
