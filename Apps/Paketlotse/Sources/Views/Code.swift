import SwiftUI
import CoreText
import UIKit

/// Der Code zum Vorzeigen, auf die sichtbaren Kanten der Zeichen gerechnet: Er füllt die Zeile genau aus.
/// Gemessen wird an den Umrissen der echten Schrift, nicht an ihren Kästchen.
struct CodeSatz {
    /// Ein Zeichen mit seinem Umriss, Grundlinie bei null, nach unten positiv.
    struct Zeichen {
        var form: Path
        var kante: CGRect
        /// So weit nach rechts gerückt.
        var x: CGFloat
        var links: CGFloat { x + kante.minX }
        var rechts: CGFloat { x + kante.maxX }
        var mitte: CGFloat { x + kante.midX }
    }

    static let zwischenraum: CGFloat = 20
    static let hoechstens: CGFloat = 160
    /// Kleiner als das: feste Größe mit Umbruch.
    static let mindestens: CGFloat = 40

    let zeilen: [[Zeichen]]
    let groesse: CGFloat
    let staerke: UIFont.Weight
    /// Höhe eines Großbuchstabens, so hoch ist eine Zeile.
    let versal: CGFloat

    var links: CGFloat { zeilen.flatMap { $0 }.map(\.links).min() ?? 0 }
    var rechts: CGFloat { zeilen.flatMap { $0 }.map(\.rechts).max() ?? 0 }
    var tinte: CGFloat { rechts - links }
    var hoehe: CGFloat { versal * CGFloat(zeilen.count) + Self.zwischenraum * CGFloat(max(0, zeilen.count - 1)) }

    /// `nil`: Der Code ist zu lang für eine Zeile, oder ein Zeichen hat keinen Umriss (Bildzeichen).
    static func make(_ code: String, breite: CGFloat, zweizeilig: Bool) -> CodeSatz? {
        let schluessel = "\(code)|\(breite)|\(zweizeilig)"
        if let fertig = speicher[schluessel] { return fertig }
        let satz = rechne(code, breite: breite, zweizeilig: zweizeilig)
        if speicher.count > 60 { speicher.removeAll() }
        speicher[schluessel] = .some(satz)
        return satz
    }

    nonisolated(unsafe) private static var speicher: [String: CodeSatz?] = [:]

    private static func rechne(_ code: String, breite: CGFloat, zweizeilig: Bool) -> CodeSatz? {
        let zeichen = code.filter { !$0.isWhitespace }
        guard !zeichen.isEmpty, breite > 0 else { return nil }
        if zweizeilig {
            let zeilen = [String(zeichen.prefix(3)), String(zeichen.dropFirst(3))]
            return passend(breite, bis: 260) { zwei(zeilen, $0) }
        }
        // Ab 110 trägt die normale Stärke, darunter die mittlere.
        guard let normal = passend(breite, bis: hoechstens, { eine(code, $0, .regular) }) else { return nil }
        if normal.groesse >= 110 { return normal }
        guard let mittel = passend(breite, bis: 110, { eine(code, $0, .medium) }), mittel.groesse >= mindestens else { return nil }
        return mittel
    }

    /// Die Größe, bei der die Tinte genau so breit ist wie die Zeile. Die Schrift ändert mit der Größe leicht ihre Form, darum in Schritten.
    private static func passend(_ breite: CGFloat, bis grenze: CGFloat, _ satz: (CGFloat) -> CodeSatz?) -> CodeSatz? {
        var groesse: CGFloat = 100
        var ergebnis: CodeSatz?
        for _ in 0..<8 {
            guard let s = satz(groesse), s.tinte > 0 else { return nil }
            ergebnis = s
            let neu = min(grenze, groesse * breite / s.tinte)
            if abs(neu - groesse) < 0.02 { break }
            groesse = neu
        }
        return ergebnis
    }

