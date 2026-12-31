import PhotoCore
import SwiftUI

/// Tippfläche, die sofort beim Berühren sendet und beim Festhalten alle 0,18 s wiederholt.
struct RepeatArea<Label: View>: View {
    var shape = AnyShape(Rectangle())
    /// `true` = Wiederholung.
    let action: (Bool) -> Void
    @ViewBuilder let label: (Bool) -> Label
    @Environment(\.scenePhase) private var phase
    @State private var timer: Timer?
    @State private var pressed = false

    var body: some View {
        label(pressed)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .contentShape(shape)
            .onLongPressGesture(minimumDuration: 60, maximumDistance: 40, pressing: { down in
                pressed = down
                stop()
                if down {
                    action(false)
                    timer = Timer.scheduledTimer(withTimeInterval: 0.18, repeats: true) { _ in Task { @MainActor in action(true) } }
                }
            }, perform: {})
            .onDisappear(perform: stop)
            // Im Hintergrund kommt das Loslassen nicht immer an.
            .onChange(of: phase) { _, now in if now != .active { stop(); pressed = false } }
    }

    private func stop() { timer?.invalidate(); timer = nil }
}

/// Zeichen, das sich beim Drücken 3 pt in seine Richtung bewegt.
struct NudgeSymbol: View {
    @Environment(\.accessibilityReduceMotion) private var still
    let name: String
    let size: CGFloat
    var weight: Font.Weight = .semibold
    let pressed: Bool
    var dx: CGFloat = 0
    var dy: CGFloat = 0

    var body: some View {
        Image(systemName: name)
            .font(.system(size: size, weight: weight))
            .offset(x: pressed && !still ? dx * 3 : 0, y: pressed && !still ? dy * 3 : 0)
            .opacity(pressed && still ? 0.5 : 1)
            .animation(pressed ? .easeOut(duration: 0.1) : .snappy(duration: 0.2), value: pressed)
    }
}

/// Gedrückt: die ganze Form auf 97 %; bei „Bewegung reduzieren“ nur blasser.
struct PressShrink: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Face(configuration: configuration) }

    private struct Face: View {
        @Environment(\.accessibilityReduceMotion) private var still
        let configuration: Configuration

        var body: some View {
            let on = configuration.isPressed
            configuration.label
                .scaleEffect(on && !still ? 0.97 : 1)
                .opacity(on && still ? 0.6 : 1)
                .animation(on ? .easeOut(duration: 0.1) : .snappy(duration: 0.2), value: on)
        }
    }
}

/// Freie Taste: gedrückt erscheint ein blasser Kreis dahinter.
struct PressHalo: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .background {
                Circle().fill(Palette.steer).frame(width: 64, height: 64).opacity(configuration.isPressed ? 1 : 0)
                    .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
            }
    }
}

/// Zeichen über Wort (Ecktasten, Tasten der Tastatur). Langes Drücken zeigt das Wort groß.
struct SymbolKey: View {
    @Environment(\.accessibilityDifferentiateWithoutColor) private var outlined
    /// SF-Zeichen; „123“ steht als Text.
    let symbol: String
    let word: String
    /// Für VoiceOver, wenn das Wort auf der Taste gekürzt ist.
    var spoken: String?
    var wordSize: CGFloat = 15
    var symbolSize: CGFloat = 23
    var bold = false
    var color: Color = Palette.ink
    var lines = 1
    /// Eigene Fläche; ohne sie steht die Taste frei und bekommt erst beim Drücken einen Kreis.
    var fill: Color?
    let size: CGSize
    let action: () -> Void

    private static let shape = RoundedRectangle(cornerRadius: 18, style: .circular)

    var body: some View {
        if let fill {
            key(back: fill).buttonStyle(PressShrink()).modifier(words)
        } else { key(back: .clear).buttonStyle(PressHalo()).modifier(words) }
    }

    private var words: SymbolKeyWords { SymbolKeyWords(symbol: symbol, word: word, spoken: spoken) }

