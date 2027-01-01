import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct RestituApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""
    /// Stand des Kerns (0 = Fragebogen, 2 = App). Restitu zeigt statt des Kern-Fragebogens eine eigene Begrüßung
    /// und geht danach direkt in die App.
    @AppStorage("core.stage") private var coreStage = 0

    init() { UNUserNotificationCenter.current().delegate = OpenAppReminders.shared }

    var body: some Scene {
        WindowGroup {
            // Kern-Texte (Bezahlseite, Abo, Löschen) folgen derselben Sprachwahl wie die App; vor dem Zeichnen setzen.
            let _ = CoreTextsFormal.apply()
            Group {
                if coreStage == 0 {
                    WelcomeView { withAnimation(.easeInOut) { coreStage = 2 } }
                } else {
                    main
                }
            }
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            // Datumswähler zeigen wie alle Daten gregorianisch.
            .environment(\.calendar, TextLanguage.calendar)
            .id(language)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: [CaseFile.self])
    }

    /// Eigene Wurzel statt `CoreRoot`: Begrüßung und Bezahlseite sind eigene Seiten, Käufe laufen weiter über `core.purchases`.
    private var main: some View {
        RootView()
            .tint(Palette.accent)
            .fullScreenCover(isPresented: $core.isPaywallPresented) {
                RestituPlusView { core.isPaywallPresented = false }
                    .tint(Palette.accent)
                    .environment(core)
                    .environment(\.theme, AppRecipe.theme)
                    .environment(\.locale, AppLang.locale)
                    .environment(\.calendar, TextLanguage.calendar)
            }
    }
}

/// Ist die App gerade offen, zeigt iOS eine fällige Mitteilung nur, wenn die App es ausdrücklich will. Sonst ginge die Erinnerung verloren.
final class OpenAppReminders: NSObject, UNUserNotificationCenterDelegate {
    /// Die Mitteilungszentrale hält ihren Delegaten nicht fest.
    static let shared = OpenAppReminders()

    func userNotificationCenter(_ center: UNUserNotificationCenter, willPresent notification: UNNotification,
                                withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void) {
        completionHandler([.banner, .list, .sound])
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let focusKey = "restitu.focus"
    static let remindersKey = "restitu.reminders"
    static let appearanceKey = "restitu.appearance"

    /// Eigene Einstellungen auf den Anfang („Alle Daten löschen“).
    static func reset(_ defaults: UserDefaults = .standard) {
        for key in [focusKey, remindersKey, appearanceKey, AppLang.key, ClaimMemory.key, LookVariant.storageKey] { defaults.removeObject(forKey: key) }
    }
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case deadlines, check, proceedings, files, me }
    var tab: Tab = .deadlines
    var openCase: CaseFile?
    /// Die Eingabe von „Prüfen“ liegt hier, nicht in der Seite: Ein Wechsel des Reiters verwirft sie sonst still.
    var check = CheckInput()
    var checkDone = false
    private var parked: [TransportMode: CheckInput] = [:]

    /// Jedes Verkehrsmittel behält seine eigene Eingabe, Flughäfen wandern nie in die Zugfahrt.
    func selectCheckMode(_ mode: TransportMode) {
        guard mode != check.mode else { return }
        parked[check.mode] = check
        var next = parked[mode] ?? CheckInput()
        next.mode = mode
        check = next
        checkDone = false
    }
}

/// Nach „Als gesendet“ (Sammelklagen-P3): beim ersten Mal die iOS-Abfrage für Mitteilungen zeigen, dann die Erinnerung planen.
enum SentFlow {
    static var remindersOn: Bool { UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true }

    /// Gibt `true` zurück, wenn Mitteilungen abgelehnt sind (dann zeigt die Akte einen kurzen Hinweis).
    @MainActor
    static func afterSent(cases: [CaseFile]) async -> Bool {
        guard remindersOn else { return false }
        if await Reminders.promise() == .ifAllowed { await Reminders.requestPermission() }
        await ReminderPlanner.refresh(cases: cases)
        return await Reminders.promise() == .none
    }

    /// Erinnerungen sind eingeschaltet, Mitteilungen aber in iOS abgelehnt.
    static func remindersBlocked() async -> Bool {
        guard remindersOn else { return false }
        return await Reminders.promise() == .none
    }
}

