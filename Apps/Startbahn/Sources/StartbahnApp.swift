import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct StartbahnApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    if let often = answers["often"] { UserDefaults.standard.set(often, forKey: Prefs.oftenKey) }
                },
                plan: { _, next in Color.clear.onAppear(perform: next) },
                main: { RootView() }
            )
            .environment(core)
            .environment(\.theme, AppRecipe.theme)
            .environment(\.locale, AppLang.locale)
            .id(language)
            .onChange(of: language) { _, _ in
                core.paywall = AppRecipe.paywall
            }
        }
        .modelContainer(for: [Flight.self])
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let oftenKey = "flug.often"
    static let remindersKey = "flug.reminders"
    static let appearanceKey = "flug.appearance"
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case flights, add, rights, logbook, me }
    var tab: Tab = .flights
    /// Flug, der im Rechte-Reiter geöffnet werden soll.
    var rightsFlight: UUID?
}

/// Lokale Erinnerungen (SOLL.md P4): Vorabend, Check-in (24 h), 3 h vor Abflug. Alles bleibt auf dem iPhone.
enum ReminderPlanner {
    static let prefix = "flug."

    @MainActor
    static func refresh(flights: [Flight], hasAccess: Bool) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard hasAccess, UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true else { return }
        guard await Reminders.isAuthorized() else { return }
        for plan in plans(flights: flights) {
            await Reminders.scheduleOnce(id: plan.id, at: plan.date, title: plan.title, body: plan.body)
        }
    }

    struct Item: Equatable {
        let id: String
        let date: Date
        let title: String
        let body: String
    }

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar). Nur kommende, nicht annullierte Flüge; nichts in der Vergangenheit.
    static func plans(flights: [Flight], now: Date = .now) -> [Item] {
        var out: [Item] = []
        for f in flights where f.status != .cancelled && f.departure > now {
            let key = f.uuid.uuidString
            let tz = f.originAirport?.timeZone
            let title = "\(f.displayNumber) · \(f.origin) → \(f.destination)"
            let checkin = f.departure.addingTimeInterval(-24 * 3600)
            let soon = f.departure.addingTimeInterval(-3 * 3600)
            if checkin > now {
                out.append(Item(id: prefix + "checkin." + key, date: checkin, title: title, body: T("remind.checkin")))
            }
            if soon > now {
                let gate = f.gate.isEmpty ? "" : " · " + T("detail.gate") + " " + f.gate
                out.append(Item(id: prefix + "soon." + key, date: soon, title: title,
                                body: T("remind.soon", f.departure.clock(in: tz)) + gate))
            }
        }
        return out
    }
}
