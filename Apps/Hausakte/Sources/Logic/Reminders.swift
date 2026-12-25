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
    func schedule(id: String, at date: Date, title: String, body: String) async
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
    func schedule(id: String, at date: Date, title: String, body: String) async {
        await Reminders.scheduleOnce(id: id, at: date, title: title, body: body)
    }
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

    struct Plan: Equatable {
        let id: String
        let key: String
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

    static func ledger(_ defaults: UserDefaults = .standard) -> [String: Date] {
        defaults.dictionary(forKey: ledgerKey) as? [String: Date] ?? [:]
    }

    /// Wann wirklich erinnert wird: am gewünschten Tag um 9 Uhr. Ist der schon vorbei, am nächsten Tag um 9 Uhr
    /// (einmal, spätestens am Tag der Frist). `nil` = dafür ist es zu spät oder es wurde schon erinnert.
    static func date(for d: Deadline, docID: UUID, now: Date = AppClock.now, calendar: Calendar = .current,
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

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar).
    static func plans(docs: [Doc], now: Date = AppClock.now, calendar: Calendar = .current, ledger: [String: Date] = [:]) -> [Plan] {
        docs.compactMap { doc -> Plan? in
            guard let d = doc.deadline, let at = date(for: d, docID: doc.id, now: now, calendar: calendar, ledger: ledger)
            else { return nil }
            return Plan(id: prefix + doc.id.uuidString, key: key(doc.id, d), date: at, title: doc.title,
                        body: T("remind.body", d.kind.label, d.date.numeric))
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
        let before = last
        let task = Task { @MainActor in
            await before?.value
            await run(docs: docs, center: center, defaults: defaults, keepLedger: keepLedger)
        }
        last = task
        await task.value
    }

    @MainActor
    private static func run(docs: [Doc], center: ReminderCenter, defaults: UserDefaults, keepLedger: Bool) async {
        center.remove(await center.pendingIDs().filter { $0.hasPrefix(prefix) })
        guard !keepLedger else { return }
        let now = AppClock.now
        // Schon Erinnertes merken, noch Geplantes neu eintragen, Gelöschtes vergessen.
        let live = Set(docs.compactMap { doc in doc.deadline.map { key(doc.id, $0) } })
        let known = ledger(defaults).filter { live.contains($0.key) }
        var next = known.filter { $0.value <= now }
        if isWanted(defaults), await center.isAuthorized() {
            for plan in plans(docs: docs, now: now, ledger: known) {
                await center.schedule(id: plan.id, at: plan.date, title: plan.title, body: plan.body)
                next[plan.key] = plan.date
            }
        }
        defaults.set(next, forKey: ledgerKey)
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
