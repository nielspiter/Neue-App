import Combine
import PhotoCore
import SwiftUI

/// Die Uhr der App. Für Bildschirmfotos (nur Debug) stellt `-shotDay 2026-12-17` den Tag fest auf 9:41 Uhr.
enum AppClock {
    static var now: Date {
        #if DEBUG
        if let text = UserDefaults.standard.string(forKey: "shotDay") {
            let parts = text.split(separator: "-").compactMap { Int($0) }
            if parts.count == 3, let day = Calendar.current.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2], hour: 9, minute: 41)) {
                return day
            }
        }
        #endif
        return CoreClock.now
    }
}

/// Tage in Worten. Das Jahr steht dabei, sobald es nicht das laufende ist: „22. Dezember“ wäre im nächsten Winter zweideutig.
enum DayText {
    /// Uhrzeit in der Schreibweise des Nutzers.
    static func time(_ date: Date) -> String {
        date.formatted(Date.FormatStyle(date: .omitted, time: .shortened, locale: AppLanguageChoice.locale))
    }

    /// „Heute“, „Gestern“, „Montag“ (letzte 6 Tage), „Dienstag, 22. Dezember“ oder „Montag, 22. Dezember 2025“.
    static func title(_ day: Date, now: Date, calendar: Calendar = .current) -> String {
        if let near = near(day, now: now, calendar: calendar) ?? weekday(day, now: now, calendar: calendar) { return near }
        let style = Date.FormatStyle(locale: AppLanguageChoice.locale, calendar: calendar, timeZone: calendar.timeZone)
            .weekday(.wide).day().month(.wide)
        return day.formatted(isThisYear(day, now, calendar) ? style : style.year())
    }

    /// Kurz für schmale Stellen: „Heute“, „Gestern“, „3. Feb.“ oder „3. Feb. 2025“.
    static func short(_ day: Date, now: Date, calendar: Calendar = .current) -> String {
        if let near = near(day, now: now, calendar: calendar) { return near }
        let style = Date.FormatStyle(locale: AppLanguageChoice.locale, calendar: calendar, timeZone: calendar.timeZone)
            .day().month(.abbreviated)
        return day.formatted(isThisYear(day, now, calendar) ? style : style.year())
    }

    /// Für die Zeile unter dem Titel: „Mo 14.12.“ oder „Mo 14.12.2025“.
    static func compact(_ day: Date, now: Date, calendar: Calendar = .current) -> String {
        let style = Date.FormatStyle(locale: AppLanguageChoice.locale, calendar: calendar, timeZone: calendar.timeZone)
            .weekday(.abbreviated).day().month(.twoDigits)
        return day.formatted(isThisYear(day, now, calendar) ? style : style.year())
    }

    /// Mitten im Satz: „zuletzt gestern“, „zuletzt Montag“, „zuletzt 3. Feb.“.
    static func inline(_ day: Date, now: Date, calendar: Calendar = .current) -> String {
        if let near = near(day, now: now, calendar: calendar) { return near.lowercased(with: AppLanguageChoice.locale) }
        return weekday(day, now: now, calendar: calendar) ?? short(day, now: now, calendar: calendar)
    }

    /// Wochentag, solange er eindeutig ist (vor 2 bis 6 Tagen).
    private static func weekday(_ day: Date, now: Date, calendar: Calendar) -> String? {
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: day), to: calendar.startOfDay(for: now)).day ?? 0
        guard (2...6).contains(days) else { return nil }
        return day.formatted(Date.FormatStyle(locale: AppLanguageChoice.locale, calendar: calendar, timeZone: calendar.timeZone).weekday(.wide))
    }

    /// „Heute“ oder „Gestern“, sonst nichts.
    static func near(_ day: Date, now: Date, calendar: Calendar = .current) -> String? {
        if calendar.isDate(day, inSameDayAs: now) { return T("day.today") }
        guard let yesterday = calendar.date(byAdding: .day, value: -1, to: now), calendar.isDate(day, inSameDayAs: yesterday) else { return nil }
        return T("day.yesterday")
    }

    private static func isThisYear(_ day: Date, _ now: Date, _ calendar: Calendar) -> Bool {
        calendar.isDate(day, equalTo: now, toGranularity: .year)
    }
}

/// Hält „jetzt“ aktuell, damit „Heute“ nach Mitternacht nicht stehen bleibt: bei Tageswechsel, Zeitzonenwechsel und wenn
/// die App wieder nach vorn kommt.
private struct TodayKeeper: ViewModifier {
    @Binding var now: Date
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)) { _ in now = AppClock.now }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in now = AppClock.now }
            .onChange(of: scenePhase) { _, phase in if phase == .active { now = AppClock.now } }
            .onAppear { now = AppClock.now }
    }
}

extension View {
    func keepsToday(_ now: Binding<Date>) -> some View { modifier(TodayKeeper(now: now)) }
}
