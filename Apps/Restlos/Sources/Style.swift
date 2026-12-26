import SwiftUI
import UIKit
import PhotoCore

/// Farben und Maße der App. Eine Regel: Rot liegt hinter der Kante und heißt immer „muss heute weg“. Weggeworfenes ist grau.
/// Groß und fett ist nur das fälligste Lebensmittel. Graues Brett = Fach im Kühlschrank, schwarzes Brett = Rezept oder geschafft, hohles Wort = fehlt noch.
enum Kante {
    static let grund = paar(0xFFFFFF, 0x0B0B0F)
    static let tinte = paar(0x101217, 0xF4F5F8)
    static let grau = paar(0x5C6370, 0xA0A6B3)
    static let flaeche = paar(0xF1F3F6, 0x1B1D24)
    static let linie = paar(0xE3E6EB, 0x2A2D36)
    static let brett = paar(0xC9D0DA, 0x454B58)
    static let rot = paar(0xDE1B2C, 0xD21F30)

    /// Seitenrand.
    static let rand: CGFloat = 20

    private static func paar(_ hell: UInt32, _ dunkel: UInt32) -> Color {
        let light = UIColor(Color(hex: hell)), dark = UIColor(Color(hex: dunkel))
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? dark : light })
    }

    /// Breite des roten Bereichs. Bei sehr großer Schrift schmaler, damit die Wörter Platz haben.
    static func rotBreite(gross: Bool) -> CGFloat { gross ? 64 : 109 }

    /// Nur was heute weg muss, steht auf einem breiten Brett; alles andere auf einer feinen Linie.
    static func brettDicke(tage: Int) -> CGFloat {
        tage <= 0 ? 8 : 1
    }

    /// Bildschirmbreite (die App läuft nur hochkant auf dem iPhone).
    @MainActor static var breite: CGFloat { UIScreen.main.bounds.width }

    /// Gezeichnete Breite eines Worts in der Schrift der großen Wörter.
    static func wortBreite(_ text: String, _ size: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        return ceil((text as NSString).size(withAttributes: [.font: font, .kern: -0.025 * size]).width)
    }

    /// Größe, bei der auch das längste Einzelwort in `platz` passt. So bricht nie ein Wort mittendrin um.
    static func passend(_ text: String, _ size: CGFloat, platz: CGFloat) -> CGFloat {
        let laengstes = text.split(whereSeparator: { $0 == " " || $0 == "\n" }).map { wortBreite(String($0), size) }.max() ?? 0
        guard laengstes > platz, laengstes > 0, platz > 0 else { return size }
        return floor(size * platz / laengstes)
    }

    /// So weit ragt das kippende Wort über die Kante: höchstens `hoechstens`, bei kurzen Wörtern knapp die Hälfte.
    static func ueberstand(wortBreite: CGFloat, hoechstens: CGFloat) -> CGFloat {
        min(hoechstens, wortBreite * 0.45)
    }

    /// Teilt an Leerzeichen in Zeilen, die in `platz` passen; so ist vor dem Zeichnen klar, was am Zeilenende steht.
    static func umbruch(_ text: String, _ size: CGFloat, platz: CGFloat) -> String {
        text.split(separator: " ").map(String.init).reduce(into: [String]()) { zeilen, wort in
            if let letzte = zeilen.last, wortBreite(letzte + " " + wort, size) <= platz {
                zeilen[zeilen.count - 1] = letzte + " " + wort
            } else {
                zeilen.append(wort)
            }
        }
        .joined(separator: "\n")
    }

    /// Breite des letzten Buchstabens der breitesten Zeile: So trifft das Rot zwischen zwei Buchstaben statt mitten in einen.
    static func letzterBuchstabe(_ text: String, _ size: CGFloat) -> CGFloat {
        let zeilen = text.components(separatedBy: "\n")
        guard let breiteste = zeilen.max(by: { wortBreite($0, size) < wortBreite($1, size) }), breiteste.count > 1 else { return 0 }
        return wortBreite(breiteste, size) - wortBreite(String(breiteste.dropLast()), size)
    }

    /// Zutat allein auf ihrer Seite: Größe und Abstand zur Kante. Jeder Tag rückt das Wort 9 Punkte weiter weg.
    /// Passt es nicht, wird erst die Schrift kleiner (bis 60), dann der Abstand, zuletzt noch einmal die Schrift.
    static func einzeln(breiteBei92 w: CGFloat, tage: Int, platz: CGFloat) -> (groesse: CGFloat, abstand: CGFloat) {
        let abstand = 14 + 9 * CGFloat(min(max(tage, 0), 14))
        guard w > 0, w > platz - abstand else { return (92, abstand) }
        let mitAbstand = 92 * (platz - abstand) / w
        if mitAbstand >= 60 { return (mitAbstand, abstand) }
        let groesse = min(60, 92 * (platz - 14) / w)
        return (groesse, min(abstand, max(14, platz - w * groesse / 92)))
    }

    /// Mehrere kurze Wörter je Brett: füllt Zeilen mit „Salz, Pfeffer, Öl“, bis `platz` voll ist.
    static func zeilen(_ namen: [String], groesse: CGFloat, platz: CGFloat) -> [String] {
        namen.reduce(into: [String]()) { zeilen, name in
            if let letzte = zeilen.last, wortBreite("\(letzte), \(name)", groesse) <= platz {
                zeilen[zeilen.count - 1] = "\(letzte), \(name)"
            } else {
                zeilen.append(name)
            }
        }
    }

    /// Schriftgröße des Weggeworfenen in der Bilanz: das Wertvollste zuerst und am größten, nie so groß wie die Zahl darüber.
    static func bilanzGroesse(platz: Int) -> CGFloat {
        switch platz {
        case 0: return 32
        case 1: return 26
        default: return 21
        }
    }

    /// Breite des grauen Felds in der Bilanz: Anteil des Weggeworfenen, höchstens 40 Prozent, ohne Verlust kein Feld.
    static func bilanzRot(gegessen: Int, weggeworfen: Int, breite: CGFloat) -> CGFloat {
        guard weggeworfen > 0 else { return 0 }
        let anteil = CGFloat(weggeworfen) / CGFloat(gegessen + weggeworfen)
        return min(max(breite * anteil, 44), breite * 0.4)
    }

    /// Hält Zahl und Wort zusammen („4 Minuten“, „200 g“), damit die Zeile nicht dazwischen umbricht.
    static func gebunden(_ text: String) -> String {
        text.replacingOccurrences(of: "([0-9½¼¾]) (?=\\p{L})", with: "$1\u{00A0}", options: .regularExpression)
    }

    /// Offener Teil des Fortschrittsbretts: so breit wie der Anteil der offenen Schritte, wird mit jedem Schritt kürzer.
    static func kochRot(offen: Int, alle: Int, breite: CGFloat = 109) -> CGFloat {
        guard alle > 0 else { return 0 }
        return breite * CGFloat(max(offen, 0)) / CGFloat(alle)
    }
}

