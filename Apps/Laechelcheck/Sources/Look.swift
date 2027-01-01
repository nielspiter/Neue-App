import SwiftUI
import UIKit
import PhotoCore

/// Farben und Maße der App. Der Grund ist neutral, weil ein farbiger Grund den Blick auf Zahnfarben verfälscht.
enum Smile {
    /// Kirschrot: nur Knöpfe, Auswahl und die heutige Spanne.
    static let accent = dynamic(0x8C1232, 0xF0A3B4)
    static let onAccent = dynamic(0xFFFFFF, 0x2B0A12)
    static let tint = dynamic(0xFAEEF1, 0x2E161C)
    static let page = dynamic(0xFFFFFF, 0x0D0C10)
    static let ink = dynamic(0x17151A, 0xF4F2F7)
    static let mute = dynamic(0x66636E, 0xA6A2B0)
    static let line = dynamic(0xE8E7EC, 0x2A2830)
    static let soft = dynamic(0xF4F4F7, 0x1B1A20)
    static let quiet = dynamic(0xA7A4AF, 0x6A6674)
    /// Lampengelb heißt nur „zählt nicht“.
    static let lamp = dynamic(0x8A5200, 0xF0B45A)
    /// Schrift auf dem Blatt im Foto, hell wie dunkel gleich.
    static let paperInk = Color(hex: 0x221F27)

    static let margin: CGFloat = 20

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        let day = UIColor(Color(hex: light)), night = UIColor(Color(hex: dark))
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? night : day })
    }
}

extension StainKind {
    /// Farbe der Punkte im Tagebuch.
    var color: Color {
        switch self {
        case .coffee: return Color(hex: 0x7A4A2B)
        case .tea: return Color(hex: 0xD08A2E)
        case .redWine: return Color(hex: 0x8E1F4F)
        case .cola: return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(white: 0.62, alpha: 1) : UIColor(white: 0.17, alpha: 1) })
        case .smoking: return Color(hex: 0x8D8A96)
        case .berries: return Color(hex: 0x5B5FC7)
        }
    }
}

/// Datum, wie es überall in der App steht.
enum Day {
    /// Jedes Datum steht in der Sprache der Texte und zählt gregorianisch, auch bei Region Saudi-Arabien.
    static func style(_ base: Date.FormatStyle = .dateTime, locale: Locale = TextLanguage.dates,
                      calendar: Calendar = TextLanguage.calendar) -> Date.FormatStyle {
        var result = base
        result.locale = locale
        result.calendar = calendar
        return result
    }

    /// Eintrag im Tagebuch: in den letzten sieben Tagen Wochentag und Uhrzeit, davor mit Datum, sonst wäre „Montag“ nicht eindeutig.
    static func entry(_ date: Date, now: Date = .now, calendar: Calendar = TextLanguage.calendar) -> String {
        let age = calendar.dateComponents([.day], from: calendar.startOfDay(for: date), to: calendar.startOfDay(for: now)).day ?? 0
        let base: Date.FormatStyle = age < 7 ? .dateTime.weekday(.wide) : .dateTime.day().month(.abbreviated)
        return date.formatted(style(base.hour().minute(), calendar: calendar))
    }

    /// „14. Nov.“, in einem früheren Jahr „14. Nov. 2024“
    static func short(_ date: Date, now: Date = .now) -> String {
        let day = Date.FormatStyle.dateTime.day().month(.abbreviated)
        return date.formatted(style(isEarlierYear(date, now: now) ? day.year() : day))
    }
    /// An den Fotos auf „Heute“: „14. Nov.“; das Jahr steht erst dabei, wenn das Foto älter als ein Jahr ist.
    static func mini(_ date: Date, now: Date = .now) -> String {
        let yearAgo: Date = TextLanguage.calendar.date(byAdding: .year, value: -1, to: now) ?? now
        let isOld: Bool = date < yearAgo
        return isOld ? short(date, now: now) : date.formatted(style(.dateTime.day().month(.abbreviated)))
    }
    /// „14. November“, in einem früheren Jahr „14. November 2024“
    static func long(_ date: Date, now: Date = .now) -> String {
        let day = Date.FormatStyle.dateTime.day().month(.wide)
        return date.formatted(style(isEarlierYear(date, now: now) ? day.year() : day))
    }
    /// Ohne Jahr sähe ein Foto von vor zwei Jahren aus wie eines von diesem.
    private static func isEarlierYear(_ date: Date, now: Date) -> Bool {
        TextLanguage.calendar.component(.year, from: date) < TextLanguage.calendar.component(.year, from: now)
    }
    /// „Samstag, 12. Dezember“
    static func full(_ date: Date) -> String { date.formatted(style(.dateTime.weekday(.wide).day().month(.wide))) }
}

