import SwiftUI
import UIKit
import CoreText

/// Farben: reines Weiß, Tinte statt Schwarz, Haarlinien statt Karten, Türkis als einziger Akzent (tippbar), Gelb nur für den Wunschpreis.
enum Palette {
    static let accent = dynamic(0x007B83, 0x3CC8D6)
    static let onAccent = dynamic(0xFFFFFF, 0x04191B)
    static let ink = dynamic(0x14243B, 0xEEF3F6)
    /// Der Wunschpreis als Zahl neben der gelben Linie (6,3:1).
    static let markInk = dynamic(0x7A5600, 0xEFBD08)
    /// Wunschpreis-Schwelle (nur dafür).
    static let mark = hex(0xF0BE00)
    static let onMark = hex(0x14243B)
    static let up = dynamic(0xAD3B55, 0xFF8AA0)
    static let muted = dynamic(0x52647A, 0x9AA9B6)
    static let line = dynamic(0xD9E2EE, 0x2C3740)
    static let hair = dynamic(0xE6ECF3, 0x232D35)
    static let paper = dynamic(0xFFFFFF, 0x0B1116)
    /// Grund von Blättern: im Dunkeln heller als die Seite darunter.
    static let sheet = dynamic(0xFFFFFF, 0x11181E)
    static let radius: CGFloat = 14
    /// Platzhalter in Feldern: blasser als eine Eingabe, aber noch gut zu lesen (4,5:1).
    static let placeholder = dynamic(0x6A7888, 0x8594A2)
    /// Pfeile, Strichlinien und die Treppe, die es noch nicht gibt.
    static let ghost = dynamic(0x9AA8B8, 0x71808E)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }

    static func hex(_ v: UInt32) -> Color {
        Color(red: Double((v >> 16) & 0xFF) / 255, green: Double((v >> 8) & 0xFF) / 255, blue: Double(v & 0xFF) / 255)
    }
}

/// Schrift: Onest in vier Schnitten, Ziffern in ihrer normalen Breite.
enum Typo {
    static func face(_ weight: Font.Weight) -> String {
        switch weight {
        case .light: return "Onest-Light"
        case .medium: return "Onest-Medium"
        case .semibold: return "Onest-SemiBold"
        default: return "Onest-Regular"
        }
    }

    static func uiFont(_ size: CGFloat, _ weight: Font.Weight) -> UIFont {
        UIFont(name: face(weight), size: size) ?? .systemFont(ofSize: size)
    }

    static func width(_ text: String, _ size: CGFloat, _ weight: Font.Weight) -> CGFloat {
        (text as NSString).size(withAttributes: [.font: uiFont(size, weight)]).width
    }

    /// Zeilenhöhe, die Onest von sich aus hat, je Punkt Schriftgröße.
    static let leading: CGFloat = 1.275

    /// Leerraum links des ersten Zeichens. Große Zahlen ziehen ihn ab, damit sie an derselben Kante beginnen wie der Text.
    static func bearing(_ text: String, _ size: CGFloat, _ weight: Font.Weight) -> CGFloat {
        guard let first = text.first, let form = raender(first, size, weight) else { return 0 }
        return max(0, form.links)
    }

    /// Leerraum rechts des letzten Zeichens.
    static func nachlauf(_ text: String, _ size: CGFloat, _ weight: Font.Weight) -> CGFloat {
        text.last.flatMap { raender($0, size, weight) }?.rechts ?? 0
    }

    private static func raender(_ zeichen: Character, _ size: CGFloat, _ weight: Font.Weight) -> (links: CGFloat, rechts: CGFloat)? {
        let font = uiFont(size, weight) as CTFont
        var chars = Array(String(zeichen).utf16)
        var glyphs = [CGGlyph](repeating: 0, count: chars.count)
        guard CTFontGetGlyphsForCharacters(font, &chars, &glyphs, chars.count) else { return nil }
        let form = CTFontGetBoundingRectsForGlyphs(font, .horizontal, &glyphs, nil, 1)
        return (form.minX, CGFloat(CTFontGetAdvancesForGlyphs(font, .horizontal, &glyphs, nil, 1)) - form.maxX)
    }
}

