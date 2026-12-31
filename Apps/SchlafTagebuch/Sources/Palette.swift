import SwiftUI
import UIKit
import PhotoCore

/// Farben nach dem Projektstandard Design (koordination/DESIGN_STANDARD.md): ein Grund auf allen Seiten, auch auf denen des
/// Kerns (Weiß, dunkel fast Schwarz), Flächen in kühlem Hellgrau ohne Rahmen und Schatten, eine Akzentfarbe: frisches Bernstein.
/// Bernstein nur für Sonne, Ringe und den Haken „gestellt“, nie als Schrift. Hauptknöpfe sind Tinte (nachts hell).
enum Palette {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    static let accent = dynamic(0xF59E1B, 0xF59E1B)
    /// Verlauf der Sonne von oben nach unten.
    static let sunTop = Color(hex: 0xFFB234)
    static let sunBottom = Color(hex: 0xEC860C)
    /// Oben an der Sonne über dem Tal: Dort leuchtet sie, statt nur Fläche zu sein.
    static let sunLight = Color(hex: 0xFFC861)
    static let onAccent = dynamic(0x191C23, 0x191C23)
    static let ground = dynamic(0xFFFFFF, 0x0B0B0F)
    /// Blätter, die über einer Seite liegen: im Dunkeln eine Stufe heller, damit ihre Kante zu sehen ist.
    static let sheet = dynamic(0xFFFFFF, 0x16171C)
    static let card = dynamic(0xF3F5F8, 0x1D1E25)
    static let line = dynamic(0xE6E8EC, 0x303139)
    /// Nicht gewählte Sonnen.
    static let quiet = dynamic(0xC9D1DB, 0x4A4F59)
    /// Tonringe der Startseite, solange der Wecker nicht gestellt ist.
    static let ringIdle = dynamic(0xDDE2E9, 0x33363D)
    /// Pfeile, leere Kreise, Uhrzeit, solange der Wecker nicht gestellt ist.
    static let horizon = dynamic(0x6E7785, 0x7A818E)
    /// Horizont unter den Sonnen; im Dunkeln gedämpft.
    static let skyline = dynamic(0x191C23, 0x9A9CA3)
    static let ink = dynamic(0x191C23, 0xF3F4F6)
    static let muted = dynamic(0x5F6672, 0xA2A9B4)
    /// Nebentext auf dem Himmel des Einstiegs
    static let onSky = dynamic(0x5F6672, 0xE6E9EF)
    /// Neue Gestaltung: oberster Rand des Himmels, Schatten hinter heller Schrift, Schein der Sonnen, runder Knopf auf dem Himmel.
    static let skyTop = dynamic(0xF5F4F9, 0x1E2E4C)
    static let skyShade = Color(hex: 0x141B2E)
    static let sunGlow = Color(hex: 0xFFAA32)
    static let skyButton = dynamic(0xFFFFFF, 0x1D2436)
    /// Uhrzeit auf dem Himmel, solange der Wecker nicht gestellt ist: grau wie bisher, auf dem Himmel mindestens 4,5:1.
    static let skyIdle = dynamic(0x646C79, 0xBEC5D0)
    /// Wörter im Bild des Verlaufs: alle Stufen in einer Farbe. Die Fläche dahinter (`SkyWordPlate`) hält überall mindestens 4,5:1,
    /// auch auf Morgenrot und Sonnen.
    static let skyWord = dynamic(0x191C23, 0xFFFFFF)
    static let skyPlate = dynamic(0xFFFFFF, 0x141B2E)
    /// „Ich“, neue Gestaltung: oberste und unterste Farbe des Bildes `IchTal`.
    static let planTop = dynamic(0x131C45, 0x0E1738)
    /// Dieselbe Farbe fest für das Aussehen der Seite: Die Leiste ist wegen der hellen Uhr immer dunkel eingestellt und nähme sonst
    /// auch im hellen Modus die dunkle Farbe. Das gab eine Kante über dem Bild.
    static func planBar(isDark: Bool) -> Color { Color(hex: isDark ? 0x0E1738 : 0x131C45) }
    static let planFoot = dynamic(0x151B27, 0x101721)
    /// Auswahl: dunkel gefüllt, im Dunkelmodus hell.
    static let pick = dynamic(0x191C23, 0xF3F4F6)
    static let onPick = dynamic(0xFFFFFF, 0x111418)
    /// Schalter: Der weiße Knopf muss auch im Dunkeln zu sehen sein.
    static let toggle = dynamic(0x191C23, 0x7A818E)
    static let danger = dynamic(0xC62828, 0xFF6B6B)

