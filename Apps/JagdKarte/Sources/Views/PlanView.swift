import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen: vier Schritte bis zur ersten Ansitz-Entscheidung, dann geht es auf die Karte.
/// Die Antwort „Wie jagst du?“ bestimmt Reihenfolge und Erklärung: Pächter zeichnen zuerst das Revier, mit Begehungsschein
/// sind die Sitze wichtiger als die Grenze, Jungjäger bekommen den Wind zuerst erklärt.
struct PlanView: View {
    var role: String?
    let onContinue: () -> Void

    struct Step: Equatable {
        var symbol: String
        var key: String
        var detail: String
    }

    static func steps(role: String?) -> [Step] {
        let draw = Step(symbol: "pencil.and.outline", key: "plan.s1", detail: "plan.s1.d")
        let seats = Step(symbol: "chair.lounge", key: "plan.s2", detail: "plan.s2.d")
        let wind = Step(symbol: "wind", key: "plan.s3", detail: "plan.s3.d")
        let log = Step(symbol: "scope", key: "plan.s4", detail: "plan.s4.d")
        switch role {
        case "guest": return [seats, wind, log, Step(symbol: draw.symbol, key: draw.key, detail: "plan.s1.guest")]
        case "new": return [Step(symbol: "nose", key: "plan.why", detail: "plan.why.d"), draw, seats, wind]
        default: return [draw, seats, wind, log]
        }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: PremiumMetrics.section) {
                    Text(T("plan.title")).jkRole(.title)
                        .padding(.top, PremiumMetrics.section)
                    Text(T("plan.sub")).jkRole(.body).foregroundStyle(.secondary)
                    VStack(spacing: PremiumMetrics.row) {
                        ForEach(Array(Self.steps(role: role).enumerated()), id: \.offset) { item in
                            HStack(alignment: .top, spacing: PremiumMetrics.row) {
                                Text("\(item.offset + 1)")
                                    .font(.headline)
                                    .foregroundStyle(AppRecipe.onSignal)
                                    .frame(width: 32, height: 32)
                                    .background(AppRecipe.signal, in: Circle())
                                VStack(alignment: .leading, spacing: 2) {
                                    Label(T(item.element.key), systemImage: item.element.symbol).jkRole(.bodyStrong)
                                    Text(T(item.element.detail)).jkRole(.note).foregroundStyle(.secondary)
                                }
                                Spacer(minLength: 0)
                            }
                            .padding(PremiumMetrics.outer)
                            .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius, style: .continuous))
                        }
                    }
                    Text(T("plan.privacy")).jkRole(.note).foregroundStyle(.secondary)
                }
                .padding(PremiumMetrics.outer)
            }
            Button(action: onContinue) { Text(T("plan.go")).frame(maxWidth: .infinity) }
                .buttonStyle(.primary)
                .padding(PremiumMetrics.outer)
        }
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
    }
}
