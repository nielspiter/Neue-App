import SwiftUI
import PhotoCore

/// Farben und Maße der App. Grün gehört nur dem Gras und den Haken, nie Schrift, Knopf oder Hintergrund.
enum Rasen {
    static let margin: CGFloat = 20

    static let bg = dynamic(0xFFFFFF, 0x0B0C0F)
    static let ink = dynamic(0x14171A, 0xF3F5F7)
    static let onInk = dynamic(0xFFFFFF, 0x14171A)
    static let mute = dynamic(0x626872, 0xA3A9B3)
    static let line = dynamic(0xE8EAEE, 0x25282E)
    static let soft = dynamic(0xF3F5F7, 0x1B1E23)
    /// Leere Bahn: Monat vor dem ersten Start.
    static let empty = dynamic(0xEEF0F3, 0x1B1E23)
    static let quiet = dynamic(0xA7ADB7, 0x5C626D)
    static let halm = dynamic(0x4F9120, 0x9ACF5B)
    /// Warnung bei zu viel (Schrift, Kontrast über 4,5).
    static let warn = dynamic(0xB3401A, 0xFF9B73)

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }

    static func ui(_ hex: UInt32) -> UIColor {
        UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}

/// Überschrift einer Seite, 34 pt halbfett, wächst mit der Schriftgröße.
struct TitleText: View {
    let text: String
    @ScaledMetric private var size: CGFloat

    init(_ text: String, size: CGFloat = 34) {
        self.text = text
        _size = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        Text(text)
            .font(.system(size: size, weight: .semibold))
            .tracking(-0.6)
            .foregroundStyle(Rasen.ink)
            .minimumScaleFactor(0.6)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Große ruhige Zahl mit kleiner Einheit; nie als dünner Schnitt, draußen in der Sonne liest man ihn schlecht.
struct BigNumber: View {
    let value: String
    let unit: String
    @ScaledMetric private var size: CGFloat

    init(_ value: String, _ unit: String, size: CGFloat = 72) {
        self.value = value
        self.unit = unit
        _size = ScaledMetric(wrappedValue: size, relativeTo: .largeTitle)
    }

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: size * 0.08) {
            Text(value).font(.system(size: size, weight: .regular)).tracking(-size * 0.03).monospacedDigit()
                .contentTransition(.numericText())
            Text(unit).font(.system(size: size * 0.4, weight: .regular))
        }
        .foregroundStyle(Rasen.ink)
        .lineLimit(1)
        .minimumScaleFactor(0.4)
        .accessibilityElement(children: .combine)
    }
}

/// Pillenknopf: schwarz für die eine Hauptsache, hellgrau für alles andere.
struct PillStyle: ButtonStyle {
    /// `firm`: kräftigeres Grau für Zweitknöpfe auf Weiß, draußen in der Sonne gut als Knopf zu erkennen.
    enum Kind { case ink, soft, firm }
    var kind: Kind = .ink
    var height: CGFloat = 54
    @Environment(\.isEnabled) private var isEnabled

    private var ground: Color {
        switch kind {
        case .ink: return Rasen.ink
        case .soft: return Rasen.soft
        case .firm: return Self.firmGround
        }
    }

    private static let firmGround = Rasen.dynamic(0xE8EAEE, 0x2A2E35)

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .labelStyle(PillLabelStyle())
            .font(.body.weight(.semibold))
            .lineLimit(2)
            .minimumScaleFactor(0.65)
            .multilineTextAlignment(.center)
            .foregroundStyle(kind == .ink ? Rasen.onInk : Rasen.ink)
            .padding(.horizontal, 18)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(ground, in: RoundedRectangle(cornerRadius: height / 2, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.45)
            .contentShape(Rectangle())
            // Größte Schrift: Der Knopf wächst mit, wird aber nie lauter als die Überschrift.
            .dynamicTypeSize(...DynamicTypeSize.accessibility2)
    }
}

/// Symbol und Wort im Knopf auf einer Mitte, in jeder Schriftgröße.
struct PillLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(alignment: .center, spacing: 8) {
            configuration.icon
            configuration.title
        }
    }
}

