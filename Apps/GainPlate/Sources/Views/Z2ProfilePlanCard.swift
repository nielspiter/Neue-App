import SwiftUI
import SwiftData

/// GP-0304 (Vorschlag Zweitmeinung, Platz 1 im Profil; Niels wählt noch): Plan-Karte oben im Profil mit Ziel,
/// Tagesbedarf, Sollbereich und dem Knopf „Ziel neu berechnen“. Hinter Schalter `gp.profilePlanCard` (ab Werk aus) und
/// nur, wenn der Sollbereich an ist. Aussehen nur über `SurfaceStyle.current`.
enum Z2ProfilePlanCard {
    static let switchKey = "gp.profilePlanCard"

    static func isOn(defaults: UserDefaults = .standard) -> Bool {
        Z2TargetRange.isOn(defaults: defaults) && defaults.bool(forKey: switchKey)
    }

    static func goalTitleKey(_ goal: Z2TargetRange.Goal) -> String {
        switch goal {
        case .lose: return "gp300.goal.lose"
        case .hold: return "gp300.goal.hold"
        case .gain: return "gp300.goal.gain"
        }
    }
}

struct Z2ProfilePlanCardView: View {
    let protection: Bool
    @Environment(PlanStore.self) private var planStore
    @Query(sort: \WeightEntry.date, order: .reverse) private var weights: [WeightEntry]
    private var style: SurfaceStyle { SurfaceStyle.current }

    private var range: Z2TargetRange.Range? {
        Z2TargetRange.current(plan: planStore.plan, latestKg: weights.first?.kg, protection: protection)
    }

    var body: some View {
        if let range {
            VStack(alignment: .leading, spacing: style.spacing.s) {
                Text(T("gp304.title")).font(.headline).foregroundColor(style.primaryText.color)
                line(T("gp302.goal"), T(Z2ProfilePlanCard.goalTitleKey(range.goal)))
                line(T("gp300.goal.need"), Z2Units.relabel(T("gp300.range.eaten", Z2Balance.energy(range.need))))
                line(T("gp300.goal.range"),
                     Z2Units.relabel(T("gp300.range.band", Z2Balance.energy(range.low), Z2Balance.energy(range.high))))
                NavigationLink {
                    Z2RecalculateView()
                } label: {
                    Label(T("gp302.title"), systemImage: "arrow.clockwise")
                }
                .buttonStyle(SurfacePrimaryButtonStyle())
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .surfaceCard()
        }
    }

    private func line(_ title: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title).foregroundColor(style.secondaryText.color)
            Spacer(minLength: style.spacing.s)
            Text(value)
                .font(.system(.body, design: style.numberDesign).weight(.semibold))
                .monospacedDigit()
                .foregroundColor(style.primaryText.color)
        }
        .accessibilityElement(children: .combine)
    }
}
