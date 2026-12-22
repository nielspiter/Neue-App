import SwiftUI

/// GP-0351 (Bündel 10, Soll-Abgleich Video 7, Punkt 5c): Ziel im Fortschritt ohne Sollbereich, nur mit dem Vorschau-Schalter
/// `Z2PreviewFlags.progressGoal`. Gegenstück zu `Z2GoalRangeSummaryCard`: statt des Bereichs das Tagesziel, die Lage des
/// Wochenschnitts (drunter, drin, drüber, dazu immer ein Zeichen) und die Annäherung. Zahlen aus `Z2TargetProgress`.
/// Farben und Maße aus `SurfaceStyle` (Test D276).
struct Z2TargetGoalSummaryCard: View {
    let summary: Z2TargetProgress.Summary
    private var style: SurfaceStyle { SurfaceStyle.current }

    var body: some View {
        VStack(alignment: .leading, spacing: style.spacing.s) {
            Text(T("gp351.goal.title")).font(.headline).foregroundColor(style.primaryText.color)
                .accessibilityAddTraits(.isHeader)
            Text(goalTitle).font(.subheadline.weight(.semibold)).foregroundColor(style.secondaryText.color)
            // GP-0348: Zahl schon in der gewählten Einheit, darum `Z2Units.sentence` statt `T()`.
            Text(Z2Units.sentence("gp351.goal.target", Z2Balance.energy(summary.target)))
                .font(.system(.title3, design: style.numberDesign).weight(.bold))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
                .fixedSize(horizontal: false, vertical: true)
            if let average = summary.average, let state = summary.state {
                Label(Z2Units.sentence(Z2TargetProgress.statusKey(state), Z2Balance.energy(average)),
                      systemImage: state.symbol)
                    .font(.subheadline)
                    .foregroundColor(style.primaryText.color)
                    .fixedSize(horizontal: false, vertical: true)
                // GP-0370 (D5): wie beim Sollbereich erst ab dem ersten Tag im Ziel.
                if summary.inTarget > 0 {
                    Text(T("gp351.goal.daysIn", summary.inTarget, summary.rated))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
                // Wie GP-0347: nur die gute Nachricht; ohne Annäherung steht hier nichts.
                if summary.approaching == true {
                    Text(T("gp351.goal.closer"))
                        .font(.footnote)
                        .foregroundColor(style.secondaryText.color)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceCard()
        .accessibilityElement(children: .combine)
    }

    private var goalTitle: String {
        switch summary.goal {
        case .lose: return T("gp300.goal.lose")
        case .hold: return T("gp300.goal.hold")
        case .gain: return T("gp300.goal.gain")
        }
    }
}
