import SwiftUI

/// Sender: die Säule links. Obere und untere Hälfte sind ganz antippbar, Festhalten wiederholt.
struct ChannelPillar: View {
    @Environment(TVStore.self) private var store
    @Environment(\.accessibilityDifferentiateWithoutColor) private var outlined
    let size: CGSize
    let large: Bool

    private var ready: Bool { store.isLit }
    private var color: Color { ready ? Palette.onChannel : Palette.sub }

    var body: some View {
        ZStack {
            Pillar(side: .left).fill(ready ? Palette.channel : Palette.idle)
            if outlined { Pillar(side: .left).stroke(Palette.rim, lineWidth: 1.5) }
            VStack(spacing: 0) {
                half("chevron.up", -1) { store.press(.channelUp, again: $0) }
                half("chevron.down", 1) { store.press(.channelDown, again: $0) }
            }
            Text(T("pult.channel"))
                .font(.system(size: Fit.size([T("pult.channel")], in: size.width - PillarMetrics.air, large ? 26 : 17, least: 0.5), weight: .semibold))
                .lineLimit(1).allowsHitTesting(false)
        }
        .foregroundStyle(color)
        .frame(width: size.width, height: size.height)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pult.channel"))
        .accessibilityAdjustableAction { store.press($0 == .increment ? .channelUp : .channelDown) }
    }

    private func half(_ symbol: String, _ way: CGFloat, action: @escaping (Bool) -> Void) -> some View {
        RepeatArea(action: action) { pressed in
            NudgeSymbol(name: symbol, size: PillarMetrics.symbol(large), pressed: pressed, dy: way)
                .offset(y: way * PillarMetrics.shift(size.height))
        }
    }
}

/// Ton: die Säule rechts. Antippen, festhalten oder schieben; die Zahl nur, wenn der Fernseher sie meldet.
struct VolumePillar: View {
    @Environment(TVStore.self) private var store
    @Environment(\.accessibilityDifferentiateWithoutColor) private var outlined
    let size: CGSize
    let large: Bool
    /// Abstand von Plus und Minus zum Rand, wo die Säule neben der Wischfläche steht; sonst wie auf dem Pult.
    var edge: CGFloat?

    @State private var slide: SlideSteps?
    @State private var timer: Timer?
    @GestureState private var down = false
    @Environment(\.scenePhase) private var phase
    @Environment(\.accessibilityReduceMotion) private var still

    private var ready: Bool { store.isLit }
    /// Stumm: Die letzte Zahl bleibt durchgestrichen stehen.
    private var level: Int? { ready ? store.volume?.level : nil }
    /// Zeichen, Zahl und Wort stehen mitten in dem Platz, den der Pegel übrig lässt. Der bleibt auch frei, wenn der Fernseher aus ist oder
    /// nicht antwortet: So springen Plus und Minus nicht. Wo die Marke nie etwas meldet, stehen sie mitten in der Säule.
    private var sparesGauge: Bool { Self.sparesGauge(store.current?.brand, level: level) }
    nonisolated static func sparesGauge(_ brand: TVBrand?, level: Int?) -> Bool { level != nil || brand?.tellsVolume == true }

    var body: some View {
        ZStack {
            Pillar(side: .right).fill(ready ? Palette.tone : Palette.idle)
            if outlined { Pillar(side: .right).stroke(Palette.rim, lineWidth: 1.5) }
            if level != nil { gauge(Self.level(store.volume, lit: ready)) }
            Group {
                NudgeSymbol(name: "plus", size: PillarMetrics.symbol(large), pressed: slide?.start == 1, dy: -1)
                    .offset(y: -size.height / 4 - shift)
                NudgeSymbol(name: "minus", size: PillarMetrics.symbol(large), pressed: slide?.start == -1, dy: 1)
                    .offset(y: size.height / 4 + shift)
                middle
            }
            .offset(x: sparesGauge ? -PillarMetrics.aside(size) : 0)
        }
        .foregroundStyle(ready ? Palette.onTone : Palette.sub)
        .frame(width: size.width, height: size.height)
        .contentShape(Rectangle())
        .gesture(touch)
        .onChange(of: down) { _, isDown in if !isDown { end() } }
        .onDisappear(perform: end)
        .onChange(of: phase) { _, now in if now != .active { end() } }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("pult.volume"))
        .accessibilityValue(store.volume.map { $0.muted ? T("key.mute") : "\($0.level)" } ?? "")
        .accessibilityAdjustableAction { store.press($0 == .increment ? .volumeUp : .volumeDown) }
    }

    private var shift: CGFloat { edge.map { size.height / 4 - $0 } ?? PillarMetrics.shift(size.height) }

    /// So weit ist der Pegel gefüllt, 0…1: genau die gemeldete Lautstärke. Stumm, ausgeschaltet oder nichts gemeldet: leer.
    nonisolated static func level(_ volume: TVVolume?, lit: Bool) -> CGFloat {
        guard lit, let volume, !volume.muted else { return 0 }
        return CGFloat(volume.share)
    }

    /// Der Pegel hat seinen eigenen Platz am Außenrand: So liegt seine Kante nie unter einem Zeichen oder der Zahl.
    private func gauge(_ level: CGFloat) -> some View {
        let track = PillarMetrics.gauge(size)
        return Capsule().fill(Palette.gaugeRest)
            .overlay(alignment: .bottom) { Capsule().fill(Palette.gauge).frame(height: PillarMetrics.filled(level, of: track)) }
            .frame(width: track.width, height: track.height)
            .position(x: track.midX, y: track.midY)
            .animation(still ? nil : .easeOut(duration: level == 0 ? 0.25 : 0.2), value: level)
    }

    private var middle: some View {
        let word = T("pult.volume.short")
        let room = sparesGauge ? PillarMetrics.room(size) : size.width - PillarMetrics.air
        let font = Fit.size([word], in: room, PillarMetrics.word(size.height, large: large), least: 0.5)
        return VStack(spacing: 0) {
            // Sehr niedrig (Tastatur offen): nur eins von beiden.
            if let level {
                Text("\(level)").font(.system(size: PillarMetrics.number(level, size, large: large), weight: .semibold)).monospacedDigit()
                    .strikethrough(store.isMuted).foregroundStyle(store.isMuted ? Palette.sub : Palette.onTone).lineLimit(1).fixedSize()
            }
            if level == nil || PillarMetrics.holdsNumberAndWord(size.height) {
                Text(word).font(.system(size: font, weight: level == nil || large ? .semibold : .medium)).lineLimit(1)
            }
        }
    }

    /// Die Antwort kommt beim Berühren, nicht erst beim Loslassen. Wer weiterschiebt, zählt ab dort in Schritten von 16 pt.
    private var touch: some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($down) { _, state, _ in state = true }
            .onChanged { v in
                if slide == nil { begin(v.startLocation.y < size.height / 2 ? 1 : -1) }
                let steps = slide?.move(-v.translation.height) ?? 0
                if slide?.isSliding == true { timer?.invalidate(); timer = nil }
                if steps != 0 { store.slide(steps) }
            }
            .onEnded { _ in end() }
    }

    private func begin(_ way: Int) {
        slide = SlideSteps(start: way)
        let key: TVKey = way > 0 ? .volumeUp : .volumeDown
        store.press(key)
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 0.18, repeats: true) { _ in
            Task { @MainActor in
                guard slide?.isSliding == false else { return }
                slide?.held()
                store.press(key, again: true)
            }
        }
    }

    private func end() {
        timer?.invalidate(); timer = nil
        slide = nil
        store.endSlide()
    }
}

