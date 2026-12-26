import SwiftUI
import Accessibility

/// Tippen und Wischen (Taste „Tastatur“): Schreibzeile oben, darunter die Wischfläche in Steuern-Blau und die Ton-Säule an ihrem gewohnten Rand.
struct KeyboardView: View {
    @Environment(TVStore.self) private var store
    @Environment(AppNav.self) private var nav
    @Environment(\.dynamicTypeSize) private var size
    @State private var text = ""
    @State private var sent = false
    @State private var sending = false
    /// Warum der Text nicht ankam.
    @State private var failed: TVError?
    @FocusState private var focused: Bool

    private var canType: Bool { store.current?.brand.canType != false }

    var body: some View {
        VStack(spacing: 0) {
            PageHead(title: T("kb.title")) { nav.close(.keyboard) }
            VStack(alignment: .leading, spacing: 10) {
                if canType { line } else { Text(T("kb.notSupported")).foregroundStyle(Palette.ink) }
                message
            }
            .font(StyleFont.text(15))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 14)
            GeometryReader { geo in surfaces(geo.size) }
                .frame(minHeight: 160, maxHeight: 640)
                .layoutPriority(1)
                .padding(.horizontal, 16)
            // Beim Tippen braucht die iPhone-Tastatur den Platz.
            if focused { Spacer(minLength: 10) } else {
                Spacer(minLength: 8)
                KeyboardKeys(middle: rowMiddle)
            }
        }
        // Die Tasten hängen am Rand des iPhones wie die untere Reihe des Pults; der Tastatur von iOS weicht die Seite weiter aus.
        .ignoresSafeArea(.container, edges: .bottom)
        .pageBackground()
    }

    /// So hoch über dem unteren Rand liegt auf dem Pult die Mitte von „Apps, Groß, Tastatur“.
    private var rowMiddle: CGFloat {
        let screen = Screen.size
        return screen.height - PultLayout(size: screen, safeTop: 0, large: size.isAccessibilitySize).rowY
    }

    private var line: some View {
        let look = Self.placeholder(T("kb.placeholder"), screen: Screen.size.width, large: size.isAccessibilitySize)
        return HStack(spacing: 12) {
            HStack(spacing: Self.gap) {
                Image(systemName: "keyboard").font(.system(size: 20)).foregroundStyle(Palette.sub).frame(width: Self.icon).accessibilityHidden(true)
                ZStack(alignment: .leading) {
                    // Eigener Vorgabetext: Der von iOS bliebe einzeilig und würde bei großer Schrift abgeschnitten.
                    if text.isEmpty {
                        Text(T("kb.placeholder")).font(.system(size: look.size, weight: .medium)).foregroundStyle(Palette.hint)
                            .lineLimit(look.lines).fixedSize(horizontal: false, vertical: true)
                            .allowsHitTesting(false).accessibilityHidden(true)
                    }
                    field
                }
            }
            .padding(.horizontal, Self.edge).padding(.vertical, 6).frame(minHeight: 60)
            .contentShape(Rectangle())
            .onTapGesture { focused = true }
            .overlay(RoundedRectangle(cornerRadius: 30, style: .circular).strokeBorder(focused ? Palette.blue : Palette.rim, lineWidth: 1.5))
            Button(action: send) {
                Image(systemName: "arrow.up").font(.system(size: 24, weight: .semibold))
                    .foregroundStyle(text.isEmpty ? Palette.sub : Palette.onBlue)
                    .frame(width: 60, height: 60)
                    .background(text.isEmpty ? Palette.neutral : Palette.blue, in: Circle())
                    .contentShape(Circle())
            }
            .buttonStyle(PressShrink())
            .disabled(sending || text.isEmpty)
            .accessibilityLabel(T("kb.send"))
        }
    }

    private static let edge: CGFloat = 18, icon: CGFloat = 26, gap: CGFloat = 8

    /// Vorgabetext im Feld: eine Zeile, wo sie in 16 pt passt; sonst zwei. Bei größter Schrift 24 pt, nie abgeschnitten.
    static func placeholder(_ text: String, screen: CGFloat, large: Bool) -> (size: CGFloat, lines: Int) {
        let room = min(screen, 480) - 48 - 72 - 2 * edge - icon - gap - 2, base: CGFloat = large ? 24 : 20
        let one = Fit.size([text], in: room, base, least: 0.1, weight: .medium)
        if one >= (large ? 24 : 16) { return (one, 1) }
        return (Fit.block(text, in: CGSize(width: room, height: 200), large ? 24 : 17, lines: 2, weight: .medium), 2)
    }

    private var field: some View {
        TextField("", text: $text)
            .focused($focused)
            .submitLabel(.send)
            .onSubmit(send)
            .onChange(of: text) { _, new in if !new.isEmpty { sent = false } }
            .font(StyleFont.text(20, .medium)).foregroundStyle(Palette.ink)
            .accessibilityLabel(T("kb.placeholder"))
    }

    @ViewBuilder private var message: some View {
        if let e = failed ?? store.note { FaultLine(text: store.sentence(e)) }
        else if store.needsTurnOn { Text(T("tv.turnOn")).fontWeight(.semibold).foregroundStyle(Palette.ink) }
        else if sent { Text(T("kb.sent")).foregroundStyle(Palette.sub) }
        else if store.link != .ready { FaultLine(text: store.sentence(store.link == .silent ? .notReachable : .needsPairing)) }
        else if store.current?.brand == .androidTV { Text(T("kb.atvHint")).foregroundStyle(Palette.sub) }
    }

    /// Dieselbe Breite wie auf dem Pult.
    private var pillar: CGFloat { Screen.isNarrow ? 86 : 108 }

    private func surfaces(_ area: CGSize) -> some View {
        HStack(spacing: 12) {
            SwipePad(size: CGSize(width: max(100, area.width - pillar - 12), height: area.height), large: size.isAccessibilitySize)
            VolumePillar(size: CGSize(width: pillar, height: area.height), large: size.isAccessibilitySize, edge: Self.arrowEdge(area.height))
        }
    }

    /// Pfeile, Plus und Minus stehen gleich weit vom Rand.
    static func arrowEdge(_ height: CGFloat) -> CGFloat { height < 235 ? 30 : 44 }

    private func send() {
        guard !text.isEmpty, !sending else { return }
        sending = true; sent = false; failed = nil
        Task {
            // „Gesendet“ erst, wenn der Fernseher den Text angenommen hat; sonst bleibt er stehen.
            sent = await store.type(text)
            if sent {
                text = ""
                if UIAccessibility.isVoiceOverRunning { AccessibilityNotification.Announcement(T("kb.sent")).post() }
            } else {
                failed = store.lastError
                if let failed, UIAccessibility.isVoiceOverRunning { AccessibilityNotification.Announcement(store.sentence(failed)).post() }
            }
            sending = false
        }
    }
}

