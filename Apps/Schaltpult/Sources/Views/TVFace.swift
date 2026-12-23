import SwiftUI

/// Der gezeichnete Fernseher: die einzige Stimme der App. Anzeige, nie Taste.
/// Er zeigt nur, was Zapuno gesendet oder der Fernseher gemeldet hat; in Ruhe die drei Formen, nie ein Programm.
struct TVFace: View {
    @Environment(TVStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var still
    let size: CGSize
    /// Schrift für bis zu 5 Zeichen; daraus folgen alle anderen.
    let echo: CGFloat
    let mark: CGFloat
    /// Die Seite wartet selbst auf eine Antwort (Apps laden).
    var busy = false
    /// Kurze Fehler stehen hier, wenn daneben kein Platz ist (kleines iPhone).
    var showsNote = false

    /// Weg des Pfeils bzw. des zusammenfallenden Bildes: 0 = Anfang, 1 = Ende.
    @State private var way = 1.0

    private var isWaiting: Bool { busy || store.isWaiting }
    private var link: TVStore.Link { isWaiting ? .ready : store.link }

    var body: some View {
        TVDrawing(size: size, color: link == .ready && !isDark ? Palette.ink : Palette.sub) {
            content.padding(.horizontal, 5)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background { screen.clipShape(RoundedRectangle(cornerRadius: size.height * 0.19, style: .continuous)) }
        }
            .onChange(of: store.echoes) { _, _ in react() }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(words)
    }

    /// Ausgeschaltet: grau, und das Wort „Aus“ bleibt stehen.
    private var isDark: Bool { link == .ready && !isWaiting && store.looksOff }

    /// Farbe der Antwort: nur, solange eine gesendete Taste zu sehen ist.
    private var tint: TVStore.Tint? { isWaiting || link != .ready || store.echo == nil ? nil : store.tint }

    /// Farbe der Schrift auf der Antwort.
    private var ink: Color {
        switch tint {
        case .steer: Palette.onEchoSteer
        case .channel, .tone: Palette.onEcho
        case nil: isDark ? Palette.sub : Palette.ink
        }
    }

    /// Der Bildschirm füllt sich in der Farbe der Taste, beim Ton von unten bis zur gemeldeten Lautstärke.
    @ViewBuilder private var screen: some View {
        if let tint {
            ZStack(alignment: .bottom) {
                switch tint {
                case .channel: Palette.echoChannel
                case .steer: Palette.echoSteer
                case .tone:
                    Palette.echoRest
                    Palette.echoTone.frame(height: size.height * level).animation(still ? nil : .easeOut(duration: 0.15), value: level)
                }
            }
            .transition(leave)
        }
    }

    private var leave: AnyTransition { still ? .identity : .asymmetric(insertion: .identity, removal: .opacity.animation(.easeOut(duration: 0.3))) }

    /// Pegel 0…1; ohne gemeldete Zahl und bei „stumm“ ganz gefüllt.
    private var level: CGFloat {
        if case .volume(let v) = store.echo, !v.muted { return v.share }
        return 1
    }

    private var words: String {
        if isWaiting { return T("tv.waiting") }
        switch link {
        case .silent: return T("tv.silent") + ". " + T("tv.silent.sub")
        case .unpaired: return T("tv.repair") + ". " + T("tv.repair.sub")
        case .ready where isDark: return T("key.power")
        case .ready: return store.shown ?? store.note.map { T($0.messageKey) } ?? T("a11y.tv.ready")
        }
    }

    @ViewBuilder private var content: some View {
        if isWaiting { small(T("tv.waiting")) } else {
            switch link {
            case .silent: small(T("tv.silent"))
            case .unpaired: small(T("tv.repair"))
            case .ready: answer
            }
        }
    }

    @ViewBuilder private var answer: some View {
        if isDark && store.echo == nil { word(T("key.power")) } else if let e = store.echo {
            view(for: e).id(store.echoes)
                .transition(.asymmetric(insertion: .opacity.animation(.easeOut(duration: 0.15)), removal: .identity))
        } else if showsNote, let n = store.note {
            Text(T(n.messageKey)).font(.system(size: 15, weight: .medium)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.7)
        } else {
            RestMark(height: mark).transition(.opacity.animation(.easeIn(duration: 0.3)))
        }
    }

    @ViewBuilder private func view(for e: TVStore.Echo) -> some View {
        switch e {
        case .volume(let v):
            if v.muted {
                Image(systemName: "speaker.slash").font(.system(size: echo * 0.85, weight: .semibold)).foregroundStyle(ink)
            } else { word("\(v.level)") }
        case .text(let s): word(s)
        case .arrow(let key): arrow(key)
        case .off:
            // Das Bild fällt zu einer Linie zusammen, dann steht dort „Aus“.
            ZStack {
                Capsule().fill(Palette.ink)
                    .frame(width: size.width * (0.8 - 0.5 * way), height: 2.5 + (size.height * 0.6) * (1 - way))
                    .opacity(way < 1 && !still ? 1 : 0)
                word(T("key.power")).opacity(way < 1 && !still ? 0 : 1)
            }
        }
    }

    private func word(_ text: String) -> some View {
        let e = EchoText(text, size: echo)
        return Text(e.lines.joined(separator: "\n"))
            .font(.system(size: e.size, weight: .semibold)).monospacedDigit()
            .foregroundStyle(ink)
            .multilineTextAlignment(.center).lineLimit(e.lines.count).minimumScaleFactor(0.6)
    }

    /// „Keine Verbindung“, „Bitte neu koppeln“, „Verbinden …“.
    private func small(_ text: String) -> some View {
        Text(text).font(.system(size: echo >= 40 ? 20 : (echo >= 32 ? 17 : 16), weight: .semibold))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.6)
    }

    private func arrow(_ key: TVKey) -> some View {
        let look: (name: String, x: Double, y: Double) = switch key {
        case .up: ("chevron.up", 0, -1)
        case .down: ("chevron.down", 0, 1)
        case .left: ("chevron.left", -1, 0)
        default: ("chevron.right", 1, 0)
        }
        let slide = still ? 0 : (1 - way)
        return Image(systemName: look.name).font(.system(size: echo * 0.9, weight: .semibold)).foregroundStyle(ink)
            .offset(x: -look.x * slide * size.width * 0.35, y: -look.y * slide * size.height * 0.35)
    }

    private func react() {
        guard !still else { return }
        way = 0
        withAnimation(.easeOut(duration: store.echo == .off ? 0.3 : 0.35)) { way = 1 }
    }
}

/// Wie ein Wort in den kleinen Fernseher passt: bis 5 Zeichen groß, sonst kleiner und an der Lücke umbrochen.
struct EchoText: Equatable {
    let lines: [String]
    let size: CGFloat

    init(_ text: String, size big: CGFloat) {
        guard text.count > 5 else { lines = [text]; size = big; return }
        let words = text.split(separator: " ").map(String.init)
        var best = [text]
        // Die Lücke, bei der die längere Zeile am kürzesten ist.
        for i in words.indices.dropFirst() {
            let two = [words[..<i].joined(separator: " "), words[i...].joined(separator: " ")]
            if (two.map(\.count).max() ?? 0) < (best.map(\.count).max() ?? 0) { best = two }
        }
        lines = best
        let long = (best.map(\.count).max() ?? 0) > 8
        size = big >= 40 ? (long ? 21 : 24) : 17
    }
}
