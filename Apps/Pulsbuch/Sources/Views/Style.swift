import SwiftUI
import UIKit

/// Zentrale Stil-Werte des Grundstils „Praxisblatt“ (Design-Abstimmung Claude ⇄ Astra, 14.12.2026,
/// `entwuerfe/abstimmung.md`). Alle Bildschirme holen Farben, Schriften und Linien nur von hier, damit ein
/// späterer Wechsel des Grundstils (z. B. „Quecksilbersäule“ aus `entwuerfe/c/`) ohne Umbau der Abläufe geht.
enum Praxis {
    // MARK: Farben (hell / dunkel)
    static let ink = dyn(0x1B2330, 0xEEF2F5)          // Schrift
    static let mute = dyn(0x4F5A68, 0xA9B4BF)         // Nebenschrift (Kontrast ≥ 4,5:1)
    static let accent = dyn(0x1D5E73, 0x7FC3D6)       // Kopierstift-Grünblau: Linien, aktiver Reiter, Säule
    static let action = Color(hex: 0xE0B000)          // Senf: nur die eine Handlung je Bildschirm
    static let onAction = Color(hex: 0x1B2330)
    static let line = dyn(0x9DB3BF, 0x3D4B55)         // Tabellenlinien
    static let soft = dyn(0xE3EAEE, 0x26313A)         // Zielband, Flächen
    static let paper = dyn(0xFFFFFF, 0x12181E)        // Grund
    static let card = dyn(0xF6F8FA, 0x1A222A)         // abgesetzte Blätter

    // MARK: Schriften (gebündelt, OFL; fällt bei Fehlen still auf die Systemschrift zurück)
    /// Fließtext und Knöpfe: Public Sans.
    static func text(_ size: CGFloat, _ weight: Weight = .regular, relativeTo style: Font.TextStyle = .body) -> Font {
        .custom(weight.publicSans, size: size, relativeTo: style)
    }
    /// Seitentitel: Courier Prime (Schreibmaschine wie auf dem Protokollblatt), nur für Titel.
    static func title(_ size: CGFloat = 34) -> Font {
        .custom("CourierPrime-Bold", size: size, relativeTo: .largeTitle)
    }
    /// Messwerte: Azeret Mono, gleich breite Ziffern.
    static func number(_ size: CGFloat, _ weight: Weight = .bold, relativeTo style: Font.TextStyle = .title) -> Font {
        .custom(weight.azeret, size: size, relativeTo: style)
    }

    enum Weight {
        case regular, semibold, bold
        var publicSans: String {
            switch self {
            case .regular: return "PublicSans-Regular"
            case .semibold: return "PublicSans-SemiBold"
            case .bold: return "PublicSans-Bold"
            }
        }
        var azeret: String {
            switch self {
            case .regular: return "AzeretMono-Regular"
            case .semibold: return "AzeretMono-SemiBold"
            case .bold: return "AzeretMono-Bold"
            }
        }
    }

    // MARK: Maße
    static let radius: CGFloat = 2
    static let border: CGFloat = 2
    static let gutter: CGFloat = 18

    private static func dyn(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { $0.userInterfaceStyle == .dark ? UIColor(rgb: dark) : UIColor(rgb: light) })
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

/// Der eine Handlungsknopf je Bildschirm (Senf, breit, eckig).
struct ActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Praxis.text(20, .bold, relativeTo: .headline))
            .foregroundStyle(Praxis.onAction)
            .frame(maxWidth: .infinity, minHeight: 58)
            .background(Praxis.action, in: RoundedRectangle(cornerRadius: Praxis.radius))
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
                    Text("\(v)").font(Praxis.number(13, .regular, relativeTo: .caption))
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
                Rectangle().fill(Praxis.accent)
                    .frame(width: 10, height: max(4, y(diastolic) - y(systolic)))
                    .position(x: 66, y: (y(systolic) + y(diastolic)) / 2)
                ForEach([systolic, diastolic], id: \.self) { v in
                    Rectangle().fill(Praxis.accent).frame(width: 34, height: 4).position(x: 66, y: y(v))
                }
            }
        }
        .frame(width: 90)
        .accessibilityHidden(true)
    }
}

/// Abgesetztes Blatt mit Kontur statt runder Schattenkarte.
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
