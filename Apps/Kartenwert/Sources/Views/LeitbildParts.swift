import SwiftUI
import PhotoCore

// Bausteine aus den Entwürfen (Platz 1 je Bildschirm, `entwuerfe/rank.json`), gemeinsam für Karte und Münze.

/// Urteil-Stempel ganz oben im Ergebnis (Grundstil „Grading-Etikett“): „Wertvoll“, „Ein paar Euro“ oder „Kleinkram“ und ein Satz.
/// In Graustufen gestaffelt (abstimmung.md Nr. 1): Wertvoll = gefüllte Fläche, Ein paar Euro = Rahmen, Kleinkram = gestrichelt und blass.
struct VerdictBand: View {
    let tier: Valuation.Tier
    let sentence: String
    /// Ohne belegten Preis ist das Urteil eine Vermutung und wird so benannt (Messlatte Nr. 38).
    var presumed = false

    private var fill: Color { tier == .valuable ? KWStyle.v1 : KWStyle.card }
    private var ink: Color {
        switch tier {
        case .valuable: return KWStyle.onV1
        case .medium: return KWStyle.ac2
        case .bulk: return KWStyle.v3
        }
    }
    private var textColor: Color { tier == .valuable ? KWStyle.onV1 : KWStyle.fg }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous)
        HStack(alignment: .center, spacing: 14) {
            stamp
            VStack(alignment: .leading, spacing: 3) {
                if presumed {
                    Text(T("tier.\(tier.rawValue).presumed"))
                        .font(KWStyle.body(13, weight: .bold, relativeTo: .footnote))
                        .foregroundStyle(textColor)
                }
                Text(sentence)
                    .font(KWStyle.body(14, weight: .medium, relativeTo: .subheadline))
                    .foregroundStyle(textColor)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(fill, in: shape)
        .overlay {
            shape.strokeBorder(tier == .bulk ? KWStyle.v3 : KWStyle.line,
                               style: StrokeStyle(lineWidth: KWStyle.border, dash: tier == .bulk ? [4, 3] : []))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(presumed ? T("tier.\(tier.rawValue).presumed") : tier.title)
        .accessibilityValue(sentence)
    }

    /// Stempel: Wort in Titelschrift mit Doppelrahmen, leicht gedreht.
    private var stamp: some View {
        Text(tier.stampWord.uppercased(with: AppLang.locale))
            .font(KWStyle.head(22, relativeTo: .title3))
            .tracking(0.5)
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .foregroundStyle(ink)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .overlay { Rectangle().strokeBorder(ink, style: StrokeStyle(lineWidth: 2, dash: tier == .bulk ? [3, 2] : [])) }
            .padding(3)
            .overlay { Rectangle().strokeBorder(ink, style: StrokeStyle(lineWidth: 1, dash: tier == .bulk ? [3, 2] : [])) }
            .rotationEffect(.degrees(-4))
            .fixedSize()
            .accessibilityHidden(true)
    }
}

/// Seltenheit als fünf Felder (nur Anzeige): links häufig, rechts sehr selten.
struct RarityMeter: View {
    /// 0…1
    let fraction: Double
    let caption: String

    /// Gefüllte Felder (1…5).
    static func filledCells(_ fraction: Double) -> Int {
        min(5, max(1, Int((min(max(fraction, 0), 1) * 5).rounded(.up))))
    }

    var body: some View {
        let filled = Self.filledCells(fraction)
        VStack(alignment: .leading, spacing: 5) {
            HStack(alignment: .firstTextBaseline) {
                KWLabelHead(text: T("rarity.title"))
                Text(caption)
                    .font(KWStyle.body(12, weight: .medium, relativeTo: .caption))
                    .foregroundStyle(KWStyle.mute)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
            }
            HStack(spacing: 4) {
                ForEach(0..<5, id: \.self) { index in
                    Rectangle()
                        .fill(index < filled ? KWStyle.fg : KWStyle.card)
                        .overlay { Rectangle().strokeBorder(KWStyle.line, lineWidth: KWStyle.hairline) }
                        .frame(height: 10)
                }
            }
            HStack {
                Text(T("rarity.common"))
                Spacer()
                Text(T("rarity.rare"))
            }
            .font(KWStyle.body(12, relativeTo: .caption2))
            .foregroundStyle(KWStyle.mute)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("rarity.title"))
        .accessibilityValue(caption)
    }
}

/// „Echte Verkäufe ansehen“: öffnet die Suche nach verkauften Stücken im Browser. Die App selbst sendet dabei nichts.
/// `compact`: nur der umrandete Knopf (neben „In die Sammlung“); der Hinweis steht dann bei den Kleintexten.
struct SoldItemsButton: View {
    @Environment(\.openURL) private var openURL
    let url: URL?
    var compact = false

    var body: some View {
        if let url {
            VStack(alignment: .leading, spacing: 4) {
                Button {
                    Haptics.tap()
                    openURL(url)
                } label: {
                    Label(compact ? T("sold.short") : T("sold.button"), systemImage: "arrow.up.right.square")
                }
                .buttonStyle(.kwOutline)
                if !compact {
                    Text(T("sold.footnote")).font(KWStyle.body(12, relativeTo: .caption)).foregroundStyle(KWStyle.mute)
                }
            }
        }
    }
}

/// Umschalter Karte · Münze (Startseite), eckig mit Rahmen.
struct KindToggle: View {
    @Binding var kind: ItemKind

    var body: some View {
        KWSegmented(options: ItemKind.allCases.map { (value: $0, title: $0.title) }, selection: $kind)
            .frame(maxWidth: 190)
    }
}

/// Schrittleiste „1 Foto · 2 Ausgabe · 3 Wert“ über der Ausgabe-Auswahl.
struct StepBar: View {
    /// 1…3
    let current: Int

    var body: some View {
        HStack(spacing: 0) {
            ForEach(1...3, id: \.self) { step in
                let isOn = step == current
                Text(step < current ? T("steps.\(step)") + " ✓" : T("steps.\(step)"))
                    .font(KWStyle.body(13, weight: .bold, relativeTo: .footnote))
                    .lineLimit(1)
                    .minimumScaleFactor(0.7)
                    .foregroundStyle(isOn ? KWStyle.onFg : KWStyle.fg)
                    .frame(maxWidth: .infinity, minHeight: 30)
                    .background(isOn ? KWStyle.fg : KWStyle.card)
                if step < 3 { Rectangle().fill(KWStyle.line).frame(width: KWStyle.border) }
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .clipShape(RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous))
        .overlay { RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous).strokeBorder(KWStyle.line, lineWidth: KWStyle.border) }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("steps.a11y", current))
    }
}

