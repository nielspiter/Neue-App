import SwiftUI
import PhotoCore

/// Grundstil „Estimaro Wertklammer“ (Orange; Abstimmung Claude + Astra Runde 2, vorher „Auktionslicht“) nach Projektstandard Design (koordination/DESIGN_STANDARD.md, 14.12.2026 23:25;
/// Entwürfe `entwuerfe/v3`, Platz 1 nach drei Blindtest-Runden): Weiß, feine Karten mit großem Radius, SF Pro,
/// Orange nur für das Wichtigste (Aufnahme-Knopf, Wert-Band), Schrift und Auswahl in Schwarz.
/// Alle Stil-Werte stehen hier zentral (Namen aus dem früheren Grundstil „Inventarkarte“ beibehalten, damit ein Wechsel nur diese Datei betrifft).
enum Inv {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    /// Hintergrund der Bildschirme: fast Weiß, kühl.
    static let paper = dynamic(0xFAFAFB, 0x0B0B0F)
    /// Fläche einer Karte.
    static let card = dynamic(0xFFFFFF, 0x16171C)
    /// Schrift, Hauptknopf.
    static let ink = dynamic(0x111114, 0xF4F4F6)
    /// Feine Linien.
    static let line = dynamic(0xECEDF0, 0x2A2B31)
    /// Akzent (Aufnahme-Knopf, Wertklammer, Links): Orange #CC3F0B (Weiß darauf 4,9:1, auf Weiß als Text ebenso), dunkel heller.
    static let stamp = dynamic(0xCC3F0B, 0xFF7A45)
    /// Zweitfarbe: Nebentext und Hinweise (dunkler als früher, besser lesbar).
    static let blue = dynamic(0x4B5058, 0xA1A6AE)
    /// Helle Tönung für Pillen und Skala (neutral, kein Pfirsich-Ton).
    static let tint = dynamic(0xF1F2F4, 0x232429)
    /// Studio-Grau hinter Fotos der Stücke (Markenzeichen: wie im Auktionskatalog).
    static let studio = dynamic(0xECEEF1, 0x1D1E23)
    /// Eckenradius der Karten.
    static let radius: CGFloat = 20
}

/// Schriften: iOS-Systemschrift (SF Pro), Zahlen in SF Pro Rounded mit gleich breiten Ziffern.
/// Größen wachsen mit der Textgröße des iPhones.
enum InvFont {
    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        let ui: UIFont.TextStyle
        switch style {
        case .largeTitle: ui = .largeTitle
        case .title: ui = .title1
        case .title2: ui = .title2
        case .title3: ui = .title3
        case .headline: ui = .headline
        case .subheadline: ui = .subheadline
        case .callout: ui = .callout
        case .footnote: ui = .footnote
        case .caption: ui = .caption1
        case .caption2: ui = .caption2
        default: ui = .body
        }
        return UIFontMetrics(forTextStyle: ui).scaledValue(for: size)
    }

    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title2) -> Font {
        .system(size: scaled(size, style), weight: .semibold)
    }

    static func text(_ size: CGFloat, relativeTo style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        .system(size: scaled(size, style), weight: weight)
    }

    /// Wertzahlen: SF Pro Regular mit gleich breiten Ziffern (kräftiger als Light, für Leser 40–70; Prüfer Runde 4).
    static func wert(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .system(size: scaled(size, style), weight: .regular).monospacedDigit()
    }

    static func mono(_ size: CGFloat, relativeTo style: Font.TextStyle = .footnote, bold: Bool = false) -> Font {
        .system(size: scaled(size, style), weight: bold ? .semibold : .regular, design: .rounded).monospacedDigit()
    }
}

/// Feine Form für Karten (Radius aus `Inv.radius`).
extension Shape where Self == RoundedRectangle {
    static var invCard: RoundedRectangle { RoundedRectangle(cornerRadius: Inv.radius, style: .continuous) }
}

/// Kennzeichnung „Schätzung“ als leichte Pille (früher schräger Stempel; Stempel sind im Projektstandard verboten).
struct Stempel: View {
    let text: String
    var color: Color = Inv.ink