    /// Nachtbildschirm (immer dunkel, blendet nachts nicht).
    static let night = Color(hex: 0x000000)
    static let nightInk = Color(hex: 0xF3F4F6)
    static let nightMuted = Color(hex: 0xA2A9B4)
    static let nightCard = Color(hex: 0x1A1B21)
    /// Nebentext auf der Dämmerung
    static let nightOnSky = Color(hex: 0xD5DAE3)
    /// Nach 20 Sekunden ohne Berührung: nur noch so hell wie nötig.
    static let nightDim = Color(hex: 0x7A818E)
    static let nightDimLine = Color(hex: 0x4A4F59)
    static let nightDimAccent = Color(hex: 0xB87414)
    static let nightAccent = Color(hex: 0xF59E1B)

    /// Helle Startseite als feste Werte, nur für den Übergang in die Nacht.
    static let dayGround = Color(hex: 0xFFFFFF)
    static let dayInk = Color(hex: 0x191C23)
    static let dayMuted = Color(hex: 0x5F6672)
    static let dayCard = Color(hex: 0xF3F5F8)
}

/// Seitenrand aller Seiten.
enum Metrics {
    static let side: CGFloat = 20
    static let button: CGFloat = 58
    /// Platz unter dem Horizont auf dem Nachtbildschirm: so hoch wie Knöpfe und Menüleiste der Startseite. So bleibt der Horizont
    /// beim Übergang stehen.
    static let belowHorizon: CGFloat = 174
    static let tabBar: CGFloat = 50
    /// Gestellt steht der Horizont der Startseite um so viel höher: Darunter ist Platz für „Bettzeit merken“ über die ganze Breite.
    @MainActor static var setLift: CGFloat { setLift(isSmall: UIScreen.main.bounds.height < 700) }
    static func setLift(isSmall: Bool) -> CGFloat { isSmall ? 52 : 74 }
    static let bedButton: CGFloat = 52
    /// Abstände unter dem Horizont, solange der Wecker steht: Knopf, Satz, Nebenwege.
    static let setGaps: (button: CGFloat, note: CGFloat, ways: CGFloat) = (20, 8, 16)
    /// Höhe des weichen Auslaufs (`softBottom`), zugleich der Abstand unter der letzten Zeile.
    static func softEdge(isBig: Bool) -> CGFloat { isBig ? 44 : 28 }

    /// Radius der großen Sonne; `above` = Höhe von oben bis zum Horizont.
    static func sunRadius(width: CGFloat, above: CGFloat) -> CGFloat {
        min(138, width * 0.36, max(80, (above - 300) / 1.76))
    }

    /// Tonringe der Startseite: enger als beim Klingeln, damit alle fünf auf den Bildschirm passen.
    static func homeRingScale(radius: CGFloat) -> CGFloat { radius / 160 }

    /// Radius der Sonne auf der Startseite: Um sie stehen die Tonringe, der äußerste beim 1,68-Fachen.
    static func homeSunRadius(width: CGFloat, above: CGFloat) -> CGFloat {
        min(112, (width / 2 - 6) / 1.68, max(66, (above - 316) / 2.46))
    }

    /// Höhe des Bildes der Startseite samt Ringen.
    static func homeSceneHeight(radius: CGFloat) -> CGFloat { radius * 2.46 }

    /// Gestellt: eine kleinere, halbe Sonne wie auf der Weckzeit-Seite, damit sie nicht mehr wie der Knopf aussieht. Beide Maße gehen
    /// vom Radius des Knopfs aus; der äußerste Ring steht beim 1,56-Fachen und füllt die Breite.
    static func setSunRadius(radius: CGFloat) -> CGFloat { radius * 0.72 }
    static func setRingScale(radius: CGFloat) -> CGFloat { radius / 130 }
    /// Höhe des Bildes, solange der Wecker steht: nur so hoch wie die Ringe. Der übrige Platz gehört dem Text darüber, sonst
    /// schöbe ein zweizeiliger Satz die unterste Zeile auf kleinen iPhones unter die Menüleiste.
    static func setSceneHeight(radius: CGFloat) -> CGFloat { radius * 1.62 }
}