/// Runder Knopf, 44 pt. `onPhoto` = immer weiß, für die Lage auf einem Foto.
struct RoundIcon: View {
    let symbol: String
    var onPhoto = false

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(onPhoto ? Color(hex: 0x14171A) : Rasen.ink)
            .frame(width: 44, height: 44)
            .background(onPhoto ? Color.white.opacity(0.94) : Rasen.soft, in: Circle())
            .contentShape(Circle())
    }
}

struct RoundButton: View {
    let symbol: String
    let label: String
    var onPhoto = false
    let action: () -> Void

    var body: some View {
        Button(action: action) { RoundIcon(symbol: symbol, onPhoto: onPhoto) }
            .buttonStyle(.plain)
            .accessibilityLabel(label)
    }
}

/// Feine Trennlinie.
struct Hairline: View {
    var body: some View { Rectangle().fill(Rasen.line).frame(height: 1).accessibilityHidden(true) }
}

struct Chevron: View {
    var body: some View {
        Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Rasen.mute).accessibilityHidden(true)
    }
}

/// Schild „Beispiel“ auf mitgelieferten Bildern.
struct ExampleTag: View {
    var body: some View {
        Text(T("example")).font(.caption)
            .foregroundStyle(Color(hex: 0x14171A))
            .padding(.horizontal, 9).padding(.vertical, 2)
            .background(Color.white.opacity(0.94), in: Capsule())
            .dynamicTypeSize(...DynamicTypeSize.xxLarge)
            .padding(8)
    }
}

/// Zeile mit Text links, Wert rechts und Pfeil; bei sehr großer Schrift untereinander.
struct LinkRow: View {
    let title: String
    var value: String = ""
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 12) {
            if typeSize.isAccessibilitySize {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).foregroundStyle(Rasen.ink)
                    if !value.isEmpty { Text(value).foregroundStyle(Rasen.mute) }
                }
                Spacer(minLength: 0)
            } else {
                Text(title).foregroundStyle(Rasen.ink)
                Spacer(minLength: 0)
                if !value.isEmpty { Text(value).foregroundStyle(Rasen.mute) }
            }
            Chevron()
        }
        .font(.body)
        .multilineTextAlignment(.leading)
        .padding(.vertical, 8)
        .frame(minHeight: 50)
        .contentShape(Rectangle())
    }
}

/// Mitgelieferte Beispielbilder (`Resources/DemoPhotos`, Herkunft in BILDNACHWEISE.md).
enum DemoPhoto {
    static func data(_ name: String) -> Data? {
        Bundle.main.url(forResource: name, withExtension: "jpg").flatMap { try? Data(contentsOf: $0) }
    }