/// Titel einer Seite: 36 pt halbfett, wächst mit der Schriftgröße, aber nur so weit, dass lange Wörter ganz bleiben.
struct TitleText: View {
    let text: String
    @ScaledMetric(relativeTo: .largeTitle) private var size: CGFloat = 36

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text)
            .font(.system(size: min(size, 50), weight: .semibold))
            .tracking(-0.8)
            .foregroundStyle(Smile.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Titel mit einer leisen Zeile darunter.
struct TitleBlock: View {
    let title: String
    var detail: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            TitleText(title)
            if let detail {
                Text(detail).font(.body).foregroundStyle(Smile.mute).fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Zwischentitel, 20 pt halbfett.
struct SubTitle: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        Text(text).font(.title3.weight(.semibold)).foregroundStyle(Smile.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Aussage mit Erklärung darunter.
struct Fact: View {
    let title: String
    let detail: String
    var tone: Color = Smile.ink

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title).font(.body.weight(.semibold)).foregroundStyle(tone)
            Text(detail).font(.subheadline).foregroundStyle(Smile.mute)
        }
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }
}

struct Rule: View {
    var body: some View { Smile.line.frame(height: 1).accessibilityHidden(true) }
}

/// Abschnitt unter einer feinen Linie.
struct PageSection<Content: View>: View {
    let title: String
    let content: Content

    init(_ title: String, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Rule().padding(.bottom, 8)
            SubTitle(title)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Großer Knopf als Pille, 54 hoch.
struct PillStyle: ButtonStyle {
    /// `line`: Umriss in der Farbe der App, für eine Handlung, die heute möglich, aber nicht dran ist. Grau sähe sie abgeschaltet aus.
    enum Kind { case main, soft, line }

    var kind: Kind = .main
    /// Füllt die Höhe der Zeile, damit zwei Knöpfe nebeneinander gleich hoch sind.
    var fillsHeight = false
    @Environment(\.isEnabled) private var isEnabled

    init(_ kind: Kind = .main, fillsHeight: Bool = false) {
        self.kind = kind
        self.fillsHeight = fillsHeight
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .lineLimit(2)
            .minimumScaleFactor(0.6)
            .foregroundStyle(kind == .main ? Smile.onAccent : kind == .line ? Smile.accent : Smile.ink)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 54, maxHeight: fillsHeight ? .infinity : nil)
            .background(ground, in: RoundedRectangle(cornerRadius: 27, style: .continuous))
            .overlay {
                if kind == .line { RoundedRectangle(cornerRadius: 27, style: .continuous).strokeBorder(Smile.accent, lineWidth: 2) }
            }
            .contentShape(RoundedRectangle(cornerRadius: 27, style: .continuous))
            .opacity(isEnabled ? (configuration.isPressed ? 0.8 : 1) : 0.4)
    }

    private var ground: Color {
        switch kind {
        case .main: return Smile.accent
        case .soft: return Smile.soft
        case .line: return Smile.page
        }
    }
}

/// Runder Knopf mit einem Zeichen, 44 groß.
struct RoundButton: View {
    let symbol: String
    let label: String
    /// Knopf oben auf der Seite (Schließen, Kamera wechseln).
    var isBar = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .medium))
                .foregroundStyle(Smile.ink)
                .frame(width: 44, height: 44)
                .roundGround(isBar: isBar)
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

private extension View {
    /// Oben auf der Seite derselbe Grund wie der Zurück-Knopf des Systems (ab iOS 26 Glas), sonst eine ruhige Fläche.
    @ViewBuilder
    func roundGround(isBar: Bool) -> some View {
        if #available(iOS 26, *), isBar {
            glassEffect(.regular.interactive(), in: Circle())
        } else {
            background(Smile.soft, in: Circle())
        }
    }
}

/// Zeichen am Ende einer Zeile, überall gleich groß und gleich grau.
struct RowSymbol: View {
    var name = "chevron.right"

    var body: some View {
        Image(systemName: name)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Smile.mute)
            .dynamicTypeSize(...DynamicTypeSize.xLarge)
            .accessibilityHidden(true)
    }
}

/// Aufklappbare Zeile mit demselben Pfeil wie alle anderen Zeilen; offen zeigt er nach unten.
struct RowDisclosure: DisclosureGroupStyle {
    func makeBody(configuration: Configuration) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Button {
                withAnimation(.easeOut(duration: 0.2)) { configuration.isExpanded.toggle() }
            } label: {
                HStack(spacing: 10) {
                    configuration.label.frame(maxWidth: .infinity, alignment: .leading)
                    RowSymbol().rotationEffect(.degrees(configuration.isExpanded ? 90 : 0))
                }
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityValue(T(configuration.isExpanded ? "a11y.expanded" : "a11y.collapsed"))
            if configuration.isExpanded { configuration.content }
        }
    }
}

