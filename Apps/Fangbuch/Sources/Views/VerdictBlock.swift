import SwiftUI
import PhotoCore

/// Was das Urteil auf einen Blick sagt: zuerst, wie die Länge zum Schonmaß steht und ob am Fangtag Schonzeit ist, dann wie sicher das ist.
/// Reine Logik, getestet. Ein unbelegter Tabellenwert wird nie zur Auskunft „erlaubt“: Er nennt nur, wie die Länge zur Tabelle steht, und
/// darunter steht immer, dass er nicht amtlich bestätigt ist. Grün gibt es nur auf einem belegten Eintrag, gelb ohne Beleg.
struct VerdictText: Equatable {
    enum Tone: Equatable { case ink, warn, bad }

    let title: String
    /// Was nach einer Schätzung zu tun ist, die ganz über dem Schonmaß liegt. Dass sie eine ist, sagt schon der Titel.
    let caveat: String?
    /// „Mindestens 26 cm in Bayern“; fällt weg, wo das Schonmaß schon am Lineal steht.
    let detail: String
    /// „Schonzeit 1. Oktober bis 15. März“; `nil`, wenn das Urteil selbst schon davon spricht oder nichts bekannt ist.
    let season: String?
    let tone: Tone
    /// Zusätze, die nie wegfallen dürfen: Verwechslungsart, Gewässer.
    let notes: [String]
    /// Tag des amtlichen Vergleichs, nur bei belegten Arten.
    let checked: String?
    /// Der letzte Satz: verglichen am, noch nicht bestätigt oder ohne Gewähr. Er steht immer da.
    let source: String
    /// Derselbe Satz in einer Zeile für die Fangkarte („AVBayFiG, Stand 30.12.2026, ohne Gewähr“); die Langfassung steht auf dem Blatt zur
    /// Regel, einen Tipp entfernt. Wo nichts belegt ist, bleibt der Vorbehalt Wort für Wort.
    let sourceShort: String
    /// `detail` erklärt das Urteil („Tippe auf den Namen …“) statt das Maß zu nennen: Dann gehört es direkt unter den Titel.
    let explains: Bool
    /// Kurze Antwort für die Fangkarte („Über dem Schonmaß“), so lang und so groß wie das Verbot; `nil` = der Titel ist schon kurz.
    let short: String?
    /// Die eine Zeile unter der Antwort: ob heute Schonzeit ist, beim Verbot das Schonmaß in Worten, sonst was zu tun oder zu beachten ist.
    let under: String?
    /// Eigenes Zeichen neben der Antwort, damit sie nicht nur an der Farbe hängt.
    let mark: Mark
    /// Läuft laut Tabelle an diesem Tag keine Schonzeit? Nur dann dürfen Schonzeit und Quelle eingeklappt sein.
    let isFree: Bool

    enum Mark: String {
        case passes = "checkmark.circle.fill"
        /// Nach der Tabelle spräche nichts dagegen, sie ist aber nicht am amtlichen Text bestätigt.
        case unconfirmed = "exclamationmark.circle.fill"
        case measure = "ruler.fill"
        case open = "info.circle.fill"
        case care = "exclamationmark.triangle.fill"
        case stop = "exclamationmark.octagon.fill"
    }

    /// Die Antwort auf der Fangkarte.
    var headline: String { short ?? title }
    /// Die Antwort in einer Zeile auf den anderen Seiten: „Über dem Schonmaß, heute keine Schonzeit“. Woher sie kommt, steht darunter.
    let compact: String
    /// „Heute keine Schonzeit“, wenn die Zeile unter der Antwort etwas anderes sagt; sonst `nil`.
    let today: String?
    /// Ein Verbot, eine Warnung und jede laufende Schonzeit stehen immer offen da.
    var folds: Bool { tone == .ink && isFree && notes.isEmpty }

