import SwiftUI
import UIKit
import PhotoCore

/// Grundstil von Valtago: Die Karte liegt frei auf Weiß und ist das einzig Bunte. Systemschrift, große Zahlen sehr leicht,
/// fast schwarze Knöpfe, ein Blau nur für Gemessenes: Randmaß, Lage des Marktpreises und Verlaufslinie. Keine Kästen, keine bunten Farbverläufe.
/// Alle Farben, Schriften und Maße stehen nur hier und in `AppRecipe.theme`.
enum KWStyle {
    // MARK: Farben (hell / dunkel)

    /// Bildschirmgrund.
    static let bg = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Zeile auf Fläche, Umschalter, leere Tasche, zweiter Knopf.
    static let soft = dynamic(0xF5F6F9, 0x17181D)
    /// Gewählter Teil eines Umschalters.
    static let lift = dynamic(0xFFFFFF, 0x2B2D36)
    /// Schrift und Hauptknöpfe.
    static let fg = dynamic(0x111317, 0xF3F4F7)
    /// Schrift auf `fg`.
    static let onFg = dynamic(0xFFFFFF, 0x111317)
    /// Nebentext: Quelle, Abrufzeit, Kleinschrift.
    static let mute = dynamic(0x5F6673, 0xA0A6B2)
    /// Nebentext auf dunklem farbigem Grund (`kwOnColor`): heller als `mute`, dort mindestens 7:1.
    static let muteOnColor = Color(uiColor: uiColor(muteOnColorHex))
    static let muteOnColorHex: UInt32 = 0xD9DCE3
    static func quiet(_ isOnColor: Bool) -> Color { isOnColor ? muteOnColor : mute }
    /// Trennlinien.
    static let line = dynamic(0xE9EAEE, 0x26282F)
    /// Linie einer Skala und die gepunktete Höhe des Anfangs.
    static let scale = dynamic(0xC9CDD6, 0x4A4E59)
    /// Akzent, nur für Gemessenes: Randmaß, Lage des Marktpreises, Verlaufslinie.
    static let ac = dynamic(0x4F5BFF, 0x8F98FF)
    /// Schrift auf `ac`.
    static let onAc = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Getönter Kartenrand beim Messen, auf jedem Foto gleich.
    static let margin = Color(uiColor: uiColor(0x7C86FF)).opacity(0.62)
    /// Treppe der Wertseite: ihr heller Körper und der gestrichelte Umriss der Stufen, die noch kommen.
    static let stairFloor = dynamic(0xE4E7FF, 0x23264A)
    static let outline = dynamic(0x7D88A0, 0x7F879B)
    /// Zuwachs (nur die Zahl); Verluste bleiben grau.
    static let gain = dynamic(0x0B7A3B, 0x45CF86)
    /// Löschen.
    static let red = dynamic(0xC8303A, 0xFF7A80)
    /// Gesperrter Knopf: deutlich blasser, die Schrift bleibt lesbar.
    static let off = dynamic(0xE3E5EB, 0x2B2D36)
    static let onOff = dynamic(0x4A5160, 0xB4BAC4)
    /// Weicher Schatten unter der Hauptkarte.
    static let shade = dynamic(0x111328, 0x000000)

    // MARK: Maße

    static let side: CGFloat = 20
    static let radius: CGFloat = 20
    static let hairline: CGFloat = 1

    // MARK: Schriften (Systemschrift SF Pro)

    /// Titel: halbfett.
    static func head(_ size: CGFloat, relativeTo style: Font.TextStyle = .title) -> Font {
        .system(size: scaled(size, style), weight: .semibold)
    }

    /// Große, sehr leichte Zahl. Sie ist schon groß und wächst darum nur um höchstens 27 % (52 → 66).
    static func number(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle) -> Font {
        Font.system(size: min(scaled(size, style), size * 1.27), weight: .light).monospacedDigit()
    }

