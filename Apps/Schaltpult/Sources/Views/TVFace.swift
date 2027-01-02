import SwiftUI

/// Der gezeichnete Fernseher: die einzige Stimme der App. Anzeige, nie Taste.
/// Er zeigt nur, was Zapuno gesendet oder der Fernseher gemeldet hat; in Ruhe ein Zeichen oder seinen Namen, nie ein Programm.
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
    /// VoiceOver: Der Fernseher sagt „Am Fernseher einschalten“ mit. Nur wo der Satz nicht daneben schon vorgelesen wird.
    var saysTurnOn = false
    /// Pult: „Keine Verbindung“ und „Bitte neu koppeln“ stehen groß darunter (`ConnectionNotice`), hier nur das Zeichen dazu.
    var onlyMarksFault = false
    /// Ein Wort ist noch auf dem Weg hierher (Apps): Die Fläche füllt sich schon, das Wort folgt.
    var incoming = false

    /// In Ruhe steht der Name des Fernsehers da; wo er schon daneben steht, die drei Formen.
    var showsName = false
    /// Pult: Der Name steht schon in der Kopfzeile. In Ruhe ist hier nur das schlichte Wiedergabe-Zeichen.
    var showsPlay = false

    @Environment(\.colorScheme) private var scheme

    /// Weg des Pfeils: 0 = Anfang, 1 = Ende.
    @State private var way = ShotArgs.way
    /// Das Bild geht aus wie bei der Röhre: Bild, Linie, Punkt, Wort. Beim Einschalten rückwärts.
    enum Tube { case picture, line, dot, word }
    @State private var tube = ShotArgs.tube
    @State private var fall: Task<Void, Never>?

    private var isWaiting: Bool { busy || store.isWaiting }
    private var link: TVStore.Link { isWaiting ? .ready : store.link }

    var body: some View {
        TVDrawing(size: size, line: isWide ? 3 : (scheme == .dark ? 2 : 2.5), color: link == .ready && !isDark ? Palette.tvEdge : Palette.sub) {
            content.padding(.horizontal, Self.air)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .background { screen.clipShape(RoundedRectangle(cornerRadius: size.height * 0.19, style: .continuous)) }
        }
            .onChange(of: store.echoes) { _, _ in react() }
            .onDisappear { fall?.cancel(); tube = ShotArgs.tube }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(words)
    }

    /// Seitlicher Rand der Wörter. Was den ganzen Bildschirm braucht, nimmt ihn zurück: Sonst ragte die Farbe über den Rahmen.
    private static let air: CGFloat = 5

    /// Groß als Bühne (Apps): Namen stehen in einer Zeile.
    private var isWide: Bool { size.width >= 200 }

    /// Ausgeschaltet: grau, und das Wort „Aus“ bleibt stehen.
    private var isDark: Bool { link == .ready && !isWaiting && store.looksOff }

    /// Farbe der Antwort: nur, solange eine gesendete Taste zu sehen ist.
    private var tint: TVStore.Tint? { isWaiting || link != .ready || store.echo == nil ? nil : store.tint }

    /// Farbe der Schrift auf der Antwort.
    private var ink: Color {
        if let tint { EchoLook.ink(tint, store.echo) } else { isDark ? Palette.sub : Palette.ink }
    }

    /// Der Fernseher hat „stumm“ gemeldet: Das Zeichen bleibt stehen, andere Antworten überdecken es nur kurz.
    private var restsMuted: Bool { !isWaiting && link == .ready && store.isMuted && store.echo == nil && !(showsNote && store.note != nil) }

    /// Der Bildschirm füllt sich in der Farbe der Taste, beim Ton von unten bis zur gemeldeten Lautstärke.
    @ViewBuilder private var screen: some View {
        if restsMuted { Palette.mute } else if let tint {
            EchoScreen(tint: tint, echo: store.echo, height: size.height, animates: !still).transition(leave)
        }
    }

    private var leave: AnyTransition { still ? .identity : .asymmetric(insertion: .identity, removal: .soft(.easeOut(duration: 0.3))) }

    /// Beim Umschalten steht der Schirm schon in seiner Farbe: Nur die Namen bewegen sich.
    private func arrive(_ e: TVStore.Echo) -> AnyTransition {
        if case .station = e, !still { return .identity }
        return .asymmetric(insertion: .soft(.easeOut(duration: still ? 0.2 : 0.15)), removal: .identity)
    }

    private var words: String {
        if isWaiting { return T("tv.waiting") }
        switch link {
        case .silent: return T("tv.silent") + ". " + store.silentSub
        case .unpaired: return T("tv.repair") + ". " + T("tv.repair.sub")
        case .ready where isDark: return store.needsTurnOn && saysTurnOn ? T("key.power") + ". " + T("tv.turnOn") : T("key.power")
        case .ready: return store.shown ?? store.note.map { T($0.messageKey) } ?? T(store.isMuted ? "key.mute" : "a11y.tv.ready")
        }
    }

    @ViewBuilder private var content: some View {
        if isWaiting { small(T("tv.waiting")) } else {
            switch link {
            case .silent: if onlyMarksFault { fault("wifi.slash") } else { small(T("tv.silent")) }
            case .unpaired: if onlyMarksFault { fault("link") } else { small(T("tv.repair")) }
            case .ready: answer
            }
        }
    }

    @ViewBuilder private var answer: some View {
        if isDark && store.echo == nil { word(T("key.power")) } else if let e = store.echo {
            view(for: e).id(store.echoes)
                .transition(arrive(e))
        } else if showsNote, let n = store.note {
            Text(T(n.messageKey)).font(.system(size: 15, weight: .medium)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.7)
        } else if restsMuted {
            Image(systemName: "speaker.slash").font(.system(size: echo, weight: .semibold)).foregroundStyle(Palette.onMute)
        } else if showsPlay {
            Image(systemName: "play.fill").font(.system(size: mark, weight: .semibold)).foregroundStyle(Palette.ink)
                .transition(.soft(.easeIn(duration: 0.3)))
        } else if let name = restName {
            word(name).transition(.soft(.easeIn(duration: 0.3)))
        } else {
            RestMark(height: mark).transition(.soft(.easeIn(duration: 0.3)))
        }
    }

    @ViewBuilder private func view(for e: TVStore.Echo) -> some View {
        switch e {
        case .volume(let v):
            if v.muted { Image(systemName: "speaker.slash").font(.system(size: echo * 0.85, weight: .semibold)).foregroundStyle(ink) } else {
                LevelText(share: v.share, size: size, animates: !still) { word("\(v.level)", $0) }.padding(.horizontal, -Self.air)
            }
        case .text(let s): word(s).opacity(incoming ? 0 : 1)
        case .arrow(let key): arrow(key)
        case .off: tubeView(T("key.power"))
        case .on: tubeView(T("key.powerOn"))
        case .station(let from, let to, let up): StationSlide(size: size, up: up, way: way) { word($0 ? to : from) }.padding(.horizontal, -Self.air)
        }
    }

    private var restName: String? {
        guard showsName, let name = store.current?.name.trimmingCharacters(in: .whitespaces), !name.isEmpty else { return nil }
        return name
    }

    private func word(_ text: String, _ color: Color? = nil) -> some View {
        let e = EchoText.fitting(text, in: size, echo: echo)
        return Text(e.lines.joined(separator: "\n"))
            .font(.system(size: e.size, weight: .semibold)).monospacedDigit()
            .foregroundStyle(color ?? ink)
            .multilineTextAlignment(.center).lineLimit(e.lines.count).minimumScaleFactor(0.6)
    }

    /// „Keine Verbindung“, „Bitte neu koppeln“, „Verbinden …“.
    private func small(_ text: String) -> some View {
        Text(text).font(.system(size: echo >= 40 ? 20 : (echo >= 32 ? 17 : 16), weight: .semibold))
            .foregroundStyle(Palette.ink)
            .multilineTextAlignment(.center).lineLimit(3).minimumScaleFactor(0.6)
    }

    private func fault(_ symbol: String) -> some View {
        Image(systemName: symbol).font(.system(size: echo * 0.85, weight: .semibold)).foregroundStyle(Palette.sub)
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
        fall?.cancel()
        tube = .word
        guard !still else { return }
        switch store.echo {
        case .off: play([(.picture, 0, 0.02), (.line, 0.18, 0.18), (.dot, 0.14, 0.54), (.word, 0.15, 0)])
        case .on: play([(.dot, 0, 0.1), (.line, 0.14, 0.14), (.picture, 0.18, 0.18), (.word, 0.15, 0)])
        default:
            way = 0
            withAnimation(.easeOut(duration: StationSlide<EmptyView>.seconds)) { way = 1 }
        }
    }

    /// Reines Bild: Tasten warten nie darauf, und die nächste Antwort bricht es ab. Je Schritt: Form, Dauer, Zeit bis zum nächsten.
    private func play(_ steps: [(shape: Tube, seconds: Double, rest: Double)]) {
        tube = steps[0].shape
        fall = Task { @MainActor in
            for (i, step) in steps.enumerated() {
                if i > 0 { withAnimation(.easeInOut(duration: step.seconds)) { tube = step.shape } }
                try? await Task.sleep(for: .seconds(step.rest))
                if Task.isCancelled { return }
            }
        }
    }

    private func tubeView(_ text: String) -> some View {
        let shape: CGSize = switch tube {
        case .picture: CGSize(width: size.width * 0.8, height: size.height * 0.66)
        case .line: CGSize(width: size.width * 0.8, height: 3)
        case .dot, .word: CGSize(width: 8, height: 8)
        }
        return ZStack {
            RoundedRectangle(cornerRadius: tube == .picture ? size.height * 0.1 : 4, style: .continuous).fill(Palette.blue)
                .frame(width: shape.width, height: shape.height)
                .opacity(tube == .word ? 0 : 1)
            word(text).opacity(tube == .word ? 1 : 0)
        }
    }
}