    init(outcome: RuleOutcome, species: FishSpecies, region: FishingRegion, length: LengthInfo, date: Date, now: Date = FangClock.now) {
        let rule = outcome.rule
        let judged = outcome.lookalike ?? species
        let isClub = outcome.areaNote == "club.applied"
        let proof = outcome.unproven || rule == nil ? nil : RulesTables.table(for: region)?.proof(for: judged)?.checked
        checked = proof
        explains = rule == nil || outcome.verdict == .confirmSpecies || outcome.verdict == .checkArea
        if let proof {
            source = T("verdict.checked", RulesTables.table(for: region)?.source ?? region.title, proof)
            sourceShort = T("verdict.source.short", RulesTables.table(for: region)?.shortSource ?? region.title, proof)
        } else {
            source = rule == nil || isClub ? T("verdict.noGuarantee") : T("verdict.unproven", region.title)
            sourceShort = source
        }
        var lines: [String] = []
        if let lookalike = outcome.lookalike { lines.append(T("verdict.lookalike", lookalike.title)) }
        let closedHint = outcome.mayBeClosed.map { T("verdict.lookalike.closed", $0.title) }
        if let closedHint { lines.append(closedHint) }
        if !outcome.closedInArea.isEmpty {
            lines.append(T("verdict.lookalike.area", outcome.closedInArea.map(\.title).joined(separator: ", ")))
        }
        if let note = outcome.areaNote { lines.append(T(note)) }
        notes = lines
        let isToday = RuleCheck.calendar.isDate(date, inSameDayAs: now)
        let free = Self.hasNoSeason(outcome, date: date)
        /// „…, heute keine Schonzeit“, nur wenn die Tabelle das für diesen Tag hergibt.
        func answer(_ text: String) -> String {
            guard free else { return text }
            return T(isToday ? "verdict.season.today.none" : "verdict.season.day.none", text)
        }
        let size = rule.flatMap { Self.sizeLine($0, region: region) }
        let guessed = Self.isAboveByGuess(outcome, length: length)
        caveat = guessed ? T("verdict.guess.note") : nil
        isFree = free
        // Ampel: Der Haken (grün) steht nur auf einem belegten Eintrag, sonst gelb mit eigenem Zeichen.
        let found = Self.mark(outcome, length: length, isFree: free, guessed: guessed)
        mark = found == .passes && proof == nil ? .unconfirmed : found
        let isOpenVerdict = outcome.verdict == .legal || outcome.verdict == .notVerified
        let noSeason: String? = free ? T(isToday ? "verdict.today.none" : "verdict.day.none") : nil
        if guessed {
            short = T("verdict.above.guess.short")
            under = T("verdict.guess.note")
            today = noSeason
        } else if isOpenVerdict, let rule, !isClub {
            today = nil
            if size == nil {
                short = free ? T("verdict.noSize.short") : nil
                under = rule.seasons.isEmpty && free ? T("verdict.season.none") : noSeason
            } else if case .measured = length {
                short = T("verdict.above.short")
                under = noSeason
            } else {
                short = nil
                under = size
            }
        } else {
            short = nil
            today = nil
            switch outcome.verdict {
            case .undersized, .oversized, .measure, .borderline: under = isClub ? nil : size
            // Die geschonte Verwechslungsart ist wichtiger als die Anleitung; der Hauptknopf heißt ohnehin „Art bestätigen“.
            case .confirmSpecies: under = closedHint ?? T("verdict.confirmSpecies.short")
            default: under = nil
            }
        }
        compact = short.map(answer) ?? ""

        /// Steht die Schonzeit schon im Titel, folgt darunter nur, wann sie ist. Sonst sagt die Zeile selbst, ob heute Schonzeit ist.
        let range = rule.map(Self.seasonText)
        let line = rule.map { Self.seasonLine($0, isFree: free, isToday: isToday) }

        switch outcome.verdict {
        case .legal, .notVerified, .measure:
            if guessed {
                (title, detail, season, tone) = (answer(T("verdict.above.guess")), isClub ? "" : size ?? "", isClub ? nil : range, .ink)
                return
            }
            guard outcome.verdict != .measure else {
                (title, detail, season, tone) = (outcome.verdict.title, size ?? "", isClub ? nil : line, .ink)
                return
            }
            guard let entry = rule else {
                let reason = outcome.tableFound ? T("rules.speciesNotListed") : T("rules.notVerified", region.phrase)
                (title, detail, season, tone) = (Verdict.notVerified.title, outcome.areaNote == nil ? reason : "", nil, .ink)
                return
            }
            guard let limit = size else {
                if free, entry.seasons.isEmpty {
                    (title, season) = (T("verdict.noRules"), nil)
                } else {
                    (title, season) = (free ? answer(T("verdict.noSize.short")) : T("verdict.noSize"), range)
                }
                (detail, tone) = ("", .ink)
                return
            }
            if case .measured = length {
                (title, detail, season, tone) = (answer(T(isClub ? "verdict.above.club" : "verdict.above")), limit, range, .ink)
            } else {
                (title, detail, season, tone) = (Verdict.measure.title, limit, line, .ink)
            }
        case .borderline:
            (title, detail, season, tone) = (outcome.verdict.title, size ?? "", isClub ? nil : line, .warn)
        case .undersized:
            (title, detail, season, tone) = (outcome.verdict.title, isClub ? "" : size ?? "", isClub ? nil : line, .bad)
        case .oversized:
            (title, detail, season, tone) = (outcome.verdict.title, size ?? "", isClub ? nil : line, .bad)
        case .closedSeason:
            let end = isClub ? nil : rule.flatMap { Self.seasonEnd($0, date: date) }
            let dated = end.map { T(isToday ? "verdict.season.today" : "verdict.season.day", $0.glued) }
            (title, detail, season, tone) = (dated ?? outcome.verdict.title, "", nil, .bad)
        case .protected:
            (title, detail, season, tone) = (outcome.verdict.title, region.title, nil, .bad)
        case .confirmSpecies, .checkArea:
            (title, detail, season, tone) = (outcome.verdict.title, outcome.verdict.detail, isClub ? nil : range, .warn)
        }
    }

