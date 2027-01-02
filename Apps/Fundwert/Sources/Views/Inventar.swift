import SwiftUI
import PhotoCore

/// Grundstil „Porzellanblau“ (22.12.2026, design/Fundwert.md D1 bis D6 und koordination/DESIGN_STANDARD.md):
/// Weiß, SF Pro, große leichte Zahlen, ein Akzent #1466B8. Keine Verläufe, keine Serifen, kein Weinrot, kein Orange.
/// Markenzeichen ist das Preisbrett (`Preisbrett`, `StueckAufBrett`, 26.12.2026). Alle Stil-Werte stehen nur hier.
enum Inv {
    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    /// Hintergrund aller Bildschirme.
    static let paper = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Karten, nur wo nötig.
    static let card = dynamic(0xF5F7FA, 0x16171C)
    /// Fläche der leisen Knöpfe.
    static let leise = dynamic(0xF5F7FA, 0x1C1E25)
    /// Schrift.
    static let ink = dynamic(0x14181F, 0xF4F4F6)
    /// Feine Linien.
    static let line = dynamic(0xECEDF0, 0x2A2B31)
    /// Akzent Porzellanblau (Weiß darauf 5,9:1), dunkel heller.
    static let stamp = dynamic(0x1466B8, 0x5AA2EC)
    /// Schrift auf dem Akzent: im Dunkeln dunkel, weil der Akzent dort hell ist.
    static let onStamp = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Nebentext.
    static let blue = dynamic(0x5B6673, 0xA1A6AE)
    /// Neutrale Fläche für Skala und Pillen.
    static let tint = dynamic(0xEAEEF3, 0x26272D)
    /// Markierung hinter dem gewählten Feld eines Schalters.
    static let wahl = dynamic(0xFFFFFF, 0x4A4F5B)
    /// Weißes Brett: Fläche hinten und vorn, Vorderkante oben und unten, Lichtkante, Schatten darunter.
    static let brettHinten = dynamic(0xE6EAF0, 0x23262D)
    static let brettMitte = dynamic(0xF3F5F8, 0x31353E)
    static let brettKante = dynamic(0xDEE3EA, 0x4A4F5B)
    static let brettUnten = dynamic(0xC6CDD7, 0x343842)
    static let brettLicht = Color(UIColor { traits in UIColor.white.withAlphaComponent(traits.userInterfaceStyle == .dark ? 0.18 : 0.9) })
    static let brettSchatten = Color(UIColor { traits in
        UIColor(Color(hex: 0x0A1B33)).withAlphaComponent(traits.userInterfaceStyle == .dark ? 0.6 : 0.2)
    })
    /// Blauer Preisteil: Fläche hinten und vorn, Vorderkante oben und unten (dazwischen `stamp`).
    static let glasHinten = dynamic(0xA9CDEF, 0x2F5F92)
    static let glasVorn = dynamic(0x6FACE4, 0x4583C4)
    static let kanteOben = dynamic(0x2F80D0, 0x8CC2F8)
    static let kanteUnten = dynamic(0x0E559E, 0x3F87D2)
    /// Statuspunkte (nur als Punkt, nie als Fläche).
    /// Gelb heißt nur: sichtbarer Schaden.
    static let warn = dynamic(0xE0A100, 0xF0B93A)
    /// Grau: noch offen, also Echtheit, Stil oder Wert nicht geklärt.
    static let offen = dynamic(0x7A8594, 0x9AA3B0)
    static let good = dynamic(0x1E8E5A, 0x45C486)
    static let bad = dynamic(0xC8372D, 0xFF6B5E)
    /// Schrift „Wert fehlt“ beim Aufteilen (auf Weiß 5:1).
    static let fehlt = dynamic(0xA86400, 0xF0B93A)
    /// Eckenradius der Karten.
    static let radius: CGFloat = 20
    /// Seitenrand aller Bildschirme.
    static let edge: CGFloat = 20
}

