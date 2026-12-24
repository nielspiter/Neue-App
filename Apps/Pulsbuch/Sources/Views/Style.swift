import SwiftUI
import UIKit
import PhotoCore

/// Zentrale Stil-Werte nach Projektstandard Design (koordination/DESIGN_STANDARD.md, Inhaber 14.12. 23:25): kühl-heller Grund,
/// weiße Karten mit feiner Linie, SF Pro (Zahlen SF Pro Rounded), Pillen-Knopf, EIN Akzent „Himbeere“ (abgestimmt mit Astra,
/// Runde 3). Gefüllt in Himbeere ist je Seite nur der eine Hauptknopf (Blindprüfung D3, D4). Alle Bildschirme holen Farben,
/// Schriften und Linien nur von hier.
enum Praxis {
    // MARK: Farben (hell / dunkel)
    static let ink = dyn(0x111827, 0xF3F4F6)          // Schrift
    static let mute = dyn(0x4B5563, 0xB4BAC4)         // Nebenschrift (dunkler für 50+, Blindtest 15.12.)
    static let accent = dyn(0xC2255C, 0xFF6B9B)       // Himbeere = Bedienung und Auswahl (Astra Runde 3, Änderung 1)
    static let action = dyn(0xC2255C, 0xFF6B9B)       // Hauptknopf (Pille) in Himbeere
    static let onAction = dyn(0xFFFFFF, 0x1A0710)
    /// Aufgezeichnete Daten im Diagramm: neutral, nie Akzent, damit nichts nach Befund aussieht.
    static let data = dyn(0x374151, 0xD1D5DB)         // morgens
    static let dusk = dyn(0x93A4BC, 0x6F8098)         // abends
    static let faint = dyn(0xC9D1DB, 0x3C424D)        // andere Zeiten, frühere Messungen auf der Säule
    static let zone = dyn(0xEAF1F7, 0x1B2430)         // Zielbereich
    static let line = dyn(0xE3E6EB, 0x2A2B31)         // feine Linien
    static let soft = dyn(0xE9EDF2, 0x26272D)         // neutrales Hellgrau (Auswahl, Flächen)
    static let paper = dyn(0xF6F7F9, 0x0B0B0F)        // Grund
    static let card = dyn(0xFFFFFF, 0x16171C)         // Karten
    static let chosen = dyn(0xFFFFFF, 0x3A3C45)       // gewählte Antwort in einer Auswahlreihe

    // MARK: Schriften (iOS-Systemschrift, wächst mit der eingestellten Textgröße, `max` hält einzelne Wörter ganz)
    static func text(_ size: CGFloat, _ weight: Weight = .regular, relativeTo style: Font.TextStyle = .body, max: CGFloat = .infinity) -> Font {
        .system(size: min(scaled(size, style), max), weight: weight.system)
    }
    static func title(_ size: CGFloat = 34) -> Font {
        .system(size: min(scaled(size, .largeTitle), 44), weight: .semibold)
    }
    /// Messwerte: SF Pro Rounded, gleich breite Ziffern.
    static func number(_ size: CGFloat, _ weight: Weight = .semibold, relativeTo style: Font.TextStyle = .title, max: CGFloat = .infinity) -> Font {
        .system(size: min(scaled(size, style), max), weight: weight.system, design: .rounded).monospacedDigit()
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

/// Der eine Handlungsknopf je Bildschirm (Pille im Akzent). Gesperrt: graue Fläche, das Wort bleibt gut lesbar.
struct ActionButtonStyle: ButtonStyle {
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Praxis.text(19, .semibold, relativeTo: .headline, max: 32))
            .multilineTextAlignment(.center)
            .foregroundStyle(isEnabled ? Praxis.onAction : Praxis.mute)
            .padding(.horizontal, 20)
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, minHeight: 56)
            .background(isEnabled ? Praxis.action : Praxis.soft, in: Capsule())
            .opacity(configuration.isPressed ? 0.8 : 1)
    }
}

/// Leiser Textknopf in der Akzentfarbe mit ausreichend großer Tippfläche.
struct QuietButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Praxis.text(17, .semibold))
            .multilineTextAlignment(.leading)
            .foregroundStyle(Praxis.accent)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

/// Auswahl als Wörter in einer Reihe, das gewählte mit Unterstrich. Passt die Reihe nicht, bricht sie um.
struct UnderlineTabs<Item: Hashable>: View {
    let items: [Item]
    let title: (Item) -> String
    @Binding var selection: Item

    var body: some View {
        FlowLayout(spacing: 20) {
            ForEach(items, id: \.self) { item in
                let on = item == selection
                Button { selection = item } label: {
                    Text(title(item))
                        .font(Praxis.text(17, on ? .semibold : .regular))
                        .foregroundStyle(on ? Praxis.ink : Praxis.mute)
                        .frame(minHeight: 42)
                        .overlay(alignment: .bottom) {
                            Rectangle().fill(on ? Praxis.accent : Color.clear).frame(height: 2)
                        }
                        .frame(minHeight: 44)
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .accessibilityAddTraits(on ? .isSelected : [])
            }
        }
    }
}

/// Zeile mit Beschriftung links und Wert rechts, Linie darunter. Passt beides nicht nebeneinander, steht der Wert darunter.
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
            .padding(.vertical, 8)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minHeight: 50)
        .overlay(alignment: .bottom) { Rectangle().fill(Praxis.line).frame(height: 1) }
        .accessibilityElement(children: .combine)
    }
}

