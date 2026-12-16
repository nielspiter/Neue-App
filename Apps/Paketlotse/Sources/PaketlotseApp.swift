import SwiftUI
import SwiftData
import UserNotifications
import PhotoCore

@main
struct PaketlotseApp: App {
    @State private var core = CoreServices(config: AppRecipe.config, paywall: AppRecipe.paywall)
    /// Sprachauswahl im Profil: Wechsel zeichnet die ganze App neu, ohne Neustart.
    @AppStorage(AppLang.key) private var language = ""

    var body: some Scene {
        WindowGroup {
            CoreRoot(
                questions: AppRecipe.questions,
                finishTitle: T("q.finish"),
                onAnswers: { answers in
                    if let focus = answers["focus"] { UserDefaults.standard.set(focus, forKey: Prefs.focusKey) }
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
        .modelContainer(for: [Shipment.self, ReturnCase.self])
    }
}

/// Einstellungen der App (nur lokal).
enum Prefs {
    static let focusKey = "paket.focus"
    static let remindersKey = "paket.reminders"
    static let appearanceKey = "paket.appearance"
}

/// Navigation zwischen den Reitern.
@MainActor
@Observable
final class AppNav {
    enum Tab: String, CaseIterable { case shipments, pickup, returns, me }
    var tab: Tab = .shipments
    var showAdd = false
    var addReturn = false
    /// Helles Aktionsblatt nach ＋ (Astra Runde 2: Plus als Auswahl über dem aktuellen Bildschirm).
    var showPlus = false
}

/// Lokale Erinnerungen: Liefertag, Abholfrist, Rücksendefrist, Erstattung (SOLL.md P6). Alles bleibt auf dem iPhone.
enum ReminderPlanner {
    static let prefix = "paket."

    /// Alle Erinnerungen neu planen (nach jeder Änderung). Ohne Erlaubnis passiert nichts.
    @MainActor
    static func refresh(shipments: [Shipment], returns: [ReturnCase]) async {
        let center = UNUserNotificationCenter.current()
        let pending = await center.pendingNotificationRequests().map(\.identifier).filter { $0.hasPrefix(prefix) }
        center.removePendingNotificationRequests(withIdentifiers: pending)
        guard UserDefaults.standard.object(forKey: Prefs.remindersKey) as? Bool ?? true else { return }
        guard await Reminders.isAuthorized() else { return }
        for plan in plans(shipments: shipments, returns: returns, enabled: Kind.enabledNow) {
            await Reminders.scheduleOnce(id: plan.id, at: plan.date, title: plan.title, body: plan.body)
        }
    }

    struct Plan: Equatable {
        let id: String
        let date: Date
        let title: String
        let body: String
    }

    /// Welche Erinnerungen gelten (ohne Seiteneffekte, testbar).
    /// Arten von Erinnerungen, einzeln abschaltbar im Profil (Astra Runde 2: „Erinnerungen bearbeiten“).
    enum Kind: String, CaseIterable, Identifiable {
        case expected, pickup, returnBy, refund
        var id: String { rawValue }
        var key: String { "paket.remind.\(rawValue)" }
        var titleKey: String { "settings.remind.\(rawValue)" }

        static var enabledNow: Set<Kind> {
            Set(allCases.filter { UserDefaults.standard.object(forKey: $0.key) as? Bool ?? true })
        }
    }

    static func plans(shipments: [Shipment], returns: [ReturnCase], calendar: Calendar = .current,
                      enabled: Set<Kind> = Set(Kind.allCases)) -> [Plan] {
        func at(_ day: Date, hour: Int, offset: Int = 0) -> Date {
            let d = calendar.date(byAdding: .day, value: offset, to: calendar.startOfDay(for: day)) ?? day
            return calendar.date(bySettingHour: hour, minute: 0, second: 0, of: d) ?? d
        }
        var out: [Plan] = []
        for s in shipments where s.isOpen {
            let key = s.uuid.uuidString
            if enabled.contains(.expected), let e = s.expectedDate, !s.needsPickup {
                out.append(Plan(id: prefix + "exp." + key, date: at(e, hour: 8), title: s.displayTitle, body: T("remind.expected")))
            }
            if enabled.contains(.pickup), s.needsPickup, let d = s.pickupDeadline {
                out.append(Plan(id: prefix + "pick." + key, date: at(d, hour: 9, offset: -1), title: s.displayTitle,
                                body: T("remind.pickup", d.shortDay)))
            }
        }
        for r in returns {
            let key = r.uuid.uuidString
            switch r.phase {
            case .toSend:
                if enabled.contains(.returnBy), let by = r.returnBy {
                    out.append(Plan(id: prefix + "ret." + key, date: at(by, hour: 18, offset: -2), title: r.title,
                                    body: T("remind.return", by.shortDay)))
                }
            case .waitingRefund:
                if enabled.contains(.refund), let by = r.refundBy {
                    out.append(Plan(id: prefix + "ref." + key, date: at(by, hour: 10, offset: 1), title: r.title,
                                    body: T("remind.refund", r.amount.money(r.currency))))
                }
            case .done:
                break
            }
        }
        return out
    }
}
