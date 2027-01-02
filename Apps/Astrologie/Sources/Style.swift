import SwiftUI
import PhotoCore

/// Farben, Schrift und Knöpfe (Entwurf „Der Winkel“, 25.12.2026). Weißer Grund, der Himmel als dunkelblaue Fläche.
/// Orange gehört allein der Geburt: Wo es auftaucht, ist eine Stelle aus dem Geburtshoroskop gemeint.
enum Ink {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { traits in
            UIColor(Color(hex: traits.userInterfaceStyle == .dark ? dark : light))
        })
    }

    /// Hintergrund aller Bildschirme.
    static let sheet = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Weiche Fläche darauf: Felder, runde Knöpfe, Hinweise.
    static let card = dynamic(0xF1F3F9, 0x1A1C24)
    static let ink = dynamic(0x111318, 0xF2F3F5)
    static let mute = dynamic(0x5B6275, 0xA3A9B8)
    static let line = dynamic(0xE4E8F0, 0x26282F)
    /// Akzent für Knöpfe und Zeichen.
    static let midnight = dynamic(0x1B2350, 0x9DAEFF)
    static let onMidnight = dynamic(0xFFFFFF, 0x0B0B0F)

    /// Himmel über dem Horizont, darunter die blasse Hälfte, dazwischen die Horizontlinie.
    static let sky = dynamic(0x1B2350, 0x232F75)
    static let below = dynamic(0xD9E0F2, 0x1D2342)
    static let horizon = dynamic(0x9CA8CC, 0x56608F)
    /// Auf dem Himmel: Schrift und Linien; leise.
    static let onSky = Color.white
    static let skyMute = dynamic(0xCBD3F3, 0xD2D9F6)

    /// Winkel zwischen zwei Planeten im Geburtsrad, auf dunkler und heller Hälfte zu sehen. Nicht orange: Das ist die Geburt.
    static let link = dynamic(0x7C88BE, 0x8F9BDA)

    /// Geburt: als Punkt und Linie, als Schrift (dunkler, damit sie lesbar bleibt).
    static let birth = Color(hex: 0xF47B2B)
    static let birthText = dynamic(0xB84B08, 0xFF9A57)

    /// Gesperrter Knopf: gut lesbar, aber deutlich nicht aktiv.
    static let disabledFill = dynamic(0xE3E6EE, 0x24262E)
    static let disabledText = dynamic(0x5B6275, 0xA6ACBA)
    /// Löschen. Das Rot von iOS hat als kleine Schrift auf Weiß nur 3,6 : 1.
    static let danger = dynamic(0xC4161C, 0xFF6961)
    static let radius: CGFloat = 20
    /// Seitenrand.
    static let gutter: CGFloat = 20
}

/// Schriften wachsen mit der Schriftgröße des iPhones mit (gerechnet beim Zeichnen; `RootView` zeichnet nach einer Änderung neu).
enum InkFont {
    static func scaled(_ size: CGFloat) -> CGFloat {
        let style: UIFont.TextStyle = size >= 24 ? .title1 : (size >= 18 ? .title3 : (size >= 15 ? .body : .footnote))
        return min(UIFontMetrics(forTextStyle: style).scaledValue(for: size), size * limit(size))
    }
    /// Titel sind schon groß und wachsen weniger, sonst bricht iOS lange Wörter mitten im Wort um.
    static func limit(_ size: CGFloat) -> CGFloat { size >= 28 ? 1.2 : (size >= 18 ? 1.4 : 1.65) }
    /// Dieselbe Grenze für Listen und Formulare in Systemschrift.
    static let largest = DynamicTypeSize.accessibility2
    static func title(_ size: CGFloat = 34) -> Font { .system(size: scaled(size), weight: .semibold) }
    static func text(_ size: CGFloat = 17, weight: Font.Weight = .regular) -> Font { .system(size: scaled(size), weight: weight) }
    static func small(_ size: CGFloat = 13) -> Font { .system(size: scaled(size), weight: .regular) }
}

/// Überschrift einer Seite, 34 pt.
struct Headline: View {
    let text: String
    /// Kleiner nur, wo auf dem kleinsten iPhone sonst nichts darunter passt.
    var size: CGFloat = 34
    var color: Color = Ink.ink

    var body: some View {
        Text(text)
            .font(InkFont.title(size))
            .tracking(-0.8)
            .foregroundStyle(color)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Seitentitel, rechts Platz für einen runden Knopf.
struct PageTitle<Trailing: View>: View {
    let text: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Headline(text: text)
            trailing
        }
        .padding(.top, 8)
    }
}

extension PageTitle where Trailing == EmptyView {
    init(text: String) { self.init(text: text) { EmptyView() } }
}

