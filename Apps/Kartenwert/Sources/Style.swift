import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Valtago leicht“ nach Projektstandard Design 23:25 (koordination/DESIGN_STANDARD.md): weiß/kühles Grau, SF Pro,
/// Radius 20, feine Linien, Pillenknöpfe, ein Akzent Signalrot. Vorher „Grading-Etikett“ (abgestimmt 14.12.2026, `entwuerfe/theme-empfehlung.md`, Bilder `entwuerfe/bilder/*-empfehlung.jpg`).
///
/// Alle Farben, Schriften, Maße und die Stil-Bausteine (Karte, Wertband, Urteil-Kapsel, Bestimmen-Karte, feine Linien)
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
    /// Handlung: Sucher, Hauptknopf, aktiver Reiter, Wertband-Füllung (Kobaltblau, Design-Standard: kein Rot).
    static let ac = dynamic(0x2F5BEA, 0x7C9BFF)
    /// Helle Tönung des Akzents (Sucher-Feld, gewählte Zeilen).
    static let acTint = dynamic(0xEEF2FE, 0x151C33)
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
    /// Projektstandard Design 23:25: Systemschrift SF Pro, Zahlen und Titel in SF Pro Rounded; große Zahlen leicht, Titel halbfett.
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .system(size: scaled(size, style), weight: size >= 36 ? .light : .semibold, design: .rounded)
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

/// Großer Seitentitel („Valtago“, „Sammlung“): 34 pt fett wie der große iOS-Titel (Blindtest 2 Nr. 4).
struct KWPageTitle: View {
    let text: String
    private var scaledSize: CGFloat { KWStyle.scaled(34, .largeTitle) }