/// Alle Schriftgrößen der App: Größe und Zeilenhöhe, normal und bei größter Schrift. Dazwischen wachsen beide mit der Einstellung des iPhones.
enum Stil {
    case titel, kopf, preis, betrag, frage, abschnitt, text, neben, klein, fuss, bild, bildBetrag, leer, knopf, griff

    var normal: (size: CGFloat, line: CGFloat) {
        switch self {
        case .titel: return (28, 34)
        case .kopf: return (32, 38)
        case .preis: return (64, 72)
        case .betrag: return (40, 48)
        case .frage: return (34, 42)
        case .abschnitt: return (20, 26)
        case .text, .knopf, .griff: return (17, 22)
        case .neben, .bildBetrag: return (15, 20)
        case .klein, .fuss, .bild, .leer: return (13, 18)
        }
    }

    var most: (size: CGFloat, line: CGFloat) {
        switch self {
        case .titel, .kopf: return (38, 44)
        case .preis: return (88, 96)
        case .betrag: return (40, 46)
        case .frage: return (44, 50)
        case .abschnitt: return (34, 40)
        case .text: return (31, 38)
        case .knopf: return (30, 36)
        case .neben: return (28, 35)
        case .griff: return (24, 30)
        case .klein: return (24, 31)
        case .fuss: return (19, 24)
        case .bild, .bildBetrag: return (22, 28)
        case .leer: return (17, 20)
        }
    }

    /// Eng gesetzt sind nur die großen.
    var tracking: CGFloat {
        switch self {
        case .titel, .kopf, .preis, .betrag, .frage: return -0.02
        default: return 0
        }
    }
}

/// Rechnet Stile in Punkte um, passend zur eingestellten Schriftgröße.
struct Mass: DynamicProperty {
    @ScaledMetric(relativeTo: .body) private var unit: CGFloat = 1

    init() {}

    func size(_ stil: Stil) -> CGFloat { min(stil.normal.size * unit, stil.most.size) }

    func line(_ stil: Stil) -> CGFloat {
        let a = stil.normal, b = stil.most, size = size(stil)
        if size < a.size { return a.line * size / a.size }
        guard b.size > a.size else { return unit > 1.5 ? b.line : a.line }
        return a.line + (size - a.size) / (b.size - a.size) * (b.line - a.line)
    }
}

/// Schriftgröße und Zeilenhöhe zusammen: Eine Zeile ist genau so hoch wie im Entwurf.
struct Schrift: ViewModifier {
    let stil: Stil
    let weight: Font.Weight
    var mass = Mass()

    func body(content: Content) -> some View {
        let size = mass.size(stil), line = mass.line(stil), natural = size * Typo.leading
        return content
            .font(.custom(Typo.face(weight), fixedSize: size))
            .tracking(stil.tracking * size)
            .lineSpacing(max(0, line - natural))
            .padding(.vertical, (line - natural) / 2)
    }
}

extension View {
    func schrift(_ stil: Stil, _ weight: Font.Weight = .regular) -> some View { modifier(Schrift(stil: stil, weight: weight)) }

    /// Vergrößert die Tippfläche, ohne Platz zu verbrauchen.
    func treffbar(_ hoch: CGFloat = 12, _ breit: CGFloat = 8) -> some View {
        padding(.vertical, hoch).padding(.horizontal, breit).contentShape(Rectangle()).padding(.vertical, -hoch).padding(.horizontal, -breit)
    }

    /// Meldet die eigene Höhe.
    func hoehe(_ wert: Binding<CGFloat>) -> some View {
        onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { wert.wrappedValue = $0 }
    }
}

// MARK: Ränder

/// Kleine iPhones (unter 700 pt hoch) bekommen niedrigere Bilder.
@MainActor
enum Screen {
    static var isSmall: Bool { UIScreen.main.bounds.height < 700 }
    static var width: CGFloat { UIScreen.main.bounds.width }
}

private struct RandKey: EnvironmentKey {
    static let defaultValue = EdgeInsets(top: 59, leading: 0, bottom: 34, trailing: 0)
}