/// Kamera-Zeichen und Text im Hauptknopf.
struct CameraLabel: View {
    let text: String

    init(_ text: String) { self.text = text }

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "camera").accessibilityHidden(true)
            Text(text)
        }
    }
}

/// Deckt die Statusleiste ab, damit gerollter Text nicht hinter der Uhr steht.
struct StatusCover: View {
    var body: some View {
        GeometryReader { geo in
            Smile.page
                .frame(height: geo.safeAreaInsets.top)
                .offset(y: -geo.safeAreaInsets.top)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

/// Größte Schrift: Hinter dem Home-Balken steht nie Text, davor läuft Gerolltes weich aus.
struct HomeCover: View {
    var body: some View {
        GeometryReader { geo in
            VStack(spacing: 0) {
                LinearGradient(colors: [Smile.page.opacity(0), Smile.page], startPoint: .top, endPoint: .bottom).frame(height: 14)
                Smile.page.frame(height: geo.safeAreaInsets.bottom)
            }
            .offset(y: geo.size.height - 14)
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}

private struct ScreenHeightKey: EnvironmentKey {
    static let defaultValue: CGFloat = 0
}

extension EnvironmentValues {
    /// Sichtbare Höhe der Seite zwischen Uhr und festem Knopf, Menüleiste oder Home-Balken.
    var screenHeight: CGFloat {
        get { self[ScreenHeightKey.self] }
        set { self[ScreenHeightKey.self] = newValue }
    }
}

/// Misst die sichtbare Höhe für `firstScreen`. Umschließt die rollende Seite.
struct ScreenReader<Content: View>: View {
    let content: Content

    init(@ViewBuilder content: () -> Content) { self.content = content() }

    var body: some View {
        GeometryReader { geo in content.environment(\.screenHeight, geo.size.height) }
    }
}

private struct FirstScreen: ViewModifier {
    @Environment(\.screenHeight) private var height
    let isOn: Bool

    func body(content: Content) -> some View {
        content.frame(minHeight: isOn && height > 0 ? height : nil, alignment: .top)
    }
}

extension View {
    /// Füllt mindestens das erste Bild. Was danach kommt, beginnt beim Rollen und steht nie halb über dem Knopf oder der Leiste.
    func firstScreen(_ isOn: Bool = true) -> some View { modifier(FirstScreen(isOn: isOn)) }
}

/// Seite, die mit einem Foto beginnt. Es steht unter der Statusleiste, damit die Uhr lesbar und das Blatt weiß bleibt.
struct PhotoTopPage<Photo: View, Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    let photo: Photo
    let content: Content

    init(@ViewBuilder photo: () -> Photo, @ViewBuilder content: () -> Content) {
        self.photo = photo()
        self.content = content()
    }

    var body: some View {
        ZStack(alignment: .top) {
            ScreenReader {
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        photo
                        content
                    }
                }
                .scrollBounceBehavior(.basedOnSize)
                .sharpTopEdge()
            }
            StatusCover()
            if typeSize.isAccessibilitySize { HomeCover() }
        }
        .background(Smile.page.ignoresSafeArea())
    }
}

extension View {
    /// Ab iOS 26 macht das System rollende Seiten unter der Uhr unscharf. Auf einem Foto sieht das wie ein Bildfehler aus.
    @ViewBuilder
    func sharpTopEdge() -> some View {
        if #available(iOS 26, *) { scrollEdgeEffectHidden(true, for: .top) } else { self }
    }
}

extension View {
    /// Feste Knöpfe am unteren Rand. Bei Bedienungshilfe-Schriften stehen sie stattdessen in der Seite und rollen mit.
    func bottomActions<Actions: View>(isShown: Bool = true, @ViewBuilder _ actions: () -> Actions) -> some View {
        safeAreaInset(edge: .bottom, spacing: 0) {
            if isShown {
                actions()
                    .padding(.horizontal, Smile.margin)
                    .padding(.top, 10)
                    .padding(.bottom, 12)
                    .frame(maxWidth: .infinity)
                    .background(Smile.page)
                    // Was darunter weiterrollt, läuft weich aus statt mitten in der Zeile zu enden.
                    .overlay(alignment: .top) {
                        LinearGradient(colors: [Smile.page.opacity(0), Smile.page], startPoint: .top, endPoint: .bottom)
                            .frame(height: 16)
                            .offset(y: -16)
                            .allowsHitTesting(false)
                    }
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