    /// Messwerte und Noten.
    static func figure(_ size: CGFloat, relativeTo style: Font.TextStyle) -> Font {
        Font.system(size: scaled(size, style), weight: .regular).monospacedDigit()
    }

    /// Preise in Listen und Zeilen.
    static func price(_ size: CGFloat, relativeTo style: Font.TextStyle = .subheadline) -> Font {
        Font.system(size: scaled(size, style), weight: .medium).monospacedDigit()
    }

    static func body(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        .system(size: scaled(size, style), weight: weight)
    }

    /// Text, der bis zur größten Stufe mitwächst (17 → 53). Ist ein Wort darin breiter als `width`, wird nur so weit verkleinert,
    /// dass es in eine Zeile passt: Kein Wort bricht in der Mitte um.
    static func body(_ size: CGFloat, weight: Font.Weight = .regular, relativeTo style: Font.TextStyle = .body, fitting text: String,
                     width: CGFloat = narrowest) -> Font {
        .system(size: fitted(text, size: scaled(size, style, upTo: fullTraits), width: width), weight: weight)
    }

    /// Textbreite des schmalsten iPhones (375 ohne die Seitenränder).
    static let narrowest: CGFloat = 335

    static func fitted(_ text: String, size: CGFloat, width: CGFloat) -> CGFloat {
        guard size > 24, width > 0 else { return size }
        let font = UIFont.systemFont(ofSize: size, weight: .semibold)
        // Geschützte Leerzeichen halten zusammen, was in einer Zeile stehen soll („1. Januar 2027“).
        let words = text.split { $0 == " " || $0 == "\n" || $0 == "-" }
        let widest = words.map { (String($0) as NSString).size(withAttributes: [.font: font]).width }.max() ?? 0
        return widest > width ? max(size * width / widest * 0.98, 20) : size
    }

    /// Größte Schrift der App: die größte Stufe des iPhones.
    static let largestText: DynamicTypeSize = .accessibility5
    private static let fullTraits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraExtraExtraLarge)
    /// Titel, Knöpfe und Texte ohne `fitting` wachsen bis Stufe 3 (17 → 40). Darüber brächen lange Wörter mitten im Wort.
    private static let plainTraits = UITraitCollection(preferredContentSizeCategory: .accessibilityExtraLarge)

    /// Wächst mit der eingestellten Schriftgröße (wie `relativeTo` bei eigenen Schriften), höchstens bis Stufe 3.
    static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat { scaled(size, style, upTo: plainTraits) }

    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle, upTo largest: UITraitCollection) -> CGFloat {
        let metrics = UIFontMetrics(forTextStyle: uiTextStyle(style))
        return min(metrics.scaledValue(for: size), metrics.scaledValue(for: size, compatibleWith: largest))
    }

    static func uiTextStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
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

    // MARK: Hilfen

    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            uiColor(traits.userInterfaceStyle == .dark ? dark : light)
        })
    }

    static func uiColor(_ hex: UInt32) -> UIColor {
        UIColor(
            red: CGFloat((hex >> 16) & 0xFF) / 255,
            green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255,
            alpha: 1
        )
    }

    /// Sprach-Kürzel für das Etikett („Deutsch“ → „DE“). Leer, wenn keine Sprache bekannt ist.
    static func languageCode(_ language: String) -> String {
        let text = language.trimmingCharacters(in: .whitespaces).lowercased()
        guard !text.isEmpty else { return "" }
        let table: [(String, String)] = [
            ("deutsch", "DE"), ("german", "DE"), ("allemand", "DE"), ("alemán", "DE"), ("tedesco", "DE"), ("niemiecki", "DE"),
            ("englisch", "EN"), ("english", "EN"), ("anglais", "EN"), ("inglés", "EN"), ("inglese", "EN"), ("inglês", "EN"), ("angielski", "EN"),
            ("franz", "FR"), ("french", "FR"), ("fran", "FR"),
            ("japan", "JP"), ("japon", "JP"), ("giappon", "JP"), ("japo", "JP"),
            ("ital", "IT"), ("spani", "ES"), ("spanish", "ES"), ("espa", "ES"), ("portu", "PT"),
            ("nieder", "NL"), ("nederl", "NL"), ("dutch", "NL"), ("neerl", "NL"), ("pol", "PL"),
            ("korea", "KO"), ("corea", "KO"), ("chin", "ZH"), ("cinese", "ZH")
        ]
        if let hit = table.first(where: { text.hasPrefix($0.0) || text.contains($0.0) }) { return hit.1 }
        if text.count == 2 { return text.uppercased() }
        return String(text.prefix(2)).uppercased()
    }
}

