import Foundation

// Reine Rechnungen und Texte für Heute, Kalender und Verlauf. Ohne Oberfläche, damit sie getestet werden können.

/// Ein Stiel im Verlauf: abgeschlossener (oder laufender) Zyklus.
struct CycleBar: Equatable, Identifiable, Sendable {
    var start: Date
    /// Länge in Tagen; beim laufenden Zyklus die bisherigen Tage.
    var length: Int
    var periodLength: Int
    var isRunning: Bool
    var verdict = CycleVerdict.counts
    var isConfirmed = false
    /// Dauer der Periode nicht bekannt.
    var isLengthUnknown = false
    /// Beginn der nächsten Periode.
    var next: Date?
    var id: Date { start }

    /// Vermutlich fehlt eine eingetragene Periode (Lücke). Zählt nicht im Durchschnitt.
    var isGap: Bool { !isRunning && verdict == .looksMissing }
    /// Lang, zählt aber mit, weil es sich wiederholt oder zu den eigenen Zyklen passt. Bestätigt hat es niemand.
    var isUnconfirmedLong: Bool { !isRunning && verdict == .counts && !isConfirmed && length > CycleMath.gapThreshold }

    /// Genauer Durchschnitt der abgeschlossenen Zyklen (z. B. 28,8), nil ohne Zyklus.
    static func mean(_ lengths: [Int]) -> Double? {
        guard !lengths.isEmpty else { return nil }
        return Double(lengths.reduce(0, +)) / Double(lengths.count)
    }

    /// Aus den Zeilen des Verlaufs (neueste zuerst), laufender Zyklus mit den Tagen bis `today`.
    static func make(rows: [CycleReport.Row], today: Date) -> [CycleBar] {
        rows.map { row in
            let running = row.cycleLength == nil
            let length = row.cycleLength ?? max(1, CycleMath.days(from: row.start, to: today) + 1)
            return CycleBar(start: row.start, length: length, periodLength: min(row.periodLength, length), isRunning: running,
                            verdict: row.judged, isConfirmed: row.isConfirmed, isLengthUnknown: row.isLengthUnknown, next: row.next)
        }
    }
}

/// Maßstab des Beets im Verlauf: gleiche Höhe je Tag für alle Stiele, ab null, nie eine gekürzte Achse.
struct BedScale: Equatable, Sendable {
    /// Punkte je Tag.
    let perDay: CGFloat
    /// Höhe des höchsten Stiels.
    let tallest: CGFloat

    static let usual: CGFloat = 7.6
    static let maxHeight: CGFloat = 230

    init(_ lengths: [Int]) {
        let longest = CGFloat(max(1, lengths.max() ?? 1))
        perDay = min(Self.usual, Self.maxHeight / longest)
        tallest = longest * perDay
    }

    func height(_ days: Double) -> CGFloat { CGFloat(days) * perDay }
}

/// „Periode hat begonnen“ ist nur um den erwarteten Beginn hervorgehoben (±3 Tage um das Beginn-Fenster), sonst eine
/// ruhige zweite Handlung. Während einer laufenden Periode und ohne Vorausschau nie hervorgehoben.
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
    static func upcomingFertile(_ f: Forecast, today: Date) -> (window: ClosedRange<Date>, ovulation: Date?)? {
        guard f.lateDays == 0, let next = f.nextStart, let fertile = f.fertile else { return nil }
        let t = day(today)
        if fertile.upperBound >= t { return (fertile, f.ovulation) }
        for k in 1...PossibleStarts.cycles {
            guard let window = fertileWindow(next: next, cycle: f.cycleLength, recent: f.recentCycles, ahead: k) else { return nil }
            if window.upperBound >= t { return (window, f.ovulation.map { add(k * f.cycleLength, to: $0) }) }
        }
        return nil
    }
}