    var body: some View {
        Text(text)
            .font(.system(size: scaledSize, weight: .bold))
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

/// Hauptknopf: Signalrot, eckig (3 pt), ohne Verlauf und Schatten.
struct KWFilledButtonStyle: ButtonStyle {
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

/// Breiter Scan-Knopf über den Reitern: 50 pt hoch, Pille (Ecken 25), 17 pt halbfett (Blindtest 2 Nr. 5).
struct KWScanButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
            .foregroundStyle(KWStyle.onAc)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(KWStyle.ac, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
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

extension ButtonStyle where Self == KWScanButtonStyle {
    static var kwScan: KWScanButtonStyle { KWScanButtonStyle() }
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

// MARK: - Wertband

/// Wertband: die Spanne als Balken 6 pt (Akzent) auf einer Spur von 0 bis zur nächsten runden Obergrenze.
/// Die Zahl steht groß darüber; das Band wiederholt sie nicht als Text (Blindtest 2 Nr. 2), VoiceOver liest sie vor.
struct ValueBand: View {
    let low: Double
    let high: Double
    var currency = "EUR"

    private var top: Double { Self.scaleTop(for: max(low, high)) }

    var body: some View {
        let lower = max(0, min(low, high)), upper = max(low, high)
        GeometryReader { proxy in
            let width = proxy.size.width
            let start = width * CGFloat(lower / top)
            let end = width * CGFloat(upper / top)
            ZStack(alignment: .leading) {
                // Spur #ECEEF1, Ecken 3 pt.
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(KWStyle.track)
                    .frame(width: width, height: 6)
                // Spanne in Akzent.
                RoundedRectangle(cornerRadius: 3, style: .continuous)
                    .fill(KWStyle.ac)
                    .frame(width: max(6, end - start), height: 6)
                    .offset(x: min(start, max(0, width - 6)))
            }
        }
        .frame(height: 6)
        // Abstand Zahl zu Balken etwa 12 pt (8–10 pt Stapelabstand + 4 pt).
        .padding(.top, 4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("band.a11y", rangeCaption))
    }

    private var rangeCaption: String {
        let lower = Money.format(min(low, high), currency: currency, cents: false, locale: AppLang.locale)
        let upper = Money.format(max(low, high), currency: currency, cents: false, locale: AppLang.locale)
        return lower == upper ? upper : T("band.range", lower, upper)
    }

    /// Nächste runde Obergrenze der Skala (1, 2, 3, 5 mal Zehnerpotenz), mindestens das Anderthalbfache des Werts.
    static func scaleTop(for value: Double) -> Double {
        let target = max(value * 1.5, 1)
        var magnitude: Double = pow(10, floor(log10(target)))
        for _ in 0..<3 {
            for step in [1.0, 2.0, 3.0, 5.0] where step * magnitude >= target {
                return step * magnitude
            }
            magnitude *= 10
        }
        return target
    }
}

/// Fester Satz am Wert: ehrlich, woher die Zahl kommt (kein Zertifizierungs-Anspruch).
struct AINote: View {
    var body: some View {
        Label(T("value.aiNote"), systemImage: "info.circle")
            .font(KWStyle.body(12, weight: .medium, relativeTo: .caption))
            .foregroundStyle(KWStyle.mute)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Sicherheit der Erkennung als drei 6-pt-Punkte, neutral dunkel statt rot (Blindtest 2 Nr. 3); ersetzt in der App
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
                            .fill(step <= confidence.level ? KWStyle.fg : KWStyle.dotEmpty)
                            .frame(width: 6, height: 6)
                    }
                }
                Text(confidence.title)
                    .font(KWStyle.body(13, weight: .semibold, relativeTo: .footnote))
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

// MARK: - Urteil-Stempel

extension Valuation.Tier {
    /// Kurzes Stempel-Wort („Wertvoll“, „Ein paar Euro“, „Kleinkram“).
    var stampWord: String { T("stamp.\(rawValue)") }
}

/// Kleines Urteil als graue Kapsel (Listen und Ergebnis): keine Fremdfarbe, kein Stempel.
struct VerdictChip: View {
    let tier: Valuation.Tier

    var body: some View {
        Text(tier.stampWord)
            .font(KWStyle.body(13, weight: .medium, relativeTo: .caption))
            .lineLimit(1)
            .padding(.horizontal, 10)
            .frame(minHeight: 24)
            .foregroundStyle(tier == .bulk ? KWStyle.mute : KWStyle.fg)
            .background(KWStyle.empty.opacity(0.7), in: Capsule())
            .accessibilityLabel(tier.title)
    }
}

// MARK: - Bestimmen-Karte

/// Weiße Karte „Bestimmen“ (Radius 20): Titel 22 pt halbfett, Untertext grau, rechts ein Kamera-Symbol im
/// neutralen Kreis. Optional darunter eine leise Zeile mit Pfeil (z. B. „Zustand schätzen“) in derselben Karte.
/// Kein zweiter roter Knopf: der Hauptknopf bleibt in der Menüleiste.
struct ViewfinderField: View {
    let title: String
    let lines: [String]
    let isCoin: Bool
    var secondaryTitle: String?
    var secondaryAction: (() -> Void)?
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                Haptics.tap()
                action()
            } label: {
                HStack(alignment: .center, spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text(title)
                            .font(KWStyle.head(22, relativeTo: .title2))
                            .foregroundStyle(KWStyle.fg)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                        ForEach(lines, id: \.self) { line in
                            Text(line)
                                .font(KWStyle.body(15, relativeTo: .subheadline))
                                .foregroundStyle(KWStyle.mute)
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                    }
                    Spacer(minLength: 0)
                    // Neutraler Kreis 48 pt (#F1F2F4), Symbol in Akzent: keine zweite rote Hauptaktion (Blindtest 2 Nr. 5).
                    Image(systemName: "camera")
                        .font(.system(size: 20, weight: .regular))
                        .foregroundStyle(KWStyle.ac)
                        .frame(width: 48, height: 48)
                        .background(KWStyle.soft, in: Circle())
                        .accessibilityHidden(true)
                }
                .padding(20)
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityElement(children: .combine)
            .accessibilityLabel(title)
            .accessibilityHint(lines.joined(separator: " "))
            if let secondaryTitle, let secondaryAction {
                KWHairline()
                    .padding(.horizontal, 20)
                Button {
                    Haptics.tap()
                    secondaryAction()
                } label: {
                    HStack(spacing: 8) {
                        Text(secondaryTitle)
                            .font(KWStyle.body(15, weight: .medium, relativeTo: .subheadline))
                            .foregroundStyle(KWStyle.fg)
                        Spacer(minLength: 8)
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(KWStyle.mute)
                            .accessibilityHidden(true)
                    }
                    .padding(.horizontal, 20)
                    .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .kwCard()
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