// MARK: - Grund, Etikett, Abschnittstitel

extension View {
    /// Bildschirmgrund. `isRolled`: Inhalt liegt schon unter der Kopfleiste (`kwRolled`); dann schließt sie mit etwas Abstand und
    /// einer feinen Linie ab, damit unter den runden Knöpfen keine halben Buchstaben hervorschauen. `isOpen`: Der Inhalt beginnt schon
    /// zwischen den Knöpfen der Kopfleiste; dann deckt sie erst beim Rollen.
    func kwScreen(isRolled: Bool = false, isOpen: Bool = false) -> some View {
        background(KWStyle.bg.ignoresSafeArea())
            .overlay(alignment: .top) {
                // Beim Rollen verschwindet der Inhalt unter Uhr und Kopfleiste, statt durch sie hindurchzuscheinen.
                Color.clear.frame(height: isRolled ? 8 : 1)
                    .background(KWStyle.bg, ignoresSafeAreaEdges: .top)
                    .overlay(alignment: .bottom) { if isRolled { KWHairline() } }
                    .opacity(isOpen && !isRolled ? 0 : 1)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
            .toolbarBackground(KWStyle.bg, for: .navigationBar)
            // Auch auf Unterseiten: Dort käme beim Wechsel sonst kurz die leere Menüleiste von iOS hervor.
            .toolbar(.hidden, for: .tabBar)
    }

    /// Am Inhalt eines `ScrollView`: merkt sich, ob er schon unter die Kopfleiste gerollt ist. Der `ScrollView` selbst braucht `kwRollSpace`.
    func kwRolled(_ isRolled: Binding<Bool>) -> some View {
        background {
            GeometryReader { proxy in
                Color.clear.onChange(of: proxy.frame(in: .named("kwRoll")).minY < -2, initial: true) { _, new in isRolled.wrappedValue = new }
            }
        }
    }

    func kwRollSpace() -> some View { coordinateSpace(.named("kwRoll")) }

    /// Über der Menüleiste blendet der Inhalt weich aus, statt mitten in einer Zeile abzureißen.
    /// `largeOnly`: für Seiten, die bei normaler Schrift ohne Rollen passen.
    func kwFade(largeOnly: Bool = false, ground: Color = KWStyle.bg) -> some View { modifier(KWFade(largeOnly: largeOnly, ground: ground)) }

    /// Das Bild steht zwischen den Knöpfen der Kopfleiste: iOS 26 soll es dort nicht weichzeichnen.
    @ViewBuilder
    func kwClearTop(_ isClear: Bool) -> some View {
        if #available(iOS 26.0, *) { scrollEdgeEffectHidden(isClear, for: .top) } else { self }
    }

    /// Ruhige Fläche für Texte zum Kopieren.
    func kwSurface(_ radius: CGFloat = 18) -> some View {
        background(KWStyle.soft, in: RoundedRectangle(cornerRadius: radius, style: .continuous))
    }

    /// Weicher Schatten der Hauptkarte. Er fällt nach unten und reicht kaum über die Karte hinaus, damit die Kopfleiste ihn nicht abschneidet.
    func kwShade(_ strength: Double = 1) -> some View {
        shadow(color: KWStyle.shade.opacity(0.3 * strength), radius: 17 * strength, y: 20 * strength)
    }

    /// Auswahl: schwarzer Rahmen um die ganze Zeile.
    func kwPicked(_ isOn: Bool, radius: CGFloat = KWStyle.radius) -> some View {
        overlay {
            if isOn {
                RoundedRectangle(cornerRadius: radius, style: .continuous)
                    .strokeBorder(KWStyle.fg, lineWidth: 2)
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }

    /// Fester Knopf am unteren Rand: Grund deckend, oben eine feine Linie. Bei großer Schrift rollt der Knopf
    /// stattdessen mit (`KWPage`).
    func kwBottomBar() -> some View {
        padding(.horizontal, KWStyle.side)
            .padding(.top, 12)
            .padding(.bottom, 4)
            .frame(maxWidth: .infinity)
            .background(KWStyle.bg.ignoresSafeArea(edges: .bottom))
            .overlay(alignment: .top) { KWHairline() }
    }
}

private struct KWFade: ViewModifier {
    @Environment(\.dynamicTypeSize) private var typeSize
    let largeOnly: Bool
    let ground: Color

    func body(content: Content) -> some View {
        let isLarge = typeSize.isAccessibilitySize
        let isShown = isLarge || !largeOnly
        content
            // Am Ende der Seite steht die letzte Zeile über dem Verlauf.
            .contentMargins(.bottom, isLarge ? 44 : (isShown ? 4 : 0), for: .scrollContent)
            .overlay(alignment: .bottom) {
                LinearGradient(colors: [ground.opacity(0), ground], startPoint: .top, endPoint: .bottom)
                    .frame(height: isLarge ? 64 : (isShown ? 24 : 0))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
    }
}

/// Was eine Seite ihrem Inhalt mitgibt: die sichtbare Höhe und den Weg zu einer Stelle weiter unten.
struct KWPageSpace {
    /// Sichtbare Höhe zwischen Kopfleiste und festem Knopf; 0 = unbekannt.
    var height: CGFloat = 0
    var reader: ScrollViewProxy?
    /// Breite der Seite und Höhe von Uhr und Kopfleiste darüber; nur bei `RoomPage` bekannt, sonst 0.
    var width: CGFloat = 0
    var inset: CGFloat = 0

    /// Die Tastatur verkleinert die Seite stark; dann bleibt die Höhe, sonst sprängen die Bilder beim Tippen.
    static func settled(old: CGFloat, new: CGFloat) -> CGFloat {
        old - new > 160 ? old : new
    }
}

private struct KWPageSpaceKey: EnvironmentKey {
    static var defaultValue: KWPageSpace { KWPageSpace() }
}

extension EnvironmentValues {
    var kwPage: KWPageSpace {
        get { self[KWPageSpaceKey.self] }
        set { self[KWPageSpaceKey.self] = newValue }
    }
}

/// Rollende Seite mit einem festen Knopf unten. Bei großer Schrift steht der Knopf am Ende des Inhalts und rollt mit,
/// damit er nicht den halben Bildschirm verdeckt.
struct KWPage<Content: View, Dock: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var settledHeight: CGFloat = 0
    /// Nur solange getippt wird, bleibt die alte Höhe: Beim Öffnen meldet eine Seite kurz eine viel zu große.
    @State private var isTyping = false
    @State private var isRolled = false
    var top: CGFloat = 8
    /// Der feste Teil ist klein und bleibt auch in sehr großer Schrift unten stehen, deckend und mit einer feinen Linie.
    var pinsAlways = false
    /// So weit beginnt der Inhalt schon in der Höhe der Kopfleiste (Karte zwischen den runden Knöpfen). Nicht in großer Schrift.
    var lift: CGFloat = 0
    @ViewBuilder var content: Content
    @ViewBuilder var dock: Dock

    var body: some View {
        let rolls = typeSize.isAccessibilitySize && !pinsAlways
        let top = typeSize.isAccessibilitySize ? self.top : self.top - lift
        GeometryReader { proxy in
            let height = KWPageSpace.settled(old: isTyping ? settledHeight : 0, new: proxy.size.height)
            ScrollViewReader { reader in
                ScrollView {
                    VStack(alignment: .leading, spacing: 0) {
                        content
                        if rolls { dock.padding(.top, 28) }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .foregroundStyle(KWStyle.fg)
                    .environment(\.kwPage, KWPageSpace(height: max(height - top, 0), reader: reader))
                    .padding(.horizontal, KWStyle.side)
                    .padding(.top, top)
                    .padding(.bottom, typeSize.isAccessibilitySize && pinsAlways ? 24 : KWFirstScreenLayout.pageEnd)
                    .kwRolled($isRolled)
                }
                .kwRollSpace()
                .kwClearTop(lift > 0 && !isRolled)
                .defaultScrollAnchor(ScreenshotSupport.showsEnd ? .bottom : nil)
                .scrollDismissesKeyboard(.interactively)
            }
            .onChange(of: proxy.size.height, initial: true) { _, new in
                settledHeight = KWPageSpace.settled(old: isTyping ? settledHeight : 0, new: new)
            }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardWillShowNotification)) { _ in isTyping = true }
            .onReceive(NotificationCenter.default.publisher(for: UIResponder.keyboardDidHideNotification)) { _ in isTyping = false }
        }
        .safeAreaInset(edge: .bottom, spacing: 0) {
            if !rolls {
                dock.kwBottomBar()
            }
        }
        .kwScreen(isRolled: isRolled, isOpen: lift > 0)
    }
}

/// Erstes Bild einer Seite: Es füllt genau die Höhe über dem festen Knopf, darum ist dort nie eine Zeile durchgeschnitten.
/// Passt der Text nicht (kleines iPhone, lange Sprache), wird das Bild kleiner. In sehr großer Schrift rollt alles frei.
struct KWFirstScreen<Content: View>: View {
    @Environment(\.kwPage) private var page
    @Environment(\.dynamicTypeSize) private var typeSize
    /// Bildgrößen zum Probieren, die größte zuerst.
    let sizes: [CGFloat]
    /// Kennung der Stelle, an der es weitergeht; `nil` = hier endet die Seite.
    var next: String?
    /// Freier Raum am unteren Rand, wenn die Seite hier endet.
    var end: CGFloat = KWFirstScreenLayout.pageEnd
    @ViewBuilder let content: (CGFloat) -> Content

    var body: some View {
        if typeSize.isAccessibilitySize || page.height <= 0 {
            block(sizes.first ?? 0)
        } else {
            KWFirstScreenLayout(height: page.height - (next == nil ? end : 0)) {
                ViewThatFits(in: .vertical) {
                    ForEach(sizes, id: \.self) { block($0) }
                }
                if let next { KWJump(title: T("detail.more"), target: next, isCentered: true) }
            }
        }
    }

    private func block(_ size: CGFloat) -> some View {
        VStack(alignment: .leading, spacing: 0) { content(size) }
            .frame(maxWidth: .infinity, alignment: .leading)
            .fixedSize(horizontal: false, vertical: true)
    }
}

/// Oben der Inhalt, am unteren Rand der Weg zum Rest; zusammen mindestens `height` hoch.
struct KWFirstScreenLayout: Layout {
    /// Freier Raum am Ende jeder Seite.
    static let pageEnd: CGFloat = 32
    let height: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let width = proposal.replacingUnspecifiedDimensions(by: CGSize(width: 353, height: height)).width
        let parts = measure(width: width, subviews: subviews)
        return CGSize(width: width, height: max(height, parts.main + parts.foot))
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let parts = measure(width: bounds.width, subviews: subviews)
        subviews.first?.place(at: bounds.origin, anchor: .topLeading, proposal: ProposedViewSize(width: bounds.width, height: room(parts.foot)))
        if subviews.count > 1 {
            subviews[1].place(at: CGPoint(x: bounds.minX, y: bounds.maxY - parts.foot), anchor: .topLeading,
                              proposal: ProposedViewSize(width: bounds.width, height: parts.foot))
        }
    }

    private func room(_ foot: CGFloat) -> CGFloat { max(height - foot, 0) }

    private func measure(width: CGFloat, subviews: Subviews) -> (main: CGFloat, foot: CGFloat) {
        let foot = subviews.count > 1 ? subviews[1].sizeThatFits(ProposedViewSize(width: width, height: nil)).height : 0
        let main = subviews.first?.sizeThatFits(ProposedViewSize(width: width, height: room(foot))).height ?? 0
        return (main, foot)
    }
}

/// Textlink, der auf derselben Seite nach unten rollt.
struct KWJump: View {
    @Environment(\.kwPage) private var page
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let title: String
    /// Kennung (`id`) der Stelle.
    let target: String
    var isCentered = false