/// Schieben auf der Ton-Säule: 16 pt sind ein Schritt; der Schritt vom Berühren ist schon mitgezählt.
struct SlideSteps: Equatable {
    /// Womit die Berührung begann: 1 = Plus, -1 = Minus.
    let start: Int
    private(set) var isSliding = false
    private var sent: Int
    private var wasHeld = false

    init(start: Int) { self.start = start; sent = start }

    /// Durch Festhalten sind weitere Schritte dazugekommen: Beim Schieben zählt es dann ab hier.
    mutating func held() { wasHeld = true }

    /// Wie viele Schritte nach dieser Bewegung noch zu senden sind (`up` in pt nach oben).
    mutating func move(_ up: CGFloat) -> Int {
        guard isSliding || abs(up) >= 16 else { return 0 }
        let wanted = Int((up / 16).rounded(.towardZero))
        if !isSliding && wasHeld { sent = wanted }
        isSliding = true
        defer { sent = wanted }
        return wanted - sent
    }
}

enum PillarMetrics {
    /// Links und rechts bleiben neben einem Wort je 10 pt frei.
    static let air: CGFloat = 20
    /// Zahl und Wort passen zwischen Plus und Minus; nur bei offener iPhone-Tastatur ist die Säule niedriger.
    static func holdsNumberAndWord(_ height: CGFloat) -> Bool { height >= 185 }
    static func symbol(_ large: Bool) -> CGFloat { large ? 32 : 28 }
    /// Abstand des Zeichens von der Mitte seiner Hälfte, nach außen: Es sitzt 66 pt vom Rand (niedrige Säule: 50, 44 oder 40 pt, bei offener
    /// iPhone-Tastatur 34), bei Sender und Ton gleich.
    static func shift(_ height: CGFloat) -> CGFloat {
        let steps: [(below: CGFloat, edge: CGFloat)] = [(185, 34), (195, 40), (200, 44), (250, 50)]
        return height / 4 - (steps.first { height < $0.below }?.edge ?? 66)
    }

    /// Der Pegel: ein schmaler Streifen am geraden Stück des Außenrands. Auf 320 pt breiten iPhones ist er noch schmaler.
    static func gauge(_ size: CGSize) -> CGRect {
        let narrow = size.width < 100, width: CGFloat = narrow ? 6 : 8, edge: CGFloat = narrow ? 6 : 7, inset = 0.43 * size.width
        return CGRect(x: size.width - edge - width, y: inset, width: width, height: size.height - 2 * inset)
    }

    /// Höhe der Füllung: Bei 0 ist nichts da, sonst wächst sie vom runden Ende bis zur ganzen Länge.
    static func filled(_ level: CGFloat, of track: CGRect) -> CGFloat {
        level <= 0 ? 0 : track.width + (track.height - track.width) * min(level, 1)
    }

    /// So weit rücken Zeichen, Zahl und Wort vom Pegel weg.
    static func aside(_ size: CGSize) -> CGFloat { (size.width - gauge(size).minX) / 2 }
    /// Platz für Zahl und Wort neben dem Pegel, mit 7 pt Luft auf jeder Seite.
    static func room(_ size: CGSize) -> CGFloat { gauge(size).minX - 14 }
    /// Große Schrift in der niedrigen Säule (kleine iPhones): etwas kleiner, damit nichts an Plus und Minus klebt.
    static func word(_ height: CGFloat, large: Bool) -> CGFloat { large ? (height < 215 ? 21 : 26) : 17 }
    static func number(_ level: Int, _ size: CGSize, large: Bool) -> CGFloat {
        // Ziffern sind alle gleich breit gesetzt: mit der breitesten messen.
        Fit.size([String(repeating: "0", count: String(level).count)], in: room(size), large ? (size.height >= 250 ? 40 : (size.height < 215 ? 30 : 34)) : 34, least: 0.6)
    }
}