    /// Der Haken steht nur, wenn selbst gemessen ist und nach der Tabelle nichts dagegen spricht (reine Logik, getestet).
    static func mark(_ outcome: RuleOutcome, length: LengthInfo, isFree: Bool, guessed: Bool) -> Mark {
        switch outcome.verdict {
        case .undersized, .oversized, .closedSeason, .protected: return .stop
        case .borderline, .confirmSpecies, .checkArea: return .care
        case .measure: return .measure
        case .legal, .notVerified:
            if guessed { return .measure }
            if isFree, isClear(outcome, length: length) { return .passes }
            if case .measured = length { return .open }
            return outcome.rule?.minSizeCm == nil ? .open : .measure
        }
    }

    /// Gibt die Tabelle für diesen Tag her, dass keine Schonzeit läuft? Nie, wenn ein Gewässer oder eine Verwechslungsart etwas anderes
    /// sagen könnte, auch nicht, wenn nur örtlich eine Schonzeit läuft.
    static func hasNoSeason(_ outcome: RuleOutcome, date: Date) -> Bool {
        guard let rule = outcome.rule, outcome.areaNote == nil, outcome.lookalike == nil, !outcome.needsSpecies else { return false }
        let day = MonthDay(date: date)
        return !rule.seasons.contains { $0.contains(day) }
    }

    /// Liegt eine geschätzte Spanne ganz über dem Schonmaß (und unter der Obergrenze eines Entnahmefensters)? Dann ist „Bitte nachmessen“
    /// kein Urteil mehr, der Vorbehalt der Schätzung bleibt. Berührt sie das Schonmaß, bleibt es beim Nachmessen.
    static func isAboveByGuess(_ outcome: RuleOutcome, length: LengthInfo) -> Bool {
        guard let span = length.span, outcome.lookalike == nil, !outcome.needsSpecies else { return false }
        guard outcome.verdict == .measure || outcome.verdict == .notVerified || outcome.verdict == .legal else { return false }
        if let most = outcome.rule?.maxSizeCm, span.upperBound > most { return false }
        // Eigene Vereinsregel: „measure“ heißt dort schon, dass die ganze Spanne mindestens ihr Maß erreicht.
        if outcome.areaNote == "club.applied" { return outcome.verdict == .measure }
        guard let least = outcome.rule?.minSizeCm else { return false }
        return span.lowerBound > least
    }

