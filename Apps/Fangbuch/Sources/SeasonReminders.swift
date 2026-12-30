import Foundation
import SwiftUI
import UIKit
import PhotoCore

/// Erinnerungen an Beginn und Ende der Schonzeit der eigenen Zielfische (aus der Regel-Tabelle, auf dem Gerät).
/// Der Schalter steht nur dann auf „an“, wenn wirklich Termine geplant sind.
enum SeasonReminders {
    static let enabledKey = "fangbuch.seasonReminders"
    static let idsKey = "fangbuch.seasonReminderIDs"

    /// Was nach dem Planen wirklich gilt.
    enum State: Equatable {
        case off
        /// Mitteilungen sind nicht erlaubt: nichts geplant.
        case denied
        /// Für die Zielfische steht keine Schonzeit in der Tabelle: nichts geplant.
        case nothing
        case planned(count: Int, next: Date)

        var isOn: Bool {
            if case .planned = self { return true }
            return false
        }

        var text: String? {
            switch self {
            case .off: return nil
            case .denied: return T("profile.reminders.denied")
            case .nothing: return T("reminder.nothing")
            case .planned(let count, let next):
                return T("reminder.planned", count, next.formatted(.dateTime.day().month(.wide).locale(FangLanguage.locale).local(RuleCheck.calendar)))
            }
        }
    }

    /// Zugang zu den Mitteilungen des iPhones (im Test durch einen Zähler ersetzt).
    struct Port {
        var permission: () async -> Bool
        var schedule: (_ id: String, _ date: Date, _ title: String, _ body: String) async -> Void
        var cancel: ([String]) -> Void

        /// Fragt um Erlaubnis (nach einem Tippen auf den Schalter).
        static let asking = Port(
            permission: { await Reminders.requestPermission() },
            schedule: { id, date, title, body in await Reminders.scheduleOnce(id: id, at: date, title: title, body: body) },
            cancel: { Reminders.cancel($0) }
        )
        /// Fragt nie (beim Start der App): plant nur nach, wenn Mitteilungen schon erlaubt sind.
        static let silent = Port(
            permission: { await Reminders.isAuthorized() },
            schedule: { id, date, title, body in await Reminders.scheduleOnce(id: id, at: date, title: title, body: body) },
            cancel: { Reminders.cancel($0) }
        )
    }

    /// Plant die nächsten Termine neu. Wird nichts geplant, geht der Schalter zurück auf „aus“.
    @discardableResult
    static func reschedule(profile: AnglerProfile, now: Date = .now, port: Port = .asking,
                           defaults: UserDefaults = .standard) async -> State {
        cancelAll(port: port, defaults: defaults)
        guard defaults.bool(forKey: enabledKey) else { return .off }
        let events = RuleCheck.upcomingSeasonEvents(targets: profile.targets, region: profile.region, after: now)
            .filter { $0.date > now }
            .prefix(30)
        guard let first = events.first else {
            defaults.set(false, forKey: enabledKey)
            return .nothing
        }
        guard await port.permission() else {
            defaults.set(false, forKey: enabledKey)
            return .denied
        }
        for event in events {
            let title = event.starts ? T("reminder.start.title", event.species.title) : T("reminder.end.title", event.species.title)
            let body = event.starts ? T("reminder.start.body", profile.region.title) : T("reminder.end.body", profile.region.title)
            await port.schedule(event.id, event.date, title, body)
        }
        defaults.set(events.map { $0.id }, forKey: idsKey)
        return .planned(count: events.count, next: first.date)
    }

    static func cancelAll(port: Port = .silent, defaults: UserDefaults = .standard) {
        let ids = defaults.stringArray(forKey: idsKey) ?? []
        port.cancel(ids)
        defaults.removeObject(forKey: idsKey)
    }
}

/// Schalter für die Schonzeit-Erinnerungen mit ehrlichem Stand darunter (Plan nach dem Fragebogen und „Ich“).
/// Nur zeigen, wenn die Region belegte Einträge hat (`hasProvenRules`).
struct SeasonReminderToggle: View {
    let profile: AnglerProfile
    @AppStorage(SeasonReminders.enabledKey) private var isOn = false
    @State private var state: SeasonReminders.State?
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(isOn: Binding(get: { isOn }, set: { on in
                isOn = on
                plan(.asking)
            })) {
                Text(T("plan.reminders")).font(FangStyle.text(.body))
            }
            .tint(FangStyle.chartreuse)
            if let text = state?.text {
                Text(text)
                    .font(FangStyle.text(.footnote))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
            }
            if state == .denied {
                FangLink(title: T("reminder.settings")) {
                    if let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
                }
            }
        }
        .task(id: profile) {
            // Zielfische oder Bundesland geändert: nur nachplanen, nie ungefragt um Erlaubnis bitten.
            if isOn { plan(.silent) }
        }
    }

    private func plan(_ port: SeasonReminders.Port) {
        let current = profile
        Task { @MainActor in state = await SeasonReminders.reschedule(profile: current, port: port) }
    }
}
