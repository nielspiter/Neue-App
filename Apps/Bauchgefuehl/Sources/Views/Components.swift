import SwiftUI
import PhotoCore

/// Symbol der Stufe in ihrer Farbe, ohne Fläche dahinter.
struct VerdictDot: View {
    let verdict: Verdict
    var size: CGFloat = 24

    var body: some View {
        Image(systemName: verdict.symbol)
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(verdict.color)
            .frame(width: size + 4)
            .accessibilityLabel(verdict.short)
    }
}

/// Koffein-Balken bis zur Tagesgrenze, mit Markierung für ein neues Getränk.
struct CaffeineBar: View {
    let today: Int
    var adding: Int = 0

    private var limit: Double { Double(Caffeine.dailyLimit) }

    var body: some View {
        GeometryReader { proxy in
            let width = proxy.size.width
            let base = min(Double(today) / limit, 1)
            let extra = min(Double(today + adding) / limit, 1) - base
            ZStack(alignment: .leading) {
                Capsule().fill(Color.secondary.opacity(0.15))
                Capsule()
                    .fill(color(for: today + adding).opacity(0.4))
                    .frame(width: width * (base + max(extra, 0)))
                Capsule()
                    .fill(color(for: today))
                    .frame(width: width * base)
            }
        }
        .frame(height: 8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("caffeine.a11y", today + adding, Caffeine.dailyLimit))
    }

    private func color(for mg: Int) -> Color {
        if mg > Caffeine.dailyLimit { return Verdict.avoid.color }
        if mg > Caffeine.dailyLimit * 3 / 4 { return Verdict.caution.color }
        return Pass.stamp
    }
}

/// Hinweis mit Quelle und Hebamme/Ärztin, unter jedem Ergebnis und in der Liste.
struct BauchSourceNote: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(T("disclaimer.midwife"))
            Text(T("disclaimer.noMedication"))
            Text(T("disclaimer.sources"))
        }
        .font(Pass.caption)
        .foregroundStyle(Pass.mute)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Name des Nährstoffs ("Gut für dich").
enum NutrientStyle {
    static func name(_ nutrient: String) -> String {
        let known = ["folate", "iodine", "iron", "calcium", "omega3", "protein", "fibre", "vitamin_d", "b12"]
        return known.contains(nutrient) ? T("nutrient.\(nutrient)") : nutrient
    }
}
