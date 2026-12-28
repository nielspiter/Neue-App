import SwiftUI
import UIKit

/// Farben, Schrift und Knöpfe (Entwurf 25.12.2026, BAU.md): Weiß, tiefes Laborcyan #006F91 als einziger Akzent, viel Luft.
/// Alle Stil-Werte stehen nur hier.
enum Farbe {
    static func dynamisch(_ hell: UInt32, _ dunkel: UInt32) -> Color {
        Color(uiColor: UIColor { traits in farbe(traits.userInterfaceStyle == .dark ? dunkel : hell) })
    }

    private static func farbe(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }

    static let grund = dynamisch(0xFFFFFF, 0x0B0B0F)
    static let flaeche = dynamisch(0xF6F7F9, 0x16171C)
    static let tinte = dynamisch(0x17232C, 0xF2F3F5)
    static let leise = dynamisch(0x5B6673, 0x9CA3AF)
    static let linie = dynamisch(0xECEDF0, 0x2A2C33)
    /// Knopf, Verweise und Gewähltes.
    static let akzent = dynamisch(0x006F91, 0x4FB3D6)
    static let aufAkzent = dynamisch(0xFFFFFF, 0x06222D)
    /// Leeres Feld und Rand des Nebenknopfs.
    static let feld = dynamisch(0xDDE3E8, 0x33363F)
    static let loeschen = dynamisch(0xC62828, 0xFF8A80)

    // Auf Fotos, in Hell und Dunkel gleich.
    static let dunkelImFoto = dynamisch(0x081018, 0x081018)
    /// Unter den Streifen, bis die Bilder da sind.
    static let rahmen = dynamisch(0x17232C, 0x17232C)
    static let griff = dynamisch(0x3F6675, 0x3F6675)
    /// Die fünf Balken im Griff, dunkel nach hell.
    static let griffBalken: [Color] = [0x17303D, 0x3F6675, 0x7398A5, 0xA9C6D0, 0xD3E6EC].map { dynamisch($0, $0) }
}

/// Schriftstufen in SF Pro. Jede wächst mit der eingestellten Größe bis zu ihrem Höchstwert, damit auch bei der größten Schrift
/// kein Wort zerbricht und der Hauptknopf auf dem ersten Bild bleibt.
enum Schrift {
    case reiter, befund, befundKlein, winkel, abschnitt, text, textStark, neben, nebenStark, fein, feinStark, marke, wort, streifenMarke, wert, preis, knopf

    var groesse: CGFloat {
        switch self {
        case .reiter: return 34
        case .befund: return 30
        case .befundKlein: return 28
        case .winkel: return 22
        case .abschnitt, .wert: return 20
        case .text, .textStark, .knopf: return 17
        case .neben, .nebenStark, .marke, .wort: return 15
        case .fein, .feinStark: return 13
        case .streifenMarke: return 12.5
        case .preis: return 24
        }
    }

    var hoechstens: CGFloat {
        switch self {
        case .reiter, .befund, .befundKlein: return 44
        case .winkel: return 38
        case .abschnitt, .text, .textStark: return 36
        case .wert: return 38
        case .preis: return 40
        case .neben, .nebenStark, .knopf: return 30
        case .fein, .feinStark: return 28
        case .marke, .wort: return 23
        case .streifenMarke: return 15
        }
    }

    var gewicht: Font.Weight {
        switch self {
        case .reiter, .befund, .befundKlein, .winkel, .abschnitt, .textStark, .nebenStark, .marke, .streifenMarke, .knopf: return .semibold
        case .feinStark: return .medium
        case .text, .neben, .fein, .wort: return .regular
        case .wert, .preis: return .light
        }
    }

    var stil: Font.TextStyle {
        switch self {
        case .reiter: return .largeTitle
        case .befund, .befundKlein: return .title
        case .winkel: return .title2
        case .abschnitt, .wert, .preis: return .title3
        case .text, .textStark, .knopf: return .body
        case .neben, .nebenStark, .marke, .wort: return .subheadline
        case .fein, .feinStark, .streifenMarke: return .footnote
        }
    }
}

private struct SchriftStufe: ViewModifier {
    let stufe: Schrift
    @ScaledMetric private var groesse: CGFloat

    init(_ stufe: Schrift) {
        self.stufe = stufe
        _groesse = ScaledMetric(wrappedValue: stufe.groesse, relativeTo: stufe.stil)
    }

    func body(content: Content) -> some View {
        content.font(.system(size: min(groesse, stufe.hoechstens), weight: stufe.gewicht))
    }
}

