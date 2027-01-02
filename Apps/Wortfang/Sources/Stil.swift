import SwiftUI
import UIKit
import PhotoCore

/// Zentrales Aussehen von Pictolex nach dem Meisterentwurf vom 25.12.2026: weiße Seite, randlose Fotos, schwarze Bedienung.
/// Rot heißt in der ganzen App nur eines: Dieses Wort fehlt heute. Alle Ansichten nehmen Farben, Maße und Schriften von hier.
enum Stil {
    // MARK: Farben (hell / dunkel). Schriftfarben auf der Seite mindestens 4,5:1.

    /// Grund jeder Seite.
    static let papier = dyn(0xFFFFFF, 0x0B0B0F)
    /// Haupttext, Haupttaste, erledigte Felder.
    static let tinte = dyn(0x111318, 0xF2F3F5)
    /// Nebentext.
    static let leise = dyn(0x666D7A, 0xA0A6B2)
    /// Feine Trennlinie.
    static let linie = dyn(0xE6E8EC, 0x26282F)
    /// Rand von Antworten und Auswahl.
    static let rahmen = dyn(0xC9CED7, 0x3A3D46)
    /// Ruhige Fläche: runde Knöpfe, zweite Taste, Kamera.
    static let flaeche = dyn(0xF1F2F5, 0x1D1F26)
    /// Noch offene Felder im Zähler.
    static let offen = dyn(0xD5D9E0, 0x33363F)
    /// Fläche einer Antwort (hebt sich im Dunkeln vom Grund ab).
    static let antwort = dyn(0xFFFFFF, 0x1D1F26)
    /// „Fehlt heute“: leeres Schild, Punkt, Feld im Zähler.
    static let fehlt = dyn(0xD52B23, 0xE5443A)
    /// Dasselbe Rot als Schrift.
    static let fehltText = dyn(0xC2261F, 0xFF7A70)
    static let richtig = dyn(0x13804B, 0x4CC38A)
    static let aufTinte = dyn(0xFFFFFF, 0x0B0B0F)
    /// Schrift auf gesperrten Tasten: noch gut lesbar.
    static let gesperrt = dyn(0x5B6370, 0xA8AFBA)
    /// Fläche hinter Fotos, solange sie fehlen.
    static let fotoGrund = dyn(0xE4E7EB, 0x2A2C33)
    /// Wortschilder liegen auf Fotos und bleiben deshalb auch im Dunkeln weiß mit dunkler Schrift.
    static let schildSchrift = Color(red: 0x11 / 255, green: 0x13 / 255, blue: 0x18 / 255)
    static let schildHaken = Color(red: 0x13 / 255, green: 0x80 / 255, blue: 0x4B / 255)

    // MARK: Maße

    static let rand: CGFloat = 20
    static let abstand: CGFloat = 12
    /// Ecken kleiner Fotos.
    static let radiusFoto: CGFloat = 14
    /// Ecken von Antworten und Feldern.
    static let radius: CGFloat = 12
    static let haar: CGFloat = 1
    static let taste: CGFloat = 56

    /// Farbe für hell und dunkel aus zwei Hex-Werten.
    static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }
}

// MARK: - Schriften

/// Schrift-Rollen (SF Pro, wachsen mit der Textgröße): Kopf 32 · Titel 24 · Zwischen 20 · Text 17 · Notiz 15 · Klein 13.
enum SchriftRolle {
    /// Satz der Seite, z. B. „8 Wörter fehlen heute.“
    case kopf
    /// Frage oder Lernwort.
    case titel
    /// Kleiner Zwischentitel, z. B. „6 Tage in Folge“.
    case zwischen
    case text
    case textStark
    case notiz
    case notizStark
    case klein
    case kleinStark
}

private struct RollenSchrift: ViewModifier {
    let rolle: SchriftRolle
    @ScaledMetric(relativeTo: .title) private var kopf: CGFloat = 32
    @ScaledMetric(relativeTo: .title2) private var titel: CGFloat = 24
    @ScaledMetric(relativeTo: .title3) private var zwischen: CGFloat = 20

    func body(content: Content) -> some View { content.font(schrift) }

    private var schrift: Font {
        switch rolle {
        // Titel wachsen gebremst: Sie sind schon groß, und lange Wörter sollen nicht zerbrechen.
        case .kopf: return .system(size: min(kopf, 42), weight: .semibold).leading(.tight)
        case .titel: return .system(size: min(titel, 36), weight: .semibold).leading(.tight)
        case .zwischen: return .system(size: min(zwischen, 34), weight: .semibold)
        case .text: return .body
        case .textStark: return .body.weight(.semibold)
        case .notiz: return .subheadline
        case .notizStark: return .subheadline.weight(.semibold)
        case .klein: return .footnote
        case .kleinStark: return .footnote.weight(.semibold)
        }
    }
}