extension EnvironmentValues {
    /// Freie Ränder des iPhones: Statuszeile oben, Balken unten (0 bei Geräten mit Home-Taste).
    var rand: EdgeInsets {
        get { self[RandKey.self] }
        set { self[RandKey.self] = newValue }
    }
}

extension EdgeInsets {
    /// Titel auf den Hauptseiten: 66 unter dem Bildrand, klein 28.
    var titel: CGFloat { top > 30 ? 7 : 8 }
    /// Titel unter dem Zurück-Pfeil: 107, klein 60.
    var unterZurueck: CGFloat { top > 30 ? 48 : 40 }
    var kopfleiste: CGFloat { top > 30 ? 51 : 44 }
    /// Menüleiste ohne den Balken von iOS: 84 über dem Bildrand, klein 62.
    var leiste: CGFloat { bottom > 0 ? 50 : 62 }

    /// Abstand zum Bildrand, gerechnet ab dem sicheren Bereich.
    func unten(_ abstand: CGFloat, klein: CGFloat) -> CGFloat { bottom > 0 ? abstand - bottom : klein }
}

private struct MitRand: ViewModifier {
    @State private var rand = RandKey.defaultValue

    func body(content: Content) -> some View {
        content
            .environment(\.rand, rand)
            .background {
                Color.clear
                    .onGeometryChange(for: EdgeInsets.self, of: { $0.safeAreaInsets }) { rand = $0 }
                    .ignoresSafeArea(.keyboard)
            }
    }
}

extension View {
    /// Einmal an der Wurzel der App.
    func mitRand() -> some View { modifier(MitRand()) }

    /// Seite im Hauptbereich: Der Inhalt endet über der Leiste und rollt unter ihr durch; hinter der Uhr ist nie Text zu sehen.
    func ueberLeiste() -> some View { modifier(UeberLeiste()) }
}

private struct UeberLeiste: ViewModifier {
    @Environment(\.rand) private var rand
    @Environment(AppNav.self) private var nav: AppNav?

    /// Steht „Rückgängig“ über der Leiste, endet der Inhalt darüber.
    private var unten: CGFloat { rand.leiste + (nav?.rueck == nil ? 0 : nav?.rueckHoch ?? 0) }

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) { Color.clear.frame(height: unten).allowsHitTesting(false) }
            .overlay(alignment: .top) { Palette.paper.frame(height: rand.top).offset(y: -rand.top).allowsHitTesting(false).accessibilityHidden(true) }
            .background(Palette.paper.ignoresSafeArea())
    }
}

// MARK: Bausteine

/// Feine Trennlinie.
struct GaugeRule: View {
    var body: some View { Rectangle().fill(Palette.hair).frame(height: 1).accessibilityHidden(true) }
}

/// Der Titel jeder Seite und jedes Blatts, höchstens zwei Zeilen. Auf der Seite einer Wache steht der Name immer ganz da (`zeilen: nil`),
/// ein sehr langer kleiner gesetzt, damit der Preis oben bleibt.
struct Titel: View {
    let text: String
    /// Steht der Titel allein in der Zeile, werden zwei Zeilen etwa gleich lang.
    let allein: Bool
    let zeilen: Int?
    @State private var breite: CGFloat = 0
    var mass = Mass()

    init(_ text: String, allein: Bool = true, zeilen: Int? = 2) {
        self.text = text
        self.allein = allein
        self.zeilen = zeilen
    }

    /// Ab dieser Länge braucht ein Name in Titelgröße mehr als drei Zeilen.
    static func stil(_ text: String, zeilen: Int?) -> Stil { zeilen == nil && text.count > 60 ? .text : .titel }

    var body: some View {
        let stil = Self.stil(text, zeilen: zeilen)
        Text(allein && breite > 1 ? Umbruch.gleichmaessig(text, breite: breite, size: mass.size(stil)) : text)
            .schrift(stil, .semibold).foregroundStyle(Palette.ink)
            .lineLimit(zeilen).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: allein ? .infinity : nil, alignment: .leading)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { breite = $0 }
            .accessibilityLabel(text)
            .accessibilityAddTraits(.isHeader)
    }
}

