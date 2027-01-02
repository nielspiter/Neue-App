import SwiftUI
import UIKit
import PhotoCore

/// Schrift mit ihrer Zeilenhöhe: Onest für Text, Outfit für Zahlen und Überschriften (SIL Open Font License, `Resources/Fonts`).
/// Beides wächst mit der Textgröße des iPhones.
struct Schrift: Equatable {
    enum Face: String {
        case text = "Onest-Regular", bold = "Onest-SemiBold", light = "Outfit-Light", head = "Outfit-Medium"
        /// Natürliche Zeilenhöhe der Schrift, je Punkt Größe.
        var natural: CGFloat { self == .text || self == .bold ? 1.275 : 1.26 }
    }

    let face: Face
    let size: CGFloat
    let line: CGFloat
    let style: Font.TextStyle

    var font: Font { .custom(face.rawValue, size: size, relativeTo: style) }

    /// Größte Schrift: feste Maße statt der Hochrechnung von iOS, die etwas kleiner ausfällt.
    private var largest: (size: CGFloat, line: CGFloat)? {
        guard face == .text || face == .bold else { return nil }
        switch size {
        case 17: return (33, 40)
        case 15: return (30, 37)
        case 13: return (27, 34)
        default: return nil
        }
    }

    func font(at typeSize: DynamicTypeSize) -> Font {
        guard typeSize >= .accessibility2, let largest else { return font }
        return .custom(face.rawValue, fixedSize: largest.size)
    }

    /// Luft zwischen den Zeilen; `percent` ist das Wachstum durch die Textgröße.
    func leading(at typeSize: DynamicTypeSize, percent: CGFloat) -> CGFloat {
        guard typeSize >= .accessibility2, let largest else { return (line - size * face.natural) * percent / 100 }
        return largest.line - largest.size * face.natural
    }

    static let title = Schrift(face: .head, size: 28, line: 34, style: .largeTitle)
    static let event = Schrift(face: .head, size: 22, line: 28, style: .title2)
    /// Was jetzt sofort zu tun ist.
    static let urgent = Schrift(face: .bold, size: 20, line: 26, style: .title3)
    static let t17 = Schrift(face: .text, size: 17, line: 22, style: .body)
    static let t17b = Schrift(face: .bold, size: 17, line: 22, style: .body)
    static let t15 = Schrift(face: .text, size: 15, line: 20, style: .subheadline)
    static let t15b = Schrift(face: .bold, size: 15, line: 20, style: .subheadline)
    static let t13 = Schrift(face: .text, size: 13, line: 18, style: .footnote)
    static let t13b = Schrift(face: .bold, size: 13, line: 18, style: .footnote)
    static let light22 = light(22, 28)

    /// Zahlen und Kürzel, groß und leicht.
    static func light(_ size: CGFloat, _ line: CGFloat) -> Schrift { Schrift(face: .light, size: size, line: line, style: .title2) }
}

private struct Satz: ViewModifier {
    let schrift: Schrift
    @ScaledMetric private var percent: CGFloat
    @Environment(\.dynamicTypeSize) private var typeSize

    init(schrift: Schrift) {
        self.schrift = schrift
        _percent = ScaledMetric(wrappedValue: 100, relativeTo: schrift.style)
    }

    func body(content: Content) -> some View {
        let extra = schrift.leading(at: typeSize, percent: percent)
        content.font(schrift.font(at: typeSize)).lineSpacing(max(0, extra)).padding(.vertical, extra / 2)
    }
}

extension View {
    /// Schrift und Zeilenhöhe zusammen, damit Abstände überall dieselben sind.
    func schrift(_ s: Schrift) -> some View { modifier(Satz(schrift: s)) }

    /// Rand aller Seiten und Blätter.
    func rand() -> some View { padding(.horizontal, Layoutmass.edge) }
}

enum Layoutmass {
    static let edge: CGFloat = 20
}

/// Kleine iPhones (unter 700 pt hoch).
@MainActor
enum Screen {
    /// Auch größere Geräte mit vergrößerter Anzeige sind dann nur 320 pt breit.
    static var isSmall: Bool { UIScreen.main.bounds.height < 700 || UIScreen.main.bounds.width < 360 }
    /// Breite einer Zeile zwischen den Rändern.
    static var row: CGFloat { UIScreen.main.bounds.width - 2 * Layoutmass.edge }
}

// MARK: Lage der Titel

private struct SafeTopKey: EnvironmentKey { static let defaultValue: CGFloat = 59 }

