import SwiftUI
import PhotoCore

/// Was das Urteil auf einen Blick zeigt: Titel, Maß, Zeichen und Farbe. Reine Logik, getestet.
/// Ein unbelegter Tabellenwert wird nie zur Auskunft „erlaubt“: Er nennt nur, wie die Länge zum Schonmaß der Tabelle steht, und
/// darunter steht immer „Ohne Gewähr, bitte amtlich prüfen.“ Grün gibt es nicht.
struct VerdictText: Equatable {
    enum Tone: Equatable { case ink, warn, bad }
    enum Sign: Equatable { case above, close, below, season }

    let title: String
    let detail: String
    let tone: Tone
    /// `nil` = es gibt nichts zu zeichnen (kein Maß in der Tabelle).
    let sign: Sign?
    /// Zusätze, die nie wegfallen dürfen: Verwechslungsart, Gewässer.
    let notes: [String]
    /// Tag des amtlichen Vergleichs, nur bei belegten Arten.
    let checked: String?

    init(outcome: RuleOutcome, species: FishSpecies, region: FishingRegion, length: LengthInfo, date: Date) {
        let rule = outcome.rule
        let judged = outcome.lookalike ?? species
        checked = outcome.unproven || rule == nil ? nil : RulesTables.table(for: region)?.proof(for: judged)?.checked
        var lines: [String] = []
        if let lookalike = outcome.lookalike { lines.append(T("verdict.lookalike", lookalike.title)) }
        if let note = outcome.areaNote { lines.append(T(note)) }
        notes = lines
        let size = rule.flatMap(Self.sizeText).map { T("verdict.size.d", $0.glued, region.title) }

        switch outcome.verdict {
        case .legal, .notVerified:
            guard rule != nil else {
                title = Verdict.notVerified.title
                detail = outcome.areaNote == nil ? (outcome.tableFound ? T("rules.speciesNotListed") : T("rules.notVerified", region.phrase)) : ""
                tone = .ink
                sign = nil
                return
            }
            guard let size else {
                title = T("verdict.noSize")
                detail = region.title
                tone = .ink
                sign = nil
                return
            }
            detail = size
            if case .measured = length {
                title = T("verdict.above")
                tone = .ink
                sign = .above
            } else {
                title = Verdict.measure.title
                tone = .ink
                sign = .close
            }
        case .borderline:
            (title, detail, tone, sign) = (outcome.verdict.title, size ?? "", .warn, .close)
        case .measure:
            (title, detail, tone, sign) = (outcome.verdict.title, size ?? "", .ink, .close)
        case .undersized:
            (title, detail, tone, sign) = (outcome.verdict.title, outcome.areaNote == "club.applied" ? "" : size ?? "", .bad, .below)
        case .oversized:
            (title, detail, tone, sign) = (outcome.verdict.title, size ?? "", .bad, .above)
        case .closedSeason:
            let end = rule.flatMap { Self.seasonEnd($0, date: date) }
            let known = outcome.areaNote == "club.applied" ? nil : end
            (title, detail, tone, sign) = (outcome.verdict.title, known.map { T("verdict.season.d", $0.glued, region.title) } ?? "", .bad, .season)
        case .protected:
            (title, detail, tone, sign) = (outcome.verdict.title, T("verdict.protected.short", region.title), .bad, .season)
        case .confirmSpecies, .checkArea:
            (title, detail, tone, sign) = (outcome.verdict.title, outcome.verdict.detail, .warn, nil)
        }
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

/// Zeichen zum Urteil, 40×40: ein kleines Lineal mit roter Kerbe, der Balken endet davor, daran oder dahinter. Schonzeit = Kalenderblatt.
struct VerdictSign: View {
    let sign: VerdictText.Sign
    let color: Color

    var body: some View {
        Canvas { context, _ in
            if sign == .season {
                var sheet = Path(roundedRect: CGRect(x: 5, y: 7, width: 30, height: 27), cornerRadius: 7)
                sheet.addLines([CGPoint(x: 5, y: 15), CGPoint(x: 35, y: 15)])
                sheet.addLines([CGPoint(x: 13, y: 4), CGPoint(x: 13, y: 9)])
                sheet.addLines([CGPoint(x: 27, y: 4), CGPoint(x: 27, y: 9)])
                context.stroke(sheet, with: .color(color), style: StrokeStyle(lineWidth: 2, lineCap: .round))
                context.stroke(line(12, 24.5, 28, 24.5), with: .color(color), style: StrokeStyle(lineWidth: 4, lineCap: .round))
                return
            }
            var scale = line(4, 11, 36, 11)
            for x in [4.0, 12, 28, 36] { scale.addPath(line(x, 11, x, 16)) }
            context.stroke(scale, with: .color(FangStyle.tick), style: StrokeStyle(lineWidth: 1.6, lineCap: .round))
            let end: Double = sign == .above ? 33 : (sign == .below ? 16 : 24)
            context.stroke(line(6, 27, end, 27), with: .color(color), style: StrokeStyle(lineWidth: 6, lineCap: .round))
            context.stroke(line(22, 8, 22, 34), with: .color(FangStyle.bad), style: StrokeStyle(lineWidth: 2, lineCap: .round))
        }
        .frame(width: 40, height: 40)
        .accessibilityHidden(true)
    }

    private func line(_ x1: Double, _ y1: Double, _ x2: Double, _ y2: Double) -> Path {
        var path = Path()
        path.move(to: CGPoint(x: x1, y: y1))
        path.addLine(to: CGPoint(x: x2, y: y2))
        return path
    }
}

/// Das Urteil ohne Kasten: Zeichen, Titel, Maß laut Tabelle und der Hinweis. Antippen öffnet die ganze Regel mit der amtlichen Stelle.
struct VerdictBlock: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: VerdictText
    /// Bei großer Schrift steht nur der Titel oben, der Rest folgt nach der Auswahl (`VerdictBlock.details`).
    var parts: Parts = .all
    let onOpen: () -> Void

    enum Parts { case all, title, details }

    var body: some View {
        Button(action: onOpen) {
            HStack(alignment: .top, spacing: 14) {
                if let sign = text.sign, !typeSize.isAccessibilitySize {
                    VerdictSign(sign: sign, color: text.color)
                }
                VStack(alignment: .leading, spacing: 2) {
                    if parts != .details { title }
                    if parts != .title { details }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .multilineTextAlignment(.leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(T("verdict.rule"))
    }

    private var title: some View {
        Text(text.title)
            .font(FangStyle.font(22, .semibold))
            .foregroundStyle(text.color)
            .wholeWords(text.title, lines: 3)
            .fixedSize(horizontal: false, vertical: true)
    }

    @ViewBuilder private var details: some View {
        if !text.detail.isEmpty {
            Text(text.detail)
                .font(FangStyle.font(17))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        ForEach(text.notes, id: \.self) { note in
            Text(note)
                .font(FangStyle.font(15))
                .foregroundStyle(FangStyle.ink)
                .fixedSize(horizontal: false, vertical: true)
        }
        (Text(text.checked.map { T("verdict.checked", $0) } ?? T("verdict.noGuarantee")).foregroundColor(FangStyle.sub)
            + Text(verbatim: " ")
            + Text(T("verdict.rule").glued).fontWeight(.semibold).foregroundColor(FangStyle.chartreuse))
            .font(FangStyle.font(13))
            .fixedSize(horizontal: false, vertical: true)
            .padding(.top, 2)
    }
}

/// Die ganze Regel auf einem Blatt: Bundesland, Schonmaß, Schonzeit, Stand, amtliche Stelle, eigene Vereinsregel.
struct RuleSheet: View {
    @Environment(\.dismiss) private var dismiss
    let species: FishSpecies
    @Binding var region: FishingRegion
    var water = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    FangTitle(text: species.title, subtitle: T("result.rules"), size: 22)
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
            .fangBackground()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}
