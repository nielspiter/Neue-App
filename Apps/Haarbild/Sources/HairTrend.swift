import Foundation

/// Wann eine Veränderung als sicher gilt.
///
/// Die Einschätzung schwankt von Foto zu Foto. Ein einzelner Check sagt deshalb nie „lichter“ oder „dichter“. Verglichen wird
/// immer mit dem Startbild (gemittelt mit dem zweiten Check), und erst mehrere passende Checks in Folge bestätigen etwas:
/// je kleiner der Unterschied, desto mehr. Die Grenzen sind gerechnet, nicht gemessen: Bei unverändertem Haar bleibt die
/// Falschmeldung im halben Jahr (sieben Checks) unter 10 %, auch bei der stärksten angenommenen Streuung (0,75 je Bereich,
/// 0,5 gemeinsames Licht). Nach einer Messung mit echten Doppelfotos neu festlegen. Prüfung: `BestaetigungTests`.
extension HairMath {
    /// So viele passende Checks in Folge, und so weit müssen sie im Mittel abweichen.
    struct Proof {
        let checks: Int
        let mean: Double
    }

    /// Gegen das Mittel aus Startbild und zweitem Check.
    static let proofs = [Proof(checks: 2, mean: 3), Proof(checks: 3, mean: 2.5), Proof(checks: 4, mean: 2)]
    /// Gegen das Startbild allein: strenger, weil ein einzelnes Foto stärker schwankt.
    static let startProofs = [Proof(checks: 2, mean: 4), Proof(checks: 3, mean: 3.3), Proof(checks: 4, mean: 3)]

    /// Stand eines Bereichs nach einer Reihe von Terminen.
    struct Track: Equatable {
        /// Bezug: Startbild, ab dem zweiten Check das Mittel der ersten beiden.
        let reference: Double
        /// Bestätigte Richtung seit dem Startbild.
        let trend: Trend
        /// Dichte, von der die gezeigte Stufe kommt: der Bezug oder das Mittel der bestätigenden Checks.
        let anchor: Double
        /// Der letzte Termin weicht ab, bestätigt ist aber noch nichts.
        let isPending: Bool
        let level: DensityLevel

        /// Bestätigte Abweichung vom Bezug, mit Vorzeichen.
        var change: Double { trend == .up || trend == .down ? anchor - reference : 0 }
    }

    /// - Parameter values: Dichte eines Bereichs je Termin, ältester zuerst.
    static func track(_ values: [Double]) -> Track? {
        guard let start = values.first else { return nil }
        let reference = values.count > 1 ? (start + values[1]) / 2 : start
        var trend = Trend.stable
        var anchor = reference
        for end in values.indices.dropFirst(2) {
            let last = (values[end - 1] + values[end]) / 2
            if let direction = proven(values, upTo: end, reference: reference) {
                // Schon bestätigt: Die Stufe wandert erst weiter, wenn der Unterschied wieder deutlich ist.
                if trend != direction || abs(last - anchor) >= 1.5 { anchor = last }
                trend = direction
            } else if trend != .stable, returned(values[end - 1] - reference, trend), returned(values[end] - reference, trend) {
                trend = .stable
                anchor = reference
            }
        }
        // Gegen das Startbild allein zählt eine Abweichung erst, wenn auch der Check davor so weit weg lag.
        let latest = values[values.count - 1], before = values[max(values.count - 2, 0)]
        let fromStart = Self.trend(latest - start)
        let isPending = trend == .stable && values.count > 1
            && (Self.trend(latest - reference) != .stable
                || (fromStart != .stable && (values.count == 2 || Self.trend(before - start) == fromStart)))
        let first = DensityLevel(start), now = DensityLevel(anchor)
        let level = trend == .down ? min(first, now) : trend == .up ? max(first, now) : first
        return Track(reference: reference, trend: trend, anchor: anchor, isPending: isPending, level: level)
    }

    /// Wieder in der Nähe des Bezugs oder darüber hinaus.
    private static func returned(_ deviation: Double, _ trend: Trend) -> Bool {
        trend == .down ? Self.trend(deviation) != .down : Self.trend(deviation) != .up
    }

