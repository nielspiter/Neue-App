import SwiftUI
import UIKit

/// Zentrale Stil-Werte nach Projektstandard Design (koordination/DESIGN_STANDARD.md, Inhaber 14.12. 23:25): kühl-heller Grund,
/// weiße Karten mit feiner Linie, SF Pro (Zahlen SF Pro Rounded), Pillen-Knopf, EIN Akzent „Himbeere“ (vorläufig, Abstimmung mit
/// Astra Runde 3 läuft: `entwuerfe/c3/`). Aufbau aus der Abstimmung Runde 1/2 bleibt. Alle Bildschirme holen Farben, Schriften und
/// Linien nur von hier; ein Wechsel des Akzents oder Grundstils ist eine Änderung nur dieser Datei.
enum Praxis {
    // MARK: Farben (hell / dunkel)
    static let ink = dyn(0x111827, 0xF3F4F6)          // Schrift
    static let mute = dyn(0x4B5563, 0xB4BAC4)         // Nebenschrift (dunkler für 50+, Blindtest 15.12.)
    static let accent = dyn(0xC2255C, 0xFF6B9B)       // Himbeere = Bedienung und Auswahl (Astra Runde 3, Änderung 1)
    static let action = dyn(0xC2255C, 0xFF6B9B)       // Hauptknopf (Pille) in Himbeere
    static let onAction = dyn(0xFFFFFF, 0x1A0710)
    /// Aufgezeichnete Daten (Säule, Balken, Eingabefokus): neutral, nie Akzent – keine Befund-Anmutung.
    static let data = dyn(0x374151, 0xD1D5DB)
    static let line = dyn(0xECEDF0, 0x2A2B31)         // feine Linien
    static let soft = dyn(0xECEEF1, 0x26272D)         // neutrales Hellgrau (Säulenhintergrund, Flächen)
    static let paper = dyn(0xF6F7F9, 0x0B0B0F)        // Grund
    static let card = dyn(0xFFFFFF, 0x16171C)         // Karten

    // MARK: Schriften (iOS-Systemschrift, wächst mit der eingestellten Textgröße)
    static func text(_ size: CGFloat, _ weight: Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        .system(size: scaled(size, style), weight: weight.system)
    }
    static func title(_ size: CGFloat = 34) -> Font {
        .system(size: scaled(size, .largeTitle), weight: .semibold)
    }
    /// Messwerte: SF Pro Rounded, gleich breite Ziffern.
    static func number(_ size: CGFloat, _ weight: Weight = .semibold, relativeTo style: Font.TextStyle = .title) -> Font {
        .system(size: scaled(size, style), weight: weight.system, design: .rounded).monospacedDigit()
    }

    enum Weight {
        case regular, semibold, bold
        var system: Font.Weight {
            switch self {
            case .regular: return .regular
            case .semibold: return .semibold
            case .bold: return .bold
            }
        }
    }

    // MARK: Maße
    static let radius: CGFloat = 20
    static let border: CGFloat = 1
    static let gutter: CGFloat = 20

    private static func scaled(_ size: CGFloat, _ style: Font.TextStyle) -> CGFloat {
        UIFontMetrics(forTextStyle: style.uiKit).scaledValue(for: size)
    }

    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(rgb: dark) : UIColor(rgb: light) })
    }
}

private extension Font.TextStyle {
    var uiKit: UIFont.TextStyle {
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

private extension UIColor {
    convenience init(rgb: UInt32) {
        self.init(red: CGFloat((rgb >> 16) & 0xFF) / 255, green: CGFloat((rgb >> 8) & 0xFF) / 255,
                  blue: CGFloat(rgb & 0xFF) / 255, alpha: 1)
    }
}

/// Seitentitel im Praxisblatt-Stil (ersetzt den großen Navigationstitel).
struct PraxisTitle: View {
    let text: String
    var sub: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(text).font(Praxis.title()).foregroundStyle(Praxis.ink)
                .accessibilityAddTraits(.isHeader)
            if let sub { Text(sub).font(Praxis.text(16)).foregroundStyle(Praxis.mute) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

/// Der eine Handlungsknopf je Bildschirm (Pille im Akzent).
struct ActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Praxis.text(20, .bold, relativeTo: .headline))
            .foregroundStyle(Praxis.onAction)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(Praxis.action, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Zeile mit Beschriftung links und Wert rechts, Linie darunter (Protokollblatt).
struct LedgerRow<Trailing: View>: View {
    let label: String
    @ViewBuilder var trailing: Trailing

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(alignment: .firstTextBaseline) {
                Text(label).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                Spacer(minLength: 12)
                trailing
            }
            VStack(alignment: .leading, spacing: 4) {
                Text(label).font(Praxis.text(17)).foregroundStyle(Praxis.ink)
                trailing
            }
        }
        .frame(minHeight: 50)
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.soft).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}

/// Senkrechte mm-Hg-Skala mit eingetragenem Ziel und letztem Wert (Markenzeichen „Messsäule“).
struct MeasureColumn: View {
    let systolic: Int
    let diastolic: Int
    let target: TargetRange?
    var low = 60
    var high = 180

    var body: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let y: (Int) -> CGFloat = { v in h - CGFloat(min(max(v, low), high) - low) / CGFloat(high - low) * h }
            ZStack(alignment: .topLeading) {
                ForEach(Array(stride(from: low, through: high, by: 20)), id: \.self) { v in
                    Text("\(v)").font(Praxis.number(15, .regular, relativeTo: .footnote))
                        .foregroundStyle(Praxis.mute)
                        .frame(width: 34, alignment: .trailing)
                        .position(x: 17, y: y(v))
                }
                Path { p in
                    for v in stride(from: low, through: high, by: 5) {
                        let len: CGFloat = v % 20 == 0 ? 14 : 8
                        p.move(to: CGPoint(x: 40, y: y(v))); p.addLine(to: CGPoint(x: 40 + len, y: y(v)))
                    }
                    p.move(to: CGPoint(x: 40, y: 0)); p.addLine(to: CGPoint(x: 40, y: h))
                }
                .stroke(Praxis.ink, lineWidth: 1)
                if let target {
                    ForEach([target.systolicBelow, target.diastolicBelow], id: \.self) { v in
                        Path { p in p.move(to: CGPoint(x: 56, y: y(v))); p.addLine(to: CGPoint(x: 86, y: y(v))) }
                            .stroke(Praxis.ink, style: StrokeStyle(lineWidth: 2, dash: [4, 3]))
                    }
                }
                Rectangle().fill(Praxis.data)
                    .frame(width: 10, height: max(4, y(diastolic) - y(systolic)))
                    .position(x: 66, y: (y(systolic) + y(diastolic)) / 2)
                ForEach([systolic, diastolic], id: \.self) { v in
                    Rectangle().fill(Praxis.data).frame(width: 34, height: 4).position(x: 66, y: y(v))
                }
            }
        }
        .frame(width: 90)
        .accessibilityHidden(true)
    }
}

/// Weiße Karte mit feiner Linie (Projektstandard Design).
struct PraxisSheet<Content: View>: View {
    @ViewBuilder var content: Content

    var body: some View {
        content
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Praxis.card, in: RoundedRectangle(cornerRadius: Praxis.radius))
            .overlay(RoundedRectangle(cornerRadius: Praxis.radius).strokeBorder(Praxis.line, lineWidth: Praxis.border))
    }
}
