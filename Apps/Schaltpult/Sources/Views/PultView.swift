import SwiftUI

/// Das Pult ist die App: Sender links, Ton rechts, Steuern unten, dazwischen der gezeichnete Fernseher.
/// Alles steht fest an seinem Platz (`PultLayout`); in keinem Zustand verschiebt sich etwas. Ohne Verbindung steht statt des Rings eine
/// Meldung mit dem nächsten Schritt (`ConnectionNotice`), und die übrigen Tasten sind blass.
struct PultView: View {
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var size

    var body: some View {
        @Bindable var nav = nav
        GeometryReader { geo in
            let inset = geo.safeAreaInsets
            let screen = CGSize(width: geo.size.width, height: geo.size.height + inset.top + inset.bottom)
            let layout = PultLayout(size: screen, safeTop: inset.top, large: size.isAccessibilitySize)
            PultCanvas(layout: layout, digits: $nav.showsDigits)
                .modifier(Arrival(layout: layout))
                .frame(width: layout.width, height: layout.height)
                .frame(width: geo.size.width)
                .offset(y: -inset.top)
        }
        .pageBackground()
        // Weg ist das Pult nur, wenn es keinen Fernseher mehr gibt: Der nächste beginnt wieder mit dem Ring.
        .onDisappear { nav.showsDigits = ShotArgs.has("digits") }
    }
}

private struct PultCanvas: View {
    @Environment(TVStore.self) private var store
    @Environment(\.accessibilityReduceMotion) private var still
    let layout: PultLayout
    @Binding var digits: Bool

    /// Offen nur, wo Ziffern auch Sender wählen.
    private var showsDigits: Bool { digits && !isCut && store.current?.brand.hasDigits != false }
    /// Keine Verbindung, keine Erlaubnis oder keine Kopplung.
    private var isCut: Bool { store.link != .ready }

    var body: some View {
        ZStack {
            RowBar(layout: layout)
            PultHead(layout: layout)
            PultMiddle(layout: layout)
            ChannelPillar(size: layout.pillarSize, large: layout.large).modifier(Dormant(on: isCut))
                .position(x: layout.channel.midX, y: layout.channel.midY).accessibilitySortPriority(17)
            VolumePillar(size: layout.pillarSize, large: layout.large).modifier(Dormant(on: isCut))
                .position(x: layout.volume.midX, y: layout.volume.midY).accessibilitySortPriority(16)
            Group {
                if let words = NoticeWords(store) {
                    ConnectionNotice(words: words, layout: layout)
                } else if showsDigits { DigitPad(layout: layout) } else { SteerPad(layout: layout, digits: $digits) }
            }
            .transition(.opacity)
            PultRow(layout: layout, digits: showsDigits) { digits = false }
        }
        .animation(.easeInOut(duration: still ? 0.15 : 0.3), value: showsDigits)
        .animation(.easeInOut(duration: still ? 0.15 : 0.3), value: isCut)
        // Ausgeschaltet verlieren die Tasten ihre Farbe weich; tippen lassen sie sich dabei sofort weiter.
        .animation(.easeInOut(duration: still ? 0.2 : 0.3), value: store.isLit)
        .accessibilityElement(children: .contain)
    }
}