/// Schriften: iOS-Systemschrift (SF Pro). Größen wachsen mit der Textgröße des iPhones.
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
        // Obergrenze je Größe: Text wächst bis gut auf das Doppelte, Titel weniger. Sonst brechen lange Wörter mitten im Wort um.
        let limit: CGFloat = size >= 30 ? 1.35 : size >= 20 ? 1.7 : 2.2
        return min(UIFontMetrics(forTextStyle: ui).scaledValue(for: size), size * limit)
    }

    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title2) -> Font {
        .system(size: scaled(size, style), weight: .semibold)
    }

    static func text(_ size: CGFloat, relativeTo style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        .system(size: scaled(size, style), weight: weight)
    }

    /// Wie `text`, aber höchstens `bis` groß: für Zeilen, die in größter Schrift zusammen auf eine Seite gehören.
    static func begrenzt(_ size: CGFloat, bis: CGFloat, relativeTo style: Font.TextStyle = .body, weight: Font.Weight = .regular) -> Font {
        .system(size: min(scaled(size, style), bis), weight: weight)
    }

    /// Schrift auf Knöpfen: wächst nur so weit, dass ein langes Wort noch in eine Zeile passt.
    static var knopf: Font { .system(size: min(scaled(17, .body), 27), weight: .semibold) }

    /// Große Zahlen: leicht, mit gleich breiten Ziffern.
    static func wert(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .system(size: scaled(size, style), weight: size >= 30 ? .light : .regular).monospacedDigit()
    }
}

/// Knopf der App: Kapsel, 54 pt hoch. `haupt` = Porzellanblau, je Seite einmal; `leise` = helle Fläche mit schwarzer Schrift.
struct InvKnopf: ButtonStyle {
    enum Art { case haupt, leise }
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize
    let art: Art

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(InvFont.knopf)
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .foregroundStyle(!isEnabled ? Inv.blue : art == .haupt ? Inv.onStamp : Inv.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 68 : 54)
            // Noch nicht möglich: graue Fläche mit gut lesbarer Schrift statt eines verblassten Knopfs.
            .background(!isEnabled ? Inv.tint : art == .haupt ? Inv.stamp : Inv.leise, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

extension ButtonStyle where Self == InvKnopf {
    static var haupt: InvKnopf { InvKnopf(art: .haupt) }
    static var leise: InvKnopf { InvKnopf(art: .leise) }
}

/// Feine Form für Karten (Radius aus `Inv.radius`).
extension Shape where Self == RoundedRectangle {
    static var invCard: RoundedRectangle { RoundedRectangle(cornerRadius: Inv.radius, style: .continuous) }
}

/// Wertspanne als große Zahl. Der ganze Betrag bleibt immer lesbar: erst kleiner, dann zweizeilig, nie abgeschnitten.
struct WertZahl: View {
    let estimate: PriceEstimate
    var size: CGFloat = 48
    var style: Font.TextStyle = .largeTitle
    var color: Color = Inv.ink

    private var value: PriceEstimate { estimate.normalized }
    private var text: String { Money.span(value) }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            zahl(size)
            zahl(size * 0.84)
            zahl(size * 0.7)
            VStack(alignment: .leading, spacing: 0) {
                Text(T("inv.value.from", Geld.format(value.low, currency: value.currency)))
                Text(T("inv.value.to", Geld.format(value.high, currency: value.currency)))
            }
            .font(InvFont.wert(size * 0.62, relativeTo: style))
            .fixedSize(horizontal: false, vertical: true)
        }
        .foregroundStyle(color)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(value.low == value.high ? text
            : T("inv.value.a11y", Geld.format(value.low, currency: value.currency), Geld.format(value.high, currency: value.currency)))
    }

    private func zahl(_ points: CGFloat) -> some View {
        Text(text).font(InvFont.wert(points, relativeTo: style)).lineLimit(1).fixedSize()
            .contentTransition(.numericText())
    }
}

