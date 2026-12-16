import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Valtago leicht“ nach Projektstandard Design 23:25 (koordination/DESIGN_STANDARD.md): weiß/kühles Grau, SF Pro,
/// Radius 20, feine Linien, Pillenknöpfe in Fast-Schwarz, ein Akzent Ultramarin nur für Auswahl, Fortschritt und Links
/// (Blindtest Claude Runde 3). Vorher „Grading-Etikett“ (abgestimmt 14.12.2026, `entwuerfe/theme-empfehlung.md`).
///
/// Alle Farben, Schriften, Maße und die Stil-Bausteine (Karte, Hinweis-Zeile, Knöpfe, feine Linien)
/// stehen nur hier. Ein anderer Grundstil tauscht diese Datei und `AppRecipe.theme` in `Recipe.swift`; Ablauf, Daten und
/// Texte bleiben. Die anderen Entwürfe liegen in `entwuerfe/` (`kartenwert-entwuerfe.json`).
enum KWStyle {
    // MARK: Farben (hell / dunkel)

    /// Bildschirmgrund (Acrylgrau).
    static let bg = dynamic(0xF6F7F9, 0x0B0B0F)
    /// Etikett, Listen, Beleg.
    static let card = dynamic(0xFFFFFF, 0x16171C)
    /// Schrift, Linien, Fläche des Sucher-Felds.
    static let fg = dynamic(0x111317, 0xF2F3F5)
    /// Schrift auf `fg` (Sucher-Feld, gewählter Umschalter).
    static let onFg = dynamic(0xFFFFFF, 0x111317)
    /// Nebentext: Quelle, Abrufzeit, Kleinschrift.
    static let mute = dynamic(0x6B7280, 0x9CA3AF)
    /// Rahmen 1,5 pt und Trennlinien 1 pt.
    static let line = dynamic(0xECEDF0, 0x2A2C33)
    /// Akzent für alles, was Wert und Sicherheit zeigt (Sicherheitspunkte, Verlauf, eigene Stufe, Auswahl, Fortschritt,
    /// Akzent-Links); etwas wärmeres Indigo nach Blindtest Claude Runde 6 („Meinung zum Akzent“). Schwarz (`fg`) nur für die
    /// eine Haupthandlung, Grün (`gain`) nur für Gewinn.
    static let ac = dynamic(0x4F5BFF, 0x8F98FF)
    /// Helle Tönung des Akzents (gewählte Zeilen, Chips, Fläche unter der Verlaufslinie).
    static let acTint = dynamic(0xEEF0FF, 0x1A1D3A)
    /// Zuwachs (nur die Zahl, z. B. „+38 €“), Blindtest Claude Runde 3 Nr. 8; Verluste bleiben neutral grau (`mute`).
    static let gain = dynamic(0x12A150, 0x3CCB7F)
    /// Schrift auf `ac`.
    static let onAc = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Zweitfarbe nur für den Kern (`AppRecipe.theme`); in den eigenen Ansichten nicht mehr benutzt (eine Akzentfarbe).
    static let ac2 = dynamic(0x111317, 0xF2F3F5)
    /// Schrift auf `ac2`.
    static let onAc2 = dynamic(0xFFFFFF, 0x111317)
    /// Urteil „Wertvoll“ und Karten-Platzhalter.
    static let v1 = dynamic(0xF5B700, 0xF5C431)
    /// Schrift auf `v1` (hell und dunkel gleich).
    static let onV1 = dynamic(0x111317, 0x111317)
    /// Urteil „Kleinkram“.
    static let v3 = dynamic(0x9CA3AF, 0x6B7280)
    /// Schrift auf `v3`.
    static let onV3 = dynamic(0xFFFFFF, 0x121418)
    /// Hinweis („Preis gilt für die englische Fassung“, Ausgabe offen).
    static let warn = dynamic(0x9A6400, 0xF2C14E)
    /// Leere Felder (Seltenheit, Fächer, Gratis-Kästchen).
    static let empty = dynamic(0xE5E7EB, 0x2E3038)
    /// Leere Teile feiner Balken (Seltenheit, Gratis-Zähler, Füllstand), Blindtest 2 Nr. 3.
    static let barEmpty = dynamic(0xE9EBEF, 0x2E3038)
    /// Spur des Wertbands, Blindtest 2 Nr. 2.
    static let track = dynamic(0xECEEF1, 0x2A2C33)
    /// Neutrale Fläche: Kamerakreis, Ja/Nein, Zustandsmarken (Blindtest 2 Nr. 5–7).
    static let soft = dynamic(0xF1F2F4, 0x23252C)
    /// Schrift auf `soft` (Zustandsmarken).
    static let onSoft = dynamic(0x5B5F66, 0xC4C7CE)
    /// Leerer Sicherheitspunkt (neutral, nicht rot).
    static let dotEmpty = dynamic(0xD1D5DB, 0x3A3D45)
    /// Vergangene Säulen im Wertverlauf: neutrales Grau, nur die aktuelle in Akzent (Blindtest Claude Runde 4 Nr. 7).
    static let barPast = dynamic(0xE6E8EE, 0x2E3038)
    /// Hilfslinien im Diagramm 0,5 pt.
    static let grid = dynamic(0xE6E8EC, 0x2A2C33)
    /// Achsentext im Diagramm.
    static let axis = dynamic(0x9AA0A6, 0x8B9099)
    /// Rahmen der nicht gewählten Filter 0,5 pt.
    static let chipLine = dynamic(0xE3E5E8, 0x2A2C33)

