import SwiftUI
import UIKit
import PhotoCore

/// Schrift: Inter (variabel, SIL Open Font License, `Resources/Fonts`) in sechs Stufen. Jede Stufe wächst mit der Textgröße des
/// iPhones, aber nur bis zu ihrer Grenze, damit auch bei der größten Schrift ganze Wörter in die Zeile passen.
enum TextRole {
    /// `hero`: Einstieg und Zusage. `plan`: Titel eines Plans unter seinem Bild. `lead`: was eine Person über sich schreibt, eine Spur größer als Fließtext.
    case hero, first, title, plan, heading, lead, body, button, chip, note, foot, mark, time, number, day

    var size: CGFloat {
        switch self {
        case .hero: return 38
        case .first: return 34
        case .title: return 28
        case .plan: return 22
        case .heading: return 20
        case .lead: return 19
        case .body, .button: return 17
        case .chip, .note: return 15
        case .foot: return 13
        case .mark: return 12
        case .time: return 40
        case .number: return 40
        case .day: return 19
        }
    }

    /// Größte Größe bei der größten Textgröße.
    var cap: CGFloat {
        switch self {
        case .hero, .first, .title: return 50
        case .plan, .heading, .lead, .body: return 44
        case .button: return 38
        case .chip: return 40
        case .note: return 36
        case .foot: return 34
        case .mark: return 28
        case .time: return 48
        case .number: return 60
        case .day: return 34
        }
    }

    var weight: Font.Weight {
        switch self {
        case .hero, .first, .title, .plan, .heading, .button: return .semibold
        case .chip, .mark: return .medium
        case .time, .number: return .light
        case .lead, .body, .note, .foot, .day: return .regular
        }
    }

    /// Laufweite als Anteil der Schriftgröße.
    var tracking: CGFloat {
        switch self {
        case .hero, .first, .title: return -0.028
        case .plan, .heading: return -0.02
        case .lead, .body, .button, .chip, .day: return -0.012
        case .time, .number: return -0.035
        case .note: return -0.005
        case .foot, .mark: return 0
        }
    }

    /// Zusätzlicher Abstand zwischen den Zeilen, als Anteil der Schriftgröße (Inter bringt 1,21 mit).
    var leading: CGFloat {
        switch self {
        case .lead, .body, .note, .foot: return 0.16
        case .plan, .heading, .chip, .mark: return 0.04
        default: return 0
        }
    }

    private var metrics: UIFontMetrics {
        switch self {
        case .hero, .first, .number, .time: return UIFontMetrics(forTextStyle: .largeTitle)
        case .title: return UIFontMetrics(forTextStyle: .title1)
        case .plan, .heading, .lead, .day: return UIFontMetrics(forTextStyle: .title3)
        case .body, .button: return UIFontMetrics(forTextStyle: .body)
        case .chip, .note: return UIFontMetrics(forTextStyle: .subheadline)
        case .foot: return UIFontMetrics(forTextStyle: .footnote)
        case .mark: return UIFontMetrics(forTextStyle: .caption1)
        }
    }

    func points(_ typeSize: DynamicTypeSize) -> CGFloat {
        let traits = UITraitCollection(preferredContentSizeCategory: Typo.category(typeSize))
        return min(cap, metrics.scaledValue(for: size, compatibleWith: traits))
    }
}

enum Typo {
    static func inter(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .custom("Inter", fixedSize: size).weight(weight)
    }

    static func category(_ size: DynamicTypeSize) -> UIContentSizeCategory {
        switch size {
        case .xSmall: return .extraSmall
        case .small: return .small
        case .medium: return .medium
        case .large: return .large
        case .xLarge: return .extraLarge
        case .xxLarge: return .extraExtraLarge
        case .xxxLarge: return .extraExtraExtraLarge
        case .accessibility1: return .accessibilityMedium
        case .accessibility2: return .accessibilityLarge
        case .accessibility3: return .accessibilityExtraLarge
        case .accessibility4: return .accessibilityExtraExtraLarge
        case .accessibility5: return .accessibilityExtraExtraExtraLarge
        @unknown default: return .large
        }
    }