/// Systemschrift SF Pro, überall dieselbe. Wächst mit der eingestellten Schriftgröße (gedeckelt, damit große Uhrzeiten und
/// Titel auf den Bildschirm passen).
enum Typo {
    static func text(_ size: CGFloat = 17, bold: Bool = false) -> Font { scaled(size, weight: bold ? .semibold : .regular) }
    static func title(_ size: CGFloat) -> Font { scaled(size, weight: .semibold) }
    static var body: Font { text(17) }

    /// `limit` = größte erlaubte Schrift; ohne Angabe je nach Grundgröße.
    static func scaled(_ size: CGFloat, weight: UIFont.Weight, limit: CGFloat? = nil) -> Font {
        let font = UIFont.systemFont(ofSize: size, weight: weight)
        let largest = limit ?? (size >= 28 ? max(36, size * 1.1) : (size >= 18 ? 34 : size * 2))
        return Font(UIFontMetrics(forTextStyle: .body).scaledFont(for: font, maximumPointSize: largest))
    }
}

/// Große Uhrzeit: dünn, gleich breite Ziffern, optisch bündig mit dem Seitenrand. Bei sehr großer Schrift füllt sie die Zeile.
struct BigClock: View {
    let text: String
    var size: CGFloat = 136
    var color: Color = Palette.ink
    var weight: Font.Weight = .light
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let size = typeSize.isAccessibilitySize ? self.size * 1.24 : self.size
        Text(text)
            .font(.system(size: size, weight: weight))
            .monospacedDigit()
            .tracking(-size * 0.035)
            .foregroundStyle(color)
            .lineLimit(1)
            .minimumScaleFactor(0.4)
            .padding(.vertical, -size * 0.125)
            .padding(.leading, -size * (text.hasPrefix("7") ? 0.065 : 0.055))
    }
}

/// Der eine Hauptknopf der App: Pille, 58 Punkt, Tinte.
struct MainButtonStyle: ButtonStyle {
    var height: CGFloat = Metrics.button
    var size: CGFloat = 17
    var fill: Color = Palette.pick
    var ink: Color = Palette.onPick
    /// Rand für den ruhigen Knopf auf hellem Grund.
    var border: Color?
    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(size, bold: true))
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? ink : Palette.muted)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: height)
            .background(isEnabled ? fill : Palette.card, in: Capsule())
            .overlay { if let border { Capsule().strokeBorder(border, lineWidth: 1.5) } }
            .opacity(configuration.isPressed ? 0.8 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Zweiter Knopf: gleiche Pille, neutrale Fläche.
struct QuietButtonStyle: ButtonStyle {
    var fill: Color = Palette.card
    var ink: Color = Palette.ink
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Typo.text(17, bold: true))
            .multilineTextAlignment(.center)
            .foregroundStyle(ink)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(fill, in: Capsule())
            .opacity(configuration.isPressed ? 0.7 : 1)
            .scaleEffect(configuration.isPressed && !reduceMotion ? 0.98 : 1)
            .animation(.easeOut(duration: 0.12), value: configuration.isPressed)
    }
}

/// Runder Knopf im Kopf einer Seite (Schließen, Zurück): 44 Punkt.
struct RoundHeadButton: View {
    var symbol = "xmark"
    var fill: Color = Palette.card
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 16, weight: .semibold)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(fill, in: Circle())
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Kleine Pille im Kopf einer Seite („Ändern“, „Nachtragen“).
struct PillLabel: View {
    let text: String
    var fill: Color = Palette.card
    var ink: Color = Palette.ink

    var body: some View {
        Text(text).font(Typo.scaled(16, weight: .semibold, limit: 24)).foregroundStyle(ink)
            .lineLimit(1)
            .padding(.horizontal, 18)
            .frame(minHeight: 44)
            .background(fill, in: Capsule())
            .contentShape(Capsule())
    }
}

