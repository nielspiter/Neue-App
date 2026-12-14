import SwiftUI
import PhotoCore

/// Seite nach dem Fragebogen: drei Schritte bis zur ersten Ansitz-Entscheidung, dann geht es auf die Karte.
struct PlanView: View {
    let onContinue: () -> Void

    private let steps: [(String, String, String)] = [
        ("pencil.and.outline", "plan.s1", "plan.s1.d"),
        ("chair.lounge", "plan.s2", "plan.s2.d"),
        ("wind", "plan.s3", "plan.s3.d"),
        ("scope", "plan.s4", "plan.s4.d")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: PremiumMetrics.section) {
            Text(T("plan.title")).textRole(.title)
                .padding(.top, PremiumMetrics.section)
            Text(T("plan.sub")).textRole(.body).foregroundStyle(.secondary)
            VStack(spacing: PremiumMetrics.row) {
                ForEach(Array(steps.enumerated()), id: \.offset) { item in
                    HStack(alignment: .top, spacing: PremiumMetrics.row) {
                        Text("\(item.offset + 1)")
                            .font(.headline)
                            .foregroundStyle(.white)
                            .frame(width: 32, height: 32)
                            .background(AppRecipe.signal, in: RoundedRectangle(cornerRadius: 8, style: .continuous))
                        VStack(alignment: .leading, spacing: 2) {
                            Label(T(item.element.1), systemImage: item.element.0).textRole(.bodyStrong)
                            Text(T(item.element.2)).textRole(.note).foregroundStyle(.secondary)
                        }
                        Spacer(minLength: 0)
                    }
                    .padding(PremiumMetrics.outer)
                    .background(Color(uiColor: .secondarySystemGroupedBackground), in: RoundedRectangle(cornerRadius: PremiumMetrics.cardRadius, style: .continuous))
                }
            }
            Spacer()
            Text(T("plan.privacy")).textRole(.note).foregroundStyle(.secondary)
            Button(action: onContinue) { Text(T("plan.go")).frame(maxWidth: .infinity) }
                .buttonStyle(.primary)
        }
        .padding(PremiumMetrics.outer)
        .background(Color(uiColor: .systemGroupedBackground).ignoresSafeArea())
    }
}