/// Was bei Überfälligkeit dazu gesagt wird: erst Gründe, dann ein vergessener Eintrag, dann der Rat zum Arzt.
enum LateText {
    static func make(_ f: Forecast) -> String {
        if f.suggestsDoctor { return T("today.late.doctor") }
        if f.mayMissEntry { return T("today.late.missing", f.cycleDay ?? f.lateDays) }
        return T("phase.late.d")
    }
}

/// Zeichen im Kalender. Eingetragenes zählt vor Geschätztem.
struct CalendarMark: Equatable, Sendable {
    enum Kind: Equatable, Sendable { case none, period(Flow?), likely, possible, fertile }
    var kind: Kind = .none
    var hasEntry = false
    /// Der Tag ist geschätzt fruchtbar und nicht eingetragen, auch wenn zugleich die Periode beginnen könnte: Dann liegen
    /// beide Zeichen übereinander.
    var isFertile = false

    static func make(isPeriod: Bool, flow: Flow?, isLikely: Bool, isPossible: Bool, isFertile: Bool, hasEntry: Bool) -> CalendarMark {
        var mark = CalendarMark(kind: .none, hasEntry: hasEntry)
        if isPeriod || flow == .spotting {
            mark.kind = .period(flow)
        } else if isLikely {
            mark.kind = .likely
        } else if isPossible {
            mark.kind = .possible
        } else if isFertile {
            mark.kind = .fertile
        }
        if case .period = mark.kind {} else { mark.isFertile = isFertile }
        return mark
    }
}

/// Zusammenhängende Tage in einer Kalenderwoche (Spalten 0 bis 6), für die Flächen der Periode und der fruchtbaren Tage.
struct WeekRun: Equatable, Sendable {
    var first: Int
    var last: Int
    /// Geht in der Woche davor oder danach weiter: Dort bleibt das Ende offen.
    var continuesBefore = false
    var continuesAfter = false

    /// `days`: neun Tage, der Sonntag davor, Montag bis Sonntag, der Montag danach.
    static func make(_ days: [Bool]) -> [WeekRun] {
        guard days.count == 9 else { return [] }
        var runs: [WeekRun] = []
        for column in 0..<7 where days[column + 1] {
            if let last = runs.last, last.last == column - 1 {
                runs[runs.count - 1].last = column
            } else {
                runs.append(WeekRun(first: column, last: column))
            }
        }
        if days[0], let first = runs.first, first.first == 0 { runs[0].continuesBefore = true }
        if days[8], let last = runs.last, last.last == 6 { runs[runs.count - 1].continuesAfter = true }
        return runs
    }
}

/// Muster vor der Periode (Premium): je Beschwerde, in welchen Zyklen sie in den Tagen vor der Periode notiert war.
struct PatternModel: Equatable, Sendable {
    struct Row: Equatable, Identifiable, Sendable {
        let symptom: Symptom
        /// Je Zyklus: so viele Tage vor der Periode war sie zuletzt notiert, nil = nicht notiert.
        let days: [Int?]
        var count: Int { days.compactMap { $0 }.count }
        var id: String { symptom.rawValue }
    }

    /// Beginn der gezählten Zyklen, ältester zuerst.
    var starts: [Date]
    /// Beschwerden, häufigste zuerst.
    var rows: [Row]
    /// Wohlbefinden, für sich.
    var wellbeing: [Row] = []