extension View {
    func schrift(_ stufe: Schrift) -> some View { modifier(SchriftStufe(stufe)) }

    /// Weißer (dunkel: fast schwarzer) Grund über die ganze Fläche.
    func grund() -> some View { background(Farbe.grund.ignoresSafeArea()) }

    /// Beim Rollen läuft kein Text hinter die Uhr.
    func deckendeUhr() -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(Farbe.grund, ignoresSafeAreaEdges: .top) }
    }

    /// Beim Rollen liegt kein Foto hinter der Menüleiste, ihre Wörter stehen immer auf ruhigem Grund.
    /// Ab iOS 26 schwebt die Leiste auf eigenem Glas: Dort laufen die Fotos davor weich aus, ohne harten Schnitt.
    @ViewBuilder
    func deckendeLeiste() -> some View {
        if #available(iOS 26, *) {
            // Ohne deckenden Grund scheinen Zeilen und Fotomarken durch das Glas zwischen die Namen der Reiter.
            overlay(alignment: .bottom) {
                LinearGradient(colors: [Farbe.grund.opacity(0), Farbe.grund], startPoint: .top, endPoint: .bottom)
                    .frame(height: 24)
                    .background(alignment: .bottom) { Color.clear.frame(height: 1).background(Farbe.grund, ignoresSafeAreaEdges: .bottom) }
                    .allowsHitTesting(false)
            }
        } else {
            overlay(alignment: .bottom) { Haarlinie().background(Farbe.grund, ignoresSafeAreaEdges: .bottom) }
        }
    }

    /// Fester Fuß mit dem Hauptknopf: deckend, kein Verlauf über dem Text. Die feine Oberkante steht nur da, solange Inhalt darunter durchrollt;
    /// `ende` = Unterkante des Inhalts auf dem Bildschirm (`UnterkanteMesser`).
    func fuss<Inhalt: View>(unten: CGFloat = 8, ende: CGFloat, @ViewBuilder _ inhalt: () -> Inhalt) -> some View {
        modifier(FesterFuss(unten: unten, ende: ende, inhalt: inhalt()))
    }
}

private struct FesterFuss<Inhalt: View>: ViewModifier {
    let unten: CGFloat
    let ende: CGFloat
    let inhalt: Inhalt
    /// Oberkante des Fußes auf dem Bildschirm.
    @State private var oben: CGFloat = .infinity

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .bottom, spacing: 0) {
            inhalt
                .padding(.horizontal, 20)
                .padding(.top, 8)
                .padding(.bottom, unten)
                .frame(maxWidth: .infinity)
                .background {
                    GeometryReader { g in
                        let y = g.frame(in: .global).minY
                        Color.clear
                            .onAppear { oben = y }
                            .onChange(of: y) { _, neu in oben = neu }
                    }
                }
                .background(Farbe.grund)
                .overlay(alignment: .top) { Haarlinie().opacity(ende > oben + 1 ? 1 : 0) }
        }
    }
}

/// Hauptknopf: volle Breite, Kapsel, Akzent. 54 hoch, bei der größten Schrift 76.
struct HauptKnopf: View {
    let titel: String
    var aktiv = true
    let aktion: () -> Void
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        Button(action: aktion) {
            Text(titel)
                .schrift(.knopf)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: schrift.isAccessibilitySize ? 70 : 54)
                .foregroundStyle(Farbe.aufAkzent)
                .background(aktiv ? Farbe.akzent : Farbe.leise, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!aktiv)
    }
}

/// Zweiter Knopf: gleiche Form, nur ein feiner Rand.
struct NebenKnopf: View {
    let titel: String
    var farbe = Farbe.tinte
    let aktion: () -> Void
    @Environment(\.dynamicTypeSize) private var schrift

    var body: some View {
        Button(action: aktion) {
            Text(titel)
                .schrift(.knopf)
                .multilineTextAlignment(.center)
                .lineLimit(2)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .frame(maxWidth: .infinity, minHeight: schrift.isAccessibilitySize ? 70 : 54)
                .foregroundStyle(farbe)
                .overlay(Capsule().strokeBorder(Farbe.feld, lineWidth: 1.5))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Knopf ohne Fläche, 44 hoch, in Akzent.
struct Verweis: View {
    let titel: String
    var stark = false
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) {
            Text(titel)
                .schrift(stark ? .textStark : .text)
                .foregroundStyle(Farbe.akzent)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Haarlinie zwischen Zeilen.
struct Haarlinie: View {
    var body: some View {
        Rectangle().fill(Farbe.linie).frame(height: 1)
    }
}
