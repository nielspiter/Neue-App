import Foundation

/// Wann eine Veränderung als sicher gilt.
///
/// Die Einschätzung schwankt von Foto zu Foto. Ein einzelner Check sagt deshalb nie „lichter“ oder „dichter“. Verglichen werden
/// Gruppen: ab dem vierten Check die ersten zwei gegen die letzten zwei, ab dem sechsten die ersten drei gegen die letzten drei.
/// Ein Ausreißer allein darf nichts melden, deshalb zählt nicht nur das Mittel, sondern auch, ob die einzelnen Checks beider
/// Gruppen paarweise zueinander passen. Die Grenzen sind gerechnet, nicht gemessen (Zahlen: APP.md). Nach einer Messung mit
/// echten Doppelfotos neu festlegen. Prüfung: `BestaetigungTests`.
extension HairMath {
    /// Vergleich zweier gleich großer Gruppen.
    struct Proof {
        /// So viele Checks am Anfang und am Ende.
        let checks: Int
        /// So weit liegen die Mittel mindestens auseinander.
        let mean: Double
        /// So viele der Paare (jeder frühe mit jedem späten Check) liegen mindestens um `step` auseinander …
        let pairs: Int
        let step: Double
        /// … und kein einziges weniger als das.
        let least: Double
    }

    static let proofs = [Proof(checks: 2, mean: 3, pairs: 4, step: 2.5, least: 2.5), Proof(checks: 3, mean: 2, pairs: 6, step: 1.5, least: 0)]
    /// Sprung gleich nach dem Startbild: Das erste Foto allein ist ein schwacher Bezug, deshalb nur bei einem sehr großen Unterschied.
    /// Alles darunter bleibt offen und wird genannt (`Track.isStartApart`).
    static let startProof = (checks: 3, mean: 5.5)
    /// Ab diesem Abstand vom Mittel aller späteren Checks gilt das Startbild als Ausnahme.
    static let startApart = 2.0
    /// Ab diesem Abstand heißt es „deutlich lichter“, darunter „etwas lichter“.
    static let strongLoss = 3.0
    static func isStrongLoss(_ change: Double) -> Bool { change <= -strongLoss + 0.001 }
    /// Ab so vielen sicheren Checks kann Haarbild überhaupt etwas melden.
    static let firstVerdict = 4

    /// Stand eines Bereichs nach einer Reihe von Terminen.
    struct Track: Equatable {
        /// Bezug: Startbild, ab dem zweiten Check das Mittel der ersten beiden; nach einer Bestätigung die Gruppe, gegen die sie gilt.
        let reference: Double
        /// Bestätigte Richtung seit dem Startbild.
        let trend: Trend
        /// Dichte, von der die gezeigte Stufe kommt: der Bezug oder das Mittel der bestätigenden Checks.
        let anchor: Double
        /// Der letzte Termin weicht ab, bestätigt ist aber noch nichts.
        let isPending: Bool
        /// Das Startbild weicht vom Mittel aller Checks danach ab: Haar oder Foto, das lässt sich nicht unterscheiden.
        let isStartApart: Bool
        let level: DensityLevel
        /// Wert des Startbilds.
        let start: Double

        /// „Deutlich lichter“: ab drei Punkten gegen den Bezug oder gegen das Startbild. Neben „sehr licht“ steht nie „etwas“.
        var isStrong: Bool { trend == .down && (isStrongLoss(change) || isStrongLoss(anchor - start) || level == .veryThin) }

        /// Bestätigte Abweichung vom Bezug, mit Vorzeichen.
        var change: Double { trend == .up || trend == .down ? anchor - reference : 0 }
    }