/// Eine Ausgabe in der Auswahl „Welche Ausgabe liegt vor dir?“.
struct EditionOption: Identifiable {
    let id: Int
    /// Sprach-Kürzel („DE“) oder leer.
    let code: String
    let title: String
    let detail: String
    /// „Erkennst du an: …“ (aus vorhandenen Varianten-Texten) oder leer.
    let hint: String
    let action: () -> Void
}

/// Ausgabe „Frage für Frage“ (Astra-Abstimmung Runde 1): Hat eine Ausgabe ein Erkennungsmerkmal, fragt die App zuerst
/// genau danach („Siehst du …?“) mit Ja und Nein gleich gewichtet. Ja nimmt diese Ausgabe, Nein fragt nach dem Merkmal
/// der nächsten Ausgabe. „Ich weiß nicht – alle Ausgaben zeigen“ (und das Ende der Fragen) zeigt die Liste aller
/// Ausgaben ohne Vorauswahl; der breite Knopf nimmt die angetippte. Kein Preis je Zeile (Messlatte Nr. 37).
struct EditionPicker: View {
    let options: [EditionOption]
    var onFix: (() -> Void)?
    @State private var selected: Int?
    /// Position in `askable`, nach der gerade gefragt wird; `nil` = Liste aller Ausgaben.
    @State private var asking: Int? = 0

    /// Ausgaben mit Erkennungsmerkmal, nach denen einzeln gefragt werden kann.
    private var askable: [EditionOption] { options.filter { !$0.hint.isEmpty } }