    /// Größte Schrift, bei der das längste Wort noch ganz in `width` passt. SwiftUI würde es sonst mitten im Wort trennen.
    static func fitting(_ text: String, size: CGFloat, width: CGFloat) -> CGFloat {
        let words = text.split { $0 == " " || $0 == "\n" || $0 == "-" || $0 == "–" }.sorted { $0.count > $1.count }.prefix(3)
        guard !words.isEmpty, width > 0 else { return size }
        let font = UIFont(name: "Inter", size: size) ?? UIFont.systemFont(ofSize: size)
        // 6 % Zugabe: Gemessen wird das normale Gewicht, halbfett läuft etwas breiter.
        let widest = words.map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        let needed = widest * 1.06
        return needed <= width ? size : max(13, size * width / needed)
    }

    @MainActor static var screenWidth: CGFloat { UIScreen.main.bounds.width }
    @MainActor static var screenHeight: CGFloat { UIScreen.main.bounds.height }
}

/// Der eine Textbaustein der App: Rolle, Farbe, ganze Wörter bei jeder Schriftgröße.
struct Txt: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    private let text: String
    private let role: TextRole
    private let color: Color?
    private let weight: Font.Weight?
    private let inset: CGFloat

    /// - Parameters:
    ///   - color: `nil` übernimmt die Farbe der Umgebung (Knöpfe).
    ///   - inset: was links und rechts zusammen nicht für den Text da ist.
    init(_ text: String, _ role: TextRole = .body, _ color: Color? = Palette.ink, weight: Font.Weight? = nil, inset: CGFloat = 40) {
        self.text = text
        self.role = role
        self.color = color
        self.weight = weight
        self.inset = inset
    }

    var body: some View {
        let points = size
        let styled = Text(text)
            .font(role == .time || role == .number || role == .day ? font(points).monospacedDigit() : font(points))
            .tracking(points * role.tracking)
        return Group {
            if let color { styled.foregroundStyle(color) } else { styled }
        }
        .lineSpacing(points * role.leading)
        .fixedSize(horizontal: false, vertical: true)
    }

    private var size: CGFloat {
        let points = role.points(typeSize)
        guard typeSize > .large else { return points }
        return Typo.fitting(text, size: points, width: Typo.screenWidth - inset)
    }

    private func font(_ points: CGFloat) -> Font { Typo.inter(points, weight ?? role.weight) }
}

extension View {
    /// Eingabefelder: dieselbe Schrift wie `Txt`.
    func fieldFont(_ role: TextRole = .body) -> some View { modifier(FieldFont(role: role)) }
}

/// Platzhalter in Eingabefeldern: grau, aber gut lesbar (Apples eigener ist auf hellem Grund sehr blass).
func fieldPrompt(_ text: String) -> Text { Text(verbatim: text).foregroundColor(Palette.sub) }

private struct FieldFont: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize
    let role: TextRole

    func body(content: Content) -> some View {
        content.font(Typo.inter(role.points(typeSize), role.weight))
    }
}

// MARK: Kleine Bausteine

/// Haarlinie zwischen Zeilen.
struct Hair: View {
    var body: some View {
        Rectangle().fill(Palette.hair).frame(height: 1).accessibilityHidden(true)
    }
}

/// Kleine graue Marke („Beispiel“), 22 hoch.
struct Mark: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let text: String

    var body: some View {
        Txt(text, .mark, Palette.sub, inset: 60)
            .padding(.horizontal, 9)
            .padding(.vertical, 3)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: typeSize.isAccessibilitySize ? 16 : 11, style: .continuous))
    }
}

/// Marke an einer erfundenen Person, überall derselbe Wortlaut.
struct SampleMark: View {
    var body: some View {
        Mark(text: T("sample.person"))
    }
}

/// Zeichen „echt“ (Echtheits-Prüfung bestanden).
struct VerifiedMark: View {
    var date: Date?

    var body: some View {
        let label = date.map { T("verified.short.date", $0.dayMonth) } ?? T("verified.short")
        HStack(spacing: 4) {
            Image(systemName: "checkmark.shield").font(.system(size: 13, weight: .semibold))
            Txt(label, .foot, nil, weight: .semibold)
        }
        .foregroundStyle(Palette.accent)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
    }
}

/// Was hinter dem Namen steht: „Beispiel“ bei erfundenen Personen, sonst „echt“, wenn geprüft.
struct PersonMark: View {
    let person: Person

    var body: some View {
        if person.isSample { SampleMark() } else if let date = person.verifiedAt { VerifiedMark(date: date) }
    }
}