    // MARK: Maße

    /// Eckenradius überall (Etiketten, Knöpfe, Felder).
    static let radius: CGFloat = 20
    /// Rahmen.
    static let border: CGFloat = 1
    /// Trennlinien.
    static let hairline: CGFloat = 1
    /// Höhe der Strichcode-Kante.
    static let barcodeHeight: CGFloat = 10

    // MARK: Schriften (Systemschrift SF Pro / SF Pro Rounded)

    /// Titel- und Zahlenschrift; wächst mit der eingestellten Schriftgröße (`relativeTo`).
    /// Feste Schrift-Treppe mit ruhigen Gewichten (Blindtest Claude Runde 6 Nr. 1): große Zahlen (ab 36 pt) mittel statt leicht
    /// und mit gleichbreiten Ziffern, Titel halbfett. Keine Sprünge mehr zwischen dünn und fett.
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        if size >= 36 { return number(size, relativeTo: style) }
        return .system(size: scaled(size, style), weight: .semibold, design: .rounded)
    }

    /// Große Wertzahl (Start, Wert, Ergebnis): mittel, gleichbreite Ziffern (Blindtest Claude Runde 6 Nr. 1).
    static func number(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        Font.system(size: scaled(size, style), weight: .medium, design: .rounded).monospacedDigit()
    }

    /// Preise in Listen und Zeilen: halbfett, gleichbreite Ziffern (Blindtest Claude Runde 6 Nr. 1: Semibold statt Bold).
    static func price(_ size: CGFloat, relativeTo style: Font.TextStyle = .subheadline) -> Font {
        Font.system(size: scaled(size, style), weight: .semibold).monospacedDigit()
    }

    /// Etwas leichtere Titelschrift (Knöpfe in Titelschrift, Stempel klein).
    static func headBold(_ size: CGFloat, relativeTo style: Font.TextStyle = .headline) -> Font {
        .system(size: scaled(size, style), weight: .semibold, design: .rounded)
    }

    /// Textschrift in 400 / 500 / 700; andere Gewichte werden auf die nächste vorhandene Datei gelegt.
    static func body(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        .system(size: scaled(size, style), weight: weight == .bold ? .semibold : weight)
    }

    /// Wächst mit der eingestellten Schriftgröße (wie `relativeTo` bei eigenen Schriften).
    static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: uiTextStyle(style)).scaledValue(for: size)
    }

    static func uiTextStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }

    /// Etikett-Kleinschrift (nur im Etikett-Kopf in Großbuchstaben).
    static let labelSize: CGFloat = 12
    /// Abschnittstitel: normale Schreibweise, 17 pt halbfett (Blindtest 2 Nr. 4).
    static let sectionSize: CGFloat = 17

    // MARK: Hilfen

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    /// Sprach-Kürzel für das Etikett („Deutsch“ → „DE“). Leer, wenn keine Sprache bekannt ist.
    static func languageCode(_ language: String) -> String {
        let text = language.trimmingCharacters(in: .whitespaces).lowercased()
        guard !text.isEmpty else { return "" }
        let table: [(String, String)] = [
            ("deutsch", "DE"), ("german", "DE"), ("allemand", "DE"), ("alemán", "DE"), ("tedesco", "DE"), ("niemiecki", "DE"),
            ("englisch", "EN"), ("english", "EN"), ("anglais", "EN"), ("inglés", "EN"), ("inglese", "EN"), ("inglês", "EN"), ("angielski", "EN"),
            ("franz", "FR"), ("french", "FR"), ("fran", "FR"),
            ("japan", "JP"), ("japon", "JP"), ("giappon", "JP"), ("japo", "JP"),
            ("ital", "IT"), ("spani", "ES"), ("spanish", "ES"), ("espa", "ES"), ("portu", "PT"),
            ("nieder", "NL"), ("dutch", "NL"), ("neerl", "NL"), ("pol", "PL"),
            ("korea", "KO"), ("corea", "KO"), ("chin", "ZH"), ("cinese", "ZH")
        ]
        if let hit = table.first(where: { text.hasPrefix($0.0) || text.contains($0.0) }) { return hit.1 }
        if text.count == 2 { return text.uppercased() }
        return String(text.prefix(2)).uppercased()
    }
}

