import SwiftUI
import PhotoCore

/// Gestaltung der App: Weiß, dunkle Schrift, ein Gelb nur für das, was jetzt dran ist. Siehe LEITBILD.md.
enum Style {
    static let yellow = Color(hex: 0xF6EE2B)
    static let onYellow = Color(hex: 0x14151A)
    static let page = pair(0xFFFFFF, 0x0D0E12)
    static let ink = pair(0x14151A, 0xF3F4F7)
    static let mute = pair(0x616672, 0xA2A7B4)
    static let line = pair(0xE7E9EE, 0x262932)
    static let soft = pair(0xF3F4F7, 0x1B1D24)
    static let ring = pair(0x858B98, 0x7A8090)

    /// Schalter an; im Dunkeln grau, damit der weiße Knopf sichtbar bleibt.
    static let switchOn = pair(0x14151A, 0x7A8090)

    static let gutter: CGFloat = 20

    private static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        let day = UIColor(Color(hex: light)), night = UIColor(Color(hex: dark))
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? night : day })
    }
}

/// Große Überschrift. Wächst bis 56 Punkt; ein langes Wort wird kleiner statt zerbrochen.
struct PageTitle: View {
    let text: String
    var size: CGFloat = 42
    /// Platz rechts für einen Knopf.
    var trailing: CGFloat = 0
    /// So groß wird die Überschrift höchstens.
    var tallest: CGFloat = 56
    /// Halbfett, auf der Karte von „Heute“.
    var isStrong = false
    @ScaledMetric(relativeTo: .largeTitle) private var unit: CGFloat = 1

    var body: some View {
        let width = UIScreen.main.bounds.width - 2 * Style.gutter - trailing
        let fitted = TitleFit.size(text, wanted: min(size * unit, tallest), width: width, weight: isStrong ? .semibold : .regular)
        Text(text)
            .font(.system(size: fitted, weight: isStrong ? .semibold : .regular))
            .tracking(-0.03 * fitted)
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

enum TitleFit {
    /// Größte Schrift bis `wanted`, bei der das längste Wort noch in die Breite passt.
    static func size(_ text: String, wanted: CGFloat, width: CGFloat, weight: UIFont.Weight = .regular) -> CGFloat {
        let font = UIFont.systemFont(ofSize: wanted, weight: weight)
        let longest = text.split(whereSeparator: { $0 == " " || $0 == "\n" })
            .map { (String($0) as NSString).size(withAttributes: [.font: font, .kern: -0.03 * wanted]).width }
            .max() ?? 0
        guard longest > width, longest > 0 else { return wanted }
        return max(20, (wanted * width / longest).rounded(.down))
    }
}

struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.title2.weight(.semibold)).foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

struct Hairline: View {
    var body: some View { Rectangle().fill(Style.line).frame(height: 1).accessibilityHidden(true) }
}

/// Der eine gelbe Knopf je Seite.
struct YellowButtonStyle: ButtonStyle {
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .lineLimit(typeSize.isAccessibilitySize ? 1 : 2)
            .minimumScaleFactor(0.5)
            .foregroundStyle(Style.onYellow)
            .padding(.horizontal, 20)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 80 : 56)
            .background(Style.yellow, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Knopf: ruhige graue Fläche.
struct SoftButtonStyle: ButtonStyle {
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.5)
            .foregroundStyle(Style.ink)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: typeSize.isAccessibilitySize ? 80 : 56)
            .background(Style.soft, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}

extension ButtonStyle where Self == YellowButtonStyle {
    static var yellow: YellowButtonStyle { YellowButtonStyle() }
}

extension ButtonStyle where Self == SoftButtonStyle {
    static var soft: SoftButtonStyle { SoftButtonStyle() }
}

/// Runde Fläche mit Zeichen, 44 Punkt.
struct RoundFace: View {
    let symbol: String

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 18, weight: .medium))
            .foregroundStyle(Style.ink)
            .frame(width: 44, height: 44)
            .background(Style.soft, in: Circle())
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

/// Kopf einer Unterseite: Zurück links, Name in der Mitte, höchstens ein runder Knopf rechts. Dieselben flachen Knöpfe wie überall.
struct SubHeader<Trailing: View>: View {
    @Environment(\.dismiss) private var dismiss
    let title: String
    /// Auf einem Blatt von unten ein Kreuz statt des Pfeils.
    var closes = false
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(spacing: 8) {
            RoundButton(symbol: closes ? "xmark" : "chevron.left", label: closes ? T("common.close") : CoreText.current("common.back")) { dismiss() }
            Text(title)
                .font(.body.weight(.semibold)).foregroundStyle(Style.ink)
                .lineLimit(1).minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity)
                .accessibilityAddTraits(.isHeader)
            trailing().frame(minWidth: 44, minHeight: 44)
        }
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, 4)
        .background(Style.page, ignoresSafeAreaEdges: .top)
        .background { SwipeBack() }
    }
}

