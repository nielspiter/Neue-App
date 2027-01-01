import SwiftUI
import UIKit
import PhotoCore

// Zentrale Stil-Werte von Rondaro. Alle Bildschirme nehmen Farben, Schriften und Abstände nur von hier.

/// Farb-Paar hell/dunkel als Hex-Werte.
struct LupeHex: Sendable {
    let light: UInt32
    let dark: UInt32

    init(_ light: UInt32, _ dark: UInt32) {
        self.light = light
        self.dark = dark
    }

    init(_ both: UInt32) {
        self.light = both
        self.dark = both
    }

    var color: Color {
        let light = light
        let dark = dark
        return Color(UIColor { traits in
            let v = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255,
                           blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        })
    }
}

/// Alle Farben und Maße. Rot gehört allein den Funden, Grün den Knöpfen.
enum Lupe {
    static let bgHex = LupeHex(0xFFFFFF, 0x0C1214)
    static let fgHex = LupeHex(0x101820, 0xEEF3F5)
    static let muteHex = LupeHex(0x55636B, 0xA3B0B7)
    /// Textgrün (5,3:1 auf Weiß).
    static let acHex = LupeHex(0x007A64, 0x2FD1B5)
    static let onAcHex = LupeHex(0xFFFFFF, 0x0C1214)
    static let lineHex = LupeHex(0xE1E7EA, 0x2A363B)
    static let softHex = LupeHex(0xF1F5F6, 0x182124)
    /// Knopfgrün (weiße Schrift 4,65:1).
    static let btnHex = LupeHex(0x00846C, 0x2FD1B5)
    /// Ring und Punkt eines Funds.
    static let pinHex = LupeHex(0xE5392B, 0xFF6A5C)
    /// Rote Schrift: Warnung und Löschen.
    static let warnHex = LupeHex(0xC62A1E, 0xFF7468)
    static let dotHex = LupeHex(0x84949D, 0x6E8088)
    /// Offene Station: im Dunkeln eine graue Scheibe mit hellem Ring, damit sie auf Lack und Grund kein schwarzes Loch ist.
    static let openFillHex = LupeHex(0xFFFFFF, 0x52626B)
    static let openRingHex = LupeHex(0x84949D, 0xDFE7EA)
    /// Linien zwischen den Stellplätzen im Vergleich.
    static let bayHex = LupeHex(0xB9C6CB, 0x3A484E)
    /// Ruhige dunkle Fläche auf einem Foto; die Schrift darauf ist in Hell und Dunkel weiß.
    static let plateHex = LupeHex(0x22303A, 0x2F3D44)
    /// Preisschild am Bild.
    static let tagHex = LupeHex(0xFFFFFF, 0x24302F)

    static let bg = bgHex.color
    static let fg = fgHex.color
    static let mute = muteHex.color
    static let ac = acHex.color
    static let onAc = onAcHex.color
    static let line = lineHex.color
    static let soft = softHex.color
    static let btn = btnHex.color
    static let pin = pinHex.color
    static let warn = warnHex.color
    static let dot = dotHex.color
    static let openFill = openFillHex.color
    static let openRing = openRingHex.color
    static let bay = bayHex.color
    static let plate = plateHex.color
    static let tag = tagHex.color

    /// Seitenrand.
    static let margin: CGFloat = 20
    /// Ecken ruhiger Flächen.
    static let radius: CGFloat = 16
    /// Fester Abstand zwischen zwei Gruppen auf einem Bildschirm.
    static let groupGap: CGFloat = 28

    static func font(_ type: LupeType) -> Font { type.font }
}

/// Schrift-Rangordnung (Systemschrift, wächst mit der eingestellten Größe).
enum LupeType: Sendable {
    /// Zwischentitel (20 halbfett).
    case head
    /// Zeilentitel (17 halbfett).
    case rowTitle
    /// Nebensatz (15).
    case body
    /// Nebensatz betont (15 halbfett).
    case bodyStrong
    /// Kleinste Stufe (13).
    case note
    /// Kleinste Stufe betont (13 halbfett).
    case noteStrong
    /// Zahlen mit gleich breiten Ziffern (15).
    case mono
    /// Kleine Zahlen (13).
    case monoSmall
    /// Knopf-Beschriftung (17 halbfett).
    case button
    /// Reiter der Menüleiste (11).
    case tab