    private func key(back: Color) -> some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Group {
                    if symbol == "123" { Text(verbatim: "123").font(.system(size: symbolSize - 2, weight: .semibold)) } else {
                        Image(systemName: symbol).font(.system(size: symbolSize, weight: .medium))
                    }
                }
                .frame(height: max(26, symbolSize + 3))
                Text(word).font(.system(size: wordSize, weight: bold ? .semibold : .medium))
                    .multilineTextAlignment(.center).lineLimit(lines).minimumScaleFactor(0.7)
            }
            .foregroundStyle(color)
            // Dürfen Wörter umbrechen, stehen alle Zeichen der Reihe trotzdem gleich hoch.
            .padding(.top, lines > 1 ? 6 : 0)
            .frame(width: size.width, height: size.height, alignment: lines > 1 ? .top : .center)
            .background(back, in: Self.shape)
            .overlay { if outlined && fill != nil { Self.shape.strokeBorder(Palette.rim, lineWidth: 1.5) } }
            .contentShape(Rectangle())
        }
    }
}

/// Was VoiceOver und langes Drücken zu einer `SymbolKey` sagen.
private struct SymbolKeyWords: ViewModifier {
    let symbol: String
    let word: String
    let spoken: String?

    func body(content: Content) -> some View {
        content
            .accessibilityLabel(spoken ?? word)
            .accessibilityShowsLargeContentViewer {
                if symbol == "123" { Text(word) } else { Label(word, systemImage: symbol) }
            }
    }
}

/// Hauptknopf: blaue Pille, höchstens einer je Zustand. Gesperrt: neutral.
struct MainButton: View {
    @Environment(\.isEnabled) private var on
    @Environment(\.dynamicTypeSize) private var size
    let title: String
    var height: CGFloat = 60
    /// Größte Schrift: einzeilig, höchstens so groß.
    var most: CGFloat?
    let action: () -> Void

    /// Auf 320 pt breiten iPhones bleiben zwischen Seitenrand und Knopfrand 232 pt.
    static func room(_ screen: CGFloat) -> CGFloat { min(screen, 480) - 88 }

    var body: some View {
        let room = Self.room(Screen.size.width), full = StyleFont.points(17)
        let points = most.map { Fit.size([title], in: room, min(full, $0), least: 0.6) } ?? full
        let words = Fit.name(title, points, in: room)
        Button(action: action) {
            Text(words).font(.system(size: points, weight: .semibold))
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.horizontal, 20).padding(.vertical, size.isAccessibilitySize ? 14 : 8)
                .frame(maxWidth: .infinity, minHeight: height)
                .foregroundStyle(on ? Palette.onBlue : Palette.sub)
                .background(on ? Palette.blue : Palette.neutral, in: RoundedRectangle(cornerRadius: 30, style: .circular))
                .contentShape(RoundedRectangle(cornerRadius: 30, style: .circular))
        }
        .buttonStyle(PressShrink())
    }
}

/// „Einstellungen öffnen“: der Weg zu den Erlaubnissen von Zapuno. `quiet`: als Text, wo schon ein Hauptknopf steht.
struct SettingsButton: View {
    @Environment(\.openURL) private var openURL
    var quiet = false
    var most: CGFloat?
    /// Darf der Tipp gerade zählen?
    var allows: () -> Bool = { true }

    var body: some View {
        let title = CoreText.current("capture.openSettings")
        if quiet { TextButton(title: title, most: most, action: open) } else { MainButton(title: title, most: most, action: open) }
    }

    private func open() {
        if allows(), let url = URL(string: UIApplication.openSettingsURLString) { openURL(url) }
    }
}

/// Zweiter Weg: nur blauer Text.
struct TextButton: View {
    let title: String
    /// Größte Schrift: einzeilig, höchstens so groß.
    var most: CGFloat?
    let action: () -> Void

    var body: some View {
        let full = StyleFont.points(17), points = most.map { Fit.size([title], in: min(Screen.size.width, 480) - 48, min(full, $0), least: 0.6) } ?? full
        Button(action: action) {
            Text(title).font(.system(size: points, weight: .semibold)).foregroundStyle(Palette.blue)
                .multilineTextAlignment(.center)
                .frame(maxWidth: .infinity, minHeight: 48)
                .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
    }
}

/// Zeile einer Liste: Zeichen (freiwillig), Wort, Wert, Pfeil, Linie darunter.
struct RowButton: View {
    var symbol: String?
    let title: String
    var value: String?
    var weight: Font.Weight = .medium
    var color: Color = Palette.ink
    var height: CGFloat = 56
    var arrow = true
    var line = true
    /// Größer wird das Wort nie.
    var most = CGFloat.infinity
    let action: () -> Void

