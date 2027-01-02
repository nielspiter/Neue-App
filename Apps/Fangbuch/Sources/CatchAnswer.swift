import Foundation
import PhotoCore

/// Die Worte der Fangkarte in der neuen Gestaltung (`LookVariant.bold`): eine große Aussage, darunter Hinweise, die Regel in einem Satz und klein
/// der Zeitraum der Schonzeit. Nur die Worte; das Urteil kommt weiter aus `RuleCheck` und `VerdictText`.
/// „Maß erreicht“ steht nur, wo `VerdictText` den grünen Haken gibt: selbst gemessen, Art bestätigt, Eintrag belegt. Reine Logik, getestet.
struct CatchAnswer: Equatable {
    /// Ein Hinweis, der nie wegfallen darf: vorn halbfett das Wichtigste.
    struct Hint: Hashable {
        let strong: String
        let rest: String
    }

    /// Der nächste Schritt und damit der Hauptknopf.
    enum Step: Equatable { case confirm, choose, measure, save }

    let title: String
    /// Die Art ist offen und die Überschrift fragt nach ihr.
    let isQuestion: Bool
    /// Der Fisch muss zurück.
    let isBan: Bool
    let hints: [Hint]
    /// Zeile, die halbfett vor der Regel steht: was vor dem Mitnehmen zu tun ist oder was außerdem dagegen spricht.
    let strong: String?
    /// „Als Bachforelle: heute (13. Juni) keine Schonzeit, mindestens 26 cm in Bayern.“ Mit Datum, damit „heute“ und der Zeitraum darunter
    /// zusammenpassen.
    let rule: String?
    /// „Schonzeit 1. Oktober bis 15. März“, klein vor der Quelle; `nil`, wenn es nichts zu sagen gibt oder oben schon das Ende steht.
    let season: String?

    init(text: VerdictText, outcome: RuleOutcome, species: FishSpecies, name: String? = nil, region: FishingRegion, length: LengthInfo, date: Date,
         isDoubtful: Bool = false, now: Date = FangClock.now) {
        let dayText: String = MonthDay(date: date).text.glued
        let isToday: Bool = RuleCheck.calendar.isDate(date, inSameDayAs: now)
        // Gilt die eigene Vereinsregel, wäre das Maß der Tabelle hier das falsche.
        let isClub: Bool = outcome.areaNote == "club.applied"
        let entry: FishRule? = isClub ? nil : outcome.rule
        let size: String? = entry.flatMap { VerdictText.sizeLine($0, region: region) }
        let missing: String? = isClub ? nil : Self.missing(outcome, length: length)
        let usual: String? = text.under ?? (text.explains && !text.detail.isEmpty ? text.detail : nil)
        let hasRange: Bool = entry?.seasons.contains { $0.area == nil } ?? false
        let freeLine: String = T(isToday ? "result.free.today" : "result.free.day", dayText)
        let asks: Bool = CatchResultView.asksForSpecies(outcome) && !outcome.verdict.suggestsRelease

        var title: String = text.headline
        var strong: String? = text.caveat
        var parts: [String?] = []
        var extra: [Hint] = []
        if asks {
            title = isDoubtful ? T("species.choice.title") : T("result.is", name ?? species.title)
            if outcome.verdict == .notVerified {
                extra = [Hint(strong: Verdict.notVerified.title + ".", rest: text.detail)]
            } else {
                // Kann es eine geschonte Art sein, steht keine Auskunft da, die nach Entwarnung klingt.
                parts = [Self.isFree(outcome, date: date) ? freeLine : nil, size]
            }
        } else {
            switch outcome.verdict {
            case .closedSeason:
                title = isToday ? T("result.stop.season.today") : T("result.stop.season.day", dayText)
                // Zu kurz und in der Schonzeit: beides steht da.
                strong = missing.map { $0 + "." }
                let end: String? = entry.flatMap { VerdictText.seasonEnd($0, date: date) }
                parts = [end.map { T("result.season.until", $0.glued) }, size]
            case .undersized:
                title = missing == nil ? T("result.stop.small") : T("result.stop.short", Self.gap(outcome, length: length))
                parts = [size]
            case .oversized:
                title = T("result.stop.big")
                parts = [size]
            case .protected:
                title = T("result.stop.always")
            case .checkArea:
                parts = [usual]
            case .confirmSpecies, .borderline, .measure, .legal, .notVerified:
                let free: String? = text.isFree && hasRange ? freeLine : nil
                if text.mark == .passes, size != nil {
                    title = isToday ? T("verdict.reached") : text.compact
                    parts = [size, hasRange && isToday ? T("verdict.day", dayText) : nil]
                } else if free != nil || size != nil {
                    parts = [free, size]
                } else {
                    parts = [usual == strong ? nil : usual]
                }
            }
        }
        self.title = title
        self.strong = strong
        isQuestion = asks
        isBan = outcome.verdict.suggestsRelease
        hints = Self.hints(outcome) + extra
        let sentence: String? = Self.sentence(parts.compactMap { $0 })
        if let sentence, asks || outcome.lookalike != nil {
            // Die Regel gehört zu einer Art, die noch nicht feststeht: Ihr Name steht davor.
            rule = T("verdict.as.rule", (outcome.lookalike ?? species).title, Self.inline(sentence))
        } else {
            rule = sentence
        }
        let line: String? = text.season == nil ? nil : outcome.rule.map(VerdictText.seasonText)
        season = line.flatMap { sentence?.contains($0) == true ? nil : $0 }
    }

