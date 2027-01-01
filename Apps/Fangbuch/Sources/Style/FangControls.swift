import SwiftUI
import UIKit
import PhotoCore

/// Runder Knopf oben (Schließen, Zurück), 44 pt groß.
struct FangCircleButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(FangStyle.ink)
                .frame(width: 44, height: 44)
                .background(Circle().fill(FangStyle.shade))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityShowsLargeContentViewer { Label(label, systemImage: symbol) }
    }
}

/// Titel eines Reiters, rechts leise der beschriftete Kameraknopf. Der volle Knopf „Fang fotografieren“ steht nur auf „Heute“, dort ist er
/// die Hauptsache. Bei großer Schrift bleibt neben dem Titel nur Platz für das Zeichen, langes Drücken zeigt das Wort groß.
struct FangTabTitle: View {
    let text: String
    var subtitle: String? = nil
    /// Fläche des Kameraknopfs; auf dem Himmel der neuen Gestaltung der Grund der Seite.
    var fill: Color = FangStyle.petrolSoft
    let onScan: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Eine Zeile Titel steht auf der Mitte des Knopfs.
        HStack(alignment: subtitle == nil ? .center : .top, spacing: 12) {
            FangTitle(text: text, subtitle: subtitle, size: 28)
            if typeSize.isAccessibilitySize {
                FangCircleButton(symbol: "camera", label: T("scan.button"), action: scan)
            } else {
                Button(action: scan) {
                    HStack(spacing: 7) {
                        Image(systemName: "camera").font(.system(size: 15, weight: .semibold))
                        Text(T("scan.short")).font(FangStyle.font(15, .semibold)).lineLimit(1)
                    }
                    .foregroundStyle(FangStyle.chartreuse)
                    .padding(.horizontal, 15)
                    .frame(minHeight: 44)
                    .background(Capsule().fill(fill))
                    .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .fixedSize()
                .accessibilityLabel(T("scan.button"))
            }
        }
    }

    private func scan() {
        Haptics.tap()
        onScan()
    }
}

/// Kopfzeile jeder Seite, die sich schließen oder verlassen lässt: runder Knopf, daneben der Titel, rechts höchstens ein Verweis.
struct FangHeader<Trailing: View>: View {
    let title: String
    let symbol: String
    let label: String
    let action: () -> Void
    let trailing: Trailing
    /// Hauptseiten einer Gruppe (Rekorde) tragen ihren Titel groß, wie die Seiten der Leiste.
    let size: CGFloat

    init(title: String, size: CGFloat = 17, symbol: String, label: String, action: @escaping () -> Void, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.size = size
        self.symbol = symbol
        self.label = label
        self.action = action
        self.trailing = trailing()
    }

    var body: some View {
        HStack(spacing: 12) {
            FangCircleButton(symbol: symbol, label: label, action: action)
            Text(title)
                .font(FangStyle.font(size, .semibold))
                .foregroundStyle(FangStyle.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.5)
                .frame(maxWidth: .infinity, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            trailing
        }
        .frame(minHeight: 44)
        .padding(.vertical, 4)
        .padding(.horizontal, FangStyle.gutter)
        .background(FangStyle.paper)
    }
}

extension FangHeader where Trailing == EmptyView {
    init(title: String, symbol: String, label: String, action: @escaping () -> Void) {
        self.init(title: title, symbol: symbol, label: label, action: action) { EmptyView() }
    }

    /// Kopf eines Blatts mit Kreuz.
    init(closing title: String, action: @escaping () -> Void) {
        self.init(title: title, symbol: "xmark", label: T("common.close"), action: action) { EmptyView() }
    }
}

/// Unterseite: derselbe Kopf wie auf den eigenen Blättern statt der Systemleiste, mit Haarlinie. Zurückwischen bleibt.
private struct FangSubpage<Trailing: View>: ViewModifier {
    @Environment(\.dismiss) private var dismiss
    let title: String
    let size: CGFloat
    var ruled = true
    let trailing: Trailing

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .top, spacing: 0) {
                VStack(spacing: 0) {
                    FangHeader(title: title, size: size, symbol: "chevron.left", label: T("common.back"), action: { dismiss() }) { trailing }
                    if ruled { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
                }
                .background(FangStyle.paper.ignoresSafeArea(edges: .top))
            }
            .background { SwipeBack().accessibilityHidden(true) }
            .navigationTitle(title)
            .toolbar(.hidden, for: .navigationBar)
    }
}