// MARK: - Grund, Etikett, Abschnittstitel

extension View {
    /// Bildschirmgrund im Acrylgrau (statt `.screenBackground()` des Kerns).
    func kwScreen() -> some View {
        background(KWStyle.bg.ignoresSafeArea())
    }

    /// Karte: Weiß, Ecken 20, kein Rahmen, sehr leichter Schatten 0/1/3 mit 4 % (Blindtest 2 Nr. 8).
    /// Mit `border` ausnahmsweise eine feine Linie (z. B. für eine gewählte Zeile).
    func kwCard(border color: Color? = nil) -> some View {
        let shape = RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous)
        return background(KWStyle.card, in: shape)
            .overlay {
                if let color {
                    shape.strokeBorder(color, lineWidth: KWStyle.hairline)
                }
            }
            .shadow(color: .black.opacity(0.04), radius: 1.5, x: 0, y: 1)
    }
}

/// Gerahmtes Etikett wie im Grading-Slab; mit `barcode` die Strichcode-Kante unten.
struct KWLabel<Content: View>: View {
    var padding: CGFloat = 20
    var barcode = false
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            content
                .padding(padding)
                .frame(maxWidth: .infinity, alignment: .leading)
            if barcode {
                BarcodeEdge()
                    .padding(.horizontal, 4)
                    .padding(.bottom, 4)
            }
        }
        .kwCard()
    }
}

/// Kopfzeile eines Etiketts: kleine, gesperrte Großbuchstaben (nur hier).
struct KWLabelHead: View {
    let text: String
    var trailing: String?

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(text)
                .font(KWStyle.body(KWStyle.labelSize, weight: .bold, relativeTo: .caption))
                .foregroundStyle(KWStyle.mute)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if let trailing {
                Text(trailing)
                    .font(KWStyle.body(KWStyle.labelSize, weight: .bold, relativeTo: .caption))
                    .foregroundStyle(KWStyle.mute)
                    .accessibilityHidden(true)
            }
        }
    }
}

/// Abschnittstitel in normaler Schreibweise, mit Linie darunter.
struct KWSectionTitle: View {
    let text: String
    var trailing: String?

    init(_ text: String, trailing: String? = nil) {
        self.text = text
        self.trailing = trailing
    }