/// Kopf: links der Fernseher (öffnet Geräte), rechts Ein/Aus. Ist er aus, entfällt die Taste: Dann heißt die Mitte „Ein“,
/// oder unter dem Fernseher steht, dass nur er selbst sich einschalten lässt.
private struct PultHead: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    let layout: PultLayout

    /// 320 pt: Name und Taste rücken an den Rand der Säulen.
    private var edge: CGFloat { layout.width < 360 ? 16 : 24 }
    /// Platz für Name und Taste zusammen.
    private var room: CGFloat { layout.width - 2 * edge - 8 }
    private var nameBase: CGFloat { layout.large ? (layout.small ? 24 : 28) : 20 }
    private var key: PowerKey {
        let name: CGFloat = Fit.width(store.current?.name ?? "", nameBase) + 24
        return PowerKey(large: layout.large, hasWord: PowerKey.keepsWord(store.powerTitle, large: layout.large, room: room - name))
    }
    private var powerWidth: CGFloat { key.width(store.powerTitle) }
    private var nameWidth: CGFloat { room - powerWidth }
    private var nameSize: CGFloat {
        let base = nameBase
        return Fit.size([store.current?.name ?? ""], in: nameWidth - 24, base, least: (layout.width < 360 ? 16 : 20) / base)
    }

    /// „Verbunden“ nur, wenn der Fernseher wirklich geantwortet hat.
    private var spoken: String {
        let state: String? = switch store.link {
        case .silent: T("tv.silent")
        case .unpaired: T("tv.repair")
        case .ready: store.reachable == true ? T("a11y.connected") : nil
        }
        return [store.current?.name, state].compactMap { $0 }.joined(separator: ", ")
    }

    var body: some View {
        Button { nav.open(.devices) } label: {
            HStack(spacing: 8) {
                Text(store.current?.name ?? "").font(.system(size: nameSize, weight: .semibold)).lineLimit(1)
                Image(systemName: "chevron.down").font(.system(size: 14, weight: .semibold)).foregroundStyle(Palette.sub)
            }
            .foregroundStyle(Palette.ink)
            .frame(width: nameWidth, height: 44, alignment: .leading)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
        .accessibilityLabel(spoken)
        .accessibilityHint(T("pult.switch"))
        .accessibilitySortPriority(20)
        .position(x: edge + nameWidth / 2, y: layout.headY)

        if !store.turnsOn && !store.needsTurnOn {
            key.modifier(Dormant(on: !store.powerMayHelp))
                .position(x: layout.width - edge - powerWidth / 2, y: layout.headY)
                .accessibilitySortPriority(19)
                .transition(.opacity)
        }
    }
}

/// Ein/Aus im Kopf: eine Kapsel wie „Stumm“, damit sie als Taste zu erkennen ist und nicht als Zustand.
struct PowerKey: View {
    @Environment(TVStore.self) private var store
    let large: Bool
    /// Sonst nur das rote Zeichen; VoiceOver und langes Drücken nennen es ganz.
    var hasWord = true

    private var weight: UIFont.Weight { Self.weight(large) }
    private var size: CGFloat { Self.size(large) }
    private static func weight(_ large: Bool) -> UIFont.Weight { large ? .semibold : .medium }
    private static func size(_ large: Bool) -> CGFloat { large ? 19 : 17 }

    /// Rand 28, Zeichen 22, Abstand 6, Umriss 2.
    static func full(_ word: String, large: Bool) -> CGFloat { max(80, ceil(Fit.width(word, size(large), weight(large))) + 58) }

    /// „Ein / Aus“ steht immer da. „Encender / Apagar“ nur, wenn der Name des Fernsehers daneben ganz zu lesen ist.
    static func keepsWord(_ word: String, large: Bool, room: CGFloat) -> Bool {
        let wide = full(word, large: large)
        return wide <= 160 || wide <= room
    }

    func width(_ word: String) -> CGFloat { hasWord ? Self.full(word, large: large) : 44 }

    var body: some View {
        let title = store.powerTitle
        // Ohne Verbindung bleibt sie kräftig, wo ihr Befehl den Fernseher wecken kann.
        let isStrong = store.isLit || (store.link == .silent && store.powerMayHelp)
        Button { store.press(.power) } label: {
            HStack(spacing: 6) {
                Image(systemName: "power").font(.system(size: 18, weight: .semibold)).foregroundStyle(isStrong ? Palette.bad : Palette.sub).frame(width: 22)
                if hasWord {
                    Text(title).font(.system(size: size, weight: large ? .semibold : .medium)).foregroundStyle(isStrong ? Palette.ink : Palette.sub).lineLimit(1).fixedSize()
                }
            }
            .frame(width: width(title), height: 44)
            .background(Capsule().strokeBorder(Palette.rim, lineWidth: 1))
            .contentShape(Capsule())
        }
        .buttonStyle(PressShrink())
        .accessibilityLabel(title)
        .accessibilityShowsLargeContentViewer { Label(title, systemImage: "power") }
    }
}