    /// - Parameter values: Dichte eines Bereichs je Termin, ältester zuerst.
    static func track(_ values: [Double]) -> Track? {
        guard let start = values.first else { return nil }
        var reference = values.count > 1 ? (start + values[1]) / 2 : start
        var trend = Trend.stable
        var anchor = reference
        for end in values.indices.dropFirst(2) {
            if let proof = proven(Array(values[...end])) {
                // Schon bestätigt: Die Stufe wandert erst weiter, wenn der Unterschied wieder deutlich ist.
                if trend != proof.trend || abs(proof.late - anchor) >= 1.5 {
                    anchor = proof.late
                    reference = proof.early
                }
                trend = proof.trend
            } else if trend != .stable, returned(values[end - 1] - reference, trend), returned(values[end] - reference, trend) {
                trend = .stable
                reference = (start + values[1]) / 2
                anchor = reference
            }
        }
        // Gegen das Startbild allein zählt eine Abweichung erst, wenn auch der Check davor so weit weg lag.
        let latest = values[values.count - 1], before = values[max(values.count - 2, 0)]
        let fromStart = Self.trend(latest - start)
        let isPending = trend == .stable && values.count > 1
            && (Self.trend(latest - reference) != .stable
                || (fromStart != .stable && (values.count == 2 || Self.trend(before - start) == fromStart)))
        // Am Mittel gemessen: Ein einzelner höherer Wert darf einen Sprung nicht verdecken.
        let later = values.dropFirst()
        let isStartApart = trend == .stable && values.count >= firstVerdict
            && abs(later.reduce(0, +) / Double(later.count) - start) >= startApart - 0.001
        let first = DensityLevel(start), now = DensityLevel(anchor)
        let level = trend == .down ? min(first, now) : trend == .up ? max(first, now) : first
        return Track(reference: reference, trend: trend, anchor: anchor, isPending: isPending, isStartApart: isStartApart, level: level, start: start)
    }

    /// Wieder in der Nähe des Bezugs oder darüber hinaus.
    private static func returned(_ deviation: Double, _ trend: Trend) -> Bool {
        trend == .down ? Self.trend(deviation) != .down : Self.trend(deviation) != .up
    }

    /// Bestätigt die Reihe bis hierher eine Richtung? Dazu die Mittel beider Gruppen.
    private static func proven(_ values: [Double]) -> (trend: Trend, early: Double, late: Double)? {
        func mean(_ list: [Double]) -> Double { list.reduce(0, +) / Double(list.count) }
        for proof in proofs.reversed() where values.count >= proof.checks * 2 {
            let first = Array(values.prefix(proof.checks)), last = Array(values.suffix(proof.checks))
            let early = mean(first), late = mean(last)
            guard abs(late - early) >= proof.mean - 0.001 else { continue }
            let sign = late < early ? -1.0 : 1.0
            let gaps = first.flatMap { old in last.map { ($0 - old) * sign + 0.001 } }
            if gaps.allSatisfy({ $0 >= proof.least }), gaps.filter({ $0 >= proof.step }).count >= proof.pairs {
                return (sign < 0 ? .down : .up, early, late)
            }
        }
        guard values.count > startProof.checks, let start = values.first else { return nil }
        let last = Array(values.suffix(startProof.checks)), late = mean(last)
        let direction: Trend = late < start ? .down : .up
        guard abs(late - start) >= startProof.mean - 0.001, last.allSatisfy({ trend($0 - start) == direction }) else { return nil }
        return (direction, start, late)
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
        /// So oft hat sich das Haar geändert, ohne dass dazwischen genug Checks für einen Vergleich zusammenkamen.
        let interruptions: Int
        /// So viele Checks in Folge, dieser eingeschlossen, waren zu unsicher zum Bestätigen.
        let unsureInRow: Int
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
        var interruptions = 0, unsureInRow = 0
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
            if entry.changed {
                interruptions += 1
            } else if isSure, series.count >= firstVerdict {
                interruptions = 0
            }
            // Nahaufnahmen und unbrauchbare Fotos sagen dazu nichts.
            if entry.analysis.isUsable, entry.analysis.hasZones { unsureInRow = entry.analysis.isSure ? 0 : unsureInRow + 1 }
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
            result.append(State(change: verdict, levels: levels, tracks: tracks, start: start, appointments: series.count,
                                interruptions: interruptions, unsureInRow: unsureInRow))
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
            // Dasselbe, wenn das Startbild von allem danach abweicht: Dann ist „kein Unterschied“ nicht belegt.
            let isOpen = track.isPending || track.isStartApart || (track.trend == .stable && differs)
            trends[zone] = isOpen ? .unsure : track.trend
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
        let strong = Set(changed.filter { tracks[$0]?.isStrong == true })
        let everywhere = seen.count > 1 && changed.count == seen.count && changed.allSatisfy { (size($0) < 0) == isDown }
        return Change(verdict: isDown ? .thinner : .denser, zone: everywhere ? nil : strongest, trends: trends,
                      strong: strong, isStrong: strong.contains(strongest))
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
        /// Das Haar war schon zum zweiten Mal in Folge anders als zuvor: So kommt kein Vergleich zustande. Dann liegt das allererste
        /// Startbild daneben (`previousCheck`), damit ein echter Rückgang zu sehen bleibt.
        var isInterrupted = false
        /// So viele Checks in Folge waren zu unsicher.
        var unsureInRow = 0
        /// In mindestens einem Bereich weicht das Startbild vom Mittel aller späteren Checks ab.
        var isStartApart = false
        /// In mindestens einem Bereich ist „lichter“ bestätigt, auch wenn dieses Foto unsicher ist oder ein anderer Bereich dichter wurde.
        var isThinner = false
        /// Allererstes Startbild mit seinen Stufen, wenn seither neu begonnen wurde: bei jeder Unterbrechung, sonst nur, wenn es jetzt
        /// in einem Bereich um mindestens drei Punkte lichter aussieht. Weniger liegt oft am Foto. So verschwindet kein Rückgang hinter einem neuen Startbild.
        var origin: Origin?

        struct Origin {
            let date: Date
            let levels: [HairZone: DensityLevel]
        }

        var verdict: Verdict { change.verdict }
        var previousDate: Date? { previousCheck?.date }
        /// Fotos dürfen aneinandergelegt werden (Naht); sonst stehen sie getrennt nebeneinander.
        var isComparable: Bool { previousCheck != nil && !isInterrupted && verdict != .notComparable && verdict != .first }

        /// Stufen auf dem ersten Startbild und jetzt in Worten, nur für Bereiche, die beide Male zu sehen sind. Kein Urteil.
        var originText: String? {
            guard let origin else { return nil }
            let zones = HairZone.allCases.filter { origin.levels[$0] != nil && levels[$0] != nil }
            guard !zones.isEmpty else { return nil }
            // Nur die Bereiche, deren Stufe sich unterscheidet; sonst genügt ein kurzer Satz.
            let moved = zones.filter { origin.levels[$0] != levels[$0] }
            if moved.isEmpty { return T("interrupted.same", origin.date.dayMonth) }
            func words(_ levels: [HairZone: DensityLevel]) -> String {
                moved.compactMap { zone in levels[zone].map { "\(zone.title): \($0.title)" } }.joined(separator: ", ")
            }
            return T("interrupted.levels", origin.date.dayMonth, words(origin.levels), words(levels))
        }

        /// Überschrift, überall gleich.
        var title: String { isInterrupted ? T("verdict.interrupted") : startsNew ? T("verdict.newStart") : change.title }
        var short: String { startsNew ? T("verdict.newStart.short") : verdict.short }
    }