/// Das Aussehen jedes runden Knopfs: 44 groß, Zeichen 16 halbfett, kühles Grau oder Jade.
struct RoundSymbol: View {
    let symbol: String
    var active = false
    /// Gerade nicht benutzbar (Senden ohne Text).
    var muted = false
    /// Auf einem Bild: Seitengrund statt Grau, damit der Knopf sich abhebt.
    var onPicture = false

    var body: some View {
        Image(systemName: symbol).font(.system(size: 16, weight: .semibold))
            .foregroundStyle(active ? Palette.onAccent : muted ? Palette.sub : Palette.ink)
            .frame(width: 44, height: 44)
            .background(active ? Palette.accent : onPicture ? Palette.paper : Palette.card, in: Circle())
            .contentShape(Circle())
    }
}

/// Runder Symbolknopf, 44 groß.
struct RoundButton: View {
    let symbol: String
    let label: String
    /// Gefüllt, solange etwas eingeschaltet ist (Filter).
    var active = false
    var onPicture = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            RoundSymbol(symbol: symbol, active: active, onPicture: onPicture)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Kopf jeder Seite, die sich von unten öffnet: links leise, worum es geht, rechts immer das runde X. Steht fest, damit man bei
/// jeder Schriftgröße und an jeder Stelle schließen kann.
struct SheetTop: View {
    var title = ""
    let onClose: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 12) {
            if !title.isEmpty, !typeSize.isAccessibilitySize { Txt(title, .note, Palette.sub) }
            Spacer(minLength: 0)
            RoundButton(symbol: "xmark", label: C("common.close")) {
                Haptics.tap()
                onClose()
            }
        }
        .frame(minHeight: 50)
        .padding(.horizontal, Palette.margin)
        .padding(.top, 6)
        .background(Palette.paper)
    }
}

/// Kopf eines Reiters: Titel in einer Zeile, rechts eine Aktion.
struct PageTitle<Trailing: View>: View {
    let text: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        HStack(alignment: .center, spacing: 8) {
            Txt(text, .title, inset: 100)
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .frame(minHeight: 50)
        .padding(.top, 6)
    }
}

extension PageTitle where Trailing == EmptyView {
    init(_ text: String) {
        self.init(text: text) { EmptyView() }
    }
}

/// Zwischentitel.
struct Heading: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Txt(text, .heading)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Kleine graue Zeile (13 Punkt).
struct FootLine: View {
    let text: String
    var centered = false

    var body: some View {
        Txt(text, .foot, Palette.sub)
            .multilineTextAlignment(centered ? .center : .leading)
            .frame(maxWidth: .infinity, alignment: centered ? .center : .leading)
    }
}

/// Zwei Angaben hintereinander („Wieden · 2 Std.“). Passen sie nicht in eine Zeile, stehen sie untereinander: So bleibt nie ein „·“
/// allein am Ende einer Zeile.
struct PairLine: View {
    let first: String
    let second: String
    var color: Color = Palette.sub

    var body: some View {
        ViewThatFits(in: .horizontal) {
            Txt(first + " · " + second, .note, color).fixedSize()
            VStack(alignment: .leading, spacing: 1) {
                Txt(first, .note, color)
                Txt(second, .note, color)
            }
        }
    }
}

/// Drei-Punkte-Knopf für selten Gebrauchtes (Melden, Zurückziehen). Gebaut wie `RoundButton`.
struct MoreMenu<Items: View>: View {
    var onPicture = false
    @ViewBuilder var items: Items

    var body: some View {
        Menu { items } label: {
            RoundSymbol(symbol: "ellipsis", onPicture: onPicture)
        }
        .accessibilityLabel(T("mine.more"))
        .accessibilityIdentifier("moreMenu")
    }
}

/// Jade-Knopf, zweiter Knopf (kühles Grau), leiser Knopf ohne Fläche und kleine Knöpfe. Volle Kapsel; bei mehreren Zeilen bleibt die Ecke 36.
struct PillButtonStyle: ButtonStyle {
    enum Look { case main, second, plain }
    var look: Look = .main
    var height: CGFloat = 54
    @Environment(\.isEnabled) private var enabled

    func makeBody(configuration: Configuration) -> some View {
        let shape = RoundedRectangle(cornerRadius: min(height / 2, 36), style: .continuous)
        configuration.label
            // Gesperrt: ruhige Fläche mit lesbarer Schrift statt eines durchscheinenden Knopfs.
            .foregroundStyle(enabled ? textColor : Palette.sub)
            .multilineTextAlignment(.center)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(enabled ? fill : Palette.card, in: shape)
            .opacity(configuration.isPressed ? 0.8 : 1)
            .contentShape(shape)
    }

