import SwiftUI
import PhotoCore

/// Grundstil „Bauchlinie“ (Meisterentwurf 25.12.2026): Weiß, SF Pro, tintenfarbene Knöpfe und Verweise.
/// Malve gehört allein dem Bauch (`BellyLine`). Alle Farben, Schriften und Formen der App-eigenen Bildschirme kommen nur von hier.
enum Pass {
    static let ink = Color.dynamic(light: 0x111827, dark: 0xF3F4F6)
    static let mute = Color.dynamic(light: 0x5F6673, dark: 0x9CA3AF)
    static let rule = Color.dynamic(light: 0xE6E8EC, dark: 0x2A2B31)
    /// Der Bauch: hell und dunkel gleich, darauf weiße Schrift (5,6:1).
    static let belly = Color(hex: 0xB23A7A)
    /// Die Linie der Woche 40 neben dem Bauch.
    static let bellyOutline = Color.dynamic(light: 0xE3BBD1, dark: 0x6B3552)
    /// Neue Gestaltung (`LookVariant.bold`): Woche 40 und das Zeitfenster der nächsten Untersuchung.
    static let weekOutline = Color.dynamic(light: 0xB23A7A, dark: 0xD46BA3)
    static let windowNext = Color.dynamic(light: 0xE07FB3, dark: 0xE59CC4)
    /// Knöpfe, Schalter und Auswahl, mit `onButton` als Schrift darauf.
    static let button = Color.dynamic(light: 0x111827, dark: 0xF3F4F6)
    static let onButton = Color.dynamic(light: 0xFFFFFF, dark: 0x111827)
    /// Schalter: im Dunkeln grau, damit der weiße Knopf darauf sichtbar bleibt.
    static let toggle = Color.dynamic(light: 0x111827, dark: 0x8A909C)
    /// Ruhige Fläche für Suchfeld und runde Tasten.
    static let field = Color.dynamic(light: 0xF6F8FB, dark: 0x1C1D23)
    /// Neue Gestaltung: „Passt, wenn …“. Etwas ist noch selbst zu prüfen, also weder Grün noch eine Warnfarbe.
    static let check = Color.dynamic(light: 0x1F5FA8, dark: 0x8DBDF5)
    static let checkSymbol = "eye.circle.fill"
    static let background = Color.dynamic(light: 0xFFFFFF, dark: 0x0B0B0F)
    /// Schrift und Zeichen auf weißen Schildern und Tasten über einem Foto, hell und dunkel gleich.
    static let onWhite = Color(hex: 0x111827)

    /// Rand links und rechts.
    static let side: CGFloat = 20
    /// Höhe der Titelleiste: Auf den Bauch-Seiten steht der Titel in derselben Zeile wie der Zurück-Pfeil.
    static let bar: CGFloat = 44

    // MARK: Schriften: SF Pro, Titel halbfett, große Zahlen leicht; wachsen mit der Systemschrift
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        // Große Titel wachsen höchstens bis 40, sonst bricht „Schwangerschaft“ in der größten Schrift mitten im Wort um.
        .system(size: size >= 24 ? min(scaled(size, style), max(size, 40)) : scaled(size, style), weight: .semibold)
    }
    static func number(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        .system(size: min(scaled(size, style), max(size, 96)), weight: .light)
    }
    static func body(_ size: CGFloat = 16, bold: Bool = false, relativeTo style: Font.TextStyle = .body) -> Font {
        .system(size: scaled(size, style), weight: bold ? .semibold : .regular)
    }
    /// Schrift für enge Stellen: wächst nur bis zu dieser Stufe. `.dynamicTypeSize` allein begrenzt hier nichts,
    /// weil die Größen aus `UIFontMetrics` kommen und nicht aus der Umgebung der Ansicht.
    static func capped(_ size: CGFloat, bold: Bool = false, relativeTo style: Font.TextStyle = .body, upTo cap: UIContentSizeCategory) -> Font {
        let traits = UITraitCollection(preferredContentSizeCategory: cap)
        let limit: CGFloat = UIFontMetrics(forTextStyle: style.uiStyle).scaledValue(for: size, compatibleWith: traits)
        return .system(size: min(scaled(size, style), limit), weight: bold ? .semibold : .regular)
    }
    static var caption: Font { .system(size: scaled(13, .footnote), weight: .regular) }

    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style.uiStyle).scaledValue(for: size)
    }

    static let corner: CGFloat = 20
}