enum Umbruch {
    /// Braucht ein Titel genau zwei Zeilen, bricht er dort um, wo beide am ähnlichsten lang sind.
    static func gleichmaessig(_ text: String, breite: CGFloat, size: CGFloat) -> String {
        func lang(_ worte: ArraySlice<String>) -> CGFloat { Typo.width(worte.joined(separator: " "), size, .semibold) }
        let worte = text.split(separator: " ").map(String.init)
        guard worte.count > 2, lang(worte[...]) > breite else { return text }
        let moeglich = (1..<worte.count).map { (stelle: $0, laengste: max(lang(worte[..<$0]), lang(worte[$0...]))) }
        guard let kurz = moeglich.map(\.laengste).min(), kurz <= breite,
              // Fast gleich gut: lieber die kürzere Zeile oben.
              let best = moeglich.first(where: { $0.laengste <= min(breite, kurz * 1.05) }) else { return text }
        return worte[..<best.stelle].joined(separator: " ") + "\n" + worte[best.stelle...].joined(separator: " ")
    }
}

/// Die eine große Zahl einer Seite, einzeilig, an derselben Kante wie der Text.
struct BigPrice: View {
    let text: String
    var mass = Mass()

    init(_ text: String) { self.text = text }

    var body: some View {
        let size = mass.size(.preis)
        Text(text)
            .font(.custom(Typo.face(.light), fixedSize: size)).tracking(Stil.preis.tracking * size)
            .foregroundStyle(Palette.ink)
            // Nur die Breite darf ihn verkleinern, nicht die engere Zeilenhöhe.
            .lineLimit(1).minimumScaleFactor(0.4).fixedSize(horizontal: false, vertical: true)
            .frame(height: mass.line(.preis))
            .padding(.leading, 1.5 - Typo.bearing(text, size, .light))
    }
}

/// „30 € zurückholen“: einzeilig; bei sehr großer Schrift kräftiger und mit Umbruch.
struct BigAmount: View {
    let text: String
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ text: String) { self.text = text }

    var body: some View {
        let big = typeSize.isAccessibilitySize
        Text(text).schrift(.betrag, big ? .semibold : .light).foregroundStyle(Palette.ink)
            .lineLimit(big ? nil : 1).minimumScaleFactor(big ? 1 : 0.6)
            .fixedSize(horizontal: false, vertical: true)
            .padding(.leading, 1.5 - Typo.bearing(text, Stil.betrag.normal.size, big ? .semibold : .light))
    }
}

/// Eigene Strichzeichen im Feld 24.
struct Zeichen: View {
    enum Art { case zurueck, weiter, beides, haken, kreuz, mehr, dreh }

    let art: Art
    var size: CGFloat = 24
    var dick: CGFloat = 1.75

    var body: some View {
        Umriss(art: art)
            .stroke(style: StrokeStyle(lineWidth: dick * size / 24, lineCap: .round, lineJoin: .round))
            .frame(width: size, height: size)
            .accessibilityHidden(true)
    }

    private struct Umriss: Shape {
        let art: Art

        func path(in r: CGRect) -> Path {
            let s = r.width / 24
            func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint { CGPoint(x: r.minX + x * s, y: r.minY + y * s) }
            var p = Path()
            switch art {
            case .zurueck: p.addLines([pt(15, 4.5), pt(7.5, 12), pt(15, 19.5)])
            case .weiter: p.addLines([pt(9, 5), pt(16, 12), pt(9, 19)])
            case .beides:
                p.addLines([pt(7, 9), pt(12, 4), pt(17, 9)])
                p.move(to: pt(7, 15))
                p.addLine(to: pt(12, 20))
                p.addLine(to: pt(17, 15))
            case .haken: p.addLines([pt(5, 12.5), pt(9.5, 17), pt(19, 7.5)])
            case .kreuz:
                p.addLines([pt(5, 5), pt(19, 19)])
                p.move(to: pt(19, 5))
                p.addLine(to: pt(5, 19))
            case .mehr:
                for x: CGFloat in [5, 12, 19] {
                    p.move(to: pt(x, 12))
                    p.addLine(to: pt(x + 0.01, 12))
                }
            case .dreh:
                p.addArc(center: pt(12, 12), radius: 9 * s, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: true)
            }
            return p
        }
    }
}

