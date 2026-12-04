import Foundation
import Observation

// Navigationskarte Fassung 3, Teil F Schritte 3 und 4, mit den Auflagen aus dem Urteil zur Karte:
// „Heute“ = fester Kern plus genau EIN situativer nächster Schritt, alles Weitere zuschaltbar;
// „Fortschritt“ = Gewicht, Wochen-Abgleich und Essverlauf direkt, der Rest in wenigen benannten Gruppen.
// Reine Regeln ohne Ansicht, damit die Tests sie festhalten.

/// „Heute wiegen“: am Wiegetag, solange heute noch nicht gewogen ist.
enum WeighDay {
    /// Ohne festen Abgleich-Tag: Montag, derselbe Tag wie die Wiege-Erinnerung (1 = Sonntag … 7 = Samstag).
    static let defaultWeekday = 2

    /// Wiegetag: der feste Wochentag des Wochen-Abgleichs, sonst `defaultWeekday`.
    static func weekday(settings: WeeklyCheckSettings) -> Int {
        guard let day = settings.weekday, (1...7).contains(day) else { return defaultWeekday }
        return day
    }

    /// Nie bei Essstörung (kein Anstoß zum Wiegen, `Protection.showsWeighHabit`), nicht wenn der Baustein „Waage“ im
    /// Abgleich aus ist, nicht wenn heute schon gewogen wurde.
    static func isDue(now: Date, weighIns: [Date], settings: WeeklyCheckSettings, plan: GainPlan?,
                      calendar: Calendar = .current) -> Bool {
        guard Protection.showsWeighHabit(plan: plan), settings.showsScale else { return false }
        guard calendar.component(.weekday, from: now) == weekday(settings: settings) else { return false }
        let weighedToday = weighIns.contains { calendar.isDate($0, inSameDayAs: now) }
        return !weighedToday
    }
}

/// Der eine situative nächste Schritt unter dem Kern von „Heute“ (Navigationskarte Fassung 4.1, B1). Höchstens einer,
/// nach einer festen Vorrangliste; der erste zutreffende wird gezeigt, nie zwei.
enum TodaySituation: String, Equatable {
    /// 1. Schutzfall: „Hilfe und Unterstützung“ → `AD-ES`. Im Schutzfall immer dieser Schritt.
    case help
    /// 2. Heute geplante Mahlzeit fällig: „Gegessen eintragen“.
    case plannedMeal
    /// 3. Morgens, einmal je Tag: „War gestern vollständig eingetragen?“ (nie im Schutzfall).
    case yesterday
    /// 4. Wiegetag und Wiegeerinnerung eingeschaltet, heute noch nicht gewogen (nie im Schutzfall).
    case weighIn
    /// 5. Noch nichts eingetragen: „Erste Mahlzeit eintragen“ → `EI`.
    case firstMeal
    /// 6. Ideen an und die Ideenkarte nicht zugeschaltet: eine Idee mit „Heute nichts vorschlagen“ (nie zweimal Ideen).
    case idea
    /// Früherer Schritt „Abgleich bereit“ (Fassung 3). Fassung 4.1 führt ihn nicht mehr auf Heute: der Wochen-Abgleich
    /// steht direkt auf Fortschritt. Bleibt nur, damit alte Startargumente lesbar bleiben; `pick` wählt ihn nie.
    case weeklyCheck

    /// Was heute zutrifft (alle Angaben schon ohne Schutz-Rücksicht; der Schutz wird in `pick` angewendet).
    struct Inputs: Equatable {
        var protection = false
        var plannedDue = false
        var askYesterday = false
        var weighDue = false
        var nothingLogged = false
        var ideasAvailable = false
        var ideaCardShown = false
        /// Zahlenarm: die Ideenkarte zeigt Zahlen, darum als Schritt nicht (V3: Ideen ohne Zahlen).
        var numberFree = false
    }

    /// Vorrangliste B1. `nil`: heute gibt es keinen besonderen Schritt (keine Füllzeile).
    static func pick(_ inputs: Inputs) -> TodaySituation? {
        // Vorrangvertrag V3: im Schutzfall nur die Hilfe; eine fällige Mahlzeit bleibt im Tagebuch.
        if inputs.protection { return .help }
        if inputs.plannedDue { return .plannedMeal }
        if inputs.askYesterday { return .yesterday }
        if inputs.weighDue { return .weighIn }
        if inputs.nothingLogged { return .firstMeal }
        if inputs.ideasAvailable && !inputs.ideaCardShown && !inputs.numberFree { return .idea }
        return nil
    }

