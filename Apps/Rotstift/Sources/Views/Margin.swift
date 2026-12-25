import SwiftUI
import PhotoCore

// „Textmarker statt Rotstift“: Links läuft eine Randspalte durch die ganze Seite. Jede Rückmeldung steht als Zeichen auf der
// Höhe ihrer Zeile. Falsch ist nie rot, sondern mit Textmarker-Gelb hinterlegt: „hier noch einmal hinsehen“.

// MARK: - Farben

extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(red: CGFloat((rgb >> 16) & 0xFF) / 255, green: CGFloat((rgb >> 8) & 0xFF) / 255,
                  blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
    }
}

extension Color {
    /// Farbe für hellen und dunklen Modus.
    static func pair(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(UIColor { $0.userInterfaceStyle == .dark ? UIColor(rgb: dark) : UIColor(rgb: light) })
    }

    /// Seite und Leisten.
    static let ground = Color.pair(0xFFFFFF, 0x0B0B0F)
    /// Text, Zeichen, Hauptknopf.
    static let ink = Color.pair(0x111317, 0xF4F5F7)
    static let onInk = Color.pair(0xFFFFFF, 0x111317)
    /// Unterzeilen und Pfeile.
    static let subtleText = Color.pair(0x5F6672, 0xA3A9B4)
    /// Randlinie, Kapselrand, Trenner.
    static let hairline = Color.pair(0xE6E8EC, 0x2A2C33)
    /// Ruhige Fläche für Entscheidungen und Nebenknöpfe.
    static let surface = Color.pair(0xF4F5F7, 0x18191F)
    /// Kästchen einer richtigen Aufgabe im Lernstand.
    static let boxRight = Color.pair(0xECEEF2, 0x2A2C33)
    /// Strich einer richtigen Aufgabe im Kurzbild der Mappe.
    static let barRight = Color.pair(0xD5D9DF, 0x4A4E58)
    /// Leerer Auswahlkreis.
    static let ringOff = Color.pair(0xB9BEC7, 0x5A5F6A)
    /// Textmarker: nur Fehlerstelle und Fehlerzählung. Zeichen darauf immer in `onMarker`.
    static let marker = Color(hex: 0xFFE45C)
    static let onMarker = Color(hex: 0x111317)
    /// Nur für „Alle Daten löschen“.
    static let danger = Color.pair(0xC8102E, 0xFF6B7A)
}

// MARK: - Schrift

/// Systemschrift in fester Entwurfsgröße, die mit der eingestellten Schriftgröße wächst; große Schriften mit Obergrenze.
private struct InkFont: ViewModifier {
    @ScaledMetric private var size: CGFloat
    let weight: Font.Weight
    let limit: CGFloat
    let tracking: CGFloat

    init(size: CGFloat, weight: Font.Weight, limit: CGFloat, tracking: CGFloat) {
        let style: Font.TextStyle = size >= 28 ? .largeTitle : size >= 21 ? .title2 : size >= 19 ? .title3
            : size >= 16 ? .body : size >= 14 ? .subheadline : .footnote
        _size = ScaledMetric(wrappedValue: size, relativeTo: style)
        self.weight = weight
        self.limit = limit
        self.tracking = tracking
    }

    func body(content: Content) -> some View {
        content.font(.system(size: min(size, limit), weight: weight)).tracking(tracking)
    }
}

extension View {
    /// Schriftgröße aus dem Entwurf in Punkten.
    func sized(_ size: CGFloat, _ weight: Font.Weight = .regular) -> some View {
        let limit: CGFloat = size >= 50 ? 72 : size >= 34 ? 50 : size >= 26 ? 42 : size >= 19 ? 40 : .infinity
        let tracking: CGFloat = size >= 50 ? -2 : size >= 32 ? -0.8 : size >= 26 ? -0.4 : 0
        return modifier(InkFont(size: size, weight: weight, limit: limit, tracking: tracking))
    }

    /// Text darf umbrechen und wird nie abgeschnitten.
    func wraps() -> some View { fixedSize(horizontal: false, vertical: true) }
}

extension DynamicTypeSize {
    /// Bedienungshilfe-Größen: Zeichen größer, Zeilen gestapelt, der Hauptknopf rollt mit.
    var isLarge: Bool { self >= .accessibility1 }
}

// MARK: - Raster

