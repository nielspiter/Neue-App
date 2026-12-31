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

    var body: some View {
        ZStack {
            Pillar(side: .right).fill(ready ? Palette.tone : Palette.idle)
            if outlined { Pillar(side: .right).stroke(Palette.rim, lineWidth: 1.5) }
            // Plus, Minus, Zahl und Wort stehen immer mitten in der Säule: Nichts springt, ob der Fernseher etwas meldet oder nicht.
            NudgeSymbol(name: "plus", size: PillarMetrics.symbol(large), pressed: slide?.start == 1, dy: -1)
                .offset(y: -size.height / 4 - shift)
            NudgeSymbol(name: "minus", size: PillarMetrics.symbol(large), pressed: slide?.start == -1, dy: 1)
                .offset(y: size.height / 4 + shift)
            middle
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

    /// Der Pegel liegt als kurzer Balken gleich unter der Zahl: Er zeigt dasselbe wie sie und sieht nicht nach einem Schieber aus.
    private func gauge(_ level: CGFloat) -> some View {
        let track = PillarMetrics.gauge(size)
        return Capsule().fill(Palette.gaugeRest)
            .overlay(alignment: .leading) { Capsule().fill(Palette.gauge).frame(width: PillarMetrics.filled(level, of: track)) }
            .frame(width: track.width, height: track.height)
            .frame(height: PillarMetrics.gaugeRoom)
            // Ziffern haben keine Unterlänge: Der Balken rückt in die Luft unter ihnen.
            .offset(y: -2)
            .animation(still ? nil : .easeOut(duration: level == 0 ? 0.25 : 0.2), value: level)
    }

    private var middle: some View {
        let word = T("pult.volume.short")
        let font = Fit.size([word], in: size.width - PillarMetrics.air, PillarMetrics.word(size.height, large: large), least: 0.5)
        return VStack(spacing: 0) {
            // Sehr niedrig (Tastatur offen): nur eins von beiden.
            if let level {
                Text("\(level)").font(.system(size: PillarMetrics.number(level, size, large: large), weight: .semibold)).monospacedDigit()
                    .strikethrough(store.isMuted).foregroundStyle(store.isMuted ? Palette.sub : Palette.onTone).lineLimit(1).fixedSize()
                gauge(Self.level(store.volume, lit: ready))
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

    /// Der Pegel: halb so breit wie die Säule, mitten unter der Zahl. In der Höhe braucht er kaum eigenen Platz.
    static func gauge(_ size: CGSize) -> CGSize { CGSize(width: (size.width / 2).rounded(), height: 5) }
    static let gaugeRoom: CGFloat = 4

    /// Länge der Füllung: Bei 0 ist nichts da, sonst wächst sie vom runden Ende bis zur ganzen Breite.
    static func filled(_ level: CGFloat, of track: CGSize) -> CGFloat {
        level <= 0 ? 0 : track.height + (track.width - track.height) * min(level, 1)
    }

    /// Große Schrift in der niedrigen Säule (kleine iPhones): etwas kleiner, damit nichts an Plus und Minus klebt.
    static func word(_ height: CGFloat, large: Bool) -> CGFloat { large ? (height < 215 ? 21 : 26) : 17 }
    static func number(_ level: Int, _ size: CGSize, large: Bool) -> CGFloat {
        // Ziffern sind alle gleich breit gesetzt: mit der breitesten messen.
        Fit.size([String(repeating: "0", count: String(level).count)], in: size.width - air, large ? (size.height >= 250 ? 40 : (size.height < 215 ? 30 : 34)) : 34, least: 0.6)
    }
}