/// Wischen in eine Richtung ist ein Pfeil, Tippen ist OK; die Pfeile am Rand lassen sich auch antippen.
private struct SwipePad: View {
    @Environment(TVStore.self) private var store
    let size: CGSize
    let large: Bool

    var body: some View {
        let ready = store.isLit, shape = Pillar(side: .left, outer: 54, inner: 22), room = max(40, size.width - 108)
        ZStack {
            shape.fill(ready ? Palette.pad : Palette.idle)
            VStack(spacing: 4) {
                Text(T("kb.swipe")).font(.system(size: Fit.size([T("kb.swipe")], in: room, large ? 26 : 20, least: 0.5), weight: .semibold)).foregroundStyle(Palette.ink).lineLimit(1)
                Text(T("kb.tapOK")).font(.system(size: Fit.size(T("kb.tapOK").split(separator: " ").map(String.init), in: room, large ? 20 : 15, least: 0.7, weight: .medium))).foregroundStyle(Palette.sub)
            }
            .multilineTextAlignment(.center).frame(width: room)
            arrow(.up, "chevron.up", 0, -1)
            arrow(.down, "chevron.down", 0, 1)
            arrow(.left, "chevron.left", -1, 0)
            arrow(.right, "chevron.right", 1, 0)
        }
        .frame(width: size.width, height: size.height)
        .contentShape(shape)
        .onTapGesture { store.press(.ok) }
        .highPriorityGesture(DragGesture(minimumDistance: 18).onEnded { v in
            let dx = v.translation.width, dy = v.translation.height
            if abs(dx) > abs(dy) { store.press(dx > 0 ? .right : .left) } else { store.press(dy > 0 ? .down : .up) }
        })
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(T("kb.pad"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { store.press(.ok) }
        .accessibilityAction(named: T("key.up")) { store.press(.up) }
        .accessibilityAction(named: T("key.down")) { store.press(.down) }
        .accessibilityAction(named: T("key.left")) { store.press(.left) }
        .accessibilityAction(named: T("key.right")) { store.press(.right) }
    }

    private func arrow(_ key: TVKey, _ symbol: String, _ dx: CGFloat, _ dy: CGFloat) -> some View {
        let edge = KeyboardView.arrowEdge(size.height)
        return Button { store.press(key) } label: {
            Image(systemName: symbol).font(.system(size: 25, weight: .semibold))
                .foregroundStyle(store.isLit ? Palette.onPad : Palette.sub)
                .frame(width: 56, height: 56).contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
        .offset(x: dx * (size.width / 2 - 38), y: dy * (size.height / 2 - edge))
    }
}

/// Spalten einer Tastenreihe, in der alle Wörter gleich groß sind: gleich breit, wo es fast in voller Größe passt; sonst nach Wortbreite.
/// Mehrere Wörter („Abspielen / Pause“) dürfen umbrechen, einzelne nicht.
struct KeyColumns {
    let size: CGFloat
    let widths: [CGFloat]
    static let gap: CGFloat = 6

    init(_ words: [String], in width: CGFloat, _ base: CGFloat, weight: UIFont.Weight) {
        let parts = words.map { $0.split(separator: " ").map(String.init) }, one = width / CGFloat(max(1, words.count))
        let even = Fit.size(parts.flatMap { $0 }, in: one - Self.gap, base, least: 0.5, weight: weight)
        guard even < base * 0.9 else { size = even; widths = words.map { _ in one }; return }
        func need(_ points: CGFloat) -> [CGFloat] {
            parts.map { word in max(44, (word.map { Fit.width($0, points, weight) }.max() ?? 0) + Self.gap) }
        }
        var now = base
        while now > base * 0.6, need(now).reduce(0, +) > width { now -= 0.25 }
        let least = need(now), rest = max(0, width - least.reduce(0, +)) / CGFloat(max(1, words.count))
        size = now
        widths = least.map { $0 + rest }
    }
}

/// Zurück, Start, Stumm und Abspielen. Wo die Marke zwei getrennte Befehle hat, stehen Abspielen und Pause als zwei Tasten da:
/// Zapuno weiß nicht, was gerade läuft, und behauptet es auch nicht.
private struct KeyboardKeys: View {
    @Environment(TVStore.self) private var store
    @Environment(\.dynamicTypeSize) private var size
    /// Abstand der Mitte vom unteren Rand.
    let middle: CGFloat

    private var keys: [(TVKey, String)] {
        let toggles = store.current?.brand.playToggles != false
        let play: [(TVKey, String)] = toggles ? [(.play, "playpause")] : [(.play, "play"), (.pause, "pause")]
        return [(.back, "arrow.uturn.backward"), (.home, "house"), (.mute, "speaker.slash")] + play
    }

    var body: some View {
        let list = keys, large = size.isAccessibilitySize
        let words = list.map { store.current?.brand.word($0.0) ?? "" }
        let weight: UIFont.Weight = large ? .semibold : .medium
        let row = KeyColumns(words, in: min(Screen.size.width, 440) - 16, large ? 19 : 16, weight: weight)
        let two = words.indices.contains { Fit.width(words[$0], row.size, weight) > row.widths[$0] - 2 }
        // Zeichen und erste Zeile stehen mittig auf der Höhe der unteren Reihe des Pults; eine zweite Zeile braucht Platz darunter.
        let height: CGFloat = two ? 82 : 60, below = max(two && middle >= 50 ? 14 : 4, middle - (height - 32))
        HStack(alignment: .top, spacing: 0) {
            ForEach(list.indices, id: \.self) { i in
                SymbolKey(symbol: list[i].1, word: words[i], wordSize: row.size, symbolSize: 26, bold: large, color: store.isLit ? Palette.ink : Palette.sub, lines: 2, size: CGSize(width: row.widths[i], height: height)) {
                    store.press(list[i].0)
                }
            }
        }
        .padding(.bottom, below)
    }
}