    var font: Font {
        switch self {
        case .head: return .title3.weight(.semibold)
        case .rowTitle, .button: return .body.weight(.semibold)
        case .body: return .subheadline
        case .bodyStrong: return .subheadline.weight(.semibold)
        case .note: return .footnote
        case .noteStrong: return .footnote.weight(.semibold)
        case .mono: return .subheadline.monospacedDigit()
        case .monoSmall: return .footnote.monospacedDigit()
        case .tab: return .caption2.weight(.medium)
        }
    }

    /// Knöpfe hören eine Stufe früher auf zu wachsen, damit kein Wort zerbricht.
    var largestSize: DynamicTypeSize { self == .button ? .accessibility2 : .accessibility3 }
}

// MARK: - Bausteine aus den Stil-Werten

struct LupeTextModifier: ViewModifier {
    let type: LupeType

    func body(content: Content) -> some View {
        content
            .font(Lupe.font(type))
            .dynamicTypeSize(...type.largestSize)
    }
}

/// Zwei Dinge nebeneinander; bei sehr großer Schrift untereinander, damit keine Wörter zerbrechen.
struct LupeStack<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 8
    /// Ausrichtung, wenn untereinander.
    var stacked: HorizontalAlignment = .leading
    @ViewBuilder var content: Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: stacked, spacing: spacing) { content }
                .frame(maxWidth: .infinity, alignment: stacked == .center ? .center : .leading)
        } else {
            HStack(alignment: alignment, spacing: spacing) { content }
        }
    }
}

/// Abstand zwischen links und rechts in einer `LupeStack`-Zeile; untereinander fällt er weg.
struct LupeSpacer: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
    }
}

extension View {
    /// Schrift-Rangstufe aus dem Stil.
    func lupe(_ type: LupeType) -> some View { modifier(LupeTextModifier(type: type)) }

    /// Fläche des Bildschirms (Hintergrund bis unter die Leisten).
    func lupeScreen() -> some View {
        background(Lupe.bg.ignoresSafeArea())
    }

    /// Deckender Streifen hinter Uhr und Batterie: Seiten ohne Kopfleiste rollen sonst sichtbar darunter durch.
    func lupeTopBar(_ color: Color = Lupe.bg) -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top) }
    }
}