extension EnvironmentValues {
    /// Höhe der Statusleiste, damit Titel auf jedem iPhone an derselben Stelle stehen.
    var safeTop: CGFloat {
        get { self[SafeTopKey.self] }
        set { self[SafeTopKey.self] = newValue }
    }
}

private struct TitlePlace: ViewModifier {
    @Environment(\.safeTop) private var safeTop
    func body(content: Content) -> some View { content.padding(.top, max(4, (Screen.isSmall ? 28 : 66) - safeTop)) }
}

extension View {
    /// Seiten ohne Zurück: Titel bei 66, auf kleinen iPhones bei 28.
    func titlePlace() -> some View { modifier(TitlePlace()) }
}

/// Deckt die Statusleiste, damit Inhalt beim Rollen nicht hinter der Uhr steht.
private struct StatusGround: ViewModifier {
    @Environment(\.safeTop) private var safeTop
    func body(content: Content) -> some View {
        content.overlay(alignment: .top) {
            Palette.paper.frame(height: safeTop).offset(y: -safeTop).allowsHitTesting(false).accessibilityHidden(true)
        }
    }
}

extension View {
    /// Für Seiten, die ohne festen Kopf rollen.
    func statusGround() -> some View { modifier(StatusGround()) }
}

/// Bricht den Titel ausgewogen um: so schmal, wie es ohne eine weitere Zeile geht. Die übrigen Ansichten sind die einzelnen Wörter,
/// unsichtbar; schmaler als das längste Wort wird es nie.
private struct Balanced: Layout {
    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        guard let title = subviews.first else { return .zero }
        let ideal = title.sizeThatFits(.unspecified)
        guard let width = proposal.width, width < ideal.width else { return ideal }
        let full = title.sizeThatFits(ProposedViewSize(width: width, height: nil))
        var narrow = min(width, subviews.dropFirst().map { $0.sizeThatFits(.unspecified).width }.max() ?? width)
        var wide = width
        for _ in 0..<8 where wide - narrow > 1 {
            let middle = (narrow + wide) / 2
            if title.sizeThatFits(ProposedViewSize(width: middle, height: nil)).height > full.height + 1 { narrow = middle } else { wide = middle }
        }
        return CGSize(width: wide, height: full.height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        for view in subviews { view.place(at: bounds.origin, proposal: ProposedViewSize(width: bounds.width, height: nil)) }
    }
}

/// Der eine Titel jeder Seite und jedes Blatts.
struct PageTitle: View {
    let text: String
    var schrift = Schrift.title

    var body: some View {
        Balanced {
            Text(text).tracking(-0.28).schrift(schrift)
            ForEach(Array(text.split(separator: " ").enumerated()), id: \.offset) { _, word in
                Text(String(word)).tracking(-0.28).schrift(schrift).lineLimit(1).hidden().accessibilityHidden(true)
            }
        }
        .foregroundStyle(Palette.ink)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(text)
        .accessibilityAddTraits(.isHeader)
    }
}

/// Titel mit der Zeile, die dazugehört.
struct TitleBlock: View {
    let title: String
    var sub: String = ""
    var schrift = Schrift.t15

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            PageTitle(text: title)
            if !sub.isEmpty { DotText(sub.components(separatedBy: " · ")).schrift(schrift).foregroundStyle(Palette.muted) }
        }
    }
}

// MARK: Köpfe

/// Kopf einer Seite mit Zurück: links der Pfeil, rechts die Handlungen. Bleibt beim Rollen stehen.
struct PageBar<Trailing: View>: View {
    @ViewBuilder let trailing: () -> Trailing
    @Environment(\.dismiss) private var dismiss
    @Environment(\.safeTop) private var safeTop

    var body: some View {
        HStack(spacing: 22) {
            Button { dismiss() } label: {
                Icon(.back, size: 26).foregroundStyle(Palette.ink).padding(.leading, -8)
                    .frame(width: 44, height: 44, alignment: .leading).contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("pay.back"))
            .accessibilityIdentifier("back")
            Spacer(minLength: 0)
            trailing()
        }
        .frame(height: 44)
        .rand()
        .padding(.top, (Screen.isSmall ? 20 : 58) - safeTop)
        .padding(.bottom, Screen.isSmall ? 0 : 5)
        .background(SwipeBack().frame(width: 0, height: 0))
    }
}