    var body: some View {
        VStack(spacing: 6) {
            HStack(alignment: .firstTextBaseline) {
                Text(text)
                    .font(KWStyle.body(KWStyle.sectionSize, weight: .semibold, relativeTo: .headline))
                    .foregroundStyle(KWStyle.fg)
                Spacer(minLength: 8)
                if let trailing {
                    Text(trailing)
                        .font(KWStyle.body(13, relativeTo: .footnote))
                        .foregroundStyle(KWStyle.mute)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        // 16 pt Abstand im Stapel + 12 pt = 28 pt vor Abschnittstiteln (Blindtest 2 Nr. 8).
        .padding(.top, 12)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Großer Seitentitel („Valtago“, „Sammlung“): 34 pt halbfett, eine Stufe leichter als zuvor (Blindtest Claude Runde 6 Nr. 1).
struct KWPageTitle: View {
    let text: String
    private var scaledSize: CGFloat { KWStyle.scaled(34, .largeTitle) }

    var body: some View {
        Text(text)
            .font(.system(size: scaledSize, weight: .semibold))
            .foregroundStyle(KWStyle.fg)
            .lineLimit(2)
            .minimumScaleFactor(0.8)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Strichcode-Kante (Streifen 2/1/3 pt) unter dem Wert-Etikett. Nur Schmuck.
struct BarcodeEdge: View {
    var height: CGFloat = KWStyle.barcodeHeight

    var body: some View {
        EmptyView()
    }

    private var unusedPattern: some View {
        Canvas { context, size in
            // Muster wie im Entwurf: Striche bei 0–2, 4–5, 8–11, Wiederholung alle 13 pt.
            let bars: [(CGFloat, CGFloat)] = [(0, 2), (4, 1), (8, 3)]
            var x: CGFloat = 0
            while x < size.width {
                for bar in bars where x + bar.0 < size.width {
                    let width = min(bar.1, size.width - x - bar.0)
                    context.fill(Path(CGRect(x: x + bar.0, y: 0, width: width, height: size.height)), with: .color(KWStyle.fg))
                }
                x += 13
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Feine Trennlinie 1 pt in Linienfarbe (ersetzt die frühere gestrichelte Linie).
struct KWHairline: View {
    var body: some View {
        Rectangle()
            .fill(KWStyle.line)
            .frame(height: KWStyle.hairline)
            .accessibilityHidden(true)
    }
}

// MARK: - Knöpfe

/// Hauptknopf: fast schwarze Pille #111317 (dunkel #F2F3F5 mit dunkler Schrift), ohne Verlauf und Schatten
/// (Blindtest Claude Runde 3: Akzent nicht als Knopf-Fläche).
struct KWFilledButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(16, weight: .bold, relativeTo: .headline))
            .foregroundStyle(KWStyle.onFg)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(KWStyle.fg.opacity(isEnabled ? 1 : 0.4), in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Knopf: weiße Pille (Höhe 52) mit feiner Linie, dunkle Schrift.
struct KWOutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = Capsule()
        return configuration.label
            .font(KWStyle.body(16, weight: .semibold, relativeTo: .headline))
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(KWStyle.card, in: shape)
            .overlay { shape.strokeBorder(KWStyle.line, lineWidth: KWStyle.hairline) }
            .opacity(configuration.isPressed ? 0.7 : (isEnabled ? 1 : 0.5))
    }
}

/// Ruhiger Antwort-Knopf (Ja/Nein): 48 pt hoch, neutrale Fläche ohne Rahmen, 17 pt mittel (Blindtest 2 Nr. 6).
struct KWSoftButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(17, weight: .medium, relativeTo: .headline))
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 48)
            .background(KWStyle.soft, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : (isEnabled ? 1 : 0.5))
    }
}

/// Bestätigen-Knopf im Akzent (Blindtest Claude Runde 5 Nr. 2: der Akzent hat feste Aufgaben, u. a. „Diese Ausgabe
/// nehmen“). Pille 52 pt, Schrift `onAc`; sonst wie `KWFilledButtonStyle`.
struct KWAccentButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(16, weight: .bold, relativeTo: .headline))
            .foregroundStyle(KWStyle.onAc)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(KWStyle.ac.opacity(isEnabled ? 1 : 0.4), in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

extension ButtonStyle where Self == KWAccentButtonStyle {
    static var kwAccent: KWAccentButtonStyle { KWAccentButtonStyle() }
}

/// Feiner Fortschrittsbalken 4 pt im Akzent auf hellem Grund (Gratis-Zähler, Blindtest Claude Runde 5 Nr. 2).
struct KWProgressBar: View {
    /// 0…1
    let fraction: Double
    var height: CGFloat = 4

    var body: some View {
        GeometryReader { proxy in
            ZStack(alignment: .leading) {
                Capsule().fill(KWStyle.barEmpty)
                Capsule()
                    .fill(KWStyle.ac)
                    .frame(width: proxy.size.width * CGFloat(min(max(fraction, 0), 1)))
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Fortschritt in Abschnitten (Fragen zur Ausgabe): `done` von `total` Abschnitten im Akzent, Rest hell, 4 pt hoch.
struct KWStepBar: View {
    let total: Int
    let done: Int

    var body: some View {
        HStack(spacing: 4) {
            ForEach(0..<max(total, 1), id: \.self) { index in
                Capsule()
                    .fill(index < done ? KWStyle.ac : KWStyle.barEmpty)
                    .frame(height: 4)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

extension ButtonStyle where Self == KWSoftButtonStyle {
    static var kwSoft: KWSoftButtonStyle { KWSoftButtonStyle() }
}

extension ButtonStyle where Self == KWFilledButtonStyle {
    static var kwFilled: KWFilledButtonStyle { KWFilledButtonStyle() }
}

extension ButtonStyle where Self == KWOutlineButtonStyle {
    static var kwOutline: KWOutlineButtonStyle { KWOutlineButtonStyle() }
}

/// Zwei Knöpfe nebeneinander; bei großer Schrift rutschen sie untereinander.
struct KWButtonPair<First: View, Second: View>: View {
    var spacing: CGFloat = 10
    @ViewBuilder var first: First
    @ViewBuilder var second: Second

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: spacing) {
                first
                second
            }
            VStack(spacing: spacing) {
                first
                second
            }
        }
    }
}

/// Umschalter mit Rahmen (Karte · Münze, Liste · Seiten): gewählter Teil gefüllt.
struct KWSegmented<Value: Hashable>: View {
    let options: [(value: Value, title: String)]
    @Binding var selection: Value

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { index in
                let option = options[index]
                let isOn = option.value == selection
                Button {
                    Haptics.tick()
                    selection = option.value
                } label: {
                    Text(option.title)
                        .font(KWStyle.body(15, weight: .bold, relativeTo: .subheadline))
                        .lineLimit(1)
                        .minimumScaleFactor(0.8)
                        .foregroundStyle(isOn ? KWStyle.fg : KWStyle.mute)
                        .padding(.horizontal, 12)
                        .frame(minWidth: 64, minHeight: 36)
                        .frame(maxWidth: .infinity)
                        .background(isOn ? KWStyle.card : Color.clear, in: Capsule())
                        .shadow(color: .black.opacity(isOn ? 0.06 : 0), radius: 4, y: 1)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .fixedSize(horizontal: false, vertical: true)
        .padding(3)
        .background(KWStyle.empty.opacity(0.6), in: Capsule())
    }
}

// MARK: - Hinweis

/// Genau ein kurzer Hinweis je Bildschirm (Blindtest Claude Runde 3 Nr. 1): eine graue 13-pt-Zeile, mit (i) zum Aufklappen,
/// wenn es Einzelheiten gibt. Die Einzelheiten (ohne Gewähr, woher die Zahl kommt, was der Link tut) bleiben so erreichbar.
struct KWCaveat: View {
    let text: String
    var details: [String] = []
    @State private var isOpen = false

    private var detailText: String {
        details.filter { !$0.isEmpty }.joined(separator: "\n\n")
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if detailText.isEmpty {
                Text(text)
                    .fixedSize(horizontal: false, vertical: true)
            } else {
                Button {
                    withAnimation(.easeOut(duration: 0.2)) { isOpen.toggle() }
                } label: {
                    HStack(alignment: .firstTextBaseline, spacing: 5) {
                        Text(text)
                            .multilineTextAlignment(.leading)
                            .fixedSize(horizontal: false, vertical: true)
                        Image(systemName: isOpen ? "chevron.up" : "info.circle")
                            .accessibilityHidden(true)
                    }
                    .frame(minHeight: 32, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityHint(T("caveat.more"))
                if isOpen {
                    Text(detailText)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .font(KWStyle.body(13, relativeTo: .footnote))
        .foregroundStyle(KWStyle.mute)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Sicherheit der Erkennung als drei 6-pt-Punkte im Akzent, Text grau (Blindtest Claude Runde 6, Ergebnis Nr. 4); ersetzt in der App
/// `ConfidenceBadge(style: .dots)` des Kerns, der die Akzentfarbe nimmt. Gleiche Angaben und gleicher VoiceOver-Text.
struct KWConfidenceDots: View {
    let confidence: Confidence
    var reason: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 8) {
                HStack(spacing: 4) {
                    ForEach(1...3, id: \.self) { step in
                        Circle()
                            .fill(step <= confidence.level ? KWStyle.ac : KWStyle.dotEmpty)
                            .frame(width: 6, height: 6)
                    }
                }
                Text(confidence.title)
                    .font(KWStyle.body(13, weight: .medium, relativeTo: .footnote))
                    .foregroundStyle(KWStyle.mute)
            }
            if let reason, !reason.isEmpty {
                Text(reason)
                    .font(KWStyle.body(13, relativeTo: .footnote))
                    .foregroundStyle(KWStyle.mute)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([confidence.title, reason].compactMap { $0 }.joined(separator: ". "))
    }
}

// MARK: - Abzeichen-Zeile

/// Kleines Abzeichen unter dem Namen im Ergebnis (Blindtest Claude Runde 6 Nr. 2): „Holo“, „Rare“, „Deutsch ▾“. Neutral
/// auf `soft`, mit `accent` helle Akzent-Fläche und Akzent-Schrift. 13 pt mittel, einzeilig.
struct KWChip: View {
    let text: String
    var accent = false
    /// SF-Symbol hinter dem Text (z. B. „chevron.down“ für „ändern“).
    var trailingSymbol: String?

    var body: some View {
        HStack(spacing: 4) {
            Text(text)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            if let trailingSymbol {
                Image(systemName: trailingSymbol)
                    .font(.caption2.weight(.semibold))
                    .accessibilityHidden(true)
            }
        }
        .font(KWStyle.body(13, weight: .medium, relativeTo: .footnote))
        .foregroundStyle(accent ? KWStyle.ac : KWStyle.onSoft)
        .padding(.horizontal, 10)
        .frame(minHeight: 28)
        .background(accent ? KWStyle.acTint : KWStyle.soft, in: Capsule())
    }
}

/// Sicherheit als Abzeichen: drei 6-pt-Punkte im Akzent und das Wort („Recht sicher“) grau (Blindtest Claude Runde 6 Nr. 2, 4).
struct KWConfidenceChip: View {
    let confidence: Confidence

    var body: some View {
        HStack(spacing: 6) {
            HStack(spacing: 3) {
                ForEach(1...3, id: \.self) { step in
                    Circle()
                        .fill(step <= confidence.level ? KWStyle.ac : KWStyle.dotEmpty)
                        .frame(width: 6, height: 6)
                }
            }
            Text(confidence.title)
                .font(KWStyle.body(13, weight: .medium, relativeTo: .footnote))
                .foregroundStyle(KWStyle.onSoft)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
        }
        .padding(.horizontal, 10)
        .frame(minHeight: 28)
        .background(KWStyle.soft, in: Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(confidence.title)
    }
}

/// Zeilen mit Umbruch für Abzeichen: so viele nebeneinander wie passen, dann die nächste Zeile (nie abgeschnitten).
struct KWFlowLayout: Layout {
    var spacing: CGFloat = 6

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = arrange(maxWidth: proposal.width ?? .infinity, subviews: subviews)
        let width = rows.map { $0.width }.max() ?? 0
        let height = rows.reduce(0) { $0 + $1.height } + spacing * CGFloat(max(rows.count - 1, 0))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = arrange(maxWidth: bounds.width, subviews: subviews)
        var y = bounds.minY
        for row in rows {
            var x = bounds.minX
            for item in row.items {
                subviews[item.index].place(
                    at: CGPoint(x: x, y: y + (row.height - item.size.height) / 2),
                    proposal: ProposedViewSize(width: item.size.width, height: item.size.height)
                )
                x += item.size.width + spacing
            }
            y += row.height + spacing
        }
    }

    private struct Item {
        let index: Int
        let size: CGSize
    }

    private struct Row {
        var items: [Item] = []
        var width: CGFloat = 0
        var height: CGFloat = 0
    }

    private func arrange(maxWidth: CGFloat, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var current = Row()
        for index in subviews.indices {
            let ideal = subviews[index].sizeThatFits(.unspecified)
            let width = min(ideal.width, maxWidth)
            let size = width < ideal.width
                ? subviews[index].sizeThatFits(ProposedViewSize(width: width, height: nil))
                : ideal
            let needed = current.items.isEmpty ? size.width : current.width + spacing + size.width
            if !current.items.isEmpty, needed > maxWidth {
                rows.append(current)
                current = Row()
            }
            current.width = current.items.isEmpty ? size.width : current.width + spacing + size.width
            current.height = max(current.height, size.height)
            current.items.append(Item(index: index, size: size))
        }
        if !current.items.isEmpty { rows.append(current) }
        return rows
    }
}

// MARK: - Fächer, Münz-Symbol, Beleg

/// Füllstand der letzten Ordnerseite (neun Fächer) als feine Linie 4 pt: gefüllt in Akzent, Rest #E9EBEF (Blindtest 2 Nr. 3).
struct FillStrip: View {
    let filled: Int
    var width: CGFloat = 54

    var body: some View {
        let fraction = CGFloat(min(max(filled, 0), 9)) / 9
        ZStack(alignment: .leading) {
            Capsule().fill(KWStyle.barEmpty)
            Capsule()
                .fill(KWStyle.ac)
                .frame(width: width * fraction)
        }
        .frame(width: width, height: 4)
        .accessibilityHidden(true)
    }
}

/// Eigenes Münz-Symbol: Rand, Rändelung (gestrichelt), Wertzeichen.
struct CoinSymbol: View {
    var size: CGFloat = 26
    var color: Color = KWStyle.fg

    var body: some View {
        ZStack {
            Circle().strokeBorder(color, lineWidth: KWStyle.border)
            Circle()
                .strokeBorder(color, style: StrokeStyle(lineWidth: 1, dash: [1.5, 1.5]))
                .padding(size * 0.14)
            Rectangle().fill(color).frame(width: size * 0.08, height: size * 0.34)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Beleg mit Abreißkante unten (Zickzack).
struct ReceiptShape: Shape {
    var tooth: CGFloat = 7

    func path(in rect: CGRect) -> Path {
        Path(roundedRect: rect, cornerRadius: KWStyle.radius, style: .continuous)
    }

    private func zigzag(in rect: CGRect) -> Path {
        var path = Path()
        let bottom = rect.maxY - tooth
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: bottom))
        let count = max(1, Int((rect.width / (tooth * 2)).rounded()))
        let step = rect.width / CGFloat(count)
        var x = rect.maxX
        for _ in 0..<count {
            path.addLine(to: CGPoint(x: x - step / 2, y: rect.maxY))
            path.addLine(to: CGPoint(x: x - step, y: bottom))
            x -= step
        }
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.closeSubpath()
        return path
    }
}