extension Money {
    /// Wie `range`, aber ein einzelner Betrag, wenn unterer und oberer Wert gleich sind (z. B. Gutachten).
    static func span(_ estimate: PriceEstimate) -> String {
        let value = estimate.normalized
        return value.low == value.high ? Geld.format(value.high, currency: value.currency) : Geld.range(value)
    }
}

/// Zwei Teile nebeneinander; bei sehr großer Schrift untereinander, damit nichts gequetscht oder abgeschnitten wird.
struct Reihe<Leading: View, Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var alignment: VerticalAlignment = .firstTextBaseline
    var spacing: CGFloat = 12
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) {
                leading()
                trailing()
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: alignment, spacing: spacing) {
                leading()
                Spacer(minLength: 8)
                trailing()
            }
        }
    }
}

/// Knöpfe nebeneinander; bei sehr großer Schrift untereinander.
struct KnopfPaar<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder let content: () -> Content

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(spacing: 10) { content() }
        } else {
            HStack(spacing: 12) { content() }
        }
    }
}

/// Waagrechte Auswahl als Text, gewählter Punkt in Schwarz mit schwarzem Strich.
struct RegisterTabs: View {
    @Binding var selection: String
    let tabs: [(id: String, title: String)]

    var body: some View {
        // Passt die Reihe nicht (große Schrift, lange Wörter), lässt sie sich schieben statt zu schrumpfen.
        ViewThatFits(in: .horizontal) {
            reihe
            ScrollView(.horizontal, showsIndicators: false) { reihe }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var reihe: some View {
        HStack(spacing: 24) {
            ForEach(tabs.indices, id: \.self) { index in
                let tab = tabs[index]
                let selected = tab.id == selection
                Button { selection = tab.id } label: {
                    Text(tab.title)
                        .font(InvFont.text(17, weight: selected ? .semibold : .regular))
                        .lineLimit(1).fixedSize()
                        .foregroundStyle(selected ? Inv.ink : Inv.blue)
                        .frame(minHeight: 44)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(selected ? Inv.ink : Color.clear).frame(height: 3)
                        }
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(selected ? [.isSelected, .isButton] : .isButton)
            }
        }
    }
}

/// Zeile von mindestens 48 pt mit Titel, kurzer Angabe und Pfeil; darunter eine feine Linie. Ohne Symbol.
struct InvZeile: View {
    let title: String
    var detail: String = ""
    var showsChevron = true

    var body: some View {
        HStack(spacing: 12) {
            Reihe(alignment: .center) {
                Text(title).font(InvFont.text(17)).foregroundStyle(Inv.ink)
                    .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            } trailing: {
                if !detail.isEmpty {
                    Text(detail).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                        .lineLimit(2).multilineTextAlignment(.leading)
                }
            }
            if showsChevron {
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 6)
        .frame(minHeight: 48)
        .contentShape(Rectangle())
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}

/// Aufklappbare Zeile (48 pt): Titel mit Pfeil, Inhalt erst nach Tippen. Der Zustand kommt von außen.
struct InvFach<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    var detail: String = ""
    /// Statuspunkt vor dem Titel; die Aussage steht immer im Titel.
    var dot: Color?
    @Binding var open: Bool
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(reduceMotion ? nil : .easeOut(duration: 0.2)) { open.toggle() }
            } label: {
                HStack(spacing: 12) {
                    if let dot { Circle().fill(dot).frame(width: 9, height: 9).padding(.trailing, -3).accessibilityHidden(true) }
                    Reihe(alignment: .center) {
                        Text(title).font(InvFont.text(17, weight: open ? .semibold : .regular)).foregroundStyle(Inv.ink)
                            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
                    } trailing: {
                        if !detail.isEmpty {
                            Text(detail).font(InvFont.text(15, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                                .lineLimit(2).multilineTextAlignment(.leading)
                        }
                    }
                    Image(systemName: "chevron.down").font(.footnote.weight(.semibold)).foregroundStyle(Inv.blue)
                        .rotationEffect(.degrees(open ? 180 : 0))
                        .accessibilityHidden(true)
                }
                .frame(minHeight: 48)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(open ? T("inv.section.open") : T("inv.section.closed"))
            if open {
                VStack(alignment: .leading, spacing: 10) { content() }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.bottom, 14)
            }
        }
        .overlay(alignment: .bottom) { Rectangle().fill(Inv.line).frame(height: 1) }
    }
}

/// Wie `InvFach`, merkt sich den Zustand selbst.
struct InvAbschnitt<Content: View>: View {
    let title: String
    let detail: String
    let dot: Color?
    let content: () -> Content
    @State private var open: Bool

    init(title: String, detail: String = "", dot: Color? = nil, startsOpen: Bool = false, @ViewBuilder content: @escaping () -> Content) {
        self.title = title
        self.detail = detail
        self.dot = dot
        self.content = content
        _open = State(initialValue: startsOpen)
    }

    var body: some View {
        InvFach(title: title, detail: detail, dot: dot, open: $open, content: content)
    }
}

/// Statuspunkt mit kurzem Satz. Farbe nur im Punkt, die Aussage steht immer im Text.
struct StatusPunkt: View {
    let text: String
    let color: Color
    var size: CGFloat = 15

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Circle().fill(color).frame(width: 9, height: 9).accessibilityHidden(true)
            Text(text).font(InvFont.text(size, relativeTo: .subheadline)).foregroundStyle(Inv.blue)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

/// Text-Verweis im Akzent, mindestens 44 pt hoch.
struct InvLink: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).font(InvFont.text(15, relativeTo: .subheadline, weight: .semibold)).foregroundStyle(Inv.stamp)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Fester Knopfblock am unteren Rand: deckender Grund mit feiner Linie, nichts scheint durch.
struct KnopfLeiste<Content: View>: View {
    var linie = true
    /// Höhe des weichen Auslaufs über der Leiste, wenn keine Linie da ist.
    var auslauf: CGFloat = 24
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 12) { content() }
            .padding(.horizontal, Inv.edge)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background(Inv.paper.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) {
                if linie {
                    Rectangle().fill(Inv.line).frame(height: 1)
                } else {
                    // Ohne Linie läuft die Seite weich aus statt mitten durch die Schrift abzubrechen.
                    LinearGradient(colors: [Inv.paper.opacity(0), Inv.paper], startPoint: .top, endPoint: .bottom)
                        .frame(height: auslauf).offset(y: -auslauf).allowsHitTesting(false)
                }
            }
    }
}