    private var current: EditionOption? {
        guard let asking, asking < askable.count, options.count > 1 else { return nil }
        return askable[asking]
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let option = current {
                question(option)
            } else {
                ForEach(options) { option in
                    row(option)
                }
                Button {
                    Haptics.success()
                    if let selected, let option = options.first(where: { $0.id == selected }) { option.action() }
                } label: {
                    Text(T("choose.take"))
                }
                .buttonStyle(.kwFilled)
                .disabled(selected == nil)
            }
            HStack(alignment: .firstTextBaseline) {
                if let onFix {
                    Button(T("choose.none"), action: onFix)
                        .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                        .underline()
                        .foregroundStyle(KWStyle.fg)
                }
                Spacer(minLength: 8)
                Text(T("choose.priceLater"))
                    .font(KWStyle.body(12, relativeTo: .caption))
                    .foregroundStyle(KWStyle.mute)
            }
        }
        .onAppear {
            if options.count == 1 { selected = options.first?.id }
        }
    }

    /// Eine Frage zum Erkennungsmerkmal einer Ausgabe; Ja und Nein gleich groß.
    private func question(_ option: EditionOption) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 6) {
                Text(T("choose.ask.step", (asking ?? 0) + 1, askable.count))
                    .font(KWStyle.body(12, weight: .bold, relativeTo: .caption))
                    .foregroundStyle(KWStyle.mute)
                Text(T("choose.ask", option.hint))
                    .font(KWStyle.body(20, weight: .bold, relativeTo: .title3))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    if !option.code.isEmpty {
                        Text(option.code)
                            .font(KWStyle.body(12, weight: .bold, relativeTo: .caption))
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .overlay { Rectangle().strokeBorder(KWStyle.line, lineWidth: KWStyle.border) }
                    }
                    Text(T("choose.ask.then", option.title))
                        .font(KWStyle.body(14, relativeTo: .subheadline))
                        .foregroundStyle(KWStyle.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .kwCard()
            KWButtonPair {
                Button {
                    Haptics.success()
                    option.action()
                } label: { Text(T("choose.yes")) }
                .buttonStyle(.kwOutline)
                Button {
                    Haptics.tick()
                    let next = (asking ?? 0) + 1
                    asking = next < askable.count ? next : nil
                } label: { Text(T("choose.no")) }
                .buttonStyle(.kwOutline)
            }
            Button {
                Haptics.tick()
                asking = nil
            } label: {
                Text(T("choose.showAll"))
                    .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                    .underline()
                    .foregroundStyle(KWStyle.fg)
            }
            .buttonStyle(.plain)
        }
        .foregroundStyle(KWStyle.fg)
    }

    private func row(_ option: EditionOption) -> some View {
        let isOn = option.id == selected
        let shape = RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous)
        return Button {
            Haptics.tick()
            selected = option.id
        } label: {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: isOn ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(isOn ? KWStyle.ac : KWStyle.fg)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 8) {
                        if !option.code.isEmpty {
                            Text(option.code)
                                .font(KWStyle.body(12, weight: .bold, relativeTo: .caption))
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .overlay { Rectangle().strokeBorder(KWStyle.line, lineWidth: KWStyle.border) }
                        }
                        Text(option.title)
                            .font(KWStyle.body(17, weight: .bold, relativeTo: .headline))
                            .multilineTextAlignment(.leading)
                    }
                    if !option.detail.isEmpty {
                        Text(option.detail)
                            .font(KWStyle.body(13, relativeTo: .footnote))
                            .foregroundStyle(KWStyle.mute)
                            .multilineTextAlignment(.leading)
                    }
                    if !option.hint.isEmpty {
                        KWDashedLine().padding(.vertical, 4)
                        (Text(T("choose.hint")).bold() + Text(" " + option.hint))
                            .font(KWStyle.body(13, relativeTo: .footnote))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(KWStyle.card, in: shape)
            .overlay { shape.strokeBorder(isOn ? KWStyle.ac : KWStyle.line, lineWidth: isOn ? 3 : KWStyle.border) }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isOn ? .isSelected : [])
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
