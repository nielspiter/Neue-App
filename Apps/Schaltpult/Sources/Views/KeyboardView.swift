import SwiftUI
import Accessibility

/// Tastatur: Schreibzeile oben, darunter die Wischfläche in Steuern-Blau und die Ton-Säule an ihrem gewohnten Rand.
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
            PageHead(title: T("key.keyboard"), oneLine: true) { nav.close(.keyboard) }
            VStack(alignment: .leading, spacing: 10) {
                if canType { line } else { Text(T("kb.notSupported")).foregroundStyle(Palette.ink) }
                if store.pauseKey != nil { moved }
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

    /// So hoch über dem unteren Rand liegt auf dem Pult die Mitte von „Apps, Große Tasten, Tastatur“.
    private var rowMiddle: CGFloat {
        let screen = Screen.size
        return screen.height - PultLayout(size: screen, safeTop: 0, large: size.isAccessibilitySize).rowY
    }

    /// Solange eine App läuft, liegt auf dem Pult „Pause“ an der Stelle von „Ziffern“ (Roku: „Info“). Dann ist die Taste hier.
    private var moved: some View {
        let digits = store.current?.brand.hasDigits != false
        return Button { if digits { nav.openDigits() } else { store.press(.info) } } label: {
            HStack(spacing: Self.gap) {
                Group { if digits { Text(verbatim: "123").font(.system(size: 17, weight: .semibold)) } else { Image(systemName: "info.circle").font(.system(size: 20, weight: .medium)) } }
                    .frame(minWidth: Self.icon + 8)
                Text(T(digits ? "pult.digits" : "key.info")).font(.system(size: size.isAccessibilitySize ? 22 : 17, weight: .semibold)).lineLimit(1)
            }
            .foregroundStyle(Palette.blue)
            .frame(minHeight: 44)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
        .accessibilityLabel(T(digits ? "pult.digits" : "key.info"))
    }

    /// Wenig Platz und noch eine Taste darüber: Dann weicht der Hinweis, wie man bei Google TV schreibt.
    private var showsTip: Bool { store.current?.brand == .androidTV && !(store.pauseKey != nil && (Screen.isLow || size.isAccessibilitySize)) }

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
        else if showsTip { Text(T("kb.atvHint")).foregroundStyle(Palette.sub) }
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
struct SwipePad: View {
    @Environment(TVStore.self) private var store
    let size: CGSize
    let large: Bool

    var body: some View {
        let ready = store.isLit, shape = Pillar(side: .left, outer: 54, inner: 22)
        ZStack {
            shape.fill(ready ? Palette.pad : Palette.idle)
            // Dieselbe Scheibe wie auf dem Pult. Sie fängt keinen Finger ab: Tippen und Wischen gelten auf der ganzen Fläche, auch auf ihr.
            CoreDisc(word: T("key.ok"), size: Self.disc(size, large: large), base: large ? 34 : 24, off: !ready).allowsHitTesting(false)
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
        .accessibilityHint(T("kb.tapOK"))
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { store.press(.ok) }
        .accessibilityAction(named: T("key.up")) { store.press(.up) }
        .accessibilityAction(named: T("key.down")) { store.press(.down) }
        .accessibilityAction(named: T("key.left")) { store.press(.left) }
        .accessibilityAction(named: T("key.right")) { store.press(.right) }
    }

    /// So groß wie auf dem Pult, mit mindestens 12 pt Luft bis zu den Pfeilen (halbes Zeichen: 8 pt).
    static func disc(_ size: CGSize, large: Bool) -> CGFloat {
        let side = size.width / 2 - 38, high = size.height / 2 - KeyboardView.arrowEdge(size.height)
        return min(large ? 100 : 108, 2 * (min(side, high) - 20))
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
    /// So viel Luft bleibt zwischen zwei Wörtern mindestens.
    static let gap: CGFloat = 10

    /// Welche Tasten nebeneinander stehen: alle in einer Reihe, sonst in zweien (dann die ersten drei oben). Bei größter Schrift gehen
    /// fast volle Größe, sonst 13 pt vor der einen Reihe. Auf 320 pt breiten iPhones stehen fünf Tasten immer in zweien: Sonst klebten sie
    /// aneinander.
    static func rows(_ words: [String], in width: CGFloat, _ base: CGFloat, weight: UIFont.Weight, large: Bool) -> [[Int]] {
        let all = Array(words.indices)
        let isTight = width < 330 && words.count > 4
        guard words.count > 3, isTight || KeyColumns(words, in: width, base, weight: weight).size < (large ? base * 0.9 : 13) else { return [all] }
        return [Array(all.prefix(3)), Array(all.dropFirst(3))]
    }

    /// Drei gleich breite Spalten für zwei Reihen.
    static func thirds(_ words: [String], in width: CGFloat, _ base: CGFloat, weight: UIFont.Weight) -> KeyColumns {
        let parts = words.flatMap { $0.split(separator: " ").map(String.init) }, one = width / 3
        return KeyColumns(size: Fit.size(parts, in: one - gap, base, least: 0.5, weight: weight), widths: [one, one, one])
    }

    private init(size: CGFloat, widths: [CGFloat]) { self.size = size; self.widths = widths }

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

/// Höhe einer Reihe und die Luft unter der letzten: Kein Wort klebt am Rand des iPhones.
enum KeyRow {
    /// `two`: Ein Wort steht in zwei Zeilen.
    static func height(two: Bool) -> CGFloat { two ? 86 : 60 }
    /// Mitte wie die untere Reihe des Pults; bei zwei Reihen oder zwei Zeilen rückt sie höher, wenn es sonst eng würde.
    static func below(middle: CGFloat, two: Bool, rows: Int) -> CGFloat {
        max(rows > 1 ? 22 : (two ? 14 : 8), middle - (height(two: two) - 32))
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
        let weight: UIFont.Weight = large ? .semibold : .medium, base: CGFloat = large ? 19 : 16
        let width = min(Screen.size.width, 440) - 16, rows = KeyColumns.rows(words, in: width, base, weight: weight, large: large)
        // Zwei Reihen: alle Spalten gleich breit, die untere steht mittig.
        let looks = rows.count == 1 ? [KeyColumns(words, in: width, base, weight: weight)] : rows.map { _ in KeyColumns.thirds(words, in: width, base, weight: weight) }
        VStack(spacing: 4) {
            ForEach(rows.indices, id: \.self) { r in row(rows[r].map { list[$0] }, rows[r].map { words[$0] }, looks[r], weight, rows: rows.count, isLast: r == rows.count - 1) }
        }
    }

    private func row(_ keys: [(TVKey, String)], _ words: [String], _ look: KeyColumns, _ weight: UIFont.Weight, rows: Int, isLast: Bool) -> some View {
        let two = words.indices.contains { Fit.width(words[$0], look.size, weight) > look.widths[$0] - 2 }
        // Zeichen und erste Zeile stehen mittig auf der Höhe der unteren Reihe des Pults; eine zweite Zeile braucht Platz darunter.
        let height = KeyRow.height(two: two), below = KeyRow.below(middle: middle, two: two, rows: rows)
        return HStack(alignment: .top, spacing: 0) {
            ForEach(keys.indices, id: \.self) { i in
                SymbolKey(symbol: keys[i].1, word: words[i], wordSize: look.size, symbolSize: 26, bold: weight == .semibold, color: store.isLit ? Palette.ink : Palette.sub, lines: 2, size: CGSize(width: look.widths[i], height: height)) {
                    store.press(keys[i].0)
                }
            }
        }
        .padding(.bottom, isLast ? below : 0)
    }
}