    var body: some View {
        Text(text)
            .font(InvFont.text(12, relativeTo: .caption, weight: .semibold))
            .foregroundStyle(color)
            .padding(.horizontal, 10)
            .padding(.vertical, 4)
            .background(Inv.tint, in: Capsule())
            .accessibilityLabel(text)
    }
}

/// Markenzeichen 2: Wert-Lineal. Die Spanne liegt als Band auf einer Skala mit Teilstrichen,
/// ein Standpreis (Flohmarkt) erscheint als Dreieck darüber.
struct WertLineal: View {
    let estimate: PriceEstimate
    var asking: Double = 0

    /// Skala: von 0 bis zu einem runden Wert über dem höchsten Punkt.
    private var scaleMax: Double {
        let top = max(estimate.normalized.high, asking, 1) * 1.25
        let magnitude = pow(10, floor(log10(top)))
        let step = magnitude / 2
        return (top / step).rounded(.up) * step
    }

    var body: some View {
        let value = estimate.normalized
        let maxValue = scaleMax
        VStack(alignment: .leading, spacing: 2) {
            Canvas { context, size in
                let left: CGFloat = 4, right = size.width - 4
                let x: (Double) -> CGFloat = { left + CGFloat($0 / maxValue) * (right - left) }
                let base: CGFloat = 26
                var axis = Path()
                axis.move(to: CGPoint(x: left, y: base))
                axis.addLine(to: CGPoint(x: right, y: base))
                context.stroke(axis, with: .color(Inv.line), lineWidth: 2)
                // Teilstriche: 10 kleine, die Mitte und die Enden lang (Astra: weniger Striche, ruhiger).
                for i in 0...10 {
                    let tx = left + CGFloat(i) / 10 * (right - left)
                    var tick = Path()
                    tick.move(to: CGPoint(x: tx, y: base))
                    tick.addLine(to: CGPoint(x: tx, y: base + (i % 5 == 0 ? 8 : 4)))
                    context.stroke(tick, with: .color(Inv.blue.opacity(0.5)), lineWidth: 1)
                }
                let band = CGRect(x: x(value.low), y: base - 12, width: max(x(value.high) - x(value.low), 3), height: 12)
                context.fill(Path(roundedRect: band, cornerRadius: 6), with: .color(Inv.stamp))
                if asking > 0 {
                    let ax = x(asking)
                    var tri = Path()
                    tri.move(to: CGPoint(x: ax, y: base - 13))
                    tri.addLine(to: CGPoint(x: ax - 6, y: base - 21))
                    tri.addLine(to: CGPoint(x: ax + 6, y: base - 21))
                    tri.closeSubpath()
                    context.fill(tri, with: .color(Inv.ink))
                }
            }
            .frame(height: 36)
            HStack {
                Text(Money.format(0, currency: value.currency))
                Spacer()
                Text(Money.format(maxValue / 2, currency: value.currency))
                Spacer()
                Text(Money.format(maxValue, currency: value.currency))
            }
            .font(InvFont.mono(12))
            .foregroundStyle(.secondary)
            if asking > 0 {
                Text(T("inv.ruler.asking", Money.format(asking, currency: value.currency)))
                    .font(InvFont.mono(11))
                    .foregroundStyle(Inv.ink)
            }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(asking > 0
            ? T("inv.ruler.a11y.asking", Money.range(value), Money.format(asking, currency: value.currency))
            : T("inv.ruler.a11y", Money.range(value)))
    }
}

/// Markenzeichen „Wertklammer“ (Abstimmung mit Astra, Entwürfe v3 Runde 2): zwei offene Klammern umfassen NUR geschätzte Wertspannen.
/// Bedeutung: möglicher Wertebereich, keine garantierte Zahl. Nie für Kaufpreise, Gratis-Zähler oder andere Zahlen verwenden.
struct KlammerPaar: Shape {
    func path(in rect: CGRect) -> Path {
        let arm = min(rect.height * 0.22, 10)
        var path = Path()
        path.move(to: CGPoint(x: rect.minX + arm, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.minX + arm, y: rect.maxY))
        path.move(to: CGPoint(x: rect.maxX - arm, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        path.addLine(to: CGPoint(x: rect.maxX - arm, y: rect.maxY))
        return path
    }
}

/// Wertspanne in der Wertklammer – EIN gemeinsames, anpassungsfähiges Bauteil (verbindliche Regel aus der Abstimmung mit Astra, Runde 2):
/// Vorrang hat immer der vollständige Betrag, dann Lesbarkeit, dann die verständliche Spanne, zuletzt die Klammer.
/// Reihenfolge: „[ 80–140 € ]“ → ohne Klammern in einer Zeile → zweizeilig „von … / bis …“. Nie Ziffern abschneiden oder verkleinern.
struct WertKlammer: View {
    let estimate: PriceEstimate
    var size: CGFloat = 44
    var style: Font.TextStyle = .largeTitle

    private var value: PriceEstimate { estimate.normalized }
    private var range: String { Money.range(value) }

    private var zahl: some View {
        Text(range).font(InvFont.wert(size, relativeTo: style)).foregroundStyle(Inv.ink).lineLimit(1).fixedSize()
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            zahl
                .padding(.horizontal, max(6, size * 0.28))
                .padding(.vertical, max(1, size * 0.04))
                .overlay(KlammerPaar().stroke(Inv.stamp, style: StrokeStyle(lineWidth: max(1.5, size * 0.045), lineCap: .square))
                    .accessibilityHidden(true))
            zahl
            VStack(alignment: .leading, spacing: 0) {
                Text(T("inv.value.from", Money.format(value.low, currency: value.currency)))
                Text(T("inv.value.to", Money.format(value.high, currency: value.currency)))
            }
            .font(InvFont.wert(size * 0.8, relativeTo: style))
            .foregroundStyle(Inv.ink)
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("inv.value.a11y", Money.format(value.low, currency: value.currency), Money.format(value.high, currency: value.currency)))
    }
}

/// Losnummer als kleine Auktionsmarke („Los 0042“), Markenzeichen des Grundstils Auktionslicht.
struct LosMarke: View {
    let nummer: String

