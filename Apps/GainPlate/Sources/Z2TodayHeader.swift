import Foundation

/// GP-0355 (Video 10.12., B3): Kopfzeile von „Heute“ (neue Oberfläche, Stufe 2). Von links nach rechts: das Datum wie bei
/// Apple („Donnerstag, 11. Dezember“, Sprache und Reihenfolge aus der Gerätesprache, nicht fest geschrieben), dann das
/// Kalender-Symbol ganz rechts (GP-0375: Zeichen und Name stehen nur auf „Willkommen“). Darunter die Tage der Woche (B4).
/// Der Name kommt nur aus `AppName.display` (Anzeigename der App); eine Umbenennung ändert ihn an einer Stelle.
enum Z2TodayHeader {
    enum Part: String, CaseIterable {
        case date, calendar
    }

    /// Reihenfolge der Kopfzeile (links nach rechts).
    static let order: [Part] = [.date, .calendar]

    /// Vorlage für den Wochentag ausgeschrieben, Tag und Monat ausgeschrieben, ohne Jahr. Das Gerät setzt daraus die
    /// übliche Form seiner Sprache („Donnerstag, 11. Dezember“ bzw. „Thursday, December 11“).
    static let dateTemplate = "EEEEdMMMM"

    static func dateLine(_ date: Date, locale: Locale = .current, calendar: Calendar = .current) -> String {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = locale
        formatter.setLocalizedDateFormatFromTemplate(dateTemplate)
        return formatter.string(from: date)
    }

    /// Name in der Kopfzeile (eine Stelle für die spätere Umbenennung).
    static var appName: String { AppName.display }
}

/// GP-0355 (Video 10.12., B5–B7): aufklappbarer Monat auf „Heute“ als kleines, testbares Modell. Der Kalender-Knopf klappt
/// den Monat des gewählten Tages auf; ein Tag lässt sich antippen (bleibt offen, damit man sieht, was gewählt ist);
/// „OK“ klappt wieder zu. „Heute“ führt immer zum heutigen Tag zurück und klappt zu. Monate blättern mit Pfeilen oder
/// Wischen, nie über den laufenden Monat hinaus.
enum Z2TodayCalendar {
    struct State: Equatable {
        /// Gewählter Tag; `nil` = heute.
        var selectedDay: Date?
        /// Angezeigter Monat (irgendein Tag darin).
        var month: Date
        var isOpen: Bool
    }

    static func chosenDay(_ state: State, today: Date, calendar: Calendar = .current) -> Date {
        calendar.startOfDay(for: state.selectedDay ?? today)
    }

    static func monthStart(_ date: Date, calendar: Calendar = .current) -> Date {
        calendar.dateInterval(of: .month, for: date)?.start ?? calendar.startOfDay(for: date)
    }

    /// Kalender-Symbol: zu → Monat des gewählten Tages auf; auf → zu.
    static func toggled(_ state: State, today: Date, calendar: Calendar = .current) -> State {
        var next: State = state
        if state.isOpen {
            next.isOpen = false
        } else {
            next.isOpen = true
            next.month = monthStart(chosenDay(state, today: today, calendar: calendar), calendar: calendar)
        }
        return next
    }

    /// Tag antippen: wählt ihn, wenn er nicht nach heute liegt. Der Monat bleibt offen.
    static func picked(_ day: Date, in state: State, today: Date, calendar: Calendar = .current) -> State {
        guard Z2CalendarZoom.isSelectable(day, today: today, calendar: calendar) else { return state }
        var next: State = state
        next.selectedDay = calendar.isDate(day, inSameDayAs: today) ? nil : calendar.startOfDay(for: day)
        return next
    }

    /// „OK“: klappt zu, die Wahl bleibt.
    static func confirmed(_ state: State) -> State {
        var next: State = state
        next.isOpen = false
        return next
    }

    /// „Heute“: heutiger Tag, heutiger Monat, zugeklappt.
    static func backToToday(_ state: State, today: Date, calendar: Calendar = .current) -> State {
        State(selectedDay: nil, month: monthStart(today, calendar: calendar), isOpen: false)
    }

    /// Monat blättern (Pfeile oder Wischen); nie nach dem laufenden Monat.
    static func paged(_ state: State, by months: Int, today: Date, calendar: Calendar = .current) -> State {
        var next: State = state
        next.month = Z2CalendarZoom.shiftMonth(state.month, by: months, today: today, calendar: calendar)
        return next
    }

    static func canPageForward(_ state: State, today: Date, calendar: Calendar = .current) -> Bool {
        Z2CalendarZoom.canGoForward(state.month, zoom: .month, today: today, calendar: calendar)
    }

    /// „Heute“ ist sichtbar, wenn ein anderer Tag gewählt ist oder der Monat offen ist.
    static func showsTodayButton(_ state: State, today: Date, calendar: Calendar = .current) -> Bool {
        state.isOpen || !calendar.isDate(chosenDay(state, today: today, calendar: calendar), inSameDayAs: today)
    }

    /// Wischen im offenen Kalender: nur eine deutlich waagrechte Bewegung blättert (senkrecht scrollt die Seite).
    /// −1 = zurück (nach rechts gewischt), +1 = weiter, 0 = nichts.
    static func swipeStep(dx: Double, dy: Double) -> Int {
        guard abs(dx) > abs(dy) else { return 0 }
        return Z2CalendarZoom.swipeWeeks(translation: dx)
    }

    static let keys: [String] = ["gp355.calendar.ok", "gp355.calendar.ok.hint", "gp355.today", "gp355.today.hint",
                                 "gp355.calendar.prevMonth", "gp355.calendar.nextMonth"]

    // MARK: GP-0356 (Auswahl des Inhabers 13.12., Punkt 2)

    /// Kalender-Symbol zyklisch: Woche → Monat → Jahr → Woche. Das Jahr ist hier immer erreichbar (eigener Wunsch des
    /// Inhabers), unabhängig vom älteren Jahres-Schalter der Überschrift. Der Inhalt darunter rutscht dabei nach unten
    /// (der Kalender steht an Ort und Stelle in der Seite, kein eigenes Fenster).
    static let cycle: [Z2CalendarZoom.Zoom] = [.week, .month, .year]

    static func nextZoom(_ zoom: Z2CalendarZoom.Zoom) -> Z2CalendarZoom.Zoom {
        switch zoom {
        case .week: return .month
        case .month: return .year
        case .year: return .week
        }
    }

    /// Sinnbild des Symbols je Stufe (zeigt, was der nächste Tipp tut, ohne Text).
    static func symbol(_ zoom: Z2CalendarZoom.Zoom) -> String {
        switch zoom {
        case .week: return "calendar"
        case .month: return "calendar.badge.plus"
        case .year: return "calendar.badge.minus"
        }
    }

    /// Vorlesetext des Symbols: was der nächste Tipp zeigt.
    static func symbolLabelKey(_ zoom: Z2CalendarZoom.Zoom) -> String {
        switch zoom {
        case .week: return "gp356.calendar.toMonth"
        case .month: return "gp356.calendar.toYear"
        case .year: return "gp356.calendar.toWeek"
        }
    }

    static let cycleKeys: [String] = ["gp356.calendar.toMonth", "gp356.calendar.toYear", "gp356.calendar.toWeek"]
}