/// Ohne Navigationsleiste schaltet iOS das Zurückwischen ab. Hier bleibt es an.
private struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Controller { Controller() }
    func updateUIViewController(_ controller: Controller, context: Context) {}

    final class Controller: UIViewController, UIGestureRecognizerDelegate {
        private weak var before: UIGestureRecognizerDelegate?
        private weak var gesture: UIGestureRecognizer?

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            guard let pop = navigationController?.interactivePopGestureRecognizer, pop.delegate !== self else { return }
            before = pop.delegate
            gesture = pop
            pop.delegate = self
            pop.isEnabled = true
        }

        override func viewWillDisappear(_ animated: Bool) {
            super.viewWillDisappear(animated)
            if gesture?.delegate === self { gesture?.delegate = before }
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            (navigationController?.viewControllers.count ?? 0) > 1
        }
    }
}

/// Textknopf oben rechts, auf Seiten und in Blättern.
struct BarButton: View {
    let title: String
    let action: () -> Void

    init(_ title: String, action: @escaping () -> Void) {
        self.title = title
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Text(title).schrift(.t17b).foregroundStyle(Palette.accent).lineLimit(1).fixedSize()
                .dynamicTypeSize(...DynamicTypeSize.accessibility1)
                .frame(minWidth: 44, minHeight: 44, alignment: .trailing).contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Kopf eines Blatts: Titel links, „Fertig“ oder „Abbrechen“ rechts in derselben Zeile.
struct SheetHead: View {
    let title: String
    var sub: String = ""
    let button: String
    let action: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            HStack(alignment: .top, spacing: 12) {
                PageTitle(text: title)
                BarButton(button, action: action).padding(.vertical, -5)
            }
            if !sub.isEmpty { DotText(sub.components(separatedBy: " · ")).schrift(.t15).foregroundStyle(Palette.muted) }
        }
        .padding(.top, 20)
    }
}

/// Der Kopf eines Blatts bleibt beim Rollen stehen. Bei größter Schrift rollt er mit (`HeadInScroll`), sonst bliebe zu wenig Platz.
private struct PinnedHead: ViewModifier {
    let head: SheetHead
    /// Luft unter dem Kopf, damit gerollter Text nicht an der Unterzeile klebt. Der Inhalt beginnt um so viel höher (`underHead`).
    static let gap: CGFloat = 12
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content.safeAreaInset(edge: .top, spacing: 0) {
            if !typeSize.isAccessibilitySize { head.rand().padding(.bottom, Self.gap).frame(maxWidth: .infinity).background(Palette.sheet) }
        }
    }
}

private struct UnderHead: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize
    func body(content: Content) -> some View { content.padding(.top, typeSize.isAccessibilitySize ? 0 : -PinnedHead.gap) }
}

struct HeadInScroll: View {
    let head: SheetHead
    @Environment(\.dynamicTypeSize) private var typeSize
    var body: some View { if typeSize.isAccessibilitySize { head } }
}

extension View {
    /// Für den Inhalt unter einem festen Kopf.
    func underHead() -> some View { modifier(UnderHead()) }
    func pinnedHead(_ head: SheetHead) -> some View { modifier(PinnedHead(head: head)) }
}

private struct SheetLook: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Palette.sheet)
            .presentationBackground(Palette.sheet)
            .presentationCornerRadius(Screen.isSmall ? 12 : 38)
            .presentationDragIndicator(.hidden)
            .tint(Palette.accent)
    }
}

extension View {
    /// Alle Blätter gleich: eigener Grund, runde Ecken, kein Griff.
    func sheetLook() -> some View { modifier(SheetLook()) }
}

/// Fester Fuß mit dem Knopf der Seite.
struct Foot<Content: View>: View {
    var line = true
    var ground = Palette.paper
    @ViewBuilder let content: () -> Content

