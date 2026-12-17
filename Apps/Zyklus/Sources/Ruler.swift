import Foundation

/// Reine Rechnungen für das Zykluslineal (Design v3.1, Markenzeichen auf Heute, Kalender und Verlauf) und für die
/// Hervorhebung von „Periode hat begonnen“. Ohne Oberfläche, damit sie getestet werden können.

/// Ein Zyklus auf dem Lineal: Tage 1-basiert ab dem ersten Periodentag, exakt skaliert (ein Tag = gleiche Breite).
struct RulerModel: Equatable, Sendable {
    /// Länge des Lineals in Tagen.
    var days: Int
    /// Eingetragene Periodentage am Anfang.
    var periodDays: Int
    /// Markierter Tag (heute bzw. gewählter Tag), nil = keiner.
    var marker: Int?
    var fertile: ClosedRange<Int>?
    var ovulation: Int?
    /// Erwartete nächste Periode (gestreift).
    var next: ClosedRange<Int>?
    /// Erster Tag des Zyklus.
    var start: Date
    /// Erwarteter Beginn der nächsten Periode (nur im laufenden Zyklus).
    var nextStart: Date?
    /// Abgeschlossener Zyklus (Beginn bis zum nächsten Beginn).
    var isCompleted: Bool

    /// Längstes Lineal; darüber hinaus fehlt vermutlich ein Eintrag.
    static let maxDays = 70

    /// Laufender Zyklus ab der letzten Periode, mit Vorausschau (eine Datenquelle: `Forecast`).
    static func current(spans: [PeriodSpan], forecast f: Forecast, showFertile: Bool, marker: Int? = nil) -> RulerModel? {
        guard let last = spans.max(by: { $0.start < $1.start }) else { return nil }
        let cycleDay = f.cycleDay ?? 1
        let nextIndex = f.nextStart.map { CycleMath.days(from: last.start, to: $0) + 1 }
        var days = max(f.cycleLength + 2, cycleDay + 1)
        if let nextIndex { days = max(days, nextIndex + max(1, f.periodLength) - 1) }
        days = min(days, maxDays)
        var model = RulerModel(days: days, periodDays: min(last.length, days), marker: marker ?? f.cycleDay,
                               start: last.start, nextStart: f.nextStart, isCompleted: false)
        if let nextIndex, nextIndex >= 1, nextIndex <= days {
            model.next = nextIndex...min(days, nextIndex + max(0, f.periodLength - 1))
        }
        if showFertile, let o = f.ovulation {
            let idx = CycleMath.days(from: last.start, to: o) + 1
            if idx >= 1, idx <= days {
                model.ovulation = idx
                model.fertile = max(1, idx - CycleMath.fertileBefore)...min(days, idx + CycleMath.fertileAfter)
            }
        }
        if let m = model.marker, m > days { model.marker = days }
        return model
    }

    /// Zyklus, in dem `day` liegt: abgeschlossen (ohne Schätzungen) oder der laufende (mit Vorausschau).
    /// nil vor der ersten Periode und bei Lücken über `maxDays`.
    static func containing(_ day: Date, spans: [PeriodSpan], forecast f: Forecast, showFertile: Bool) -> RulerModel? {
        let d = CycleMath.day(day)
        let sorted = spans.sorted { $0.start < $1.start }
        guard let index = sorted.lastIndex(where: { $0.start <= d }) else { return nil }
        let span = sorted[index]
        let marker = CycleMath.days(from: span.start, to: d) + 1
        if index == sorted.count - 1 {
            guard let model = current(spans: sorted, forecast: f, showFertile: showFertile, marker: marker),
                  marker <= model.days else { return nil }
            return model
        }
        let length = CycleMath.days(from: span.start, to: sorted[index + 1].start)
        guard length <= maxDays else { return nil }
        return RulerModel(days: length, periodDays: min(span.length, length), marker: marker,
                          start: span.start, nextStart: nil, isCompleted: true)
    }
}

/// Ein Balken im Verlauf: abgeschlossener (oder laufender) Zyklus mit Periodenanteil, auf gemeinsamer Skala.
struct CycleBar: Equatable, Identifiable, Sendable {
    var start: Date
    /// Länge in Tagen; beim laufenden Zyklus die bisherigen Tage.
    var length: Int
    var periodLength: Int
    var isRunning: Bool
    var id: Date { start }

    /// Länger als üblich möglich: vermutlich fehlt eine eingetragene Periode (Lücke).
    var isGap: Bool { !isRunning && length > CycleBar.gapThreshold }