/// Runder Kopf-Knopf (Schließen, Mehr), 44 pt. Ab iOS 26 aus demselben Glas wie die Knöpfe der Navigationsleiste, davor eine helle Fläche.
struct Kopfkreis: View {
    let symbol: String

    var body: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            zeichen.glassEffect(.regular, in: Circle()).contentShape(Circle())
        } else {
            flach
        }
        #else
        flach
        #endif
    }

    private var zeichen: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Inv.ink)
            .frame(width: 44, height: 44)
    }

    private var flach: some View {
        zeichen.background(Inv.card, in: Circle()).contentShape(Circle())
    }
}

/// „Mehr“ in einer Navigationsleiste, gleich wie `Kopfkreis`. Ab iOS 26 legt die Leiste den Kreis selbst um das Zeichen.
struct MehrZeichen: View {
    var body: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            Image(systemName: "ellipsis").font(.system(size: 17, weight: .semibold)).foregroundStyle(Inv.ink)
        } else {
            Kopfkreis(symbol: "ellipsis")
        }
        #else
        Kopfkreis(symbol: "ellipsis")
        #endif
    }
}

/// Kopf einer Seite ohne Navigationsleiste: Schließen links, Mehr rechts. Deckend, damit nichts durchscheint.
struct Kopfzeile<Ende: View>: View {
    let onClose: () -> Void
    @ViewBuilder let ende: () -> Ende

