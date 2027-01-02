import SwiftUI
import UIKit
import PhotoCore

/// Gemeinsamer Zustand der Navigation: welcher Reiter offen ist und welche Stelle der Leser zeigen soll.
@Observable
final class AppNav {
    var tab: String = "today"
    /// Reiter, zu dem der Zurück-Knopf im Leser führt (der Leser blendet die Menüleiste aus).
    var returnTab: String = "today"
    var reader: ChapterRef = Prefs.lastChapter
    /// Vers, der nach dem Öffnen kurz hervorgehoben wird.
    var focusVerse: Int?
    /// Zählt jedes Öffnen, damit auch ein zweiter Sprung ins selbe Kapitel ankommt.
    private(set) var openCount = 0
    /// Der heutige Tag. Wechselt um Mitternacht und beim Zurückkommen in die App, damit nichts von gestern stehen bleibt.
    private(set) var today: Date = Calendar.current.startOfDay(for: CoreClock.now)
    /// Geöffnete Seiten in „Entdecken“ und „Ich“. Bleiben nach dem Lesen einer Stelle erhalten.
    var discoverPath: [DiscoverRoute] = []
    var mePath: [MeRoute] = []
    /// Letzte Suche in der Bibel: Wer von einem Treffer zurückkommt, findet die Liste wieder.
    var searchQuery = ""
    /// Geöffnete Seite in „Pläne“: Kennung eines Plans oder `newPlans`.
    var plansPath: [String] = []
    /// Seite „Neuer Plan“.
    static let newPlans = "new"
    /// Seite „Abgeschlossen“ (neue Gestaltung).
    static let finishedPlans = "finished"
    /// Die Feier „Tag geschafft“ ist offen (danach darf die App nach einer Bewertung fragen).
    var isCelebrating = false

    func refreshToday(now: Date = CoreClock.now, calendar: Calendar = TextLanguage.calendar) {
        let day = calendar.startOfDay(for: now)
        if day != today { today = day }
    }
    /// Plan-Tag, der beim Lesen abgehakt werden kann.
    var planContext: PlanContext?

    struct PlanContext: Equatable {
        let planID: String
        let day: Int
    }

    /// Reiter wechseln; beim Wechsel in den Leser merkt sich die App, woher man kam.
    /// Ein Tipp auf den schon offenen Reiter führt an seinen Anfang zurück, wie bei iOS.
    func go(_ id: String) {
        if id == tab && id == "plans" { plansPath = [] }
        if id == tab && id == "discover" { resetDiscover() }
        if id == tab && id == "me" { mePath = [] }
        if id == "bible" && tab != "bible" { returnTab = tab }
        tab = id
    }

    func open(_ ref: ChapterRef, verse: Int? = nil, plan: PlanContext? = nil) {
        reader = ref
        focusVerse = verse
        planContext = plan
        openCount += 1
        go("bible")
    }

    /// Gleich zu den Gebeten unter „Ich“.
    func openPrayers() {
        tab = "me"
        mePath = [.prayers]
    }

    /// Alle Tage eines Plans.
    func openPlan(_ id: String) {
        plansPath = [id]
        tab = "plans"
    }

    /// „Plan wählen“ auf „Heute“: die Liste der Pläne, nicht ein zuletzt geöffneter.
    func choosePlan() {
        go("plans")
        plansPath = []
    }

    private func resetDiscover() {
        discoverPath = []
        searchQuery = ""
    }

    /// Nach „Alle Daten löschen“: keine alte Stelle, keine alte Suche und kein alter Plan-Tag mehr.
    func forgetPlace() {
        resetDiscover()
        plansPath = []
        mePath = []
        reader = Prefs.lastChapter
        focusVerse = nil
        planContext = nil
    }

    /// Zurück aus dem Leser.
    func leaveReader() {
        tab = returnTab == "bible" ? "today" : returnTab
    }
}

/// Seiten unter „Entdecken“.
enum DiscoverRoute: Hashable {
    case topic(String)
    case search
}

/// Seiten unter „Ich“.
enum MeRoute: Hashable {
    case settings, prayers, shelf, marks, bookmarks, highlights, notes, days, about, privacy
    case book(String)
    case color(Int)
}

/// Schriften nach Projektstandard Design (koordination/DESIGN_STANDARD.md): Systemschrift (SF Pro) für alles,
/// Literata (im App-Paket, `UIAppFonts`) nur für den Bibeltext selbst, weil sie für langes Lesen gezeichnet ist.
/// Alle Größen wachsen mit der eingestellten Textgröße.
enum AppFont {
    /// PostScript-Name aus der Datei (gelesen mit fc-scan).
    static let scriptureName = "Literata-Regular"