    static let gapThreshold = 45

    /// Gemeinsame Skala (Tage über die volle Breite): längster Balken, mindestens 35, höchstens 60 Tage.
    static func scale(_ bars: [CycleBar]) -> Int {
        min(60, max(35, bars.map(\.length).max() ?? 0))
    }

    /// Aus den Zeilen des Verlaufs (neueste zuerst), laufender Zyklus mit den Tagen bis `today`.
    static func make(rows: [CycleReport.Row], today: Date) -> [CycleBar] {
        rows.map { row in
            let running = row.cycleLength == nil
            let length = row.cycleLength ?? max(1, CycleMath.days(from: row.start, to: today) + 1)
            return CycleBar(start: row.start, length: length, periodLength: min(row.periodLength, length), isRunning: running)
        }
    }
}

/// „Periode hat begonnen“ ist nur um den erwarteten Beginn hervorgehoben (±3 Tage um das Beginn-Fenster), sonst eine
/// ruhige Zeile. Während einer laufenden Periode und ohne Vorausschau nie hervorgehoben (Design v3.1, Astra M1/M2).
enum PeriodStartEmphasis {
    static let marginDays = 3

    static func isEmphasized(_ f: Forecast, today: Date) -> Bool {
        guard f.periodDay == nil, let next = f.nextStart else { return false }
        let window = f.startWindow ?? next...next
        let t = CycleMath.day(today)
        return t >= CycleMath.add(-marginDays, to: window.lowerBound) && t <= CycleMath.add(marginDays, to: window.upperBound)
    }
}

extension CycleMath {
    /// Geschätztes fruchtbares Fenster, das heute läuft oder als nächstes kommt (nie ein vergangenes: kein „vorbei“).
    static func upcomingFertile(_ f: Forecast, today: Date) -> (window: ClosedRange<Date>, ovulation: Date)? {
        guard let fertile = f.fertile, let ovulation = f.ovulation else { return nil }
        let t = day(today)
        guard fertile.upperBound < t else { return (fertile, ovulation) }
        let shift = max(1, f.cycleLength)
        var lo = fertile.lowerBound, hi = fertile.upperBound, ov = ovulation
        while hi < t {
            lo = add(shift, to: lo); hi = add(shift, to: hi); ov = add(shift, to: ov)
        }
        return (lo...hi, ov)
    }
}

/// Texte der Vorausschau auf „Heute“ aus einer Datenquelle (`Forecast`): Zeitraum zuerst („Beginn voraussichtlich“ +
/// „18.–20. Dez.“), die Tage bis dahin kleiner („in 4 Tagen“), dann Dauer und – im Kinderwunsch oder während des
/// Fensters – „Geschätztes fruchtbares Fenster: 2.–7. Dez.“ (immer das laufende oder nächste, nie „vorbei“).
struct ForecastText {
    var lead: String?
    var main: String
    var secondary: String?
    var details: [String] = []

    init(_ f: Forecast, today: Date, showFertile: Bool, conceive: Bool) {
        let t = CycleMath.day(today)
        if let p = f.periodDay {
            lead = nil
            main = T("today.periodDay", p)
            secondary = f.nextStart.map { T("today.nextAfter", $0.shortDay) }
            return
        }
        if f.lateDays > 0 {
            lead = nil
            main = f.lateDays == 1 ? T("today.late.one") : T("today.late", f.lateDays)
            secondary = f.startWindow.map { T("today.expectedWas", DayRange.text($0)) }
            return
        }
        lead = T("today.startLead")
        let window: ClosedRange<Date>? = f.startWindow ?? f.nextStart.map { $0...$0 }
        main = window.map { DayRange.text($0) } ?? "–"
        secondary = f.daysUntilNext(from: t).map { ForecastText.relative($0) }
        details.append(T("today.duration", f.periodLength))
        if showFertile, let upcoming = CycleMath.upcomingFertile(f, today: t), conceive || upcoming.window.contains(t) {
            details.append(T("today.fertileWindow", DayRange.text(upcoming.window)))
        }
    }

    /// „heute“, „morgen“, „in 4 Tagen“ (das „voraussichtlich“ steht schon in der Zeile darüber).
    static func relative(_ days: Int) -> String {
        switch days {
        case ...0: return T("today.rel.today")
        case 1: return T("today.rel.tomorrow")
        default: return T("today.inAbout", days)
        }
    }
}