    var body: some View {
        HStack {
            Button(action: onClose) { Kopfkreis(symbol: "xmark") }.buttonStyle(.plain).accessibilityLabel(T("common.close"))
            Spacer(minLength: 8)
            ende()
        }
        .padding(.horizontal, Inv.edge)
        .padding(.top, 3)
        .padding(.bottom, 6)
        .background(Inv.paper.ignoresSafeArea(edges: .top))
    }
}

/// Titel einer Hauptseite, rechts ein runder Knopf oder nichts.
struct Seitentitel<Ende: View>: View {
    let text: String
    @ViewBuilder let ende: () -> Ende

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Text(text).font(InvFont.head(30, relativeTo: .largeTitle)).foregroundStyle(Inv.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            ende()
        }
    }
}

extension Seitentitel where Ende == EmptyView {
    init(text: String) { self.init(text: text) { EmptyView() } }
}

extension View {
    /// Seite ohne Kopfleiste: Grund der App und ein deckender Streifen hinter Uhr und Batterie, damit nichts darunter durchscheint.
    func hauptseite() -> some View {
        background(Inv.paper.ignoresSafeArea())
            .overlay(alignment: .top) { Color.clear.frame(height: 1).background(Inv.paper, ignoresSafeAreaEdges: .top) }
            .toolbar(.hidden, for: .navigationBar)
    }
}

/// Gezeichnete Zeichen der Menüleiste (Fläche 24 mal 24, nur Linien).
struct Leistenzeichen: Shape {
    enum Art { case start, fragen, sammlung, profil }
    let art: Art

    func path(in rect: CGRect) -> Path {
        var p = Path()
        switch art {
        case .start:
            p.move(to: CGPoint(x: 4, y: 10.5))
            p.addLine(to: CGPoint(x: 12, y: 4))
            p.addLine(to: CGPoint(x: 20, y: 10.5))
            p.addLine(to: CGPoint(x: 20, y: 20))
            p.addLine(to: CGPoint(x: 14.5, y: 20))
            p.addLine(to: CGPoint(x: 14.5, y: 14.5))
            p.addLine(to: CGPoint(x: 9.5, y: 14.5))
            p.addLine(to: CGPoint(x: 9.5, y: 20))
            p.addLine(to: CGPoint(x: 4, y: 20))
            p.closeSubpath()
        case .fragen:
            p.move(to: CGPoint(x: 5, y: 5))
            p.addLine(to: CGPoint(x: 19, y: 5))
            p.addQuadCurve(to: CGPoint(x: 20.5, y: 6.5), control: CGPoint(x: 20.5, y: 5))
            p.addLine(to: CGPoint(x: 20.5, y: 14.5))
            p.addQuadCurve(to: CGPoint(x: 19, y: 16), control: CGPoint(x: 20.5, y: 16))
            p.addLine(to: CGPoint(x: 12, y: 16))
            p.addLine(to: CGPoint(x: 7.5, y: 19.8))
            p.addLine(to: CGPoint(x: 7.5, y: 16))
            p.addLine(to: CGPoint(x: 5, y: 16))
            p.addQuadCurve(to: CGPoint(x: 3.5, y: 14.5), control: CGPoint(x: 3.5, y: 16))
            p.addLine(to: CGPoint(x: 3.5, y: 6.5))
            p.addQuadCurve(to: CGPoint(x: 5, y: 5), control: CGPoint(x: 3.5, y: 5))
            p.closeSubpath()
        case .sammlung:
            // Regal mit zwei Brettern und je einem Stück darauf.
            p.move(to: CGPoint(x: 3.5, y: 3.5)); p.addLine(to: CGPoint(x: 3.5, y: 20.5))
            p.move(to: CGPoint(x: 20.5, y: 3.5)); p.addLine(to: CGPoint(x: 20.5, y: 20.5))
            p.move(to: CGPoint(x: 3.5, y: 12)); p.addLine(to: CGPoint(x: 20.5, y: 12))
            p.move(to: CGPoint(x: 3.5, y: 20)); p.addLine(to: CGPoint(x: 20.5, y: 20))
            p.move(to: CGPoint(x: 7, y: 12)); p.addLine(to: CGPoint(x: 7, y: 7.5))
            p.addLine(to: CGPoint(x: 10, y: 7.5)); p.addLine(to: CGPoint(x: 10, y: 12))
            p.move(to: CGPoint(x: 13.5, y: 20)); p.addLine(to: CGPoint(x: 13.5, y: 15.5))
            p.addLine(to: CGPoint(x: 17, y: 15.5)); p.addLine(to: CGPoint(x: 17, y: 20))
        case .profil:
            p.addEllipse(in: CGRect(x: 8.3, y: 4.3, width: 7.4, height: 7.4))
            p.move(to: CGPoint(x: 4.8, y: 20))
            p.addCurve(to: CGPoint(x: 12, y: 14.4), control1: CGPoint(x: 5.5, y: 16.3), control2: CGPoint(x: 8.4, y: 14.4))
            p.addCurve(to: CGPoint(x: 19.2, y: 20), control1: CGPoint(x: 15.6, y: 14.4), control2: CGPoint(x: 18.5, y: 16.3))
        }
        let scale = min(rect.width, rect.height) / 24
        return p.applying(CGAffineTransform(translationX: rect.minX, y: rect.minY).scaledBy(x: scale, y: scale))
    }
}