    /// Bibeltext (Literata).
    static func scripture(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        Font.custom(scriptureName, size: size, relativeTo: style)
    }

    /// Bibeltext in fester Größe, wenn die Seite die Größe schon selbst gerechnet hat.
    static func scripture(fixed size: CGFloat) -> Font { Font.custom(scriptureName, fixedSize: size) }

    /// Bedientext (SF Pro): die Textstufe, deren Grundgröße am nächsten liegt, damit Dynamic Type greift.
    static func text(_ size: CGFloat, relativeTo style: Font.TextStyle = .body) -> Font {
        Font.system(nearestStyle(size))
    }

    /// Titel (SF Pro), Gewicht über `.weight(...)`.
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        Font.system(nearestStyle(size))
    }

    /// Textstufe zur gewünschten Größe (Grundgrößen von iOS bei Standard-Textgröße).
    static func nearestStyle(_ size: CGFloat) -> Font.TextStyle {
        switch size {
        case 32...: return .largeTitle
        case 25..<32: return .title
        case 21..<25: return .title2
        case 19..<21: return .title3
        case 17..<19: return .body
        case 16..<17: return .callout
        case 14.5..<16: return .subheadline
        case 12.5..<14.5: return .footnote
        default: return .caption
        }
    }

    /// Großer Seitentitel („Pläne“, „Ich“).
    static var pageTitle: Font { head(32, relativeTo: .largeTitle).weight(.bold) }
}

/// Nebeneinander, bei sehr großer Schrift untereinander: So bricht kein Wort mitten durch.
struct AdaptiveStack<Content: View>: View {
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 12
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder let content: Content

    var body: some View {
        let layout: AnyLayout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: 4))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content }
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Sehr große Schrift: Ein langes Wort („Barmherzigkeit“) macht die Schrift nur so klein, dass es ganz in eine Zeile passt, statt mitten
/// im Wort umzubrechen.
@MainActor
enum WordFit {
    static func size(_ text: String, wanted: CGFloat, weight: UIFont.Weight = .regular, isScripture: Bool = false,
                     room: CGFloat? = nil) -> CGFloat {
        let space = room ?? UIScreen.main.bounds.width - 48
        let system = UIFont.systemFont(ofSize: wanted, weight: weight)
        let font = isScripture ? UIFont(name: AppFont.scriptureName, size: wanted) ?? system : system
        // Das geschützte Leerzeichen trennt keine Zeile.
        let words = text.split { $0 == " " || $0 == "\n" || $0 == "-" }
        let widest = words.map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        guard widest > space, widest > 0 else { return wanted }
        return (wanted * space / widest).rounded(.down)
    }

    /// Sehr große Schrift: setzt Fließtext Wort für Wort in Zeilen, damit iOS kein Wort trennt („begon-nen“). Sonst bleibt der Text, wie er
    /// ist. `beside`: Breite, die neben dem Text schon vergeben ist.
    static func lines(_ text: String, typeSize: DynamicTypeSize, beside: CGFloat = 0) -> String {
        guard typeSize.isAccessibilitySize else { return text }
        let traits = UITraitCollection(preferredContentSizeCategory: UIContentSizeCategory(typeSize))
        let font = UIFont.preferredFont(forTextStyle: .body, compatibleWith: traits)
        return lines(text, font: font, room: UIScreen.main.bounds.width - 48 - beside)
    }

    static func lines(_ text: String, font: UIFont, room: CGFloat) -> String {
        var done: [String] = []
        var line = ""
        for word in text.split(separator: " ").map(String.init) {
            let longer = line.isEmpty ? word : line + " " + word
            // Zwei Punkte Luft, weil SwiftUI Breiten rundet.
            let width = (longer as NSString).size(withAttributes: [.font: font]).width + 2
            if line.isEmpty || width <= room {
                line = longer
            } else {
                done.append(line)
                line = word
            }
        }
        if !line.isEmpty { done.append(line) }
        return done.joined(separator: "\n")
    }
}

/// Schriftgröße für ganzseitige Ansichten, die über einer Seite mit begrenzter Größe erscheinen (Bezahlseite, Tag geschafft): die Größe,
/// die auf dem iPhone wirklich eingestellt ist.
private struct FullTypeSize: ViewModifier {
    func body(content: Content) -> some View {
        content.environment(\.dynamicTypeSize, DynamicTypeSize(UIApplication.shared.preferredContentSizeCategory) ?? .large)
    }
}

