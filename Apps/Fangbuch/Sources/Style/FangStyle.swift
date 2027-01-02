import SwiftUI
import UIKit
import Combine
import PhotoCore

/// Grundstil „Der Fisch hängt am Maß“: weißer Grund, feine 1-pt-Linien statt Flächen, große leichte Zahlen, Systemschrift SF Pro,
/// eine Akzentfarbe Petrol-Türkis (STILREGISTER). Petrol heißt immer: antippbar. Farbe trägt sonst nur der eigene Fisch.
/// Die Namen `paper`, `ink`, `chartreuse` stammen aus einem Vorgänger-Stil und bleiben, damit alle Ansichten weiterlaufen:
/// `paper` = Grund, `ink` = Schrift, `chartreuse` = Knopf und Verweis (Petrol), `onChartreuse` = Schrift darauf.
/// Rot ist die Maßlinie nur, wenn der Fisch darunter liegt; dazu Warnungen in Worten. Grün gibt es nicht.
enum FangStyle {
    // MARK: Farben

    /// Grund (hell #FFFFFF, dunkel #0B0C0E).
    static let paper = dynamic(light: 0xFFFFFF, dark: 0x0B0C0E)
    /// Schrift und feste Linien (hell #0B0B0C, dunkel #F2F3F5).
    static let ink = dynamic(light: 0x0B0B0C, dark: 0xF2F3F5)
    /// Petrol-Türkis als Fläche (Knöpfe, Fang-Strich). Hell etwas dunkler (#0A7F8A), damit weiße Schrift 4,7:1 erreicht.
    static let chartreuse = dynamic(light: 0x0A7F8A, dark: 0x2CC2CF)
    /// Markenfarbe im Kern (#0E9AA7).
    static let petrol = dynamic(light: 0x0E9AA7, dark: 0x2CC2CF)
    /// Ganz helles Petrol für Spannen und Flächen hinter Zahlen.
    static let petrolSoft = dynamic(light: 0xE7F5F6, dark: 0x12303A)
    /// Schrift auf der Akzentfläche.
    static let onChartreuse = dynamic(light: 0xFFFFFF, dark: 0x0B0C0E)
    /// Nebentext (hell 6:1).
    static let sub = dynamic(light: 0x59626D, dark: 0xA9B1BC)
    /// Haarlinien zwischen Zeilen und unter dem Lineal.
    static let hairline = dynamic(light: 0xE7EAED, dark: 0x26292E)
    /// Leise Fläche: Nacht im Beißzeit-Bild, Suchfeld, Vorschaubild.
    static let shade = dynamic(light: 0xF5F6F8, dark: 0x17191D)
    /// Spanne zwischen zwei Längen: geschätzt von bis, oder alter bis neuer Rekord.
    static let band = dynamic(light: 0xE9EEF1, dark: 0x1C2228)
    /// Schatten eines Fischs: der erste auf leeren Seiten, Geschätztes in den Rekorden.
    static let shadow = dynamic(light: 0xC6CED6, dark: 0x343B43)
    /// Teilstriche am Lineal.
    static let tick = dynamic(light: 0x9AA3AD, dark: 0x6D7580)
    /// Knapp, prüfen.
    static let warn = dynamic(light: 0x8A5A00, dark: 0xE0A93B)
    /// Fläche hinter einer Warnung auf der Fangkarte.
    static let warnSoft = dynamic(light: 0xFFF4DC, dark: 0x352A12)
    /// Grün der Ampel: nur auf einem am amtlichen Text belegten Eintrag, immer mit Zeichen und Wort.
    static let good = dynamic(light: 0x1B7A3A, dark: 0x5FD08A)
    /// Unter dem Schonmaß, Schonzeit, Löschen.
    static let bad = dynamic(light: 0xC62828, dark: 0xFF6B60)