    var body: some View {
        Button {
            withAnimation(reduceMotion ? nil : .easeInOut(duration: 0.35)) { page.reader?.scrollTo(target, anchor: .top) }
        } label: {
            HStack(spacing: 5) {
                Text(title)
                Image(systemName: "chevron.down").font(.system(size: 12, weight: .bold)).accessibilityHidden(true)
            }
        }
        .buttonStyle(KWLinkButtonStyle(isCentered: isCentered))
    }
}

/// Bild zum Vergrößern: Antippen holt genau diese Stelle nah heran, noch einmal Antippen geht zurück; zwei Finger gehen auch.
/// Der Rahmen bleibt gleich groß, zuschneiden muss ihn die aufrufende Ansicht.
struct KWZoom<Content: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Binding var isZoomed: Bool
    let content: Content
    @State private var zoom: CGFloat = 1
    @State private var pinchStart: CGFloat?
    @State private var anchor: UnitPoint = .center

    init(isZoomed: Binding<Bool> = .constant(false), @ViewBuilder content: () -> Content) {
        _isZoomed = isZoomed
        self.content = content()
    }

    var body: some View {
        content
            .scaleEffect(zoom, anchor: anchor)
            .overlay {
                GeometryReader { proxy in
                    Color.clear
                        .contentShape(Rectangle())
                        .gesture(pinch)
                        .simultaneousGesture(SpatialTapGesture().onEnded { tap in
                            let size = proxy.size
                            guard size.width > 0, size.height > 0 else { return }
                            if zoom > 1 {
                                settle(1)
                            } else {
                                anchor = UnitPoint(x: tap.location.x / size.width, y: tap.location.y / size.height)
                                settle(2.5)
                            }
                        })
                }
                .accessibilityHidden(true)
            }
    }