/// Zwischen den Säulen: klein der Fernseher mit einer Zeile darunter, groß „Stumm“. Kann nur der Fernseher selbst sich einschalten, gehört
/// der Platz diesem Satz.
struct PultMiddle: View {
    @Environment(TVStore.self) private var store
    let layout: PultLayout

    /// Ein kurzer Fehler. Fehlt die Verbindung, steht alles in der Meldung darunter.
    private var fault: String? {
        guard !store.isWaiting, store.link == .ready else { return nil }
        return store.note.map { T($0.messageKey) }
    }

    /// „Verbunden“ nur, wenn der Fernseher wirklich geantwortet hat; nie beim Beispiel, hinter dem keiner steht.
    static func saysConnected(_ brand: TVBrand?, reachable: Bool?, lit: Bool, waiting: Bool) -> Bool {
        brand != nil && brand != .demo && reachable == true && lit && !waiting
    }

    var body: some View {
        TVFace(size: layout.tv.size, echo: layout.small ? 24 : 34, mark: layout.small ? 22 : 30, saysTurnOn: true, onlyMarksFault: true, showsName: true)
            // VoiceOver hört es in der Meldung.
            .accessibilityHidden(store.link != .ready && !store.isWaiting)
            .position(x: layout.tv.midX, y: layout.tv.midY)
            .accessibilitySortPriority(18)
        if store.needsTurnOn { turnOn.transition(.opacity) } else {
            state
                .frame(width: layout.state.width, height: layout.state.height, alignment: .top)
                .position(x: layout.state.midX, y: layout.state.midY)
                // VoiceOver hört „verbunden“ beim Namen oben und den Fehler beim Fernseher.
                .allowsHitTesting(false).accessibilityHidden(true)
            MuteKey(size: layout.mute.size, large: layout.large).modifier(Dormant(on: store.link != .ready))
                .position(x: layout.mute.midX, y: layout.mute.midY)
                .accessibilitySortPriority(15)
                .transition(.opacity)
        }
    }

    @ViewBuilder private var state: some View {
        if let fault {
            Text(fault).font(.system(size: Self.faultSize(fault, layout), weight: .medium)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.8)
        } else if Self.saysConnected(store.current?.brand, reachable: store.reachable, lit: store.isLit, waiting: store.isWaiting) {
            let word = Self.connected(T("a11y.connected"))
            HStack(spacing: 6) {
                Circle().fill(Palette.green).frame(width: 8, height: 8)
                Text(word).font(.system(size: Self.stateSize(word, layout), weight: .medium)).foregroundStyle(Palette.ink).lineLimit(1)
            }
        }
    }

    /// Hier steht das Wort allein, darum groß.
    static func connected(_ word: String) -> String { word.prefix(1).uppercased() + String(word.dropFirst()) }
    /// Neben dem Punkt (8 pt und 6 pt Abstand).
    static func stateSize(_ word: String, _ layout: PultLayout) -> CGFloat {
        Fit.size([word], in: layout.state.width - 14, layout.large ? 19 : 15, least: 0.7, weight: .medium)
    }
    static func faultSize(_ text: String, _ layout: PultLayout) -> CGFloat {
        Fit.block(text, in: layout.state.size, layout.large ? 17 : 15, lines: 2, weight: .medium)
    }

    static func turnOnSize(_ text: String, _ layout: PultLayout) -> CGFloat {
        let room = CGSize(width: layout.say.width - 4, height: layout.say.height)
        return Fit.block(text, in: room, layout.large ? 21 : 17, lines: isTight(layout) ? 2 : 3)
    }

    /// 320 pt und größte Schrift: ein kürzerer Satz in höchstens zwei Zeilen.
    static func isTight(_ layout: PultLayout) -> Bool { layout.large || layout.width < 360 }