/// Doppelpfeil hinter Werten, die ein Menü öffnen.
struct Doppelpfeil: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View { Zeichen(art: .beides, size: typeSize.isAccessibilitySize ? 22 : 15, dick: 2.4) }
}

/// Kreis, der sich dreht, solange etwas läuft.
struct Dreher: View {
    @State private var an = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Zeichen(art: .dreh, size: 20, dick: 2.4)
            .rotationEffect(.degrees(an ? 360 : 0))
            .onAppear {
                guard !reduceMotion, !ShotDemo.isShot else { return }
                withAnimation(.linear(duration: 1).repeatForever(autoreverses: false)) { an = true }
            }
    }
}

/// Knöpfe mit eigenen Farben: iOS blasst sie gesperrt nicht aus, gedrückt werden sie etwas heller.
struct Schlicht: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { configuration.label.opacity(configuration.isPressed ? 0.7 : 1) }
}

/// Der eine volle Knopf einer Seite: 56 hoch, Ecke 14.
struct BlockButton: View {
    let title: String
    var symbol: String? = nil
    /// Mit Shop-Namen: eine Zeile, ein langer Name wird in der Mitte gekürzt.
    var oneLine = false
    var busy = false
    /// Bei sehr großer Schrift niedriger, wo der Platz knapp ist.
    var flach = false
    /// Sieht gesperrt aus, weil noch etwas fehlt; antippen führt dorthin.
    var blass = false
    /// Nur Rand: möglich, aber gerade nicht das Nächste, was zu tun ist.
    var umriss = false
    let action: () -> Void

    var body: some View {
        Button(action: action) { BlockLabel(title: title, symbol: symbol, oneLine: oneLine, busy: busy, flach: flach, blass: blass, umriss: umriss) }
            .buttonStyle(Schlicht())
            .disabled(busy)
    }
}

/// Aussehen des vollen Knopfs, auch zum Teilen.
struct BlockLabel: View {
    let title: String
    var symbol: String? = nil
    var oneLine = false
    var busy = false
    var flach = false
    var blass = false
    var umriss = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    private var voll: Bool { isEnabled && !blass }
    private var schrift: Color { !voll ? Palette.muted : umriss ? Palette.accent : Palette.onAccent }
    private var flaeche: Color { umriss ? .clear : voll ? Palette.accent : Palette.hair }

    var body: some View {
        let form = RoundedRectangle(cornerRadius: Palette.radius, style: .continuous)
        HStack(spacing: 8) {
            if busy { Dreher() } else if let symbol { Image(systemName: symbol).font(.system(size: 18, weight: .medium)).accessibilityHidden(true) }
            Text(title).schrift(.knopf, .medium).multilineTextAlignment(.center).lineLimit(oneLine ? 1 : nil).truncationMode(.middle)
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize && !flach ? 84 : umriss ? 52 : 56)
        // Gesperrt bleibt lesbar: eigene Farben statt Durchsichtigkeit.
        .foregroundStyle(schrift)
        .background(flaeche, in: form)
        .overlay { if umriss { form.strokeBorder(voll ? Palette.accent : Palette.line, lineWidth: 1.5) } }
        .contentShape(Rectangle())
    }
}

/// Zweite Handlung unter dem vollen Knopf: türkiser Text ohne Fläche, 44 hoch.
struct TextKnopf: View {
    let title: String
    var symbol: String? = nil
    /// Ein Nebenweg, der den Blick nicht von der eigentlichen Frage zieht.
    var leise = false
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let big = typeSize.isAccessibilitySize
        Button(action: action) {
            HStack(spacing: 8) {
                if let symbol, !big { Image(systemName: symbol).font(.system(size: 18, weight: .medium)).accessibilityHidden(true) }
                Text(title).schrift(.knopf, .medium).multilineTextAlignment(.center).fixedSize(horizontal: false, vertical: true)
            }
            .foregroundStyle(isEnabled && !leise ? Palette.accent : Palette.muted)
            .frame(maxWidth: .infinity, minHeight: big ? 60 : 44).contentShape(Rectangle())
        }
        .buttonStyle(Schlicht())
    }
}