/// Großes Wort, halbfett und eng gesetzt, wächst mit der Schriftgröße des iPhones.
private struct Wortschrift: ViewModifier {
    @ScaledMetric private var size: CGFloat
    private let weight: Font.Weight

    init(size: CGFloat, weight: Font.Weight, relativeTo style: Font.TextStyle) {
        _size = ScaledMetric(wrappedValue: size, relativeTo: style)
        self.weight = weight
    }

    func body(content: Content) -> some View {
        content.font(.system(size: size, weight: weight)).tracking(-0.025 * size)
    }
}

extension View {
    func wort(_ size: CGFloat, weight: Font.Weight = .semibold, relativeTo style: Font.TextStyle = .title2) -> some View {
        modifier(Wortschrift(size: size, weight: weight, relativeTo: style))
    }

    /// Fester Grund der App; unter der Uhr läuft nie Inhalt durch.
    func seite() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Kante.grund, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false).accessibilityHidden(true)
        }
        .foregroundStyle(Kante.tinte)
        .background(Kante.grund.ignoresSafeArea())
    }

    /// Darüber zerbrechen Wörter; die Stufe ist schon gut doppelt so groß wie die normale Schrift.
    func schriftgrenze() -> some View { dynamicTypeSize(...DynamicTypeSize.accessibility3) }
}

/// Überschrift einer Seite.
struct Titel: View {
    let text: String
    var size: CGFloat = 32

    var body: some View {
        Text(text).wort(size, relativeTo: .largeTitle)
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Große Knöpfe: schwarz für die eine Hauptsache, hellgrau für alles daneben. Nie rot.
struct KantenKnopf: ButtonStyle {
    var hell = false
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(.headline, weight: .semibold))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.7)
            .foregroundStyle(hell || !isEnabled ? Kante.tinte : Kante.grund)
            .opacity(isEnabled ? 1 : 0.65)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 72 : 56)
            .background(hell || !isEnabled ? Kante.flaeche : Kante.tinte, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Hauptknopf zum Kochen: nennt das Rezept, darunter, was beim Tippen geschieht.
struct KochKnopf: View {
    let rezept: String
    let zusatz: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 1) {
                Text(rezept)
                Text(zusatz).font(.footnote)
            }
            .frame(minHeight: 48)
        }
        .buttonStyle(KantenKnopf())
    }
}

/// Runder Knopf mit einem Zeichen, 44 mal 44.
struct RunderKnopf: View {
    let symbol: String
    let label: String
    var aufRot = false
    let action: () -> Void

    var body: some View {
        Button {
            Haptics.tap()
            action()
        } label: {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(aufRot ? Color(hex: 0x101217) : Kante.tinte)
                .frame(width: 44, height: 44)
                .background(aufRot ? Color.white : Kante.flaeche, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Feine Trennlinie zwischen schlichten Zeilen.
struct Linie: View {
    var body: some View { Kante.linie.frame(height: 1).accessibilityHidden(true) }
}

extension View {
    /// Der Text läuft weich unter die feste Leiste, statt mitten in der Zeile abzubrechen.
    /// Die untersten zwei Fünftel sind ganz gedeckt: Direkt über dem Knopf stehen keine Buchstabenreste.
    func weicherRand(_ an: Bool, hoehe: CGFloat = 28) -> some View {
        overlay(alignment: .top) {
            if an {
                LinearGradient(colors: [Kante.grund.opacity(0), Kante.grund], startPoint: .top, endPoint: UnitPoint(x: 0.5, y: 0.6))
                    .frame(height: hoehe).offset(y: -hoehe).allowsHitTesting(false).accessibilityHidden(true)
            }
        }
    }
}