extension View {
    func fangSubpage(_ title: String) -> some View {
        modifier(FangSubpage(title: title, size: 17, trailing: EmptyView()))
    }

    func fangSubpage<Trailing: View>(_ title: String, size: CGFloat = 17, ruled: Bool = true, @ViewBuilder trailing: () -> Trailing) -> some View {
        modifier(FangSubpage(title: title, size: size, ruled: ruled, trailing: trailing()))
    }
}

/// Ohne Systemleiste schaltet iOS das Zurückwischen vom Rand ab. Hier wird es wieder eingeschaltet, nur auf Unterseiten.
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

/// Angefangene Eingaben gehen nie still verloren: Mit Eingaben lässt sich das Blatt nicht wegwischen, und das Kreuz fragt einmal nach
/// (`asking`). Ohne Eingaben schließt es sofort.
private struct InputGuard: ViewModifier {
    let hasInput: Bool
    @Binding var asking: Bool
    let discard: () -> Void

    func body(content: Content) -> some View {
        content
            .interactiveDismissDisabled(hasInput)
            .alert(T("discard.title"), isPresented: $asking) {
                Button(T("discard.confirm"), role: .destructive, action: discard)
                Button(T("discard.keep"), role: .cancel) {}
            } message: {
                Text(T("discard.message"))
            }
    }
}

extension View {
    /// Für Seiten, deren Eingaben erst mit „Sichern“ oder „Ins Fangbuch“ gelten.
    func guardsInput(_ hasInput: Bool, asking: Binding<Bool>, discard: @escaping () -> Void) -> some View {
        modifier(InputGuard(hasInput: hasInput, asking: asking, discard: discard))
    }
}

/// Zeile einer Liste: Text, darunter leiser die Angabe, rechts Wert, Verweis oder Pfeil. Haarlinie unten.
struct FangRow<Trailing: View>: View {
    let title: String
    var detail: String? = nil
    var detailTint: Color = FangStyle.sub
    var minHeight: CGFloat = 52
    var ruled = true
    @ViewBuilder let trailing: Trailing

    var body: some View {
        FangStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 0) {
                Text(title)
                    .font(FangStyle.font(17))
                    .foregroundStyle(FangStyle.ink)
                    .wholeWords(title)
                if let detail {
                    Text(detail)
                        .font(FangStyle.font(15))
                        .foregroundStyle(detailTint)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 4)
            trailing
        }
        .padding(.vertical, 8)
        .frame(maxWidth: .infinity, minHeight: detail == nil ? minHeight : max(minHeight, 68), alignment: .leading)
        .overlay(alignment: .bottom) {
            if ruled { Rectangle().fill(FangStyle.hairline).frame(height: FangStyle.hair) }
        }
        .contentShape(Rectangle())
    }
}

/// Feiner Pfeil rechts in einer Zeile: nach rechts öffnet eine Seite, nach oben und unten eine Auswahl.
struct FangChevron: View {
    var symbol = "chevron.right"
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if !typeSize.isAccessibilitySize {
            Image(systemName: symbol)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(FangStyle.tick)
                .frame(width: 12, alignment: .trailing)
                .accessibilityHidden(true)
        }
    }
}

/// Rechts in einer Zeile, die etwas ändert: das Wort nennt die Aktion, wie jeder Verweis in Petrol.
struct FangChange: View {
    let word: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let large = typeSize.isAccessibilitySize
        Text(word)
            .font(FangStyle.font(15, .semibold))
            .foregroundStyle(FangStyle.chartreuse)
            .lineLimit(large ? nil : 1)
            .fixedSize(horizontal: !large, vertical: true)
    }
}

/// Wert rechts in einer Zeile, dahinter der Pfeil.
struct FangValue: View {
    let text: String
    var symbol = "chevron.right"

    var body: some View {
        HStack(spacing: 10) {
            if !text.isEmpty {
                Text(text)
                    .font(FangStyle.font(17))
                    .monospacedDigit()
                    .foregroundStyle(FangStyle.sub)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
            }
            FangChevron(symbol: symbol)
        }
    }
}