    /// VoiceOver hört ihn schon beim Fernseher.
    private var turnOn: some View {
        let text = T(Self.isTight(layout) ? "tv.turnOn.short" : "tv.turnOn"), box = layout.say
        return Text(text).font(.system(size: Self.turnOnSize(text, layout), weight: .semibold)).foregroundStyle(Palette.say)
            .multilineTextAlignment(.center).minimumScaleFactor(0.8)
            .frame(width: box.width, height: box.height, alignment: .top)
            .position(x: box.midX, y: box.midY)
            .allowsHitTesting(false).accessibilityHidden(true)
    }
}

/// Stumm. „Ton einschalten“ steht dort nur, wenn der Fernseher „stumm“ gemeldet hat; wo er nichts meldet, nach dem Senden „Ton ein / aus“.
struct MuteKey: View {
    @Environment(TVStore.self) private var store
    let size: CGSize
    let large: Bool

    var body: some View {
        let muted = store.offersUnmute
        let word = T(muted ? store.unmuteKey : "key.mute"), symbol = muted ? "speaker.wave.2" : "speaker.slash"
        Button { store.press(.mute) } label: {
            Group { if muted { unmute(word) } else { mute(word) } }
                .foregroundStyle(muted ? Palette.onUnmute : (store.isLit ? Palette.ink : Palette.sub))
                .frame(width: size.width, height: size.height)
                .background {
                    if muted { Self.shape.fill(Palette.unmute) } else { Self.shape.fill(Palette.neutral).overlay(Self.shape.strokeBorder(Palette.rim, lineWidth: 1)) }
                }
                .contentShape(Self.shape)
        }
        .buttonStyle(PressShrink())
        .modifier(MuteWords(word: word, symbol: symbol))
    }

    private func mute(_ word: String) -> some View {
        VStack(spacing: 6) {
            Image(systemName: "speaker.slash").font(.system(size: 26, weight: .medium))
            Text(word).font(.system(size: Fit.size([word], in: size.width - Self.air, large ? 21 : 17, least: 0.7), weight: .semibold)).lineLimit(1)
        }
    }

    /// Lautsprecher und zwei Zeilen: Das Wort sagt, was der Druck tut. Dunkel gefüllt ist die Taste jetzt die auffälligste neben den Säulen;
    /// in deren Gelb ging sie unter.
    private func unmute(_ word: String) -> some View {
        let lines = EchoText(word, size: 15).lines
        let low: Bool = size.height < 90
        return VStack(spacing: low ? 2 : 6) {
            Image(systemName: "speaker.wave.2.fill").font(.system(size: low ? 20 : (size.height < 100 ? 24 : 30), weight: .semibold))
            Text(lines.joined(separator: "\n"))
                .font(.system(size: Self.unmuteSize(lines, size, large: large), weight: .semibold))
                .multilineTextAlignment(.center).lineLimit(lines.count)
        }
    }

    /// Größer als 15 pt, wo das Wort es erlaubt; mit dem Zeichen zusammen bleibt es in der Taste.
    static func unmuteSize(_ lines: [String], _ size: CGSize, large: Bool) -> CGFloat {
        Fit.size(lines, in: size.width - unmuteAir, size.height < 90 ? 17 : (large ? 21 : 18), least: 0.6)
    }

    /// Hier genügen je Seite 6 pt.
    static let unmuteAir: CGFloat = 12
    /// Links und rechts 10 pt frei.
    static let air: CGFloat = 20
    private static let shape = RoundedRectangle(cornerRadius: 28, style: .circular)
}

/// Was VoiceOver und langes Drücken zu „Stumm“ sagen, auf Pult und Tafel. „Ein“ oder „aus“ nur, wenn der Fernseher es meldet; sonst die
/// Aufschrift.
struct MuteWords: ViewModifier {
    @Environment(TVStore.self) private var store
    let word: String
    let symbol: String

    func body(content: Content) -> some View {
        content
            .accessibilityLabel(store.volume == nil ? word : T("key.mute"))
            .accessibilityValue(store.volume.map { T($0.muted ? "a11y.on" : "a11y.off") } ?? "")
            .accessibilityAddTraits(store.volume == nil ? [] : .isToggle)
            .accessibilityShowsLargeContentViewer { Label(word, systemImage: symbol) }
    }
}