extension Font.TextStyle {
    var uiStyle: UIFont.TextStyle {
        switch self {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .subheadline: return .subheadline
        case .callout: return .callout
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }
}

extension Color {
    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        Color(UIColor { trait in
            let hex = trait.userInterfaceStyle == .dark ? dark : light
            return UIColor(
                red: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        })
    }
}

/// Kleine graue Beschriftung über einem Inhalt.
struct PassCaption: View {
    let text: String
    init(_ text: String) { self.text = text }
    var body: some View {
        Text(text)
            .font(Pass.caption)
            .foregroundStyle(Pass.mute)
    }
}

/// Haarlinie.
struct PassRule: View {
    var body: some View {
        Rectangle().fill(Pass.rule).frame(height: 1)
    }
}

/// Der eine gefüllte Knopf je Seite: tintenfarbene Pille.
struct PassButtonStyle: ButtonStyle {
    var height: CGFloat = 56
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            // Größer bräche schon ein kurzer Knopf in drei Zeilen um.
            .font(Pass.capped(17, bold: true, relativeTo: .headline, upTo: .accessibilityMedium))
            .multilineTextAlignment(.center)
            // Gesperrt: graue Fläche mit gut lesbarer Schrift.
            .foregroundStyle(isEnabled ? Pass.onButton : Pass.mute)
            .padding(.horizontal, 18).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(isEnabled ? Pass.button.opacity(configuration.isPressed ? 0.8 : 1) : Pass.rule, in: PassPill())
            .contentShape(Rectangle())
    }
}

/// Zweiter Knopf: nur Rand, sonst 48 pt hoch.
struct PassOutlineStyle: ButtonStyle {
    var isQuiet = false
    var height: CGFloat = 48

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Pass.capped(16, bold: true, upTo: .accessibilityLarge))
            .multilineTextAlignment(.center)
            .foregroundStyle(Pass.ink)
            .padding(.horizontal, 14).padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: height)
            .background { PassPill().stroke(isQuiet ? Pass.rule : Pass.ink, lineWidth: 1.5).padding(0.75) }
            .opacity(configuration.isPressed ? 0.6 : 1)
            .contentShape(Rectangle())
    }
}

/// Pille, die bei mehreren Zeilen (große Schrift) nicht zum Halbkreis wird.
struct PassPill: Shape {
    func path(in rect: CGRect) -> Path {
        RoundedRectangle(cornerRadius: min(rect.height / 2, 34), style: .continuous).path(in: rect)
    }
}

/// Verweis als Text, mindestens 44 pt hoch.
struct PassLinkStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Pass.body(16, bold: true))
            .foregroundStyle(Pass.ink.opacity(configuration.isPressed ? 0.6 : 1))
            .frame(minHeight: 44)
            .contentShape(Rectangle())
    }
}

/// Neue Gestaltung des Ergebnisses: ein Weg weiter als ruhige Zeile mit feiner Linie und Pfeil, nicht fett. Sonst wie bisher (`PassLinkStyle`).
struct ResultLinkStyle: ButtonStyle {
    let isRow: Bool
    var symbol = "chevron.right"
    var isBold = false

    func makeBody(configuration: Configuration) -> some View {
        if isRow {
            VStack(spacing: 0) {
                PassRule()
                HStack(spacing: 12) {
                    configuration.label.font(Pass.body(16, bold: isBold)).multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    Image(systemName: symbol).font(.system(size: 13, weight: .semibold)).foregroundStyle(Pass.mute)
                        .accessibilityHidden(true)
                }
                .padding(.vertical, 6)
                .frame(minHeight: 48)
            }
            .foregroundStyle(Pass.ink)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
        } else {
            PassLinkStyle().makeBody(configuration: configuration)
        }
    }
}

/// Runde Taste oben rechts (Schließen, Teilen, Mehr).
struct PassRound: View {
    let symbol: String
    /// Auf einem Foto: immer weiß mit dunklem Zeichen, auch im Dunkelmodus.
    var isOnPhoto = false

