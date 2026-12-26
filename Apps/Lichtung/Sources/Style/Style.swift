import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Fläche ist Speicherplatz“ (25.12.2026): weißer Grund, die eigenen Bilder als Feld, eine Farbe. Azur heißt nur:
/// weiter (Hauptknopf, Verweise, eigene Wahl). Rot heißt nur: geht weg. Schwarz heißt: bleibt. Alle Werte stehen nur hier.
enum LStyle {
    // MARK: Farben (hell / dunkel)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    static let bg = dynamic(0xFFFFFF, 0x0B0C10)
    /// Runde Knöpfe, ruhige Nebenknöpfe, Platzhalter
    static let card = dynamic(0xF4F5F7, 0x1A1C22)
    static let fg = dynamic(0x12151B, 0xF2F3F6)
    /// Nebentext (≥ 4,5:1 auf `bg` und `card`)
    static let mute = dynamic(0x5E6673, 0xA0A7B4)
    static let line = dynamic(0xE6E8EC, 0x282B33)
    /// Pfeile und leere Kreise
    static let ring = dynamic(0x8D95A3, 0x7E8694)
    /// Azur für Schalter. Trägt keine weiße Schrift (4,0:1), darum für Knöpfe und Text ein dunklerer Ton.
    static let ac = dynamic(0x1D7CF2, 0x4C9AFF)
    static let acFill = dynamic(0x1167D6, 0x4C9AFF)
    static let link = dynamic(0x1167D6, 0x7DB4FF)
    static let onFill = dynamic(0xFFFFFF, 0x07182E)
    /// Gewähltes Abo
    static let tint = dynamic(0xE3EFFD, 0x17304F)
    /// Geht weg: vorgemerkt, zum Löschen gewählt, löschen.
    static let danger = dynamic(0xC62828, 0xFF7A70)
    static let onDanger = dynamic(0xFFFFFF, 0x2A0806)
    /// Zeichen „bleibt“ und „geht“ auf Bildern: in Hell und Dunkel gleich
    static let stay = dynamic(0x12151B, 0x12151B)
    static let away = dynamic(0xC62828, 0xC62828)
    /// Bereiche in der Strichleiste, der größte zuerst: hell wie dunkel vom tiefsten zum hellsten Rot. Derselbe Ton steht als Strich in der Zeile.
    static let shares = [dynamic(0x8A1818, 0xB0423C), dynamic(0xC62828, 0xE0655C), dynamic(0xD24A43, 0xFF8F86), dynamic(0xDB7A74, 0xFFC4BE)]
    static func shareTone(_ rank: Int) -> Color { shares[min(max(0, rank), shares.count - 1)] }
    /// Der leere Platz eines gelöschten Bildes in der Strichleiste
    static let gone = ring.opacity(0.28)
    static let openRing = dynamic(0x7A8291, 0x7A8291)

    // MARK: Maße

    static let gutter: CGFloat = 20
    static let fieldRadius: CGFloat = 16
    static let tileRadius: CGFloat = 5
    static let thumbRadius: CGFloat = 9
    static let photoRadius: CGFloat = 18

    /// Höhe des Feldes auf Start und „Gelöscht“, ohne die Beschriftungen darunter
    @MainActor static var fieldHeight: CGFloat { fitted(200, least: 168) }

    /// Höhe der Kopfzeile: Um die runden Knöpfe bleibt immer Luft, sonst schneidet die Kante sie oben flach ab.
    static func headHeight(large: Bool) -> CGFloat { large ? 64 : 52 }

    /// Höhe des Bildschirms gegenüber dem Entwurf (852): Auf kleinen iPhones geben die Bilder nach, nicht der Text.
    @MainActor static func fitted(_ height: CGFloat, least: CGFloat) -> CGFloat {
        max(least, height + min(0, UIScreen.main.bounds.height - 852))
    }
}

// MARK: Schrift

/// IBM Plex Sans (Dateien in Resources/Fonts): Ziffern sind von Haus aus gleich breit.
enum LType {
    static let light = "IBMPlexSans-Light"
    static let regular = "IBMPlexSans"
    static let strong = "IBMPlexSans-SmBld"
    /// Dieselbe Schrift für die Seiten und Textrollen des Kerns.
    static let core = Theme.Typeface(regular: regular, strong: strong)
}

/// Schriftrollen, alle wachsen mit. Überschriften wachsen flacher als Text, bleiben aber immer größer als er.
enum LFont {
    /// Begrüßung: 36 halbfett
    case welcome
    /// Seitentitel: 30 halbfett
    case title
    /// Abschnitt: 20 halbfett
    case section
    /// Text und Knöpfe: 17
    case body, strong
    /// Nebentext: 15
    case small, smallStrong
    /// Betrag im Fuß: 26 leicht
    case amount
}