/// Ruhiger Nebenweg unter dem Horizont, wie die Zeiten unter der Nachtlinie: Wort und Pfeil, keine Fläche.
struct WayLabel: View {
    let text: String

    var body: some View {
        HStack(spacing: 7) {
            Text(text).font(Typo.scaled(17, weight: .regular, limit: 24)).foregroundStyle(Palette.ink)
                .lineLimit(1).minimumScaleFactor(0.7)
            RowArrow()
        }
        .frame(minHeight: 48)
        .contentShape(Rectangle())
    }
}

/// Dritter Knopf: nur Schrift, 44 Punkt; bei sehr großer Schrift eine ruhige Pille, damit er als Knopf erkennbar bleibt.
struct TextButtonStyle: ButtonStyle {
    @Environment(\.dynamicTypeSize) private var typeSize

    func makeBody(configuration: Configuration) -> some View {
        let big = typeSize.isAccessibilitySize
        configuration.label
            .font(Typo.scaled(16, weight: .medium))
            .multilineTextAlignment(.center)
            .foregroundStyle(Palette.ink)
            .padding(.horizontal, 16)
            .padding(.vertical, big ? 14 : 4)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(big ? Palette.card : .clear, in: Capsule())
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

extension View {
    /// Fläche in kühlem Hellgrau, Radius 20, ohne Rahmen und Schatten.
    func nachtCard(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 20, style: .continuous))
    }

    func nachtBackground() -> some View {
        modifier(PageBackground())
    }

    /// Grund eines Blatts und aller Flächen darin.
    func nachtSheet() -> some View {
        presentationBackground(Palette.sheet).environment(\.pageGround, Palette.sheet)
    }

    /// Fester Knopf unten auf deckendem Grund. Bei Bedienungshilfen-Größen rollt er stattdessen mit (`InlineAction`), außer die Seite
    /// hat nur diesen einen Weg weiter (`staysFixed`).
    func bottomAction<Action: View>(staysFixed: Bool = false, @ViewBuilder _ action: () -> Action) -> some View {
        let content = action()
        return safeAreaInset(edge: .bottom, spacing: 0) { FixedAction(content: content, staysFixed: staysFixed) }
    }

    /// Unterer Rand einer Rollfläche: Zeilen laufen weich aus, statt an Leiste oder Knopf durchgeschnitten zu werden. Seiten, die nur
    /// bei sehr großer Schrift rollen, brauchen ihn nur dort (`onlyBig`). Der Inhalt braucht unten `Metrics.softEdge` Abstand, damit die letzte Zeile ganz zu lesen ist.
    func softBottom(onlyBig: Bool = false) -> some View { modifier(SoftBottom(onlyBig: onlyBig)) }

    /// Deckt den Streifen unter Uhr und Statusleiste: Beim Scrollen läuft kein Text dahinter durch.
    func coversStatusBar(_ color: Color = Palette.ground) -> some View {
        overlay(alignment: .top) {
            Color.clear.frame(height: 1)
                .background(color, ignoresSafeAreaEdges: .top)
                .allowsHitTesting(false)
                .accessibilityHidden(true)
        }
    }

    /// Nur für Bildschirmfotos: `-shotScroll bottom` zeigt das Ende der Seite.
    func shotScroll() -> some View {
        defaultScrollAnchor(UserDefaults.standard.string(forKey: "shotScroll") == "bottom" ? UnitPoint.bottom : nil)
    }
}

/// Grund der Seite, auf der etwas liegt: Seite oder Blatt.
private struct PageGroundKey: EnvironmentKey {
    static let defaultValue: Color = Palette.ground
}

extension EnvironmentValues {
    var pageGround: Color {
        get { self[PageGroundKey.self] }
        set { self[PageGroundKey.self] = newValue }
    }
}

struct PageBackground: ViewModifier {
    @Environment(\.pageGround) private var pageGround

    func body(content: Content) -> some View {
        content.font(Typo.body)
            .foregroundStyle(Palette.ink)
            .background(pageGround.ignoresSafeArea())
    }
}