    private static func umriss(_ zeichen: Character, _ font: UIFont) -> (form: Path, vorschub: CGFloat)? {
        var zeichenfolge = Array(String(zeichen).utf16)
        var glyphen = [CGGlyph](repeating: 0, count: zeichenfolge.count)
        var schrift = font as CTFont
        if !CTFontGetGlyphsForCharacters(schrift, &zeichenfolge, &glyphen, zeichenfolge.count) {
            let text = String(zeichen) as CFString
            schrift = CTFontCreateForString(schrift, text, CFRangeMake(0, CFStringGetLength(text)))
            guard CTFontGetGlyphsForCharacters(schrift, &zeichenfolge, &glyphen, zeichenfolge.count) else { return nil }
        }
        guard let glyph = glyphen.first, glyph != 0, let pfad = CTFontCreatePathForGlyph(schrift, glyph, nil), !pfad.isEmpty else { return nil }
        var vorschub = CGSize.zero
        var einer = glyph
        CTFontGetAdvancesForGlyphs(schrift, .horizontal, &einer, &vorschub, 1)
        // Schriften rechnen nach oben, der Bildschirm nach unten.
        return (Path(pfad).applying(CGAffineTransform(scaleX: 1, y: -1)), vorschub.width)
    }

    /// Eine Zeile: Laufweite −3 %, Lücke zwischen Gruppen ein Viertel der Größe.
    private static func eine(_ code: String, _ groesse: CGFloat, _ staerke: UIFont.Weight) -> CodeSatz? {
        let font = UIFont.systemFont(ofSize: groesse, weight: staerke)
        var x: CGFloat = 0
        var zeile: [Zeichen] = []
        for z in code {
            if z.isWhitespace {
                x += 0.25 * groesse
                continue
            }
            guard let u = umriss(z, font) else { return nil }
            zeile.append(Zeichen(form: u.form, kante: u.form.boundingRect, x: x))
            x += u.vorschub - 0.03 * groesse
        }
        return CodeSatz(zeilen: [zeile], groesse: groesse, staerke: staerke, versal: font.capHeight)
    }

    /// Zwei Zeilen zu drei Ziffern: gleich breite Zellen, jede Ziffer mittig darin.
    private static func zwei(_ zeilen: [String], _ groesse: CGFloat) -> CodeSatz? {
        let font = UIFont.systemFont(ofSize: groesse, weight: .regular)
        let gleich = UIFont.monospacedDigitSystemFont(ofSize: groesse, weight: .regular)
        let zelle = ("0" as NSString).size(withAttributes: [.font: gleich, .kern: 0]).width
        var fertig: [[Zeichen]] = []
        for zeile in zeilen {
            var neu: [Zeichen] = []
            for (i, z) in zeile.enumerated() {
                guard let u = umriss(z, font) else { return nil }
                let kante = u.form.boundingRect
                neu.append(Zeichen(form: u.form, kante: kante, x: (CGFloat(i) + 0.5) * zelle - kante.midX))
            }
            fertig.append(neu)
        }
        guard fertig.count == 2, let a = fertig[0].indices.last, let b = fertig[1].indices.last else { return nil }
        ruecke(&fertig, a: 0, b: 0) { $0.links }
        ruecke(&fertig, a: a, b: b) { $0.rechts }
        return CodeSatz(zeilen: fertig, groesse: groesse, staerke: .regular, versal: font.capHeight)
    }

    /// Stehen die äußeren Kanten zweier Ziffern mehr als vier auseinander, rücken beide je zur Hälfte zusammen, bis es genau vier sind.
    private static func ruecke(_ zeilen: inout [[Zeichen]], a: Int, b: Int, _ kante: (Zeichen) -> CGFloat) {
        let unterschied = kante(zeilen[0][a]) - kante(zeilen[1][b])
        let weg = (abs(unterschied) - 4) / 2
        guard weg > 0 else { return }
        zeilen[0][a].x -= unterschied > 0 ? weg : -weg
        zeilen[1][b].x += unterschied > 0 ? weg : -weg
    }

    /// Umriss einer Zeile im Rahmen: links bündig auf der Tinte, unten auf der Grundlinie.
    func pfad(_ i: Int) -> Path {
        var p = Path()
        let anfang = links
        for z in zeilen[i] { p.addPath(z.form.offsetBy(dx: z.x - anfang, dy: versal)) }
        return p
    }

