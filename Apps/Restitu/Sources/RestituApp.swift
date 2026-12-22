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

/// Eigene Begrüßung (Lauf 2 D1): Zeichen 64 pt, Titel 34 pt semibold, ein Satz 17 pt grau, Pillenknopf 56 pt, Rand 16 pt.
struct WelcomeView: View {
    let onStart: () -> Void

    var body: some View {
        // Inhalt scrollt, der Knopf steht fest unten: auch bei sehr großer Schrift (iPhone SE) immer erreichbar.
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Image("Logo").resizable().scaledToFit()
                    .frame(width: 64, height: 64)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .accessibilityHidden(true)
                Text(T("q.welcome.title")).font(Typo.head(34, .largeTitle)).foregroundStyle(Palette.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 24)
                Text(T("q.welcome.sub")).font(Typo.text(17, .regular, .body)).foregroundStyle(Palette.muted)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 12)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 16)
            .padding(.top, 96)
            .padding(.bottom, 16)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            Button(action: onStart) {
                Text(T("welcome.start")).font(Typo.text(17, .semibold, .headline)).foregroundStyle(Palette.onAccent)
                    .lineLimit(2).minimumScaleFactor(0.7)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Palette.accent, in: Capsule())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("welcomeStart")
            .padding(16)
            .background(Palette.paper)
        }
        .background(Palette.paper.ignoresSafeArea())
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let focusKey = "restitu.focus"
    static let remindersKey = "restitu.reminders"
    static let appearanceKey = "restitu.appearance"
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

/// Lokale Erinnerungen an Fristen (Frist 1, Frist 2, Verjährung). Alles bleibt auf dem iPhone.
enum ReminderPlanner {
    static let prefix = "restitu."

    @MainActor
    static func refresh(cases: [CaseFile]) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true else { return }
        guard await Reminders.isAuthorized() else { return }
        for plan in plans(cases: cases) where plan.date > .now {
            await Reminders.scheduleOnce(id: plan.id, at: plan.date, title: plan.title, body: plan.body)
        }
    }

    struct Plan: Equatable {
        let id: String
        let date: Date
        let title: String
        let body: String
    }

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar): am Morgen nach Fristende und 60 Tage vor der Verjährung.
    static func plans(cases: [CaseFile], calendar: Calendar = .current) -> [Plan] {
        func at(_ day: Date, hour: Int, offset: Int = 0) -> Date {
            let d = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: day)) ?? day
            return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: d) ?? d
        }
        var out: [Plan] = []
        for c in cases where c.isOpen {
            let key = c.uuid.uuidString
            if let d = c.activeDeadline {
                out.append(Plan(id: prefix + "due." + key, date: at(d, hour: 9, offset: 1), title: c.title,
                                body: T(c.stage == .waitingFirst ? "remind.first" : "remind.second")))
            }
            if c.kind != .proceeding, c.stage == .draft, let lim = c.limitation {
                out.append(Plan(id: prefix + "lim." + key, date: at(lim, hour: 10, offset: -60), title: c.title,
                                body: T("remind.limitation", lim.shortDay)))
            }
        }
        return out
    }
}
