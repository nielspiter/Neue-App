import SwiftUI
import UIKit
import PhotoCore

// Stil „Die Strecke“ von Kilovia: Alle Kilometer sind ein durchgehendes Band, jede Fahrt ist ein Stück davon.
// Alle Bildschirme nehmen Farben, Schriften und Formen NUR von hier. Gelb heißt überall „hier fehlt noch eine Angabe“,
// Kobalt, Hellblau und Grau „steht im Buch“, leer mit Rand „hier fehlen Kilometer“. Eine Schrift: Sofia Sans.

/// Farb-Paar hell/dunkel als Hex-Werte.
struct WegHex: Sendable {
    let light: UInt32
    let dark: UInt32

    init(_ light: UInt32, _ dark: UInt32) {
        self.light = light
        self.dark = dark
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

/// Schrift-Rangordnung. Alle Stufen wachsen mit der Schriftgröße des iPhones.
enum WegType: Sendable {
    /// Begrüßung (42).
    case hero
    /// Titel jeder Seite (34).
    case screenTitle
    /// Größte Zahl einer Seite (72).
    case display
    /// Preis auf der Bezahlseite (52).
    case price
    /// Name der Fahrt über oder unter dem Band (25).
    case tripName
    /// Kilometer je Fahrtart im Bericht (26, normal).
    case figure
    /// Kilometer in einer Zeile (20, normal).
    case cellFigure
    /// Überschrift eines Abschnitts (21).
    case section
    /// Grundtext (18) und betont.
    case body, bodyStrong
    /// Nebentext (16) und betont.
    case note, noteStrong
    /// Beschriftung über einem Feld, Tachostände, Kleingedrucktes (14).
    case small
    /// Knopf (18, fett).
    case button

    var fontName: String {
        switch self {
        case .hero, .screenTitle, .tripName, .section, .bodyStrong, .noteStrong: return "SofiaSans-SemiBold"
        case .button: return "SofiaSans-Bold"
        case .display, .price, .figure, .cellFigure, .body, .note, .small: return "SofiaSans-Regular"
        }
    }

    var size: CGFloat {
        switch self {
        case .hero: return 42
        case .screenTitle: return 34
        case .display: return 72
        case .price: return 52
        case .tripName: return 25
        case .figure: return 26
        case .cellFigure: return 20
        case .section: return 21
        case .body, .bodyStrong, .button: return 18
        case .note, .noteStrong: return 16
        case .small: return 14
        }
    }

    var textStyle: Font.TextStyle {
        switch self {
        case .hero, .screenTitle, .display, .price: return .largeTitle
        case .tripName, .figure: return .title2
        case .section, .cellFigure: return .title3
        case .button: return .headline
        case .body, .bodyStrong: return .body
        case .note, .noteStrong: return .callout
        case .small: return .footnote
        }
    }
}

/// Farben, Schriften und Maße.
struct WegStyle: Sendable {
    var bg: Color { WegHex(0xFFFFFF, 0x0E1016).color }
    var fg: Color { WegHex(0x14171F, 0xF2F4F8).color }
    var mute: Color { WegHex(0x5D6472, 0xA2A9B8).color }
    /// Trennlinien.
    var line: Color { WegHex(0xE6E9EF, 0x272B36).color }
    /// Felder, zweiter Knopf, runde Kopfknöpfe.
    var soft: Color { WegHex(0xF2F4F8, 0x1B1E27).color }
    /// Kobalt: geschäftlich im Buch und die eine Haupthandlung.
    var ac: Color { WegHex(0x1F4FD8, 0x4F7BFF).color }
    var onAc: Color { WegHex(0xFFFFFF, 0x0E1016).color }
    /// Kobalt als Schrift.
    var acText: Color { WegHex(0x1F4FD8, 0x8FACFF).color }
    /// Gewählt.
    var acTint: Color { WegHex(0xEAF0FD, 0x1B2748).color }
    /// Gelb: Hier fehlt noch eine Angabe. Nichts anderes ist gelb.
    var ac2: Color { WegHex(0xFFC72C, 0xFFC72C).color }
    var onAc2: Color { WegHex(0x14171F, 0x14171F).color }
    /// Rand der Lücke.
    var hole: Color { WegHex(0x8C94A3, 0x7B8394).color }
    /// Noch nicht gefahren, noch frei.
    var ahead: Color { WegHex(0xE7EAF1, 0x232733).color }
    var danger: Color { WegHex(0xB3261E, 0xFF9A90).color }

    var commuteFill: Color { WegHex(0x8FAEF6, 0x9DB5F7).color }
    var privateFill: Color { WegHex(0xB4BBC8, 0x747C8C).color }
    /// Schrift auf Hellblau und Grau.
    var onLight: Color { WegHex(0x14171F, 0x0E1016).color }

    /// Ecken der Stücke im Band.
    let corner: CGFloat = 7
    let margin: CGFloat = 20

    func font(_ type: WegType) -> Font {
        Font.custom(type.fontName, size: type.size, relativeTo: type.textStyle)
    }
}

/// Kurzname für die Bildschirme: `W.ac`, `W.font(.note)` …
let W = WegStyle()

// MARK: - Bausteine

extension View {
    /// Schrift-Rangstufe aus dem Stil.
    func weg(_ type: WegType) -> some View { font(W.font(type)) }

    /// Seitenrand (20 pt).
    func wegMargin() -> some View { padding(.horizontal, W.margin) }

    /// Fläche des Bildschirms (Hintergrund bis unter die Leisten). Die größte Schrift wächst bis zur zweiten Stufe der
    /// Bedienungshilfen mit; darüber zerbrächen Wörter und Zahlen.
    func wegScreen() -> some View {
        background(W.bg.ignoresSafeArea())
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }

    /// Deckt den Streifen unter der Uhr, damit durchlaufender Inhalt dort nicht sichtbar ist.
    func wegStatusBar() -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1)
                .background(W.bg, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Titel einer Seite: überall gleiche Schrift und gleiches Wachstum.
    func wegTitle() -> some View {
        weg(.screenTitle)
            .foregroundStyle(W.fg)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    /// Überschrift eines Abschnitts.
    func wegSection() -> some View {
        weg(.section)
            .foregroundStyle(W.fg)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }

    /// Nebentext, der umbricht statt abzuschneiden.
    func wegNote(_ color: Color = W.mute) -> some View {
        weg(.note)
            .foregroundStyle(color)
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Feine Trennlinie.
struct WegRule: View {
    var body: some View {
        Rectangle().fill(W.line).frame(height: 1).accessibilityHidden(true)
    }
}

enum WegButtonKind {
    /// Die eine Haupthandlung der Seite.
    case main
    /// Zweiter Knopf auf ruhiger Fläche.
    case soft
    /// Hauptplatz, aber es fehlt noch etwas: antippbar, führt zur Fehlstelle.
    case waiting
}

struct WegButtonStyle: ButtonStyle {
    var kind: WegButtonKind = .main
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: 27, style: .continuous)
        let strong: Bool = kind == .main && isEnabled
        let quiet: Bool = kind == .waiting || !isEnabled
        let text: Color = strong ? W.onAc : (quiet ? W.mute : W.fg)
        return configuration.label
            .font(W.font(.button))
            .multilineTextAlignment(.center)
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(text)
            .padding(.horizontal, 18)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(strong ? W.ac : W.soft, in: shape)
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(shape)
    }
}

/// Kleiner Knopf, 44 hoch („Fahrt starten“ oben, „Nachtragen“).
struct WegSmallButtonStyle: ButtonStyle {
    var ink: Color = W.fg

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(W.font(.noteStrong))
            .dynamicTypeSize(...DynamicTypeSize.accessibility1)
            .foregroundStyle(ink)
            .padding(.horizontal, 16)
            .padding(.vertical, 6)
            .frame(minHeight: 44)
            .background(W.soft, in: Capsule(style: .continuous))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(Capsule(style: .continuous))
    }
}

/// Textknopf ohne Fläche.
struct WegTextButton: View {
    let title: String
    var ink: Color = W.acText
    var centered = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title).weg(.bodyStrong)
                .foregroundStyle(ink)
                .multilineTextAlignment(centered ? .center : .leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: centered ? .infinity : nil, minHeight: 44, alignment: centered ? .center : .leading)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Pfeil am Ende einer antippbaren Zeile; wächst mit der Schrift.
struct WegChevron: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(.system(.footnote, weight: .semibold))
            .foregroundStyle(W.mute)
            .accessibilityHidden(true)
    }
}