    private var pinch: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                let start = pinchStart ?? zoom
                if pinchStart == nil {
                    pinchStart = start
                    if start <= 1 { anchor = value.startAnchor }
                }
                zoom = min(max(start * value.magnification, 1), 4)
                isZoomed = zoom > 1
            }
            .onEnded { _ in
                pinchStart = nil
                if zoom < 1.3 { settle(1) }
            }
    }

    private func settle(_ target: CGFloat) {
        withAnimation(reduceMotion ? nil : .easeOut(duration: 0.25)) {
            zoom = target
            isZoomed = target > 1
        }
    }
}

/// Abschnittstitel, rechts auf Wunsch ein Betrag.
struct KWSectionTitle: View {
    let text: String
    var trailing: String?
    var trailingColor = KWStyle.fg

    init(_ text: String, trailing: String? = nil, trailingColor: Color = KWStyle.fg) {
        self.text = text
        self.trailing = trailing
        self.trailingColor = trailingColor
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                title.fixedSize()
                Spacer(minLength: 12)
                amount.fixedSize()
            }
            VStack(alignment: .leading, spacing: 2) {
                title.fixedSize(horizontal: false, vertical: true)
                amount
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isHeader)
    }

    private var title: some View {
        Text(text).font(KWStyle.body(17, weight: .semibold, relativeTo: .headline, fitting: text)).foregroundStyle(KWStyle.fg)
    }

    @ViewBuilder
    private var amount: some View {
        if let trailing {
            Text(trailing).font(KWStyle.price(17, relativeTo: .headline)).foregroundStyle(trailingColor)
        }
    }
}