    /// Abgleich „bereit“: fällig und mit einem Ergebnis, über das man entscheiden kann.
    static func checkReady(kind: WeeklyCheck.Kind?, isDue: Bool, plan: GainPlan?) -> Bool {
        guard isDue, Protection.allowsGoalSuggestion(plan: plan), let kind else { return false }
        switch kind {
        case .raise, .lower, .keep, .unclearLoss: return true
        default: return false
        }
    }
}

/// „Mahlzeiten heute“ im Kern von „Heute“: nur die letzten drei, der Rest im Tagebuch („Alle im Tagebuch“).
enum TodayMealsPreview {
    static let limit = 3

    /// Neueste zuerst, höchstens `count`.
    static func latest<Item>(_ items: [Item], date: (Item) -> Date, count: Int = limit) -> [Item] {
        let sorted = items.sorted { date($0) > date($1) }
        return Array(sorted.prefix(max(count, 0)))
    }

    /// Wie viele Einträge nur im Tagebuch stehen.
    static func hiddenCount(total: Int, count: Int = limit) -> Int { max(total - max(count, 0), 0) }
}

/// Seiten von „Fortschritt“, die nicht direkt auf dem Reiter stehen. Gewicht im Detail und vier ruhige Gruppen
/// mit Zweck-Zeile und Inhaltsangabe (keine Zähler, Urteil zur Karte).
enum ProgressArea: String, CaseIterable, Identifiable, Hashable {
    case weight, body, energy, everyday, review, journey

    var id: String { rawValue }

    /// Gruppen in der Liste „Weitere Auswertungen“ (Gewicht im Detail hat einen eigenen Einstieg im Kopf).
    static let groups: [ProgressArea] = [.body, .energy, .everyday, .review, .journey]

    /// Gruppen nach der Schutzprüfung (V3): im Schutzfall kein Verbrauch und keine Bilanz (`FS-VB` ausgeblendet).
    /// „Weg und Abzeichen“ bleibt (Tage eingetragen); Abzeichen und Etappen blendet die Seite selbst aus.
    static func groups(for gate: GateState) -> [ProgressArea] {
        groups.filter { area in
            area != .energy || ProtectionGate.shows(.expenditure, gate)
        }
    }

    var title: String {
        switch self {
        case .weight: return T("casc3.area.weight")
        case .body: return T("casc3.area.body")
        case .energy: return T("casc3.area.energy")
        case .everyday: return T("casc3.area.everyday")
        case .review: return T("casc3.area.review")
        case .journey: return T("casc3.area.journey")
        }
    }

    /// Zweck-Zeile („wozu“), oben auf der Seite und in der Liste.
    var purpose: String {
        switch self {
        case .weight: return T("casc3.area.weight.d")
        case .body: return T("casc3.area.body.d")
        case .energy: return T("casc3.area.energy.d")
        case .everyday: return T("casc3.area.everyday.d")
        case .review: return T("casc3.area.review.d")
        case .journey: return T("casc3.area.journey.d")
        }
    }

    /// Was drin ist, in Worten statt einer Zahl.
    var contents: String {
        switch self {
        case .weight: return T("casc3.area.weight.c")
        case .body: return T("casc3.area.body.c")
        case .energy: return T("casc3.area.energy.c")
        case .everyday: return T("casc3.area.everyday.c")
        case .review: return T("casc3.area.review.c")
        case .journey: return T("casc3.area.journey.c")
        }
    }

    var systemImage: String {
        switch self {
        case .weight: return "scalemass"
        case .body: return "figure.arms.open"
        case .energy: return "flame"
        case .everyday: return "figure.walk"
        case .review: return "calendar.badge.clock"
        case .journey: return "flag.checkered"
        }
    }
}

/// Seiten unterhalb von „Fortschritt“, geöffnet über `NavigationLink(value:)`.
enum ProgressPage: String, Hashable {
    case nutrients, yearReview
}

/// Kopf von „Fortschritt“: Veränderung je Woche aus dem Trend.
enum ProgressHeadline {
    /// Ab so vielen Wiegungen gilt der Trend als belastbar; vorher „Noch kein belastbarer Trend“ statt einer großen Zahl.
    static let minWeighIns = 2

    /// Zahlenarm (V3): die Richtung in Worten statt einer Zahl. Unter 0,05 kg je Woche gilt „bleibt etwa gleich“.
    static func directionWords(_ change: Double?) -> String {
        guard let change else { return T("prot4.prog.dir.unknown") }
        if change >= 0.05 { return T("prot4.prog.dir.up") }
        if change <= -0.05 { return T("prot4.prog.dir.down") }
        return T("prot4.prog.dir.flat")
    }