/// Menüleiste mit vier Reitern, ohne Kamera in der Mitte: Fotografieren steht als Knopf auf Start und Sammlung.
struct Leiste: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Binding var auswahl: String

    /// Kennung, Schlüssel des Titels und Zeichen je Reiter.
    static let reiter: [(id: String, titel: String, art: Leistenzeichen.Art)] = [
        ("discover", "tab.start", .start), ("questions", "tab.questions", .fragen),
        ("collection", "tab.collection", .sammlung), ("profile", "tab.profile", .profil)
    ]

    var body: some View {
        HStack(alignment: .top, spacing: 0) {
            ForEach(Self.reiter, id: \.id) { reiter($0.id, T($0.titel), $0.art) }
        }
        .padding(.top, 4)
        .overlay(alignment: .top) { Rectangle().fill(Inv.line).frame(height: 1) }
        .background(Inv.paper.ignoresSafeArea(edges: .bottom))
    }

    private func reiter(_ id: String, _ title: String, _ art: Leistenzeichen.Art) -> some View {
        let selected = auswahl == id
        return Button {
            if !selected { Haptics.tick() }
            auswahl = id
        } label: {
            VStack(spacing: 3) {
                Leistenzeichen(art: art)
                    .stroke(style: StrokeStyle(lineWidth: selected ? 2.1 : 1.7, lineCap: .round, lineJoin: .round))
                    .frame(width: 25, height: 25)
                if !typeSize.isAccessibilitySize {
                    Text(title).font(.system(size: 11, weight: selected ? .semibold : .medium)).lineLimit(1).minimumScaleFactor(0.8)
                }
            }
            .foregroundStyle(selected ? Inv.ink : Inv.blue)
            .frame(maxWidth: .infinity, minHeight: 50)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
        // Bei sehr großer Schrift zeigt die Leiste nur Zeichen; gedrückt halten zeigt das Wort groß.
        .accessibilityShowsLargeContentViewer { Text(title) }
    }
}

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func tops(_ heights: [CGFloat], viewport: CGFloat) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < viewport && y + height > viewport + 0.5
            if isCut && height <= viewport { y = viewport }
            tops.append(y)
            y += height
        }
        return (tops, y)
    }

    private func heights(_ subviews: Subviews, width: CGFloat?) -> [CGFloat] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Rollt nur, wenn nicht alles passt, und zeigt im ersten Ausschnitt nur ganze Blöcke.
struct WholeBlocksScroll<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                WholeBlocks(viewport: geo.size.height) { content }
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollIndicatorsFlash(onAppear: true)
        }
    }
}