private struct LFontModifier: ViewModifier {
    let role: LFont

    func body(content: Content) -> some View {
        switch role {
        case .welcome: content.font(.custom(LType.strong, size: 36, relativeTo: .largeTitle)).tracking(-1)
        case .title: content.font(.custom(LType.strong, size: 30, relativeTo: .largeTitle)).tracking(-0.6)
        case .section: content.font(.custom(LType.strong, size: 20, relativeTo: .title)).tracking(-0.2)
        case .body: content.font(.custom(LType.regular, size: 17, relativeTo: .body))
        case .strong: content.font(.custom(LType.strong, size: 17, relativeTo: .body))
        case .small: content.font(.custom(LType.regular, size: 15, relativeTo: .subheadline))
        case .smallStrong: content.font(.custom(LType.strong, size: 15, relativeTo: .subheadline))
        case .amount: content.font(.custom(LType.light, size: 26, relativeTo: .title)).tracking(-0.6)
        }
    }
}

extension View {
    func lFont(_ role: LFont) -> some View { modifier(LFontModifier(role: role)) }

    /// Der eine Baustein für jedes Bild: das Zeichen oben rechts, das Bild selbst in voller Farbe. nil = kein Zeichen.
    func verdict(_ kind: Sign.Kind?, size: CGFloat = 26) -> some View { modifier(Verdict(kind: kind, size: size)) }

    /// Rundung und feine Kante eines Bildes. Die Kante folgt genau der Rundung; so wird sie an keiner Ecke abgeschnitten.
    func pictureEdge(_ radii: RectangleCornerRadii, strong: Bool = false) -> some View {
        let shape = UnevenRoundedRectangle(cornerRadii: radii, style: .continuous)
        return clipShape(shape)
            .overlay(shape.strokeBorder(Color.black.opacity(strong ? 0.12 : 0.05), lineWidth: 1))
    }

    func pictureEdge(_ radius: CGFloat, strong: Bool = false) -> some View {
        pictureEdge(RectangleCornerRadii(topLeading: radius, bottomLeading: radius, bottomTrailing: radius, topTrailing: radius), strong: strong)
    }
}

// MARK: Knöpfe

/// Knopf in Pillenform.
struct LButtonStyle: ButtonStyle {
    enum Kind {
        /// Azur: weiter
        case filled
        /// Schwarz: bleibt
        case stay
        /// Hellgrau: ruhige zweite Wahl
        case soft
        /// Rot: löscht jetzt, immer mit Papierkorb
        case delete
        /// Hellgrau mit roter Schrift: geht weg
        case danger
    }
    var kind: Kind = .filled

    func makeBody(configuration: Configuration) -> some View {
        LButtonBody(configuration: configuration, kind: kind)
    }
}

/// Aussehen des Knopfs; gesperrt = graue Fläche mit gut lesbarer grauer Schrift statt blasser Farbe.
private struct LButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let kind: LButtonStyle.Kind
    @Environment(\.isEnabled) private var isEnabled

    private var fill: Color {
        guard isEnabled else { return LStyle.card }
        switch kind {
        case .filled: return LStyle.acFill
        case .stay: return LStyle.fg
        case .delete: return LStyle.danger
        case .soft, .danger: return LStyle.card
        }
    }

    private var ink: Color {
        guard isEnabled else { return LStyle.mute }
        switch kind {
        case .filled: return LStyle.onFill
        case .stay: return LStyle.bg
        case .delete: return LStyle.onDanger
        case .soft: return LStyle.fg
        case .danger: return LStyle.danger
        }
    }

    var body: some View {
        configuration.label
            .lFont(.strong)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .frame(minHeight: 54)
            .foregroundStyle(ink)
            .background(RoundedRectangle(cornerRadius: 27, style: .continuous).fill(fill))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(Rectangle())
    }
}

/// Textknopf in Azur, 44 hoch.
struct TextLink: View {
    let title: String
    var symbol: String? = nil
    var tint = LStyle.link
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 7) {
                if let symbol { Image(systemName: symbol) }
                Text(title).multilineTextAlignment(.leading)
            }
            .lFont(.strong)
            .foregroundStyle(tint)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Aussehen der runden Knöpfe im Kopf: überall 44 groß, bei Bedienhilfen-Schrift 52.
struct RoundFace: View {
    let symbol: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side: CGFloat = typeSize.isAccessibilitySize ? 52 : 44
        Image(systemName: symbol).font(.system(size: side * 0.38, weight: .semibold)).foregroundStyle(LStyle.fg)
            .frame(width: side, height: side)
            .background(Circle().fill(LStyle.card))
            .contentShape(Circle())
    }
}

struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { RoundFace(symbol: symbol) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }
}

// MARK: Drei Zeichen

/// Auf jedem Bild dasselbe: Haken auf Schwarz = bleibt, Papierkorb auf Rot = geht (vorgemerkt oder gewählt), leerer Kreis = nicht
/// gewählt. Auf Bilder kommt es immer über `verdict`. Ein Minus war mehrdeutig (Prüfung 25.12.2026). Der helle Ring
/// trennt das Zeichen von jedem Bild.
struct Sign: View {
    enum Kind { case stays, goes, open }
    let kind: Kind
    var size: CGFloat = 28
    /// Wächst bei Bedienhilfen-Schrift mit.
    var grows = true
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let side = grows && typeSize.isAccessibilitySize ? max(size, 38) : size
        ZStack {
            switch kind {
            case .stays:
                Circle().fill(LStyle.stay)
                Circle().strokeBorder(Color.white.opacity(0.9), lineWidth: 1.5)
                Image(systemName: "checkmark").font(.system(size: side * 0.42, weight: .bold)).foregroundStyle(Color.white)
            case .goes:
                Circle().fill(LStyle.away)
                Circle().strokeBorder(Color.white.opacity(0.9), lineWidth: 1.5)
                Image(systemName: "trash").font(.system(size: side * 0.44, weight: .semibold)).foregroundStyle(Color.white)
            case .open:
                Circle().fill(Color.white.opacity(0.94))
                Circle().strokeBorder(LStyle.openRing, lineWidth: 1.5)
            }
        }
        .frame(width: side, height: side)
        .accessibilityHidden(true)
    }
}

/// Zeichen oben rechts auf einem Bild, siehe `verdict`. Auf sehr kleinen Bildern gibt es nach, damit das Motiv zu erkennen bleibt.
private struct Verdict: ViewModifier {
    let kind: Sign.Kind?
    let size: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content.overlay {
            if let kind {
                GeometryReader { geo in
                    let wanted: CGFloat = typeSize.isAccessibilitySize ? max(size, 38) : size
                    let room: CGFloat = min(geo.size.width, geo.size.height) * 0.6
                    let side: CGFloat = min(wanted, room)
                    Sign(kind: kind, size: side, grows: false)
                        .padding(max(3, side * 0.2))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                }
                .allowsHitTesting(false)
            }
        }
    }
}

/// Zeichen mit Anzahl: beschriftet ein Strichband.
struct StrokeLegend: View {
    struct Part {
        let kind: Sign.Kind
        let text: String
    }

    let parts: [Part]
    var role: LFont = .body
    var size: CGFloat = 22

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 18) { rows }.lineLimit(1).fixedSize()
            VStack(alignment: .leading, spacing: 6) { rows }
        }
        .lFont(role)
        .foregroundStyle(LStyle.fg)
    }

    private var rows: some View {
        ForEach(parts.indices, id: \.self) { i in
            HStack(spacing: 8) {
                Sign(kind: parts[i].kind, size: size)
                Text(parts[i].text)
            }
        }
    }
}

// MARK: Linien und Balken

/// Feine Trennlinie.
struct ThinRule: View {
    var body: some View { Rectangle().fill(LStyle.line).frame(height: 1).accessibilityHidden(true) }
}

/// Balken von links: Anteil in Schwarz, ohne eigene Bedeutung der Farbe.
struct ShareBar: View {
    let fraction: Double

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(LStyle.line)
                // Bei 0 bleibt der Balken leer, ohne Punkt am Anfang.
                if fraction > 0 { Capsule().fill(LStyle.fg).frame(width: max(8, geo.size.width * min(1, fraction))) }
            }
        }
        .frame(height: 8)
        .accessibilityHidden(true)
    }
}

/// Markenzeichen: das Strichband. Ein Strich ist ein Bild (`PassMark`). Ganze Bestände (Start, „Gelöscht“, Ich, Bezahlseite) zeigt `CountBar`.
/// Mehrere Abschnitte = mehrere Bereiche.
struct StrokeBar: View {
    let sections: [[PassMark]]
    var height: CGFloat = 26
    /// Bei vielen Bildern lieber zwei Reihen als ein Strich für mehrere.
    var rows = 2
    var maxPitch: CGFloat = 9

    var body: some View {
        GeometryReader { geo in
            let band = SpaceLayout.band(sections, in: CGSize(width: geo.size.width, height: height), rows: rows, maxPitch: maxPitch)
            Canvas { context, _ in
                for stroke in band.strokes { draw(stroke, context) }
            }
        }
        .frame(height: height)
        // Die Texte daneben sagen dasselbe.
        .accessibilityHidden(true)
    }