    /// Schonzeit einer Art in Worten. Gilt sie nur in bestimmten Gewässern, steht das da; ohne Eintrag heißt es „in der Tabelle“, denn
    /// Vereine und Gewässer können eine eigene haben.
    static func seasonText(_ rule: FishRule) -> String {
        let general = rule.seasons.filter { $0.area == nil }
        if !general.isEmpty { return T("verdict.season.range", general.map(\.text).joined(separator: ", ")) }
        return T(rule.seasons.isEmpty ? "verdict.season.none" : "verdict.season.area")
    }

    /// „Heute keine Schonzeit. Sie gilt: 1. Oktober bis 15. März“, sonst nur die Schonzeit.
    static func seasonLine(_ rule: FishRule, isFree: Bool, isToday: Bool) -> String {
        let dates = rule.seasons.filter { $0.area == nil }.map(\.text).joined(separator: ", ")
        guard isFree, !dates.isEmpty else { return seasonText(rule) }
        return T(isToday ? "verdict.season.line.today" : "verdict.season.line.day", dates)
    }

    /// „Mindestens 26 cm in Bayern“, mit Obergrenze das Entnahmefenster.
    static func sizeLine(_ rule: FishRule, region: FishingRegion) -> String? {
        sizeText(rule).map { T(rule.maxSizeCm == nil ? "verdict.size.d" : "verdict.window.d", $0.glued, region.title) }
    }

    /// Nach der Tabelle spricht nichts gegen das Mitnehmen: Art bestätigt, kein Maß oder selbst gemessen darüber, keine Schonzeit. Nur dann steht
    /// „Entnommen“ ohne Warnung da. Reine Logik, getestet.
    static func isClear(_ outcome: RuleOutcome, length: LengthInfo) -> Bool {
        guard outcome.verdict == .legal || outcome.verdict == .notVerified, let rule = outcome.rule else { return false }
        guard outcome.areaNote == nil, !outcome.needsSpecies else { return false }
        if rule.minSizeCm == nil, rule.maxSizeCm == nil { return true }
        if case .measured = length { return true }
        return false
    }

    /// „50 cm“, mit Entnahmefenster „50 bis 90 cm“.
    static func sizeText(_ rule: FishRule) -> String? {
        guard let min = rule.minSizeCm else { return nil }
        guard let max = rule.maxSizeCm else { return CatchInsights.cm(min) }
        return T("measure.span", CatchTable.cmText(lengthCm: min, measured: true), CatchInsights.cm(max))
    }

    /// Letzter Tag der laufenden Schonzeit, z. B. „30. April“.
    static func seasonEnd(_ rule: FishRule, date: Date) -> String? {
        let day = MonthDay(date: date)
        return rule.seasons.first { $0.area == nil && !$0.isAllYear && $0.contains(day) }?.to?.text
    }

    var color: Color {
        switch tone {
        case .ink:
            if mark == .passes { return FangStyle.good }
            return mark == .unconfirmed ? FangStyle.warn : FangStyle.ink
        case .warn: return FangStyle.warn
        case .bad: return FangStyle.bad
        }
    }
}

/// Das Urteil ohne Kasten: eine Antwort, eine Zeile dazu, dann die Quelle mit dem Weg zum Amt. Antippen öffnet die ganze Regel.
struct VerdictBlock: View {
    /// Auf der Fangkarte steht die Antwort über dem Bild, der Vorbehalt der Quelle mit dem Weg zum Amt unter Foto und Name.
    enum Part { case all, answer, facts }

    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let text: VerdictText
    /// Das Schonmaß steht schon am Lineal darüber.
    var hidesSize = false
    var part = Part.all
    /// So viel lassen beide Zeilen der Antwort rechts frei, dort liegt auf der Fangkarte das Kreuz.
    var inset: CGFloat = 0
    /// Neue Gestaltung: eine Urteilszeile für alle Zustände, darunter Warnungen, Schonzeit und die Quelle in drei klaren Rängen.
    var lead: CatchAnswer? = nil
    /// Im eigenen Fang: Spricht nichts dagegen, ist die Antwort kleiner als der Fang, aber weiter grün. Warnungen und Verbote bleiben, wie sie sind.
    var isQuiet = false
    let onOpen: () -> Void
    /// Schonmaß und Schonzeit sind aufgeklappt.
    @State private var isOpen = false