extension View {
    func fullTypeSize() -> some View { modifier(FullTypeSize()) }

    /// Die Leser- und Listenseiten wachsen bis „Bedienungshilfen 3“: Darüber brächen lange Buchnamen mitten im Wort. Der Bibeltext
    /// lässt sich im Leser über „Aa“ noch weiter vergrößern.
    func listTypeSize() -> some View { dynamicTypeSize(...DynamicTypeSize.accessibility3) }

    /// Grund für ganze Bildschirme.
    func paperBackground() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }

    /// Hauptknopf fest über dem unteren Rand: deckender Grund, kein Verlauf über Text.
    /// Bei sehr großer Schrift (`isFixed` aus) steht der Knopf im Inhalt und rollt mit.
    func bottomAction<Action: View>(isFixed: Bool = true, gap: CGFloat = 12, @ViewBuilder _ action: () -> Action) -> some View {
        let button = action()
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, gap)
        return modifier(BottomBar(isShown: isFixed, bar: button))
    }

    /// Fester Fuß mit eigenem Aufbau (Bezahlseite).
    func bottomBar<Bar: View>(@ViewBuilder _ bar: () -> Bar) -> some View { modifier(BottomBar(isShown: true, bar: bar())) }

    /// Am Inhalt einer rollenden Seite: meldet Ober- und Unterkante. Kopf und Fuß ziehen ihre Haarlinie nur, solange Inhalt
    /// darunter durchrollt.
    func scrollEdges() -> some View {
        background {
            GeometryReader { geo in
                let frame = geo.frame(in: .global)
                Color.clear.preference(key: ScrollEdgesKey.self, value: ScrollEdges(top: frame.minY, bottom: frame.maxY))
            }
        }
    }

    /// Unterseite: eigener Kopf mit rundem Zurück-Knopf statt der Systemleiste, Wischen vom Rand geht weiter.
    func subPage(_ title: String) -> some View { modifier(SubPage(title: title)) }

    /// Blatt von unten: Titel in der Mitte, rechts das Kreuz im selben Kreis.
    func sheetPage(_ title: String, onClose: @escaping () -> Void) -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            PageHeader(title: title, onBack: nil) {
                RoundButton(symbol: "xmark", label: T("common.close"), action: onClose)
            }
            .padding(.top, 8)
            .background(Palette.paper)
        }
        .paperBackground()
    }

    /// Deckt den Streifen hinter Uhr und Akkuanzeige ab: Gescrollter Text läuft dort nicht hinein.
    func statusBarCover(_ color: Color = Palette.paper) -> some View {
        overlay(alignment: .top) {
            Color.clear
                .frame(height: 1)
                .background(color, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Große Titel wachsen mit, aber nur so weit, dass ein langes Wort noch in eine Zeile passt.
    func titleSize() -> some View { dynamicTypeSize(...DynamicTypeSize.accessibility2) }

    /// Feste Leisten (Kopf, Kapitel, Vorlesen) wachsen wie die von iOS nur wenig mit; der Text dazwischen wächst voll.
    func barSize() -> some View { dynamicTypeSize(...DynamicTypeSize.xLarge) }

    /// Haarlinie unter einer Zeile.
    func hairlineBelow() -> some View {
        overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}

/// Kanten des rollenden Inhalts auf dem Bildschirm.
struct ScrollEdges: Equatable {
    let top: CGFloat
    let bottom: CGFloat
}

struct ScrollEdgesKey: PreferenceKey {
    static let defaultValue: ScrollEdges? = nil
    static func reduce(value: inout ScrollEdges?, nextValue: () -> ScrollEdges?) { value = nextValue() ?? value }
}

/// Kante einer festen Leiste auf dem Bildschirm (Oberkante des Fußes, Unterkante des Kopfs).
private struct BarEdgeKey: PreferenceKey {
    static let defaultValue: CGFloat? = nil
    static func reduce(value: inout CGFloat?, nextValue: () -> CGFloat?) { value = nextValue() ?? value }
}

/// Fester Fuß: deckender Grund, Haarlinie nur, solange Inhalt darunter liegt.
private struct BottomBar<Bar: View>: ViewModifier {
    let isShown: Bool
    let bar: Bar
    @State private var contentBottom: CGFloat?
    @State private var barTop: CGFloat?

    private var hasMore: Bool {
        guard let contentBottom, let barTop else { return false }
        return contentBottom > barTop + 1
    }

    func body(content: Content) -> some View {
        content
            .onPreferenceChange(ScrollEdgesKey.self) { contentBottom = $0?.bottom }
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if isShown {
                    bar
                        .frame(maxWidth: .infinity)
                        .background(Palette.paper.ignoresSafeArea(edges: .bottom))
                        .background {
                            GeometryReader { geo in
                                Color.clear.preference(key: BarEdgeKey.self, value: geo.frame(in: .global).minY)
                            }
                        }
                        .onPreferenceChange(BarEdgeKey.self) { barTop = $0 }
                        .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1).opacity(hasMore ? 1 : 0) }
                }
            }
    }
}