/// Verbleib des Fischs: zwei Felder nebeneinander, bei sehr großer Schrift untereinander.
struct FateSwitch: View {
    @Binding var released: Bool
    @Environment(\.dynamicTypeSize) private var typeSize
    @Namespace private var space

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let layout = large ? AnyLayout(VStackLayout(spacing: 0)) : AnyLayout(HStackLayout(spacing: 0))
        layout {
            field(T("result.log.released"), on: released, large: large) { released = true }
            field(T("result.log.kept"), on: !released, large: large) { released = false }
        }
        // Das helle Feld gleitet zur anderen Seite, es springt nicht.
        .animation(FangMotion.quick, value: released)
        .padding(3)
        .background(FangStyle.shade, in: RoundedRectangle(cornerRadius: large ? 24 : 25, style: .continuous))
        .accessibilityElement(children: .contain)
        .accessibilityLabel(T("result.log.fate"))
    }

    private func field(_ title: String, on: Bool, large: Bool, action: @escaping () -> Void) -> some View {
        Button {
            Haptics.tick()
            action()
        } label: {
            Text(title)
                .font(FangStyle.font(15, on ? .semibold : .medium))
                .foregroundStyle(on ? FangStyle.ink : FangStyle.sub)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .padding(.horizontal, 8)
                .frame(maxWidth: .infinity, minHeight: large ? 62 : 44)
                .background {
                    if on {
                        RoundedRectangle(cornerRadius: large ? 21 : 22, style: .continuous)
                            .fill(FangStyle.dynamic(light: 0xFFFFFF, dark: 0x2A2D33))
                            .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
                            .matchedGeometryEffect(id: "fate", in: space)
                    }
                }
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

/// Passt eine Seite samt Knöpfen auf den Bildschirm? Reine Logik, getestet.
enum PageFit {
    /// Höhe über den Knöpfen: Haarlinie und Abstand.
    static let gap: CGFloat = 13

    /// `true`: Die Knöpfe rollen mit dem Inhalt mit, statt eine Zeile darüber abzuschneiden. Vor der ersten Messung `false`.
    static func rolls(content: CGFloat, actions: CGFloat, page: CGFloat) -> Bool {
        page > 0 && content > 0 && content + actions + gap > page + 0.5
    }

    /// Bleiben die Knöpfe unten stehen, obwohl der Inhalt nicht darüber passt, dürfen sie höchstens diesen Teil der Seite nehmen: bei großer
    /// Schrift ein Fünftel, sonst ein Viertel.
    static func holds(actions: CGFloat, page: CGFloat, most: CGFloat = 0.2) -> Bool {
        actions > 0 && page > 0 && actions + gap <= page * most
    }

    /// `true`: Die Seite ist gerollt und reicht noch unter die Knöpfe. Oben angekommen und am Ende nicht.
    static func passes(top: CGFloat, bottom: CGFloat, room: CGFloat) -> Bool {
        top < -1 && cuts(bottom: bottom, room: room)
    }

    /// `true`: Unter den Knöpfen geht der Inhalt noch weiter, eine Zeile kann dort angeschnitten sein.
    static func cuts(bottom: CGFloat, room: CGFloat) -> Bool {
        room > 0 && bottom > room + 1
    }
}

extension View {
    /// Sehr große Schrift: Eine durchlaufende Zeile läuft über der festen Leiste weich aus, statt hart abzubrechen. Üblich eine Zeile hoch.
    func fadesAbove(_ isOn: Bool = true, height: CGFloat = 60) -> some View {
        overlay(alignment: .top) {
            if isOn {
                LinearGradient(colors: [FangStyle.paper.opacity(0), FangStyle.paper], startPoint: .top, endPoint: .bottom)
                    .frame(height: height)
                    .offset(y: -height)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    /// Merkt sich die Höhe dieser Ansicht.
    func readsHeight(_ height: Binding<CGFloat>) -> some View {
        background {
            GeometryReader { geo in
                let value = geo.size.height
                Color.clear
                    .onAppear { height.wrappedValue = value }
                    .onChange(of: value) { _, new in height.wrappedValue = new }
            }
        }
    }
}

/// Seite mit Knöpfen am unteren Rand auf deckendem Grund. Passt der Inhalt nicht ganz darüber (kleines iPhone, große Schrift, Tastatur),
/// rollen die Knöpfe mit: So steht nie eine halbe Zeile über ihnen. Was zum Weiterlesen folgt, beginnt erst unter dem Bildschirm, ein
/// Verweis (`moreTitle`) führt hin.
struct FangActionPage<Content: View, Actions: View, More: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Der Hauptknopf bleibt auch bei großer Schrift und auf dem kleinsten iPhone im ersten Bild stehen, der Inhalt rollt darüber.
    var holds = false
    /// Verweis auf den Teil darunter; `nil` = es gibt keinen.
    var moreTitle: String? = nil
    @ViewBuilder let content: Content
    @ViewBuilder let actions: Actions
    /// Was zum Weiterlesen folgt.
    @ViewBuilder let more: More
    @State private var contentHeight: CGFloat = 0
    @State private var actionsHeight: CGFloat = 0
    @State private var pageHeight: CGFloat = 0
    /// Läuft gerade Inhalt unter den Knöpfen durch? Nur dann trennt eine Linie.
    @State private var passes = false
    /// Geht der Inhalt unter den Knöpfen weiter? Nur dann läuft die letzte Zeile bei großer Schrift aus.
    @State private var cuts = false
    private static var space: String { FangFold.space }

    var body: some View {
        let large = typeSize.isAccessibilitySize
        let stays = holds && PageFit.holds(actions: actionsHeight, page: pageHeight, most: large ? 0.2 : 0.25)
        let rolls = !stays && (large || PageFit.rolls(content: contentHeight, actions: actionsHeight, page: pageHeight))
        let room = rolls ? 0 : max(pageHeight - actionsHeight - PageFit.gap, 0)
        ScrollViewReader { proxy in
            ScrollView {
                VStack(spacing: 0) {
                    VStack(spacing: 0) {
                        content
                        if let moreTitle, !typeSize.isAccessibilitySize {
                            cue(moreTitle) { withAnimation(FangMotion.quick) { proxy.scrollTo("more", anchor: .top) } }
                        }
                    }
                    .padding(.bottom, 8)
                    .readsHeight($contentHeight)
                    .frame(minHeight: room, alignment: .top)
                    if rolls { buttons.padding(.top, 8) }
                    VStack(spacing: 0) { more }
                        .padding(.top, moreTitle == nil ? 0 : 20)
                        .padding(.bottom, moreTitle == nil ? 0 : 24)
                        .id("more")
                }
                .environment(\.fangFold, room > 0 ? room - FangFold.fade : .infinity)
                .background {
                    GeometryReader { geo in
                        let frame = geo.frame(in: .named(Self.space))
                        let under = PageFit.passes(top: frame.minY, bottom: frame.maxY, room: room)
                        Color.clear
                            .onAppear { passes = under }
                            .onChange(of: under) { _, new in passes = new }
                        let goesOn = PageFit.cuts(bottom: frame.maxY, room: room)
                        Color.clear
                            .onAppear { cuts = goesOn }
                            .onChange(of: goesOn) { _, new in cuts = new }
                    }
                }
            }
            .coordinateSpace(.named(Self.space))
            .scrollDismissesKeyboard(.interactively)
            .scrollBounceBehavior(.basedOnSize)
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if !rolls {
                    VStack(spacing: 0) {
                        Rectangle().fill(passes ? FangStyle.hairline : FangStyle.paper).frame(height: 1)
                        buttons.padding(.top, PageFit.gap - 1)
                    }
                    .background(FangStyle.paper.ignoresSafeArea(edges: .bottom))
                    .fadesAbove(cuts && (large || holds), height: FangFold.fade)
                }
            }
        }
        .readsHeight($pageHeight)
        .background(FangStyle.paper.ignoresSafeArea())
    }

    private var buttons: some View {
        VStack(spacing: 0) { actions }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.bottom, 4)
            .readsHeight($actionsHeight)
    }

    private func cue(_ title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Text(title).font(FangStyle.font(15, .semibold))
                Image(systemName: "chevron.down").font(.system(size: 12, weight: .semibold)).accessibilityHidden(true)
            }
            .foregroundStyle(FangStyle.chartreuse)
            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .padding(.horizontal, FangStyle.gutter)
    }
}

/// Leere Seite: das Lineal hängt bereit, daran der Schatten für den ersten Fisch, ein Satz und höchstens ein leiser Weg.
struct EmptyTape: View {
    var species: FishSpecies = .perch
    let title: String
    let message: String
    var actionTitle: String? = nil
    var action: () -> Void = {}
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HangingFish(picture: .outline(.of(species)), info: .measured(34), top: 40, height: typeSize.isAccessibilitySize ? 150 : 260)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 8) {
                Text(title)
                    .font(FangStyle.font(28, .semibold))
                    .foregroundStyle(FangStyle.ink)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                Text(message)
                    .font(FangStyle.font(17))
                    .foregroundStyle(FangStyle.sub)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: 330, alignment: .leading)
                if let actionTitle {
                    FangLink(title: actionTitle, action: action).padding(.top, 6)
                }
            }
            .padding(.horizontal, FangStyle.gutter)
            .padding(.top, HangMath.air)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Große Schrift: Über der festen Leiste endet der Text mit einer ganzen Zeile, nie mitten im Wort. Reine Rechnung, getestet.
