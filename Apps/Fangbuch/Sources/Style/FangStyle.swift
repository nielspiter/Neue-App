import SwiftUI
import UIKit
import Combine
import PhotoCore

/// Grundstil „Messbrett“ (Entwürfe v4, Stil A; Projektstandard Design 14.12.2026 23:25): weißer Grund, feine 1-pt-Linien statt
/// Schatten, große leichte Zahlen, Systemschrift SF Pro, eine Akzentfarbe Petrol-Türkis #0E9AA7 (STILREGISTER).
/// Die Namen `paper`, `ink`, `chartreuse` stammen aus dem Vorgänger-Stil und bleiben, damit alle Ansichten unverändert weiterlaufen:
/// `paper` = Grund, `ink` = Schrift, `chartreuse` = Akzentfläche (jetzt Petrol), `onChartreuse` = Schrift darauf.
/// Alle Stil-Werte stehen nur hier, damit der Grundstil austauschbar bleibt.
/// Die Ampel (Grün maßig, Gelb knapp, Rot zurück) steht immer klein und zusammen mit einem Wort.
enum FangStyle {
    // MARK: Farben

    /// Grund (hell #FFFFFF, dunkel #0B0C0E).
    static let paper = dynamic(light: 0xFFFFFF, dark: 0x0B0C0E)
    /// Schrift und feste Linien (hell #0B0B0C, dunkel #F2F3F5).
    static let ink = dynamic(light: 0x0B0B0C, dark: 0xF2F3F5)
    /// Petrol-Türkis als Fläche (Knöpfe, Fang-Strich). Hell etwas dunkler (#0A7F8A), damit weiße Schrift 4,7:1 erreicht.
    static let chartreuse = dynamic(light: 0x0A7F8A, dark: 0x2CC2CF)
    /// Markenfarbe für Striche und Grafiken (#0E9AA7).
    static let petrol = dynamic(light: 0x0E9AA7, dark: 0x2CC2CF)
    /// Ganz helles Petrol für Spannen und Flächen hinter Zahlen.
    static let petrolSoft = dynamic(light: 0xE7F5F6, dark: 0x12303A)
    /// Schrift auf der Akzentfläche.
    static let onChartreuse = dynamic(light: 0xFFFFFF, dark: 0x0B0C0E)
    /// Nebentext, dunkler als üblich, damit er auch in der Sonne lesbar bleibt (hell 7,6:1).
    static let sub = dynamic(light: 0x4B5560, dark: 0xA9B1BC)
    /// Haarlinien der Karten und Tabellen.
    static let hairline = dynamic(light: 0xE3E8EC, dark: 0x2A2D32)
    /// Leise Fläche (z. B. Nacht im Beißzeit-Bild).
    static let shade = dynamic(light: 0xF3F4F6, dark: 0x1A1C20)
    /// Hintergrund hinter dem Fangfoto.
    static let photoBackdrop = dynamic(light: 0xEEF1F3, dark: 0x1A1C20)
    /// Ampel: maßig.
    static let ok = dynamic(light: 0x2E7D32, dark: 0x6CC070)
    /// Ampel: knapp, prüfen.
    static let warn = dynamic(light: 0x8A5A00, dark: 0xE0A93B)
    /// Ampel: zurück, Schonzeit, Schonmaß-Linie.
    static let bad = dynamic(light: 0xC62828, dark: 0xFF6B60)

    /// Schonmaß-Kerbe auf dem Maßband.
    static let notch = dynamic(light: 0xD5302F, dark: 0xFF6B60)
    /// Haarlinie unter der Kopfleiste und am Maßband.
    static let barLine = dynamic(light: 0xE3E8EC, dark: 0x2C2F34)

    // MARK: Wasser (Motiv „Die Wasserlinie ist das Maßband“)

    /// Wasser an der Oberfläche und in der Tiefe.
    static let waterTop = dynamic(light: 0x0A7F8A, dark: 0x0B5E68)
    static let waterDeep = dynamic(light: 0x064953, dark: 0x04262D)
    /// Fisch im Wasser und die Zeichnung darauf (Kiemen, Streifen, Auge).
    static let fish = dynamic(light: 0xDFF3F2, dark: 0xCFE9E8)
    static let fishInk = dynamic(light: 0x0A5E68, dark: 0x06343C)
    /// Schrift im Wasser.
    static let onWater = Color.white
    /// Schonmaß-Linie im Wasser.
    static let notchInWater = dynamic(light: 0xFFC9C0, dark: 0xFFB3A8)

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
    static let cornerLarge: CGFloat = 20
    /// Seitenrand der Bildschirme.
    static let gutter: CGFloat = 20
    /// So weit ragt der runde Mittelknopf der Menüleiste über die Leiste hinaus (Abstand für Knöpfe am unteren Rand).
    static let dockOverhang: CGFloat = 30

    // MARK: Schriften

    /// Titel und Zahlen in der Systemschrift (SF Pro): große Zahlen leicht (ab 34 pt), Titel halbfett. Wächst mit der Textgröße.
    static func display(_ size: CGFloat, relativeTo style: Font.TextStyle = .largeTitle, bold: Bool = false) -> Font {
        let weight: Font.Weight = bold ? .semibold : (size >= 34 ? .light : .semibold)
        return .system(size: capped(size, UIFontMetrics(forTextStyle: uiStyle(style)).scaledValue(for: size)), weight: weight)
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
        .system(size: min(UIFontMetrics(forTextStyle: .footnote).scaledValue(for: size), size * 2), weight: .semibold)
    }

    /// Fließtext in der Systemschrift, wächst mit der Textgröße des iPhones.
    static func text(_ style: Font.TextStyle = .body, bold: Bool = false) -> Font {
        .system(style, weight: bold ? .semibold : .regular)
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

    /// Grundgröße je Textstil (wie die Systemschrift bei Standard-Textgröße).
    static func baseSize(_ style: Font.TextStyle) -> CGFloat {
        switch style {
        case .largeTitle: return 34
        case .title: return 28
        case .title2: return 22
        case .title3: return 20
        case .headline: return 17
        case .body: return 17
        case .callout: return 16
        case .subheadline: return 15
        case .footnote: return 13
        case .caption: return 12
        case .caption2: return 11
        default: return 17
        }
    }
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
            .onAppear { now = Date() }
            .onChange(of: phase) { _, new in
                if new == .active { now = Date() }
            }
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in
                now = Date()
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
                .fill(line ? FangStyle.barLine : FangStyle.paper)
                .frame(height: 1)
                .background(FangStyle.paper.ignoresSafeArea(edges: .top))
                .accessibilityHidden(true)
        }
        .toolbarBackground(FangStyle.paper, for: .navigationBar)
    }
}
