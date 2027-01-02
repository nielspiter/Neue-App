import Foundation
import PhotoCore

/// Die Urteilszeile der Fangkarte in der neuen Gestaltung (`LookVariant.bold`): in jedem Zustand an derselben Stelle, Schonmaß und Schonzeit
/// zusammen, darunter das Schonmaß des Landes. Nur die Worte; das Urteil, Farbe und Zeichen kommen weiter aus `RuleCheck` und `VerdictText`.
/// „Maß erreicht“ steht nur, wo `VerdictText` den grünen Haken gibt: selbst gemessen, Art bestätigt, Eintrag belegt. Reine Logik, getestet.
struct CatchAnswer: Equatable {
    let title: String
    let lines: [String]
    /// Zeile, die halbfett steht: was fehlt oder was vor dem Mitnehmen zu tun ist.
    let strong: String?
    /// Schonzeit mit Datum für die Angaben unter dem Foto; `nil`, wenn die Antwort sie schon nennt oder nichts bekannt ist.
    let season: String?

    /// Wo der Fangtag mit Datum steht: „Heute keine Schonzeit“ und „Schonzeit 1. Oktober bis 15. März“ gehören erst mit dem Datum zusammen.
    enum Day { case hidden, lead, facts }

    init(text: VerdictText, outcome: RuleOutcome, species: FishSpecies, region: FishingRegion, length: LengthInfo, date: Date,
         now: Date = FangClock.now, day: Day = .hidden) {
        let dayText: String = MonthDay(date: date).text.glued
        /// Steht das Datum schon oben?
        var isDated: Bool = day == .hidden
        let isToday: Bool = RuleCheck.calendar.isDate(date, inSameDayAs: now)
        // Gilt die eigene Vereinsregel, wäre das Maß der Tabelle hier das falsche.
        let isClub: Bool = outcome.areaNote == "club.applied"
        let size: String? = isClub ? nil : outcome.rule.flatMap { VerdictText.sizeLine($0, region: region) }
        let missing: String? = isClub ? nil : Self.missing(outcome, length: length)
        let usual: String? = text.under ?? (text.explains && !text.detail.isEmpty ? text.detail : nil)

        // Ein Verbot gilt auch für die unbestätigte Art; dass sie noch offen ist, steht darunter. Bei einer genannten Verwechslungsart sagt es
        // schon deren Hinweis unter dem Foto.
        let open: String? = outcome.needsSpecies && outcome.lookalike == nil ? T("verdict.as.open", species.title) : nil

        var title: String = text.headline
        var lines: [String?] = [usual]
        var strong: String? = text.caveat
        switch outcome.verdict {
        case .undersized:
            title = missing ?? title
            lines = [size, open]
        case .closedSeason:
            // Zu kurz und in der Schonzeit: beides steht da.
            strong = missing
            lines = [missing, size, open]
        case .confirmSpecies:
            let judged: FishSpecies = outcome.lookalike ?? species
            if outcome.mayBeClosed == nil, let free = Self.freeAs(outcome, species: judged, date: date, isToday: isToday) {
                let dated: Bool = day == .lead
                lines = [dated ? free + " (" + dayText + ")" : free, size]
                isDated = isDated || dated
            } else {
                // Kann es eine geschonte Art sein, steht das zuerst und keine Auskunft, die nach Entwarnung klingt.
                lines = [usual, size.map { $0 + " (" + judged.title + ")" }]
            }
        case .legal, .notVerified, .measure:
            if text.mark == .passes, size != nil {
                title = isToday ? T("verdict.reached") : text.compact
                lines = [size]
            } else if outcome.rule != nil {
                lines = [size, usual]
            }
        case .oversized, .protected:
            lines = [usual, open]
        case .borderline, .checkArea:
            break
        }
        var shown: [String] = []
        for line in lines.compactMap({ $0 }) where !shown.contains(line) { shown.append(line) }
        self.title = title
        self.lines = shown
        self.strong = strong
        if text.season != nil, let rule = outcome.rule {
            let line: String = VerdictText.seasonLine(rule, isFree: text.isFree, isToday: isToday)
            // Ohne Zeitraum in der Tabelle braucht es kein Datum dazu.
            let hasRange: Bool = rule.seasons.contains { $0.area == nil }
            // Steht oben schon „heute“, wäre „Fangtag: 13. Juni“ ein zweites Datum für denselben Tag.
            season = isDated || isToday || !hasRange ? line : T("verdict.day", dayText) + ". " + line
        } else if outcome.verdict == .closedSeason, !isDated, !isToday {
            // „Heute Schonzeit, bis 15. März“ steht schon oben.
            season = T("verdict.day", dayText)
        } else {
            season = text.season
        }
    }

    /// „Als Bachforelle: heute keine Schonzeit“, solange die Art offen ist. Nur wenn die Tabelle es für diesen Tag im ganzen Land hergibt; es
    /// bleibt bei „Art bestätigen“.
    static func freeAs(_ outcome: RuleOutcome, species: FishSpecies, date: Date, isToday: Bool) -> String? {
        guard let rule = outcome.rule, outcome.areaNote == nil, outcome.lookalike == nil else { return nil }
        let day = MonthDay(date: date)
        guard !rule.seasons.contains(where: { $0.contains(day) }) else { return nil }
        return T(isToday ? "verdict.as.free.today" : "verdict.as.free.day", species.title)
    }

    /// Hauptknopf „Art bestätigen“? Nicht, wenn schon die strengere Regel gilt: Dann ist Zurücksetzen der nächste Schritt.
    static func leadsWithSpecies(_ outcome: RuleOutcome) -> Bool {
        CatchResultView.asksForSpecies(outcome) && !outcome.verdict.suggestsRelease
    }

    /// „3 cm zu kurz“. Nur bei eigener Messung und einem Schonmaß, das überall im Land gilt: Aus einer Schätzung wäre die Zahl zu genau.
    static func missing(_ outcome: RuleOutcome, length: LengthInfo) -> String? {
        guard case .measured(let value) = length, let rule = outcome.rule, let least = rule.minSizeCm else { return nil }
        guard rule.minSizeArea == nil, value < least else { return nil }
        return T("result.short", CatchInsights.cm(least - value).glued)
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
}