    private var textColor: Color {
        switch look {
        case .main: return Palette.onAccent
        case .second, .plain: return Palette.ink
        }
    }

    private var fill: Color {
        switch look {
        case .main: return Palette.accent
        case .second: return Palette.second
        case .plain: return .clear
        }
    }
}

/// Knopf mit Text.
struct Pill: View {
    let title: String
    var look: PillButtonStyle.Look = .main
    var small = false
    var height: CGFloat = 54
    let action: () -> Void

    init(_ title: String, _ look: PillButtonStyle.Look = .main, small: Bool = false, height: CGFloat = 54, action: @escaping () -> Void) {
        self.title = title
        self.look = look
        self.small = small
        self.height = small ? 44 : height
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Txt(title, small ? .chip : .button, nil, weight: look == .plain ? .medium : .semibold, inset: 68)
        }
        .buttonStyle(PillButtonStyle(look: look, height: height))
    }
}

/// Leiser Textknopf in Jade, mindestens 44 hoch.
struct LinkButton: View {
    let title: String
    var role: TextRole = .chip
    let action: () -> Void

    init(_ title: String, _ role: TextRole = .chip, action: @escaping () -> Void) {
        self.title = title
        self.role = role
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Txt(title, role, Palette.accent, weight: .semibold)
                .multilineTextAlignment(.leading)
                .frame(minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

/// Inhalt einer Wahlkapsel, 44 hoch. Bei sehr großer Schrift eine volle Zeile. Gewählt ist sie voll grün,
/// sonst nur eine feine Linie; auf Grau steht allein, was eine Liste öffnet (`wide`).
struct ChipLabel: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var selected = false
    /// Zeichen rechts: „×“ zum Wegnehmen, Auf-ab für eine Auswahl.
    var symbol: String?
    /// Volle Breite, Zeichen am rechten Rand (Stadtteil, Dauer).
    var wide = false

    var body: some View {
        let full = wide || typeSize.isAccessibilitySize
        HStack(spacing: 7) {
            Txt(title, .chip, nil, weight: selected ? .semibold : .medium, inset: symbol == nil ? 76 : 112)
                .multilineTextAlignment(.leading)
            if full { Spacer(minLength: 0) }
            if let symbol {
                Image(systemName: symbol).font(.system(size: typeSize.isAccessibilitySize ? 20 : 12, weight: .semibold))
                    .foregroundStyle(selected ? Palette.onAccent : Palette.sub)
                    .accessibilityHidden(true)
            }
        }
        .foregroundStyle(selected ? Palette.onAccent : Palette.ink)
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .frame(maxWidth: full ? .infinity : nil, minHeight: 44)
        .background(selected ? Palette.accent : wide ? Palette.card : Palette.paper, in: RoundedRectangle(cornerRadius: 22, style: .continuous))
        .overlay {
            if !selected, !wide { RoundedRectangle(cornerRadius: 22, style: .continuous).strokeBorder(Palette.line, lineWidth: 1) }
        }
        .contentShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
    }
}

/// Wählbare Kapsel.
struct Chip: View {
    let title: String
    var selected = false
    var symbol: String?
    let action: () -> Void

    var body: some View {
        Button(action: action) { ChipLabel(title: title, selected: selected, symbol: symbol) }
            .buttonStyle(.plain)
            .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

/// Reihe von Kapseln, die umbricht; bei sehr großer Schrift untereinander.
struct ChipRow<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder var content: Content

    var body: some View {
        if typeSize.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 10) { content }
        } else {
            FlowLayout(spacing: 8) { content }
        }
    }
}

/// Nebeneinander, wenn alles in eine Zeile passt; bei sehr großer Schrift untereinander.
struct SideBySide<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var spacing: CGFloat = 8
    @ViewBuilder var content: Content

    var body: some View {
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: spacing))
        layout { content }
    }
}