    /// Beispiel-Befund in der Sprache der App.
    static var resultJSON: Data? {
        Bundle.main.url(forResource: T("demo.file"), withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    /// Beispiel-Befund als Antwort im Foto-Ablauf: nur in Testfassungen für Bildschirmfotos (`-seedDemo YES`, `-shotScan YES`).
    static func shotResult(_ defaults: UserDefaults = .standard) -> Data? {
        #if DEBUG
        // `-shotNoService YES`: die ehrliche Meldung ohne Adresse des KI-Dienstes.
        if defaults.bool(forKey: "shotNoService") { return nil }
        return defaults.bool(forKey: "seedDemo") || defaults.bool(forKey: "shotScan")
            ? (defaults.bool(forKey: "shotAsk") ? askJSON : seedJSON) : nil
        #else
        return nil
        #endif
    }

    /// Beispiel für die Bilder; `-shotToxic YES`: Unkraut mit einer giftigen Pflanze, für die Hinweise am Schritt.
    static var seedJSON: Data? {
        #if DEBUG
        guard UserDefaults.standard.bool(forKey: "shotToxic"), let data = resultJSON,
              var demo = try? JSONDecoder().decode(LawnAnalysis.self, from: data), !demo.weeds.isEmpty else { return resultJSON }
        demo.headline = T("mark.weeds")
        demo.problems = [LawnProblem(kind: "weeds", severity: "medium", title: T("mark.weeds"), causes: [])]
        demo.weeds[0].name = "Ranunculus repens"
        demo.weeds[0].botanical = "Ranunculus repens"
        demo.weeds[0].toxic = "yes"
        demo.marks = nil
        return try? JSONEncoder().encode(demo)
        #else
        return resultJSON
        #endif
    }

    /// Für das Bild der kurzen Frage (`-shotAsk YES`): gelbe Stellen ohne klare Ursache.
    private static var askJSON: Data? {
        guard let data = resultJSON, var demo = try? JSONDecoder().decode(LawnAnalysis.self, from: data) else { return nil }
        demo.headline = T("worry.patches")
        demo.problems = [LawnProblem(kind: "yellowing", severity: "medium", title: T("mark.yellow"), causes: [])]
        demo.marks = nil
        return try? JSONEncoder().encode(demo)
    }

    /// Dieselbe Stelle dreimal, als Beispiel für den Verlauf.
    static var courseJSON: Data? {
        Bundle.main.url(forResource: T("demo.file") + "Verlauf", withExtension: "json").flatMap { try? Data(contentsOf: $0) }
    }

    static let moss: UIImage? = data("demo-scan").flatMap(UIImage.init(data:))

    /// Beispieldaten sind geladen (nur Bildschirmfotos): Dann tragen die Bilder das Schild „Beispiel“.
    static var isSeeded: Bool { UserDefaults.standard.bool(forKey: "seedDemo") }
}

extension View {
    /// Weißer (dunkel: fast schwarzer) Seitengrund.
    func rasenPage() -> some View { background(Rasen.bg.ignoresSafeArea()) }

    /// Knopf am unteren Rand, über der Menüleiste; Inhalt läuft weich davor aus, neben dem Knopf schaut nichts hervor.
    /// `fade` ist die Höhe des Auslaufs über dem Knopf. Mit 12 beginnt er erst am Knopf, für Seiten mit `wholeLine()`.
    func bottomBar<Bar: View>(fade: CGFloat = 40, @ViewBuilder _ bar: () -> Bar) -> some View {
        modifier(BottomBar(fade: fade, bar: bar()))
    }

    /// Zeile, die über dem festen Knopf nur ganz oder gar nicht zu sehen ist, nie halb.
    func wholeLine() -> some View { modifier(WholeLine()) }

    /// Umbruch nur zwischen Wörtern, ohne Silbentrennung.
    func wholeWords() -> some View { typesettingLanguage(Locale.Language(identifier: "und")) }
}

private struct BottomBar<Bar: View>: ViewModifier {
    let fade: CGFloat
    let bar: Bar
    @State private var edge: CGFloat = .infinity

    func body(content: Content) -> some View {
        content
            .environment(\.barEdge, edge)
            .safeAreaInset(edge: .bottom, spacing: 0) { room }
    }

    private var room: some View {
        bar
            .padding(.horizontal, Rasen.margin)
            .padding(.top, 12)
            .padding(.bottom, 14)
            .background { ground }
            .background { edgeReader }
    }

    private var ground: some View {
        VStack(spacing: 0) {
            LinearGradient(colors: [Rasen.bg.opacity(0), Rasen.bg], startPoint: .top, endPoint: .bottom).frame(height: fade)
            Rasen.bg
        }
        .padding(.top, 12 - fade)
        .ignoresSafeArea(edges: .bottom)
        .allowsHitTesting(false)
    }

    private var edgeReader: some View {
        GeometryReader { proxy in
            Color.clear.onChange(of: proxy.frame(in: .global).minY, initial: true) { _, top in edge = top }
        }
    }
}

/// Oberkante des festen Knopfs auf dem Bildschirm; ohne Knopf unendlich.
private struct BarEdgeKey: EnvironmentKey {
    static let defaultValue: CGFloat = .infinity
}

private extension EnvironmentValues {
    var barEdge: CGFloat {
        get { self[BarEdgeKey.self] }
        set { self[BarEdgeKey.self] = newValue }
    }
}

private struct WholeLine: ViewModifier {
    @Environment(\.barEdge) private var barEdge

    func body(content: Content) -> some View {
        let edge = barEdge
        return content.visualEffect { view, proxy in
            view.opacity(BarFit.opacity(proxy.frame(in: .global), edge: edge))
        }
    }
}

enum BarFit {
    /// Was höher ist, bleibt immer stehen, sonst käme es auf kleinen iPhones nie ganz ins Bild.
    static let tallest: CGFloat = 200

    /// Mit bloßem Auge nicht zu sehen, aber nicht ganz 0, damit VoiceOver die Zeile weiter findet.
    static func opacity(_ frame: CGRect, edge: CGFloat) -> Double {
        let fits = frame.maxY <= edge + 1
        return fits || frame.height > tallest ? 1 : 0.011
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