    private func draw(_ stroke: SpaceLayout.Stroke, _ context: GraphicsContext) {
        func fill(_ rect: CGRect, _ color: Color) { context.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(color)) }
        let rect = stroke.rect
        switch stroke.mark {
        case .stays: fill(rect, LStyle.fg)
        case .goes: fill(rect, LStyle.danger)
        case .open: fill(rect.insetBy(dx: 0, dy: rect.height * 0.32), LStyle.ring.opacity(0.5))
        }
    }
}

extension StrokeBar {
    init(marks: [PassMark], height: CGFloat = 26) { self.init(sections: [marks], height: height) }

    /// Das Band im Kleinen neben einem Text: eine Serie, ein Beispiel.
    static func small(_ marks: [PassMark]) -> some View {
        StrokeBar(sections: [marks], height: 15).frame(width: CGFloat(min(marks.count, 20)) * 5)
    }
}

/// Die Strichleiste, das Zeichen der App: für jedes Bild ein Strich. Auf dem Start alles, was weg kann; auf „Gelöscht“ fallen die gelöschten
/// heraus; auf „Ich“ und der Bezahlseite ist voll, was jetzt gratis geht. Steht ein Strich für mehrere Bilder, sagt es die Zeile darunter.
struct CountBar: View {
    struct Part: Equatable {
        /// Bilder des Bereichs
        let count: Int
        /// Davon voll gezeichnet, von links.
        let lit: Int
        let tone: Color
        /// Farbe der übrigen
        var rest: Color = LStyle.gone
    }

    let parts: [Part]
    var height: CGFloat = 36
    /// Von 0 bis 1 fallen die übrigen Striche heraus.
    var fall: Double = 1

    var body: some View {
        let total = parts.reduce(0) { $0 + $1.count }
        let each = SpaceLayout.photosPerStroke(total)
        VStack(alignment: .leading, spacing: 4) {
            FallingStrokes(parts: parts, each: each, height: height, fall: fall)
            if each > 1 { Hint(T("strokes.scale", each)) }
        }
    }
}

/// Zeichnet die Strichleiste. Fallende Striche ragen kurz nach unten hinaus, ohne Platz zu beanspruchen.
private struct FallingStrokes: View, Animatable {
    let parts: [CountBar.Part]
    let each: Int
    let height: CGFloat
    var fall: Double

    var animatableData: Double {
        get { fall }
        set { fall = newValue }
    }

    var body: some View {
        let numbers = parts.map { SpaceLayout.strokes($0.count, lit: $0.lit, each: each) }
        Color.clear
            .frame(height: height)
            .overlay(alignment: .top) {
                GeometryReader { geo in
                    let places = SpaceLayout.tally(numbers.map(\.all), in: CGSize(width: geo.size.width, height: height))
                    Canvas { context, size in
                        for index in parts.indices {
                            draw(parts[index], lit: numbers[index].lit, places[index], width: size.width, context)
                        }
                    }
                    .frame(width: geo.size.width, height: fall < 1 ? height * 2.6 : height)
                }
            }
            .allowsHitTesting(false)
            // Die Texte daneben sagen dasselbe.
            .accessibilityHidden(true)
    }

    private func draw(_ part: CountBar.Part, lit: Int, _ places: [CGRect], width: CGFloat, _ context: GraphicsContext) {
        for (index, rect) in places.enumerated() {
            if index < lit {
                fill(rect, part.tone, context)
                continue
            }
            fill(rect, part.rest, context)
            guard fall < 1 else { continue }
            // Von links nach rechts, jeder Strich etwas später als sein Nachbar.
            let delay = Double(rect.minX / max(1, width)) * 0.45
            let way = min(1, max(0, (fall - delay) / 0.55))
            var falling = context
            falling.opacity = 1 - way
            fill(rect.offsetBy(dx: 0, dy: CGFloat(way * way) * height * 1.5), part.tone, falling)
        }
    }

    private func fill(_ rect: CGRect, _ color: Color, _ context: GraphicsContext) {
        context.fill(Path(roundedRect: rect, cornerRadius: 1), with: .color(color))
    }
}

/// Ein Strich im Ton eines Bereichs: verbindet die Anzahl in der Zeile mit ihrem Stück der Strichleiste.
struct StrokeKey: View {
    let rank: Int

    var body: some View {
        RoundedRectangle(cornerRadius: 1, style: .continuous).fill(LStyle.shareTone(rank))
            .frame(width: 3, height: 13)
            .accessibilityHidden(true)
    }
}