/// Runder Kopfknopf, auf allen Seiten gleich groß.
struct WegRoundButton: View {
    let symbol: String
    let label: String
    var enabled = true
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(enabled ? W.fg : W.hole.opacity(0.6))
                .frame(width: 44, height: 44)
                .background(W.soft, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .disabled(!enabled)
        .accessibilityLabel(label)
    }
}

// MARK: - Seiten

/// Gerüst aller Blätter und Unterseiten: runder Knopf oben links, Titel, Inhalt, fester Fuß auf deckendem Grund. Eine Linie
/// über dem Fuß erscheint nur, wenn Inhalt darunter weiterläuft. Bei großer Schrift rollt der Fuß mit, außer mit `pinsFoot`.
struct WegPage<Content: View, Foot: View>: View {
    enum Lead {
        /// Blatt über der App.
        case close
        /// Unterseite in einem Reiter.
        case back
        /// Ohne Kopfknopf (Einrichtung).
        case none
    }

    let title: String
    var note: String?
    var count: String?
    var lead: Lead
    /// Einrichtung: Der Knopf steht auch bei großer Schrift fest unten.
    var pinsFoot: Bool
    let onLeave: () -> Void
    let content: Content
    let foot: Foot
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var contentEnd: CGFloat = 0
    @State private var footTop: CGFloat = .greatestFiniteMagnitude