/// Feine Trennlinie.
struct KWHairline: View {
    @Environment(\.kwOnColor) private var isOnColor

    var body: some View {
        Rectangle()
            .fill(isOnColor ? Color.white.opacity(0.22) : KWStyle.line)
            .frame(height: KWStyle.hairline)
            .accessibilityHidden(true)
    }
}

/// Zeichen ohne Fläche als Knopf auf einer Seite, 44 groß. In der Kopfleiste steht stattdessen `KWBarButton`.
struct KWIconButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 18, weight: .medium))
                .foregroundStyle(KWStyle.fg)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Knopf in der Kopfleiste. Ohne eigene Maße: Dann zeichnet iOS denselben Kreis wie um den Zurück-Pfeil, kein Oval.
struct KWBarButton: View {
    let symbol: String
    let label: String
    var color = KWStyle.fg
    let action: () -> Void

    var body: some View {
        Button(action: action) { KWBarSymbol(name: symbol, color: color) }
            .accessibilityLabel(label)
    }
}

/// Zeichen eines Knopfs oder Menüs in der Kopfleiste.
struct KWBarSymbol: View {
    let name: String
    var color = KWStyle.fg

    var body: some View {
        Image(systemName: name)
            .font(.system(size: 17, weight: .medium))
            .foregroundStyle(color)
    }
}

