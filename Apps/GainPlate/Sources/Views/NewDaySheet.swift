import SwiftUI
import PhotoCore

/// Tagesübersicht (D30): je Wert ein Balken „gegessen von Ziel“ und ein ruhiger Stand. Bewusst ohne Punktzahl und ohne
/// Rot für „zu wenig“ oder „zu viel“ (Schutz vor Druck); nur sichtbar, wo Zahlen gezeigt werden dürfen.
struct NewDaySheet: View {
    let summary: NewTodaySummary
    /// GP-0118: Plan für die Tageswertung (Stufe 2). Ohne Plan gibt es keine Wertung (keine Ersatz-Ziele).
    var plan: GainPlan? = nil
    /// GP-0189 (F7, Variante A): Ballaststoffe und Zucker hier statt auf „Heute“; nil = keine Zeilen (bisher).
    var micros: [NewTodayMicros.Value]? = nil
    /// GP-0350: Schutz-Bremse des gezeigten Tages (`Z2DayTargets.braked`); nil = heutige Bremse des Plans (bisher).
    var dayBraked: Bool? = nil
    /// GP-0349: laufender Tag (wie `Z2RangeCard.isRunningDay`): unter dem Sollbereich neutral „unterwegs“.
    var isRunningDay: Bool = false
    /// GP-0309: mit Sollbereich zeigt das Blatt die Lage zum Bereich statt der Tagesnote (95/115/105) und die Nährwerte
    /// nur zur Orientierung, damit es der Karte auf „Heute“ nicht widerspricht.
    var range: Z2TargetRange.Range? = nil
    @Environment(\.dismiss) private var dismiss
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: style.spacing.m) {
                    // GP-0118: Tageswertung nur Stufe 2 und nie im Schutzfall (dort bleibt „erreicht/noch offen“).
                    if showsScore {
                        NewDayScoreCard(score: NewDayScore.score(summary: summary, hasPlan: plan != nil))
                    }
                    if let range {
                        rangeRow(range)
                    } else if Z2OneCount.mode() == .target {
                        // GP-0349: Sollbereich aus (neue Oberfläche, Stufe 2): Kalorien nach derselben Regel wie die
                        // Bilanz-Karte auf „Heute“ (`Z2Balance.state`), Wort „im Tagesziel“.
                        row(T("macro.kcal"), eaten: shownKcal, target: summary.targets.kcal, unit: "kcal",
                            color: style.kcalAccent.color,
                            zone: Z2Balance.state(eaten: shownKcal, goal: summary.targets.kcal, isBudget: summary.isBudget))
                    } else {
                        row(T("macro.kcal"), eaten: shownKcal, target: summary.targets.kcal, unit: "kcal",
                            color: style.kcalAccent.color)
                    }
                    ForEach(style.macroOrder, id: \.self) { macro in
                        if let target = summary.targetAmount(macro) {
                            row(title(macro), eaten: summary.eatenAmount(macro), target: target, unit: "g",
                                color: style.accent(for: macro).color)
                        }
                    }
                    if let micros, !micros.isEmpty {
                        VStack(alignment: .leading, spacing: style.spacing.xs) {
                            Text(T("gp189.daysheet.micros"))
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(style.primaryText.color)
                                .accessibilityAddTraits(.isHeader)
                            ForEach(micros, id: \.key) { value in
                                Text(Z2TileVariant.microText(value))
                                    .font(.subheadline).monospacedDigit()
                                    .foregroundColor(style.secondaryText.color)
                            }
                        }
                    }
                    NavigationLink {
                        NewRingsExplainedView()
                    } label: {
                        Label(T("ns.rings.title"), systemImage: "info.circle")
                            .font(.subheadline)
                            // DA-0027: Stufe 2 mindestens 44 pt Tippfläche.
                            .frame(minHeight: NewDayStatus.isStage2() ? 44 : nil, alignment: .leading)
                    }
                    Text(T(showsScore ? "ns.day.score.note" : "ns.day.note"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(style.spacing.m)
            }
            .background(style.background.color)
            .navigationTitle(T("ns.day.title"))
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button(T("common.close")) { dismiss() } }
            }
        }
    }

    private var showsScore: Bool {
        range == nil && NewDayScore.isShown(stage2: NewDayScore.isStage2(), gate: GateState.current(plan: plan))
    }

    /// GP-0309: Kalorien gegen den Sollbereich (Wort und Zeichen, nicht nur Farbe).
    /// GP-0349: dieselbe Lage wie die Karte auf „Heute“ (gleiche gezeigte Zahl, laufender Tag, Ziel über dem Bereich).
    private func rangeRow(_ range: Z2TargetRange.Range) -> some View {
        let verdict: Z2OneCount.RangeVerdict = Z2OneCount.rangeVerdict(
            eaten: shownKcal, range: range, target: summary.targets.kcal, braked: dayBraked ?? Z2TargetRange.brakeRaised(plan: plan),
            isRunningDay: isRunningDay)
        return VStack(alignment: .leading, spacing: style.spacing.xs) {
            Z2TwoPart(minGap: 0) {
                Text(T("macro.kcal")).font(.headline).foregroundColor(style.primaryText.color)
            } trailing: {
                Text(Z2Units.sentence("gp300.range.eaten", Z2Balance.energy(shownKcal)))
                    .font(.subheadline).monospacedDigit()
                    .foregroundColor(style.secondaryText.color)
            }
            Text(Z2Units.sentence("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high)))
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
            Label(verdictText(verdict, range: range), systemImage: Z2DaySheetRange.verdictSymbol(verdict))
                .font(.caption)
                .foregroundColor(style.primaryText.color)
        }
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    /// Wort zur Lage, wie auf der Karte; Zahlen schon in der gewählten Einheit (GP-0348: `Z2Units.sentence`).
    private func verdictText(_ verdict: Z2OneCount.RangeVerdict, range: Z2TargetRange.Range) -> String {
        switch verdict {
        case .onTheWay:
            let toGo = Z2TargetRange.stillToGo(eaten: shownKcal, in: range) ?? (low: 0.0, high: 0.0)
            return Z2Units.sentence("gp301.range.onTheWay", Z2Balance.energy(toGo.low), Z2Balance.energy(toGo.high))
        case .raisedForSafety: return T("gp314.range.raised")
        case .targetAbove: return T("gp343.range.targetAbove")
        case .below: return T(Z2DaySheetRange.wordKey(.below))
        case .inside: return T(Z2DaySheetRange.wordKey(.inside))
        case .above: return T(Z2DaySheetRange.wordKey(.above))
        }
    }

    /// GP-0350: dieselbe Rundung wie Karte und Zählung.
    private var shownKcal: Double {
        Z2OneCount.shownKcal(summary.eaten.kcal, hasEstimates: summary.hasEstimates)
    }

    private func title(_ macro: SurfaceMacro) -> String {
        switch macro {
        case .protein: return T("macro.protein")
        case .carbs: return T("macro.carbs")
        case .fat: return T("macro.fat")
        }
    }

    /// `zone`: GP-0349, Kalorien mit Sollbereich aus in der neuen Oberfläche (Stufe 2): Lage nach `Z2Balance.state`
    /// statt „erreicht ab 95 %“ (ohne Obergrenze). Sonst `nil` (Nährwerte und Stufe 1 wie bisher).
    private func row(_ title: String, eaten: Double, target: Double, unit: String, color: Color,
                     zone: Z2Balance.State? = nil) -> some View {
        let share: Double = target > 0 ? min(max(eaten / target, 0), 1) : 0
        let reached: Bool = NewDayStatus.reached(eaten: eaten, target: target)
        let symbol: String? = zone.map { Z2DayZone.symbol($0) }
            ?? NewDayStatus.symbol(reached: reached, stage2: NewDayStatus.isStage2())
        let status: String = zone.map { T(Z2DayZone.wordKey($0)) } ?? (reached ? T("ns.day.reached") : T("ns.day.open"))
        return VStack(alignment: .leading, spacing: style.spacing.xs) {
            Z2TwoPart(minGap: 0) {
                Text(title).font(.headline).foregroundColor(style.primaryText.color)
            } trailing: {
                Text(T("ns.day.of", eaten.whole, target.whole, unit))
                    .font(.subheadline).monospacedDigit()
                    .foregroundColor(style.secondaryText.color)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(style.cardBorder.color)
                    Capsule().fill(color).frame(width: geo.size.width * share)
                    // Mehr als der Richtwert: die Kerbe zeigt, wo er liegt.
                    if let notch = Z2MacroInfoCard.notch(eaten, of: target) { Z2GuideNotch(share: notch, width: geo.size.width) }
                }
            }
            .frame(height: 8)
            .accessibilityHidden(true)
            HStack(spacing: style.spacing.xs) {
                // D220 (Stufe 2): Haken statt Farbe; der Text sagt es schon, darum für Vorlesen ausgeblendet.
                if range == nil, let symbol {
                    Image(systemName: symbol)
                        .font(.caption)
                        .foregroundColor(style.primaryText.color)
                        .accessibilityHidden(true)
                }
                Text(range != nil ? T("gp300.macros.note") : status)
                    .font(.caption)
                    .foregroundColor(style.secondaryText.color)
            }
        }
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }
}

/// GP-0309: Wort und Zeichen für die Lage zum Sollbereich im Tagesblatt (−, ✓, +; nie nur Farbe).
enum Z2DaySheetRange {
    static func wordKey(_ position: Z2TargetRange.Position) -> String {
        switch position {
        case .below: return "gp300.word.below"
        case .inside: return "gp300.word.inside"
        case .above: return "gp300.word.above"
        }
    }

    static func symbol(_ position: Z2TargetRange.Position) -> String {
        switch position {
        case .below: return "minus.circle"
        case .inside: return "checkmark.circle"
        case .above: return "plus.circle"
        }
    }

    /// GP-0349: Zeichen wie auf der Karte „Heute“ (unterwegs, Schutz, Hinweis), sonst wie oben.
    static func verdictSymbol(_ verdict: Z2OneCount.RangeVerdict) -> String {
        switch verdict {
        case .onTheWay: return "figure.walk"
        case .raisedForSafety: return "shield"
        case .targetAbove: return "info.circle"
        case .below: return symbol(Z2TargetRange.Position.below)
        case .inside: return symbol(Z2TargetRange.Position.inside)
        case .above: return symbol(Z2TargetRange.Position.above)
        }
    }
}

/// GP-0349: Wort und Zeichen der Kalorien-Zeile im Tagesblatt mit Sollbereich aus (neue Oberfläche, Stufe 2): dieselbe
/// Regel und derselbe Begriff „im Tagesziel“ wie die Bilanz-Karte (`Z2Balance.state`); über der Zone ruhig „über dem
/// Tagesziel“, nie rot.
enum Z2DayZone {
    static func wordKey(_ state: Z2Balance.State) -> String {
        switch state {
        case .under: return "ns.day.open"
        case .inTarget: return "gp349.day.inTarget"
        case .over: return "gp349.day.over"
        }
    }

    static func symbol(_ state: Z2Balance.State) -> String {
        switch state {
        case .under: return "circle"
        case .inTarget: return "checkmark.circle.fill"
        case .over: return "plus.circle"
        }
    }
}
