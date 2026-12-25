import SwiftUI
import UIKit

/// Grundstil „Stufenlicht/Peillinie“ v2.1 (Projektstandard 14.12. 23:25; Claude + Astra, entwuerfe/bewertung.md): Weiß,
/// tiefes Laborcyan #006F91 als einziger Akzent (Hauptknopf, Markierungen, gewählte Stufe), Gelb nur im App-Symbol. Feine Linien, Radius 20.
/// Alle Stil-Werte stehen nur hier, damit ein späterer Wechsel (Astra-Abstimmung, neuer Name) leicht ist.
enum Farbe {
    static func dynamisch(_ hell: UInt32, _ dunkel: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dunkel : hell
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    static let grund = dynamisch(0xFFFFFF, 0x0B0B0F)
    static let flaeche = dynamisch(0xF7F9FA, 0x16171C)
    static let tinte = dynamisch(0x17232C, 0xF2F3F5)
    static let leise = dynamisch(0x5B6673, 0x9CA3AF)
    static let linie = dynamisch(0xECEDF0, 0x2A2C33)
    static let cyan = dynamisch(0x006F91, 0x4FB3D6)
    static let magenta = dynamisch(0x17232C, 0xF2F3F5)
    static let gelb = dynamisch(0xFFC700, 0xFFC700)
    /// Punkt „bitte ansehen“ in der Serie.
    static let hinweis = dynamisch(0xE0A100, 0xE0A100)
    /// Hauptknopf: tiefes Laborcyan (Astra „Peillinie“), weiße Schrift.
    static let knopf = dynamisch(0x006F91, 0x4FB3D6)
    static let aufKnopf = dynamisch(0xFFFFFF, 0x06222D)
    /// Helle Cyan-Tönung hinter gewählten Dingen.
    static let ton = dynamisch(0xE8F5F9, 0x10303D)
    /// Schrift auf Cyan.
    static let aufCyan = Color.white

    /// Markierungsfarbe je Befund (gleiche Farbe in Bild und Liste, Zweitprüfer Runde 1).
    static func marke(_ art: BefundArt) -> Color {
        switch art {
        case .horizont: return cyan
        case .dunkel, .hell, .gesichtImSchatten: return tinte
        case .zuBlau, .zuWarm: return leise
        case .unscharf: return leise
        }
    }
}

/// Schriftstufen nach Projektstandard: SF Pro, Titel semibold, große Werte leicht und gerundet, keine Versalien. Alle wachsen mit der Schriftgröße.
enum Schrift {
    static let titel = Font.system(.largeTitle, design: .default, weight: .semibold)
    static let kopf = Font.system(.title3, design: .default, weight: .semibold)
    static let wert = Font.system(.title3, design: .rounded, weight: .light)
    static let etikett = Font.system(.subheadline, design: .default, weight: .regular)
    static let gross = Font.system(size: 44, weight: .light, design: .rounded)
    static let text = Font.body
    static let klein = Font.subheadline
}

extension View {
    /// Weißer Grund über die ganze Fläche (Name aus v1 beibehalten).
    func laborGrund() -> some View {
        background(Farbe.grund.ignoresSafeArea())
    }

    /// Beim Rollen läuft kein Text hinter die Uhr.
    func deckendeUhr() -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(Farbe.grund, ignoresSafeAreaEdges: .top) }
    }

    /// Fester Hauptknopf unter der Seite. Der Inhalt läuft darüber weich aus.
    func fuss<Inhalt: View>(zeigen: Bool = true, @ViewBuilder _ inhalt: () -> Inhalt) -> some View {
        let fest = inhalt()
        return safeAreaInset(edge: .bottom, spacing: 0) {
            if zeigen {
                fest
                    .padding(.horizontal, 18)
                    .padding(.vertical, 10)
                    .frame(maxWidth: .infinity)
                    .background(Farbe.grund)
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Farbe.grund.opacity(0), Farbe.grund], startPoint: .top, endPoint: .bottom)
                            .frame(height: 24).offset(y: -24).allowsHitTesting(false)
                    }
            }
        }
    }

    /// Kleine Beschriftung in Grau, normale Schreibweise (v1: Versalien, nach Projektstandard verboten).
    func etikett(_ farbe: Color = Farbe.leise) -> some View {
        font(Schrift.etikett).foregroundStyle(farbe)
    }
}

/// Haupt-Knopf: volle Breite, Pillenform, Laborcyan.
struct HauptKnopf: View {
    let titel: String
    var aktiv = true
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) {
            Text(titel)
                .font(.headline)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 16)
                .padding(.vertical, 6)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1) // fest über der Leiste: höchstens ein Viertel der Seite
                .frame(maxWidth: .infinity, minHeight: 54)
                .foregroundStyle(Farbe.aufKnopf)
                .background(aktiv ? Farbe.knopf : Farbe.leise, in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(!aktiv)
    }
}

/// Zweiter Knopf: feiner Rahmen, Pillenform.
struct NebenKnopf: View {
    let titel: String
    let aktion: () -> Void

    var body: some View {
        Button(action: aktion) {
            Text(titel)
                .font(.headline)
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .frame(maxWidth: .infinity, minHeight: 54)
                .foregroundStyle(Farbe.tinte)
                .overlay(Capsule().stroke(Farbe.linie, lineWidth: 1.5))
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
