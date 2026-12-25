import SwiftUI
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
    /// Offener Bereich in „Entdecken“: 0 Themen, 1 Suche, 2 Gebete. Bleibt nach dem Lesen einer Stelle erhalten.
    var discoverSection = 0
    /// Geöffnetes Thema in „Entdecken“.
    var discoverPath: [VerseTopic] = []
    /// Letzte Suche in der Bibel: Wer von einem Treffer zurückkommt, findet die Liste wieder.
    var searchQuery = ""
    /// Geöffneter Plan in „Pläne“ (Kennung).
    var plansPath: [String] = []
    /// Die Feier „Tag geschafft“ ist offen (danach darf die App nach einer Bewertung fragen).
    var isCelebrating = false

    func refreshToday(now: Date = CoreClock.now, calendar: Calendar = .current) {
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

    /// „Gebetsliste“ auf „Heute“: gleich zu den Gebeten, nicht zu den Themen.
    func openPrayers() {
        resetDiscover()
        tab = "discover"
        discoverSection = 2
    }

    /// „Plan wählen“ auf „Heute“: die Liste der Pläne, nicht ein zuletzt geöffneter.
    func choosePlan() {
        plansPath = []
        go("plans")
    }

    private func resetDiscover() {
        discoverSection = 0
        discoverPath = []
        searchQuery = ""
    }

    /// Nach „Alle Daten löschen“: keine alte Stelle, keine alte Suche und kein alter Plan-Tag mehr.
    func forgetPlace() {
        resetDiscover()
        plansPath = []
        reader = Prefs.lastChapter
        focusVerse = nil
        planContext = nil
    }

    /// Zurück aus dem Leser.
    func leaveReader() {
        tab = returnTab == "bible" ? "today" : returnTab
    }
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

extension View {
    /// Grund für ganze Bildschirme.
    func paperBackground() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }

    /// Hauptknopf fest 12 pt über dem unteren Rand (der Menüleiste); der Inhalt läuft mit weichem Verlauf dahinter aus.
    /// Die Schrift im Knopf wächst mit, aber nur so weit, dass er ganz sichtbar bleibt.
    func bottomAction<Action: View>(@ViewBuilder _ action: () -> Action) -> some View {
        let button = action()
        return safeAreaInset(edge: .bottom, spacing: 0) {
            VStack(spacing: 0) {
                LinearGradient(colors: [Palette.paper.opacity(0), Palette.paper], startPoint: .top, endPoint: .bottom)
                    .frame(height: 24)
                    .allowsHitTesting(false)
                button
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .padding(.horizontal, 24)
                    .padding(.bottom, 12)
                    .frame(maxWidth: .infinity)
                    .background(Palette.paper)
            }
        }
    }

    /// Deckt den Streifen hinter Uhr und Akkuanzeige ab: Gescrollter Text läuft dort nicht hinein.
    func statusBarCover() -> some View {
        overlay(alignment: .top) {
            Color.clear
                .frame(height: 1)
                .background(Palette.paper, ignoresSafeAreaEdges: .top)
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

/// Kleine Abschnittsüberschrift: Großbuchstaben, gesperrt, leise (wie im Stundenbuch).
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
            .font(.title3.weight(.semibold))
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

    var body: some View {
        HStack(spacing: 12) {
            AdaptiveStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).font(AppFont.text(17)).foregroundStyle(Palette.ink)
                    if let detail { Text(detail).font(.footnote).foregroundStyle(Palette.muted) }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                if let value { Text(value).font(.subheadline).foregroundStyle(Palette.muted) }
            }
            if chevron {
                Image(systemName: "chevron.right").font(.footnote.weight(.semibold)).foregroundStyle(Palette.muted)
                    .accessibilityHidden(true)
            }
        }
        .padding(.vertical, 6)
        .frame(minHeight: 54)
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

    var body: some View {
        let fill: Color = isEnabled ? Palette.accent.opacity(configuration.isPressed ? 0.8 : 1) : Palette.track
        configuration.label
            .font(AppFont.head(17, relativeTo: .body).weight(.bold))
            .foregroundStyle(isEnabled ? Palette.onAccent : Palette.muted)
            .padding(.horizontal, 18)
            .frame(minHeight: 44)
            .background(fill, in: Capsule())
    }
}

/// Zweiter Knopf: nur Haarlinie.
struct LineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline.weight(.bold))
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 14)
            .frame(minHeight: 44)
            .background(configuration.isPressed ? Palette.selection : Color.clear, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 16, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }
}

/// Neben dem Hauptknopf: gleiche Form, aber nur Umriss in Indigo. So bleibt je Seite genau ein gefüllter Knopf.
struct OutlineButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(AppFont.head(17, relativeTo: .body).weight(.semibold))
            .foregroundStyle(Palette.accent)
            .padding(.horizontal, 18)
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

extension ButtonStyle where Self == LineButtonStyle {
    static var line: LineButtonStyle { LineButtonStyle() }
}

/// Auswahl-Chip (gewählt: Umriss und Schrift in Indigo auf zartem Grund, damit er nie wie der Hauptknopf aussieht).
struct Chip: View {
    let title: String
    let on: Bool
    var stretch = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.subheadline.weight(.bold))
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .foregroundStyle(on ? Palette.accent : Palette.ink)
                .padding(.horizontal, 10)
                .frame(maxWidth: stretch ? CGFloat.infinity : nil, minHeight: 36)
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
}
