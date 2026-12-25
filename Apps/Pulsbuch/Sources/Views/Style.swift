import SwiftUI
import UIKit
import PhotoCore

/// Zentrale Stil-Werte nach Projektstandard Design: kühl-heller Grund, SF Pro, Pillen-Knopf, EIN Akzent „Himbeere“.
/// Himbeere heißt nur eins: „nicht im Ziel“. Hauptknopf und Eingabemarke sind Tintenviolett, Verweise, Auswahl und Leiste `ink`.
/// Alle Bildschirme holen Farben, Schriften und Linien nur von hier.
enum Praxis {
    // MARK: Farben (hell / dunkel)
    static let ink = dyn(0x111827, 0xF3F4F6)          // Schrift, Verweise, Auswahl
    static let mute = dyn(0x5B6472, 0xA6ADB9)         // Nebenschrift
    static let action = dyn(0x4A2FD0, 0x6A55F0)       // Hauptknopf, Schalter
    static let onAction = dyn(0xFFFFFF, 0xFFFFFF)
    static let accent = dyn(0x4A2FD0, 0xB1A6FF)       // Eingabemarke, aktiver Feldname
    static let onAccent = dyn(0xFFFFFF, 0x0B1420)     // Schrift auf `accent` (Kern-Seiten)
    static let over = dyn(0xC2255C, 0xFF7FA5)         // Zahl und Abstand zum Ziel: „nicht im Ziel“
    static let goal = dyn(0x7E8898, 0x8A93A3)         // gepunktete Ziel-Linie
    static let data = dyn(0x374151, 0xD5D9E0)         // morgens
    static let dusk = dyn(0x7489A8, 0x6F8098)         // abends
    static let dataSoft = dyn(0xAAB1BF, 0x646A76)     // Säule des unteren Werts, morgens
    static let duskSoft = dyn(0xC6D2E2, 0x37414F)     // Säule des unteren Werts, abends
    static let faintSoft = dyn(0xDDE2E9, 0x363B45)    // Säule des unteren Werts, andere Zeiten
    static let faint = dyn(0xC3CAD5, 0x565D6B)        // andere Zeiten, nicht gewählt, Pfeile rechts
    static let rest = dyn(0xAEB7C5, 0x5A6170)         // Hilfslinien der Begrüßung
    // Das gezeichnete Messgerät der Begrüßung, je oben und unten
    static let shellTop = dyn(0xFFFFFF, 0x30333B)
    static let shellBottom = dyn(0xEBEEF3, 0x1E2026)
    static let shellEdge = dyn(0xD5DBE4, 0x3B3F49)
    static let screenTop = dyn(0xD3DAE3, 0x14161B)
    static let screenBottom = dyn(0xE7ECF2, 0x1B1E24)
    static let keyTop = dyn(0x4A5568, 0xD5D9E0)
    static let keyBottom = dyn(0x2F3947, 0xA6ADB9)
    static let tick = dyn(0xC3CAD5, 0x4A505E)         // Teilstriche der Skala
    static let line = dyn(0xE3E6EB, 0x282A31)         // feine Linien
    static let soft = dyn(0xE9ECF1, 0x24262D)         // gesperrter Knopf, Auswahlreihe
    static let paper = dyn(0xF6F7F9, 0x0B0B0F)        // Grund
    static let card = dyn(0xFFFFFF, 0x17181D)         // Karten, Nebenaktionen
    static let chosen = dyn(0xFFFFFF, 0x3A3C45)       // gewählte Antwort in einer Auswahlreihe
    static let radio = dyn(0x8A93A3, 0x7C8494)        // Rand eines Auswahlkreises
    static let delete = dyn(0xC5221F, 0xFF8A80)       // nur Löschen

    // MARK: Schriften (iOS-Systemschrift, wächst mit der eingestellten Textgröße, `max` hält einzelne Wörter ganz)
    static func text(_ size: CGFloat, _ weight: Weight = .regular, relativeTo style: Font.TextStyle = .body, max: CGFloat = .infinity) -> Font {
        .system(size: Self.size(size, relativeTo: style, max: max), weight: weight.system)
    }
    static func title(_ size: CGFloat = 32) -> Font {
        .system(size: min(scaled(size, .largeTitle), size + 10), weight: .semibold)
    }
    /// Dieselbe Größe als Zahl, für Zeichnungen, die Schrift genau setzen.
    static func size(_ size: CGFloat, relativeTo style: Font.TextStyle = .body, max: CGFloat = .infinity) -> CGFloat {
        min(scaled(size, style), max)
    }
    /// Abstand von der Oberkante eines Textes bis zu seiner Grundlinie.
    static func ascender(_ size: CGFloat) -> CGFloat { UIFont.systemFont(ofSize: size).ascender }
    static func width(_ text: String, _ size: CGFloat) -> CGFloat {
        ceil((text as NSString).size(withAttributes: [.font: UIFont.systemFont(ofSize: size)]).width)
    }

