import SwiftUI
import PhotoCore

/// Drei Lampen nebeneinander, die passende leuchtet. "Nicht erkennbar" lässt alle gedimmt.
struct TrafficLight: View {
    let verdict: Verdict
    var size: CGFloat = 22

    var body: some View {
        HStack(spacing: size * 0.35) {
            lamp(.ok)
            lamp(.caution)
            lamp(.avoid)
        }
        .padding(.horizontal, size * 0.45)
        .padding(.vertical, size * 0.35)
        .background(Color.black.opacity(0.78), in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(verdict.title)
    }

    private func lamp(_ level: Verdict) -> some View {
        let lit = level == verdict
        return Circle()
            .fill(level.color.opacity(lit ? 1 : 0.22))
            .frame(width: size, height: size)
            .shadow(color: lit ? level.color.opacity(0.8) : .clear, radius: lit ? size * 0.4 : 0)
    }
}

/// Urteil als Stempel (Grundstil „Mutterpass“), ersetzt die Ampel im Ergebnis.
struct VerdictStamp: View {
    let verdict: Verdict

    var body: some View {
        Text(verdict.short.uppercased())
            .font(Pass.head(15, relativeTo: .headline))
            .tracking(0.8)
            .foregroundStyle(verdict.color)
            .padding(.horizontal, 9).padding(.vertical, 6)
            .background(Pass.paper)
            .overlay(RoundedRectangle(cornerRadius: 2).stroke(verdict.color, lineWidth: 2.5))
            .rotationEffect(.degrees(-6))
            .accessibilityLabel(verdict.title)
    }
}

/// Kleines Quadrat mit Symbol für eine Zutat oder einen Eintrag (eckig wie im Vorsorgeheft).
struct VerdictDot: View {
    let verdict: Verdict
    var size: CGFloat = 28

    var body: some View {
        Image(systemName: verdict.symbol)
            .font(.system(size: size * 0.55, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(verdict.color, in: RoundedRectangle(cornerRadius: 2))
            .accessibilityLabel(verdict.short)
    }
}

/// Kleine Beschriftung in Ampel-Farbe ("Passt", "Vorsicht", "Lieber nicht").
struct VerdictTag: View {
    @Environment(\.theme) private var theme
    let verdict: Verdict
    var text: String?

    var body: some View {
        Text(text ?? verdict.short)
            .font(theme.font(.caption, weight: .semibold))
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .foregroundStyle(verdict.color)
            .overlay(RoundedRectangle(cornerRadius: 2).stroke(verdict.color.opacity(0.6), lineWidth: 1))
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
                    .fill(color(for: today + adding).opacity(0.45))
                    .frame(width: width * (base + max(extra, 0)))
                Capsule()
                    .fill(color(for: today))
                    .frame(width: width * base)
            }
        }
        .frame(height: 12)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("caffeine.a11y", today + adding, Caffeine.dailyLimit))
    }

    private func color(for mg: Int) -> Color {
        if mg > Caffeine.dailyLimit { return Verdict.avoid.color }
        if mg > Caffeine.dailyLimit * 3 / 4 { return Verdict.caution.color }
        return Verdict.ok.color
    }
}

/// Hinweis mit Quelle und Hebamme/Ärztin, unter jedem Ergebnis und in der Liste.
struct BauchSourceNote: View {
    @Environment(\.theme) private var theme

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            MedicalDisclaimer(text: T("disclaimer.midwife"))
            Label(T("disclaimer.noMedication"), systemImage: "pills")
                .font(theme.font(.footnote, weight: .semibold))
                .foregroundStyle(.secondary)
            Label(T("disclaimer.sources"), systemImage: "books.vertical")
                .font(theme.font(.footnote))
                .foregroundStyle(.secondary)
        }
    }
}

/// Symbol je Nährstoff ("Gut für dich").
enum NutrientStyle {
    static func symbol(_ nutrient: String) -> String {
        switch nutrient {
        case "folate": return "leaf.fill"
        case "iodine": return "drop.triangle.fill"
        case "iron": return "bolt.heart.fill"
        case "calcium": return "circle.hexagongrid.fill"
        case "omega3": return "fish.fill"
        case "protein": return "figure.strengthtraining.functional"
        case "fibre": return "leaf.circle.fill"
        case "vitamin_d": return "sun.max.fill"
        default: return "sparkles"
        }
    }

    static func name(_ nutrient: String) -> String {
        let known = ["folate", "iodine", "iron", "calcium", "omega3", "protein", "fibre", "vitamin_d", "b12"]
        return known.contains(nutrient) ? T("nutrient.\(nutrient)") : nutrient
    }
}