enum FangFold {
    static let space = "fangFold"
    /// Höhe des Auslaufs über der Leiste, darin beginnt keine Zeile mehr.
    static let fade: CGFloat = 18

    /// So viel leere Tippfläche einer Zeile (mindestens 44 hoch) darf in den Auslauf reichen, ihre Worte stehen darüber.
    static let rowAir: CGFloat = 12

    /// So viel vom Text ist zu sehen: alles, oder nur die ganzen Zeilen über `fold`. `line` = ungefähre Zeilenhöhe.
    static func shown(top: CGFloat, height: CGFloat, line: CGFloat, fold: CGFloat) -> CGFloat {
        let room = fold - top
        guard room < height, height > 0, line > 0 else { return height }
        let exact = height / max((height / line).rounded(), 1)
        return max((room / exact + 0.02).rounded(.down) * exact, 0)
    }

    /// Ganz oder gar nicht: Ein Satz, der über der Leiste nicht ganz Platz hat, beginnt dort auch nicht.
    static func whole(top: CGFloat, height: CGFloat, fold: CGFloat) -> CGFloat {
        fold - top + 0.5 < height ? 0 : height
    }

    /// Höhe eines Fotos, unter dem Worte der Höhe `below` noch ganz über `fold` stehen sollen: Es gibt nach, aber nur bis `least`.
    static func photo(usual: CGFloat, least: CGFloat, below: CGFloat, fold: CGFloat) -> CGFloat {
        guard fold.isFinite, below > 0 else { return usual }
        return min(usual, max((fold - below).rounded(.down), least))
    }
}

