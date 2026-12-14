import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Valtago leicht“ nach Projektstandard Design 23:25 (koordination/DESIGN_STANDARD.md): weiß/kühles Grau, SF Pro,
/// Radius 20, feine Linien, Pillenknöpfe, ein Akzent Signalrot. Vorher „Grading-Etikett“ (abgestimmt 14.12.2026, `entwuerfe/theme-empfehlung.md`, Bilder `entwuerfe/bilder/*-empfehlung.jpg`).
///
/// Alle Farben, Schriften, Maße und die Stil-Bausteine (Etikett, Strichcode-Kante, Wertband, Urteil-Stempel, Sucher-Feld)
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
    /// Handlung: Sucher, Hauptknopf, aktiver Reiter, Wertband-Füllung (Signalrot).
    static let ac = dynamic(0xD7263D, 0xFF5A6E)
    /// Helle Tönung des Akzents (Sucher-Feld, gewählte Zeilen).
    static let acTint = dynamic(0xFDECEE, 0x2A1418)
    /// Schrift auf `ac`.
    static let onAc = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Zweitfarbe: Urteil „Ein paar Euro“, Links.
    static let ac2 = dynamic(0x1E40AF, 0x93B4FF)
    /// Schrift auf `ac2`.
    static let onAc2 = dynamic(0xFFFFFF, 0x121418)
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

    // MARK: Maße

    /// Eckenradius überall (Etiketten, Knöpfe, Felder).
    static let radius: CGFloat = 20
    /// Rahmen.
    static let border: CGFloat = 1
    /// Trennlinien.
    static let hairline: CGFloat = 1
    /// Höhe der Strichcode-Kante.
    static let barcodeHeight: CGFloat = 10

    // MARK: Schriften (Encode Sans / Encode Sans Condensed, SIL OFL 1.1, Resources/Fonts)

    /// Titel und Zahlen: Encode Sans Condensed ExtraBold. Fehlt die Datei, nimmt iOS die Systemschrift.
    static let headFont = "EncodeSansCondensed-ExtraBold"
    static let headBoldFont = "EncodeSansCondensed-Bold"
    static let textRegular = "EncodeSans-Regular"
    static let textMedium = "EncodeSans-Medium"
    static let textBold = "EncodeSans-Bold"

    /// Titel- und Zahlenschrift; wächst mit der eingestellten Schriftgröße (`relativeTo`).
    /// Projektstandard Design 23:25: Systemschrift SF Pro, Zahlen und Titel in SF Pro Rounded; große Zahlen leicht, Titel halbfett.
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .system(size: scaled(size, style), weight: size >= 36 ? .regular : .semibold, design: .rounded)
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

    static func textFontName(_ weight: Font.Weight) -> String {
        if weight == .bold || weight == .heavy || weight == .black || weight == .semibold { return textBold }
        if weight == .medium { return textMedium }
        return textRegular
    }

    /// Etikett-Kleinschrift (nur im Etikett-Kopf in Großbuchstaben).
    static let labelSize: CGFloat = 12
    /// Abschnittstitel: normale Schreibweise, mindestens 12 pt.
    static let sectionSize: CGFloat = 14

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

    /// Gerahmte Fläche: Etikett-Weiß, Rahmen 1,5 pt, Ecken 3 pt, kein Schatten.
    func kwCard(border color: Color = KWStyle.line, dashed: Bool = false) -> some View {
        let shape = RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous)
        return background(KWStyle.card, in: shape)
            .overlay {
                shape.strokeBorder(dashed ? KWStyle.mute.opacity(0.5) : KWStyle.line, style: StrokeStyle(lineWidth: KWStyle.hairline, dash: dashed ? [4, 3] : []))
            }
            .shadow(color: .black.opacity(0.05), radius: 8, x: 0, y: 4)
    }
}