    var body: some View {
        Image(systemName: symbol)
            .font(.system(size: 17, weight: .semibold))
            .foregroundStyle(isOnPhoto ? Pass.onWhite : Pass.ink)
            .frame(width: 44, height: 44)
            .background {
                // Der Schatten hält die weiße Taste sichtbar, wenn beim Rollen die weiße Fläche darunter liegt.
                Circle().fill(isOnPhoto ? Color.white : Pass.field)
                    .shadow(color: Color.black.opacity(isOnPhoto ? 0.16 : 0), radius: 5, y: 1)
            }
            .contentShape(Circle())
    }
}

/// Zeile einer Liste: Titel, Stand rechts, Pfeil. Ein Symbol nur dort, wo es beim Finden hilft.
struct PassRow: View {
    var symbol: String?
    let title: String
    var detail: String = ""
    var value: String = ""
    var isBold = false
    var minHeight: CGFloat = 56
    var locked = false

    var body: some View {
        HStack(spacing: 14) {
            if let symbol {
                Image(systemName: symbol)
                    .font(.system(size: 20, weight: .regular))
                    .foregroundStyle(Pass.ink)
                    .frame(width: 28)
                    .accessibilityHidden(true)
            }
            ViewThatFits(in: .horizontal) {
                HStack(spacing: 8) {
                    names.lineLimit(1)
                    Spacer(minLength: 8)
                    status.lineLimit(1)
                }
                VStack(alignment: .leading, spacing: 2) {
                    names
                    if !value.isEmpty { status }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            Image(systemName: locked ? "lock" : "chevron.right")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Pass.mute)
                .accessibilityHidden(true)
        }
        .padding(.vertical, 6)
        .frame(minHeight: minHeight)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
    }

    private var names: some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(title).font(Pass.body(17, bold: isBold)).foregroundStyle(Pass.ink)
            if !detail.isEmpty { Text(detail).font(Pass.body(14, relativeTo: .footnote)).foregroundStyle(Pass.mute) }
        }
    }

    private var status: some View { Text(value).font(Pass.body(17)).foregroundStyle(Pass.mute).monospacedDigit() }
}

/// Zeilen untereinander, dazwischen Haarlinien; kein Kasten.
struct PassGroup<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(alignment: .leading, spacing: 0) { content }
            .frame(maxWidth: .infinity, alignment: .leading)
    }
}

extension View {
    /// Einheitlicher Grund für alle Listen und Seiten der App, auch hinter der Titelleiste.
    func passBackground() -> some View {
        scrollContentBackground(.hidden)
            .background(Pass.background.ignoresSafeArea())
            .toolbarBackground(Pass.background, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
    }

    /// Leiste ohne Titel über dem Bauch: Der Titel steht groß auf der Seite. Erst beim Rollen bekommt sie einen Grund.
    func plainBar() -> some View {
        modifier(PlainBar())
    }

    /// Taste rechts in der Titelleiste, gleich gebaut wie der Zurück-Knopf: ohne das Glas des Systems mit Rand und Schatten.
    @ViewBuilder
    func barItem<Item: View>(@ViewBuilder _ item: () -> Item) -> some View {
        let content = item()
        if #available(iOS 26, *) {
            toolbar { ToolbarItem(placement: .topBarTrailing) { content }.sharedBackgroundVisibility(.hidden) }
        } else {
            toolbar { ToolbarItem(placement: .topBarTrailing) { content } }
        }
    }

    /// Für Seiten ohne Titelleiste: Beim Rollen läuft nichts unter Uhr und Akku durch.
    func coversStatusBar() -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(Pass.background, ignoresSafeAreaEdges: .top) }
    }

    /// Seiten, deren Bild bis unter die Uhr reicht: Der weiche Rand des Systems würde Titel und Bauch oben verwischen.
    /// Er erscheint erst, wenn gerollt wird und wirklich Text unter Uhr und Leiste liegt.
    func clearTop() -> some View { modifier(ClearTop()) }
}