/// Zeichen im 44-pt-Kreis: Zurück, Schließen, Vorlesen, Einstellungen sehen überall gleich aus.
struct RoundGlyph: View {
    var symbol: String?
    var text: String?

    var body: some View {
        Group {
            if let symbol {
                Image(systemName: symbol).font(.system(size: 17, weight: .semibold))
            } else {
                Text(text ?? "").font(.system(size: 16, weight: .semibold))
            }
        }
        .foregroundStyle(Palette.ink)
        .frame(width: 44, height: 44)
        .background(Palette.card, in: Circle())
        .contentShape(Circle())
    }
}

struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) { RoundGlyph(symbol: symbol) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
            .accessibilityShowsLargeContentViewer { Label(label, systemImage: symbol) }
    }
}

/// Kopf aller Unterseiten: 56 pt, Zurück links, Titel in der Mitte.
struct PageHeader<Trailing: View>: View {
    let title: String
    let onBack: (() -> Void)?
    /// Freier Rand neben dem Titel (bei zwei Knöpfen rechts mehr).
    var inset: CGFloat = 52
    @ViewBuilder let trailing: Trailing

    var body: some View {
        ZStack {
            Text(title)
                .font(.body.weight(.semibold))
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .padding(.horizontal, inset)
                .accessibilityAddTraits(.isHeader)
            HStack(spacing: 8) {
                if let onBack { RoundButton(symbol: "chevron.left", label: T("common.back"), action: onBack) }
                Spacer(minLength: 0)
                trailing
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 56)
        .barSize()
    }
}

private struct SubPage: ViewModifier {
    let title: String
    @Environment(\.dismiss) private var dismiss
    @State private var contentTop: CGFloat?
    @State private var barBottom: CGFloat?

    private var isScrolled: Bool {
        guard let contentTop, let barBottom else { return false }
        return contentTop < barBottom - 1
    }

    func body(content: Content) -> some View {
        content
            .onPreferenceChange(ScrollEdgesKey.self) { contentTop = $0?.top }
            .safeAreaInset(edge: .top, spacing: 0) {
                PageHeader(title: title, onBack: { dismiss() }) { EmptyView() }
                    .background(Palette.paper.ignoresSafeArea(edges: .top))
                    .background {
                        GeometryReader { geo in
                            Color.clear.preference(key: BarEdgeKey.self, value: geo.frame(in: .global).maxY)
                        }
                    }
                    .onPreferenceChange(BarEdgeKey.self) { barBottom = $0 }
                    .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1).opacity(isScrolled ? 1 : 0) }
            }
            .background(SwipeBack())
            .paperBackground()
            .toolbar(.hidden, for: .navigationBar)
    }
}

/// Ohne Systemleiste schaltet iOS das Zurückwischen vom Rand ab. Hier wird es wieder eingeschaltet.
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

/// Titelzeile der Reiter: auf Pläne, Entdecken und Ich gleich hoch.
struct TabTitle<Trailing: View>: View {
    let title: String
    @ViewBuilder let trailing: Trailing

    var body: some View {
        HStack(spacing: 12) {
            Text(title)
                .font(AppFont.pageTitle)
                .foregroundStyle(Palette.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.7)
                .titleSize()
                .accessibilityAddTraits(.isHeader)
                .frame(maxWidth: .infinity, alignment: .leading)
            trailing
        }
        .frame(minHeight: 56)
    }
}

/// Pfeil am Ende einer Zeile.
struct RowArrow: View {
    var body: some View {
        Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
            .accessibilityHidden(true)
    }
}

/// Sagt vor dem Tippen, dass hier Lucevia Plus gebraucht wird.
struct PlusTag: View {
    var body: some View {
        Text("Plus")
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Palette.accent)
            .lineLimit(1)
            .fixedSize()
    }
}