extension View {
    func schrift(_ rolle: SchriftRolle) -> some View { modifier(RollenSchrift(rolle: rolle)) }

    /// Hintergrund jeder Seite.
    func wortGrund() -> some View { background(Stil.papier.ignoresSafeArea()) }

    /// Beim Rollen läuft der Inhalt nicht unter Uhr und Akku durch.
    func unterUhr(_ farbe: Color = Stil.papier) -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(farbe, ignoresSafeAreaEdges: .top).allowsHitTesting(false)
        }
    }
}

extension View {
    /// Hauptknopf, der bei größter Schrift fest über Leiste oder Tastatur steht. Der Inhalt läuft darüber weich aus, statt hart abgeschnitten zu sein.
    func festerFuss(unten: CGFloat = 12) -> some View {
        padding(.horizontal, Stil.rand)
            .padding(.top, 10)
            .padding(.bottom, unten)
            .frame(maxWidth: .infinity)
            .background(Stil.papier.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) {
                LinearGradient(colors: [Stil.papier.opacity(0), Stil.papier], startPoint: .top, endPoint: .bottom)
                    .frame(height: 24)
                    .offset(y: -24)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

extension String {
    /// Druckfähiger Apostroph („l’uovo“); in den Daten steht der einfache.
    var gesetzt: String { replacingOccurrences(of: "'", with: "’") }
}

// MARK: - Bausteine

/// Feine Linie über die ganze Breite.
struct Haarlinie: View {
    var body: some View { Rectangle().fill(Stil.linie).frame(height: Stil.haar) }
}

/// Runder Knopf 44 × 44 mit grauem Grund; auf Fotos weiß.
struct RundKnopf: View {
    let symbol: String
    let ansage: String
    var aufFoto = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(aufFoto ? Stil.schildSchrift : Stil.tinte)
                .frame(width: 44, height: 44)
                .background(Circle().fill(aufFoto ? Color.white : Stil.flaeche))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(ansage)
    }
}

/// Lautsprecher neben einem Wort.
struct TonKnopf: View {
    let text: String
    let sprache: String

    var body: some View {
        RundKnopf(symbol: "speaker.wave.2", ansage: T("word.speak.a11y", text.gesetzt)) {
            Aussprache.shared.sprich(text, sprache: sprache)
        }
    }
}

// MARK: - Tasten

/// Haupttaste: schwarze Pille (dunkel: weiß), 56 hoch.
struct WortTaste: ButtonStyle {
    var aktiv = true

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            // Noch größer bräche ein kurzer Knopf in zwei Zeilen um.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(aktiv ? Stil.aufTinte : Stil.gesperrt)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: Stil.taste)
            .background(Capsule(style: .continuous).fill(aktiv ? Stil.tinte : Stil.flaeche))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Zweite Taste: graue Pille.
struct WortRandTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            // Noch größer bräche ein kurzer Knopf in zwei Zeilen um.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(Stil.tinte)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Capsule(style: .continuous).fill(Stil.flaeche))
            .opacity(configuration.isPressed ? 0.85 : 1)
    }
}

/// Freiwillige Taste („Noch eine Runde“): Umriss statt voller Fläche. Drängt nicht und sieht doch nicht gesperrt aus.
struct WortUmrissTaste: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .foregroundStyle(Stil.tinte)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 50)
            .background(Capsule(style: .continuous).fill(Stil.papier))
            .overlay(Capsule(style: .continuous).strokeBorder(Stil.tinte, lineWidth: 1.5))
            .contentShape(Capsule(style: .continuous))
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Leise Text-Taste, z. B. „Weiß ich nicht“.
struct WortLinkTaste: ButtonStyle {
    var rolle: SchriftRolle = .notizStark

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .schrift(rolle)
            .foregroundStyle(Stil.tinte)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Reiter als Text: gewählt schwarz und halbfett, sonst grau.
struct TextReiter: View {
    let reiter: [(id: String, titel: String)]
    @Binding var wahl: String

    var body: some View {
        // Auch bei größter Schrift eine Zeile, die sich schieben lässt: Untereinander füllten die Reiter die halbe Seite.
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 20) { knoepfe }.padding(.horizontal, Stil.rand)
        }
        .padding(.horizontal, -Stil.rand)
        .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    private var knoepfe: some View {
        ForEach(reiter, id: \.id) { eintrag in
            let aktiv = eintrag.id == wahl
            Button {
                if !aktiv { Haptics.tick() }
                wahl = eintrag.id
            } label: {
                Text(eintrag.titel)
                    .schrift(aktiv ? .notizStark : .notiz)
                    .foregroundStyle(aktiv ? Stil.tinte : Stil.leise)
                    .frame(minHeight: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityAddTraits(aktiv ? .isSelected : [])
        }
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
