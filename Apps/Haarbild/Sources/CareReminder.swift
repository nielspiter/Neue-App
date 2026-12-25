import Foundation
import PhotoCore

/// Abend-Erinnerung an die Routine, aber nur an Tagen, an denen noch nichts abgehakt ist.
/// Statt einer täglich wiederholten Mitteilung: einzelne Termine für die nächsten 7 Abende; heute fällt weg, sobald etwas abgehakt ist.
enum CareReminder {
    static let enabledKey = "haarbild.reminders.care"
    static let days = 7
    static let hour = 21

    static func ids() -> [String] { ["haarbild.care"] + (0..<days).map { "haarbild.care.\($0)" } }

    static var isEnabled: Bool { UserDefaults.standard.bool(forKey: enabledKey) }

    /// Plant die nächsten Abende neu. `doneToday`: heute schon etwas abgehakt, dann heute keine Erinnerung.
    static func refresh(doneToday: Bool) async {
        Reminders.cancel(ids())
        guard isEnabled else { return }
        let calendar = Calendar.current
        for offset in 0..<days where !(offset == 0 && doneToday) {
            guard let day = calendar.date(byAdding: .day, value: offset, to: .now),
                  let date = calendar.date(bySettingHour: hour, minute: 0, second: 0, of: day) else { continue }
            await Reminders.scheduleOnce(id: "haarbild.care.\(offset)", at: date, title: "Haarbild", body: T("rem.care"))
        }
    }
}