    private static func proven(_ values: [Double], upTo end: Int, reference: Double) -> Trend? {
        // Das zweite Foto steckt im Bezug und kann ihm gegenüber nichts bestätigen.
        for (list, base, first) in [(proofs, reference, 2), (startProofs, values[0], 1)] {
            for proof in list where end - proof.checks + 1 >= first {
                let deviations = values[(end - proof.checks + 1)...end].map { $0 - base }
                let mean = deviations.reduce(0, +) / Double(proof.checks)
                guard abs(mean) >= proof.mean - 0.001 else { continue }
                let direction: Trend = mean < 0 ? .down : .up
                if deviations.allSatisfy({ trend($0) == direction }) { return direction }
            }
        }
        return nil
    }

    /// Alles, was nach einem Check gilt: Urteil, Stufen und Startbild. Die eine Quelle für jede Ansicht, Abzeichen und Bericht.
    struct State {
        let change: Change
        let levels: [HairZone: DensityLevel]
        /// Bestätigter Stand je Bereich der laufenden Reihe.
        let tracks: [HairZone: Track]
        /// Stelle des Startbildes in der Liste; `nil`, solange es keines gibt.
        let start: Int?
        /// Termine mit sicherer Aufnahme seit dem Startbild (Checks innerhalb von zwei Wochen zählen als einer).
        let appointments: Int
    }

    private struct Appointment {
        let date: Date
        var values: [HairZone: [Double]]

        func value(_ zone: HairZone) -> Double? {
            guard let list = values[zone], !list.isEmpty else { return nil }
            return list.reduce(0, +) / Double(list.count)
        }
    }

    /// - Parameter entries: in zeitlicher Reihenfolge (älteste zuerst). Rückgabe: ein Stand je Eintrag.
    static func states(_ entries: [LevelEntry]) -> [State] {
        var result: [State] = []
        var series: [Appointment] = []
        var start: Int?
        for (index, entry) in entries.enumerated() {
            if entry.counts, entry.startsNew {
                series = []
                start = nil
            }
            let isSure = entry.counts && entry.analysis.isSure
            /// Bereiche, die schon vor diesem Check zu sehen waren, mit dem Wert des Termins, zu dem er gehört.
            let earlier = Set(HairZone.allCases.filter { zone in series.contains { $0.value(zone) != nil } })
            var probed: [HairZone: Double] = [:]
            if isSure {
                if start == nil { start = index }
                var values: [HairZone: [Double]] = [:]
                for zone in HairZone.allCases { values[zone] = entry.analysis.density(zone).map { [$0] } }
                if let last = series.last, isTooSoon(last: last.date, now: entry.date) {
                    // Gegenprobe nach wenigen Tagen: derselbe Termin, sie bestätigt nichts.
                    for zone in HairZone.allCases { probed[zone] = last.value(zone) }
                    series[series.count - 1].values.merge(values) { $0 + $1 }
                } else {
                    series.append(Appointment(date: entry.date, values: values))
                }
            }
            var tracks: [HairZone: Track] = [:]
            for zone in HairZone.allCases { tracks[zone] = track(series.compactMap { $0.value(zone) }) }
            var levels: [HairZone: DensityLevel] = [:]
            for zone in HairZone.allCases {
                if entry.counts, entry.analysis.density(zone) == nil { continue }
                // Noch kein Startbild: die eigene Schätzung, aber sie zählt nicht.
                levels[zone] = tracks[zone]?.level ?? entry.analysis.density(zone).map(DensityLevel.init)
            }
            let verdict = entry.counts && (start == index || entry.startsNew) ? Change(verdict: .first)
                : Self.change(entry, isSure: isSure, earlier: earlier, probed: probed, tracks: tracks)
            result.append(State(change: verdict, levels: levels, tracks: tracks, start: start, appointments: series.count))
        }
        return result
    }