/// Steht statt des großen Preises, solange es keinen gibt: Ein Strich sähe aus wie ein Ladefehler.
struct GrosserSatz: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).schrift(.frage, .light).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true).padding(.vertical, 4)
    }
}

/// Der große Preis einer Wache oder, was für ihn noch fehlt.
struct PreisOderSatz: View {
    let watch: Watch

    var body: some View {
        if let satz = watch.ohnePreis { GrosserSatz(satz) } else { BigPrice(watch.priceText) }
    }
}

/// Offener Kreis vor einer Zeile, die man wählen kann; gewählt gefüllt mit Haken.
struct Auswahlkreis: View {
    let an: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let size: CGFloat = typeSize.isAccessibilitySize ? 32 : 22
        ZStack {
            if an {
                Circle().fill(Palette.accent)
                Zeichen(art: .haken, size: size * 0.7, dick: 3).foregroundStyle(Palette.onAccent)
            } else {
                Circle().strokeBorder(Palette.muted, lineWidth: 1.5)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Kleine Handlung am rechten Rand einer Zeile.
struct Handlung: View {
    let title: String
    var stil: Stil = .neben
    var weight: Font.Weight = .medium
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).schrift(stil, weight).foregroundStyle(Palette.accent).multilineTextAlignment(.leading)
                // Kleine Schrift ist niedriger: Die Tippfläche bleibt trotzdem 44 hoch.
                .treffbar(stil == .klein ? 13 : 12)
        }
        .buttonStyle(.plain)
    }
}

/// Zeile, deren Teile bei sehr großer Schrift untereinander stehen statt sich zu quetschen.
struct FlexRow<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 12
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
                                                  : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout(content).frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Dehnt sich nur nebeneinander aus, untereinander verschwindet es.
struct FlexGap: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
    }
}

/// Zeile einer Liste, 52 hoch, mit Haarlinie darüber: links die Bezeichnung, rechts ein Wert.
struct Zeile<Wert: View>: View {
    let titel: String
    /// Kleiner Satz unter der Bezeichnung.
    var zusatz: String? = nil
    var farbe = Palette.ink
    var weight: Font.Weight = .regular
    /// Bei sehr großer Schrift bleibt ein kurzer Wert (Schalter, Haken, Pfeil) rechts daneben.
    var daneben = false
    @ViewBuilder let wert: () -> Wert
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let layout = big && !daneben ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        layout {
            VStack(alignment: .leading, spacing: 0) {
                Text(titel).schrift(.text, weight).foregroundStyle(farbe)
                if let zusatz { Text(zusatz).schrift(.klein).foregroundStyle(Palette.muted) }
            }
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            // Mit dem Rand der Zeile 14 bis zur Linie, auch wenn der Text umbricht.
            .padding(.vertical, big ? 0 : 10)
            if !big || daneben { Spacer(minLength: 0) }
            wert()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, big ? 12 : 4)
        .frame(minHeight: big ? 76 : 52)
        .overlay(alignment: .top) { GaugeRule() }
        .contentShape(Rectangle())
    }
}

extension Zeile where Wert == EmptyView {
    init(_ titel: String, farbe: Color = Palette.ink, weight: Font.Weight = .regular) {
        self.init(titel: titel, farbe: farbe, weight: weight, daneben: true) { EmptyView() }
    }
}

/// Währung neben einem Preis: sichtbar und mit einem Tipp änderbar.
struct CurrencyMenu: View {
    @Binding var code: String
    var weight: Font.Weight = .medium

