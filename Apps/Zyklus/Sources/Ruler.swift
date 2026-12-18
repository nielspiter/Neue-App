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
    /// Möglicher Beginn (Punktlinie): die ganze Spanne des Beginns ab heute, dieselben Tage wie
    /// `NextPeriod.possibleStart` im Kalender und wie der gepunktete Abschnitt am Ende des Bogens auf Heute
    /// (Blindtest v11: vorher nur die Tage vor dem erwarteten Tag, der 25. war nirgends als möglicher Beginn zu sehen).
    var possible: ClosedRange<Int>?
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
            if let w = NextPeriod.window(f) {
                let lo = max(CycleMath.days(from: last.start, to: w.lowerBound) + 1, f.cycleDay ?? 1, 1)
                let hi = min(CycleMath.days(from: last.start, to: w.upperBound) + 1, days)
                if lo <= hi { model.possible = lo...hi }
            }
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

/// Tage auf dem Bogen von „Heute“: genau ein Zyklus von Tag 1 bis zur Ø-Länge (bei Verspätung bis heute). So steht
/// „heute“ bei Tag/Länge (Tag 24 von 29 = 83 % des Bogens), wie die Mitte „24 von ca. 29“ sagt (Blindtest v7: vorher
/// reichte der Bogen bis zum Ende der nächsten Periode, der Punkt stand bei 69 %). Die nächste Periode beginnt am
/// rechten Ende (`endCap`). Alle Tage 1-basiert.
struct ArcDays: Equatable, Sendable {
    var days: Int
    var periodDays: Int
    var today: Int
    var fertile: ClosedRange<Int>?
    var ovulation: Int?
    /// Rundes hohles Ende rechts: Es gibt eine erwartete nächste Periode.
    var endCap: Bool
    /// Möglicher Beginn der nächsten Periode als Tage des Zyklus (Tag `days + 1` = erwarteter Tag = rundes Ende), nur mit
    /// einer Spanne über mehr als einen Tag und nur ab heute. Der Bogen zeichnet ihn gepunktet am Ende (Blindtest v11).
    /// Tage nach dem erwarteten Tag liegen hinter dem runden Ende; der Bogen läuft dafür ein kurzes Stück unter die
    /// Waagrechte weiter, höchstens `maxTailDays` Tage (die genaue Spanne steht als Text darunter).
    var window: ClosedRange<Int>? = nil

    /// Höchstens so viele Tage zeichnet der Bogen hinter dem erwarteten Tag (sonst liefe er zu weit nach unten).
    static let maxTailDays = 3

    /// Stelle von „heute“ auf dem Bogen (0 = links unten, 1 = rechts unten).
    var todayFraction: Double { Double(today) / Double(max(days, 1)) }

    /// Stelle des Beginns an Tag `day` (Anfang des Tages): Tag 1 bei 0, der erwartete Tag `days + 1` bei 1, spätere Tage
    /// über 1 hinaus (kurzes Stück unter der Waagrechten).
    func startFraction(_ day: Int) -> Double { Double(day - 1) / Double(max(days, 1)) }

    /// Tage hinter dem erwarteten Tag, die der Bogen zeichnet (0 ohne Spanne danach).
    var tailDays: Int { max(0, (window?.upperBound ?? 0) - (days + 1)) }