    /// Farbe mit eigenem Wert in der dunklen Fassung.
    static func dynamic(light: UInt32, dark: UInt32) -> Color {
        func ui(_ v: UInt32) -> UIColor {
            UIColor(red: CGFloat((v >> 16) & 0xFF) / 255, green: CGFloat((v >> 8) & 0xFF) / 255, blue: CGFloat(v & 0xFF) / 255, alpha: 1)
        }
        return Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? ui(dark) : ui(light) })
    }

    // MARK: Linien und Ecken

    /// Haarlinie (Tabellen, Trennlinien).
    static let hair: CGFloat = 1
    /// Linie unter Überschriften und um Karten (leicht: 1 pt).
    static let rule: CGFloat = 1
    /// Ecken: klein 10, normal 16, groß 20 pt.
    static let cornerSmall: CGFloat = 10
    static let corner: CGFloat = 16
    /// Seitenrand der Bildschirme.
    static let gutter: CGFloat = 20

    // MARK: Schriften

    /// Schrift in festen Punktgrößen des Entwurfs, wächst begrenzt mit der Textgröße (große Zahlen höchstens ein Viertel).
    static func font(_ size: CGFloat, _ weight: Font.Weight = .regular) -> Font {
        .system(size: bounded(size, UIFontMetrics(forTextStyle: .body).scaledValue(for: size)), weight: weight)
    }

    /// Text wächst bis auf das 2,6-Fache (17 pt werden 44 pt): größer bräche bei der größten Schrift ein Wort wie „Fischereibehörde“ mitten
    /// durch. Überschriften ab 20 pt wachsen immer mindestens bis 46 pt und bleiben damit größer als der Text darunter (reine Logik, getestet).
    static func bounded(_ size: CGFloat, _ scaled: CGFloat) -> CGFloat {
        size >= 20 ? min(scaled, max(size * 1.25, 46)) : min(scaled, size * 2.6)
    }

    /// Titel und Zahlen in der Systemschrift (SF Pro): große Zahlen leicht (ab 34 pt), Titel halbfett. Wächst mit der Textgröße.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle, bold: Bool = false) -> Font {
        let weight: Font.Weight = bold ? .semibold : (size >= 34 ? .light : .semibold)
        let scaled = UIFontMetrics(forTextStyle: uiStyle(style)).scaledValue(for: size)
        return .system(size: max(capped(size, scaled), bounded(size, scaled)), weight: weight)
    }

    /// Große Titel und Zahlen wachsen nur begrenzt mit: Sie sind schon groß, und bei der größten Schrift bräche sonst jedes Wort
    /// mitten durch (reine Logik, getestet).
    static func capped(_ size: CGFloat, _ scaled: CGFloat) -> CGFloat {
        min(scaled, size * (size >= 34 ? 1.25 : 1.6))
    }

    /// Beschriftung in festen Feldern (Monatsbuchstaben, Stunden, Zentimeter): wächst nur so weit, wie das Feld Platz hat.
    static func axis(_ size: CGFloat = 12) -> Font {
        .system(size: min(UIFontMetrics(forTextStyle: .footnote).scaledValue(for: size), size * 1.25), weight: .semibold)
    }

    /// Kleine Überschrift über Abschnitten (normale Schreibweise, halbfett, Nebentextfarbe in der Ansicht).
    static func label(_ size: CGFloat = 13) -> Font {
        .system(size: min(UIFontMetrics(forTextStyle: .footnote).scaledValue(for: size), size * 2.6), weight: .semibold)
    }

    /// Fließtext in der Systemschrift, wächst mit der Textgröße des iPhones wie `font`.
    static func text(_ style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        font(baseSize(style), bold ? .semibold : .regular)
    }

    /// Punktgröße eines Textstils bei normaler Schrift.
    static func baseSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .callout: return 16
        case .subheadline: return 15
        case .footnote: return 13
        case .caption: return 12
        case .caption2: return 11
        default: return 17
        }
    }

    static func uiStyle(_ style: Font.TextStyle) -> UIFont.TextStyle {
        switch style {
        case .largeTitle: return .largeTitle
        case .title: return .title1
        case .title2: return .title2
        case .title3: return .title3
        case .headline: return .headline
        case .callout: return .callout
        case .subheadline: return .subheadline
        case .footnote: return .footnote
        case .caption: return .caption1
        case .caption2: return .caption2
        default: return .body
        }
    }
}

/// Bewegungen der App: kurz, und ohne Bewegung, wenn „Bewegung reduzieren“ an ist.
@MainActor
enum FangMotion {
    static var quick: Animation? { UIAccessibility.isReduceMotionEnabled ? nil : .easeInOut(duration: 0.25) }
}

/// Nebeneinander, bei den Bedienungshilfen-Schriftgrößen untereinander, damit kein Wort mitten durchbricht.
struct FangStack<Content: View>: View {
    @Environment(\.dynamicTypeSize) private var typeSize
    var alignment: VerticalAlignment = .center
    var spacing: CGFloat = 8
    @ViewBuilder let content: Content

    var body: some View {
        let layout = typeSize.isAccessibilitySize
            ? AnyLayout(VStackLayout(alignment: .leading, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
        layout { content }
    }
}

/// Abschnitt einer Seite: kleine Überschrift mit Haarlinie, darunter der Inhalt. Keine Karte.
struct FangBlock<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            FangLabel(title, ruled: true)
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Merkt sich „jetzt“ und stellt es beim Tageswechsel und beim Zurückkehren in die App neu.
private struct FreshNow: ViewModifier {
    @Environment(\.scenePhase) private var phase
    @Binding var now: Date

    func body(content: Content) -> some View {
        content
            .onAppear { now = FangClock.now }
            .onChange(of: phase) { _, new in
                if new == .active { now = FangClock.now }
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
                now = FangClock.now
            }
    }
}

extension View {
    /// `now` bleibt aktuell: „Heute“ zeigt nach Mitternacht nicht den Vortag.
    func keepsFresh(_ now: Binding<Date>) -> some View { modifier(FreshNow(now: now)) }

    /// Ein einzelnes langes Wort („Regenbogenforelle“) wird kleiner, statt mitten im Wort umzubrechen; mehrere Wörter dürfen umbrechen.
    func wholeWords(_ text: String, lines: Int = 2) -> some View {
        lineLimit(text.trimmingCharacters(in: .whitespaces).contains(" ") ? lines : 1).minimumScaleFactor(0.45)
    }

    /// Grund des Grundstils hinter dem ganzen Bildschirm.
    func fangBackground() -> some View {
        background(FangStyle.paper.ignoresSafeArea())
    }

    /// Deckende Kopfleiste: Beim Scrollen läuft kein Text hinter Uhr und Kopfleiste. Mit Haarlinie, wenn dort Knöpfe stehen.
    func fangTopBar(line: Bool = true) -> some View {
        safeAreaInset(edge: .top, spacing: 0) {
            Rectangle()
                .fill(line ? FangStyle.hairline : FangStyle.paper)
                .frame(height: 1)
                .background(FangStyle.paper.ignoresSafeArea(edges: .top))
                .accessibilityHidden(true)
        }
        .toolbarBackground(FangStyle.paper, for: .navigationBar)
    }
}