    var body: some View {
        VStack(spacing: 0) { content() }
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .rand()
            .padding(.top, 12)
            // Ohne Home-Balken braucht der Knopf unten selbst Luft.
            .padding(.bottom, Screen.isSmall ? 12 : 0)
            .frame(maxWidth: .infinity)
            .background(ground.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { if line { Line() } }
    }
}

// MARK: Zeilen

struct Line: View {
    var body: some View { Rectangle().fill(Palette.hair).frame(height: 1).accessibilityHidden(true) }
}

/// Eine Zeile, überall gleich: Haarlinie oben, innen je 14, mindestens 52. Rechts steht senkrecht mittig, die linke Seite gibt nach.
/// `stacks`: Bei größter Schrift steht der Wert unter der Bezeichnung.
struct Row<Label: View, Value: View>: View {
    var stacks = false
    var line = true
    /// 44 statt 52 hoch, wo auf kleinen iPhones sonst eine Zeile angeschnitten wäre.
    var tight = false
    @ViewBuilder let label: () -> Label
    @ViewBuilder let value: () -> Value
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let under = stacks && typeSize.isAccessibilitySize
        let layout = under ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        VStack(spacing: 0) {
            if line { Line() }
            layout {
                label().frame(maxWidth: .infinity, alignment: .leading)
                value().layoutPriority(under ? 0 : 1)
            }
            .padding(.vertical, tight ? 10 : 14)
            .frame(maxWidth: .infinity, minHeight: tight ? 44 : 52, alignment: .leading)
        }
        .contentShape(Rectangle())
    }
}

extension Row where Label == RowText {
    init(_ text: String, muted: Bool = false, stacks: Bool = false, line: Bool = true, @ViewBuilder value: @escaping () -> Value) {
        self.init(stacks: stacks, line: line, label: { RowText(text: text, color: muted ? Palette.muted : Palette.ink) }, value: value)
    }
}

/// Bezeichnung einer Zeile.
struct RowText: View {
    let text: String
    var color = Palette.ink
    var body: some View {
        Text(text).schrift(.t17).foregroundStyle(color).multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
    }
}

/// Name mit Nebenzeile, links in einer Zeile.
struct NameText: View {
    let name: String
    let parts: [String]
    var tone = Palette.muted

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name).schrift(.t17b).foregroundStyle(Palette.ink)
            DotText(parts).schrift(.t15).foregroundStyle(tone)
        }
        .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
    }
}

/// Zeile, die etwas öffnet, mit Pfeil rechts.
struct OpenRow: View {
    let text: String
    var body: some View { Row(text) { Arrow() }.accessibilityElement(children: .combine) }
}

/// Überschrift eines Abschnitts. 24 darüber, 8 darunter.
struct SectionTitle: View {
    let text: String
    var body: some View {
        Text(text).schrift(.t17b).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
            .padding(.top, 24).padding(.bottom, 8).accessibilityAddTraits(.isHeader)
    }
}

/// Kleiner Satz unter Zeilen.
struct Note: View {
    let text: String
    var top: CGFloat = 12
    var body: some View {
        Text(text).schrift(.t13).foregroundStyle(Palette.muted).fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading).padding(.top, top)
    }
}

/// Schalter 51 × 31, ragt in die Luft der Zeile, damit sie 52 bleibt.
struct SwitchStyle: ToggleStyle {
    func makeBody(configuration: Configuration) -> some View { Knob(isOn: configuration.$isOn) }

    private struct Knob: View {
        @Binding var isOn: Bool
        @Environment(\.accessibilityReduceMotion) private var reduceMotion

        var body: some View {
            Button { withAnimation(reduceMotion ? nil : .snappy(duration: 0.2)) { isOn.toggle() } } label: {
                Capsule().fill(isOn ? Palette.accent : Palette.runwayAhead)
                    .frame(width: 51, height: 31)
                    .overlay(alignment: isOn ? .trailing : .leading) { Circle().fill(.white).padding(2) }
                    .padding(.vertical, -5)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
        }
    }
}

/// Zeile mit Schalter; die ganze Zeile schaltet. `extra` steht vor dem Schalter (eine Uhrzeit), bei größter Schrift darunter.
struct SwitchRow<Extra: View>: View {
    let text: String
    @Binding var isOn: Bool
    @ViewBuilder let extra: () -> Extra
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let big = typeSize.isAccessibilitySize
        VStack(alignment: .leading, spacing: 0) {
            Row(text) {
                HStack(spacing: 14) {
                    if !big { extra() }
                    Toggle(isOn: $isOn) { Text(text) }
                        .toggleStyle(SwitchStyle())
                        .accessibilityRepresentation { Toggle(isOn: $isOn) { Text(text) } }
                }
            }
            .onTapGesture { isOn.toggle() }
            if big { extra().padding(.bottom, 14) }
        }
    }
}

extension SwitchRow where Extra == EmptyView {
    init(_ text: String, isOn: Binding<Bool>) {
        self.init(text: text, isOn: isOn, extra: { EmptyView() })
    }
}