/// Eigener Zurück-Knopf mit fester heller Fläche wie Schließen und Teilen: Das Glas des Systems färbt sich über dem Bauch rosa.
private struct PlainBar: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        let page = content
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarBackButtonHidden(true)
            .toolbar { ToolbarItem(placement: .principal) { Text(verbatim: " ").accessibilityHidden(true) } }
            .background { SwipeBack().frame(width: 0, height: 0).accessibilityHidden(true) }
        if #available(iOS 26, *) {
            page.toolbar { ToolbarItem(placement: .topBarLeading) { back }.sharedBackgroundVisibility(.hidden) }
        } else {
            page.toolbar { ToolbarItem(placement: .topBarLeading) { back } }
        }
    }

    private var back: some View {
        Button { dismiss() } label: { PassRound(symbol: "chevron.left") }
            .buttonStyle(.plain)
            .accessibilityLabel(coreText("common.back"))
    }
}

/// Ohne den Zurück-Knopf des Systems schaltet iOS auch das Wischen vom linken Rand ab; das hier hält es an.
private struct SwipeBack: UIViewControllerRepresentable {
    func makeUIViewController(context: Context) -> Host { Host() }
    func updateUIViewController(_ controller: Host, context: Context) {}

    final class Host: UIViewController, UIGestureRecognizerDelegate {
        private weak var stack: UINavigationController?
        private weak var before: UIGestureRecognizerDelegate?

        override func viewWillAppear(_ animated: Bool) {
            super.viewWillAppear(animated)
            guard let stack = navigationController, let swipe = stack.interactivePopGestureRecognizer, swipe.delegate !== self else { return }
            self.stack = stack
            // Liegen zwei solche Seiten übereinander, immer den Zuständigen des Systems merken. Sonst bliebe nach dem Zurückgehen keiner
            // übrig, und ein Wischen vom Rand der ersten Seite könnte die Navigation einfrieren.
            before = (swipe.delegate as? Host)?.before ?? swipe.delegate
            swipe.delegate = self
        }

        override func viewDidDisappear(_ animated: Bool) {
            super.viewDidDisappear(animated)
            guard let swipe = stack?.interactivePopGestureRecognizer, swipe.delegate === self else { return }
            swipe.delegate = before
        }

        func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
            guard let stack else { return false }
            return stack.viewControllers.count > 1 && stack.transitionCoordinator == nil
        }

        /// Rollen und Ziehen an der Bauchlinie warten, bis feststeht, dass nicht vom Rand gewischt wird.
        func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldBeRequiredToFailBy other: UIGestureRecognizer) -> Bool {
            other is UIPanGestureRecognizer
        }
    }
}

private struct ClearTop: ViewModifier {
    @State private var isAtTop = true

    func body(content: Content) -> some View {
        page(content).overlay(alignment: .top) {
            let clock: CGFloat = Self.plainClock
            if clock > 0 {
                Pass.background.frame(height: clock).allowsHitTesting(false).accessibilityHidden(true)
            }
        }
    }

    /// Höhe der Statusleiste auf iPhones ohne Aussparung. Dort steht links der Netzname, auf dem Bauch wäre er halb verschwunden.
    /// 0 auf allen anderen: Da liegt die Uhr neben dem Bauch.
    @MainActor private static var plainClock: CGFloat {
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let height: CGFloat = scene?.statusBarManager?.statusBarFrame.height ?? 0
        return height < 30 ? height : 0
    }

    @ViewBuilder
    private func page(_ content: Content) -> some View {
        if #available(iOS 26, *) {
            content
                .onScrollGeometryChange(for: Bool.self) { $0.contentOffset.y + $0.contentInsets.top < 8 } action: { _, top in isAtTop = top }
                .scrollEdgeEffectHidden(isAtTop, for: .top)
        } else {
            content
        }
    }
}

// MARK: Seiten auf kleinen iPhones

/// Stapelt Blöcke untereinander. Was im ersten Ausschnitt nicht mehr ganz Platz hat, beginnt erst darunter: Keine Zeile steht halb
/// abgeschnitten über einem festen Knopf. Passt alles, ist es ein gewöhnlicher Stapel.
struct WholeBlocks: Layout {
    /// Höhe des sichtbaren Ausschnitts.
    let viewport: CGFloat
    /// Wo ein verschobener Block beginnt, falls der Bildschirm noch tiefer reicht (Streifen am Home-Balken).
    var next: CGFloat = 0