enum Raster {
    static let side: CGFloat = 20
    /// Breite der Randspalte; das Foto beginnt genau hier.
    static let margin: CGFloat = 52
    static let lineX: CGFloat = 51
    /// Luft zwischen Kopfleiste und Heftblatt, damit die Handschrift nicht an den Titel stößt.
    static let sheetTop: CGFloat = 12
    /// Abstand vom Rand der Spalte zum Text (Text bei x = 68, bei großer Schrift 66).
    static func textInset(large: Bool) -> CGFloat { large ? 14 : 16 }
}

// MARK: - Menüleiste und schlichte Seiten

private struct ShellBarInsetKey: EnvironmentKey { static let defaultValue: CGFloat = 0 }
private struct PlainMarginKey: EnvironmentKey { static let defaultValue = false }

extension EnvironmentValues {
    /// Platz, den die Menüleiste unten braucht (mit Home-Strich); 0 = Seite ohne Menüleiste (Fenster über der App).
    var shellBarInset: CGFloat {
        get { self[ShellBarInsetKey.self] }
        set { self[ShellBarInsetKey.self] = newValue }
    }

    /// Seite ohne Randspalte (Profil): Dort gibt es keine Zeichen, eine leere Spalte wäre nur verlorener Platz.
    var plainMargin: Bool {
        get { self[PlainMarginKey.self] }
        set { self[PlainMarginKey.self] = newValue }
    }
}

enum ShellBar {
    /// Was einer Seite unten noch fehlt: Der `NavigationStack` reicht den Platz der Menüleiste nicht (überall) an seine Seiten
    /// weiter. Kommt er an, bleibt nichts zu tun, es wird nie doppelt gerechnet.
    static func missing(needed: CGFloat, received: CGFloat?) -> CGFloat {
        guard let received else { return 0 }
        return max(0, needed - received)
    }
}

/// Misst außerhalb des `NavigationStack`, wie viel Platz die Menüleiste braucht, und gibt es ausdrücklich an die Seiten weiter.
struct ShellBarAware<Content: View>: View {
    @State private var inset: CGFloat = 0
    let content: Content

    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        ZStack {
            BottomInsetProbe { inset = $0 }
            content.environment(\.shellBarInset, inset)
        }
    }
}

private struct BottomInsetProbe: View {
    let report: (CGFloat) -> Void