    var body: some View {
        Button(action: action) { RowFace(symbol: symbol, title: title, value: value, weight: weight, color: color, height: height, arrow: arrow, line: line, most: most) }
            .buttonStyle(PressShrink())
    }
}

struct RowFace: View {
    @Environment(\.dynamicTypeSize) private var size
    var symbol: String?
    let title: String
    var value: String?
    var weight: Font.Weight = .medium
    var color: Color = Palette.ink
    var height: CGFloat = 56
    var arrow = true
    var line = true
    var most = CGFloat.infinity

    /// Größte Schrift auf 320 pt: Ein langes Wort („Typenschild“) macht die Zeile etwas kleiner, statt mitten im Wort zu reißen.
    static func points(_ title: String, _ base: CGFloat, screen: CGFloat, symbol: Bool, arrow: Bool) -> CGFloat {
        let room = min(screen, 480) - 48 - (symbol ? 40 : 0) - (arrow ? 40 : 0)
        return Fit.size(title.split(separator: " ").map(String.init), in: room, base, least: 0.6)
    }

    var body: some View {
        let points = Self.points(title, min(StyleFont.points(17), most), screen: Screen.size.width, symbol: symbol != nil, arrow: arrow)
        // Große Schrift: Der Wert steht unter dem Wort, sonst bliebe für beide zu wenig Platz.
        let stack = size.isAccessibilitySize ? AnyLayout(VStackLayout(alignment: .leading, spacing: 2)) : AnyLayout(HStackLayout(spacing: 12))
        HStack(spacing: 14) {
            if let symbol { Image(systemName: symbol).font(.system(size: 20)).frame(width: 26).accessibilityHidden(true) }
            stack {
                Text(title).font(.system(size: points, weight: weight)).foregroundStyle(color)
                if !size.isAccessibilitySize { Spacer(minLength: 0) }
                if let value { Text(value).font(StyleFont.text(17)).foregroundStyle(Palette.sub) }
            }
            .multilineTextAlignment(.leading)
            Spacer(minLength: 0)
            if arrow { Image(systemName: "chevron.right").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.sub).accessibilityHidden(true) }
        }
        .foregroundStyle(color)
        .padding(.vertical, 8)
        .frame(minHeight: height)
        .overlay(alignment: .bottom) { if line { Rectangle().fill(Palette.line).frame(height: 1) } }
        .contentShape(Rectangle())
    }
}

/// Kreuz zum Schließen bzw. Pfeil zurück, 44 pt.
struct CloseButton: View {
    var symbol = "xmark"
    var label = "plus.close"
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: symbol).font(.system(size: 20, weight: .medium)).foregroundStyle(Palette.ink)
                .frame(width: 44, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(PressHalo())
        .accessibilityLabel(T(label))
    }
}

/// Seitentitel links, Schließen rechts.
struct PageHead: View {
    @Environment(\.dynamicTypeSize) private var size
    let title: String
    /// Auch bei größter Schrift in einer Zeile: für Seiten, die den Platz darunter brauchen.
    var oneLine = false
    let onClose: () -> Void

    private static func room(_ screen: CGFloat) -> CGFloat { screen - 48 - 44 + 10 - 8 }
    static func single(_ title: String, _ base: CGFloat, screen: CGFloat) -> CGFloat {
        Fit.size([title], in: room(screen), min(base, screen < 360 ? 28 : 44), least: 0.5)
    }

    /// Bei normaler Schrift bleibt der Titel in einer Zeile; nur wo er auch in 24 pt nicht passt, bricht er um.
    private var points: CGFloat {
        let base = StyleFont.titlePoints()
        guard !size.isAccessibilitySize else { return oneLine ? Self.single(title, base, screen: Screen.size.width) : base }
        let one = Fit.size([title], in: Self.room(Screen.size.width), base, least: 0.1)
        return one >= 23 ? one : base
    }

    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text(title).font(.system(size: points, weight: .semibold)).foregroundStyle(Palette.ink)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, minHeight: oneLine && size.isAccessibilitySize ? 44 : nil, alignment: .leading)
                .accessibilityAddTraits(.isHeader)
            CloseButton(action: onClose).padding(.trailing, -10)
        }
        .padding(.leading, 24).padding(.trailing, 24)
        .padding(.top, 4)
    }
}

/// Fehler: Kreuz und Satz.
struct FaultLine: View {
    let text: String

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 12) {
            Image(systemName: "xmark").font(.system(size: 17, weight: .bold)).foregroundStyle(Palette.bad).accessibilityHidden(true)
            Text(text).font(StyleFont.text(17)).foregroundStyle(Palette.ink).fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