/// Zeile mit Menü: Bezeichnung links, gewählter Wert mit Doppelpfeil. `short` steht in der Zeile, `long` im Menü.
struct MenuRow<Value: Hashable>: View {
    struct Option {
        let value: Value
        let long: String
        let short: String

        init(_ value: Value, _ long: String, short: String? = nil) {
            self.value = value
            self.long = long
            self.short = short ?? long
        }
    }

    let text: String
    @Binding var selection: Value
    let options: [Option]

    var body: some View {
        let chosen = options.first { $0.value == selection }?.short ?? ""
        Row(text, stacks: true) {
            Menu {
                Picker(text, selection: $selection) {
                    ForEach(options.indices, id: \.self) { Text(options[$0].long).tag(options[$0].value) }
                }
            } label: {
                // 44 hoch, ohne die Zeile zu dehnen.
                ChoiceLabel(text: chosen).padding(.vertical, 11).contentShape(Rectangle()).padding(.vertical, -11)
            }
            .accessibilityLabel(text)
            .accessibilityValue(chosen)
        }
    }
}

/// Antworten auf eine Frage: je Zeile ein Kreis, Antippen wählt.
struct AnswerList<Value: Hashable>: View {
    let options: [(Value, String)]
    var chosen: Value?
    let choose: (Value) -> Void

    var body: some View {
        VStack(spacing: 0) {
            ForEach(options.indices, id: \.self) { i in
                let on = options[i].0 == chosen
                Button {
                    Haptics.tick()
                    choose(options[i].0)
                } label: {
                    Row(options[i].1) { mark(on) }
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
                .accessibilityIdentifier("answer.\(i)")
            }
            Line()
        }
    }

    private func mark(_ on: Bool) -> some View {
        ZStack {
            Icon(on ? .disc : .ring).foregroundStyle(on ? Palette.accent : Palette.muted)
            if on { Icon(.tick).foregroundStyle(Palette.onAccent) }
        }
        .padding(.vertical, -1)
    }
}

/// Haken oder Kreuz am Ende einer Zeile.
struct CheckMark: View {
    let passed: Bool
    var body: some View {
        Icon(passed ? .check : .close, size: 20, weight: 2.2).foregroundStyle(passed ? Palette.accent : Palette.ink)
            .accessibilityElement(children: .ignore).accessibilityLabel(T(passed ? "answer.yes" : "answer.no"))
    }
}

// MARK: Text

/// Angaben hintereinander mit Punkt dazwischen. Was nicht mehr passt, beginnt ohne Punkt eine neue Zeile; nie endet eine Zeile mit einem
/// losen Punkt.
struct DotText: View {
    let parts: [String]

    init(_ parts: [String]) { self.parts = parts.filter { !$0.isEmpty } }

    /// Alle Fassungen, die längste erste Zeile zuerst; zuletzt steht jede Angabe für sich.
    static func breaks(_ parts: [String]) -> [[String]] {
        let whole = [parts.joined(separator: " · ")]
        guard parts.count > 1 else { return [whole] }
        let two = stride(from: parts.count - 1, through: 1, by: -1).map { n in
            [parts.prefix(n).joined(separator: " · "), parts.dropFirst(n).joined(separator: " · ")]
        }
        return [whole] + two + (parts.count > 2 ? [parts] : [])
    }

    var body: some View {
        let all = Self.breaks(parts)
        ViewThatFits(in: .horizontal) {
            ForEach(all.indices, id: \.self) { i in
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(all[i].indices, id: \.self) { n in Text(all[i][n]).lineLimit(1) }
                }
            }
            VStack(alignment: .leading, spacing: 0) {
                ForEach(parts.indices, id: \.self) { n in Text(parts[n]).fixedSize(horizontal: false, vertical: true) }
            }
        }
        .multilineTextAlignment(.leading)
    }
}

/// Eingabefeld rechts in einer Zeile. Grün wie alles, was sich hier ändern lässt; leer steht dort „Eintragen“.
struct ValueField: View {
    let label: String
    @Binding var text: String
    let hint: String
    var axis = Axis.horizontal
    var capitals = true
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        TextField(label, text: $text, prompt: Text(verbatim: hint).foregroundStyle(Palette.accent), axis: axis)
            .textInputAutocapitalization(capitals ? .characters : .sentences).autocorrectionDisabled(capitals)
            .schrift(.t17).foregroundStyle(Palette.accent)
            .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
            .frame(minWidth: 90)
    }
}

