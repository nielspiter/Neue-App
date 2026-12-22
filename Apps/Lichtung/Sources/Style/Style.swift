import SwiftUI
import UIKit
import PhotoCore

/// Grundstil „Saldo Karten“ (Entwürfe Fassung 2, Projektstandard Design 14.12.2026 23:25, Platz 1 blind):
/// kühles Hellgrau, weiße Karten mit feinem Schatten, SF Pro, große Zahlen leicht, eine Akzentfarbe Azur #1677F2.
/// Alle Werte stehen nur hier, damit sich der Stil an einer Stelle tauschen lässt.
enum LStyle {
    // MARK: Farben (hell / dunkel)

    private static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Grund: kühles Hellgrau / Schwarz. Genau die Systemfarbe, die auch der Kern hinter Fragebogen, Bezahlseite und „Ich“ legt,
    /// damit alle Seiten nebeneinander denselben Grund haben (Nachprüfung 22.12.2026, Gestaltung 5).
    static let bg = Color(uiColor: .systemGroupedBackground)
    /// Text
    static let fg = dynamic(0x0B0B0F, 0xF4F5F7)
    /// Nebentext (≥ 4,5:1 auf `bg` und `card`)
    static let mute = dynamic(0x5F6672, 0x9CA3AF)
    /// Akzent Azur (einzige Markenfarbe)
    static let ac = dynamic(0x1677F2, 0x4C9AFF)
    /// Fläche gefüllter Knöpfe: auch im Dunkeln kräftig genug für weiße Schrift
    static let acFill = dynamic(0x1677F2, 0x1F7DF0)
    /// Helle Tönung des Akzents (Chips, Hinweisflächen)
    static let ac2 = dynamic(0xEAF3FE, 0x152437)
    static let card = Color(uiColor: .secondarySystemGroupedBackground)
    static let line = dynamic(0xECEDF0, 0x2A2C33)
    /// Neutrale Fläche für Bildplatzhalter und Balken-Grund
    static let tint = dynamic(0xE6E8EC, 0x23252B)

    static let radius: CGFloat = 20
    static let smallRadius: CGFloat = 12
    static let gutter: CGFloat = 20

    /// Unterzeile zur großen Zahl
    static let sub = dynamic(0x5B6673, 0xA7B0BC)
    /// Rand heller Knöpfe
    static let edge = dynamic(0xD6DEE6, 0x3A3D46)

    /// Farbe eines Bereichs im Balken: sicher weg kräftig, kurz prüfen heller, Videos am hellsten. Kein Schwarz.
    static func color(_ area: AreaKind) -> Color {
        switch area {
        case .expired: return ac
        case .series, .duplicates, .oldScreenshots: return dynamic(0x8DBDF8, 0x2F63A6)
        case .videos: return dynamic(0xB9D4F6, 0x274160)
        }
    }
    /// Rest der Mediathek im Balken
    static let rest = dynamic(0xDDE3EA, 0x23252B)
}

// MARK: Schrift

/// Schriftrollen (SF Pro). Alle wachsen mit der eingestellten Schriftgröße.
enum LFont {
    /// Große Zahl (Megabyte), leicht, gleich breite Ziffern.
    case display(CGFloat)
    /// Zahlen und kleine Werte (SF Pro, gleich breite Ziffern; Name bleibt aus Fassung 1).
    case mono(CGFloat, Font.Weight)
    /// Kleine Gruppen-Überschrift (normale Schreibung, grau).
    case label
    /// Überschrift einer Ansicht.
    case head(CGFloat)
}

private struct LFontModifier: ViewModifier {
    let role: LFont
    @ScaledMetric(relativeTo: .body) private var scale: CGFloat = 1

    func body(content: Content) -> some View {
        switch role {
        case .display(let size):
            content.font(.system(size: size * scale, weight: .light, design: .default)).monospacedDigit().tracking(-1)
        case .mono(let size, let weight):
            content.font(.system(size: size * scale, weight: weight, design: .default)).monospacedDigit()
        case .label:
            content.font(.system(size: 13 * scale, weight: .semibold, design: .default))
        case .head(let size):
            content.font(.system(size: size * scale, weight: .bold, design: .default)).tracking(-0.4)
        }
    }
}

extension View {
    func lFont(_ role: LFont) -> some View { modifier(LFontModifier(role: role)) }

    /// Hintergrund (kühles Hellgrau).
    func lichtBackground() -> some View {
        background(LStyle.bg.ignoresSafeArea())
    }

    /// Weiße Karte mit feinem Schatten (Projektstandard).
    func lCard(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .background(RoundedRectangle(cornerRadius: LStyle.radius, style: .continuous).fill(LStyle.card))
            .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 4)
    }

    /// Feiner Rand statt der dicken Rahmen aus Fassung 1.
    func lEdge(_ color: Color = LStyle.line, radius: CGFloat = LStyle.smallRadius, width: CGFloat = 1) -> some View {
        clipShape(RoundedRectangle(cornerRadius: radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(color, lineWidth: width))
    }
}

// MARK: Bausteine