/// Weicher Auslauf am unteren Rand einer Rollfläche.
struct SoftBottom: ViewModifier {
    let onlyBig: Bool
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.pageGround) private var pageGround

    func body(content: Content) -> some View {
        let isBig = typeSize.isAccessibilitySize
        content.overlay(alignment: .bottom) {
            if isBig || !onlyBig {
                LinearGradient(colors: [pageGround.opacity(0), pageGround], startPoint: .top, endPoint: .bottom)
                    .frame(height: Metrics.softEdge(isBig: isBig))
                    .allowsHitTesting(false)
                    .accessibilityHidden(true)
            }
        }
    }
}

/// Unten fester Teil von `bottomAction`.
struct FixedAction<Content: View>: View {
    let content: Content
    /// Auch bei Bedienungshilfen-Größen fest.
    var staysFixed = false
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.pageGround) private var pageGround

    var body: some View {
        let isBig = typeSize.isAccessibilitySize
        if staysFixed || !isBig {
            content
                .padding(.horizontal, Metrics.side)
                .padding(.vertical, 10)
                .frame(maxWidth: .infinity)
                .background(pageGround)
                .overlay(alignment: .top) { Hairline() }
        }
    }
}

/// Dieselben Knöpfe im Inhalt, nur bei Bedienungshilfen-Größen: Sie rollen mit und verdecken nichts.
struct InlineAction<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        if typeSize.isAccessibilitySize { content() }
    }
}

/// Blatt genau so hoch wie sein Inhalt; passt er nicht auf den Bildschirm, rollt er.
struct FittedSheet<Content: View>: View {
    @ViewBuilder let content: () -> Content
    @State private var height: CGFloat = 340

    var body: some View {
        ScrollView {
            content()
                .background {
                    GeometryReader { proxy in
                        Color.clear
                            .onAppear { height = proxy.size.height }
                            .onChange(of: proxy.size.height) { _, new in height = new }
                    }
                }
        }
        .scrollBounceBehavior(.basedOnSize)
        .nachtBackground()
        .presentationDetents([.height(max(180, height))])
        .nachtSheet()
    }
}

/// Kopf der Reiter-Seiten: Titel überall auf derselben Höhe, rechts höchstens ein tippbares Wort.
struct TabHeader<Action: View>: View {
    let title: String
    @ViewBuilder let action: () -> Action

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .center, spacing: 12) {
                PageTitle(title).fixedSize()
                Spacer(minLength: 0)
                action()
            }
            VStack(alignment: .leading, spacing: 0) {
                PageTitle(title)
                action()
            }
        }
        .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
    }
}

/// Seitentitel.
struct PageTitle: View {
    let text: String
    var size: CGFloat = 30

    init(_ text: String, size: CGFloat = 30) {
        self.text = text
        self.size = size
    }

    var body: some View {
        Text(text)
            .font(Typo.title(size))
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Feine Trennlinie.
struct Hairline: View {
    var body: some View { Rectangle().fill(Palette.line).frame(height: 1).accessibilityHidden(true) }
}

/// Pfeil: Diese Zeile öffnet etwas.
struct RowArrow: View {
    var body: some View {
        Image(systemName: "chevron.right")
            .font(Typo.scaled(14, weight: .semibold, limit: 22))
            .foregroundStyle(Palette.horizon)
            .accessibilityHidden(true)
    }
}

/// Listenzeile: Titel links, Wert rechts, Trennlinie oben. Passt der Wert nicht daneben, steht er darunter.
struct ListRow<Value: View>: View {
    let title: String
    var height: CGFloat = 54
    var bold = false
    var arrow = true
    var line = true
    @ViewBuilder let value: () -> Value
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            if typeSize.isAccessibilitySize {
                stacked
            } else {
                ViewThatFits(in: .horizontal) {
                    oneLine
                    stacked
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: height, alignment: .leading)
        .contentShape(Rectangle())
        .overlay(alignment: .top) { if line { Hairline() } }
    }

    private var oneLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: 10) {
            Text(title).font(Typo.text(17, bold: bold)).foregroundStyle(Palette.ink).fixedSize()
            Spacer(minLength: 12)
            value().foregroundStyle(Palette.muted).fixedSize()
            if arrow { RowArrow() }
        }
    }