/// Lokale Erinnerungen an Fristen (Brief, Erinnerung, Anmeldung zur Klage, Verjährung). Alles bleibt auf dem iPhone.
enum ReminderPlanner {
    static let prefix = "restitu."
    /// Läuft gerade ein älterer Durchgang, hört er auf, sobald ein neuer beginnt oder alles gelöscht wird.
    @MainActor private static var run = 0

    @MainActor
    static func refresh(cases: [CaseFile]) async {
        run += 1
        let mine = run
        let catalog = CatalogStore.shared
        let wanted = plans(cases: cases, deadlines: catalog.registrationDeadlines) + watchPlans(catalog.proceedings, memory: catalog.memory, cases: cases)
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        guard mine == run else { return }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        // Schon gezeigte Mitteilungen, die sich erledigt haben (Geld ist da, Akte gelöscht, nächster Schritt), auch wegnehmen.
        let shown = await center.deliveredNotifications().map(\.request.identifier)
        guard mine == run else { return }
        center.removeDeliveredNotifications(withIdentifiers: settled(shown, plans: wanted))
        guard UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true else { return }
        guard await Reminders.isAuthorized() else { return }
        for plan in wanted where plan.date > .now {
            guard mine == run else { return }
            await Reminders.scheduleOnce(id: plan.id, at: plan.date, title: plan.title, body: plan.body)
        }
        // Während des letzten Eintragens gelöscht: auch diesen wieder entfernen.
        if mine != run, cancelled { await removeAll() }
    }

    /// Tag, an dem die App nach dieser Frist wirklich erinnert; nil, wenn sie es nicht tut. Derselbe Plan wie beim Eintragen.
    @MainActor
    static func willRemind(_ file: CaseFile) async -> Date? {
        // Nur für automatische Bildschirmfotos (`-shotRemind YES`): so, als wären Mitteilungen erlaubt.
        let isShot = UserDefaults.standard.bool(forKey: "shotRemind")
        guard SentFlow.remindersOn, let date = dueDay(file) else { return nil }
        if isShot { return date }
        return await Reminders.isAuthorized() ? date : nil
    }