    /// Obere Kanten der Blöcke und die ganze Höhe.
    static func tops(_ heights: [CGFloat], viewport: CGFloat, next: CGFloat = 0) -> (tops: [CGFloat], total: CGFloat) {
        var tops: [CGFloat] = []
        var y: CGFloat = 0
        let start: CGFloat = max(viewport, next)
        for height in heights {
            // Ein Block, der höher ist als der ganze Ausschnitt, ließe sich nirgends ganz zeigen.
            let isCut = y > 0 && y < start && y + height > viewport + 0.5
            if isCut && height <= viewport { y = start }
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
        return CGSize(width: width, height: Self.tops(heights(subviews, width: width), viewport: viewport, next: next).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let tops = Self.tops(heights(subviews, width: bounds.width), viewport: viewport, next: next).tops
        for (index, subview) in subviews.enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + tops[index]), anchor: .topLeading,
                          proposal: ProposedViewSize(width: bounds.width, height: nil))
        }
    }
}

/// Gehört zum ersten Blick: Für diese Blöcke macht das Foto darüber Platz.
private struct FirstLook: LayoutValueKey {
    static let defaultValue = false
}

extension View {
    func firstLook(_ isFirst: Bool = true) -> some View { layoutValue(key: FirstLook.self, value: isFirst) }
}

/// Wie `WholeBlocks`, mit einem Foto als erstem Kind: Es ist so hoch, wie die Blöcke des ersten Blicks (`firstLook()`) Platz lassen,
/// und reicht um `overlap` unter den ersten Block, dessen runde Ecken es überlappen.
struct PhotoBlocks: Layout {
    /// Sichtbare Höhe des Fotos bis zur Kante des ersten Blocks.
    let photo: ClosedRange<CGFloat>
    let overlap: CGFloat
    let viewport: CGFloat
    var next: CGFloat = 0

    /// - Parameter lead: So viele Blöcke vom Anfang an gehören zum ersten Blick. Passen selbst beim kleinsten Foto nicht alle,
    ///   zählen die, die passen; der Rest beginnt darunter.
    static func plan(_ heights: [CGFloat], lead: Int, photo: ClosedRange<CGFloat>, viewport: CGFloat, next: CGFloat = 0)
        -> (photo: CGFloat, tops: [CGFloat], total: CGFloat) {
        var height: CGFloat = photo.upperBound
        if viewport.isFinite {
            var used: CGFloat = 0
            var fitting: CGFloat = 0
            for block in heights.prefix(lead) {
                used += block
                if used + photo.lowerBound > viewport + 0.5 { break }
                fitting = used
            }
            let room: CGFloat = fitting > 0 ? (viewport - fitting).rounded(.down) : photo.lowerBound
            height = min(max(room, photo.lowerBound), photo.upperBound)
        }
        let all = WholeBlocks.tops([height] + heights, viewport: viewport, next: next)
        return (height, Array(all.tops.dropFirst()), all.total)
    }

    private func arranged(_ subviews: Subviews, width: CGFloat?) -> (photo: CGFloat, tops: [CGFloat], total: CGFloat) {
        let blocks = subviews.dropFirst()
        let heights: [CGFloat] = blocks.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)).height }
        let lead: Int = blocks.prefix(while: { $0[FirstLook.self] }).count
        return Self.plan(heights, lead: lead, photo: photo, viewport: viewport, next: next)
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let ideal: CGFloat = subviews.map { $0.sizeThatFits(.unspecified).width }.max() ?? 0
        let width: CGFloat = proposal.width ?? ideal
        return CGSize(width: width, height: arranged(subviews, width: width).total)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        guard let top = subviews.first else { return }
        let plan = arranged(subviews, width: bounds.width)
        let under: CGFloat = plan.photo > 0 ? overlap : 0
        top.place(at: CGPoint(x: bounds.minX, y: bounds.minY), anchor: .topLeading,
                  proposal: ProposedViewSize(width: bounds.width, height: plan.photo + under))
        for (index, subview) in subviews.dropFirst().enumerated() {
            subview.place(at: CGPoint(x: bounds.minX, y: bounds.minY + plan.tops[index]), anchor: .topLeading,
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