/// Runder Knopf im Kopf einer Seite, 44 pt.
struct RoundMark: View {
    let systemImage: String

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(Ink.ink)
            .frame(width: 44, height: 44)
            .background(Ink.card, in: Circle())
            .contentShape(Circle())
    }
}

struct RoundButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { RoundMark(systemImage: systemImage) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }
}

extension View {
    /// Beim Scrollen bleibt der Bereich hinter Uhr und Akku ruhig: Kein Text läuft darunter durch.
    func coversStatusBar(_ color: Color = Ink.sheet) -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top).allowsHitTesting(false)
        }
    }
}

/// Am Ende einer Seite bleibt Platz für die Menüleiste. In einem `NavigationStack` kommt der Platz, den die Leiste freihält, nicht an;
/// fehlt er, wird er hier ergänzt, kommt er an, ändert sich nichts.
private struct ClearsTabBar: ViewModifier {
    @State private var missing: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .contentMargins(.bottom, missing, for: .scrollContent)
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.safeAreaInsets.bottom, initial: true) { _, inset in missing = inset < 60 ? 76 : 0 }
                }
            }
    }
}

extension View {
    func clearsTabBar() -> some View { modifier(ClearsTabBar()) }
}

/// Über der Menüleiste läuft der Inhalt weich aus: Ihr Strich liegt nie auf angeschnittener Schrift oder einem halben Foto.
private struct FadesIntoTabBar: ViewModifier {
    /// Wie bei `ClearsTabBar`: In einem `NavigationStack` endet die Seite erst hinter der Leiste, dann reicht die ruhige Fläche bis über sie.
    @State private var solid: CGFloat = 4

    func body(content: Content) -> some View {
        content
            .background {
                GeometryReader { geo in
                    Color.clear.onChange(of: geo.safeAreaInsets.bottom, initial: true) { _, inset in solid = inset < 60 ? 56 : 4 }
                }
            }
            .overlay(alignment: .bottom) { fade }
    }

    private var fade: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [Ink.sheet.opacity(0), Ink.sheet], startPoint: .top, endPoint: .bottom).frame(height: 24)
            // Bis unter die Leiste: Der sichere Bereich endet höher als ihr Strich, dazwischen schaute der Text wieder hervor.
            Ink.sheet.frame(height: solid).background(Ink.sheet, ignoresSafeAreaEdges: .bottom)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

extension View {
    func fadesIntoTabBar() -> some View { modifier(FadesIntoTabBar()) }
}

/// Kleine Überschrift über einem Feld.
struct InkLabel: View {
    let text: String
    var body: some View {
        Text(text).font(InkFont.text(15, weight: .semibold)).foregroundStyle(Ink.ink)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Zwischenüberschrift, 20 pt.
struct InkText: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(InkFont.text(20, weight: .semibold)).tracking(-0.3).foregroundStyle(Ink.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Pfeil am rechten Rand einer Zeile.
struct RowArrow: View {
    var systemImage = "chevron.right"
    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: min(InkFont.scaled(13), 20), weight: .semibold))
            .foregroundStyle(Ink.mute)
            .accessibilityHidden(true)
    }
}

/// Feine Linie zwischen Zeilen.
struct Hairline: View {
    var body: some View { Rectangle().fill(Ink.line).frame(height: 1).accessibilityHidden(true) }
}

/// Hauptknopf: Pille, 54 pt. Gesperrt bleibt die Schrift mühelos lesbar.
struct InkButton: View {
    let title: String
    var systemImage: String?
    /// Zweite, kleinere Zeile, zum Beispiel der Preis nach den Gratis-Tagen.
    var detail: String?
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let systemImage { Image(systemName: systemImage) }
                VStack(spacing: 1) {
                    Text(title)
                    if let detail { Text(detail).font(InkFont.small()) }
                }
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            }
            .font(InkFont.text(17, weight: .semibold))
            .foregroundStyle(isEnabled ? Ink.onMidnight : Ink.disabledText)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(isEnabled ? Ink.midnight : Ink.disabledFill, in: Capsule())
            .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Zweitweg neben dem Hauptknopf: gleiche Höhe, leise Fläche.
struct SoftButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).multilineTextAlignment(.center)
                .font(InkFont.text(17, weight: .semibold))
                .foregroundStyle(Ink.midnight)
                .padding(.horizontal, 22)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 54)
                .background(Ink.card, in: Capsule())
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

/// Zweitweg als Textlink, 15 pt, mit voller Tippfläche.
struct InkLink: View {
    let title: String
    var systemImage: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                if let systemImage { Image(systemName: systemImage) }
                Text(title).multilineTextAlignment(.leading)
            }
            .font(InkFont.text(15, weight: .medium))
            .foregroundStyle(Ink.midnight)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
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