    private var large: Bool { typeSize.isAccessibilitySize }

    private var factsSpacing: CGFloat {
        guard part == .facts, !large else { return 2 }
        if lead != nil { return FangScreen.bounds.height >= 700 ? 8 : 5 }
        return FangScreen.bounds.height >= 700 ? 8 : 2
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button(action: onOpen) {
                // Auf der Fangkarte bekommen die Zeilen unter dem Foto Luft, außer auf dem kleinsten iPhone.
                VStack(alignment: .leading, spacing: factsSpacing) {
                    switch part {
                    case .all:
                        answer
                        if !text.folds { facts }
                        sourceAndLink.padding(.top, 6)
                    case .answer:
                        signal
                    case .facts:
                        if let lead {
                            rankedFacts(lead)
                        } else if text.folds, !large {
                            if namesSize { line(text.detail, 15) }
                            paragraph
                        } else if text.folds {
                            if namesSize { line(text.detail, 15) }
                            if let today = text.today { line(today, 15) }
                            sourceAndLink
                        } else {
                            facts
                            if !large { flowing(nil, 15) } else { sourceAndLink }
                        }
                    }
                }
                .frame(maxWidth: .infinity, minHeight: part == .answer ? nil : 44, alignment: .leading)
                .multilineTextAlignment(.leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityAddTraits(.isButton)
            .accessibilityHint(T("verdict.rule"))
            if part == .all, text.folds, hasMore { folded }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: Fangkarte

    /// Die Antwort der Fangkarte: erlaubt wie verboten am selben Platz, gleich groß und mit eigenem Zeichen, darunter genau eine Zeile.
    @ViewBuilder private var signal: some View {
        if large {
            largeSignal
        } else if lead != nil {
            leadSignal
        } else {
            HStack(alignment: .top, spacing: 9) {
                Image(systemName: text.mark.rawValue)
                    .resizable()
                    .scaledToFit()
                    .foregroundStyle(text.color)
                    .frame(width: 24, height: 24)
                    .padding(.top, 3)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    // Eine Zeile, wo es geht: „Powyżej wymiaru ochronnego“ wird etwas kleiner, statt umzubrechen.
                    // Eine Warnung steht kleiner: Fisch, Art und Länge sollen zuerst ins Auge fallen. Farbe und Zeichen bleiben.
                    let largest: CGFloat = text.tone == .warn ? 20 : 24
                    ViewThatFits(in: .horizontal) {
                        headline(largest).lineLimit(1)
                        headline(min(largest, 22)).lineLimit(1)
                        headline(20).lineLimit(1)
                        headline(20).fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(.trailing, inset)
                    signalLine
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    /// Neue Gestaltung: das Urteil groß und in jedem Zustand gleich groß gedacht; passt es nicht in eine Zeile, bricht es um, statt klein zu werden.
    private var leadSignal: some View {
        let isSmall: Bool = FangScreen.bounds.height < 700
        let largest: CGFloat = isSmall ? 24 : 28
        let least: CGFloat = isSmall ? 21 : 24
        return HStack(alignment: .top, spacing: 10) {
            Image(systemName: text.mark.rawValue)
                .resizable()
                .scaledToFit()
                .foregroundStyle(text.color)
                .frame(width: isSmall ? 24 : 27, height: isSmall ? 24 : 27)
                .padding(.top, 3)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 3) {
                ViewThatFits(in: .horizontal) {
                    headline(largest).lineLimit(1)
                    headline(least).lineLimit(1)
                    headline(least).fixedSize(horizontal: false, vertical: true)
                }
                .padding(.trailing, inset)
                signalLine
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Bei großer Schrift steht das Zeichen im Text vor der Antwort, sonst nähme es jeder Zeile Platz weg. Passt beides in eine
    /// Zeile, wird die Antwort dafür etwas kleiner, sonst bricht sie um. Die Quelle steht hier gleich dabei, das Foto folgt weiter unten.
    @ViewBuilder private var largeSignal: some View {
        let symbol = Text(Image(systemName: text.mark.rawValue))
        let answer: Text = symbol + Text(verbatim: " " + shownHeadline)
        ViewThatFits(in: .horizontal) {
            answer.font(FangStyle.font(24, .semibold)).lineLimit(1)
            answer.font(.system(size: 40, weight: .semibold)).lineLimit(1)
            answer.font(.system(size: 36, weight: .semibold)).lineLimit(1)
            answer.font(.system(size: 32, weight: .semibold)).lineLimit(1)
            answer.font(FangStyle.font(24, .semibold)).minimumScaleFactor(0.45).fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(text.color)
        .wholeLines(24)
        .accessibilityLabel(shownHeadline)
        signalLine
        words(shownSource, 13, FangStyle.sub, .regular).wholeLines(13)
    }

    private var shownSource: String { lead == nil ? text.source : text.sourceShort }

    private var shownHeadline: String { lead?.title ?? text.headline }

    private func headline(_ size: CGFloat) -> some View {
        Text(shownHeadline).font(FangStyle.font(size, .semibold)).foregroundStyle(text.color)
    }

    /// Genau eine Angabe unter der Antwort, in der neuen Gestaltung dazu immer das Schonmaß. Der Vorbehalt einer Schätzung ist halbfett.
    @ViewBuilder private var signalLine: some View {
        if let lead {
            ForEach(lead.lines, id: \.self) { words in
                // Das Kreuz endet neben der ersten Zeile, ab der zweiten ist die ganze Breite frei.
                leadLine(words, weight: words == lead.strong ? .semibold : .regular)
                    .padding(.trailing, words == lead.lines.first ? inset : 0)
            }
        } else if let under = text.under {
            line(under, 15, weight: text.caveat == nil ? .regular : .semibold).padding(.trailing, inset)
        } else if text.explains, !text.detail.isEmpty {
            line(text.detail, 15).padding(.trailing, inset)
        }
    }

    /// Fehlt auf dem kleinsten iPhone nur wenig, wird die Zeile einen Punkt kleiner, statt für ein Wort umzubrechen.
    @ViewBuilder private func leadLine(_ words: String, weight: Font.Weight) -> some View {
        if !large, FangScreen.bounds.height < 700 {
            ViewThatFits(in: .horizontal) {
                line(words, 15, weight: weight).lineLimit(1)
                line(words, 14, weight: weight).lineLimit(1)
                line(words, 15, weight: weight)
            }
        } else {
            line(words, 15, weight: weight)
        }
    }

    /// Das Schonmaß in Worten, wenn es weder am Lineal noch in der Antwort steht. Ein Entnahmefenster steht damit immer da.
    private var namesSize: Bool {
        guard !text.explains, !text.detail.isEmpty, !hidesSize else { return false }
        if let lead { return !lead.lines.contains(text.detail) }
        return part == .all || text.under != text.detail
    }

    /// Was unter „Schonmaß und Schonzeit“ aufklappt.
    private var hasMore: Bool { namesSize || text.season != nil }

    private var folded: some View {
        VStack(alignment: .leading, spacing: 2) {
            Button(action: toggle) { foldRow }
                .buttonStyle(.plain)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(T("verdict.fold"))
                .accessibilityHint(T(isOpen ? "verdict.fold.close" : "verdict.fold.open"))
                .accessibilityAddTraits(.isButton)
            if isOpen {
                if namesSize { line(text.detail, 15) }
                if let season = text.season { line(season, 15) }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var foldRow: some View {
        HStack(alignment: .center, spacing: 10) {
            line(T("verdict.fold"), 15)
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
            Image(systemName: isOpen ? "chevron.up" : "chevron.down")
                .font(.system(size: large ? 24 : 13, weight: .semibold))
                .foregroundStyle(FangStyle.tick)
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
        .contentShape(Rectangle())
    }

    private func toggle() {
        withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.2)) { isOpen.toggle() }
    }

    // MARK: Alle anderen Seiten

    /// Kleiner als der Name des Fischs, mit demselben Zeichen wie auf der Fangkarte.
    @ViewBuilder private var answer: some View {
        let title = text.compact.isEmpty ? text.title : text.compact
        let steps: Bool = isQuiet && text.mark == .passes
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if !large {
                Image(systemName: text.mark.rawValue)
                    .font(.system(size: steps ? 15 : 18, weight: .semibold))
                    .foregroundStyle(text.color)
                    .accessibilityHidden(true)
            }
            Text(title)
                .font(FangStyle.font(steps ? 15 : 17, .semibold))
                .foregroundStyle(text.color)
                .fixedSize(horizontal: false, vertical: true)
        }
        if let caveat = text.caveat { line(caveat, 15, weight: .semibold) }
        if text.explains, !text.detail.isEmpty { line(text.detail, 15) }
    }

    /// Schonmaß, Schonzeit und Hinweise in Worten: offen, sobald etwas dagegen spricht. Was schon oben steht, folgt nicht noch einmal.
    @ViewBuilder private var facts: some View {
        if namesSize { line(text.detail, 15) }
        if let season = text.season {
            // Auf der Fangkarte ist die Schonzeit nach der Antwort die wichtigste Angabe.
            line(season, 15, weight: part == .facts ? .semibold : .regular)
        }
        ForEach(text.notes.filter { part == .all || $0 != text.under }, id: \.self) { note in line(note, 15) }
    }

    /// Neue Gestaltung, drei Ränge: zuerst jede Warnung mit Zeichen, dann die Schonzeit halbfett, zuletzt klein und grau die Quelle in
    /// einer Zeile. Woher die Auskunft kommt und „ohne Gewähr“ stehen immer offen da, der volle Satz auf dem Blatt zur Regel.
    @ViewBuilder private func rankedFacts(_ lead: CatchAnswer) -> some View {
        ForEach(text.notes.filter { !lead.lines.contains($0) }, id: \.self) { warning($0) }
        if namesSize { line(text.detail, 15) }
        if large {
            if let season = lead.season { line(season, 15, weight: .semibold) }
            sourceAndLink
        } else if let season = lead.season {
            seasonAndSource(season)
        } else {
            shortSourceLine
        }
    }

    /// Schonzeit, Quelle und Weg zum Amt als ein Absatz: die Schonzeit fett, der Rest klein. Nichts davon fällt weg.
    private func seasonAndSource(_ season: String) -> some View {
        let end: String = season.hasSuffix(".") ? " " : ". "
        let first: Text = Text(verbatim: season + end).font(FangStyle.font(15, .semibold)).foregroundColor(FangStyle.ink)
        let whole: Text = first + sourceText(13)
        return whole
            .lineSpacing(2)
            .fixedSize(horizontal: false, vertical: true)
            .wholeLines(15, always: true)
    }

    /// Quelle und Weg zum Amt in einer Zeile; reicht die Breite nicht, einen Punkt kleiner, sonst bricht sie um.
    private var shortSourceLine: some View {
        ViewThatFits(in: .horizontal) {
            sourceText(13).lineLimit(1)
            sourceText(12).lineLimit(1)
            sourceText(13).lineSpacing(3).fixedSize(horizontal: false, vertical: true)
        }
        .wholeText(13, always: true)
    }

    private func sourceText(_ size: CGFloat) -> Text {
        let end: String = text.sourceShort.hasSuffix(".") ? " " : ". "
        let origin: Text = Text(verbatim: text.sourceShort + end).foregroundColor(FangStyle.sub)
        let link: Text = Text(verbatim: T("verdict.rule").replacingOccurrences(of: " ", with: "\u{00A0}"))
            .foregroundColor(FangStyle.chartreuse)
        let whole: Text = origin + link
        return whole.font(FangStyle.font(size))
    }

    private func warning(_ words: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            if !large {
                Image(systemName: "exclamationmark.triangle.fill")
                    .font(.system(size: 15))
                    .foregroundStyle(FangStyle.warn)
                    .accessibilityHidden(true)
            }
            line(words, FangScreen.bounds.height < 700 && !large ? 14 : 15)
        }
    }

    /// Spricht nichts dagegen, sind Schonzeit, Quelle und der Weg zum Amt ein einziger Absatz in einer Größe statt drei Ebenen.
    private var paragraph: some View { flowing(text.today, 15) }

    private func flowing(_ first: String?, _ size: CGFloat) -> some View {
        let source = text.source.hasSuffix(".") ? text.source : text.source + "."
        let today: Text = Text(verbatim: first.map { $0 + ". " } ?? "").foregroundColor(FangStyle.ink)
        let origin: Text = Text(verbatim: source + " ").foregroundColor(FangStyle.ink)
        let link: Text = Text(verbatim: T("verdict.rule").replacingOccurrences(of: " ", with: "\u{00A0}"))
            .foregroundColor(FangStyle.chartreuse).fontWeight(.semibold)
        let whole: Text = today + origin + link
        return whole.font(FangStyle.font(size))
            .lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
    }

    /// Woher die Auskunft kommt, wird nie ausgeblendet; daneben der Weg zum Amt. Reicht der Platz nicht, steht er darunter.
    @ViewBuilder private var sourceAndLink: some View {
        let source = words(text.source, 13, FangStyle.sub, .regular)
        if large {
            // Auf der Fangkarte steht die Quelle bei großer Schrift schon bei der Antwort.
            if part != .facts { source }
            link
        } else {
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(text.source).font(FangStyle.font(13)).foregroundStyle(FangStyle.sub).lineLimit(1)
                    Spacer(minLength: 0)
                    link.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    source
                    link
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
    }

    private func line(_ words: String, _ size: CGFloat, _ color: Color = FangStyle.ink, weight: Font.Weight = .regular) -> some View {
        // Unter dem Foto der neuen Gestaltung steht über der festen Leiste nie eine halbe Zeile.
        self.words(words, size, color, weight).wholeLines(size, always: lead != nil && part == .facts)
    }

    private func words(_ words: String, _ size: CGFloat, _ color: Color, _ weight: Font.Weight) -> some View {
        Text(words)
            .font(FangStyle.font(size, weight))
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var link: some View {
        Text(T("verdict.rule"))
            .font(FangStyle.font(13, .semibold))
            .foregroundStyle(FangStyle.chartreuse)
    }
}

/// Die ganze Regel auf einem Blatt: Bundesland, Schonmaß, Schonzeit, Stand, amtliche Stelle, eigene Vereinsregel.
struct RuleSheet: View {
    @Environment(\.dismiss) private var dismiss
    let species: FishSpecies
    @Binding var region: FishingRegion
    var water = ""

    var body: some View {
        VStack(spacing: 0) {
            FangHeader(closing: species.title) { dismiss() }
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    FangStack(spacing: 8) {
                        Text(T("profile.region")).font(FangStyle.text(.body))
                        Spacer(minLength: 0)
                        Picker(T("profile.region"), selection: $region) {
                            ForEach(FishingRegion.allCases) { Text($0.title).tag($0) }
                        }
                        .labelsHidden()
                        .tint(FangStyle.chartreuse)
                    }
                    RulesSummary(species: species, region: region, water: water)
                    Text(T("rules.stricter"))
                        .font(FangStyle.text(.footnote))
                        .foregroundStyle(FangStyle.sub)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .foregroundStyle(FangStyle.ink)
                .padding(FangStyle.gutter)
            }
        }
        .padding(.top, 10)
        .fangBackground()
        .presentationDetents([.medium, .large])
    }
}