    enum Weight {
        case regular, medium, semibold
        var system: Font.Weight {
            switch self {
            case .regular: return .regular
            case .medium: return .medium
            case .semibold: return .semibold
            }
        }
    }

    // MARK: Maße
    static let radius: CGFloat = 20
    static let gutter: CGFloat = 20
    /// Gepunktet heißt nur eins: das eigene Ziel.
    static let dots = StrokeStyle(lineWidth: 2, lineCap: .round, dash: [0.1, 5])
    /// Leerer Umriss = noch offen.
    static let ghost = StrokeStyle(lineWidth: 1.5)

    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style.uiKit).scaledValue(for: size)
    }

    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(rgb: dark) : UIColor(rgb: light) })
    }
}

private extension Font.TextStyle {
    var uiKit: UIFont.TextStyle {
        switch self {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }
}

private extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(red: CGFloat((rgb >> 16) & 0xFF) / 255, green: CGFloat((rgb >> 8) & 0xFF) / 255,
                  blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
    }
}

/// Seitentitel auf Seiten, die rollen.
struct PraxisTitle: View {
    let text: String
    var sub: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(text).font(Praxis.title()).foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
            if let sub { Text(sub).font(Praxis.text(17)).foregroundStyle(Praxis.mute) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Kopf einer Hauptseite: Name links, eine Nebenaktion rechts. Bei mehreren Personen steht darunter, wessen Werte zu sehen sind.
struct PageHead<Action: View>: View {
    let title: String
    @ViewBuilder var action: Action
    @Environment(People.self) private var people

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 12) {
                Text(title).font(Praxis.text(32, .semibold, relativeTo: .largeTitle, max: 56)).foregroundStyle(Praxis.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                Spacer(minLength: 0)
                action
            }
            .frame(minHeight: 56)
            if people.hasSeveral { personMenu }
        }
        .padding(.horizontal, Praxis.gutter)
    }

    private var personMenu: some View {
        Menu {
            ForEach(people.list) { person in
                Button { people.select(person.id) } label: {
                    if person.id == people.activeID { Label(person.title, systemImage: "checkmark") } else { Text(person.title) }
                }
            }
        } label: {
            HStack(spacing: 6) {
                Text(people.active.title).lineLimit(1)
                Image(systemName: "chevron.down").font(Praxis.text(13, .semibold, max: 20)).accessibilityHidden(true)
            }
            .font(Praxis.text(17, .semibold, max: 28))
            .foregroundStyle(Praxis.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .accessibilityLabel(T("people.shown", people.active.title))
        .accessibilityIdentifier("people.menu")
    }
}

/// Kopf einer Seite, die darüber liegt: links und rechts je eine Nebenaktion, der Titel in der Mitte. Wird es eng, rückt er zur Seite.
struct SheetHead<Leading: View, Trailing: View>: View {
    let title: String
    /// Zweite Zeile unter dem Titel, z. B. „Abends, 1. von 2“.
    var subtitle: String?
    @ViewBuilder var leading: Leading
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HeadLayout {
            ZStack { leading }
            VStack(spacing: 0) {
                Text(title).font(Praxis.text(17, .semibold, max: 29)).foregroundStyle(Praxis.ink)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .accessibilityAddTraits(.isHeader)
                if let subtitle {
                    Text(subtitle).font(Praxis.text(15, relativeTo: .footnote, max: 24)).foregroundStyle(Praxis.mute)
                        .lineLimit(1).minimumScaleFactor(0.6)
                }
            }
            ZStack { trailing }
        }
        .padding(.horizontal, Praxis.gutter)
    }
}

private struct HeadLayout: Layout {
    private static let gap: CGFloat = 12

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let heights = subviews.map { $0.sizeThatFits(.unspecified).height }
        return CGSize(width: proposal.replacingUnspecifiedDimensions().width, height: max(heights.max() ?? 0, 56))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard subviews.count == 3 else { return }
        let left = subviews[0].sizeThatFits(.unspecified)
        let right = subviews[2].sizeThatFits(.unspecified)
        let from = bounds.minX + (left.width > 0 ? left.width + Self.gap : 0)
        let to = bounds.maxX - (right.width > 0 ? right.width + Self.gap : 0)
        let title = subviews[1].sizeThatFits(ProposedViewSize(width: max(to - from, 0), height: nil))
        let x = min(max(bounds.midX - title.width / 2, from), max(to - title.width, from))
        subviews[0].place(at: CGPoint(x: bounds.minX, y: bounds.midY), anchor: .leading, proposal: .unspecified)
        subviews[1].place(at: CGPoint(x: x, y: bounds.midY), anchor: .leading, proposal: ProposedViewSize(title))
        subviews[2].place(at: CGPoint(x: bounds.maxX, y: bounds.midY), anchor: .trailing, proposal: .unspecified)
    }
}