/// Senkrechte mmHg-Skala: Zielbereich als Fläche, frühere Messungen als blasse Striche, die neueste farbig (Markenzeichen).
/// Eine neue Messung wächst einmal von unten nach oben.
struct MeasureColumn: View {
    struct Stroke: Equatable {
        var systolic: Int
        var diastolic: Int
    }

    /// Älteste zuerst, die letzte ist die aktuelle.
    let strokes: [Stroke]
    let target: TargetRange?
    /// Wechselt dieser Wert, wächst der letzte Strich neu.
    var trigger: Date?

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var grown: CGFloat = 1

    /// Skala mindestens 60 bis 180, bei höheren oder tieferen Werten weiter, damit kein Strich am Rand abgeschnitten wird.
    static func scale(_ strokes: [Stroke]) -> ClosedRange<Int> {
        let top = strokes.map(\.systolic).max() ?? 180
        let bottom = strokes.map(\.diastolic).min() ?? 60
        let high = max(180, (top + 19) / 20 * 20)
        let low = min(60, bottom / 20 * 20)
        return low...high
    }

    var body: some View {
        GeometryReader { geo in
            let scale = Self.scale(strokes)
            ZStack(alignment: .topLeading) {
                if let target { zone(target, scale, geo.size) }
                axis(scale, geo.size.height)
                marks(scale, geo.size)
            }
        }
        .accessibilityHidden(true)
        .onChange(of: trigger) { old, new in
            guard !reduceMotion, old != nil, new != nil else { return }
            grown = 0
            withAnimation(.easeOut(duration: 0.6).delay(0.35)) { grown = 1 }
        }
    }

    private func y(_ value: Int, _ scale: ClosedRange<Int>, _ height: CGFloat) -> CGFloat {
        let share = CGFloat(value - scale.lowerBound) / CGFloat(scale.upperBound - scale.lowerBound)
        return height - share * height
    }

    private func zone(_ target: TargetRange, _ scale: ClosedRange<Int>, _ size: CGSize) -> some View {
        let top = y(min(target.systolicBelow, scale.upperBound), scale, size.height)
        let lower = y(max(target.diastolicBelow, scale.lowerBound), scale, size.height)
        return ZStack(alignment: .topLeading) {
            Rectangle().fill(Praxis.zone)
                .frame(width: max(size.width - 40, 0), height: size.height - top)
                .offset(x: 40, y: top)
            ForEach([top, lower], id: \.self) { line in
                Path { path in
                    path.move(to: CGPoint(x: 40, y: line))
                    path.addLine(to: CGPoint(x: size.width, y: line))
                }
                .stroke(Praxis.mute, style: StrokeStyle(lineWidth: 1, dash: [3, 3]))
            }
        }
    }

    private func axis(_ scale: ClosedRange<Int>, _ height: CGFloat) -> some View {
        ZStack(alignment: .topLeading) {
            ForEach(Array(stride(from: scale.lowerBound, through: scale.upperBound, by: 20)), id: \.self) { value in
                Text(verbatim: "\(value)")
                    .font(Praxis.number(13, .regular, relativeTo: .footnote, max: 15))
                    .foregroundStyle(Praxis.mute)
                    .frame(width: 32, alignment: .trailing)
                    .position(x: 16, y: y(value, scale, height))
            }
            Path { path in
                path.move(to: CGPoint(x: 40, y: 0))
                path.addLine(to: CGPoint(x: 40, y: height))
                for value in stride(from: scale.lowerBound, through: scale.upperBound, by: 10) {
                    let length: CGFloat = value % 20 == 0 ? 8 : 5
                    path.move(to: CGPoint(x: 40, y: y(value, scale, height)))
                    path.addLine(to: CGPoint(x: 40 + length, y: y(value, scale, height)))
                }
            }
            .stroke(Praxis.faint, lineWidth: 1)
        }
    }

    private func marks(_ scale: ClosedRange<Int>, _ size: CGSize) -> some View {
        let left: CGFloat = 56
        let step = strokes.count > 1 ? (size.width - left - 12) / CGFloat(strokes.count - 1) : 0
        return ZStack(alignment: .topLeading) {
            ForEach(strokes.indices, id: \.self) { index in
                let isLast = index == strokes.count - 1
                let top = y(strokes[index].systolic, scale, size.height)
                let bottom = y(strokes[index].diastolic, scale, size.height)
                let width: CGFloat = isLast ? 14 : 6
                Capsule()
                    .fill(isLast ? Praxis.accent : Praxis.faint)
                    .frame(width: width, height: max(width, bottom - top))
                    .scaleEffect(x: 1, y: isLast ? grown : 1, anchor: .bottom)
                    .position(x: strokes.count > 1 ? left + step * CGFloat(index) : size.width / 2 + 20, y: (top + bottom) / 2)
            }
        }
    }
}

/// Bild der Begrüßung: die Säule mit erfundenen Beispielwerten.
struct WelcomeColumn: View {
    var body: some View {
        MeasureColumn(strokes: [
            .init(systolic: 141, diastolic: 89), .init(systolic: 136, diastolic: 86), .init(systolic: 138, diastolic: 84),
            .init(systolic: 133, diastolic: 85), .init(systolic: 135, diastolic: 82), .init(systolic: 129, diastolic: 80),
            .init(systolic: 132, diastolic: 83)
        ], target: nil)
        .frame(width: 240, height: 190)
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