/// Umschalter mit zwei bis drei Wörtern: Pille 36 hoch, Tippfläche 44.
struct KWSwitch<Value: Hashable>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Namespace private var space
    let label: String
    let options: [(value: Value, title: String)]
    @Binding var selection: Value
    /// `true`: so breit wie der Platz; `false`: so breit wie die Wörter.
    var fillsWidth = true
    var track = KWStyle.soft
    /// Neue Gestaltung der Sammlung: Das gewählte Wort steht auf Schwarz.
    var isStrong = false

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.value) { option in
                let isOn = option.value == selection
                Button {
                    guard !isOn else { return }
                    Haptics.tick()
                    selection = option.value
                } label: {
                    Text(option.title)
                        .font(KWStyle.body(15, weight: isOn ? .semibold : .medium, relativeTo: .subheadline))
                        .foregroundStyle(isOn ? (isStrong ? KWStyle.onFg : KWStyle.fg) : KWStyle.mute)
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .padding(.horizontal, fillsWidth ? 6 : 18)
                        .frame(maxWidth: fillsWidth ? .infinity : nil, minHeight: 30)
                        .background {
                            // Die Markierung gleitet zum gewählten Wort.
                            if isOn {
                                Capsule().fill(isStrong ? KWStyle.fg : KWStyle.lift).shadow(color: KWStyle.shade.opacity(0.14), radius: 2, y: 1)
                                    .matchedGeometryEffect(id: "mark", in: space)
                            }
                        }
                        .padding(.vertical, 7)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(isOn ? .isSelected : [])
            }
        }
        .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: selection)
        .padding(.horizontal, 3)
        .background { Capsule().fill(track).padding(.vertical, 4) }
        .dynamicTypeSize(...DynamicTypeSize.accessibility1)
        .accessibilityElement(children: .contain)
        .accessibilityLabel(label)
    }
}

// MARK: - Knöpfe