    var body: some View {
        Menu {
            Picker(T("currency.title"), selection: $code) {
                ForEach(Currencies.choices(including: code), id: \.self) { Text(Currencies.name($0)).tag($0) }
            }
        } label: {
            HStack(spacing: 4) {
                Text(code).schrift(.text, weight)
                Doppelpfeil()
            }
            .foregroundStyle(Palette.accent).treffbar(11, 6)
        }
        .accessibilityLabel(T("currency.title"))
        .accessibilityValue(code)
        .accessibilityIdentifier("currencyMenu")
    }
}

// MARK: Name mit Pfeil

/// Ein Name, der eine Seite öffnet: höchstens zwei Zeilen, der Pfeil steht direkt hinter dem letzten Zeichen.
struct PfeilName: View {
    let name: String
    var mass = Mass()
    @State private var breite: CGFloat = 0
    @Environment(\.dynamicTypeSize) private var typeSize

    init(_ name: String) { self.name = name }

    var body: some View {
        let big = typeSize.isAccessibilitySize
        let size = mass.size(.text), kurz = big || breite < 1 ? name : Kuerzer.passend(name, breite: breite, size: size)
        let pfeil = Text(big ? Pfeil.gross : Pfeil.klein).baselineOffset(big ? 1.4 : 0).foregroundStyle(Palette.ghost)
        // Geschützter Zwischenraum: Der Pfeil steht nie allein in einer Zeile.
        (Text(kurz) + Text(verbatim: "\u{00A0}").kerning(6 - Typo.width("\u{00A0}", size, .semibold)) + pfeil)
            .schrift(.text, .semibold).foregroundStyle(Palette.ink)
            .multilineTextAlignment(.leading)
            .lineLimit(big ? nil : 2).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .onGeometryChange(for: CGFloat.self, of: { $0.size.width }) { breite = $0 }
    }
}

/// Der kleine Pfeil als Bild, damit er mitten im Text stehen kann. Oben und unten ohne Rand, sonst würde die Zeile höher.
enum Pfeil {
    static let klein = bild(13), gross = bild(22)

    private static func bild(_ size: CGFloat) -> Image {
        let s = size / 24, rand = 3.7 * s
        let bild = UIGraphicsImageRenderer(size: CGSize(width: size, height: size - 2 * rand)).image { _ in
            let p = UIBezierPath()
            p.move(to: CGPoint(x: 9 * s, y: 5 * s - rand))
            p.addLine(to: CGPoint(x: 16 * s, y: 12 * s - rand))
            p.addLine(to: CGPoint(x: 9 * s, y: 19 * s - rand))
            p.lineWidth = 2.6 * s
            p.lineCapStyle = .round
            p.lineJoinStyle = .round
            UIColor.black.setStroke()
            p.stroke()
        }
        return Image(uiImage: bild).renderingMode(.template)
    }
}

/// Kürzt einen Namen wortweise, bis er samt Pfeil in zwei Zeilen passt.
enum Kuerzer {
    static func passend(_ name: String, breite: CGFloat, size: CGFloat, zeilen: Int = 2) -> String {
        let font = Typo.uiFont(size, .semibold)
        func passt(_ text: String) -> Bool {
            let satz = NSMutableAttributedString(string: text + "\u{00A0}", attributes: [.font: font])
            let pfeil = NSTextAttachment()
            pfeil.bounds = CGRect(x: 0, y: 0, width: 16, height: 9)
            satz.append(NSAttributedString(attachment: pfeil))
            let platz = CGSize(width: breite, height: .greatestFiniteMagnitude)
            let hoch = satz.boundingRect(with: platz, options: [.usesLineFragmentOrigin, .usesFontLeading], context: nil).height
            return hoch < font.lineHeight * (CGFloat(zeilen) + 0.5)
        }
        if passt(name) { return name }
        var worte = name.split(separator: " ").map(String.init)
        while worte.count > 1 {
            worte.removeLast()
            let text = worte.joined(separator: " ") + " …"
            if passt(text) { return text }
        }
        var rest = worte.first ?? name
        while rest.count > 1 {
            rest.removeLast()
            if passt(rest + "…") { return rest + "…" }
        }
        return name
    }
}

// MARK: Seiten in sehr großer Schrift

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