    var body: some View {
        GeometryReader { geo in
            Color.clear
                .onAppear { report(geo.safeAreaInsets.bottom) }
                .onChange(of: geo.safeAreaInsets.bottom) { _, value in report(value) }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Hält unten den Platz der Menüleiste frei, soweit er nicht schon ankommt.
private struct ShellBarClearance: ViewModifier {
    @Environment(\.shellBarInset) private var needed
    @State private var received: CGFloat?
    let fill: Color

    func body(content: Content) -> some View {
        content
            .safeAreaInset(edge: .bottom, spacing: 0) {
                fill.frame(height: ShellBar.missing(needed: needed, received: received)).allowsHitTesting(false)
            }
            .background { BottomInsetProbe { received = $0 } }
    }
}

// MARK: - Zeichen am Rand

/// Ein Zeichen, eine Bedeutung, auf allen Seiten gleich. Ein Kreuz gibt es nur noch zum Schließen.
enum MarginSign: Equatable {
    case right, again, improved, partly, open, practise, stepDone, notGraded
    case label(String, current: Bool)

    init(_ kind: PhotoMark.Kind) {
        switch kind {
        case .check: self = .right
        case .half: self = .partly
        case .cross: self = .again
        case .question: self = .open
        }
    }

    static func of(_ task: TaskResult) -> MarginSign {
        if task.excluded && !task.needsCheck { return .notGraded }
        return MarginSign(PhotoMark.Kind.of(verdict: task.verdict, open: task.needsCheck))
    }

    /// Was VoiceOver sagt; `nil` = Zeichen ist nur Schmuck der Zeile.
    var spoken: String? {
        switch self {
        case .right: return T("verdict.correct")
        case .again: return T("sign.again")
        case .improved: return T("sign.improved")
        case .partly: return T("verdict.partly")
        case .open: return T("state.notGraded")
        case .stepDone: return T("a11y.done")
        case .notGraded: return T("excluded.short")
        case .practise, .label: return nil
        }
    }
}

struct MarginGlyph: View {
    let sign: MarginSign
    var size: CGFloat = 26

    /// Schriftgröße von Ziffern am Rand: 15 im kleinen Zeichen; im großen (Bedienungshilfe-Größen) fast so hoch wie der Text.
    static func labelSize(_ size: CGFloat) -> CGFloat { size >= 30 ? size * 0.82 : max(size * 15 / 26, 13) }

    var body: some View {
        Group {
            if size <= PhotoMarkLayout.dot { dotShape } else { drawing.frame(width: size, height: size) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(sign.spoken ?? "")
        .accessibilityHidden(sign.spoken == nil)
    }

    private var dotShape: some View {
        Circle().fill(sign == .again || sign == .partly ? Color.marker : Color.ink)
            .frame(width: PhotoMarkLayout.dot, height: PhotoMarkLayout.dot)
    }

    @ViewBuilder private var drawing: some View {
        switch sign {
        case .right:
            symbol("checkmark", 14, .medium).foregroundStyle(Color.ink)
        case .again:
            // Auge statt Kreispfeil: „noch einmal ansehen“, nicht „rückgängig“.
            Circle().fill(Color.marker)
                .overlay { symbol("eye", 12, .semibold).foregroundStyle(Color.onMarker) }
        case .improved:
            // Haken auf einem Strich Textmarker: war gelb, stimmt jetzt.
            symbol("checkmark", 14, .semibold).foregroundStyle(Color.ink)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .overlay(alignment: .bottom) { Capsule().fill(Color.marker).frame(width: size * 0.7, height: max(size * 0.16, 3)) }
        case .partly:
            partly
        case .open:
            Circle().strokeBorder(Color.ink, style: StrokeStyle(lineWidth: 1.6, dash: [3.4, 3.1]))
                .overlay { symbol("questionmark", 13, .medium).foregroundStyle(Color.ink) }
        case .practise:
            symbol("pencil", 17, .regular).foregroundStyle(Color.ink)
        case .stepDone:
            Circle().fill(Color.ink)
                .overlay { symbol("checkmark", 12, .semibold).foregroundStyle(Color.onInk) }
        case .notGraded:
            symbol("minus", 14, .medium).foregroundStyle(Color.subtleText)
        case .label(let text, let current):
            Text(text)
                .font(.system(size: MarginGlyph.labelSize(size), weight: current ? .semibold : .regular)).monospacedDigit()
                .foregroundStyle(current ? Color.ink : Color.subtleText)
                .fixedSize()
        }
    }

    private var partly: some View {
        Circle().fill(Color.ground)
            .overlay(alignment: .leading) { Rectangle().fill(Color.marker).frame(width: size / 2) }
            .clipShape(Circle())
            .overlay { Circle().strokeBorder(Color.ink, lineWidth: 1.5) }
            .overlay { symbol("checkmark", 11, .semibold).foregroundStyle(Color.ink) }
    }

    private func symbol(_ name: String, _ points: CGFloat, _ weight: Font.Weight) -> some View {
        Image(systemName: name).font(.system(size: size * points / 26, weight: weight))
    }
}

// MARK: - Zeilen

/// Zeile einer Seite: Zeichen mittig in der Randspalte, Text daneben. Die Randlinie selbst zeichnet `MarginPage`.
struct MarginRow<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.plainMargin) private var plain
    let sign: MarginSign?
    let vertical: CGFloat
    let signOffset: CGFloat
    /// Kleineres Zeichen für Zeilen, die nur nebenbei dastehen (erledigte und spätere Schritte).
    let quiet: Bool
    let content: Content

    init(_ sign: MarginSign? = nil, vertical: CGFloat = 16, signOffset: CGFloat = 0, quiet: Bool = false, @ViewBuilder content: () -> Content) {
        self.quiet = quiet
        self.sign = sign
        self.vertical = vertical
        self.signOffset = signOffset
        self.content = content()
    }

    var body: some View {
        let large = typeSize.isLarge
        HStack(alignment: .top, spacing: 0) {
            if !plain {
                Group {
                    if let sign {
                        MarginGlyph(sign: sign, size: glyph(large)).padding(.top, max(0, vertical - (large ? -3 : 2) + signOffset))
                    } else {
                        Color.clear.frame(height: 1)
                    }
                }
                .frame(width: Raster.margin)
            }
            content
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, plain ? Raster.side : Raster.textInset(large: large))
                .padding(.trailing, Raster.side)
                .padding(.vertical, vertical)
        }
    }

    private func glyph(_ large: Bool) -> CGFloat {
        if large { return quiet ? 32 : 38 }
        return quiet ? 20 : 26
    }
}

/// Kleiner Pfeil am Zeilenende, wächst mit der Schrift.
struct RowChevron: View {
    var name = "chevron.right"
    var flipped = false

    var body: some View {
        Image(systemName: name)
            .sized(15, .semibold)
            .foregroundStyle(Color.subtleText)
            .rotationEffect(.degrees(flipped ? 180 : 0))
            .accessibilityHidden(true)
    }
}

/// Zeile, die irgendwohin führt: Titel, Unterzeile, Pfeil.
struct MarginLinkLabel: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let title: String
    var detail: String?
    var value: String?

    var body: some View {
        HStack(alignment: .center, spacing: 10) {
            VStack(alignment: .leading, spacing: 3) {
                Text(shownTitle).sized(17, detail == nil ? .regular : .semibold).foregroundStyle(Color.ink).wraps()
                if let detail, !detail.isEmpty {
                    Text(detail.keepingSums).sized(15).foregroundStyle(Color.subtleText).wraps()
                }
            }
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, alignment: .leading)
            if let value { Text(value).sized(17).foregroundStyle(Color.subtleText).multilineTextAlignment(.trailing) }
            RowChevron()
        }
        .frame(minHeight: 44)
        .contentShape(Rectangle())
    }