    private static func change(_ entry: LevelEntry, isSure: Bool, earlier: Set<HairZone>, probed: [HairZone: Double],
                               tracks: [HairZone: Track]) -> Change {
        guard entry.counts else { return Change(verdict: .notComparable) }
        // Noch gar kein Startbild: Das hier bestätigt nichts.
        if earlier.isEmpty { return Change(verdict: .pending) }
        let seen = HairZone.allCases.filter { earlier.contains($0) && entry.analysis.density($0) != nil }
        if seen.isEmpty { return Change(verdict: .notComparable) }
        if !isSure { return Change(verdict: .pending, trends: Dictionary(uniqueKeysWithValues: seen.map { ($0, .unsure) })) }
        var trends: [HairZone: Trend] = [:]
        for zone in seen {
            guard let track = tracks[zone], let own = entry.analysis.density(zone) else { continue }
            // Weicht die Gegenprobe vom Foto weniger Tage vorher ab, liegt es an der Aufnahme: ebenfalls unsicher.
            let differs = probed[zone].map { trend(own - $0) != .stable } ?? false
            trends[zone] = track.isPending || (track.trend == .stable && differs) ? .unsure : track.trend
        }
        let changed = seen.filter { trends[$0] == .up || trends[$0] == .down }
        guard var strongest = changed.first else {
            let open = seen.filter { trends[$0] == .unsure }
            return Change(verdict: open.isEmpty ? .unchanged : .pending, zone: open.count == 1 ? open[0] : nil, trends: trends)
        }
        func size(_ zone: HairZone) -> Double { tracks[zone]?.change ?? 0 }
        for zone in changed.dropFirst() {
            let new = abs(size(zone)), best = abs(size(strongest))
            if new > best || (new == best && size(zone) < 0 && size(strongest) > 0) { strongest = zone }
        }
        let isDown = size(strongest) < 0
        let everywhere = seen.count > 1 && changed.count == seen.count && changed.allSatisfy { (size($0) < 0) == isDown }
        return Change(verdict: isDown ? .thinner : .denser, zone: everywhere ? nil : strongest, trends: trends)
    }

    // MARK: Ein Check mit seiner Geschichte

    private struct Dated {
        let check: HairCheck
        let entry: LevelEntry
    }

    /// Auswertbare Checks, ältester zuerst.
    private static func dated(_ checks: [HairCheck]) -> [Dated] {
        checks.sorted { $0.date < $1.date }.compactMap { check in entries([check]).first.map { Dated(check: check, entry: $0) } }
    }

    /// Alles bis zu diesem Check, er selbst zuletzt.
    private static func history(of check: HairCheck, in checks: [HairCheck]) -> [Dated] {
        dated(checks.filter { $0 !== check && $0.date <= check.date }) + dated([check])
    }

    static func state(of check: HairCheck, in checks: [HairCheck]) -> State? {
        check.isImported ? nil : states(history(of: check, in: checks).map(\.entry)).last
    }

    /// Ein Check mit allem, was Heute, Vergleich und Detailseite davon zeigen.
    struct Story {
        let levels: [HairZone: DensityLevel]
        /// Stufen beim gezeigten älteren Check; leer, wenn es keinen gibt oder nicht verglichen werden darf.
        let previous: [HairZone: DensityLevel]
        let change: Change
        /// Der ältere Check, der daneben liegt: bei einer Veränderung (auch einer unsicheren) das Startbild, sonst der letzte belastbare.
        let previousCheck: HairCheck?
        /// Startbild der laufenden Reihe, wenn es nicht dieser Check selbst ist.
        var startCheck: HairCheck?
        /// Neues Startbild nach Schneiden, Färben oder Rasieren.
        var startsNew = false
        /// Sichere Termine seit dem Startbild, dieser eingeschlossen.
        var appointments = 0

        var verdict: Verdict { change.verdict }
        var previousDate: Date? { previousCheck?.date }
        /// Fotos dürfen aneinandergelegt werden (Naht); sonst stehen sie getrennt nebeneinander.
        var isComparable: Bool { previousCheck != nil && verdict != .notComparable && verdict != .first }

        /// Überschrift, überall gleich.
        var title: String { startsNew ? T("verdict.newStart") : change.title }
        var short: String { startsNew ? T("verdict.newStart.short") : verdict.short }
    }

    /// - Parameter earlier: alle Checks vor dem letzten Eintrag.
    private static func story(_ earlier: [Dated], _ entry: LevelEntry) -> Story? {
        let all = states(earlier.map(\.entry) + [entry])
        guard let state = all.last else { return nil }
        let isFirst = state.change.verdict == .first
        let start = state.start.flatMap { $0 < earlier.count ? $0 : nil }
        let last = earlier.lastIndex { $0.entry.counts }
        let shown: Int?
        switch state.change.verdict {
        case .thinner, .denser, .pending: shown = start ?? last
        case .unchanged, .notComparable: shown = last
        // Nach einem neuen Startbild gehört Älteres nicht mehr zur Reihe.
        case .first: shown = nil
        }
        let old = state.change.verdict == .notComparable ? nil : shown
        return Story(levels: state.levels, previous: old.map { all[$0].levels } ?? [:], change: state.change,
                     previousCheck: shown.map { earlier[$0].check }, startCheck: isFirst ? nil : start.map { earlier[$0].check },
                     startsNew: entry.startsNew && entry.counts, appointments: state.appointments)
    }