/// Eingabefeld: feine Kontur auf dem Seitengrund, volle Rundung. So sieht ein Feld nie aus wie ein grauer Knopf.
struct FieldBox: ViewModifier {
    var height: CGFloat = 52
    func body(content: Content) -> some View {
        content
            .fieldFont()
            .foregroundStyle(Palette.ink)
            .tint(Palette.accent)
            .padding(.horizontal, 18)
            .padding(.vertical, 10)
            .frame(minHeight: height)
            .background(Palette.paper, in: RoundedRectangle(cornerRadius: height / 2, style: .continuous))
            .overlay { RoundedRectangle(cornerRadius: height / 2, style: .continuous).strokeBorder(Palette.ring, lineWidth: 1) }
    }
}

/// Listenzeile, 50 hoch: Titel, rechts leise ein Wert und ein Zeichen. Darunter steht nur dann eine Erklärung, wenn sie einen
/// Zustand nennt.
struct ListRow: View {
    let title: String
    var value: String?
    var detail: String?
    /// Pfeil nach rechts, Pfeil nach außen (Internetseite), Auf-ab (Auswahl) oder nichts.
    var symbol: String? = "chevron.right"
    var color: Color = Palette.ink
    /// Zeichen vor dem Titel.
    var icon: String?
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                if let icon {
                    Image(systemName: icon).font(.system(size: 18)).foregroundStyle(Palette.ink).frame(width: 22)
                        .accessibilityHidden(true)
                }
                VStack(alignment: .leading, spacing: 2) {
                    Txt(title, .body, color, inset: 90)
                    if let detail { Txt(detail, .foot, Palette.sub, inset: 90) }
                    if let value, typeSize.isAccessibilitySize { Txt(value, .note, Palette.sub, inset: 90) }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if let value, !typeSize.isAccessibilitySize {
                    Txt(value, .note, Palette.sub).multilineTextAlignment(.trailing)
                }
                if let symbol {
                    Image(systemName: symbol).font(.system(size: 13, weight: .semibold)).foregroundStyle(Palette.sub)
                        .accessibilityHidden(true)
                }
            }
            .multilineTextAlignment(.leading)
            .padding(.vertical, 8)
            .frame(minHeight: 50)
            .contentShape(Rectangle())
            Hair()
        }
    }
}

/// Schalterzeile, 50 hoch.
struct SwitchRow: View {
    let title: String
    var icon: String?
    @Binding var isOn: Bool

    var body: some View {
        VStack(spacing: 0) {
            Toggle(isOn: $isOn) {
                HStack(spacing: 12) {
                    if let icon {
                        Image(systemName: icon).font(.system(size: 18)).foregroundStyle(Palette.ink).frame(width: 22)
                            .accessibilityHidden(true)
                    }
                    Txt(title, .body, inset: 140)
                }
            }
            .toggleStyle(DuoToggleStyle())
            .padding(.vertical, 8)
            .frame(minHeight: 50)
            Hair()
        }
    }
}

/// Schalter mit festen Maßen (51 × 31): Der von iOS ist je nach Fassung breiter als sein Platz und ragt dann rechts über die
/// Trennlinie. Die ganze Zeile schaltet; vorgelesen wird sie als gewöhnlicher Schalter.
struct DuoToggleStyle: ToggleStyle {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        Button {
            Haptics.tick()
            withAnimation(reduceMotion ? nil : .easeOut(duration: 0.18)) { configuration.isOn.toggle() }
        } label: {
            HStack(spacing: 12) {
                configuration.label.frame(maxWidth: .infinity, alignment: .leading)
                track(configuration.isOn)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }.toggleStyle(.switch)
        }
    }

    private func track(_ on: Bool) -> some View {
        Capsule().fill(on ? Palette.accent : Palette.off)
            .frame(width: 51, height: 31)
            .overlay(alignment: on ? .trailing : .leading) {
                Circle().fill(on ? Palette.onAccent : Color.white).padding(2).frame(width: 31, height: 31)
            }
    }
}

// MARK: Seiten

