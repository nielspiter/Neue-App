import SwiftUI
import PhotoCore

/// Was das Urteil auf einen Blick sagt: zuerst, wie die Länge zum Schonmaß steht, dann Maß, Schonzeit und wie sicher die Angabe ist.
/// Reine Logik, getestet. Ein unbelegter Tabellenwert wird nie zur Auskunft „erlaubt“: Er nennt nur, wie die Länge zum Schonmaß der
/// Tabelle steht, und darunter steht immer, dass er nicht amtlich bestätigt ist. Grün gibt es nicht.
struct VerdictText: Equatable {
    enum Tone: Equatable { case ink, warn, bad }

    let title: String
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

    init(outcome: RuleOutcome, species: FishSpecies, region: FishingRegion, length: LengthInfo, date: Date) {
        let rule = outcome.rule
        let judged = outcome.lookalike ?? species
        let isClub = outcome.areaNote == "club.applied"
        let proof = outcome.unproven || rule == nil ? nil : RulesTables.table(for: region)?.proof(for: judged)?.checked
        checked = proof
        if let proof {
            source = T("verdict.checked", proof)
        } else {
            source = rule == nil || isClub ? T("verdict.noGuarantee") : T("verdict.unproven")
        }
        var lines: [String] = []
        if let lookalike = outcome.lookalike { lines.append(T("verdict.lookalike", lookalike.title)) }
        if let note = outcome.areaNote { lines.append(T(note)) }
        notes = lines
        let speaksOfSeason = outcome.verdict == .closedSeason || outcome.verdict == .protected
        season = speaksOfSeason || isClub ? nil : rule.map(Self.seasonText)
        let size = rule.flatMap { rule in
            Self.sizeText(rule).map { T(rule.maxSizeCm == nil ? "verdict.size.d" : "verdict.window.d", $0.glued, region.title) }
        }

        switch outcome.verdict {
        case .legal, .notVerified:
            guard rule != nil else {
                title = Verdict.notVerified.title
                detail = outcome.areaNote == nil ? (outcome.tableFound ? T("rules.speciesNotListed") : T("rules.notVerified", region.phrase)) : ""
                tone = .ink
                return
            }
            guard let size else {
                title = T("verdict.noSize")
                detail = region.title
                tone = .ink
                return
            }
            detail = size
            tone = .ink
            if case .measured = length { title = T("verdict.above") } else { title = Verdict.measure.title }
        case .borderline:
            (title, detail, tone) = (outcome.verdict.title, size ?? "", .warn)
        case .measure:
            (title, detail, tone) = (outcome.verdict.title, size ?? "", .ink)
        case .undersized:
            (title, detail, tone) = (outcome.verdict.title, isClub ? "" : size ?? "", .bad)
        case .oversized:
            (title, detail, tone) = (outcome.verdict.title, size ?? "", .bad)
        case .closedSeason:
            let end = isClub ? nil : rule.flatMap { Self.seasonEnd($0, date: date) }
            (title, detail, tone) = (outcome.verdict.title, end.map { T("verdict.season.d", $0.glued, region.title) } ?? "", .bad)
        case .protected:
            (title, detail, tone) = (outcome.verdict.title, region.title, .bad)
        case .confirmSpecies, .checkArea:
            (title, detail, tone) = (outcome.verdict.title, outcome.verdict.detail, .warn)
        }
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

/// Das Urteil ohne Kasten: Titel, Maß, Schonzeit und wie sicher das ist. Antippen öffnet die ganze Regel mit der amtlichen Stelle.
struct VerdictBlock: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: VerdictText
    let onOpen: () -> Void

    var body: some View {
        Button(action: onOpen) {
            VStack(alignment: .leading, spacing: 2) {
                Text(text.title)
                    .font(FangStyle.font(24, .semibold))
                    .foregroundStyle(text.color)
                    .wholeWords(text.title, lines: 3)
                    .fixedSize(horizontal: false, vertical: true)
                details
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

    @ViewBuilder private var details: some View {
        let first = text.detail.isEmpty ? text.season : text.detail
        if typeSize.isAccessibilitySize || first == nil {
            if let first { line(first, 17) }
        } else if let first {
            // Der Weg zur ganzen Regel steht rechts neben dem Maß.
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                line(first, 17)
                Spacer(minLength: 0)
                link.fixedSize()
            }
        }
        if !text.detail.isEmpty, let season = text.season { line(season, 15) }
        ForEach(text.notes, id: \.self) { note in line(note, 15) }
        line(text.source, 13, FangStyle.sub).padding(.top, 2)
        if typeSize.isAccessibilitySize || first == nil { link.padding(.top, 2) }
    }

    private func line(_ words: String, _ size: CGFloat, _ color: Color = FangStyle.ink) -> some View {
        Text(words)
            .font(FangStyle.font(size))
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
    }

    private var link: some View {
        Text(T("verdict.rule"))
            .font(FangStyle.font(15, .semibold))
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