    /// Gezählt werden nur ganze Zyklen, in denen es vor der nächsten Periode schon Einträge gab.
    static func make(values: [DayValue], periods: [PeriodSpan], days: Int, limit: Int, top: Int = 4) -> PatternModel {
        let sorted = periods.sorted { $0.start < $1.start }
        guard let firstEntry = values.map(\.day).min() else { return PatternModel(starts: [], rows: []) }
        let cycles = zip(sorted, sorted.dropFirst()).filter { firstEntry < $0.1.start }.suffix(limit)
        var found: [Symptom: [Int?]] = [:]
        for (index, cycle) in cycles.enumerated() {
            let onset = cycle.1.start, from = CycleMath.add(-days, to: onset)
            for v in values where v.day >= from && v.day < onset {
                let before = CycleMath.days(from: v.day, to: onset)
                for s in v.symptoms where s.isPattern {
                    var list = found[s] ?? Array(repeating: nil, count: cycles.count)
                    list[index] = min(before, list[index] ?? before)
                    found[s] = list
                }
            }
        }
        let rows = found.map { Row(symptom: $0.key, days: $0.value) }
            .sorted { $0.count != $1.count ? $0.count > $1.count : $0.symptom.rawValue < $1.symptom.rawValue }
        return PatternModel(starts: cycles.map { $0.0.start }, rows: Array(rows.filter { !$0.symptom.isWellbeing }.prefix(top)),
                            wellbeing: rows.filter { $0.symptom.isWellbeing })
    }
}

/// Ein Satz nach dem Eintrag, nur aus den eigenen Einträgen: wie oft war das an diesem Zyklustag schon so notiert.
/// Zählt nur, was eingetragen ist, und nennt nie Tests, Sex, Pille oder Ausfluss. Keine Diagnose.
struct EntryEcho: Equatable, Sendable {
    enum Kind: Equatable, Sendable {
        /// `symptom` nil = Blutung. `count` von `base` Zyklen hatten es an Zyklustag `day`.
        case often(symptom: Symptom?, day: Int, count: Int, base: Int)
        case tooFew(base: Int)
        case noCycleDay
    }

    var kind: Kind

    /// So viele Zyklen braucht ein Vergleich, so viele zählen höchstens.
    static let minCycles = 3
    static let maxCycles = 12

    /// nil: Der Eintrag enthält nichts, das sich vergleichen lässt. `values` enthält den gespeicherten Tag schon.
    static func make(saved: DayValue, values: [DayValue], periods: [PeriodSpan], today: Date) -> EntryEcho? {
        let symptoms = Symptom.allCases.filter { saved.symptoms.contains($0) && $0.isPattern }
        guard !symptoms.isEmpty || saved.isPeriod else { return nil }
        let sorted = periods.sorted { $0.start < $1.start }
        guard let start = sorted.last(where: { $0.start <= saved.day })?.start else { return EntryEcho(kind: .noCycleDay) }
        let day = CycleMath.days(from: start, to: saved.day) + 1
        guard day <= CycleMath.validCycle.upperBound else { return EntryEcho(kind: .noCycleDay) }
        // Am ersten Tag beginnt jede Periode: Das zu zählen, sagt nichts.
        if symptoms.isEmpty, day == 1 { return nil }

        // Je Zyklus der Eintrag an diesem Zyklustag (nil = an dem Tag nichts notiert).
        var cycles: [DayValue?] = []
        for (i, span) in sorted.enumerated() {
            let next: Date? = i + 1 < sorted.count ? sorted[i + 1].start : nil
            let target = CycleMath.add(day - 1, to: span.start)
            // Der Zyklus war kürzer, oder der Tag kommt erst noch.
            if let next, target >= next { continue }
            if target > CycleMath.day(today) { continue }
            let inside = values.filter { v in v.day >= span.start && (next.map { v.day < $0 } ?? true) }
            // Beschwerden: nur Zyklen, in denen überhaupt welche notiert wurden.
            if !symptoms.isEmpty, !inside.contains(where: { $0.symptoms.contains(where: \.isPattern) }) { continue }
            cycles.append(inside.first { $0.day == target })
        }
        cycles = Array(cycles.suffix(maxCycles))
        guard cycles.count >= minCycles else { return EntryEcho(kind: .tooFew(base: cycles.count)) }

        var best: Symptom?
        var count = 0
        for symptom in symptoms {
            let n = cycles.filter { $0?.symptoms.contains(symptom) == true }.count
            if n > count {
                best = symptom
                count = n
            }
        }
        if symptoms.isEmpty { count = cycles.filter { $0?.isPeriod == true }.count }
        return EntryEcho(kind: .often(symptom: best, day: day, count: count, base: cycles.count))
    }