/// Steuern: Ring mit OK in der Mitte, in den Ecken vier Tasten aus derselben Fläche.
struct SteerPad: View {
    @Environment(TVStore.self) private var store
    let layout: PultLayout
    @Binding var digits: Bool

    private var hasDigits: Bool { store.current?.brand.hasDigits != false }

    var body: some View {
        ZStack {
            SteerRing(layout: layout).position(layout.ringMid)
            corner(0, "arrow.right.square", source, 14) { store.press(.source) }
            Group {
                if let key = store.pauseKey { pause(key) }
                // Roku: keine Ziffern; dort liegt an derselben Stelle „Info“ (die Taste mit dem Stern).
                else if hasDigits { corner(1, "123", T("pult.digits"), 13) { digits = true } } else {
                    corner(1, "info.circle", T("key.info"), 13) { store.press(.info) }
                }
            }
            .transition(.opacity)
            corner(2, "arrow.uturn.backward", T("key.back"), 6) { store.press(.back) }
            corner(3, "house", T("key.home"), 5) { store.press(.home) }
        }
        .animation(.easeInOut(duration: 0.2), value: store.pauseKey)
    }

    /// Solange eine App läuft: „Pause“, danach „Play“ (VoiceOver: „Abspielen“, das hier zu lang wäre). Ziffern und „Info“ sind dann auf der Tastatur-Seite.
    private func pause(_ key: TVKey) -> some View {
        let toggles = store.current?.brand.playToggles == true
        // Ein Befehl für beides: Das Zeichen zeigt beides, das Wort bleibt kurz, VoiceOver sagt es ganz.
        let word = T(toggles || key == .pause ? "key.pause" : "key.play.short")
        return corner(1, toggles ? "playpause" : (key == .pause ? "pause" : "play"), word, 13, spoken: store.current?.brand.word(key)) { store.press(key) }
    }

    private var source: String { store.current?.brand.word(.source) ?? "" }

    /// Platz für das Wort auf einer Ecktaste: 4 pt Luft je Seite.
    static func room(_ layout: PultLayout) -> CGFloat { layout.cornerSize.width - 8 }

    /// Alle vier Wörter sind gleich groß; „Pause“ und „Play“ zählen mit, damit beim Wechsel nichts springt.
    static func wordSize(_ words: [String], _ layout: PultLayout) -> CGFloat {
        Fit.size(words, in: room(layout), layout.large ? 19 : 15, least: 0.7, weight: layout.large ? .semibold : .medium)
    }

    private func corner(_ i: Int, _ symbol: String, _ word: String, _ order: Double, spoken: String? = nil, action: @escaping () -> Void) -> some View {
        let words = [source, T(hasDigits ? "pult.digits" : "key.info"), T("key.back"), T("key.home"), T("key.pause"), T("key.play.short")]
        return SymbolKey(symbol: symbol, word: word, spoken: spoken, wordSize: Self.wordSize(words, layout), bold: layout.large,
                         color: store.isLit ? Palette.onPad : Palette.sub, fill: store.isLit ? Palette.pad : Palette.idle,
                         size: layout.cornerSize, action: action)
            .position(layout.corners[i])
            .accessibilitySortPriority(order)
    }
}

/// Der Ring: Jeder Pfeil hat ein ganzes Viertel als Tippfläche.
private struct SteerRing: View {
    @Environment(TVStore.self) private var store
    @Environment(\.accessibilityDifferentiateWithoutColor) private var outlined
    let layout: PultLayout

    private var ready: Bool { store.isLit }

    var body: some View {
        ZStack {
            Circle().fill(ready ? Palette.pad : Palette.idle)
            if outlined { Circle().stroke(Palette.rim, lineWidth: 1.5) }
            arrow(.up, "chevron.up", 270, 0, -1, 12)
            arrow(.down, "chevron.down", 90, 0, 1, 11)
            arrow(.left, "chevron.left", 180, -1, 0, 10)
            arrow(.right, "chevron.right", 0, 1, 0, 9)
            CoreKey(size: 2 * layout.ok, large: layout.large).accessibilitySortPriority(8)
        }
        .frame(width: 2 * layout.ring, height: 2 * layout.ring)
    }