/// Weiße Kapsel: eine Nebenaktion.
struct PillLabel: View {
    let text: String
    var symbol: String?
    /// Zeichen hinter dem Wort, z. B. für ein Menü.
    var trailing: String?
    var color: Color = Praxis.ink

    var body: some View {
        HStack(spacing: 5) {
            if let symbol { Image(systemName: symbol).font(Praxis.text(16, .semibold, max: 24)).accessibilityHidden(true) }
            Text(text).font(Praxis.text(17, .medium, max: 25)).lineLimit(1).minimumScaleFactor(0.7)
            if let trailing { Image(systemName: trailing).font(Praxis.text(13, .semibold, max: 20)).accessibilityHidden(true) }
        }
        .foregroundStyle(color)
        .padding(.horizontal, 16)
        .frame(minHeight: 44)
        .background(Praxis.card, in: Capsule())
        .contentShape(Capsule())
    }
}

/// Weißer Kreis im Kopf einer Seite: × schließt, ‹ geht zurück, Zahnrad öffnet die Einstellungen. Überall gleich groß.
struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        let size = Praxis.size(44, max: 52)
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: size * 0.38, weight: .medium)).foregroundStyle(Praxis.ink)
                .frame(width: size, height: size)
                .background(Praxis.card, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

struct CloseButton: View {
    let action: () -> Void
    var body: some View { RoundButton(symbol: "xmark", label: T("common.close"), action: action) }
}

struct BackButton: View {
    let action: () -> Void
    var body: some View { RoundButton(symbol: "chevron.left", label: T("common.back"), action: action) }
}

/// Der eine Handlungsknopf je Bildschirm (Pille in Tintenviolett). Gesperrt: graue Fläche, das Wort bleibt gut lesbar.
/// `isPrimary: false`: weiße Pille, solange etwas anderes dran ist (Pause vor der zweiten Messung).
struct ActionButtonStyle: ButtonStyle {
    var isPrimary = true
    /// Nur ein Wort: Bei größter Schrift wächst es ganz mit.
    var isShort = false
    @Environment(\.isEnabled) private var isEnabled

    private var fill: Color { isEnabled ? (isPrimary ? Praxis.action : Praxis.card) : Praxis.soft }
    private var ink: Color { isEnabled ? (isPrimary ? Praxis.onAction : Praxis.ink) : Praxis.mute }

    func makeBody(configuration: Configuration) -> some View {
        let size = Praxis.size(18, relativeTo: .headline, max: isShort ? 53 : 30)
        configuration.label
            .font(.system(size: size, weight: .semibold))
            .multilineTextAlignment(.center)
            .lineLimit(isShort ? 1 : nil)
            .minimumScaleFactor(isShort ? 0.5 : 0.8)
            .foregroundStyle(ink)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: size > 40 ? 84 : (size > 25 ? 68 : 56))
            .background(fill, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Leiser Textknopf mit ausreichend großer Tippfläche.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Praxis.text(17, .semibold))
            .multilineTextAlignment(.leading)
            .foregroundStyle(Praxis.ink)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Pfeil rechts an allem, was sich öffnen lässt.
struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right").font(Praxis.text(15, .semibold, max: 24)).foregroundStyle(Praxis.faint)
            .accessibilityHidden(true)
    }
}

/// Auswahl als Wörter in einer Reihe, das gewählte mit Unterstrich. Passt die Reihe nicht, bricht sie um.
/// Bei größter Schrift ist es ein Menü, damit kein Wort allein in der nächsten Zeile steht.
struct UnderlineTabs<Item: Hashable>: View {
    let items: [Item]
    let title: (Item) -> String
    @Binding var selection: Item
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    var body: some View {
        if dynamicTypeSize.isAccessibilitySize { menu } else { row }
    }

    private var menu: some View {
        Menu {
            Picker(title(selection), selection: $selection) {
                ForEach(items, id: \.self) { Text(title($0)).tag($0) }
            }
        } label: { PillLabel(text: title(selection), trailing: "chevron.down") }
            .accessibilityLabel(title(selection))
            .padding(.vertical, 4)
    }