/// Umschalten: Der alte Sender schiebt sich in Tastenrichtung aus dem Bildschirm, der neue folgt, dazwischen ein Strich.
/// `way` 1 ist der ruhende Zustand: Läuft keine Bewegung, steht der neue Name da.
struct StationSlide<Name: View>: View {
    static var seconds: Double { 0.35 }
    let size: CGSize
    let up: Bool
    let way: Double
    /// `true`: der neue Name.
    @ViewBuilder let name: (Bool) -> Name

    /// Wie weit alter Name, neuer Name und Strich aus der Mitte gerückt sind.
    static func offsets(_ way: Double, height: CGFloat, up: Bool) -> (old: CGFloat, new: CGFloat, line: CGFloat) {
        let side: CGFloat = up ? 1 : -1
        return (-side * way * height, side * (1 - way) * height, side * (0.5 - way) * (height + 4))
    }

    var body: some View {
        let y = Self.offsets(way, height: size.height, up: up)
        ZStack {
            name(false).padding(.horizontal, 5).frame(width: size.width, height: size.height).offset(y: y.old)
            name(true).padding(.horizontal, 5).frame(width: size.width, height: size.height).offset(y: y.new)
            Rectangle().fill(Palette.onEchoChannel).frame(width: size.width, height: 2).offset(y: y.line)
        }
        .frame(width: size.width, height: size.height)
        .clipShape(RoundedRectangle(cornerRadius: size.height * 0.19, style: .continuous))
    }
}

