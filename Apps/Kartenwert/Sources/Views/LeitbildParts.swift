import SwiftUI
import PhotoCore

// Bausteine aus den Entwürfen (Platz 1 je Bildschirm, `entwuerfe/rank.json`), gemeinsam für Karte und Münze.

/// Urteil als ein Satz direkt unter dem Preis (Blindtest Claude Runde 3 Nr. 2): keine Kapsel „Ein paar Euro“ und keine
/// zweite Zeile „Vermutlich …“ mehr, die nur den Preis wiederholten. VoiceOver nennt die Einstufung weiter (ohne Beleg
/// als Vermutung, Messlatte Nr. 38).
struct VerdictLine: View {
    let tier: Valuation.Tier
    let sentence: String
    /// Ohne belegten Preis ist das Urteil eine Vermutung und wird so vorgelesen.
    var presumed = false

    var body: some View {
        Text(sentence)
            .font(KWStyle.body(15, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityLabel(presumed ? T("tier.\(tier.rawValue).presumed") : tier.title)
            .accessibilityValue(sentence)
    }
}

/// Seltenheit als fünf feine Striche 4 pt mit 3 pt Lücke (nur Anzeige): gefüllt in Akzent, leer #E9EBEF (Blindtest 2 Nr. 3).
struct RarityMeter: View {
    /// 0…1
    let fraction: Double
    let caption: String
    /// Skala „häufig … sehr selten“ unter den Strichen; aus, wenn die Beschriftung schon ein solches Wort ist (Münze).
    var showsScale = true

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
            HStack(spacing: 3) {
                ForEach(0..<5, id: \.self) { index in
                    Capsule()
                        .fill(index < filled ? KWStyle.ac : KWStyle.barEmpty)
                        .frame(height: 4)
                }
            }
            if showsScale {
                HStack {
                    Text(T("rarity.common"))
                    Spacer()
                    Text(T("rarity.rare"))
                }
                .font(KWStyle.body(12, relativeTo: .caption2))
                .foregroundStyle(KWStyle.mute)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("rarity.title"))
        .accessibilityValue(caption)
    }
}

/// „Echte Verkäufe ansehen“ als schlichter Textlink, fast schwarz mit Pfeil (Blindtest Claude Runde 4 Nr. 1) (Blindtest Claude Runde 3 Nr. 4: kein zweiter Knopf neben
/// „In die Sammlung“): öffnet die Suche nach verkauften Stücken im Browser. Die App selbst sendet dabei nichts; das sagt
/// der Hinweis für VoiceOver und der aufklappbare Hinweis des Bildschirms.
struct SoldItemsButton: View {
    @Environment(\.openURL) private var openURL
    let url: URL?