    var body: some View {
        Text(T("inv.lot", nummer))
            .font(InvFont.mono(13, relativeTo: .footnote, bold: true))
            .foregroundStyle(Inv.ink)
            .lineLimit(1)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Inv.line, lineWidth: 1))
            .accessibilityLabel(T("inv.lot.a11y", nummer))
    }
}

/// Inventarnummern: fortlaufend nach Aufnahmezeit, vierstellig („0042“).
enum Inventar {
    static func nummer(_ find: Find, in finds: [Find]) -> String {
        let sorted = finds.sorted { $0.createdAt < $1.createdAt }
        let rank = (sorted.firstIndex { $0.id == find.id } ?? sorted.count) + 1
        return String(format: "%04d", rank)
    }
}

/// Waagrechte Karteireiter: der gewählte Reiter ist mit der Linie darunter verbunden (Karteikasten).
struct RegisterTabs: View {
    @Binding var selection: String
    let tabs: [(id: String, title: String)]

    var body: some View {
        // Leichte Pillen statt Karteireiter (Projektstandard Design).
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(tabs.indices, id: \.self) { index in
                    let tab = tabs[index]
                    let selected = tab.id == selection
                    Button { selection = tab.id } label: {
                        Text(tab.title)
                            .font(InvFont.text(15, relativeTo: .subheadline, weight: selected ? .semibold : .regular))
                            .lineLimit(1)
                            .foregroundStyle(selected ? Inv.card : Inv.ink)
                            .padding(.horizontal, 16)
                            .frame(minHeight: 40)
                            .background(selected ? Inv.ink : Inv.tint, in: Capsule())
                            .contentShape(Capsule())
                    }
                    .buttonStyle(.plain)
                    .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
                }
            }
            .padding(.vertical, 2)
        }
    }
}