private struct FangFoldKey: EnvironmentKey {
    static let defaultValue: CGFloat = .infinity
}

extension EnvironmentValues {
    /// Unterkante des freien Platzes über einer festen Leiste, im Raum `FangFold.space`.
    var fangFold: CGFloat {
        get { self[FangFoldKey.self] }
        set { self[FangFoldKey.self] = newValue }
    }
}

private struct WholeLines: ViewModifier {
    @Environment(\.fangFold) private var fold
    @Environment(\.dynamicTypeSize) private var typeSize
    let size: CGFloat
    let isWhole: Bool
    /// Auch bei üblicher Schrift (neue Gestaltung).
    var always = false

    func body(content: Content) -> some View {
        if always || typeSize.isAccessibilitySize, fold.isFinite {
            let line = UIFont.systemFont(ofSize: FangStyle.bounded(size, UIFontMetrics(forTextStyle: .body).scaledValue(for: size))).lineHeight
            content.mask(alignment: .top) {
                GeometryReader { geo in
                    let frame = geo.frame(in: .named(FangFold.space))
                    let shown = isWhole ? FangFold.whole(top: frame.minY, height: frame.height, fold: fold)
                        : FangFold.shown(top: frame.minY, height: frame.height, line: line, fold: fold)
                    Rectangle().frame(height: shown)
                }
                .padding(.horizontal, -4)
            }
        } else {
            content
        }
    }
}

private struct WholeRow: ViewModifier {
    @Environment(\.fangFold) private var fold
    let isOn: Bool

    func body(content: Content) -> some View {
        content.mask(alignment: .top) {
            GeometryReader { geo in
                let frame = geo.frame(in: .named(FangFold.space))
                let limit: CGFloat = fold + FangFold.rowAir
                let shown: CGFloat = isOn && fold.isFinite ? FangFold.whole(top: frame.minY, height: frame.height, fold: limit) : frame.height
                Rectangle().frame(height: shown)
            }
            .padding(.horizontal, -4)
        }
    }
}

extension View {
    /// Für Text in `FangStyle.font(size)`: zeigt über einer festen Leiste nur ganze Zeilen.
    func wholeLines(_ size: CGFloat, always: Bool = false) -> some View { modifier(WholeLines(size: size, isWhole: false, always: always)) }

    /// Wie `wholeLines`, aber der Text erscheint erst, wenn er ganz über die Leiste passt: Nie endet er mitten im Satz.
    func wholeText(_ size: CGFloat, always: Bool = false) -> some View { modifier(WholeLines(size: size, isWhole: true, always: always)) }

    /// Eine Zeile mit Tippfläche erscheint erst, wenn sie ganz über die feste Leiste passt, statt dort halb angeschnitten zu beginnen.
    func wholeRow(_ isOn: Bool = true) -> some View { modifier(WholeRow(isOn: isOn)) }
}
