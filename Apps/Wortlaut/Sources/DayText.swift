import Combine
import SwiftUI

/// Tage in Worten. Das Jahr steht dabei, sobald es nicht das laufende ist: „22. Dezember“ wäre im nächsten Winter zweideutig.
enum DayText {
    /// „Heute“, „Gestern“, „Dienstag, 22. Dezember“ oder „Montag, 22. Dezember 2025“.
    static func title(_ day: Date, now: Date, calendar: Calendar = .current) -> String {
        if let near = near(day, now: now, calendar: calendar) { return near }
        let style = Date.FormatStyle(locale: AppLanguageChoice.locale, calendar: calendar, timeZone: calendar.timeZone)
            .weekday(.wide).day().month(.wide)
        return day.formatted(isThisYear(day, now, calendar) ? style : style.year())
    }

    /// Kurz für schmale Stellen: „Heute“, „3. Feb.“ oder „3. Feb. 2025“.
    static func short(_ day: Date, now: Date, calendar: Calendar = .current) -> String {
        if calendar.isDate(day, inSameDayAs: now) { return T("day.today") }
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

    private static func near(_ day: Date, now: Date, calendar: Calendar) -> String? {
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
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: DispatchQueue.main)) { _ in now = .now }
            .onReceive(NotificationCenter.default.publisher(for: UIApplication.significantTimeChangeNotification)) { _ in now = .now }
            .onChange(of: scenePhase) { _, phase in if phase == .active { now = .now } }
            .onAppear { now = .now }
    }
}

extension View {
    func keepsToday(_ now: Binding<Date>) -> some View { modifier(TodayKeeper(now: now)) }
}
