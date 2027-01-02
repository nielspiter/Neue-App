import SwiftUI
import UIKit
import PhotoCore

/// Papier, Tinte und ein grüner Klebestreifen. Jede Auszeichnung hat genau eine Bedeutung, auf allen Seiten:
/// sattes Grün = verdeckt (hochstehendes Ende = jetzt gefragt), Grau = verdeckt und noch nicht gefragt, heller Marker = gewusst oder aufgedeckt, rotes Kreuz = falsch,
/// durchgestrichen und blass = ausgeschlossen. Rot steht sonst nur noch für „bitte prüfen“.
enum Palette {
    static func dynamic(_ light: UInt32, _ dark: UInt32) -> Color {
        Color(uiColor: UIColor { traits in
            let hex = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                           blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
        })
    }

    /// Eingeschalteter Schalter: Tinte, im Dunkelmodus Grau, damit der weiße Knopf sichtbar bleibt.
    static let toggle = dynamic(0x14161B, 0x6F7686)
    /// Korrekturrot: nur für „falsch“ und „bitte prüfen“.
    static let red = dynamic(0xC5303A, 0xFF6B6F)
    /// Rot für Schrift (Kontrast ≥ 4,5:1 auf Karte und Seite, hell wie dunkel).
    static let redText = dynamic(0xC5303A, 0xFF8A8D)
    static let paper = dynamic(0xF6F7F9, 0x0B0C10)
    static let card = dynamic(0xFFFFFF, 0x191B21)
    static let ink = dynamic(0x14161B, 0xF3F4F8)
    static let onInk = dynamic(0xFFFFFF, 0x14161B)
    static let muted = dynamic(0x5C616C, 0xA0A5B1)
    /// Nebenzeilen der neuen Gestaltung: ruhiger als Tinte, aber auch klein gut zu lesen (Kontrast ≥ 8:1).
    static let soft = dynamic(0x3F444E, 0xCDD1DA)
    static let line = dynamic(0xE3E6EB, 0x262932)
    /// Textmarker unter aufgelösten Antworten.
    static let marker = dynamic(0xBDEACF, 0x1C4A30)

    static let margin: CGFloat = 20
    static let radius: CGFloat = 20
}

extension View {
    /// Karte: weiße Fläche, Radius 20, feine Linie, ohne Schatten.
    func bogenFeld(padding: CGFloat = 16) -> some View {
        self.padding(padding)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: Palette.radius, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: Palette.radius, style: .continuous).stroke(Palette.line, lineWidth: 1))
    }

    func bogenHintergrund() -> some View {
        background(Palette.paper.ignoresSafeArea())
    }
}

/// Hauptknopf der App in Tinte (Schwarz, im Dunkelmodus Weiß): eine einzige Hauptfarbe für Handlungen;
/// Grün bleibt den verdeckten Stellen vorbehalten.
struct InkButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        InkButton(configuration: configuration)
    }

    private struct InkButton: View {
        let configuration: ButtonStyleConfiguration
        @Environment(\.isEnabled) private var isEnabled

        var body: some View {
            configuration.label
                .font(.body.weight(.semibold))
                .multilineTextAlignment(.center)
                // Gesperrt: helle Fläche mit dunkler Schrift, damit das Wort lesbar bleibt.
                .foregroundStyle(isEnabled ? Palette.onInk : Palette.muted)
                .padding(.vertical, 8)
                .frame(maxWidth: .infinity, minHeight: 54)
                .padding(.horizontal, 20)
                .background(isEnabled ? Palette.ink : Palette.line, in: Capsule())
                .opacity(configuration.isPressed ? 0.75 : 1)
                .contentShape(Capsule())
        }
    }
}

/// Zweiter Knopf: helle Fläche mit feiner Linie.
struct PillButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.body.weight(.semibold))
            .multilineTextAlignment(.center)
            .foregroundStyle(Palette.ink)
            .padding(.vertical, 8)
            .padding(.horizontal, 12)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(Palette.card, in: RoundedRectangle(cornerRadius: 31, style: .continuous))
            .overlay(RoundedRectangle(cornerRadius: 31, style: .continuous).stroke(Palette.line, lineWidth: 1))
            .opacity(configuration.isPressed ? 0.7 : 1)
            .contentShape(Rectangle())
    }
}

extension ButtonStyle where Self == PillButtonStyle {
    static var pill: PillButtonStyle { PillButtonStyle() }
}

extension ButtonStyle where Self == InkButtonStyle {
    static var ink: InkButtonStyle { InkButtonStyle() }
}

