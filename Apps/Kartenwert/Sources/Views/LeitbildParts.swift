import SwiftUI
import PhotoCore

// Bausteine aus den Entwürfen (Platz 1 je Bildschirm, `entwuerfe/rank.json`), gemeinsam für Karte und Münze.

/// Urteil-Band ganz oben im Ergebnis (Entwurf Ergebnis A1): „Wertvoll“, „Ein paar Euro“ oder „Kleinkram“ und ein Satz.
struct VerdictBand: View {
    @Environment(\.theme) private var theme
    let tier: Valuation.Tier
    let sentence: String
    /// Ohne belegten Preis ist das Urteil eine Vermutung und wird so benannt (Messlatte Nr. 38).
    var presumed = false

    private var tint: Color {
        switch tier {
        case .valuable: return AppRecipe.gold
        case .medium: return theme.accent
        case .bulk: return Color.readableSecondary
        }
    }

    var body: some View {
        HStack(alignment: .center, spacing: 12) {
            Image(systemName: tier.systemImage)
                .font(.title2.weight(.bold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(tint, in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(presumed ? T("tier.\(tier.rawValue).presumed") : tier.title)
                    .font(theme.heading(.title3))
                Text(sentence)
                    .font(theme.font(.subheadline))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(14)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(tint.opacity(0.12), in: RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: theme.cornerRadius, style: .continuous).strokeBorder(tint.opacity(0.35), lineWidth: 1)
        }
        .accessibilityElement(children: .combine)
    }
}

/// Seltenheit als Regler (nur Anzeige): links häufig, rechts sehr selten.
struct RarityMeter: View {
    @Environment(\.theme) private var theme
    /// 0…1
    let fraction: Double
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(T("rarity.title")).font(theme.font(.subheadline, weight: .semibold))
                Spacer()
                Text(caption).font(theme.font(.subheadline)).foregroundStyle(.secondary)
            }
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.readableSecondary.opacity(0.18))
                    Capsule()
                        .fill(LinearGradient(colors: [theme.accent, AppRecipe.gold], startPoint: .leading, endPoint: .trailing))
                        .frame(width: max(14, proxy.size.width * fraction))
                    Circle()
                        .fill(.white)
                        .overlay { Circle().strokeBorder(AppRecipe.gold, lineWidth: 3) }
                        .frame(width: 18, height: 18)
                        .offset(x: max(0, proxy.size.width * fraction - 9))
                }
            }
            .frame(height: 18)
            HStack {
                Text(T("rarity.common")).font(theme.font(.caption2)).foregroundStyle(.secondary)
                Spacer()
                Text(T("rarity.rare")).font(theme.font(.caption2)).foregroundStyle(.secondary)
            }
        }
        .padding(14)
        .cardSurface()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("rarity.title"))
        .accessibilityValue(caption)
    }
}

/// „Echte Verkäufe ansehen“: öffnet die Suche nach verkauften Stücken im Browser. Die App selbst sendet dabei nichts.
struct SoldItemsButton: View {
    @Environment(\.theme) private var theme
    @Environment(\.openURL) private var openURL
    let url: URL?

    var body: some View {
        if let url {
            VStack(alignment: .leading, spacing: 4) {
                Button {
                    Haptics.tap()
                    openURL(url)
                } label: {
                    Label(T("sold.button"), systemImage: "arrow.up.right.square")
                }
                .buttonStyle(.secondary)
                Text(T("sold.footnote")).font(theme.font(.caption)).foregroundStyle(.secondary)
            }
        }
    }
}

/// Umschalter Karte · Münze (Startseite).
struct KindToggle: View {
    @Environment(\.theme) private var theme
    @Binding var kind: ItemKind

    var body: some View {
        HStack(spacing: 4) {
            ForEach(ItemKind.allCases) { option in
                let isOn = option == kind
                Button {
                    Haptics.tick()
                    withAnimation(.spring(response: 0.3)) { kind = option }
                } label: {
                    Label(option.title, systemImage: option.systemImage)
                        .font(theme.font(.subheadline, weight: .semibold))
                        .foregroundStyle(isOn ? theme.onAccent : Color.readableSecondary)
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .background(isOn ? theme.accent : Color.clear, in: Capsule())
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .padding(4)
        .background(Color.readableSecondary.opacity(0.12), in: Capsule())
    }
}

extension Valuation {
    /// Seltenheit einer Karte aus der gedruckten Seltenheit und Variante, grob auf 0…1 (nur für den Regler).
    static func rarityFraction(rarity: String, variant: String) -> Double {
        let text = (rarity + " " + variant).lowercased()
        let steps: [(String, Double)] = [
            ("secret", 0.95), ("hyper", 0.95), ("special illustration", 0.9), ("gold", 0.9), ("1st edition", 0.85),
            ("ultra", 0.8), ("full art", 0.75), ("mythic", 0.75), ("illustration", 0.7), ("double rare", 0.65),
            ("holo", 0.55), ("foil", 0.5), ("rare", 0.45), ("uncommon", 0.25), ("common", 0.1)
        ]
        return steps.first { text.contains($0.0) }?.1 ?? 0.3
    }

    /// Wort zur Seltenheit (Beschriftung des Reglers).
    static func rarityWord(_ fraction: Double) -> String {
        switch fraction {
        case ..<0.2: return T("rarity.word.1")
        case ..<0.4: return T("rarity.word.2")
        case ..<0.6: return T("rarity.word.3")
        case ..<0.8: return T("rarity.word.4")
        default: return T("rarity.word.5")
        }
    }
}
