import SwiftUI
import PhotoCore

/// Was das Urteil auf einen Blick sagt: zuerst, wie die Länge zum Schonmaß steht und ob am Fangtag Schonzeit ist, dann wie sicher das ist.
/// Reine Logik, getestet. Ein unbelegter Tabellenwert wird nie zur Auskunft „erlaubt“: Er nennt nur, wie die Länge zur Tabelle steht, und
/// darunter steht immer, dass er nicht amtlich bestätigt ist. Grün gibt es nicht.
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
    /// `detail` erklärt das Urteil („Tippe auf den Namen …“) statt das Maß zu nennen: Dann gehört es direkt unter den Titel.
    let explains: Bool

    init(outcome: RuleOutcome, species: FishSpecies, region: FishingRegion, length: LengthInfo, date: Date, now: Date = FangClock.now) {
        let rule = outcome.rule
        let judged = outcome.lookalike ?? species
        let isClub = outcome.areaNote == "club.applied"
        let proof = outcome.unproven || rule == nil ? nil : RulesTables.table(for: region)?.proof(for: judged)?.checked
        checked = proof
        explains = rule == nil || outcome.verdict == .confirmSpecies || outcome.verdict == .checkArea
        if let proof {
            source = T("verdict.checked", proof)
        } else {
            source = rule == nil || isClub ? T("verdict.noGuarantee") : T("verdict.unproven", region.title)
        }
        var lines: [String] = []
        if let lookalike = outcome.lookalike { lines.append(T("verdict.lookalike", lookalike.title)) }
        if let note = outcome.areaNote { lines.append(T(note)) }
        notes = lines
        let isToday = RuleCheck.calendar.isDate(date, inSameDayAs: now)
        let free = Self.hasNoSeason(outcome, date: date)
        /// „…, heute keine Schonzeit“, nur wenn die Tabelle das für diesen Tag hergibt.
        func answer(_ text: String) -> String {
            guard free else { return text }
            return T(isToday ? "verdict.season.today.none" : "verdict.season.day.none", text)
        }
        let size = rule.flatMap { rule in
            Self.sizeText(rule).map { T(rule.maxSizeCm == nil ? "verdict.size.d" : "verdict.window.d", $0.glued, region.title) }
        }
        let guessed = Self.isAboveByGuess(outcome, length: length)
        caveat = guessed ? T("verdict.guess.note") : nil

        /// Steht die Schonzeit schon im Titel, folgt darunter nur, wann sie ist. Sonst sagt die Zeile selbst, ob heute Schonzeit ist.
        let range = rule.map(Self.seasonText)
        let line = rule.flatMap { rule -> String? in
            let dates = rule.seasons.filter { $0.area == nil }.map(\.text).joined(separator: ", ")
            guard free, !dates.isEmpty else { return range }
            return T(isToday ? "verdict.season.line.today" : "verdict.season.line.day", dates)
        }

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

    /// Gibt die Tabelle für diesen Tag her, dass keine Schonzeit läuft? Nie, wenn ein Gewässer oder eine Verwechslungsart etwas anderes
    /// sagen könnte, auch nicht, wenn nur örtlich eine Schonzeit läuft.
    static func hasNoSeason(_ outcome: RuleOutcome, date: Date) -> Bool {
        guard let rule = outcome.rule, outcome.areaNote == nil, outcome.lookalike == nil else { return false }
        let day = MonthDay(date: date)
        return !rule.seasons.contains { $0.contains(day) }
    }

    /// Liegt eine geschätzte Spanne ganz über dem Schonmaß (und unter der Obergrenze eines Entnahmefensters)? Dann ist „Bitte nachmessen“
    /// kein Urteil mehr, der Vorbehalt der Schätzung bleibt. Berührt sie das Schonmaß, bleibt es beim Nachmessen.
    static func isAboveByGuess(_ outcome: RuleOutcome, length: LengthInfo) -> Bool {
        guard let span = length.span, outcome.lookalike == nil else { return false }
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

    /// Nach der Tabelle spricht nichts gegen das Mitnehmen: kein Maß oder selbst gemessen darüber, keine Schonzeit. Nur dann steht
    /// „Entnommen“ ohne Warnung da. Reine Logik, getestet.
    static func isClear(_ outcome: RuleOutcome, length: LengthInfo) -> Bool {
        guard outcome.verdict == .legal || outcome.verdict == .notVerified, let rule = outcome.rule else { return false }
        guard outcome.areaNote == nil else { return false }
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
        case .ink: return FangStyle.ink
        case .warn: return FangStyle.warn
        case .bad: return FangStyle.bad
        }
    }
}

/// Das Urteil ohne Kasten: Titel, Maß, Schonzeit und die Quelle in einer Zeile. Antippen öffnet die ganze Regel mit der amtlichen Stelle.
struct VerdictBlock: View {
    /// Auf der Fangkarte steht die Antwort über dem Lineal, Schonzeit und Quelle stehen darunter.
    enum Part { case all, answer, facts }

    @Environment(\.dynamicTypeSize) private var typeSize
    let text: VerdictText
    /// Das Schonmaß steht schon am Lineal darüber.
    var hidesSize = false
    var part = Part.all
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 2) {
                if part != .facts { answer }
                if part != .answer { facts }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .multilineTextAlignment(.leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("verdict.rule"))
    }

    @ViewBuilder private var answer: some View {
        Text(text.title)
            .font(FangStyle.font(22, .semibold))
            .foregroundStyle(text.color)
            .wholeWords(text.title, lines: typeSize.isAccessibilitySize ? 4 : 3)
            .fixedSize(horizontal: false, vertical: true)
        if let caveat = text.caveat { line(caveat, 15, weight: .semibold) }
        if text.explains, !text.detail.isEmpty { line(text.detail, 15) }
    }

    @ViewBuilder private var facts: some View {
        if !text.explains, !text.detail.isEmpty, !hidesSize { line(text.detail, 15) }
        if let season = text.season { line(season, 15) }
        ForEach(text.notes, id: \.self) { note in line(note, 15) }
        if typeSize.isAccessibilitySize {
            source.padding(.top, 2)
            link.padding(.top, 2)
        } else {
            // Die Quelle und der Weg zum Amt in einer Zeile; reicht der Platz nicht, darunter.
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    source.lineLimit(1)
                    Spacer(minLength: 0)
                    link.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    source
                    link
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(.top, 2)
        }
    }

    private var source: some View { line(text.source, 13, FangStyle.sub) }

    private func line(_ words: String, _ size: CGFloat, _ color: Color = FangStyle.ink, weight: Font.Weight = .regular) -> some View {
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