/// Bildschirm-Hintergrund (Weiß, dunkel ein grünliches Schwarz; ohne Verlauf).
extension View {
    func paperBackground() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }

    /// Für Seiten ohne Titelleiste: Beim Blättern läuft der Inhalt nicht unter Uhr und Batterie durch.
    /// `soft`: Was dort hinausläuft, endet weich statt an einer harten Kante.
    func clearStatusBar(soft: Bool = false) -> some View {
        overlay(alignment: .top) {
            SoftEdge(edge: .top).frame(height: 24).opacity(soft ? 1 : 0)
        }
        .overlay(alignment: .top) {
            Color.clear.frame(height: 1).background(Palette.paper, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Seiten bei sehr großer Schrift ohne festen Fuß: Der Text läuft bis an den unteren Rand und blendet dort weich aus. Keine Linie, kein
    /// leerer Streifen. Am Ende der Seite steht die letzte Zeile über dem Verlauf (24 Punkt Luft).
    func clearHomeBar(_ on: Bool) -> some View {
        overlay(alignment: .bottom) {
            if on {
                GeometryReader { geo in
                    // Nur der Balken am unteren Rand zählt, nicht eine offene Tastatur.
                    let bar = min(geo.safeAreaInsets.bottom, 40)
                    VStack(spacing: 0) {
                        Spacer(minLength: 0)
                        SoftEdge(edge: .bottom).frame(height: 24 + bar)
                    }
                    .ignoresSafeArea(.container, edges: .bottom)
                }
                .allowsHitTesting(false)
            }
        }
    }

    /// Geschobene Seite: oben links der Pfeil, rechts höchstens ein Knopf, beide gebaut wie auf den Reitern. Der Titel steht im Inhalt.
    func pushedPage() -> some View { pushedPage { EmptyView() } }

    func pushedPage<Trailing: View>(@ViewBuilder trailing: () -> Trailing) -> some View {
        modifier(PushedPage(style: .bar, trailing: trailing()))
    }

    /// Geschobene Seite mit Bild bis an den oberen Rand: Die Knöpfe liegen auf dem Bild. Ist es weggerollt (`covered`), steht hinter
    /// ihnen und hinter der Uhr wieder der Seitengrund.
    func pushedPage<Trailing: View>(overPicture: Bool, covered: Bool, @ViewBuilder trailing: () -> Trailing) -> some View {
        modifier(PushedPage(style: overPicture ? .picture(covered: covered) : .bar, trailing: trailing()))
    }

    func paywallCover(_ isPresented: Binding<Bool>) -> some View {
        modifier(PaywallCover(isPresented: isPresented))
    }
}

/// Weicher Übergang zum Seitengrund am oberen oder unteren Rand.
struct SoftEdge: View {
    let edge: VerticalEdge

    var body: some View {
        LinearGradient(colors: [Palette.paper, Palette.paper.opacity(0)],
                       startPoint: edge == .top ? .top : .bottom, endPoint: edge == .top ? .bottom : .top)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Kopf einer geschobenen Seite statt der Systemleiste: So sind alle runden Knöpfe der App gleich. Zurückwischen bleibt.
private struct PushedPage<Trailing: View>: ViewModifier {
    enum Style: Equatable {
        case bar
        case picture(covered: Bool)
    }

    @Environment(\.dismiss) private var dismiss
    let style: Style
    let trailing: Trailing

    func body(content: Content) -> some View {
        Group {
            switch style {
            case .bar:
                VStack(spacing: 0) {
                    buttons
                    content.frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            case .picture(let covered):
                content.frame(maxWidth: .infinity, maxHeight: .infinity)
                    .overlay(alignment: .top) {
                        buttons.background {
                            if covered { Palette.paper.ignoresSafeArea(edges: .top) }
                        }
                    }
            }
        }
        .paperBackground()
        .background { SwipeBack().accessibilityHidden(true) }
        .navigationTitle("")
        .toolbar(.hidden, for: .navigationBar)
    }

    private var buttons: some View {
        HStack(spacing: 12) {
            RoundButton(symbol: "chevron.left", label: T("common.back"), onPicture: style == .picture(covered: false)) { dismiss() }
                .accessibilityIdentifier("backButton")
            Spacer(minLength: 0)
            trailing
        }
        .frame(minHeight: 50)
        .padding(.horizontal, Palette.margin)
        .padding(.top, 6)
        .padding(.bottom, 4)
    }
}

/// Ohne Systemleiste schaltet iOS das Zurückwischen vom Rand ab. Hier wird es wieder eingeschaltet, nur auf geschobenen Seiten.
private struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Host { Host() }
    func updateUIViewController(_ controller: Host, context: Context) {}

    final class Host: UIViewController {
        override func viewDidAppear(_ animated: Bool) {
            super.viewDidAppear(animated)
            guard let gesture = navigationController?.interactivePopGestureRecognizer else { return }
            gesture.delegate = SwipeBackGate.shared
            gesture.isEnabled = true
        }
    }
}

/// Lässt das Wischen nur zu, wenn es eine Seite zurück gibt: Auf der untersten Seite bliebe die App sonst hängen.
@MainActor
private final class SwipeBackGate: NSObject, UIGestureRecognizerDelegate {
    static let shared = SwipeBackGate()

    func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        guard let navigation = gestureRecognizer.view?.next as? UINavigationController else { return false }
        return navigation.viewControllers.count > 1 && navigation.transitionCoordinator == nil
    }
}

/// Fester Bereich am unteren Rand mit dem Hauptknopf: deckender Grund, oben eine Linie, damit Text dort sichtbar unter eine Kante
/// läuft und nie halb ausgeblendet wirkt. Bei sehr großer Schrift steht hier höchstens der Hauptknopf; sonst
/// steht der Inhalt am Ende der Seite und rollt mit.
struct BottomArea<Content: View>: View {
    /// Ohne Linie, wenn darüber nichts wegrollt (Seite mit Bild, die ganz auf den Bildschirm passt) oder der Text dort weich endet
    /// (Plan-Seite).
    var line = true
    @ViewBuilder var content: Content

    var body: some View {
        VStack(spacing: 9) { content }
            .padding(.horizontal, Palette.margin)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .frame(maxWidth: .infinity)
            .background(Palette.paper)
            .overlay(alignment: .top) { if line { Hair() } }
    }
}

/// Seite mit Inhalt zum Blättern und dem Hauptknopf unten (`BottomArea`), bei sehr großer Schrift alles in einem.
struct FootPage<Content: View, Foot: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder var content: Content
    @ViewBuilder var foot: Foot

    var body: some View {
        VStack(spacing: 0) {
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    content
                    if typeSize.isAccessibilitySize {
                        VStack(spacing: 14) { foot }.padding(.top, 34)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, Palette.margin)
                .padding(.bottom, 24)
            }
            .scrollDismissesKeyboard(.interactively)
            .scrollForScreenshots()
            .clearHomeBar(typeSize.isAccessibilitySize)
            if !typeSize.isAccessibilitySize { BottomArea { foot } }
        }
    }
}

/// Die Plus-Seite, von überall aus gleich geöffnet.
struct PaywallCover: ViewModifier {
    @Environment(CoreServices.self) private var core
    @Binding var isPresented: Bool

    func body(content: Content) -> some View {
        content.fullScreenCover(isPresented: $isPresented) {
            PlusView { isPresented = false }
                .environment(core)
                .environment(\.theme, AppRecipe.theme)
        }
    }
}

extension View {
    /// Bildschirmfotos, nur Entwickler-Fassung: `-shotScrollEnd YES` zeigt die Seite ganz unten, `-shotScroll 700` schiebt sie um
    /// so viele Punkte nach oben (Ausschnitte langer Seiten bei größter Schrift).
    @ViewBuilder
    func scrollForScreenshots() -> some View {
        #if DEBUG
        if UserDefaults.standard.bool(forKey: "shotScrollEnd") {
            defaultScrollAnchor(.bottom)
        } else if UserDefaults.standard.integer(forKey: "shotScroll") > 0 {
            modifier(ScreenshotScroll(points: CGFloat(UserDefaults.standard.integer(forKey: "shotScroll"))))
        } else {
            self
        }
        #else
        self
        #endif
    }
}

#if DEBUG
/// Schiebt die Bildlaufansicht wirklich (über UIKit), damit Köpfe und Knöpfe so stehen wie auf dem Gerät.
private struct ScreenshotScroll: ViewModifier {
    let points: CGFloat

    func body(content: Content) -> some View {
        content.background(Finder(points: points))
    }

    private struct Finder: UIViewRepresentable {
        let points: CGFloat

        func makeUIView(context: Context) -> UIView {
            let view = UIView()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                var parent = view.superview
                while let here = parent {
                    if let scroll = Self.scrollView(in: here) {
                        let most = max(0, scroll.contentSize.height - scroll.bounds.height)
                        scroll.setContentOffset(CGPoint(x: 0, y: min(points, most)), animated: false)
                        return
                    }
                    parent = here.superview
                }
            }
            return view
        }

        func updateUIView(_ uiView: UIView, context: Context) {}

        private static func scrollView(in view: UIView) -> UIScrollView? {
            if let scroll = view as? UIScrollView, scroll.contentSize.height > scroll.bounds.height { return scroll }
            for child in view.subviews {
                if let found = scrollView(in: child) { return found }
            }
            return nil
        }
    }
}
#endif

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
