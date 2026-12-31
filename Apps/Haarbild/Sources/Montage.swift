import CoreGraphics
import Foundation
import PhotoCore

// Die Montage der neuen Gestaltung (`LookVariant.bold`): welche Fotos nebeneinander liegen, wo eine Lücke bleibt und wie breit
// jedes Stück ist. Ohne Oberfläche, in `MontageTests` geprüft. Die Fotos werden nur zugeschnitten, nie verändert.

extension HairMath {
    /// Höchstens drei Checks für die Montage, ältester zuerst. Zählt der neueste nicht mit, steht er trotzdem rechts, mit Lücke davor.
    /// - Parameter has: Gibt es von diesem Check ein Foto des gewählten Bereichs?
    static func montage(_ checks: [HairCheck], plan: HairPlan?, has: (HairCheck) -> Bool) -> [HairCheck] {
        guard let latest = lastCheck(checks) else { return [] }
        let trend: [HairCheck] = checks.filter(\.countsForTrend).sorted { $0.date < $1.date }
        let isEndless = isInterrupted(checks)

        /// Die neuesten mit Foto, wieder in zeitlicher Folge.
        func newest(_ list: [HairCheck], _ count: Int) -> [HairCheck] {
            var found: [HairCheck] = []
            for check in list.reversed() where found.count < count {
                if has(check) { found.append(check) }
            }
            return Array(found.reversed())
        }
        /// Beginnt der Vergleich immer wieder neu, bleibt das allererste Startbild vorn.
        func withFirst(_ list: [HairCheck], _ count: Int) -> [HairCheck] {
            guard isEndless, let first = list.first, has(first) else { return newest(list, count) }
            return [first] + newest(Array(list.dropFirst()), count - 1)
        }

        if !latest.countsForTrend {
            return has(latest) ? withFirst(trend, 2) + [latest] : withFirst(trend, 3)
        }
        if isEndless { return withFirst(trend, 3) }
        if let before = previousReliable(before: latest, in: checks), isTooSoon(last: before.date, now: latest.date) {
            return newest(trend, 2)
        }
        return newest(strips(trend, plan: plan), 3)
    }

    /// Zwei Fotos stoßen nur aneinander, wenn beide zählen und dazwischen kein neues Startbild liegt. Sonst bleibt eine Lücke.
    static func hasGap(_ before: HairCheck, _ after: HairCheck, in checks: [HairCheck]) -> Bool {
        !before.countsForTrend || !after.countsForTrend || crossesNewStart(before, after, in: checks)
    }

    /// So ist kein Vergleich möglich: Dann hilft nur ein neues Foto, nicht „Fotos vergleichen“.
    static func needsNewPhoto(_ story: Story?, counts: Bool) -> Bool { !counts || story?.isInterrupted == true }
}

extension HairCheck {
    /// Warum das neueste Foto nicht mitzählt, als ganzer Satz mit den Gründen; `nil` = es zählt.
    var outReason: String? {
        guard let exclusion = trendExclusion else { return nil }
        guard let text = captureProblem?.captureText else { return exclusion + "." }
        return T("today.out", text)
    }

    /// Der Grund kurz unter der Überschrift: höchstens zwei Stichworte zur Aufnahme, sonst der Satz.
    var outShort: String? {
        guard let captureProblem else { return outReason }
        let named: [String] = CaptureIssue.allCases.filter { (captureProblem.captureIssues ?? []).contains($0.rawValue) }.map(\.title)
        return named.prefix(2).joined(separator: " · ")
    }

    /// Das Ergebnis, wenn allein die Aufnahme den Vergleich verhindert und feststeht, was daran stört.
    private var captureProblem: HairAnalysis? {
        guard !isImported, !isCorrected, role != Role.noStart.rawValue, let analysis, analysis.isUsable, analysis.hasZones,
              analysis.isIncomparable, !analysis.captureText.isEmpty else { return nil }
        return analysis
    }
}

/// Texte, wenn das neueste Foto nicht zählt: was sofort dasteht und was hinter „Mehr“ steht.
struct OutWords: Equatable {
    var lines: [String] = []
    var more: [String] = []

    /// - Parameters:
    ///   - stand: Urteil des letzten Checks, der zählt; `nil` = es gibt keinen.
    ///   - again: Schon mehrmals war die Aufnahme zu unsicher.
    @MainActor static func make(_ check: HairCheck, stand: HairMath.Story?, date: Date?, again: Bool) -> OutWords {
        var words = OutWords()
        // Nur wenn oben die Stichworte stehen, fehlt dort der ganze Satz.
        if let reason = check.outReason, reason != check.outShort { words.more.append(reason) }
        if let stand, let date {
            words.lines.append(T("today.stand", date.dayMonth, stand.title))
            words.more.append(T("today.out.d"))
            if let origin = stand.originText { words.lines.append(origin) }
            // „Lichter“ und jede Abweichung behalten ihren Rat zur Hautarztpraxis offen auf der Seite.
            if let advice = StoryNotes.advice(stand) {
                if StoryNotes.shortensSlow(stand) { words.more.append(advice) } else { words.lines.append(advice) }
            }
        } else {
            words.lines.append(T("today.out.d"))
        }
        if again { words.more.append(T("weak.again")) }
        return words
    }
}