/// Platz 1 Ergebnis: „Drei Märkte“ als Zeilen eines Karteiblatts. Jede Zeile nennt, wo der Preis gilt, die Spanne in Mono
/// und die Sicherheit. Zahlen kommen nur aus der Schätzung (schnell = unterer Wert, mit Geduld = üblich bis oben,
/// Händler = Händlerpreis, nur wenn die Auswertung einen nennt).
struct DreiMaerkte: View {
    let analysis: AntiqueAnalysis

    private var rows: [(key: String, text: String)] {
        let value = analysis.value.normalized
        let currency = value.currency
        var list: [(String, String)] = [
            ("quick", T("inv.market.around", Money.format(value.low, currency: currency))),
            ("patient", "\(Money.format(value.typical, currency: currency))–\(Money.format(value.high, currency: currency))")
        ]
        if let dealer = analysis.dealerPrice, dealer.high > 0 {
            list.append(("dealer", "\(Money.format(min(dealer.low, dealer.high), currency: currency))–\(Money.format(max(dealer.low, dealer.high), currency: currency))"))
        }
        return list
    }

    var body: some View {
        let certainty = Certainty(analysis.valueConfidence)
        VStack(alignment: .leading, spacing: 0) {
            ForEach(rows, id: \.key) { row in
                HStack(alignment: .firstTextBaseline, spacing: 10) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(T("inv.market.\(row.key)")).font(InvFont.text(15, weight: .semibold)).foregroundStyle(Inv.ink)
                        Text(T("inv.market.\(row.key).d")).font(InvFont.text(12, relativeTo: .caption)).foregroundStyle(.secondary)
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    Spacer(minLength: 8)
                    VStack(alignment: .trailing, spacing: 2) {
                        Text(row.text).font(InvFont.mono(15, relativeTo: .body, bold: true)).foregroundStyle(Inv.ink)
                            .lineLimit(1).minimumScaleFactor(0.7)
                        Label(certainty.title, systemImage: certainty.symbol)
                            .font(InvFont.mono(10, relativeTo: .caption2)).foregroundStyle(certainty.color)
                    }
                }
                .padding(.vertical, 10)
                .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
                .accessibilityElement(children: .combine)
            }
        }
        .padding(.horizontal, 16)
        .background(Inv.card, in: RoundedRectangle.invCard)
        .overlay(RoundedRectangle.invCard.strokeBorder(Inv.line, lineWidth: 1))
    }
}

/// Zeile direkt unter der Spanne: wofür die Spanne gilt (Privatverkauf) und wie sicher sie ist.
struct BezugsZeile: View {
    let certainty: Certainty

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Text(T("inv.basis.private")).font(InvFont.text(15, weight: .semibold)).foregroundStyle(Inv.ink)
            Text("·").foregroundStyle(.secondary).accessibilityHidden(true)
            Label(certainty.title, systemImage: certainty.symbol)
                .font(InvFont.text(15, weight: .semibold)).foregroundStyle(certainty.color)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

/// Aufklappbarer Abschnitt des Ergebnisses: Überschrift mit Pfeil, Linie darunter, Inhalt erst nach Tippen.
struct InvAbschnitt<Content: View>: View {
    let title: String
    let startsOpen: Bool
    let content: () -> Content
    @State private var open: Bool?

    init(title: String, startsOpen: Bool = false, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.startsOpen = startsOpen
        self.content = content
    }

    var body: some View {
        let isOpen = open ?? startsOpen
        VStack(alignment: .leading, spacing: 12) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { open = !isOpen }
            } label: {
                HStack {
                    Text(title).font(InvFont.head(19, relativeTo: .title3)).foregroundStyle(Inv.ink)
                        .multilineTextAlignment(.leading)
                    Spacer(minLength: 8)
                    Image(systemName: "chevron.down").font(.subheadline.weight(.bold)).foregroundStyle(Inv.ink)
                        .rotationEffect(.degrees(isOpen ? 180 : 0))
                }
                .padding(.vertical, 14)
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(isOpen ? T("inv.section.open") : T("inv.section.closed"))
            if isOpen {
                VStack(alignment: .leading, spacing: 16) { content() }
                    .padding(.bottom, 14)
            }
        }
        .overlay(alignment: .top) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}