    /// Bei großer Schrift passen lange Wörter nicht in eine Zeile: dann mit Trennstrich statt mitten im Wort gebrochen.
    private var shownTitle: String {
        let text = title.keepingSlashTogether.keepingSums
        return typeSize.isLarge ? text.softHyphenated : text
    }
}

/// Überschrift eines Abschnitts (20 semibold).
struct BlockTitle: View {
    let text: String
    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text.keepingSlashTogether).sized(20, .semibold).foregroundStyle(Color.ink).wraps()
            .accessibilityAddTraits(.isHeader)
    }
}

/// „Nur für Eltern“: steht überall dort, wo die Lösung zu sehen ist.
struct ParentsOnly: View {
    var body: some View {
        Text(T("parents.only")).sized(13, .semibold).foregroundStyle(Color.subtleText).wraps()
    }
}

/// Große Zahl mit Wort daneben („4 von 6 richtig, 1 offen“). Bei großer Schrift ist beides ein Satz: Er bricht zwischen den
/// Wörtern um, die Zahl steht nie allein über dem Rest.
struct BigNumber: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let number: String
    let word: String
    // Gleiche Größen und Obergrenzen wie `sized(56)` und `sized(22)`; zusammengesetzter Text braucht sie als Schrift.
    @ScaledMetric(relativeTo: .largeTitle) private var numberSize: CGFloat = 56
    @ScaledMetric(relativeTo: .title2) private var wordSize: CGFloat = 22

    var body: some View {
        Group {
            if typeSize.isLarge {
                sentence.wraps()
            } else {
                HStack(alignment: .firstTextBaseline, spacing: 8) {
                    Text(number).sized(56, .light).lineLimit(1).minimumScaleFactor(0.6)
                    Text(word).sized(22).wraps()
                }
            }
        }
        .foregroundStyle(Color.ink)
        .accessibilityElement(children: .combine)
    }

    private var sentence: Text {
        let first = Text(number).font(.system(size: min(numberSize, 72), weight: .light)).tracking(-2)
        let rest = Text(" " + word).font(.system(size: min(wordSize, 40)))
        return first + rest
    }
}

// MARK: - Seite

/// Seitentitel der vier Reiter: groß links, rechts auf gleicher Grundlinie ein kurzer Text oder Knopf.
struct PageTitle<Trailing: View>: View {
    let title: String
    let trailing: Trailing

    init(_ title: String, @ViewBuilder trailing: () -> Trailing) {
        self.title = title
        self.trailing = trailing()
    }

    var body: some View {
        FlowTitle {
            Text(title).sized(34, .bold).foregroundStyle(Color.ink).lineLimit(1).minimumScaleFactor(0.6)
                .accessibilityAddTraits(.isHeader)
        } trailing: { trailing }
        .padding(.horizontal, Raster.side)
        .padding(.top, 8)
        .padding(.bottom, 14)
    }
}

private struct FlowTitle<Lead: View, Trail: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder let lead: Lead
    @ViewBuilder let trailing: Trail

    var body: some View {
        if typeSize.isLarge {
            VStack(alignment: .leading, spacing: 4) { lead; trailing }
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                lead.frame(maxWidth: .infinity, alignment: .leading)
                trailing
            }
        }
    }
}