    static func make(model: RulerModel, forecast f: Forecast) -> ArcDays {
        let today = max(1, f.cycleDay ?? model.marker ?? 1)
        let days = max(f.cycleLength, today, 1)
        var fertile: ClosedRange<Int>?
        if let w = model.fertile, w.lowerBound <= days { fertile = w.lowerBound...min(w.upperBound, days) }
        var ovulation: Int?
        if let o = model.ovulation, o <= days { ovulation = o }
        var window: ClosedRange<Int>?
        if model.next != nil, let p = model.possible {
            let hi = min(p.upperBound, days + 1 + maxTailDays)
            if p.lowerBound <= hi { window = p.lowerBound...hi }
        }
        return ArcDays(days: days, periodDays: min(model.periodDays, days), today: min(today, days),
                       fertile: fertile, ovulation: ovulation, endCap: model.next != nil, window: window)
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

    /// Übliche erste Zahl der Achse.
    static let axisStart = 20

    /// Gemeinsame Achse aller Balken in Tagen. Sie beginnt bei 20 statt 0, damit 28, 29 und 30 Tage sichtbar verschieden
    /// lang sind (Blindtest v7: vorher je etwa 1 % Unterschied); die Karte beschriftet den Anfang („ab 20“). Ist ein
    /// abgeschlossener Zyklus kürzer als 25 Tage, rückt der Anfang in 5er-Schritten nach unten (mindestens 5 Tage Luft).
    /// Ende: längster Balken plus 3 Tage, mindestens 32, höchstens 60.
    static func axis(_ bars: [CycleBar]) -> ClosedRange<Int> {
        var lo = axisStart
        if let shortest = bars.filter({ !$0.isRunning }).map(\.length).min(), shortest - 5 < lo {
            lo = max(0, (shortest - 5) / 5 * 5)
        }
        let longest = bars.map(\.length).max() ?? 0
        let hi = min(60, max(32, longest + 3))
        return lo...max(hi, lo + 10)
    }

    /// Breite des Balkens als Anteil der Achse (0 … 1); kürzer als der Achsenanfang = 0.
    static func fraction(_ days: Int, axis: ClosedRange<Int>) -> Double {
        let span = Double(max(axis.upperBound - axis.lowerBound, 1))
        return min(max(Double(days - axis.lowerBound) / span, 0), 1)
    }

    /// Genauer Durchschnitt der abgeschlossenen Zyklen (z. B. 28,8), nil ohne Zyklus. Für die Ø-Linie im Verlauf; die
    /// Zahl „Ø 29“ darüber bleibt gerundet (`CycleSummary`).
    static func mean(_ lengths: [Int]) -> Double? {
        guard !lengths.isEmpty else { return nil }
        return Double(lengths.reduce(0, +)) / Double(lengths.count)
    }

    /// Waagrechte Lage eines Werts (Tage, auch Bruchteile wie 28,8) in einer Zeile der Breite `width`: Die Achse reicht
    /// von `inset` bis `width − inset`, damit der Endpunkt (Durchmesser 2 × `inset`) mit seiner Mitte genau auf dem Wert
    /// sitzt und am Achsenende nicht abgeschnitten wird (Blindtest v9). Werte außerhalb der Achse liegen am Rand.
    static func position(_ days: Double, axis: ClosedRange<Int>, width: Double, inset: Double) -> Double {
        let span = Double(max(axis.upperBound - axis.lowerBound, 1))
        let f = min(max((days - Double(axis.lowerBound)) / span, 0), 1)
        return inset + max(0, width - 2 * inset) * f
    }

    /// Waagrechte Mitte der Beschriftung „Ø 29“ über der Ø-Linie (Blindtest v12: der Strich war unbeschriftet): genau
    /// über der Linie, aber nur so weit an den Rand, dass die Beschriftung (Breite `labelWidth`) ganz in der Zeile bleibt.
    static func labelCenter(_ x: Double, labelWidth: Double, width: Double) -> Double {
        let half = labelWidth / 2
        guard width > labelWidth else { return width / 2 }
        return min(max(x, half), width - half)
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

/// Erwartete nächste Periode aus genau einer Quelle (`Forecast.nextStart` und `Forecast.periodLength`), damit Heute,
/// Bogen, Kalender, Zeitleiste und „Was kommt“ dieselben Tage nennen (Blindtest v6: 23./24. Dez. und 5/6 Tage liefen
/// auseinander). Die Spanne `startWindow` ist nur die Unsicherheit des Beginns: als Text genannt, auf dem Bogen, im
/// Kalender und in der Zeitleiste als Punktlinie über dieselben Tage (`possibleStart`, `RulerModel.possible`).
enum NextPeriod {
    /// Erwartete Periodentage: Beginn bis Beginn + Dauer − 1 (bei Ø 5 Tagen genau 5 Tage).
    static func days(_ f: Forecast) -> ClosedRange<Date>? {
        guard let next = f.nextStart else { return nil }
        return next...CycleMath.add(max(1, f.periodLength) - 1, to: next)
    }

    /// „ca. 24. Dez.“ – dieselbe Schreibweise wie am Ende der Zeitleiste im Kalender.
    static func dateText(_ f: Forecast) -> String? {
        f.nextStart.map { T("today.ribbon.next", $0.dayMonth) }
    }

    /// Spanne des Beginns, nur wenn sie mehr als einen Tag umfasst.
    static func window(_ f: Forecast) -> ClosedRange<Date>? {
        guard let w = f.startWindow, w.lowerBound != w.upperBound else { return nil }
        return w
    }

    /// Möglicher Beginn: alle Tage der Spanne ab heute (vergangene Tage ohne Periode sind nicht mehr möglich), auch der
    /// erwartete Tag und die Tage danach. Der Kalender zeichnet sie als Punktlinie unter den Tagen, also unter dem 23.
    /// und unter den ersten Streifen-Tagen 24. und 25. – genau die Spanne „23.–25. Dez.“ auf „Heute“ (Blindtest v11:
    /// vorher nur der 23., der 25. war nicht unterscheidbar markiert).
    static func possibleStart(_ f: Forecast, today: Date) -> Set<Date> {
        guard f.nextStart != nil, let w = window(f) else { return [] }
        let t = CycleMath.day(today)
        var result = Set<Date>()
        var d = w.lowerBound
        while d <= w.upperBound {
            if d >= t { result.insert(d) }
            d = CycleMath.add(1, to: d)
        }
        return result
    }
}

/// Texte der Vorausschau auf „Heute“ aus einer Datenquelle (`Forecast`, über `NextPeriod`): eine Hauptzeile
/// („Periode in 6 Tagen · ca. 24. Dez.“ – die Tage zählen bis zu genau diesem Datum) und eine knappe Nebenzeile
/// („Spanne 23.–25. Dez. · Dauer Ø 5 Tage“), im Kinderwunsch oder während des Fensters zusätzlich das fruchtbare Fenster
/// (immer das laufende oder nächste, nie „vorbei“).
struct ForecastText {
    var main: String
    var detail: String?
    var fertile: String?

    init(_ f: Forecast, today: Date, showFertile: Bool, conceive: Bool) {
        let t = CycleMath.day(today)
        if let p = f.periodDay {
            main = T("today.periodDay", p)
            detail = f.nextStart.map { T("today.nextAfter", $0.shortDay) }
            return
        }
        if f.lateDays > 0 {
            main = f.lateDays == 1 ? T("today.late.one") : T("today.late", f.lateDays)
            detail = f.startWindow.map { T("today.expectedWas", DayRange.text($0)) }
            return
        }
        if let days = f.daysUntilNext(from: t), let date = NextPeriod.dateText(f) {
            main = T("today.next", ForecastText.relative(days), date)
        } else {
            main = "–"
        }
        var parts: [String] = []
        if let w = NextPeriod.window(f) { parts.append(T("today.window", DayRange.text(w))) }
        parts.append(T("today.duration", f.periodLength))
        detail = parts.joined(separator: " · ")
        if showFertile, let upcoming = CycleMath.upcomingFertile(f, today: t), conceive || upcoming.window.contains(t) {
            fertile = T("today.fertileWindow", DayRange.text(upcoming.window))
        }
    }

    /// „heute“, „morgen“, „in 4 Tagen“.
    static func relative(_ days: Int) -> String {
        switch days {
        case ...0: return T("today.rel.today")
        case 1: return T("today.rel.tomorrow")
        default: return T("today.inAbout", days)
        }
    }
}

/// Legende des Kalenders: nur die Arten, die im gezeigten Monat vorkommen, in fester Reihenfolge (Blindtest v7).
/// `possible`: Tage, an denen die Periode beginnen kann (ganze Spanne ab heute, Blindtest v9 und v11).
/// Die Zeitleiste der Tageskarte zählt nicht mit (Blindtest v10: „Periode (eingetragen)“ stand in der Legende, war im
/// Monat aber nirgends zu sehen).
enum CalendarLegend {
    static func kinds(period: Set<Date>, possible: Set<Date> = [], forecast: Set<Date>, fertile: Set<Date>,
                      ovulation: Set<Date>, entries: Set<Date>,
                      inMonth: (Date) -> Bool) -> [LegendItem.Kind] {
        func occurs(_ days: Set<Date>) -> Bool { days.contains(where: inMonth) }
        var result: [LegendItem.Kind] = []
        if occurs(period) { result.append(.period) }
        if occurs(possible) { result.append(.possible) }
        if occurs(forecast) { result.append(.forecast) }
        // Eisprung liegt immer in den fruchtbaren Tagen; die Raute erklärt sich nur zusammen mit dem Band.
        if occurs(fertile) { result.append(.fertile) }
        if occurs(ovulation) { result.append(.ovulation) }
        if occurs(entries) { result.append(.entry) }
        return result
    }
}

/// Kurzfassung eines Tages für „Letzte Einträge“ auf Heute. Offen stehen nur Blutung, Stimmung und Körper & Schmerzen;
/// Intimes und Persönliches (Ausfluss, Sex & Lust, Kinderwunsch-Tests, Pille, Schlaf, Verdauung, Temperatur, Notiz,
/// ausdrückliche „nein“) nur als Anzahl („+2 weitere“), Einzelheiten im Kalender (Blindtest v10: „Ausfluss: wie Eiweiß ·
/// viel Lust“ stand offen auf der Startseite).
struct EntrySummary: Equatable, Sendable {
    /// Offen gezeigte Stichworte in fester Reihenfolge.
    var shown: [String]
    /// Anzahl der nicht gezeigten Angaben.
    var hidden: Int

    /// Gruppen, deren Merkmale auf Heute offen stehen dürfen.
    static let openGroups: Set<SymptomGroup> = [.mood, .body]

    static func make(flow: Flow?, isPeriod: Bool, symptoms: Set<Symptom>, temperature: Double?, note: String,
                     declined: Int = 0) -> EntrySummary {
        var shown: [String] = []
        if let flow { shown.append(flow.title) } else if isPeriod { shown.append(T("legend.period")) }
        let ordered = Symptom.allCases.filter(symptoms.contains)
        shown += ordered.filter { openGroups.contains($0.group) }.map(\.standaloneTitle)
        var hidden = ordered.filter { !openGroups.contains($0.group) }.count + max(0, declined)
        if temperature != nil { hidden += 1 }
        if !note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { hidden += 1 }
        return EntrySummary(shown: shown, hidden: hidden)
    }

    /// „mittel · gereizt · +2 weitere“; nur Verborgenes: „1 Angabe“ bzw. „3 Angaben“.
    var text: String {
        guard !shown.isEmpty else {
            if hidden == 0 { return "" }
            return hidden == 1 ? T("today.entries.one") : T("today.entries.count", hidden)
        }
        var parts = shown
        if hidden > 0 { parts.append(T("today.entries.more", hidden)) }
        return parts.joined(separator: " · ")
    }
}