/// Verweis in Akzentfarbe mit 44 pt Tippfläche.
struct LinkLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.accent)
            .multilineTextAlignment(.leading)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// Suchfeld als Kapsel; hier nur der Rahmen, der Inhalt kommt von der Seite.
struct SearchCapsule<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass").font(.body).foregroundStyle(Palette.muted).accessibilityHidden(true)
            content
        }
        .padding(.horizontal, 16)
        .frame(maxWidth: .infinity, minHeight: 48, alignment: .leading)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
        .contentShape(Rectangle())
    }
}

/// Kleine, leise Abschnittsüberschrift.
struct SectionLabel: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundStyle(Palette.muted)
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Abschnitt einer Seite („Weitere Pläne“).
struct SectionTitle: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(.title2.weight(.semibold))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .titleSize()
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zeile mit Titel, Zusatz, Wert und Pfeil, getrennt durch Haarlinien.
struct LineRow: View {
    let title: String
    var detail: String? = nil
    var value: String? = nil
    var chevron: Bool = true
    var minHeight: CGFloat = 54
    /// Der Wert rechts bleibt in einer Zeile, der Name links ist kurz.
    var keepsValue = false

    var body: some View {
        HStack(spacing: 12) {
            AdaptiveStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                    if let detail { Text(detail).font(.footnote).foregroundStyle(Palette.muted) }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                if let value { Text(value).font(.body).foregroundStyle(Palette.muted).layoutPriority(keepsValue ? 1 : 0) }
            }
            if chevron { RowArrow() }
        }
        .padding(.vertical, 6)
        .frame(minHeight: minHeight)
        .contentShape(Rectangle())
    }
}

/// Haupt-Knopf: Indigo, Pillenform.
struct InkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { InkButtonBody(configuration: configuration) }
}

/// Gesperrt: ruhige graue Fläche mit gut lesbarer Schrift statt blasser Farbe.
private struct InkButtonBody: View {
    let configuration: ButtonStyleConfiguration
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 18

    var body: some View {
        let fill: Color = isEnabled ? Palette.accent.opacity(configuration.isPressed ? 0.8 : 1) : Palette.track
        configuration.label
            .font(.system(size: size, weight: .semibold))
            .foregroundStyle(isEnabled ? Palette.onAccent : Palette.muted)
            .padding(.horizontal, 24)
            .frame(minHeight: 44)
            // Eine Zeile ergibt eine Pille, zwei Zeilen bei sehr großer Schrift eine Fläche mit gleich runden Ecken.
            .background(fill, in: RoundedRectangle(cornerRadius: 44))
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Beschriftung eines Hauptknopfs: eine Zeile; in den Bedienungshilfen-Größen wächst sie voll mit und bricht zwischen Wörtern um.
struct InkTitle: View {
    let text: String
    var lines = 1
    @Environment(\.dynamicTypeSize) private var typeSize
    @ScaledMetric(relativeTo: .body) private var size: CGFloat = 18

    var body: some View {
        if typeSize.isAccessibilitySize {
            let room = UIScreen.main.bounds.width - 100
            Text(text)
                .font(.system(size: WordFit.size(text, wanted: min(size, 53), weight: .semibold, room: room), weight: .semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.vertical, 18)
                .frame(maxWidth: .infinity, minHeight: 56)
        } else {
            Text(text)
                .lineLimit(lines)
                .minimumScaleFactor(0.7)
                .frame(maxWidth: .infinity, minHeight: 56)
        }
    }
}

/// „…“ an einer Zeile: der sichtbare Weg zum Löschen, neben Wischen und langem Drücken. Gefragt wird nicht, „Rückgängig“ holt es zurück.
struct RowMenu: View {
    /// Wovon die Zeile handelt, für VoiceOver.
    let name: String
    let onDelete: () -> Void

    var body: some View {
        Menu {
            Button(role: .destructive, action: onDelete) { Label(T("common.delete"), systemImage: "trash") }
        } label: {
            Image(systemName: "ellipsis")
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Palette.muted)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .accessibilityLabel("\(T("common.more")), \(name)")
    }
}

/// Gerade gelöscht: Einige Sekunden lang holt „Rückgängig“ den Eintrag zurück.
struct UndoOffer: Identifiable {
    let id = UUID()
    /// `false`: Es ließ sich nicht sichern; dann bleibt „Rückgängig“ stehen.
    let restore: () -> Bool
}

private struct UndoBar: ViewModifier {
    @Binding var offer: UndoOffer?

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                if let current = offer { bar(current).transition(.opacity) }
            }
            .animation(.easeOut(duration: 0.2), value: offer?.id)
            .task(id: offer?.id) {
                guard offer != nil else { return }
                let isSpoken = UIAccessibility.isVoiceOverRunning
                if isSpoken { UIAccessibility.post(notification: .announcement, argument: "\(T("common.deleted")). \(T("common.undo"))") }
                try? await Task.sleep(nanoseconds: isSpoken ? 15_000_000_000 : 5_000_000_000)
                // Inzwischen etwas anderes gelöscht: Dessen eigene Zeit läuft.
                if !Task.isCancelled { offer = nil }
            }
    }

    private func bar(_ current: UndoOffer) -> some View {
        HStack(spacing: 12) {
            Text(T("common.deleted"))
                .font(.subheadline)
                .foregroundStyle(Palette.ink)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                Haptics.tick()
                if current.restore() { offer = nil }
            } label: { LinkLabel(T("common.undo")) }
                .buttonStyle(.plain)
        }
        .padding(.horizontal, 20)
        .frame(minHeight: 52)
        .background(Palette.card, in: RoundedRectangle(cornerRadius: 26, style: .continuous))
        .padding(.horizontal, 24)
        .padding(.vertical, 8)
        .background(Palette.paper)
    }
}