    /// Geplanter Tag der Erinnerung zur laufenden Frist, wenn er noch kommt.
    static func dueDay(_ file: CaseFile, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> Date? {
        plans(cases: [file], calendar: calendar).first { $0.id == prefix + "due." + file.uuid.uuidString }.map(\.date).flatMap { $0 > now ? $0 : nil }
    }

    @MainActor private static var cancelled = false

    /// „Alle Daten löschen“: geplante und schon gezeigte Mitteilungen entfernen.
    @MainActor
    static func cancelAll() {
        run += 1
        cancelled = true
        Task {
            await removeAll()
            // Ein Eintrag, der gerade noch unterwegs war.
            try? await Task.sleep(for: .seconds(1))
            await removeAll()
            cancelled = false
        }
    }

    @MainActor
    private static func removeAll() async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier)
        center.removePendingNotificationRequests(withIdentifiers: own(pending))
        let shown = await center.deliveredNotifications().map(\.request.identifier)
        center.removeDeliveredNotifications(withIdentifiers: own(shown))
    }

    /// Nur Mitteilungen dieser App-Funktion, nicht die des Kerns (Ende des Gratis-Tests).
    static func own(_ ids: [String]) -> [String] { ids.filter { $0.hasPrefix(prefix) } }

    /// Gezeigte Mitteilungen, zu denen es keinen fälligen Plan mehr gibt.
    static func settled(_ shown: [String], plans: [Plan], now: Date = .now) -> [String] {
        let due = Set(plans.filter { $0.date <= now }.map(\.id))
        return own(shown).filter { !due.contains($0) }
    }

    struct Plan: Equatable {
        let id: String
        let date: Date
        let title: String
        let body: String
    }

    private static func time(_ day: Date, hour: Int, offset: Int, _ calendar: Calendar) -> Date {
        let d = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: day)) ?? day
        return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: d) ?? d
    }

    /// So lange nach dem letzten Abruf erinnert die App daran, wieder nachzusehen.
    static let watchDays = 28

    /// Vorgemerkte Klagen (freiwillig): am Morgen, nachdem die Liste die Anmeldung als offen nannte. Bis dahin vier Wochen nach dem
    /// letzten Abruf der Hinweis, „Sammelklagen“ zu öffnen, denn von allein lädt die App nichts. Wer schon angemeldet ist, braucht beides nicht.
    static func watchPlans(_ list: [Proceeding], memory: ClaimMemory, cases: [CaseFile], now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> [Plan] {
        list.compactMap { p -> Plan? in
            guard let watch = memory.watched[p.id], !cases.contains(where: { $0.proceedingID == p.id && $0.stage != .draft }) else { return nil }
            switch p.state(now: now) {
            case .open:
                guard let opened = watch.openedAt else { return nil }
                return Plan(id: prefix + "open." + p.id, date: time(opened, hour: 9, offset: 1, calendar), title: p.localTitle(), body: T("watch.open.body"))
            case .soon, .unknown:
                return Plan(id: prefix + "look." + p.id, date: time(watch.checkedAt, hour: 9, offset: watchDays, calendar), title: p.localTitle(), body: T("watch.look.body"))
            case .closed: return nil
            }
        }
    }

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar): am Morgen nach Fristende, sobald die Schlichtung offen steht,
    /// vor der Verjährung und 7 Tage und 1 Tag vor dem letzten Anmeldetag einer vorbereiteten Klage-Akte.
    static func plans(cases: [CaseFile], calendar: Calendar = TextLanguage.calendar, deadlines: [String: String] = [:]) -> [Plan] {
        func at(_ day: Date, hour: Int, offset: Int = 0) -> Date { time(day, hour: hour, offset: offset, calendar) }
        var out: [Plan] = []
        // Nach einer Absage läuft die Verjährung beim Flug weiter: Diese Erinnerung bleibt, bis die Akte erledigt oder gelöscht ist.
        for c in cases where c.isOpen || (c.kind == .flight && c.stage == .rejected) {
            let key = c.uuid.uuidString
            if c.kind == .proceeding {
                guard c.stage == .draft, let last = deadlines[c.proceedingID].flatMap({ DayKey.date($0, calendar: calendar) }) else { continue }
                for days in [7, 1] {
                    out.append(Plan(id: "\(prefix)reg\(days).\(key)", date: at(last, hour: 9, offset: -days), title: c.reference.isEmpty ? c.counterparty : c.reference,
                                    body: T("remind.register", last.shortDay)))
                }
                continue
            }
            // Ohne Anspruch gibt es nichts zu mahnen, nichts zu schlichten und nichts, was verjähren könnte.
            guard !c.hasNoClaim else { continue }
            if let d = c.activeDeadline {
                let second = c.stage == .waitingSecond
                // Nach der Erinnerung zählt der spätere Tag: Frist um UND Schlichtung möglich.
                let next = at(d, hour: 9, offset: 1)
                let from = second ? c.sentAt.map { at(Deadlines.conciliationEarliest(sent: $0, calendar: calendar), hour: 9) } : nil
                let day = max(next, from ?? next)
                // Derselbe Hauptschritt wie in der Akte und auf „Fristen“.
                let isOutdated = CaseFlow.overdueStep(c, now: day) == .letterAgain
                out.append(Plan(id: prefix + "due." + key, date: isOutdated ? next : day, title: c.title,
                                body: T(isOutdated ? "remind.outdated" : second ? "remind.second" : "remind.first")))
            }
            // Ein Brief hält die Verjährung nicht an: beim Flug für jede offene Akte. Bahn und Bus: Der Antrag wahrt die Frist.
            if let limit = c.limit(calendar: calendar), c.kind == .flight || c.stage == .draft {
                // Lag der Tag beim Anlegen oder Ändern schon zurück, am Morgen danach erinnern, solange die Frist noch läuft.
                let usual = at(limit.remindAt, hour: 10), known = c.changedAt ?? c.createdAt
                let day = usual > known ? usual : at(known, hour: 10, offset: 1)
                guard calendar.startOfDay(for: day) <= calendar.startOfDay(for: limit.date) else { continue }
                out.append(Plan(id: prefix + "lim." + key, date: day, title: c.title,
                                body: T("remind.limit.\(limit.kind.rawValue)", limit.date.longDay)))
            }
        }
        return out
    }
}