    var body: some View {
        if let url {
            Button {
                Haptics.tap()
                openURL(url)
            } label: {
                HStack(spacing: 4) {
                    Text(T("sold.button"))
                        .multilineTextAlignment(.leading)
                    Image(systemName: "arrow.up.right")
                        .font(.footnote.weight(.semibold))
                        .accessibilityHidden(true)
                }
                .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
                // Fast schwarz mit Pfeil statt Akzent (Blindtest Claude Runde 4 Nr. 1: Akzent nur für Daten und Auswahl).
                .foregroundStyle(KWStyle.fg)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityHint(T("sold.footnote"))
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

/// Schritt-Anzeige über der Ausgabe-Auswahl: Fortschrittslinie 2 pt; „Schritt 2 von 3“ nur für VoiceOver.
struct StepBar: View {
    /// 1…3
    let current: Int

    var body: some View {
        let fraction = CGFloat(min(max(current, 1), 3)) / 3
        // Nur die Linie: „Frage x von y“ steht schon in der Frage-Karte (zwei „… von 3“ untereinander verwirren).
        VStack(alignment: .leading, spacing: 6) {
            GeometryReader { proxy in
                ZStack(alignment: .leading) {
                    Capsule().fill(KWStyle.line)
                    Capsule().fill(KWStyle.ac).frame(width: proxy.size.width * fraction)
                }
            }
            .frame(height: 2)
        }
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
            quietLinks
            Text(T("choose.priceLater"))
                .font(KWStyle.body(12, relativeTo: .caption))
                .foregroundStyle(KWStyle.mute)
        }
        .onAppear {
            if options.count == 1 { selected = options.first?.id }
        }
    }

    /// Leise Text-Knöpfe in einer Zeile (bei wenig Platz untereinander): „alle Ausgaben zeigen“ (nur während der Fragen)
    /// und „Selbst eintragen“. Ohne Unterstreichung, fast schwarz mit 44 pt Tippfläche (Blindtest Claude Runde 4 Nr. 1: keine
    /// Akzent-Links mehr).
    @ViewBuilder
    private var quietLinks: some View {
        let showAll = current != nil
        if showAll || onFix != nil {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 16) {
                    if showAll { showAllButton }
                    if let onFix { fixButton(onFix) }
                    Spacer(minLength: 0)
                }
                VStack(alignment: .leading, spacing: 0) {
                    if showAll { showAllButton }
                    if let onFix { fixButton(onFix) }
                }
            }
        }
    }

    private var showAllButton: some View {
        Button {
            Haptics.tick()
            asking = nil
        } label: {
            Text(T("choose.showAll"))
                .font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.fg)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private func fixButton(_ onFix: @escaping () -> Void) -> some View {
        Button(action: onFix) {
            Text(T("choose.none"))
                .font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline))
                .foregroundStyle(KWStyle.fg)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minHeight: 44, alignment: .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    /// Eine Frage zum Erkennungsmerkmal einer Ausgabe; Ja und Nein gleich groß.
    private func question(_ option: EditionOption) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            VStack(alignment: .leading, spacing: 8) {
                Text(T("choose.ask.step", (asking ?? 0) + 1, askable.count))
                    .font(KWStyle.body(13, relativeTo: .footnote))
                    .foregroundStyle(KWStyle.mute)
                Text(T("choose.ask", option.hint))
                    .font(KWStyle.head(20, relativeTo: .title3))
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    if !option.code.isEmpty {
                        Text(option.code)
                            .font(KWStyle.body(14, weight: .medium, relativeTo: .subheadline))
                            .foregroundStyle(KWStyle.mute)
                    }
                    Text(T("choose.ask.then", option.title))
                        .font(KWStyle.body(14, relativeTo: .subheadline))
                        .foregroundStyle(KWStyle.mute)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .kwCard()
            KWButtonPair(spacing: 12) {
                Button {
                    Haptics.success()
                    option.action()
                } label: { Text(T("choose.yes")) }
                .buttonStyle(.kwSoft)
            } second: {
                Button {
                    Haptics.tick()
                    let next = (asking ?? 0) + 1
                    asking = next < askable.count ? next : nil
                } label: { Text(T("choose.no")) }
                .buttonStyle(.kwSoft)
            }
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
                                .font(KWStyle.body(14, weight: .medium, relativeTo: .subheadline))
                                .foregroundStyle(KWStyle.mute)
                        }
                        Text(option.title)
                            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
                            .multilineTextAlignment(.leading)
                    }
                    if !option.detail.isEmpty {
                        Text(option.detail)
                            .font(KWStyle.body(13, relativeTo: .footnote))
                            .foregroundStyle(KWStyle.mute)
                            .multilineTextAlignment(.leading)
                    }
                    if !option.hint.isEmpty {
                        KWHairline().padding(.vertical, 4)
                        (Text(T("choose.hint")).bold() + Text(" " + option.hint))
                            .font(KWStyle.body(13, relativeTo: .footnote))
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(KWStyle.card, in: shape)
            .overlay { shape.strokeBorder(isOn ? KWStyle.ac : KWStyle.line, lineWidth: isOn ? 1.5 : KWStyle.border) }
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