extension View {
    /// Grund für Knöpfe, die unten stehen bleiben: Inhalt läuft darüber weich aus, statt mitten im Wort zu enden.
    /// `fade`: Höhe des weichen Auslaufs.
    func lupeBottomBar(fade: CGFloat = 28) -> some View {
        padding(.horizontal, Lupe.margin)
            .padding(.vertical, 10)
            .background(Lupe.bg)
            .overlay(alignment: .top) {
                LinearGradient(colors: [Lupe.bg.opacity(0), Lupe.bg], startPoint: .top, endPoint: .bottom)
                    .frame(height: fade)
                    .offset(y: -fade)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

extension View {
    /// Ganz oder gar nicht: Eine Zeile, die der untere Rand anschneiden würde, bleibt unsichtbar, bis sie ganz hereinrollt.
    func lupeWholeLine() -> some View { modifier(WholeLine()) }

    /// An der rollenden Seite: Ihre ganzen Zeilen (`lupeWholeLine`) messen selbst, ob sie über der Menüleiste enden. Auf iPhones ohne
    /// Home-Taste reicht die Rollfläche unter die Leiste; ohne das Maß gälte eine halb verdeckte Zeile als ganz sichtbar.
    /// `height`: sichtbare Höhe der Seite; `nil` lässt alles beim Alten.
    func lupeFold(_ height: CGFloat?) -> some View {
        coordinateSpace(.named(LupeFoldKey.space)).environment(\.lupeFold, height)
    }
}

private struct LupeFoldKey: EnvironmentKey {
    static let space = "lupe.fold"
    static let defaultValue: CGFloat? = nil
}

private struct QuietFindingsKey: EnvironmentKey {
    static let defaultValue = false
}

extension EnvironmentValues {
    fileprivate var lupeFold: CGFloat? {
        get { self[LupeFoldKey.self] }
        set { self[LupeFoldKey.self] = newValue }
    }

    /// Unter „Nicht weiterfahren“: Rot ist nur die Warnfläche, Schilder, Nummern und Zeichen der Funde sind dunkel.
    var quietFindings: Bool {
        get { self[QuietFindingsKey.self] }
        set { self[QuietFindingsKey.self] = newValue }
    }
}

extension View {
    /// Ganze Wörter statt „weiterfah-ren“. Bei sehr großer Schrift bleibt die Trennung an, sonst brächen überlange Wörter ohne Strich.
    func lupeWholeWords() -> some View { modifier(WholeWordsModifier()) }
}

/// Für Indonesisch hat iOS kein Trennwörterbuch; am Wortlaut ändert die Angabe nichts.
private struct WholeWordsModifier: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content.typesettingLanguage(Locale.Language(identifier: "id"), isEnabled: !typeSize.isAccessibilitySize)
    }
}

/// Bei sehr großer Schrift ohne Wirkung: Dort kann eine Zeile höher sein als der Bildschirm.
private struct WholeLine: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.lupeFold) private var fold
    @AppStorage(LookVariant.storageKey) private var lookRaw = LookVariant.classic.rawValue

    func body(content: Content) -> some View {
        if typeSize.isAccessibilitySize {
            content
        } else if let fold {
            content.visualEffect { line, proxy in
                let frame: CGRect = proxy.frame(in: .named(LupeFoldKey.space))
                return line.opacity(WholeLine.shown(WholeLine.hidden(frame, fold: fold), isStrict: true))
            }
        } else {
            let isStrict: Bool = LookVariant.shown(lookRaw) == .bold
            content.scrollTransition(topLeading: .identity, bottomTrailing: .interactive.threshold(.visible)) { line, phase in
                line.opacity(WholeLine.shown(phase.value, isStrict: isStrict))
            }
        }
    }

    /// Anteil der Zeile unterhalb der sichtbaren Höhe.
    nonisolated private static func hidden(_ frame: CGRect, fold: CGFloat) -> Double {
        let below: CGFloat = max(0, frame.maxY - fold)
        return Double(min(1, below / max(frame.height, 1)))
    }

    /// Der Rest von 2 Prozent hält die Zeile für die Sprachausgabe erreichbar.
    /// Neue Gestaltung: schon ein schmaler fehlender Streifen blendet die Zeile aus, sonst bliebe sie halb und blass stehen.
    nonisolated private static func shown(_ hidden: Double, isStrict: Bool) -> Double {
        let share: Double = isStrict ? (0.06 - abs(hidden)) / 0.05 : (0.4 - abs(hidden)) / 0.25
        return min(1, max(0.02, share))
    }
}

/// Feine Trennlinie.
struct LupeRule: View {
    var body: some View {
        Rectangle().fill(Lupe.line).frame(height: 1).accessibilityHidden(true)
    }
}

/// Knopf-Arten: grün für die eine Hauptaktion, ruhig für alles andere.
enum LupeButtonKind {
    case accent
    case frame
}

struct LupeButtonStyle: ButtonStyle {
    var kind: LupeButtonKind = .accent
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        LupeButtonBody(configuration: configuration, kind: kind, compact: compact)
    }
}

private struct LupeButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let kind: LupeButtonKind
    let compact: Bool
    @Environment(\.isEnabled) private var isEnabled

    private var fill: Color {
        guard isEnabled else { return Lupe.soft }
        switch kind {
        case .accent: return Lupe.btn
        case .frame: return Lupe.soft
        }
    }

    /// Gesperrt: ruhiger Grund, Schrift bleibt gut lesbar (über 5:1) statt durchsichtig zu werden.
    private var text: Color {
        guard isEnabled else { return Lupe.mute }
        switch kind {
        case .accent: return Lupe.onAc
        case .frame: return Lupe.fg
        }
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: compact ? 22 : 27, style: .continuous)
        configuration.label
            .lupe(.button)
            .foregroundStyle(text)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: compact ? 44 : 54)
            .background(fill, in: shape)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(shape)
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