/// Ohne Kopfzeile des Systems schaltet iOS das Zurückwischen vom Rand ab; das holt es zurück.
private struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Host { Host() }
    func updateUIViewController(_ controller: Host, context: Context) {}

    final class Host: UIViewController {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            navigationController?.interactivePopGestureRecognizer?.delegate = Gate.shared
            navigationController?.interactivePopGestureRecognizer?.isEnabled = true
        }
    }

    /// Nur auf Unterseiten und nie mitten in einem Wechsel.
    final class Gate: NSObject, UIGestureRecognizerDelegate {
        static let shared = Gate()

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let stack = gestureRecognizer.view?.next as? UINavigationController else { return false }
            return stack.viewControllers.count > 1 && stack.transitionCoordinator == nil
        }
    }
}

/// Seitenkopf: Überschrift links, höchstens ein runder Knopf rechts.
struct PageHeader<Trailing: View>: View {
    let title: String
    var size: CGFloat = 42
    var tallest: CGFloat = 56
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            PageTitle(text: title, size: size, trailing: 56, tallest: tallest)
            trailing()
        }
        .padding(.horizontal, Style.gutter)
        .padding(.top, 8)
    }
}

/// Der Haken für Geschafftes, überall gleich: weiß im dunklen Kreis, wie an den abgehakten Schritten.
struct DoneMark: View {
    var size: CGFloat = 20
    @ScaledMetric(relativeTo: .subheadline) private var unit: CGFloat = 1

    var body: some View {
        let side = size * min(unit, 1.8)
        Image(systemName: "checkmark")
            .font(.system(size: side * 0.46, weight: .bold))
            .foregroundStyle(Style.page)
            .frame(width: side, height: side)
            .background(Style.ink, in: Circle())
            .accessibilityHidden(true)
    }
}

/// „Regal, wieder Platz“: Haken und Worte, ohne Fläche und ohne Rand. So sieht es nirgends wie ein Knopf aus.
struct FreeCaption: View {
    let name: String
    var showsFree = true
    /// Auf einem Foto: „wieder Platz“ so kräftig wie der Name.
    var isStrong = false
    var font: Font = .subheadline

    var body: some View {
        HStack(spacing: isStrong ? 6 : 8) {
            DoneMark()
            Text(name).fontWeight(isStrong ? .bold : .semibold)
            if showsFree { Text(T("shelf.free")).fontWeight(isStrong ? .semibold : .regular) }
        }
        .font(font)
        .lineLimit(1)
        .minimumScaleFactor(0.7)
    }
}

/// Ein leeres Fach: über die ganze Breite nur die Beschriftung, als schmale Kachel in „Räume“ eine leere Fläche mit Haken und Name.
struct FreeShelf: View {
    let name: String
    var isNarrow = false
    var inset: CGFloat = Style.gutter
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        FreeCaption(name: name, showsFree: !isNarrow && !typeSize.isAccessibilitySize)
            .foregroundStyle(Style.ink)
            .padding(.leading, inset)
            .padding(.trailing, isNarrow ? 8 : Style.gutter)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            .background(isNarrow ? Style.soft : Color.clear)
            .accessibilityElement(children: .combine)
    }
}

/// Dieselbe Beschriftung im Foto: „Boden, wieder Platz“ steht auf dem freien Boden. Immer dunkle Schrift, ein weicher heller Schein hält sie
/// auf der Maserung lesbar. Ist die Stelle schmal (kleines iPhone, lange Sprache), wird die Schrift etwas kleiner; umbrechen kann sie dort nicht,
/// darüber stehen schon die Beine der letzten Zone.
struct FreeTag: View {
    let name: String

    var body: some View {
        ViewThatFits(in: .horizontal) {
            FreeCaption(name: name, isStrong: true).fixedSize()
            FreeCaption(name: name, isStrong: true, font: .footnote).fixedSize()
            FreeCaption(name: name, isStrong: true, font: .caption).fixedSize()
            FreeCaption(name: name, showsFree: false, isStrong: true)
        }
        .foregroundStyle(Style.onYellow)
        .shadow(color: .white.opacity(0.9), radius: 1.5)
        .shadow(color: .white.opacity(0.7), radius: 6)
        .environment(\.colorScheme, .light)
        .dynamicTypeSize(...DynamicTypeSize.xLarge)
        .allowsHitTesting(false)
    }
}

