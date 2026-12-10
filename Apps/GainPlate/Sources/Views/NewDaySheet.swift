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
    private func rangeRow(_ range: Z2TargetRange.Range) -> some View {
        let position: Z2TargetRange.Position = Z2TargetRange.position(eaten: summary.eaten.kcal, in: range)
        return VStack(alignment: .leading, spacing: style.spacing.xs) {
            Z2TwoPart(minGap: 0) {
                Text(T("macro.kcal")).font(.headline).foregroundColor(style.primaryText.color)
            } trailing: {
                Text(Z2Units.relabel(T("gp300.range.eaten", Z2Balance.energy(shownKcal))))
                    .font(.subheadline).monospacedDigit()
                    .foregroundColor(style.secondaryText.color)
            }
            Text(Z2Units.relabel(T("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high))))
                .font(.caption)
                .foregroundColor(style.secondaryText.color)
            Label(T(Z2DaySheetRange.wordKey(position)), systemImage: Z2DaySheetRange.symbol(position))
                .font(.caption)
                .foregroundColor(style.primaryText.color)
        }
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private var shownKcal: Double {
        summary.hasEstimates ? ApproxDisplay.kcal(summary.eaten.kcal) : summary.eaten.kcal
    }

    private func title(_ macro: SurfaceMacro) -> String {
        switch macro {
        case .protein: return T("macro.protein")
        case .carbs: return T("macro.carbs")
        case .fat: return T("macro.fat")
        }
    }

    private func row(_ title: String, eaten: Double, target: Double, unit: String, color: Color) -> some View {
        let share: Double = target > 0 ? min(max(eaten / target, 0), 1) : 0
        let reached: Bool = NewDayStatus.reached(eaten: eaten, target: target)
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
                }
            }
            .frame(height: 8)
            .accessibilityHidden(true)
            HStack(spacing: style.spacing.xs) {
                // D220 (Stufe 2): Haken statt Farbe; der Text sagt es schon, darum für Vorlesen ausgeblendet.
                if range == nil, let symbol = NewDayStatus.symbol(reached: reached, stage2: NewDayStatus.isStage2()) {
                    Image(systemName: symbol)
                        .font(.caption)
                        .foregroundColor(style.primaryText.color)
                        .accessibilityHidden(true)
                }
                Text(range != nil ? T("gp300.macros.note") : (reached ? T("ns.day.reached") : T("ns.day.open")))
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
}