    /// - Parameter earlier: alle Checks vor dem letzten Eintrag.
    private static func story(_ earlier: [Dated], _ entry: LevelEntry) -> Story? {
        let all = states(earlier.map(\.entry) + [entry])
        guard let state = all.last else { return nil }
        let isFirst = state.change.verdict == .first
        let first = earlier.firstIndex { $0.entry.counts && $0.entry.analysis.isSure }
        // Zählt dieser Check nicht, gilt für „jetzt“ seine eigene Schätzung, nicht die Stufe der Reihe.
        var own = state.levels
        if !entry.counts { for zone in HairZone.allCases { own[zone] = entry.analysis.density(zone).map(DensityLevel.init) } }
        if state.interruptions >= 2, entry.counts || entry.changed, let first {
            return Story(levels: own, previous: all[first].levels, change: Change(verdict: .notComparable),
                         previousCheck: earlier[first].check, startCheck: isFirst ? nil : state.start.flatMap { $0 < earlier.count ? earlier[$0].check : nil },
                         startsNew: entry.startsNew && entry.counts, appointments: state.appointments, isInterrupted: true,
                         unsureInRow: state.unsureInRow, origin: Story.Origin(date: earlier[first].check.date, levels: all[first].levels))
        }
        var origin: Story.Origin?
        if entry.counts, let first, let begin = state.start, begin > first {
            let isLower = HairZone.allCases.contains { zone in
                guard let old = earlier[first].entry.analysis.density(zone), let track = state.tracks[zone] else { return false }
                return isStrongLoss(track.anchor - old)
            }
            if isLower { origin = Story.Origin(date: earlier[first].check.date, levels: all[first].levels) }
        }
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
                     startsNew: entry.startsNew && entry.counts, appointments: state.appointments, unsureInRow: state.unsureInRow,
                     isStartApart: entry.counts && state.tracks.values.contains(where: \.isStartApart),
                     isThinner: state.tracks.values.contains { $0.trend == .down }, origin: origin)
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
        let entry = LevelEntry(date: date, analysis: analysis, counts: counts, startsNew: restarts, changed: changed || restarts)
        return story(dated(history.filter { $0.date < date }), entry)
            ?? Story(levels: [:], previous: [:], change: Change(verdict: .notComparable), previousCheck: nil)
    }

    /// Gibt es schon ein Startbild? Sonst wird das nächste Foto so streng geprüft wie eines.
    static func hasStart(_ checks: [HairCheck]) -> Bool { states(dated(checks).map(\.entry)).last?.start != nil }

    /// So viele der letzten Checks in Folge waren zu unsicher.
    static func unsureInRow(_ checks: [HairCheck]) -> Int { states(dated(checks).map(\.entry)).last?.unsureInRow ?? 0 }

    /// Beginnt der Vergleich immer wieder neu, ohne dass je genug Checks zusammenkommen?
    static func isInterrupted(_ checks: [HairCheck]) -> Bool { (states(dated(checks).map(\.entry)).last?.interruptions ?? 0) >= 2 }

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
        let isOpen = old.isPending || new.isPending || isApartPair(before, after, zone: zone, in: checks)
        return moved == .stable && isOpen ? .unsure : moved
    }

    /// Ist das ältere das Startbild, von dem alle späteren Checks im Mittel abweichen? Dann ist auch hier „kein Unterschied“ nicht belegt.
    static func isApartPair(_ before: HairCheck, _ after: HairCheck, zone: HairZone, in checks: [HairCheck]) -> Bool {
        state(of: before, in: checks)?.appointments == 1 && state(of: after, in: checks)?.tracks[zone]?.isStartApart == true
    }

    /// Ist dieser Bereich zwischen den beiden Checks um mindestens drei Punkte lichter geworden?
    static func isStrongPair(_ before: HairCheck, _ after: HairCheck, zone: HairZone, in checks: [HairCheck]) -> Bool {
        guard pairTrend(before, after, zone: zone, in: checks) == .down, let old = state(of: before, in: checks)?.tracks[zone],
              let new = state(of: after, in: checks)?.tracks[zone] else { return false }
        return isStrongLoss(new.change - old.change) || (old.trend != .down && new.isStrong)
    }

    /// Vorschlag für den Vergleich einer Zone: das älteste und das neueste Foto dieser Zone.
    /// Belastbare und eingelesene Fotos zuerst, sonst alle mit Foto. Nach einem neuen Startbild zuerst die laufende Reihe,
    /// außer sie beginnt immer wieder neu: Dann bleibt das allererste Startbild daneben.
    /// `nil`, wenn es keine zwei gibt.
    static func comparePair(_ checks: [HairCheck], zone: HairZone) -> (before: HairCheck, after: HairCheck)? {
        let all = checks.filter { $0.zonePhoto(zone) != nil }.sorted { $0.date < $1.date }
        let good = all.filter { $0.countsForTrend || $0.isImported }
        var restart = checks.filter(\.startsNew).map(\.date).max()
        if restart != nil, isInterrupted(checks) { restart = nil }
        let current = good.filter { check in restart.map { check.date >= $0 } ?? true }
        let list = current.count >= 2 ? current : good.count >= 2 ? good : all
        guard list.count >= 2, let first = list.first, let last = list.last else { return nil }
        return (first, last)
    }

    /// Bis ein Rückgang sicher erkennbar ist, vergehen oft viele Monate. Das steht unter jedem „kein Unterschied“ der ersten sechs Checks
    /// und unter jedem „noch nicht sicher“.
    static func showsSlowNote(_ verdict: Verdict, appointments: Int) -> Bool {
        verdict == .pending || (verdict == .unchanged && appointments <= 6)
    }

    /// Auch dort, wo nur die Stufen von damals und jetzt nebeneinanderstehen.
    static func showsSlowNote(_ story: Story) -> Bool {
        story.isInterrupted || story.origin != nil || showsSlowNote(story.verdict, appointments: story.appointments)
    }

    /// Unter „lichter“ oder „noch unsicher“ steht bei einer laufenden Behandlung der Rat, nichts eigenmächtig zu beenden.
    static func showsTreatmentNote(_ verdict: Verdict, treatments: [Treatment], plan: HairPlan?) -> Bool {
        guard verdict == .thinner || verdict == .pending else { return false }
        if treatments.contains(where: \.isActive) || plan?.currentCare.contains("doctor") == true { return true }
        // Nach einer Behandlung wurde noch nicht gefragt: im Zweifel steht der Rat da. Er beginnt mit „Wenn du gerade etwas behandelst“.
        return treatments.isEmpty && plan?.currentCare.isEmpty == true
    }
}