    private func arrow(_ key: TVKey, _ symbol: String, _ angle: Double, _ dx: CGFloat, _ dy: CGFloat, _ order: Double) -> some View {
        ZStack {
            RepeatArea(shape: AnyShape(RingQuarter(direction: .degrees(angle), hole: layout.ok))) { store.press(key, again: $0) } label: { pressed in
                NudgeSymbol(name: symbol, size: 29, pressed: pressed, dx: dx, dy: dy)
                    .foregroundStyle(ready ? Palette.onPad : Palette.sub)
                    .offset(x: dx * layout.reach, y: dy * layout.reach)
            }
            .accessibilityHidden(true)
            // VoiceOver bekommt den Pfeil selbst, nicht das Viertel: Sonst lägen vier gleich große Felder übereinander.
            Color.clear.frame(width: 56, height: 56)
                .allowsHitTesting(false)
                .accessibilityElement()
                .accessibilityLabel(key.word)
                .accessibilityAddTraits(.isButton)
                .accessibilityAction { store.press(key) }
                .offset(x: dx * layout.reach, y: dy * layout.reach)
                .accessibilitySortPriority(order)
        }
    }
}

/// Die Mitte: OK, ausgeschaltet „Ein“. Ohne Verbindung oder Kopplung steht statt des Rings die Meldung (`ConnectionNotice`).
/// Kann nur der Fernseher selbst sich einschalten, bleibt „OK“ grau stehen und lässt sich nicht tippen.
private struct CoreKey: View {
    @Environment(TVStore.self) private var store
    let size: CGFloat
    let large: Bool

    var body: some View {
        key.disabled(store.needsTurnOn)
    }

    private var key: some View {
        let base: CGFloat = large ? 34 : 24, off = store.needsTurnOn, word = T(store.turnsOn ? "key.powerOn" : "key.ok")
        return Button { store.press(store.turnsOn ? .power : .ok) } label: {
            CoreDisc(word: word, size: size, base: base, off: off).contentShape(Circle())
        }
        .buttonStyle(PressShrink())
    }
}

/// Die blaue Scheibe in der Mitte des Pults und der Wischfläche. `off`: zu sehen, bewirkt aber nichts.
struct CoreDisc: View {
    let word: String
    let size: CGFloat
    let base: CGFloat
    let off: Bool

    var body: some View {
        Text(word).font(.system(size: Fit.size([word], in: size - 14, base, least: 0.5), weight: .semibold)).lineLimit(1)
            .foregroundStyle(off ? Palette.onOkOff : Palette.onBlue)
            .frame(width: size, height: size)
            .background(off ? Palette.okOff : Palette.blue, in: Circle())
    }
}

/// Ziffern an der Stelle des Rings, darunter die Farbtasten.
private struct DigitPad: View {
    @Environment(TVStore.self) private var store
    let layout: PultLayout

    private let keys: [TVKey] = [.digit1, .digit2, .digit3, .digit4, .digit5, .digit6, .digit7, .digit8, .digit9, .info, .digit0, .menu]
    private var ready: Bool { store.isLit }

