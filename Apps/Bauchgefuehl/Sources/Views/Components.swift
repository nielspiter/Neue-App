import SwiftUI
import PhotoCore

/// Symbol der Stufe in ihrer Farbe, ohne Fläche dahinter.
struct VerdictDot: View {
    let verdict: Verdict
    var size: CGFloat = 24
    /// Neue Gestaltung: „Passt“ nur, wenn noch etwas selbst geprüft wird.
    var needsCheck = false

    var body: some View {
        Image(systemName: needsCheck ? Pass.checkSymbol : verdict.symbol)
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(needsCheck ? Pass.check : verdict.color)
            .frame(width: size + 4)
            .accessibilityLabel(needsCheck ? T("result.check.title") : verdict.title)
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
        return Pass.button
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

/// Zeichen und Wort des Urteils, überall dieselben drei.
struct VerdictLabel: View {
    let verdict: Verdict
    /// Auf der Bauchfläche weiß, sonst in der Farbe der Stufe.
    var onBelly = false

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 4) {
            Image(systemName: verdict.symbol).accessibilityHidden(true)
            Text(verdict.title)
        }
        .font(Pass.body(13, bold: true, relativeTo: .footnote))
        .foregroundStyle(onBelly ? Color.white : verdict.color)
    }
}

/// Anrufen, wenn eine Nummer hinterlegt ist (nur dann mit Hörer), sonst der Weg, sie einzutragen; daneben die Warnzeichen.
struct CallButtons: View {
    @Environment(\.openURL) private var openURL
    @AppStorage(Warning.numberKey) private var number = ""

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 9) { buttons.lineLimit(1) }
            VStack(spacing: 10) { buttons }
        }
    }

    @ViewBuilder
    private var buttons: some View {
        if let url = Warning.telURL(number) {
            Button { openURL(url) } label: { Label(T("call.now"), systemImage: "phone") }
                .buttonStyle(PassOutlineStyle())
                .accessibilityLabel(T("urgent.call", number))
        } else {
            NavigationLink { NumberView() } label: { Text(T("call.add")) }.buttonStyle(PassOutlineStyle())
        }
        NavigationLink { UrgentView() } label: { Text(T("call.when")) }.buttonStyle(PassOutlineStyle(isQuiet: true))
    }
}

/// Warntext im vollen Wortlaut, der erste Satz kräftig.
struct WarningText: View {
    let text: String

    var body: some View {
        let parts = Self.split(text)
        (Text(parts.first).fontWeight(.semibold) + Text(parts.rest))
            .font(Pass.body(17)).foregroundStyle(Pass.ink).lineSpacing(3)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
    }

    static func split(_ text: String) -> (first: String, rest: String) {
        guard let end = text.range(of: ". ") else { return (text, "") }
        return (String(text[..<end.upperBound]), String(text[end.upperBound...]))
    }
}
