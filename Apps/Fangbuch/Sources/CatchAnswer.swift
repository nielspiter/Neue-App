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

    init(text: VerdictText, outcome: RuleOutcome, species: FishSpecies, region: FishingRegion, length: LengthInfo, date: Date,
         now: Date = FangClock.now) {
        let isToday: Bool = RuleCheck.calendar.isDate(date, inSameDayAs: now)
        // Gilt die eigene Vereinsregel, wäre das Maß der Tabelle hier das falsche.
        let isClub: Bool = outcome.areaNote == "club.applied"
        let size: String? = isClub ? nil : outcome.rule.flatMap { VerdictText.sizeLine($0, region: region) }
        let missing: String? = isClub ? nil : Self.missing(outcome, length: length)
        let usual: String? = text.under ?? (text.explains && !text.detail.isEmpty ? text.detail : nil)

        var title: String = text.headline
        var lines: [String?] = [usual]
        var strong: String? = text.caveat
        switch outcome.verdict {
        case .undersized:
            title = missing ?? title
            lines = [size]
        case .closedSeason:
            // Zu kurz und in der Schonzeit: beides steht da.
            strong = missing
            lines = [missing, size]
        case .confirmSpecies:
            let judged: FishSpecies = outcome.lookalike ?? species
            lines = [usual, size.map { $0 + " (" + judged.title + ")" }]
        case .legal, .notVerified, .measure:
            if text.mark == .passes, size != nil {
                title = isToday ? T("verdict.reached") : text.compact
                lines = [size]
            } else if outcome.rule != nil {
                lines = [size, usual]
            }
        case .borderline, .oversized, .protected, .checkArea:
            break
        }
        var shown: [String] = []
        for line in lines.compactMap({ $0 }) where !shown.contains(line) { shown.append(line) }
        self.title = title
        self.lines = shown
        self.strong = strong
        if text.season != nil, let rule = outcome.rule {
            season = VerdictText.seasonLine(rule, isFree: text.isFree, isToday: isToday)
        } else {
            season = text.season
        }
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