    var body: some View {
        ZStack {
            grid
                .frame(width: layout.digits.width, height: layout.digits.height)
                .clipShape(RoundedRectangle(cornerRadius: 40, style: .circular))
                .position(x: layout.digits.midX, y: layout.digits.midY)
            if store.current?.brand.hasColors != false {
                ColorKeys(width: layout.digits.width, large: layout.large, face: layout.colorFace)
                    .position(x: layout.width / 2, y: layout.colorsY + PultLayout.colorHeight / 2)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilitySortPriority(12)
    }

    private var grid: some View {
        Grid(horizontalSpacing: 2, verticalSpacing: 2) {
            ForEach(0..<4, id: \.self) { row in
                GridRow { ForEach(0..<3, id: \.self) { cell(keys[row * 3 + $0]) } }
            }
        }
        .background(Palette.bg)
    }

    private func cell(_ key: TVKey) -> some View {
        Button { store.press(key) } label: {
            face(key)
                .foregroundStyle(ready ? Palette.onPad : Palette.sub)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
        }
        .buttonStyle(CellPress(fill: ready ? Palette.pad : Palette.idle))
        .accessibilityLabel(key.word)
        .accessibilityShowsLargeContentViewer { Text(key.word) }
    }

    @ViewBuilder private func face(_ key: TVKey) -> some View {
        if key == .info || key == .menu {
            if layout.large {
                Text(key.word).font(.system(size: Fit.size([key.word], in: layout.digits.width / 3 - 12, 19), weight: .semibold)).lineLimit(1)
            } else {
                Image(systemName: key == .info ? "info.circle" : "line.3.horizontal").font(.system(size: 24, weight: .medium))
            }
        } else {
            Text(key.word).font(.system(size: layout.large ? 34 : 28, weight: .semibold))
        }
    }

    private struct CellPress: ButtonStyle {
        let fill: Color
        func makeBody(configuration: Configuration) -> some View {
            configuration.label
                .background(fill)
                .overlay(Palette.blue.opacity(configuration.isPressed ? 0.18 : 0).allowsHitTesting(false))
                .animation(.easeOut(duration: 0.1), value: configuration.isPressed)
        }
    }
}

/// Farbtasten für Videotext und Mediatheken: neutral, mit Punkt und Wort, damit niemand Gelb mit der Ton-Säule verwechselt.
struct ColorKeys: View {
    static let gap: CGFloat = 8
    static func one(_ width: CGFloat) -> CGFloat { (width - 3 * gap) / 4 }
    /// Platz für das Wort: 8 pt Luft je Seite, auf 320 pt breiten iPhones 4.
    static func room(_ width: CGFloat) -> CGFloat { one(width) - (width < 320 ? 8 : 16) }

    @Environment(TVStore.self) private var store
    let width: CGFloat
    let large: Bool
    /// Höhe der sichtbaren Kapsel; antippen lässt sich immer die ganze Zeile von 44 pt.
    var face: CGFloat = PultLayout.colorHeight

    var body: some View {
        let one = Self.one(width), room = Self.room(width), words = TVKey.colors.map(\.word)
        // Passt Punkt und Wort nicht nebeneinander, steht der Punkt darüber.
        let base: CGFloat = large ? 19 : 15
        let beside = Fit.size(words, in: one - 32, base, least: 0.1) >= base * 0.8
        let font = Fit.size(words, in: beside ? one - 32 : room, base, least: 0.55)
        HStack(spacing: Self.gap) {
            ForEach(TVKey.colors) { key in
                Button { store.press(key) } label: {
                    let layout = beside ? AnyLayout(HStackLayout(spacing: 6)) : AnyLayout(VStackLayout(spacing: 2))
                    layout {
                        Circle().fill(color(key)).frame(width: beside ? 12 : 9, height: beside ? 12 : 9)
                        Text(key.word).font(.system(size: font, weight: large ? .semibold : .medium)).foregroundStyle(Palette.ink).lineLimit(1)
                    }
                    .frame(width: one, height: face)
                    .background(Palette.neutral, in: Capsule())
                    .frame(height: PultLayout.colorHeight)
                    .contentShape(Rectangle())
                }
                .buttonStyle(PressShrink())
                .accessibilityLabel(key.word)
                .accessibilityShowsLargeContentViewer { Text(key.word) }
            }
        }
        .frame(width: width)
    }

    private func color(_ key: TVKey) -> Color {
        switch key {
        case .red: Palette.red
        case .green: Palette.green
        case .yellow: Palette.yellow
        default: Palette.deepBlue
        }
    }
}

/// Grund der unteren Reihe bis zum Bildschirmrand, oben mit einer Linie: Dort geht es zu anderen Seiten, darüber wird gesteuert.
private struct RowBar: View {
    let layout: PultLayout

    var body: some View {
        let high: CGFloat = layout.height - layout.barTop
        Palette.neutral
            .overlay(alignment: .top) { Palette.rim.opacity(0.45).frame(height: 1) }
            .frame(width: layout.width, height: high)
            .position(x: layout.width / 2, y: layout.barTop + high / 2)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }
}

/// Untere Reihe: Apps, Große Tasten, Tastatur; bei offenen Ziffern Zurück, Pfeile, Start.
private struct PultRow: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    let layout: PultLayout
    let digits: Bool
    let onArrows: () -> Void

    private struct Item: Identifiable {
        let id: String
        let symbol: String
        let word: String
        var blue = false
        let action: () -> Void
    }

    private var items: [Item] {
        if digits {
            return [Item(id: "back", symbol: "arrow.uturn.backward", word: T("key.back")) { store.press(.back) },
                    Item(id: "arrows", symbol: "dpad", word: T("pult.arrows"), blue: true, action: onArrows),
                    Item(id: "home", symbol: "house", word: T("key.home")) { store.press(.home) }]
        }
        return AppNav.shortcuts(for: store.current?.brand).map { page in Item(id: page.rawValue, symbol: page.symbol, word: T(page.titleKey)) { nav.open(page) } }
    }

    var body: some View {
        let list = items, one = (layout.width - 32) / CGFloat(max(1, list.count))
        let look = RowWords(list.map(\.word), in: one - 8, large: layout.large, height: layout.rowHeight)
        HStack(spacing: 0) {
            ForEach(list) { item in
                Button(action: item.action) { face(item, look).frame(width: one, height: layout.rowHeight).contentShape(Rectangle()) }
                    .buttonStyle(PressShrink())
                    .accessibilityLabel(item.word)
                    .accessibilityShowsLargeContentViewer { Label(item.word, systemImage: item.symbol) }
            }
        }
        .position(x: layout.width / 2, y: layout.rowY)
        .accessibilitySortPriority(1)
    }

    private func face(_ item: Item, _ look: RowWords) -> some View {
        let lines = look.lines(item.word)
        return VStack(spacing: RowWords.gap) {
            Image(systemName: item.symbol).font(.system(size: RowWords.symbol, weight: .medium)).frame(height: RowWords.symbol + 2)
            VStack(spacing: RowWords.tight) {
                ForEach(lines.indices, id: \.self) { i in
                    Text(lines[i]).font(.system(size: look.size, weight: layout.large || item.blue ? .semibold : .medium)).lineLimit(1).fixedSize()
                }
            }
        }
        // Einzeilige Wörter beginnen auf derselben Höhe wie zweizeilige, alle Zeichen stehen auf einer Linie.
        .frame(height: look.height, alignment: .top)
        .foregroundStyle(item.blue ? Palette.blue : Palette.ink)
    }
}

/// Wörter der unteren Reihe, alle gleich groß unter ihrem Zeichen. Passt eines nicht in eine Zeile („Große Tasten“), steht es in zweien.
struct RowWords {
    static let symbol: CGFloat = 22, gap: CGFloat = 2
    /// Zwei Zeilen rücken etwas zusammen.
    static let tight: CGFloat = -3
    let size: CGFloat
    let two: Bool

    init(_ words: [String], in room: CGFloat, large: Bool, height: CGFloat) {
        let base: CGFloat = large ? 19 : 15, weight: UIFont.Weight = large ? .semibold : .medium
        let one = Fit.size(words, in: room, base, least: 0.5, weight: weight)
        two = one < base * 0.92 && words.contains { $0.contains(" ") }
        guard two else { size = one; return }
        let parts = words.flatMap { $0.split(separator: " ").map(String.init) }
        // Beide Zeilen und das Zeichen müssen in die Reihe passen.
        let high = (height - Self.symbol - 2 - Self.gap - Self.tight) / 2.4
        size = min(high, Fit.size(parts, in: room, base, least: 0.5, weight: weight))
    }

    func lines(_ word: String) -> [String] { two ? word.split(separator: " ").map(String.init) : [word] }
    var height: CGFloat { Self.symbol + 2 + Self.gap + (two ? 2.4 * size + Self.tight : 1.2 * size) }
}