    var text: String {
        switch kind {
        case let .often(symptom?, day, count, base): return T("echo.symptom", symptom.standaloneTitle.sentenceStart, day, count, base)
        case let .often(.none, day, count, base): return T("echo.bleeding", day, count, base)
        case let .tooFew(base): return T("echo.tooFew", Self.minCycles, base)
        case .noCycleDay: return T("echo.noDay")
        }
    }
}

/// „Wie gestern“: die Angaben, die sich oft wiederholen, mit einem Tipp übernehmen. Nie Blutung, Tests, Sex, Pille,
/// Temperatur oder Notiz: Die gehören zu genau einem Tag.
struct RepeatSuggestion: Equatable, Sendable {
    var day: Date
    var symptoms: [Symptom]

    static let groups = SymptomGroup.complaints

    /// Letzter Eintrag vor `day` mit solchen Angaben, höchstens `maxAge` Tage alt.
    static func make(values: [DayValue], before day: Date, maxAge: Int = 14) -> RepeatSuggestion? {
        let d = CycleMath.day(day)
        let last = values.filter { v in
            v.day < d && CycleMath.days(from: v.day, to: d) <= maxAge && v.symptoms.contains { groups.contains($0.group) }
        }.max { $0.day < $1.day }
        guard let last else { return nil }
        return RepeatSuggestion(day: last.day, symptoms: Symptom.allCases.filter { last.symptoms.contains($0) && groups.contains($0.group) })
    }

    /// Übernehmen: ergänzt, was noch fehlt. Schon Gewähltes bleibt; ein Gegenstück dazu kommt nicht dazu.
    func apply(to draft: inout EntryDraft) {
        for s in symptoms where !draft.symptoms.contains(s) {
            if let opposite = s.opposite, draft.symptoms.contains(opposite) { continue }
            draft.toggle(s)
        }
    }

    func isTaken(by draft: EntryDraft) -> Bool {
        symptoms.allSatisfy { s in
            draft.symptoms.contains(s) || s.opposite.map(draft.symptoms.contains) == true
        }
    }

    var text: String { symptoms.map(\.standaloneTitle).joined(separator: ", ") }
}

/// Kurzfassung eines Tages auf „Heute“. Offen stehen Blutung, Stimmung, Körper und Schlaf; Intimes (Ausfluss, Sex, Tests,
/// Pille, Verdauung, Temperatur, Notiz, ausdrückliche „nein“) wird nie genannt.
struct EntrySummary: Equatable, Sendable {
    /// Offen gezeigte Stichworte in fester Reihenfolge.
    var shown: [String]
    /// Anzahl der nicht gezeigten Angaben.
    var hidden: Int

    static let openGroups: Set<SymptomGroup> = [.mood, .body, .sleep]
    static let maxShown = 3

    static func make(_ v: DayValue) -> EntrySummary {
        var shown: [String] = []
        if let flow = v.flow { shown.append(flow.title) } else if v.isPeriod { shown.append(T("legend.period")) }
        let ordered = Symptom.allCases.filter(v.symptoms.contains)
        shown += ordered.filter { openGroups.contains($0.group) }.map(\.standaloneTitle)
        var hidden = ordered.filter { !openGroups.contains($0.group) }.count + v.declined.count
        if v.temperature != nil { hidden += 1 }
        if !v.note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty { hidden += 1 }
        return EntrySummary(shown: shown, hidden: hidden)
    }

    /// „müde, gereizt, Heißhunger“ (höchstens drei); nur Verborgenes: „vertraulicher Eintrag“.
    var line: String {
        guard !shown.isEmpty else { return hidden == 0 ? "" : T("today.entry.private") }
        return shown.prefix(Self.maxShown).joined(separator: ", ")
    }
}