    // MARK: Sehr lange Codes

    /// Umbruch nur hinter Bindestrich oder Leerzeichen; der Bindestrich bleibt am Zeilenende und zeigt, dass es weitergeht.
    static func mitTrennstellen(_ code: String) -> String { code.replacingOccurrences(of: "-", with: "-\u{200B}") }

    /// 40, und erst wenn das mehr als drei Zeilen braucht, kleiner bis 28.
    static func langeGroesse(_ code: String, breite: CGFloat) -> CGFloat {
        let text = mitTrennstellen(code) as NSString
        for groesse in stride(from: CGFloat(40), through: 28, by: -2) {
            let font = UIFont.systemFont(ofSize: groesse, weight: .medium)
            let hoehe = text.boundingRect(with: CGSize(width: breite, height: 10_000), options: [.usesLineFragmentOrigin],
                                          attributes: [.font: font, .kern: -0.02 * groesse], context: nil).height
            if hoehe / font.lineHeight < 3.5 { return groesse }
        }
        return 28
    }
}

/// Der Code zum Vorzeigen. VoiceOver, Kopieren und Braille bekommen immer dieselbe Zeichenfolge ohne Umbruch, nie einzelne Zeilen.
struct GrosserCode: View {
    let code: String
    var zweizeilig = false
    /// Abgeholt: Die Zeilen gleiten kurz nacheinander weg.
    var weg = false
    @Environment(\.accessibilityReduceMotion) private var ruhig

    var body: some View {
        let breite = Mass.textBreite
        if let satz = CodeSatz.make(code, breite: breite, zweizeilig: zweizeilig) {
            VStack(alignment: .leading, spacing: CodeSatz.zwischenraum) {
                ForEach(satz.zeilen.indices, id: \.self) { i in
                    satz.pfad(i).fill(Palette.text).frame(width: breite, height: satz.versal)
                        .offset(x: weg && !ruhig ? -40 : 0)
                        .opacity(weg ? 0 : 1)
                        .animation(.easeInOut(duration: ruhig ? 0.2 : 0.25).delay(ruhig ? 0 : 0.05 * Double(i)), value: weg)
                }
            }
        } else {
            let groesse = CodeSatz.langeGroesse(code, breite: breite), font = UIFont.systemFont(ofSize: groesse, weight: .medium)
            let luft = max(0, 1.2 * groesse - font.lineHeight)
            Text(CodeSatz.mitTrennstellen(code)).font(.system(size: groesse, weight: .medium)).tracking(-0.02 * groesse)
                .lineSpacing(luft).padding(.vertical, luft / 2)
                .foregroundStyle(Palette.text)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
                .opacity(weg ? 0 : 1)
                .animation(.easeInOut(duration: 0.2), value: weg)
        }
    }

    /// Höhe, die der Code braucht: Danach richtet sich, ob zwei Zeilen über die Leiste passen.
    static func hoehe(_ code: String, breite: CGFloat, zweizeilig: Bool) -> CGFloat {
        CodeSatz.make(code, breite: breite, zweizeilig: zweizeilig)?.hoehe ?? 1.2 * CodeSatz.mindestens * 3
    }
}

/// Kleiner Code in Listen. Bei sehr großer Schrift so groß, wie seine Länge es zulässt.
struct CodeText: View {
    let code: String
    @Environment(\.dynamicTypeSize) private var stufe

    var body: some View {
        // Zwischen den Gruppen etwas mehr Luft: Aus einem Meter sollen zwei zu sehen sein.
        let luecke = code.replacingOccurrences(of: " ", with: "\u{2004}")
        if stufe.isAccessibilitySize {
            let groesse = min(66, 1.55 * Mass.textBreite / CGFloat(max(1, code.count)))
            Text(luecke).font(.system(size: groesse, weight: .semibold)).tracking(-1.3).foregroundStyle(Palette.text)
        } else {
            Text(luecke).schrift(.code).foregroundStyle(Palette.text)
        }
    }
}