/// Zeile mit Eingabefeld: Die ganze Zeile öffnet es.
struct FieldRow: View {
    let label: String
    @Binding var text: String
    var hint = T("action.enter")
    var axis = Axis.horizontal
    var capitals = true
    var id = ""
    @FocusState private var focused: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        VStack(spacing: 0) {
            Line()
            layout {
                RowText(text: label).layoutPriority(1)
                ValueField(label: label, text: $text, hint: hint, axis: axis, capitals: capitals).focused($focused).accessibilityIdentifier(id)
            }
            .padding(.vertical, 14)
            .frame(maxWidth: .infinity, minHeight: 52, alignment: .leading)
        }
        .contentShape(Rectangle())
        .onTapGesture { focused = true }
    }
}

// MARK: Knöpfe

/// Voller Knopf 56 (Kapsel) oder Textknopf 44, beide über die ganze Breite.
struct BlockButtonStyle: ButtonStyle {
    var outlined = false
    /// Bei größter Schrift 64 statt 84 hoch, für einen kurzen Text in einer Zeile.
    var low = false
    /// Textknopf gleich unter einem vollen Knopf: Bei größter Schrift 16 Abstand, sonst stoßen beide aneinander.
    var follows = false
    /// Neutral dunkel statt grün: wo etwas nicht klappt, denn Grün heißt auf der Bahn „reicht“.
    var dark = false

    func makeBody(configuration: Configuration) -> some View { BlockButton(configuration: configuration, outlined: outlined, low: low, follows: follows, dark: dark) }
}

private struct BlockButton: View {
    let configuration: ButtonStyleConfiguration
    let outlined: Bool
    let low: Bool
    let follows: Bool
    let dark: Bool
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        configuration.label
            .schrift(.t17b)
            // Höchstens 34 pt.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
            .multilineTextAlignment(.center).padding(.horizontal, outlined ? 0 : 16).padding(.vertical, outlined ? 0 : 8)
            .frame(maxWidth: .infinity, minHeight: outlined ? 44 : !typeSize.isAccessibilitySize ? 56 : low ? 64 : 84)
            .foregroundStyle(outlined ? Palette.accent : isEnabled ? (dark ? Palette.paper : Palette.onAccent) : Palette.disabledInk)
            // Gesperrt bleibt lesbar: eigene Farben statt Durchsichtigkeit.
            .background {
                if !outlined { Capsule().fill(isEnabled ? (dark ? Palette.ink : Palette.accent) : Palette.disabled) }
            }
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.75 : 1)
            // Außerhalb der Tippfläche.
            .padding(.top, follows && typeSize.isAccessibilitySize ? 16 : 0)
    }
}

/// Textknopf an der linken Kante oder am Ende einer Zeile, 44 hoch. `reach`: ragt unsichtbar über den Text hinaus und dehnt nichts. Bei größter
/// Schrift füllt der Text die Fläche fast; dort bekommt er seinen Platz, sonst läge er auf der Zeile darüber.
struct LinkStyle: ButtonStyle {
    var schrift = Schrift.t17b
    var color = Palette.accent
    var reach = false

    func makeBody(configuration: Configuration) -> some View { LinkButton(configuration: configuration, schrift: schrift, color: color, reach: reach) }
}

private struct LinkButton: View {
    let configuration: ButtonStyleConfiguration
    let schrift: Schrift
    let color: Color
    let reach: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        configuration.label.schrift(schrift).foregroundStyle(color)
            .multilineTextAlignment(.leading).fixedSize(horizontal: false, vertical: true)
            .frame(minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
            .padding(.vertical, reach && !typeSize.isAccessibilitySize ? (schrift.line - 44) / 2 : 0)
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

// MARK: Bordkarte

/// Umriss eines Abrisses: zwei Kerben oben und unten über der Lochlinie. Ein Rand läuft auch um die Kerben.
struct TicketShape: Shape {
    /// Breite des Abschnitts rechts der Lochlinie.
    let stub: CGFloat
    var radius: CGFloat = 17
    static let notch: CGFloat = 8

    func path(in r: CGRect) -> Path {
        let n = Self.notch, x = r.maxX - stub, c = min(radius, r.height / 2)
        var p = Path()
        p.move(to: CGPoint(x: r.minX + c, y: r.minY))
        p.addLine(to: CGPoint(x: x - n, y: r.minY))
        p.addArc(center: CGPoint(x: x, y: r.minY), radius: n, startAngle: .degrees(180), endAngle: .degrees(0), clockwise: true)
        p.addLine(to: CGPoint(x: r.maxX - c, y: r.minY))
        p.addArc(center: CGPoint(x: r.maxX - c, y: r.minY + c), radius: c, startAngle: .degrees(270), endAngle: .degrees(360), clockwise: false)
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - c))
        p.addArc(center: CGPoint(x: r.maxX - c, y: r.maxY - c), radius: c, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: x + n, y: r.maxY))
        p.addArc(center: CGPoint(x: x, y: r.maxY), radius: n, startAngle: .degrees(360), endAngle: .degrees(180), clockwise: true)
        p.addLine(to: CGPoint(x: r.minX + c, y: r.maxY))
        p.addArc(center: CGPoint(x: r.minX + c, y: r.maxY - c), radius: c, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + c))
        p.addArc(center: CGPoint(x: r.minX + c, y: r.minY + c), radius: c, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }
}