/// Gerahmtes Etikett wie im Grading-Slab; mit `barcode` die Strichcode-Kante unten.
struct KWLabel<Content: View>: View {
    var padding: CGFloat = 14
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
                    .font(KWStyle.body(KWStyle.sectionSize, weight: .bold, relativeTo: .subheadline))
                    .foregroundStyle(KWStyle.mute)
                Spacer(minLength: 8)
                if let trailing {
                    Text(trailing)
                        .font(KWStyle.body(KWStyle.sectionSize, weight: .medium, relativeTo: .subheadline))
                        .foregroundStyle(KWStyle.mute)
                        .multilineTextAlignment(.trailing)
                }
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Großer Seitentitel in Titelschrift („KARTENWERT“, „SAMMLUNG“, „PROFIL“).
struct KWPageTitle: View {
    let text: String
    private var scaled34: CGFloat { KWStyle.scaled(32, .largeTitle) }

    var body: some View {
        Text(text)
            .font(.system(size: scaled34, weight: .bold))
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

/// Gestrichelte Trennlinie („Erkennst du an“, Beleg).
struct KWDashedLine: View {
    var color: Color = KWStyle.mute

    var body: some View {
        GeometryReader { proxy in
            Path { path in
                path.move(to: CGPoint(x: 0, y: 0.5))
                path.addLine(to: CGPoint(x: proxy.size.width, y: 0.5))
            }
            .stroke(color, style: StrokeStyle(lineWidth: KWStyle.hairline, dash: [3, 3]))
        }
        .frame(height: 1)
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

/// Zweiter Knopf: Rahmen 1,5 pt, Etikett-Weiß, dunkle Schrift.
struct KWOutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = Capsule()
        return configuration.label
            .font(KWStyle.body(16, weight: .bold, relativeTo: .headline))
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(KWStyle.empty.opacity(0.6), in: shape)
            .opacity(configuration.isPressed ? 0.7 : (isEnabled ? 1 : 0.5))
    }
}

extension ButtonStyle where Self == KWFilledButtonStyle {
    static var kwFilled: KWFilledButtonStyle { KWFilledButtonStyle() }
}

extension ButtonStyle where Self == KWOutlineButtonStyle {
    static var kwOutline: KWOutlineButtonStyle { KWOutlineButtonStyle() }
}

/// Zwei Knöpfe nebeneinander; bei großer Schrift rutschen sie untereinander.
struct KWButtonPair<First: View, Second: View>: View {
    @ViewBuilder var first: First
    @ViewBuilder var second: Second

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 10) {
                first
                second
            }
            VStack(spacing: 10) {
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

/// Wertband: die Spanne als roter Balken auf einer Skala von 0 bis zur nächsten runden Obergrenze, mit Teilstrichen.
struct ValueBand: View {
    let low: Double
    let high: Double
    var currency = "EUR"

    private var top: Double { Self.scaleTop(for: max(low, high)) }

    var body: some View {
        let lower = max(0, min(low, high)), upper = max(low, high)
        VStack(alignment: .leading, spacing: 4) {
            GeometryReader { proxy in
                let width = proxy.size.width
                let start = width * CGFloat(lower / top)
                let end = width * CGFloat(upper / top)
                ZStack(alignment: .topLeading) {
                    // Feine Grundbahn (Projektstandard: leicht, ohne Teilstriche).
                    Capsule().fill(KWStyle.empty).frame(width: width, height: 6).offset(y: 5)
                    // Spanne.
                    Capsule()
                        .fill(KWStyle.ac)
                        .frame(width: max(10, end - start), height: 10)
                        .offset(x: min(start, width - 10), y: 3)
                }
            }
            .frame(height: 17)
            // Nur die Spanne beschriften; die Skala dient der Lage, ihre Enden sind keine Aussage (Astra-Abstimmung Runde 1).
            Text(rangeCaption)
                .frame(maxWidth: .infinity, alignment: .center)
            .font(KWStyle.body(12, relativeTo: .caption))
            .foregroundStyle(KWStyle.mute)
            .monospacedDigit()
        }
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

// MARK: - Urteil-Stempel

extension Valuation.Tier {
    /// Kurzes Stempel-Wort („Wertvoll“, „Ein paar Euro“, „Kleinkram“).
    var stampWord: String { T("stamp.\(rawValue)") }
}

/// Kleiner Urteil-Stempel für Listen. In Graustufen gestaffelt: Wertvoll = gefüllte Fläche, Ein paar Euro = Rahmen,
/// Kleinkram = gestrichelt und blass.
struct VerdictChip: View {
    let tier: Valuation.Tier

    var body: some View {
        let shape = Capsule()
        Text(tier.stampWord)
            .font(KWStyle.headBold(12, relativeTo: .caption))
            .lineLimit(1)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .foregroundStyle(foreground)
            .background(border.opacity(tier == .valuable ? 1 : 0.12), in: shape)
            .accessibilityLabel(tier.title)
    }

    private var foreground: Color {
        switch tier {
        case .valuable: return KWStyle.onV1
        case .medium: return KWStyle.ac2
        // Schrift dunkler als der blasse Rahmen, damit sie lesbar bleibt (Grau #7D848E auf Weiß nur 3,8:1).
        case .bulk: return KWStyle.mute
        }
    }

    private var border: Color {
        switch tier {
        case .valuable: return KWStyle.v1
        case .medium: return KWStyle.ac2
        case .bulk: return KWStyle.v3
        }
    }
}

// MARK: - Sucher-Feld

/// Vier Sucher-Ecken.
struct ViewfinderCorners: Shape {
    var length: CGFloat = 22

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let l = min(length, rect.width / 2, rect.height / 2)
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + l))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX + l, y: rect.minY))
        path.move(to: CGPoint(x: rect.maxX - l, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + l))
        path.move(to: CGPoint(x: rect.maxX, y: rect.maxY - l))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - l, y: rect.maxY))
        path.move(to: CGPoint(x: rect.minX + l, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - l))
        return path
    }
}