/// Druck auf einen großen Knopf: sofort eine Spur kleiner und leise spürbar. Mit „Bewegung reduzieren“ nur die Farbe des Stils.
private struct KWPress: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let isPressed: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed && !reduceMotion ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: isPressed)
            .sensoryFeedback(.impact(weight: .light), trigger: isPressed) { _, isDown in isDown }
    }
}

/// Eine Zahl, die der Nutzer gerade ändert, läuft zum neuen Wert. Beim ersten Anzeigen steht sie sofort da.
private struct KWCounts: ViewModifier {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    let value: Int

    func body(content: Content) -> some View {
        content
            .contentTransition(reduceMotion ? .identity : .numericText(value: Double(value)))
            .animation(reduceMotion ? nil : .easeOut(duration: 0.2), value: value)
    }
}

extension View {
    func kwCounts(_ value: Int) -> some View { modifier(KWCounts(value: value)) }
}

/// Hauptknopf: fast schwarze Pille, 56 hoch.
struct KWFilledButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
            .foregroundStyle(isEnabled ? KWStyle.onFg : KWStyle.onOff)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? KWStyle.fg : KWStyle.off, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .opacity(configuration.isPressed ? 0.8 : 1)
            .modifier(KWPress(isPressed: configuration.isPressed))
    }
}

/// Zweiter Knopf: ruhige Fläche ohne Kontur.
struct KWSoftButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(17, weight: .semibold, relativeTo: .headline))
            .foregroundStyle(isEnabled ? KWStyle.fg : KWStyle.onOff)
            .multilineTextAlignment(.center)
            .minimumScaleFactor(0.7)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(KWStyle.soft, in: RoundedRectangle(cornerRadius: 28, style: .continuous))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .modifier(KWPress(isPressed: configuration.isPressed))
    }
}

/// Kleine graue Pille für eine Änderung in einer Zeile, 44 hoch.
struct KWPillButtonStyle: ButtonStyle {
    @Environment(\.kwOnColor) private var isOnColor

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(15, weight: .semibold, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.fg)
            .lineLimit(1)
            .padding(.horizontal, 18)
            .frame(minWidth: 44, minHeight: 44)
            .background(isOnColor ? Color.white.opacity(0.16) : KWStyle.soft, in: Capsule())
            .contentShape(Capsule())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Textlink, 44 hoch.
struct KWLinkButtonStyle: ButtonStyle {
    var size: CGFloat = 15
    var isCentered = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(KWStyle.body(size, weight: .semibold, relativeTo: .subheadline))
            .foregroundStyle(KWStyle.fg)
            .multilineTextAlignment(isCentered ? .center : .leading)
            .frame(maxWidth: isCentered ? .infinity : nil, minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension ButtonStyle where Self == KWFilledButtonStyle {
    static var kwFilled: KWFilledButtonStyle { KWFilledButtonStyle() }
}

extension ButtonStyle where Self == KWSoftButtonStyle {
    static var kwSoft: KWSoftButtonStyle { KWSoftButtonStyle() }
}

extension ButtonStyle where Self == KWPillButtonStyle {
    static var kwPill: KWPillButtonStyle { KWPillButtonStyle() }
}

extension ButtonStyle where Self == KWLinkButtonStyle {
    static var kwLink: KWLinkButtonStyle { KWLinkButtonStyle() }
    static var kwCenteredLink: KWLinkButtonStyle { KWLinkButtonStyle(isCentered: true) }
}

/// Zwei gleich breite Knöpfe nebeneinander; bei großer Schrift untereinander.
struct KWButtonPair<First: View, Second: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    @ViewBuilder var first: First
    @ViewBuilder var second: Second

    var body: some View {
        let layout = typeSize >= .xxLarge ? AnyLayout(VStackLayout(spacing: 10)) : AnyLayout(HStackLayout(spacing: 10))
        layout {
            first
            second
        }
    }
}