/// Regeln für das nächste Foto, dieselben Worte wie vor der Kamera (`guide.rule.…`).
enum PhotoRule: String, CaseIterable, Identifiable {
    case light, distance, dry, part

    var id: String { rawValue }
    var title: String { T("guide.rule.\(rawValue)") }

    var symbol: String {
        switch self {
        case .light: return "sun.max"
        case .distance: return "iphone"
        case .dry: return "drop"
        case .part: return "comb"
        }
    }

    private static func fixing(_ issue: CaptureIssue) -> PhotoRule {
        switch issue {
        case .unevenLight, .harshLight, .dark, .blurry: return .light
        case .angle, .distance: return .distance
        case .wet, .styled: return .dry
        case .covered: return .part
        }
    }

    /// Nur, was diesmal gestört hat. Ist nichts Bestimmtes genannt, stehen alle vier da.
    static func needed(issues: [String], correction: String = "") -> [PhotoRule] {
        var rules: [PhotoRule] = CaptureIssue.allCases.filter { issues.contains($0.rawValue) }.map(fixing)
        switch CheckCorrection(rawValue: correction) {
        case .wet: rules = [.dry]
        case .light: rules = [.light]
        case .angle: rules = [.distance]
        case .cut, .zone: rules = []
        case nil: break
        }
        return rules.isEmpty ? allCases : allCases.filter(rules.contains)
    }
}

/// Maße der Montage.
enum Montage {
    struct Frame: Equatable {
        let x: CGFloat
        let width: CGFloat
    }

    /// Breite einer Lücke.
    static let gap: CGFloat = 16
    /// Zeile mit den Tagen über den Fotos.
    static let dateHeight: CGFloat = 30
    /// Schmaler wird kein Stück, damit sein Datum immer lesbar bleibt (Anteil der Breite).
    static let least: CGFloat = 0.2
    /// Mindesthöhe, wenn das neueste Foto nicht zählt: Auf dem iPhone SE brauchen Schutzhinweis und Foto-Tipps den Platz.
    static let leastWhenOut: CGFloat = 120

    /// Lage jedes Stücks, immer gleich breit. Ohne Lücke lässt sich die letzte Kante ziehen.
    /// - Parameter gaps: je Übergang zwischen zwei Fotos, ob dort eine Lücke bleibt.
    static func frames(width: CGFloat, gaps: [Bool], seam: CGFloat? = nil) -> [Frame] {
        let count = gaps.count + 1
        let gapCount: Int = gaps.filter { $0 }.count
        if gapCount == 0 {
            var starts: [CGFloat] = (0..<count).map { width * CGFloat($0) / CGFloat(count) }
            if count > 1, let seam { starts[count - 1] = width * clamp(seam, count: count) }
            let ends: [CGFloat] = Array(starts.dropFirst()) + [width]
            return zip(starts, ends).map { Frame(x: $0, width: max($1 - $0, 0)) }
        }
        let free: CGFloat = max(width - gap * CGFloat(gapCount), 0)
        let unit: CGFloat = free / CGFloat(count)
        var result: [Frame] = []
        var x: CGFloat = 0
        for index in 0..<count {
            result.append(Frame(x: x, width: unit))
            x += unit
            if index < gaps.count, gaps[index] { x += gap }
        }
        return result
    }

    /// Grenzen der ziehbaren Kante als Anteil der Breite.
    static func clamp(_ seam: CGFloat, count: Int) -> CGFloat {
        let before: CGFloat = CGFloat(max(count - 2, 0)) / CGFloat(max(count, 1))
        return min(max(seam, before + least), 1 - least)
    }

    /// Wie hoch die Fotos sind: so viel, dass Urteil und Hinweise auf dem ersten Bild Platz haben.
    /// - Parameters:
    ///   - page: sichtbare Höhe der Seite über dem Knopf.
    ///   - least: niedriger werden die Fotos nie.
    static func photoHeight(page: CGFloat, hasMoreText: Bool, least: CGFloat = 150) -> CGFloat {
        let wanted: CGFloat = page * (hasMoreText ? 0.28 : 0.31)
        return min(max(wanted, least), 280)
    }

    /// Schriftgröße des Urteils: „Kein Unterschied erkennbar“ passt so auch auf ein schmales iPhone in eine Zeile.
    static func titleSize(width: CGFloat) -> CGFloat {
        if width < 380 { return 25 }
        return width < 410 ? 27 : 29
    }

    /// Tage über den Fotos. Liegt fast ein Jahr dazwischen, steht das Jahr dabei.
    static func dates(_ list: [Date]) -> [String] {
        guard let first = list.min(), let last = list.max() else { return [] }
        let isLong = last.timeIntervalSince(first) > 300 * 24 * 3600
        return list.map { isLong ? $0.mediumDay : $0.shortDay }
    }
}