/// Die Lautstärke als Zahl über dem Pegel. Im Dunkeln ist der leere Teil dunkel: Dort ist die Zahl hell, auf dem Pegel dunkel.
struct LevelText<Number: View>: View {
    let share: Double
    let size: CGSize
    let animates: Bool
    @ViewBuilder let number: (Color) -> Number

    var body: some View {
        let high = size.height * share
        ZStack {
            number(Palette.onEchoRest)
            number(Palette.onEchoTone).frame(width: size.width, height: size.height)
                .mask(alignment: .bottom) { Rectangle().frame(width: size.width, height: high) }
        }
        .frame(width: size.width, height: size.height)
        .animation(animates ? .easeOut(duration: 0.15) : nil, value: share)
    }
}

/// Farben einer Antwort, im Pult und in der Geräteliste dieselben.
enum EchoLook {
    /// Gemeldeter Pegel 0…1. nil: keine Zahl oder „stumm“, dann ist die Fläche ganz gefüllt.
    static func level(_ echo: TVStore.Echo?) -> CGFloat? {
        if case .volume(let v) = echo, !v.muted { return v.share }
        return nil
    }

    static func ink(_ tint: TVStore.Tint, _ echo: TVStore.Echo?) -> Color {
        switch tint {
        case .steer: Palette.onEchoSteer
        case .channel: Palette.onEchoChannel
        case .tone: level(echo) == nil ? Palette.onMute : Palette.onEchoTone
        }
    }
}

/// Der Bildschirm in der Farbe der Taste, beim Ton von unten bis zur gemeldeten Lautstärke.
struct EchoScreen: View {
    let tint: TVStore.Tint
    let echo: TVStore.Echo?
    let height: CGFloat
    let animates: Bool

    var body: some View {
        let level = EchoLook.level(echo)
        ZStack(alignment: .bottom) {
            switch tint {
            case .channel: Palette.echoChannel
            case .steer: Palette.echoSteer
            case .tone:
                if let level {
                    Palette.echoRest
                    Palette.echoTone.frame(height: height * level).animation(animates ? .easeOut(duration: 0.15) : nil, value: level)
                } else { Palette.mute }
            }
        }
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

    /// Der große Fernseher auf „Apps“: 28 pt in einer Zeile; nur was dort nicht passt, bricht um.
    init(_ text: String, width: CGFloat) {
        let parts = Fit.width(text, Self.stage) <= width ? [text] : EchoText(text, size: 40).lines
        lines = parts
        size = Fit.size(parts, in: width, Self.stage, least: 0.6)
    }

    static let stage: CGFloat = 28

    /// Wie `TVFace` ein Wort in einem Fernseher dieser Größe zeigt.
    static func fitting(_ text: String, in size: CGSize, echo: CGFloat) -> EchoText {
        size.width >= 200 ? EchoText(text, width: size.width - 20) : EchoText(text, size: echo)
    }
}