/// Weiße Karte mit Haarlinie.
struct CardGround: View {
    var body: some View {
        RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).fill(Palette.card)
            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).strokeBorder(Palette.hair, lineWidth: 1))
    }
}

/// Bordkarte mit Lochlinie: oben und unten Inhalt, dazwischen Kerben links und rechts.
struct AddPass<Top: View, Bottom: View>: View {
    @ViewBuilder let top: () -> Top
    @ViewBuilder let bottom: () -> Bottom

    var body: some View {
        VStack(spacing: 0) {
            top()
            GeometryReader { geo in
                Path { p in
                    p.move(to: CGPoint(x: 14, y: 0))
                    p.addLine(to: CGPoint(x: geo.size.width - 14, y: 0))
                }
                .stroke(Palette.runwayAhead, style: StrokeStyle(lineWidth: 1.5, dash: [4.5, 4]))
                notch(right: false).position(x: 0, y: 0)
                notch(right: true).position(x: geo.size.width, y: 0)
            }
            .frame(height: 1)
            .zIndex(1)
            bottom()
        }
        .frame(maxWidth: .infinity)
        // Rand im Hintergrund, damit die Kerben ihn überdecken.
        .background { CardGround() }
    }

    /// Halb in die Karte geschnitten: Die Fläche der Seite deckt den Rand, nur die innere Hälfte hat eine Linie.
    private func notch(right: Bool) -> some View {
        Circle().fill(Palette.paper).frame(width: 18, height: 18)
            .overlay(Circle().trim(from: 0, to: 0.5).rotation(.degrees(right ? 90 : -90)).stroke(Palette.hair, lineWidth: 1))
            .accessibilityHidden(true)
    }
}

/// Leere Bordkarte: Platz für zwei Kürzel, darunter blass der Code, mit dem sie sich füllt.
struct EmptyPass: View {
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            // Bei größter Schrift bleibt nur der obere Teil, damit beide Knöpfe ohne Rollen da sind.
            if typeSize.isAccessibilitySize {
                codes.frame(height: 110).background { CardGround() }
            } else {
                AddPass { codes.frame(height: Screen.isSmall ? 70 : 110) } bottom: {
                    CodeArt(color: Palette.ghost).padding(.vertical, Screen.isSmall ? 20 : 32)
                }
            }
        }
        .accessibilityHidden(true)
    }

    private var codes: some View {
        HStack {
            blank
            Spacer(minLength: 8)
            Icon(.plane, size: 28).foregroundStyle(Palette.ghost)
            Spacer(minLength: 8)
            blank
        }
        .padding(.horizontal, 26)
    }

    private var blank: some View {
        HStack(spacing: 12) {
            ForEach(0..<3, id: \.self) { _ in Capsule().fill(Palette.ghost).frame(width: 18, height: 2.5) }
        }
    }
}

/// Bordkarte in voller Breite: oben Abflug und Ankunft groß, unter der Lochlinie bis zu drei Angaben. Was nicht eingetragen ist, fehlt; ohne jede
/// Angabe ist es eine Karte ohne Lochlinie.
struct WidePass: View {
    struct Side {
        let code: String
        let clock: String
        let label: String
        /// Bei Verspätung: was geplant war.
        var planned: String = ""
    }

    struct Field: Identifiable {
        let label: String
        let value: String
        var id: String { label }
    }

    let from: Side
    let to: Side
    /// Nummer, Flugzeit, Entfernung, Flugzeug.
    let notes: [String]
    let fields: [Field]
    @Environment(\.dynamicTypeSize) private var typeSize

    /// Nur was eingetragen ist.
    var shown: [Field] { fields.filter { !$0.value.isEmpty } }