extension PageTitle where Trailing == EmptyView {
    init(_ title: String) { self.init(title) { EmptyView() } }
}

/// Eine Seite der App: Kopf, dann der Teil mit der EINEN durchgehenden Randlinie, unten der Hauptknopf.
/// Bei großer Schrift rollt der Hauptknopf mit, damit er nichts verdeckt.
struct MarginPage<Head: View, Lined: View, Foot: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    private let head: Head
    private let lined: Lined
    private let foot: Foot
    private let hasFoot: Bool
    private let plain: Bool
    /// Rollt gerade Inhalt unter dem festen Fuß durch? Nur dann steht dort eine Linie.
    @State private var runsUnder = false

    /// `showsFoot`: aus, wenn die Seite gerade keinen Hauptknopf hat (sonst bliebe unten ein leerer Streifen).
    /// `plain`: ohne Randspalte und Randlinie, für Seiten ohne Zeichen.
    init(showsFoot: Bool = true, plain: Bool = false, @ViewBuilder head: () -> Head, @ViewBuilder lined: () -> Lined, @ViewBuilder foot: () -> Foot) {
        self.head = head()
        self.lined = lined()
        self.foot = foot()
        self.plain = plain
        hasFoot = showsFoot && Foot.self != EmptyView.self
    }

    private var pinsFoot: Bool { hasFoot && !typeSize.isLarge }

    var body: some View {
        GeometryReader { geo in
            ScrollView {
                VStack(alignment: .leading, spacing: 0) {
                    head
                    VStack(alignment: .leading, spacing: 0) { lined }
                        .environment(\.plainMargin, plain)
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                        .background(alignment: .topLeading) { if !plain { MarginLine() } }
                    if hasFoot && !pinsFoot {
                        foot.padding(.horizontal, Raster.side).padding(.top, 16).padding(.bottom, 20)
                    }
                }
                .frame(minHeight: geo.size.height, alignment: .top)
                .background { underFoot(visible: geo.size.height) }
            }
            .coordinateSpace(.named("marginPage"))
            .scrollBounceBehavior(.basedOnSize)
            .defaultScrollAnchor(ScreenshotSupport.showsEnd ? .bottom : nil)
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if pinsFoot {
                foot
                    .padding(.horizontal, Raster.side)
                    .padding(.vertical, 12)
                    .frame(maxWidth: .infinity)
                    .background(Color.ground)
                    // Klare Oberkante, solange darunter etwas weiterrollt; am Ende der Seite keine Linie.
                    .overlay(alignment: .top) { HairLine().opacity(runsUnder ? 1 : 0) }
            }
        }
        .modifier(ShellBarClearance(fill: pinsFoot ? Color.ground : Color.clear))
        .background(Color.ground.ignoresSafeArea())
    }

    private func underFoot(visible: CGFloat) -> some View {
        GeometryReader { inner in
            let under = inner.frame(in: .named("marginPage")).maxY > visible + 1
            Color.clear
                .onAppear { runsUnder = under }
                .onChange(of: under) { _, now in runsUnder = now }
        }
        .accessibilityHidden(true)
    }
}

extension MarginPage where Foot == EmptyView {
    init(plain: Bool = false, @ViewBuilder head: () -> Head, @ViewBuilder lined: () -> Lined) {
        self.init(plain: plain, head: head, lined: lined) { EmptyView() }
    }
}

extension MarginPage where Head == EmptyView, Foot == EmptyView {
    init(plain: Bool = false, @ViewBuilder lined: () -> Lined) {
        self.init(plain: plain, head: { EmptyView() }, lined: lined) { EmptyView() }
    }
}

/// Feine waagerechte Linie.
struct HairLine: View {
    var body: some View { Rectangle().fill(Color.hairline).frame(height: 1).accessibilityHidden(true) }
}

/// Bei großer Schrift rollt viel Text unter die Kopfzeile: Dort zeigt eine Linie, dass es darüber weitergeht.
private struct HeadLine: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize

    func body(content: Content) -> some View {
        content.overlay(alignment: .top) { if typeSize.isLarge { HairLine() } }
    }
}

struct MarginLine: View {
    var body: some View {
        Rectangle().fill(Color.hairline).frame(width: 1).frame(maxHeight: .infinity)
            .padding(.leading, Raster.lineX)
            .accessibilityHidden(true)
    }
}