/// Breites Sucher-Feld: dunkle Fläche, rote Sucher-Ecken, gestrichelter Umriss von Karte oder Münze, Titel in Titelschrift.
struct ViewfinderField: View {
    let title: String
    let lines: [String]
    let isCoin: Bool
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            HStack(alignment: .center, spacing: 18) {
                Group {
                    if isCoin {
                        Circle().strokeBorder(KWStyle.ac, style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                            .frame(width: 76, height: 76)
                    } else {
                        RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous)
                            .strokeBorder(KWStyle.ac, style: StrokeStyle(lineWidth: 2, dash: [5, 4]))
                            .frame(width: 74, height: 104)
                    }
                }
                .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 6) {
                    Text(title)
                        .font(KWStyle.head(40, relativeTo: .largeTitle))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                    ForEach(lines, id: \.self) { line in
                        Text(line)
                            .font(KWStyle.body(15, relativeTo: .subheadline))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                Spacer(minLength: 0)
            }
            .foregroundStyle(KWStyle.fg)
            .padding(.horizontal, 26)
            .padding(.vertical, 28)
            .frame(maxWidth: .infinity, minHeight: 186, alignment: .leading)
            .background(KWStyle.acTint, in: RoundedRectangle(cornerRadius: KWStyle.radius, style: .continuous))
            .overlay {
                ViewfinderCorners(length: 22)
                    .stroke(KWStyle.ac, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .padding(12)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(title)
        .accessibilityHint(lines.joined(separator: " "))
    }
}

// MARK: - Fächer, Münz-Symbol, Beleg

/// Neun Fächer der letzten Ordnerseite; gefüllte Fächer dunkel, leere blass.
struct FillStrip: View {
    let filled: Int

    var body: some View {
        HStack(spacing: 2) {
            ForEach(0..<9, id: \.self) { index in
                Rectangle()
                    .fill(index < filled ? KWStyle.fg : KWStyle.empty)
                    .frame(width: 5, height: 12)
            }
        }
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