    private var stacked: some View {
        HStack(spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text(title).font(Typo.text(17, bold: bold)).foregroundStyle(Palette.ink)
                value().foregroundStyle(Palette.muted)
            }
            .multilineTextAlignment(.leading)
            .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
            if arrow { RowArrow() }
        }
        .padding(.vertical, 12)
    }
}

/// Wert einer Zeile als Text; leer = nichts.
struct RowText: View {
    let text: String?

    var body: some View {
        if let text, !text.isEmpty { Text(text).font(Typo.text(16)).monospacedDigit() }
    }
}

extension ListRow where Value == RowText {
    init(_ title: String, _ text: String? = nil, height: CGFloat = 54, arrow: Bool = true, line: Bool = true) {
        self.init(title: title, height: height, arrow: arrow, line: line) { RowText(text: text) }
    }
}

/// Abstand rechts neben Schaltern: iOS zeichnet sie ein paar Punkte breiter, als sie im Aufbau gelten.
extension View {
    func toggleFlush() -> some View { padding(.trailing, 3) }
}

/// Kreis: leer = noch nicht, mit Haken = gestellt oder gewählt.
struct StateCircle: View {
    let on: Bool
    var size: CGFloat = 24
    var fill: Color = Palette.accent
    var mark: Color = Palette.onAccent
    var ring: Color = Palette.ink
    var ringWidth: CGFloat = 2

    var body: some View {
        ZStack {
            if on {
                Circle().fill(fill)
                Image(systemName: "checkmark").font(.system(size: size * 0.5, weight: .bold)).foregroundStyle(mark)
            } else {
                Circle().strokeBorder(ring, lineWidth: ringWidth)
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}

/// Beschriftung des Hauptknopfs mit einer zweiten Zeile, die sagt, was dann passiert.
struct TwoLineLabel: View {
    let title: String
    let detail: String

    var body: some View {
        VStack(spacing: 1) {
            Text(title)
            // Höchstens 20: Darüber stößt die zweite Zeile bei sehr großer Schrift an die Rundung.
            Text(detail).font(Typo.scaled(13, weight: .regular, limit: 20))
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}

/// Auswahl-Pille; gewählt = dunkel gefüllt mit halbfetter Schrift.
struct ChipLabel: View {
    let text: String
    let on: Bool
    var wide = false
    var size: CGFloat = 16
    var locked = false

    var body: some View {
        HStack(spacing: 7) {
            if locked { Image(systemName: "lock.fill").font(.system(size: 12)) }
            Text(text)
                .font(Typo.text(size, bold: on)).monospacedDigit()
                .lineLimit(1)
                .minimumScaleFactor(0.65)
        }
        .padding(.horizontal, wide ? 6 : 16)
        .frame(maxWidth: wide ? .infinity : nil, minHeight: 44)
        .foregroundStyle(on ? Palette.onPick : (locked ? Palette.muted : Palette.ink))
        .background(on ? Palette.pick : Palette.card, in: Capsule())
    }
}

/// Auswahl als Liste mit Kreis (große Schrift, Unterseiten).
struct OptionRow: View {
    let title: String
    let on: Bool
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: 16) {
            StateCircle(on: on, size: typeSize.isAccessibilitySize ? 32 : 24, fill: Palette.pick, mark: Palette.onPick,
                        ring: Palette.horizon, ringWidth: 1.7)
            Text(title).font(Typo.text(17, bold: on)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .frame(minHeight: 56)
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(on ? [.isSelected, .isButton] : .isButton)
    }
}

/// Kopf eines Blatts: Titel links, „Fertig“ rechts.
struct SheetHeader: View {
    let title: String
    let onDone: () -> Void

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                PageTitle(title).lineLimit(1).fixedSize()
                Spacer(minLength: 12)
                done
            }
            VStack(alignment: .leading, spacing: 4) {
                done
                PageTitle(title)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var done: some View { WordButton(text: T("common.done"), size: 17, action: onDone) }
}

/// Tippbares Wort: Schriftfarbe, halbfett, 44 Punkt hoch.
struct WordButton: View {
    let text: String
    var size: CGFloat = 16
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(text).font(Typo.text(size, bold: true)).foregroundStyle(Palette.ink)
                .fixedSize()
                .frame(minWidth: 44, minHeight: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}