extension View {
    /// Reiter mit eigenem großem Titel: Systemleiste aus, beim Rollen scheint nichts unter der Uhr durch.
    func rootPage() -> some View {
        toolbar(.hidden, for: .navigationBar)
            .overlay(alignment: .top) {
                Color.clear.frame(height: 0).background(Color.ground, ignoresSafeAreaEdges: .top)
            }
            // Die Fotoaktion steht im Inhalt; ein schwebender Knopf würde sie nur verdoppeln und Inhalt verdecken.
            .hidesShellScanButton()
    }

    /// Unterseite mit Systemleiste in Seitenfarbe.
    func childPage(_ title: String) -> some View {
        modifier(HeadLine())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbarBackground(Color.ground, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
            .hidesShellScanButton()
    }
}

// MARK: - Knöpfe

/// „Neue Arbeit fotografieren“; bei großer Schrift nur „Fotografieren“, damit der Knopf eine Zeile bleibt.
struct ScanButton: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let action: () -> Void

    var body: some View {
        Button(typeSize.isLarge ? T("home.scan.short") : T("home.scan"), action: action)
            .buttonStyle(InkButtonStyle())
            .accessibilityLabel(T("home.scan"))
    }
}

/// Fotografieren als zweiter Weg neben dem Hauptknopf: runder Knopf mit Kamera; bei großer Schrift ausgeschrieben darunter.
struct ScanSideButton: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let action: () -> Void

    var body: some View {
        if typeSize.isLarge {
            Button(T("home.scan.short"), action: action)
                .buttonStyle(OutlineButtonStyle())
                .accessibilityLabel(T("home.scan"))
        } else {
            Button(action: action) {
                Image(systemName: "camera")
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(Color.ink)
                    .frame(width: 54, height: 54)
                    .background(Color.surface, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(T("home.scan"))
        }
    }
}

/// Hauptknopf: 54 hoch, Kapsel in Tinte. `compact`: 46 hoch und nur so breit wie nötig (aktueller Schritt).
struct InkButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    var compact = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .sized(17, .semibold)
            .multilineTextAlignment(.center)
            .wraps()
            .foregroundStyle(isEnabled ? Color.onInk : Color.subtleText)
            .padding(.horizontal, compact ? 32 : 20)
            .padding(.vertical, 10)
            .frame(maxWidth: compact ? nil : .infinity, minHeight: compact ? 46 : 54)
            .background(isEnabled ? Color.ink : Color.boxRight, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zweiter Weg mit feinem Rand („Speichern, später entscheiden“), gleich hoch wie der Hauptknopf.
struct OutlineButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled
    var minHeight: CGFloat = 54

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .sized(17, .semibold)
            .multilineTextAlignment(.center)
            .wraps()
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: minHeight)
            .background(configuration.isPressed ? Color.surface : Color.ground, in: Capsule())
            .overlay(Capsule().strokeBorder(Color.hairline, lineWidth: 1))
            .contentShape(Capsule())
            .opacity(isEnabled ? 1 : 0.4)
    }
}

/// Nebenaktion als Text („Tipp zeigen“). Bei großer Schrift mit grauer Fläche und mindestens 52 hoch, sonst sähe sie aus
/// wie eine Überschrift.
struct QuietButtonStyle: ButtonStyle {
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.isEnabled) private var isEnabled
    /// Über die volle Breite und mittig (unter dem Hauptknopf), sonst links am Text.
    var wide = false

    func makeBody(configuration: Configuration) -> some View {
        let large = typeSize.isLarge
        return configuration.label
            .sized(wide ? 16 : 15, .semibold)
            .multilineTextAlignment(wide ? .center : .leading)
            .wraps()
            .foregroundStyle(Color.ink)
            .padding(.horizontal, large ? 20 : (wide ? 0 : 14))
            .padding(.vertical, large ? 8 : 0)
            .frame(maxWidth: wide ? .infinity : nil, minHeight: large ? 52 : 44)
            .background {
                if large || !wide { Capsule().fill(Color.surface) }
            }
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : isEnabled ? 1 : 0.4)
    }
}

/// Fläche mit einer Lesart („124“): 60 hoch, Radius 20.
struct ChoiceButtonStyle: ButtonStyle {
    /// Wörter statt Zahlen („Ist richtig“).
    var small = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .sized(small ? 17 : 26, small ? .semibold : .regular)
            .monospacedDigit()
            .multilineTextAlignment(.center)
            .foregroundStyle(Color.ink)
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 60)
            .background(configuration.isPressed ? Color.boxRight : Color.surface, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
            .contentShape(Rectangle())
    }
}