/// Zeile „Name links, Wert rechts“, die bei großer Schrift untereinander steht (kein Umbruch mitten im Wort).
struct PairRow<Leading: View, Trailing: View>: View {
    @Environment(\.dynamicTypeSize) private var size
    @ViewBuilder let leading: () -> Leading
    @ViewBuilder let trailing: () -> Trailing

    var body: some View {
        if size.isAccessibilitySize {
            VStack(alignment: .leading, spacing: 6) { leading(); trailing() }
                .frame(maxWidth: .infinity, alignment: .leading)
        } else {
            HStack(spacing: 12) { leading(); Spacer(minLength: 8); trailing() }
        }
    }
}

/// Runder Knopf im Kopf einer Seite.
struct RoundButton: View {
    let symbol: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44)
                .background(Palette.card, in: Circle())
                .overlay(Circle().stroke(Palette.line, lineWidth: 1))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
    }
}

/// Seitentitel: groß, halbfett, eng gesetzt.
struct PageTitle: View {
    let text: String
    var size: CGFloat = 34
    @ScaledMetric(relativeTo: .largeTitle) private var scale: CGFloat = 1

    init(_ text: String, size: CGFloat = 34) {
        self.text = text
        self.size = size
    }

    var body: some View {
        Text(text.glued)
            .font(.system(size: size * min(scale, 1.45), weight: .semibold))
            .tracking(-0.4)
            .foregroundStyle(Palette.ink)
            .fixedSize(horizontal: false, vertical: true)
            .accessibilityAddTraits(.isHeader)
    }
}

/// Zeile mit Wert rechts und feiner Linie darunter; bei großer Schrift untereinander.
struct ValueRow<Value: View>: View {
    let title: String
    @ViewBuilder let value: () -> Value

    var body: some View {
        PairRow {
            Text(title).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        } trailing: {
            value()
        }
        .padding(.vertical, 4)
        .frame(minHeight: 50)
        .overlay(alignment: .bottom) { Rectangle().fill(Palette.line).frame(height: 1) }
    }
}

/// Auswahl am rechten Rand einer Zeile. Der Pfeil steht genau an der Kante; der Knopf von iOS ließe dort Luft.
struct ValueMenu<Value: Hashable, Options: View>: View {
    let title: String
    let value: String
    @Binding var selection: Value
    @ViewBuilder let options: () -> Options

    var body: some View {
        Menu {
            Picker(title, selection: $selection) { options() }
        } label: {
            HStack(spacing: 8) {
                Text(value).multilineTextAlignment(.trailing)
                Image(systemName: "chevron.up.chevron.down").font(.system(size: 13, weight: .semibold))
            }
            .foregroundStyle(Palette.muted)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityValue(value)
    }
}

extension AttributedString {
    /// Text mit Textmarker: Er liegt Zeile für Zeile genau auf den Wörtern, wie im Skript.
    static func marked(_ text: String, _ isMarked: Bool = true) -> AttributedString {
        var line = AttributedString(text.glued)
        if isMarked { line.swiftUI.backgroundColor = Palette.marker }
        return line
    }
}

extension View {
    /// Beim Rollen läuft nichts unter die Uhr.
    func topCover(_ color: Color = Palette.paper) -> some View {
        overlay(alignment: .top) { Color.clear.frame(height: 1).background(color, ignoresSafeAreaEdges: .top) }
    }

    /// Knopfbereich unten, deckend mit feiner Kante: Kein Text scheint unter dem Knopf durch.
    /// `isShown: false`: Der Knopf steht gerade im Inhalt selbst, unten bleibt nichts frei.
    func bottomArea<Content: View>(isShown: Bool = true, @ViewBuilder _ content: () -> Content) -> some View {
        let inner = content()
        return safeAreaInset(edge: .bottom, spacing: 0) {
            if isShown {
                inner
                    .padding(.horizontal, Palette.margin)
                    .padding(.top, 14)
                    .padding(.bottom, 14)
                    .frame(maxWidth: .infinity)
                    .background(Palette.paper, ignoresSafeAreaEdges: .bottom)
                    .overlay(alignment: .top) { Rectangle().fill(Palette.line).frame(height: 1) }
            }
        }
    }
}

/// Seiten in einem `NavigationStack` erfahren die Höhe der Tableiste nicht. `outer` ist der untere Rand außerhalb des Stapels;
/// was innen fehlt, wird hier frei gehalten, sonst liegt der untere Knopf hinter der Leiste.
struct AboveTabBar: ViewModifier {
    let outer: CGFloat

    func body(content: Content) -> some View {
        GeometryReader { proxy in
            content.safeAreaInset(edge: .bottom, spacing: 0) {
                Color.clear.frame(height: max(0, outer - proxy.safeAreaInsets.bottom)).allowsHitTesting(false)
            }
        }
    }
}