    init(_ title: String, note: String? = nil, count: String? = nil, lead: Lead = .close, pinsFoot: Bool = false, onLeave: @escaping () -> Void,
         @ViewBuilder content: () -> Content, @ViewBuilder foot: () -> Foot) {
        self.title = title
        self.note = note
        self.count = count
        self.lead = lead
        self.pinsFoot = pinsFoot
        self.onLeave = onLeave
        self.content = content()
        self.foot = foot()
    }

    var body: some View {
        switch lead {
        case .close, .none:
            // Eigener Stapel, damit „Fertig“ über der Tastatur auch in Blättern erscheint.
            NavigationStack { page.toolbar(.hidden, for: .navigationBar) }
        case .back:
            page
                .toolbar(.hidden, for: .navigationBar)
                .background { SwipeBack().frame(width: 0, height: 0).accessibilityHidden(true) }
        }
    }

    private var hasFoot: Bool { Foot.self != EmptyView.self }
    private var rolls: Bool { typeSize.isAccessibilitySize }

    private var page: some View {
        VStack(spacing: 0) {
            if lead != .none {
                HStack(spacing: 8) {
                    WegRoundButton(symbol: lead == .close ? "xmark" : "chevron.left",
                                   label: lead == .close ? T("common.close") : T("common.back"), action: onLeave)
                    Spacer(minLength: 8)
                    if let count { Text(count).wegNote() }
                }
                .wegMargin()
                .padding(.top, lead == .close ? 14 : 8)
                .padding(.bottom, lead == .close ? 8 : 4)
            }
            scroll
        }
        .wegScreen()
        .wegStatusBar()
    }

    private var scroll: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                heading
                content
                if hasFoot && rolls && !pinsFoot { foot.wegMargin().padding(.top, 24) }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.bottom, 24)
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).maxY } action: { contentEnd = $0 }
        }
        .defaultScrollAnchor(WegShot.showsEnd ? .bottom : nil)
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        // Große Schrift: Durchlaufender Text läuft unter dem Kopfknopf weich aus, statt mitten in der Zeile zu enden.
        .overlay(alignment: .top) {
            if rolls && lead != .none {
                LinearGradient(colors: [W.bg, W.bg.opacity(0)], startPoint: .top, endPoint: .bottom)
                    .frame(height: 24)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if hasFoot && (!rolls || pinsFoot) { fixedFoot }
        }
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: 2) {
            if !title.isEmpty { Text(title).wegTitle() }
            if let note { Text(note).wegNote() }
        }
        .wegMargin()
        .padding(.top, rolls || lead == .none ? 16 : 4)
    }

    private var fixedFoot: some View {
        foot
            .wegMargin()
            .padding(.top, 12)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity)
            .background(W.bg)
            .overlay(alignment: .top) { if contentEnd > footTop + 25 { WegRule() } }
            .onGeometryChange(for: CGFloat.self) { $0.frame(in: .global).minY } action: { footTop = $0 }
    }
}

extension WegPage where Foot == EmptyView {
    init(_ title: String, note: String? = nil, count: String? = nil, lead: Lead = .close, onLeave: @escaping () -> Void,
         @ViewBuilder content: () -> Content) {
        self.init(title, note: note, count: count, lead: lead, onLeave: onLeave, content: content, foot: { EmptyView() })
    }
}

/// Ohne Systemleiste schaltet iOS das Zurückwischen vom Rand ab; hier bleibt es an, solange die Unterseite zu sehen ist.
private struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Controller { Controller() }
    func updateUIViewController(_ controller: Controller, context: Context) {}

    final class Controller: UIViewController, UIGestureRecognizerDelegate {
        private weak var previous: UIGestureRecognizerDelegate?

        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard let swipe = navigationController?.interactivePopGestureRecognizer, swipe.delegate !== self else { return }
            previous = swipe.delegate
            swipe.delegate = self
            swipe.isEnabled = true
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            guard let swipe = navigationController?.interactivePopGestureRecognizer, swipe.delegate === self else { return }
            swipe.delegate = previous
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            (navigationController?.viewControllers.count ?? 0) > 1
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