    static func story(of check: HairCheck, in checks: [HairCheck]) -> Story? {
        let list = history(of: check, in: checks)
        guard let own = list.last, own.check === check else { return nil }
        return story(Array(list.dropLast()), own.entry)
    }

    /// Dasselbe für ein neues Ergebnis, das noch nicht gespeichert ist. `history` enthält es nicht.
    /// - Parameters:
    ///   - changed: Seit dem letzten Mal geschnitten, gefärbt oder rasiert: kein Vergleich mit früher.
    ///   - restarts: Dieser Check wird neues Startbild.
    ///   - rejected: Als Startbild nicht gut genug, wird ohne Vergleich gesichert.
    static func story(new analysis: HairAnalysis, date: Date, history: [HairCheck], changed: Bool = false,
                      restarts: Bool = false, rejected: Bool = false) -> Story {
        let counts = analysis.countsForTrend && !rejected && (!changed || restarts)
        let entry = LevelEntry(date: date, analysis: analysis, counts: counts, startsNew: restarts)
        return story(dated(history.filter { $0.date < date }), entry)
            ?? Story(levels: [:], previous: [:], change: Change(verdict: .notComparable), previousCheck: nil)
    }

    /// Gibt es schon ein Startbild? Sonst wird das nächste Foto so streng geprüft wie eines.
    static func hasStart(_ checks: [HairCheck]) -> Bool { states(dated(checks).map(\.entry)).last?.start != nil }

    // MARK: Zwei frei gewählte Checks

    /// Liegt zwischen den beiden ein neues Startbild? Dann passen die Fotos nicht aneinander.
    static func crossesNewStart(_ before: HairCheck, _ after: HairCheck, in checks: [HairCheck]) -> Bool {
        checks.contains { $0.startsNew && $0.date > before.date && $0.date <= after.date }
    }

    /// Richtung eines Bereichs zwischen zwei Checks, aus denselben bestätigten Ständen wie das Urteil.
    static func pairTrend(_ before: HairCheck, _ after: HairCheck, zone: HairZone, in checks: [HairCheck]) -> Trend? {
        guard before.countsForTrend, after.countsForTrend, !crossesNewStart(before, after, in: checks),
              before.density(zone) != nil, after.density(zone) != nil else { return nil }
        guard before.isSure, after.isSure, let old = state(of: before, in: checks)?.tracks[zone],
              let new = state(of: after, in: checks)?.tracks[zone] else { return .unsure }
        let moved = trend(new.change - old.change)
        return moved == .stable && (old.isPending || new.isPending) ? .unsure : moved
    }

    /// Vorschlag für den Vergleich einer Zone: das älteste und das neueste Foto dieser Zone.
    /// Belastbare und eingelesene Fotos zuerst, sonst alle mit Foto. Nach einem neuen Startbild zuerst die laufende Reihe.
    /// `nil`, wenn es keine zwei gibt.
    static func comparePair(_ checks: [HairCheck], zone: HairZone) -> (before: HairCheck, after: HairCheck)? {
        let all = checks.filter { $0.zonePhoto(zone) != nil }.sorted { $0.date < $1.date }
        let good = all.filter { $0.countsForTrend || $0.isImported }
        let restart = checks.filter(\.startsNew).map(\.date).max()
        let current = good.filter { check in restart.map { check.date >= $0 } ?? true }
        let list = current.count >= 2 ? current : good.count >= 2 ? good : all
        guard list.count >= 2, let first = list.first, let last = list.last else { return nil }
        return (first, last)
    }

    /// Unter „lichter“ oder „noch unsicher“ steht bei einer laufenden Behandlung der Rat, nichts eigenmächtig zu beenden.
    static func showsTreatmentNote(_ verdict: Verdict, treatments: [Treatment], plan: HairPlan?) -> Bool {
        guard verdict == .thinner || verdict == .pending else { return false }
        return treatments.contains(where: \.isActive) || plan?.currentCare.contains("doctor") == true
    }
}
