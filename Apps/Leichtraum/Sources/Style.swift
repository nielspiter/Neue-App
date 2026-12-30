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
    @ScaledMetric(relativeTo: .largeTitle) private var unit: CGFloat = 1

    var body: some View {
        let width = UIScreen.main.bounds.width - 2 * Style.gutter - trailing
        let fitted = TitleFit.size(text, wanted: min(size * unit, tallest), width: width)
        Text(text)
            .font(.system(size: fitted))
            .tracking(-0.03 * fitted)
            .foregroundStyle(Style.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

enum TitleFit {
    /// Größte Schrift bis `wanted`, bei der das längste Wort noch in die Breite passt.
    static func size(_ text: String, wanted: CGFloat, width: CGFloat) -> CGFloat {
        let font = UIFont.systemFont(ofSize: wanted)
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

/// Ein leeres Fach: Haken und Name, rechts „wieder Platz“. Zeigt den Erfolg statt einer Lücke.
struct FreeShelf: View {
    let name: String
    /// Schmale Kachel in „Räume“: nur Haken und Name.
    var isNarrow = false
    var inset: CGFloat = Style.gutter
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 8) {
            DoneMark()
            Text(name).lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            if !isNarrow, !typeSize.isAccessibilitySize {
                Text(T("shelf.free")).foregroundStyle(Style.mute).lineLimit(1)
            }
        }
        .font(.subheadline)
        .foregroundStyle(Style.ink)
        .padding(.leading, inset)
        .padding(.trailing, isNarrow ? 8 : Style.gutter)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Style.soft)
        .accessibilityElement(children: .combine)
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