/// Blasses Fach als Vorschau: Name links, rechts eine Angabe. Der Haken steht nur an Erledigtem.
struct PaleShelf: View {
    let name: String
    var value: String?
    var isDone = false
    var height: CGFloat = 44
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let shape = large ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 8))
        shape {
            HStack(spacing: 8) {
                if isDone { DoneMark() }
                Text(name).lineLimit(1).minimumScaleFactor(0.5)
            }
            .foregroundStyle(isDone ? Style.ink : Style.mute)
            .frame(maxWidth: .infinity, alignment: .leading)
            if let value { Text(value).foregroundStyle(Style.mute).lineLimit(1).minimumScaleFactor(0.5) }
        }
        .font(.subheadline)
        .padding(.horizontal, Style.gutter)
        .padding(.vertical, large ? 12 : 0)
        .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
        .background(Style.soft)
        .accessibilityElement(children: .combine)
    }
}

/// Haken und Name einer geschafften Zone.
struct DoneLabel: View {
    let text: String

    var body: some View {
        HStack(spacing: 7) {
            DoneMark()
            Text(text).font(.subheadline).lineLimit(1).minimumScaleFactor(0.7)
        }
        .foregroundStyle(Style.mute)
    }
}

/// Zeile mit Text links, Wert und Pfeil rechts. Bei sehr großer Schrift untereinander.
struct ValueRow: View {
    let title: String
    var detail: String?
    var value: String?
    var symbol: String? = "chevron.right"
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let shape = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4)) : AnyLayout(HStackLayout(spacing: 12))
        shape {
            VStack(alignment: .leading, spacing: 1) {
                Text(title).font(.body).foregroundStyle(Style.ink)
                if let detail { Text(detail).font(.subheadline).foregroundStyle(Style.mute) }
            }
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            HStack(spacing: 8) {
                if let value { Text(value).font(.body) }
                if let symbol { Image(systemName: symbol).font(.footnote.weight(.semibold)).accessibilityHidden(true) }
            }
            .foregroundStyle(Style.mute)
        }
        .multilineTextAlignment(.leading)
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        .contentShape(Rectangle())
    }
}

/// Was gerade geschehen ist, mit „Zurücknehmen“.
struct UndoLine: View {
    let text: String
    let action: () -> Void

    var body: some View {
        HStack(spacing: 12) {
            Text(text).font(.subheadline).foregroundStyle(Style.ink).lineLimit(2)
            Spacer(minLength: 0)
            Button(T("decide.undo"), action: action)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Style.ink)
                .frame(minHeight: 44)
        }
        .padding(.horizontal, 16)
        .background(Style.soft, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
    }
}

/// Runder Haken zum Antippen.
struct CheckCircle: View {
    let isOn: Bool

    var body: some View {
        ZStack {
            Circle().strokeBorder(isOn ? Style.ink : Style.ring, lineWidth: 1.8)
            if isOn {
                Circle().fill(Style.ink)
                Image(systemName: "checkmark").font(.system(size: 12, weight: .bold)).foregroundStyle(Style.page)
            }
        }
        .frame(width: 26, height: 26)
    }
}

extension View {
    /// Seitengrund; Inhalt läuft beim Rollen nicht hinter die Uhrzeit.
    func leichtPage() -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            Color.clear.frame(height: 0).background(Style.page, ignoresSafeAreaEdges: .top)
        }
        .background(Style.page.ignoresSafeArea())
    }

    /// Eigener Kopf statt der Kopfzeile des Systems, damit alle runden Knöpfe gleich aussehen. Vor `leichtPage` anbringen.
    func subHeader(_ title: String, closes: Bool = false) -> some View {
        subHeader(title, closes: closes) { Color.clear.frame(width: 44, height: 44).accessibilityHidden(true) }
    }

    func subHeader<Trailing: View>(_ title: String, closes: Bool = false, @ViewBuilder trailing: @escaping () -> Trailing) -> some View {
        safeAreaInset(edge: .top, spacing: 0) { SubHeader(title: title, closes: closes, trailing: trailing) }
            .navigationTitle(title)
            .toolbar(.hidden, for: .navigationBar)
    }

    /// Fester Bereich über dem unteren Rand, Inhalt läuft weich dahinter aus. `isShown`: `false` = die Seite hat keinen,
    /// ihr Text läuft dann weich an der Leiste aus.
    func bottomArea<Content: View>(isShown: Bool = true, @ViewBuilder _ content: @escaping () -> Content) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            if isShown {
                VStack(spacing: 12) { content() }
                    .padding(.horizontal, Style.gutter)
                    .padding(.top, 8)
                    .padding(.bottom, 14)
                    .frame(maxWidth: .infinity)
                    .background(Style.page, ignoresSafeAreaEdges: .bottom)
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Style.page.opacity(0), Style.page], startPoint: .top, endPoint: .bottom)
                            .frame(height: 24)
                            .offset(y: -24)
                            .allowsHitTesting(false)
                    }
            } else {
                Color.clear
                    .frame(height: 0)
                    .overlay(alignment: .bottom) {
                        LinearGradient(colors: [Style.page.opacity(0), Style.page], startPoint: .top, endPoint: .bottom)
                            .frame(height: 32)
                    }
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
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
