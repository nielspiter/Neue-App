import SwiftUI
import PhotoCore

/// GP-0065 (D235, Inventar Nr. 16): Tempo-Karte auf „Ziel und Tempo“ in Stufe 2 mit `-z2Pace YES` (Regeln in `Z2Pace`).
/// Große Zahl, der vorhandene Tempo-Schieber (`PaceTrack`, Grenzen und Schritte wie in Stufe 1) und darunter ein Kasten
/// „Bei diesem Tempo erreichst du … etwa am <Datum>“. Ändert selbst nichts am Plan: der Schieber setzt nur die Vorschau,
/// gespeichert wird wie bisher mit „Übernehmen“.
struct Z2PaceCard: View {
    @Environment(\.theme) private var theme
    private var style: SurfaceStyle { SurfaceStyle.current }
    let plan: GainPlan
    let preview: GoalChange.Preview
    let currentKg: Double
    let value: Binding<Double>
    /// GP-0343 (H3): Grenzen mit Sollbereich (`Z2TargetRange.paceRange(plan:within:)`); `nil` = wie bisher.
    var paceLimits: ClosedRange<Double>? = nil

    var body: some View {
        let limits: ClosedRange<Double> = paceLimits ?? GoalLimits.paceRange(plan: plan)
        let range: ClosedRange<Double> = Z2TargetRange.sliderRange(limits, plan: plan)
        let recommended: ClosedRange<Double> = GoalLimits.recommendedPace(plan: plan)
        let reach: Z2Pace.Reach = Z2Pace.reach(currentKg: currentKg, targetKg: preview.targetWeight,
                                               paceKgPerWeek: preview.pace)
        Card(padding: GPSpace.outer) {
            VStack(alignment: .leading, spacing: style.spacing.m) {
                Text(T("gx.goal.pace")).font(GPText.section.font).foregroundStyle(Color.surfaceSecondary)
                HStack(alignment: .firstTextBaseline, spacing: style.spacing.xs) {
                    Text(Z2Pace.paceText(preview.pace))
                        .font(theme.font(.largeTitle, weight: .bold))
                        .monospacedDigit()
                        .contentTransition(.numericText(value: preview.pace))
                    Text(T("gx.goal.pace.unit")).font(.title3).foregroundStyle(Color.surfaceSecondary)
                }
                // Der Schieber sagt Wert und Einheit selbst an („0,25 Kilogramm je Woche“); die Zahl nicht doppelt vorlesen.
                .accessibilityHidden(true)
                PaceTrack(value: value, range: range, recommended: recommended, hint: Z2Voice.paceHint(recommended: recommended))
                    .frame(minHeight: 44)
                    .disabled(!Z2TargetRange.sliderMovable(limits))
                Text(T("gx.goal.pace.recommended", Z2Pace.paceText(recommended.lowerBound),
                       Z2Pace.paceText(recommended.upperBound)))
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if !preview.paceRecommended {
                    Label(preview.pace > recommended.upperBound ? T("gx.goal.pace.fast") : T("gx.goal.pace.slow"),
                          systemImage: "info.circle")
                        .font(GPText.caption.font)
                        .fixedSize(horizontal: false, vertical: true)
                }
                reachBox(reach)
            }
        }
    }

    @ViewBuilder
    private func reachBox(_ reach: Z2Pace.Reach) -> some View {
        switch reach {
        case .date(let date, _):
            VStack(alignment: .leading, spacing: style.spacing.xs) {
                Text(T("s2.pace.reach", preview.targetWeight.oneDecimal))
                    .font(.subheadline)
                    .fixedSize(horizontal: false, vertical: true)
                Text(Z2Pace.dateText(date))
                    .font(theme.font(.title2, weight: .bold))
                    .fixedSize(horizontal: false, vertical: true)
                Text(T("s2.pace.reach.note"))
                    .font(GPText.caption.font).foregroundStyle(Color.surfaceSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(GPSpace.outer)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(RoundedRectangle(cornerRadius: SurfaceStyle.current.cardRadius, style: .continuous)
                .fill(theme.accent.opacity(0.10)))
            .accessibilityElement(children: .combine)
        case .reached:
            Text(T("s2.pace.reached"))
                .font(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
                .padding(GPSpace.outer)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(RoundedRectangle(cornerRadius: SurfaceStyle.current.cardRadius, style: .continuous)
                    .fill(theme.accent.opacity(0.10)))
        case .none:
            EmptyView()
        }
    }
}