extension View {
    func undoBar(_ offer: Binding<UndoOffer?>) -> some View { modifier(UndoBar(offer: offer)) }
}

/// Neben dem Hauptknopf: gleiche Form, aber nur Umriss in Indigo. So bleibt je Seite genau ein gefüllter Knopf.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.head(17, relativeTo: .body).weight(.semibold))
            .foregroundStyle(Palette.accent)
            .padding(.horizontal, 24)
            .frame(minHeight: 44)
            .background(configuration.isPressed ? Palette.selection : Color.clear, in: Capsule())
            .overlay(Capsule().strokeBorder(Palette.accent, lineWidth: 1))
    }
}

extension ButtonStyle where Self == OutlineButtonStyle {
    static var outline: OutlineButtonStyle { OutlineButtonStyle() }
}

extension ButtonStyle where Self == InkButtonStyle {
    static var ink: InkButtonStyle { InkButtonStyle() }
}

/// Auswahl-Chip (gewählt: Umriss und Schrift in Indigo auf zartem Grund, damit er nie wie der Hauptknopf aussieht).
struct Chip: View {
    let title: String
    let on: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(on ? Palette.accent : Palette.ink)
                .padding(.horizontal, 10)
                .frame(minHeight: 36)
                .background(on ? Palette.tint : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
                .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(on ? Palette.accent : Palette.line, lineWidth: 1))
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .frame(minHeight: 44)
        .accessibilityAddTraits(on ? .isSelected : [])
    }
}

extension String {
    /// Bricht nicht um: „4. Mose 15“, „29. Dezember“, „24,99 €“.
    var unbroken: String { replacingOccurrences(of: " ", with: "\u{00A0}") }
}

/// Lesetage für die Serie, gerechnet mit Kalendertagen statt Zeitpunkten (Reisen über Zeitzonen).
enum ReadingStats {
    static func streak(_ days: [ReadingDay], now: Date = CoreClock.now, zone: TimeZone = .current) -> Int {
        guard let today = DayKey.date(DayKey.string(now, zone: zone)) else { return 0 }
        return Streaks.compute(dates: days.compactMap { DayKey.date($0.dayKey) }, now: today, calendar: DayKey.calendar).current
    }

    /// Längste Serie überhaupt.
    static func best(_ days: [ReadingDay]) -> Int {
        Streaks.compute(dates: days.compactMap { DayKey.date($0.dayKey) }, calendar: DayKey.calendar).best
    }

    /// Volle Kalenderwochen bis zu der von `today`, die älteste zuerst. Beginn der Woche wie auf dem iPhone eingestellt.
    static func weeks(_ count: Int, until today: Date, calendar: Calendar = TextLanguage.calendar) -> [[Date]] {
        let own = calendar.inGregorian
        guard let start = own.dateInterval(of: .weekOfYear, for: today)?.start else { return [] }
        return (0..<count).map { (row: Int) -> [Date] in
            (0..<7).compactMap { (column: Int) -> Date? in
                own.date(byAdding: .day, value: (row - count + 1) * 7 + column, to: start)
            }
        }
    }
}
