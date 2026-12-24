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
    /// (Lauf 2 D1: der Kern-Fragebogen blieb auf dem Bildschirmfoto weiß) und geht danach direkt in die App.
    @AppStorage("core.stage") private var coreStage = 0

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
            .id(language)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: [CaseFile.self])
    }

    private var main: some View {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    if let focus = answers["focus"] { UserDefaults.standard.set(focus, forKey: Prefs.focusKey) }
                },
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
    }
}

/// Eigene Begrüßung (Lauf 5 D2): Wortmarke oben, Titel, ein Satz, darunter eine Beispielkarte („Lufthansa hat noch 4 Tage …“
/// mit Fristband), direkt darunter der fest stehende Knopf. Der Inhalt sitzt unten am Knopf (keine große Lücke) und scrollt
/// bei großer Schrift.
struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    Text("Restitu").font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.accent)
                        .accessibilityAddTraits(.isHeader)
                    Spacer(minLength: 32)
                    Text(T("q.welcome.title")).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                        .fixedSize(horizontal: false, vertical: true)
                    Text(T("q.welcome.sub")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 12)
                    exampleCard.padding(.top, 24)
                    Text(T("welcome.scope")).font(Typo.text(14, .regular, .footnote)).foregroundStyle(Palette.muted)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.top, 16)
                }
                .frame(maxWidth: .infinity, minHeight: geo.size.height - 8, alignment: .topLeading)
                .padding(.horizontal, 16)
                .padding(.top, 8)
            }
            .scrollBounceBehavior(.basedOnSize)
        }
        .safeAreaInset(edge: .bottom) {
            Button(action: onStart) {
                Text(T("welcome.start")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.onAccent)
                    .lineLimit(2).minimumScaleFactor(0.7).padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Palette.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("welcomeStart")
            .padding(16)
            .background(Palette.paper)
        }
        .background(Palette.paper.ignoresSafeArea())
        .statusBarShield(Palette.paper)
    }

    /// Beispiel, wie die App eine Frist zeigt (fester Beispielfall ohne echte Marke, keine echten Daten).
    private var exampleCard: some View {
        let now = Date.now
        let start = Calendar.current.date(byAdding: .day, value: -26, to: now) ?? now
        let end = Calendar.current.date(byAdding: .day, value: 4, to: now) ?? now
        return VStack(alignment: .leading, spacing: 16) {
            LeadSentence.text(party: T("welcome.example.party"), days: 4, amount: 400, overdue: false, size: 20)
                .fixedSize(horizontal: false, vertical: true)
            TurnLine(party: T("welcome.example.party"), yours: false)
            Fristband(total: Deadlines.firstDays, elapsed: Deadlines.firstDays - 4, start: start, end: end)
        }
        .padding(20)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Palette.paper, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Palette.line, lineWidth: 1))
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("welcomeExample")
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let focusKey = "restitu.focus"
    static let remindersKey = "restitu.reminders"
    static let appearanceKey = "restitu.appearance"

    /// Eigene Einstellungen auf den Anfang („Alle Daten löschen“).
    static func reset(_ defaults: UserDefaults = .standard) {
        for key in [focusKey, remindersKey, appearanceKey, AppLang.key] { defaults.removeObject(forKey: key) }
    }
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case deadlines, check, proceedings, files, me }
    var tab: Tab = .deadlines
    var openCase: CaseFile?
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
        let wanted = plans(cases: cases, deadlines: CatalogStore.shared.registrationDeadlines)
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        guard mine == run else { return }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true else { return }
        guard await Reminders.isAuthorized() else { return }
        for plan in wanted where plan.date > .now {
            guard mine == run else { return }
            await Reminders.scheduleOnce(id: plan.id, at: plan.date, title: plan.title, body: plan.body)
        }
        // Während des letzten Eintragens gelöscht: auch diesen wieder entfernen.
        if mine != run, cancelled { await removeAll() }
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

    struct Plan: Equatable {
        let id: String
        let date: Date
        let title: String
        let body: String
    }

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar): am Morgen nach Fristende, sobald die Schlichtung offen steht,
    /// vor der Verjährung und 7 Tage und 1 Tag vor dem letzten Anmeldetag einer vorbereiteten Klage-Akte.
    static func plans(cases: [CaseFile], calendar: Calendar = .current, deadlines: [String: String] = [:]) -> [Plan] {
        func at(_ day: Date, hour: Int, offset: Int = 0) -> Date {
            let d = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: day)) ?? day
            return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: d) ?? d
        }
        var out: [Plan] = []
        for c in cases where c.isOpen {
            let key = c.uuid.uuidString
            if c.kind == .proceeding {
                guard c.stage == .draft, let last = deadlines[c.proceedingID].flatMap({ DayKey.date($0, calendar: calendar) }) else { continue }
                for days in [7, 1] {
                    out.append(Plan(id: "\(prefix)reg\(days).\(key)", date: at(last, hour: 9, offset: -days), title: c.reference.isEmpty ? c.counterparty : c.reference,
                                    body: T("remind.register", last.shortDay)))
                }
                continue
            }
            if let d = c.activeDeadline {
                let second = c.stage == .waitingSecond
                // Nach der Erinnerung zählt der spätere Tag: Frist um UND Schlichtung möglich.
                let next = at(d, hour: 9, offset: 1)
                let from = second ? c.sentAt.map { at(Deadlines.conciliationEarliest(sent: $0, calendar: calendar), hour: 9) } : nil
                out.append(Plan(id: prefix + "due." + key, date: max(next, from ?? next), title: c.title,
                                body: T(second ? "remind.second" : "remind.first")))
            }
            // Ein Brief hält die Verjährung nicht an: beim Flug für jede offene Akte. Bahn und Bus: Der Antrag wahrt die Frist.
            if let limit = c.limit(calendar: calendar), c.kind == .flight || c.stage == .draft {
                out.append(Plan(id: prefix + "lim." + key, date: at(limit.remindAt, hour: 10), title: c.title,
                                body: T("remind.limit.\(limit.kind.rawValue)", limit.date.longDay)))
            }
        }
        return out
    }
}