    /// Trendwert zuletzt gegen den ältesten Trendwert der letzten 28 Tage, auf sieben Tage umgerechnet.
    /// `nil`, solange weniger als sieben Tage dazwischen liegen (eine Zahl aus wenigen Tagen wäre nur Schwankung).
    static func weeklyChange(trend: [(date: Date, kg: Double)], calendar: Calendar = .current) -> Double? {
        guard let last = trend.last else { return nil }
        let earliest = calendar.date(byAdding: .day, value: -28, to: last.date) ?? last.date
        guard let reference = trend.first(where: { $0.date >= earliest }) else { return nil }
        let days = last.date.timeIntervalSince(reference.date) / 86_400
        guard days >= 7 else { return nil }
        let change = last.kg - reference.kg
        return change / days * 7
    }
}

/// „Grundlage ansehen“ im Wochen-Abgleich: jede Wiegung mit „zählt“ oder dem Grund, warum nicht (Urteil zur Karte,
/// Aufgabe c: „4 Wiegungen“ allein beweist nicht, dass gerade diese Wiegung zählt).
enum WeighInBasis {
    enum Status: Equatable {
        /// Zählt im Zeitraum des Abgleichs (oder, ohne Abgleich, für den Trend).
        case counted
        /// Vor der gewählten neuen Basis (Verbrauch › neue Basis): zählt nicht.
        case beforeBasis
        /// Vor dem Zeitraum dieses Abgleichs.
        case outsidePeriod
        /// Nach dem Ende dieses Zeitraums: zählt in der nächsten Prüfung (F-A 4, „zählt in der Prüfung am …“).
        case laterCheck
    }

    /// Ein Tag im Prüfzeitraum: zählt fürs Essen oder nicht, mit Grund.
    enum DayStatus: Equatable {
        /// Eingetragen und nicht als unvollständig markiert.
        case counted
        /// Kein Eintrag: unbekannt, nie 0 kcal (Regel 126).
        case notLogged
        /// Als „nicht alles eingetragen“ markiert (Erfassungsstand).
        case incomplete
    }

    struct DayRow: Equatable {
        let day: Date
        let status: DayStatus
    }

    struct Row: Equatable {
        let date: Date
        let kg: Double
        let status: Status
    }

    /// Neueste zuerst. `period`: Zeitraum des Abgleichs (Tage einschließlich), `nil` ohne Abgleich.
    static func rows(weights: [(date: Date, kg: Double)], basisSince: Date?, period: (start: Date, end: Date)?,
                     calendar: Calendar = .current) -> [Row] {
        let basisStart = basisSince.map { calendar.startOfDay(for: $0) }
        let periodStart = period.map { calendar.startOfDay(for: $0.start) }
        let periodEnd: Date? = period.flatMap { item in
            calendar.date(byAdding: .day, value: 1, to: calendar.startOfDay(for: item.end))
        }
        let sorted = weights.sorted { $0.date > $1.date }
        return sorted.map { weight in
            if let basisStart, weight.date < basisStart {
                return Row(date: weight.date, kg: weight.kg, status: .beforeBasis)
            }
            if let periodStart, weight.date < periodStart {
                return Row(date: weight.date, kg: weight.kg, status: .outsidePeriod)
            }
            if let periodEnd, weight.date >= periodEnd {
                return Row(date: weight.date, kg: weight.kg, status: .laterCheck)
            }
            return Row(date: weight.date, kg: weight.kg, status: .counted)
        }
    }

    /// Jeder Tag des Prüfzeitraums, neueste zuerst, mit „berücksichtigt“ oder Grund (F-A 4, Funktion 154).
    static func days(mealDates: [Date], incompleteDays: Set<String>, period: (start: Date, end: Date),
                     calendar: Calendar = .current) -> [DayRow] {
        let first: Date = calendar.startOfDay(for: period.start)
        let last: Date = calendar.startOfDay(for: period.end)
        guard first <= last else { return [] }
        let logged: Set<Date> = Set(mealDates.map { calendar.startOfDay(for: $0) })
        var rows: [DayRow] = []
        var day: Date = last
        while day >= first {
            let status: DayStatus
            if !logged.contains(day) {
                status = .notLogged
            } else if incompleteDays.contains(DayCompleteness.dayKey(day, calendar: calendar)) {
                status = .incomplete
            } else {
                status = .counted
            }
            rows.append(DayRow(day: day, status: status))
            guard let previous = calendar.date(byAdding: .day, value: -1, to: day) else { break }
            day = previous
        }
        return rows
    }

    /// „Berücksichtigt“ oder „Nicht berücksichtigt, weil …“ mit Zeitraum bzw. nächstem Abgleich (getestet: eine
    /// Wiegung außerhalb des Prüfzeitraums nennt Grund und Zeitraum, Gegenlesen Aufgaben-2, Aufgabe c).
    static func reasonText(_ status: Status, periodText: String?, nextCheck: Date?) -> String {
        switch status {
        case .counted: return T("prot4.basis.counted")
        case .beforeBasis: return T("prot4.basis.beforeBasis")
        case .outsidePeriod:
            guard let periodText else { return T("casc3.basis.outside") }
            return T("prot4.basis.outside", periodText)
        case .laterCheck:
            guard let nextCheck else { return T("prot4.basis.laterNoDate") }
            return T("prot4.basis.later", nextCheck.formatted(.dateTime.day().month(.abbreviated)))
        }
    }