/// Feine Trennlinie.
struct ThinRule: View {
    var body: some View { Rectangle().fill(LStyle.line).frame(height: 1) }
}

/// Längenbalken am gemeinsamen Maßstab.
struct LengthBar: View {
    let fraction: Double
    var color: Color = LStyle.fg
    var height: CGFloat = 4

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule().fill(LStyle.tint)
                // Bei 0 bleibt der Balken leer, ohne Punkt am Anfang.
                if fraction > 0 { Capsule().fill(color).frame(width: max(height, geo.size.width * min(1, fraction))) }
            }
        }
        .frame(height: height)
        .accessibilityHidden(true)
    }
}

/// Balken der Mediathek: was weg kann in Blau-Stufen, der Rest hellgrau.
struct LibraryBar: View {
    let report: LibraryReport

    /// Sicher weg · kurz prüfen · groß, als Anteil an allem.
    static func fractions(_ report: LibraryReport) -> [(area: AreaKind, share: Double)] {
        let safe = report.bytes(.expired)
        let parts: [(AreaKind, Int64)] = [(.expired, safe), (.series, report.proposed.bytes - safe), (.videos, report.bytes(.videos))]
        let whole = max(1, report.scannedBytes, parts.reduce(0) { $0 + $1.1 })
        return parts.filter { $0.1 > 0 }.map { ($0.0, Double($0.1) / Double(whole)) }
    }

    var body: some View {
        GeometryReader { geo in
            HStack(spacing: 2) {
                ForEach(Self.fractions(report), id: \.area) { part in
                    Rectangle().fill(LStyle.color(part.area)).frame(width: max(6, geo.size.width * part.share))
                }
                Rectangle().fill(LStyle.rest)
            }
            .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
        }
        .frame(height: 12)
        .accessibilityHidden(true)
    }
}

/// Knopf in Pillenform: gefüllt im Akzent (Haupthandlung) oder weiß mit feinem Rand.
struct LButtonStyle: ButtonStyle {
    enum Kind { case filled, outline }
    var kind: Kind = .filled

    func makeBody(configuration: Configuration) -> some View {
        LButtonBody(configuration: configuration, kind: kind)
    }
}

/// Aussehen des Knopfs; gesperrt = graue Fläche mit gut lesbarer grauer Schrift statt blasser Akzentfarbe.
private struct LButtonBody: View {
    let configuration: ButtonStyleConfiguration
    let kind: LButtonStyle.Kind
    @Environment(\.isEnabled) private var isEnabled

    var body: some View {
        let fill: Color = !isEnabled && kind != .outline ? LStyle.tint
            : kind == .filled ? LStyle.acFill : LStyle.card
        let text: Color = !isEnabled ? LStyle.mute : kind == .outline ? LStyle.fg : Color.white
        configuration.label
            .textRole(.bodyStrong)
            .padding(.horizontal, 22)
            .frame(minHeight: 54)
            .foregroundStyle(text)
            .background(Capsule().fill(fill))
            .overlay(Capsule().strokeBorder(kind == .outline ? LStyle.edge : Color.clear, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.75 : 1)
            .contentShape(Capsule())
    }
}

/// Untere Leiste mit Auswahl und Lösch-Knopf („5 gewählt · 8,5 MB“ / „iOS fragt danach noch einmal“ / „Löschen …“).
struct DeleteBar: View {
    let title: String
    let detail: String
    let enabled: Bool
    let action: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Bei sehr großer Schrift steht der Knopf unter dem Text, sonst bricht „Löschen“ mitten im Wort um.
        let layout = typeSize.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8)) : AnyLayout(HStackLayout(spacing: 12))
        VStack(spacing: 0) {
            ThinRule()
            layout {
                VStack(alignment: .leading, spacing: 2) {
                    Text(title).textRole(.bodyStrong).foregroundStyle(LStyle.fg)
                    if !typeSize.isAccessibilitySize { Text(detail).textRole(.note).foregroundStyle(LStyle.mute) }
                }
                if !typeSize.isAccessibilitySize { Spacer(minLength: 8) }
                Button(action: action) {
                    Text(T("action.delete")).lineLimit(1).minimumScaleFactor(0.7)
                        .frame(maxWidth: typeSize.isAccessibilitySize ? .infinity : nil)
                }
                .buttonStyle(LButtonStyle())
                .disabled(!enabled)
                .accessibilityIdentifier("bar.delete")
            }
            .padding(.horizontal, LStyle.gutter)
            .padding(.vertical, 12)
        }
        .background(LStyle.card)
    }
}

/// Auswahl-Kreis (gefüllt = gewählt), wie in iOS Fotos.
struct CheckBox: View {
    let on: Bool
    var dashed = false

    var body: some View {
        ZStack {
            Circle().fill(on ? LStyle.ac : Color.clear)
            Circle().strokeBorder(on ? LStyle.ac : LStyle.mute.opacity(0.6), style: StrokeStyle(lineWidth: 1.5, dash: dashed ? [3, 2] : []))
            if on {
                Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(Color.white)
            }
        }
        .frame(width: 22, height: 22)
        .accessibilityHidden(true)
    }
}