    var body: some View {
        if shown.isEmpty {
            times.padding(.bottom, 14).background { CardGround() }
        } else {
            AddPass { times.padding(.bottom, 12) } bottom: {
                Group {
                    // Sehr große Schrift: Bezeichnung links, Wert rechts, eine Zeile je Angabe.
                    if typeSize.isAccessibilitySize { VStack(spacing: 0) { ForEach(shown) { pair($0.label, $0.value) } } } else {
                        HStack(alignment: .top, spacing: 8) { ForEach(shown) { column($0) } }
                    }
                }
                .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 14)
            }
        }
    }

    private var times: some View {
        Group {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 0) {
                    end(from)
                    end(to)
                    DotText(notes).schrift(.t13).foregroundStyle(Palette.muted).padding(.top, 4)
                }
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(alignment: .top, spacing: 8) { side(from, .leading); Spacer(minLength: 0); side(to, .trailing) }
                    DotText(notes).schrift(.t13).foregroundStyle(Palette.muted)
                }
            }
        }
        .padding(.horizontal, 16).padding(.top, 14)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func column(_ f: Field) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(f.label).schrift(.t13).foregroundStyle(Palette.muted)
            Text(f.value).schrift(.light22).foregroundStyle(Palette.ink).lineLimit(2)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private func pair(_ label: String, _ value: String) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Text(label).schrift(.t17).foregroundStyle(Palette.muted)
            Spacer(minLength: 0)
            Text(value).font(.custom("Outfit-Light", fixedSize: 38)).foregroundStyle(Palette.ink).multilineTextAlignment(.trailing)
        }
        .accessibilityElement(children: .combine)
    }

    /// Ein Ende der Strecke. „Abflug“ und „Ankunft“ hört nur, wer sich die Seite vorlesen lässt.
    private func end(_ s: Side) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            pair(s.code, s.clock)
            if !s.planned.isEmpty { Text(s.planned).schrift(.t13b).foregroundStyle(Palette.ink) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel([s.label, s.code, s.clock, s.planned].filter { !$0.isEmpty }.joined(separator: ", "))
    }

    private func side(_ s: Side, _ align: HorizontalAlignment) -> some View {
        VStack(alignment: align, spacing: 0) {
            Text(s.code).schrift(.t17).foregroundStyle(Palette.muted)
            Text(s.clock).schrift(.light(34, 42)).foregroundStyle(Palette.ink).lineLimit(1).fixedSize()
            Text(s.label).schrift(.t13).foregroundStyle(Palette.muted)
            if !s.planned.isEmpty { Text(s.planned).schrift(.t13b).foregroundStyle(Palette.ink) }
        }
        .accessibilityElement(children: .combine)
    }
}

extension WidePass {
    init(flight f: Flight) {
        let a = f.originAirport?.timeZone, b = f.destinationAirport?.timeZone
        func planned(_ minutes: Int, _ date: Date, _ tz: TimeZone?) -> String { abs(minutes) >= 15 ? T("detail.planned", date.clock(in: tz)) : "" }
        var landing = T(f.isCancelled && f.actualArrival == nil ? "detail.arrivalPlanned" : f.arrivalIsEstimate ? "conn.estimated" : "detail.arrival")
        // Anderer Tag als der Abflug oder über die Datumsgrenze: Der Tag steht dabei.
        if f.arrivalNeedsDay { landing += " " + f.arrival.shortDay(in: b) }
        self.init(
            from: Side(code: f.origin, clock: f.departure.clock(in: a), label: T(f.isCancelled ? "detail.departurePlanned" : "detail.departure"),
                       planned: planned(f.departureDelayMinutes, f.scheduledDeparture, a)),
            to: Side(code: f.destination, clock: f.arrival.clock(in: b), label: landing, planned: planned(f.arrivalDelayMinutes, f.scheduledArrival, b)),
            notes: [f.displayNumber, f.durationMinutes.hoursMinutes, f.distanceKm.map { $0.whole + "\u{00A0}km" } ?? "", f.aircraft],
            fields: [Field(label: T("detail.gate"), value: f.gate), Field(label: T("detail.seat"), value: f.seat),
                     Field(label: T("detail.terminal"), value: f.terminal)]
        )
    }
}

/// Kennzeichnung für VoiceOver und Unterzeilen: Beispieldaten dürfen nie wie echte aussehen.
extension Flight {
    var sampleMark: String { isSample ? T("sample.tag") : "" }
}