    private var row: some View {
        FlowLayout(spacing: 24) {
            ForEach(items, id: \.self) { item in
                let on = item == selection
                Button { selection = item } label: {
                    Text(title(item)).font(Praxis.text(17, on ? .semibold : .regular, max: 30))
                        .foregroundStyle(on ? Praxis.ink : Praxis.mute)
                        .frame(minHeight: 42)
                        .overlay(alignment: .bottom) {
                            Capsule().fill(on ? Praxis.ink : Color.clear).frame(height: 2)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

/// Zeile mit Beschriftung links und Wert rechts, Linie darunter. Passt beides nicht nebeneinander, steht der Wert darunter.
struct LedgerRow<Trailing: View>: View {
    let label: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                Text(label).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                Spacer(minLength: 12)
                trailing
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                trailing
            }
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 50)
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}

/// Fester Fuß einer Seite: deckender Grund und klare Oberkante. Kein Verlauf, der Text halb verschluckt.
struct FootEdge: ViewModifier {
    var showsLine = true
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    func body(content: Content) -> some View {
        content
            .frame(maxWidth: .infinity)
            .background(Praxis.paper)
            .overlay(alignment: .top) {
                // Größte Schrift: Der Text läuft weich unter die Leiste, statt mitten in den Ziffern abzubrechen.
                if showsLine, dynamicTypeSize.isAccessibilitySize {
                    LinearGradient(colors: [Praxis.paper.opacity(0), Praxis.paper], startPoint: .top, endPoint: .bottom)
                        .frame(height: 28).offset(y: -28).allowsHitTesting(false).accessibilityHidden(true)
                }
            }
            .overlay(alignment: .top) { if showsLine { Rectangle().fill(Praxis.line).frame(height: 1) } }
    }
}

/// Seite mit einem Knopf am Ende. Passt alles auf den Bildschirm, steht der Knopf unten fest und nichts rollt. Passt es nicht
/// (kleines iPhone, lange Sprache), wird erst das Bild kleiner (`sizes`, größte zuerst); danach rollt die ganze Seite samt Knopf.
/// So steht nie eine halbe Zeile über dem Knopf. Bei größter Schrift bleibt der Knopf fest, mit klarer Oberkante.
struct FittingPage<Content: View, Foot: View>: View {
    var sizes: [CGFloat] = [0]
    /// Knopf auch dann fest, wenn die Seite rollt. `nil` = nur bei größter Schrift.
    var isPinned: Bool?
    @ViewBuilder var content: (CGFloat) -> Content
    @ViewBuilder var foot: Foot
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize

    private func size(_ index: Int) -> CGFloat { sizes.isEmpty ? 0 : sizes[min(index, sizes.count - 1)] }

    var body: some View {
        if isPinned ?? dynamicTypeSize.isAccessibilitySize {
            ScrollView { content(size(sizes.count - 1)) }
                .scrollBounceBehavior(.basedOnSize)
                .safeAreaInset(edge: .bottom, spacing: 0) { foot.modifier(FootEdge()) }
        } else {
            ViewThatFits(in: .vertical) {
                fixed(size(0))
                fixed(size(1))
                fixed(size(2))
                ScrollView {
                    VStack(spacing: 0) {
                        content(size(sizes.count - 1))
                        foot
                    }
                }
            }
        }
    }

    private func fixed(_ size: CGFloat) -> some View {
        VStack(spacing: 0) {
            content(size)
            Spacer(minLength: 0)
            foot
        }
    }
}

/// Farben der Figur, die die Messhaltung zeigt: warm und gedämpft, keine davon steht für einen Wert.
extension Praxis {
    enum Figure {
        static let floor = Praxis.dyn(0xD5DAE2, 0x3B3F49)
        static let wood = Praxis.dyn(0xDCC6AC, 0x74614F)
        static let woodDark = Praxis.dyn(0xCDB496, 0x5F4F41)
        static let skin = Praxis.dyn(0xF0C9AC, 0xD9A986)
        static let skinDark = Praxis.dyn(0xE2B08F, 0xBE8E6D)
        static let hair = Praxis.dyn(0xA9A19B, 0xC9C2BB)
        static let hairDark = Praxis.dyn(0x958C86, 0xABA39C)
        static let shirt = Praxis.dyn(0xE2B878, 0xC99C58)
        static let sleeve = Praxis.dyn(0xD6A966, 0xB98B4C)
        static let trousers = Praxis.dyn(0x4B5A72, 0x7D8AA3)
        static let trousersDark = Praxis.dyn(0x3A475C, 0x616E87)
        static let shoe = Praxis.dyn(0x7C5B4B, 0xA07C68)
        static let cheek = Praxis.dyn(0xEBA98F, 0xCB8A6E)
        static let features = Praxis.dyn(0x2B2F3A, 0x1D1A1C)
        static let cuff = Praxis.dyn(0x374151, 0x2A3140)
        static let cuffEdge = Praxis.dyn(0x5B6880, 0x8A95A9)
        static let sock = Praxis.dyn(0xF3E7D6, 0xCFC3B2)
        static let shoeDark = Praxis.dyn(0x664A3D, 0x86675A)
    }
}