    /// Prüfzeitraum für „Grundlage ansehen“: der des Abgleichs, sonst das Fenster, das der Abgleich betrachtet
    /// (`WeeklyCheck.window` Tage bis heute). So hat auch eine Wiegung vor dem ersten Abgleich einen Nachweis.
    static func period(check: WeeklyCheck?, now: Date = .now, calendar: Calendar = .current) -> (start: Date, end: Date) {
        if let check { return (start: check.periodStart, end: check.periodEnd) }
        let start: Date = calendar.date(byAdding: .day, value: -WeeklyCheck.window, to: now) ?? now
        return (start: start, end: now)
    }

    /// „21.11. bis 27.11.“
    static func periodText(_ period: (start: Date, end: Date)) -> String {
        let style = Date.FormatStyle.dateTime.day().month(.abbreviated)
        return T("prot4.basis.period", period.start.formatted(style), period.end.formatted(style))
    }
}

/// Freiwillige Anzeigen, ab Werk aus (Urteil zur Karte, Schutz: Serien, Körperfotos).
enum ProgressDefaults {
    /// Serie (Tage am Stück) auf Heute und Fortschritt zeigen. Ab Werk aus; im Schutzfall nie (Protection.showsStreak).
    static let streaksKey = "gain.streaks.shown"
    /// Fortschrittsfotos zeigen. Ab Werk aus; wer schon Fotos hat, sieht sie weiter.
    static let bodyPhotosKey = "gain.bodyPhotos.shown"

    /// Seit Fassung 4.1 (A 3): Serien (153) sind offen und nirgends sichtbar, auch wenn der Schalter früher an war.
    /// Der gespeicherte Wert bleibt; nach einer Entscheidung des Inhabers entscheidet wieder `enabled` mit dem Schutz.
    static func showsStreak(enabled: Bool, plan: GainPlan?) -> Bool {
        enabled && Protection.showsStreak(plan: plan) && ProtectionGate.shows(.streaks, GateState.normal)
    }

    static func showsBodyPhotos(enabled: Bool, photoCount: Int) -> Bool {
        enabled || photoCount > 0
    }
}

/// Wechsel des Reiters aus einer Seite heraus („Alle im Tagebuch“, „Ganzen Verlauf ansehen“). Nur im Arbeitsspeicher.
@MainActor
@Observable
final class TabRouter {
    static let shared = TabRouter()
    /// Gewünschter Reiter (`ShellTab.id`), wird nach dem Wechsel gelöscht.
    var requestedTab: String?
    /// Direktlink auf eine Seite unter „Plan“ (F5): „Plan“ öffnet sie und löscht den Wunsch.
    var requestedSettings: SettingsRoute?
    /// Direktlink auf ein gesperrtes oder unbekanntes Ziel: Heute zeigt eine neutrale Zeile (C4).
    var showsNeutralNotice = false

    static let diaryTab = "diary"
    static let progressTab = "progress"
}

extension ScreenshotSupport {
    /// `-progressArea body`: auf „Fortschritt“ gleich diese Seite öffnen.
    nonisolated static var progressArea: ProgressArea? {
        ProgressArea(rawValue: UserDefaults.standard.string(forKey: "progressArea") ?? "")
    }
    /// `-openMyWeek YES`: auf „Heute“ gleich „Meine Woche“ öffnen.
    nonisolated static var opensMyWeek: Bool { UserDefaults.standard.bool(forKey: "openMyWeek") }
    /// `-myWeekPage balance`: „Meine Woche“ gleich auf dieser Seite.
    nonisolated static var myWeekPage: TodayLayout.Page? {
        TodayLayout.Page(rawValue: UserDefaults.standard.string(forKey: "myWeekPage") ?? "")
    }
    /// `-todaySituation weighIn`: diesen nächsten Schritt auf „Heute“ zeigen, wenn der Schutz ihn erlaubt.
    nonisolated static var todaySituation: TodaySituation? {
        TodaySituation(rawValue: UserDefaults.standard.string(forKey: "todaySituation") ?? "")
    }
    /// `-openWeighBasis YES`: im Wochen-Abgleich ist „Grundlage ansehen“ gleich offen.
    nonisolated static var opensWeighBasis: Bool { UserDefaults.standard.bool(forKey: "openWeighBasis") }
}