    /// Hinweise zu Verwechslung und Gewässer, das Wichtigste zuerst.
    private static func hints(_ outcome: RuleOutcome) -> [Hint] {
        var found: [Hint] = []
        if let other = outcome.lookalike { found.append(Hint(strong: "", rest: T("verdict.lookalike", other.title))) }
        if let other = outcome.mayBeClosed { found.append(Hint(strong: T("verdict.lookalike.closed", other.title), rest: "")) }
        if !outcome.closedInArea.isEmpty {
            let names: String = outcome.closedInArea.map { $0.title.glued }.joined(separator: ", ")
            let rest: String = T(outcome.closedInArea.count == 1 ? "result.confuse.area.single" : "result.confuse.area")
            found.append(Hint(strong: T("result.confuse", names), rest: rest))
        }
        if let note = outcome.areaNote { found.append(Hint(strong: "", rest: T(note))) }
        return found
    }

    /// Teile zu einem Satz: nur der erste beginnt groß.
    private static func sentence(_ parts: [String]) -> String? {
        guard let first = parts.first else { return nil }
        let whole: String = ([first] + parts.dropFirst().map { inline($0) }).joined(separator: ", ")
        return whole.hasSuffix(".") ? whole : whole + "."
    }

    /// Mitten im Satz klein geschrieben; deutsche Hauptwörter („Entnahmefenster“, „Fangtag“) bleiben groß.
    static func inline(_ text: String, language: String = FangLanguage.current) -> String {
        let nouns: [String] = ["Entnahmefenster", "Fangtag", "Schonzeit"]
        if language == "de", nouns.contains(where: { text.hasPrefix($0) }) { return text }
        return text.prefix(1).lowercased() + text.dropFirst()
    }

    /// Keine Schonzeit an diesem Tag, solange die Art offen ist. Nur wenn die Tabelle es im ganzen Land hergibt und keine gerade geschonte
    /// Art infrage kommt.
    static func isFree(_ outcome: RuleOutcome, date: Date) -> Bool {
        guard let rule = outcome.rule, outcome.areaNote == nil, outcome.lookalike == nil, outcome.mayBeClosed == nil else { return false }
        let day = MonthDay(date: date)
        return !rule.seasons.contains { $0.contains(day) }
    }

    /// „Ja, Bachforelle“ als Hauptknopf? Nicht, wenn schon die strengere Regel gilt: Dann ist Zurücksetzen der nächste Schritt.
    static func leadsWithSpecies(_ outcome: RuleOutcome) -> Bool {
        CatchResultView.asksForSpecies(outcome) && !outcome.verdict.suggestsRelease
    }

    static func step(_ outcome: RuleOutcome, length: LengthInfo, isDoubtful: Bool) -> Step {
        if leadsWithSpecies(outcome) { return isDoubtful ? .choose : .confirm }
        return CatchResultView.asksForMeasure(outcome, length: length) ? .measure : .save
    }

    /// „3 cm zu kurz“. Nur bei eigener Messung und einem Schonmaß, das überall im Land gilt: Aus einer Schätzung wäre die Zahl zu genau.
    static func missing(_ outcome: RuleOutcome, length: LengthInfo) -> String? {
        let cm: String = gap(outcome, length: length)
        return cm.isEmpty ? nil : T("result.short", cm)
    }

    /// „3 cm“, sonst leer.
    private static func gap(_ outcome: RuleOutcome, length: LengthInfo) -> String {
        guard case .measured(let value) = length, let rule = outcome.rule, let least = rule.minSizeCm else { return "" }
        guard rule.minSizeArea == nil, value < least else { return "" }
        return CatchInsights.cm(least - value).glued
    }

    /// Dürfen „Zurückgesetzt“ und „Entnommen“ gleichwertig nebeneinander stehen? Nicht, wenn der Fisch zurück muss, die Art noch offen ist
    /// oder erst nachgemessen werden soll: Dann nennt der Knopf die richtige Handlung, das andere ist eine leise Zeile.
    static func offersBoth(_ outcome: RuleOutcome, length: LengthInfo) -> Bool {
        guard !outcome.verdict.suggestsRelease, outcome.verdict != .confirmSpecies else { return false }
        return !CatchResultView.asksForSpecies(outcome) && !CatchResultView.asksForMeasure(outcome, length: length)
    }

    /// Ohne Umschalter sagt der Knopf, was eingetragen wird.
    static func saveTitle(offersBoth: Bool, released: Bool) -> String {
        guard !offersBoth else { return T("result.save.short") }
        return T(released ? "result.save.released" : "result.save.kept")
    }

    /// Überschrift in zwei Zeilen: nach dem Doppelpunkt, sonst am Leerzeichen, das sie am gleichmäßigsten teilt. Ein Wort bleibt ganz.
    static func broken(_ title: String) -> String {
        if let colon = title.range(of: ": ") { return title.replacingCharacters(in: colon, with: ":\n") }
        let words: [String] = title.components(separatedBy: " ")
        guard words.count > 1 else { return title }
        var best: String = title
        var least: Int = Int.max
        for index in 1..<words.count {
            let first: String = words[..<index].joined(separator: " ")
            let second: String = words[index...].joined(separator: " ")
            let longest: Int = max(first.count, second.count)
            if longest < least { (least, best) = (longest, first + "\n" + second) }
        }
        return best
    }
}
