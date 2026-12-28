import SwiftUI
import Accessibility

/// Tastatur: Beim Öffnen steht die Schreibmarke im Feld und die iPhone-Tastatur ist offen. Darüber liegen Wischfläche (Steuern-Blau) und
/// Ton-Säule; wer nur Pfeile braucht, hat sie also sofort. Ist die iPhone-Tastatur zu, sind beide größer und liegen unten am Daumen.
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
    /// Bildschirmfoto eines kleineren iPhones: Die echte Tastatur gehörte zum großen Bildschirm. Dort steht eine graue Fläche in ihrer Größe.
    private var drawsKeyboard: Bool { ShotArgs.frame != nil && opensTyping }
    private var isTyping: Bool { focused || drawsKeyboard }
    private var opensTyping: Bool {
        KeyboardStage.opensTyping(canType: canType, isLit: store.isLit, hasTip: showsTip, height: Screen.size.height, large: size.isAccessibilitySize) && !ShotArgs.has("closed")
    }

    var body: some View {
        VStack(spacing: 0) {
            PageHead(title: T("key.keyboard"), oneLine: true) { nav.close(.keyboard) }
            VStack(alignment: .leading, spacing: 10) {
                if canType { line } else { Text(T("kb.notSupported")).foregroundStyle(Palette.ink) }
                if store.pauseKey != nil && !(isTyping && Self.isShort) { moved }
                message
            }
            .font(StyleFont.text(15))
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24).padding(.top, 8).padding(.bottom, 14)
            GeometryReader { geo in stage(geo.size) }
            if drawsKeyboard { Palette.neutral.frame(height: 253).accessibilityHidden(true) }
        }
        // Die Tasten hängen am Rand des iPhones wie die untere Reihe des Pults; der Tastatur von iOS weicht die Seite weiter aus.
        .ignoresSafeArea(.container, edges: .bottom)
        .pageBackground()
        // Einem Fernseher, der aus ist oder nicht antwortet, schreibt niemand: Dann bleibt zu lesen, was los ist.
        .onAppear { if opensTyping && !drawsKeyboard { focused = true } }
    }

    /// iPhone SE mit größerer Anzeige: Beim Tippen reicht der Platz nur für Feld und Pfeile.
    private static var isShort: Bool { Screen.size.height < 600 }

    /// Pfeile, Ton und Tastenreihe unten, über der iPhone-Tastatur bzw. am Rand des iPhones; was übrig ist, bleibt darüber frei.
    private func stage(_ area: CGSize) -> some View {
        let plan = keys, below = isTyping ? 8 : rowMiddle
        let row = plan.height(middle: below), s = KeyboardStage(area: area.height, row: row, typing: isTyping, winds: canWind && store.pauseKey == nil)
        return VStack(spacing: 0) {
            if s.showsWinds { winds.frame(maxWidth: .infinity, alignment: .trailing).padding(.horizontal, 24) }
            Spacer(minLength: 0)
            if s.pad > 0 { surfaces(CGSize(width: area.width - 32, height: s.pad)) }
            if s.showsRow { KeyboardKeys(plan: plan, middle: below).padding(.top, KeyboardStage.gap) } else { Color.clear.frame(height: 8) }
        }
        .frame(width: area.width, height: area.height)
    }

    /// Zurück, Start, Stumm und Abspielen. Wo die Marke zwei getrennte Befehle hat, stehen Play und Pause als zwei Tasten da:
    /// Zapuno weiß nicht, was gerade läuft, und behauptet es auch nicht.
    private var keys: KeyPlan {
        let brand = store.current?.brand
        return KeyPlan(KeyPlan.keys(toggles: brand?.playToggles != false, winds: canWind && !isTyping).map { Self.key($0.0, $0.1, $0.2, brand) },
                       screen: Screen.size.width, large: size.isAccessibilitySize)
    }

    /// Spulen: Ist die iPhone-Tastatur offen, reicht der Platz für eine zweite Reihe nicht. Dann stehen beide oben.
    private var canWind: Bool { store.current?.brand.canWind == true }

    /// Die beiden Pfeile zum Spulen erklären sich ohne Wort; VoiceOver nennt sie ganz.
    private static func key(_ key: TVKey, _ symbol: String, _ text: String, _ brand: TVBrand?) -> KeyPlan.Key {
        if TVKey.winds.contains(key) { return (key, symbol, "", T(text)) }
        return (key, symbol, T(text), brand?.word(key) ?? T(text))
    }

    /// So hoch über dem unteren Rand liegt auf dem Pult die Mitte von „Apps, Große Tasten, Tastatur“.
    private var rowMiddle: CGFloat {
        let screen = Screen.size
        return screen.height - PultLayout(size: screen, safeTop: 0, large: size.isAccessibilitySize).rowY
    }

    /// Solange eine App läuft, liegt auf dem Pult „Pause“ an der Stelle von „Ziffern“ (Roku: „Info“). Dann ist die Taste hier.
    private var moved: some View {
        HStack(spacing: 0) {
            info
            Spacer(minLength: 0)
            if canWind && isTyping { winds }
        }
    }

    private var winds: some View {
        HStack(spacing: 0) {
            wind(.rewind, "backward", "key.rewind")
            wind(.forward, "forward", "key.forward").padding(.trailing, -12)
        }
    }

    private func wind(_ key: TVKey, _ symbol: String, _ text: String) -> some View {
        Button { store.press(key) } label: {
            Image(systemName: symbol).font(.system(size: 20, weight: .medium)).foregroundStyle(Palette.blue)
                .frame(width: 48, height: 44).contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
        .accessibilityLabel(T(text))
        .accessibilityShowsLargeContentViewer { Label(T(text), systemImage: symbol) }
    }

    private var info: some View {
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
                // Offen schließt das Zeichen die iPhone-Tastatur: Dann werden die Pfeile größer, und alle Tasten sind da.
                Button { focused.toggle() } label: {
                    Image(systemName: isTyping ? "keyboard.chevron.compact.down" : "keyboard").font(.system(size: 20)).foregroundStyle(isTyping ? Palette.blue : Palette.sub)
                        .frame(width: Self.icon + Self.edge + Self.gap, height: 48).contentShape(Rectangle())
                }
                .buttonStyle(PressShrink())
                .padding(.leading, -Self.edge).padding(.trailing, -Self.gap)
                .accessibilityLabel(T(isTyping ? "kb.close" : "kb.open"))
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
            .overlay(RoundedRectangle(cornerRadius: 30, style: .circular).strokeBorder(isTyping ? Palette.blue : Palette.rim, lineWidth: isTyping ? 2 : 1.5))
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
        else if showsTip && !(isTyping && KeyboardStage.tipNeedsRoom(height: Screen.size.height, large: size.isAccessibilitySize)) { Text(T("kb.atvHint")).foregroundStyle(Palette.sub) }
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
    static func arrowEdge(_ height: CGFloat) -> CGFloat { height < 160 ? 24 : (height < 235 ? 30 : 44) }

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

/// Was unter dem Feld Platz hat. Beim Tippen gehen Pfeile und OK vor der Tastenreihe; ist die iPhone-Tastatur zu, wachsen die Pfeile, aber
/// nie so weit, dass der Daumen von oben nach unten umgreifen muss.
struct KeyboardStage {
    /// Höhe von Wischfläche und Ton-Säule; 0: kein Platz (lange Fehlermeldung).
    let pad: CGFloat
    let showsRow: Bool
    /// Offene iPhone-Tastatur: Zurück- und Vorspulen über der Wischfläche, auch wenn Zapuno nicht weiß, ob etwas läuft. Nur auf
    /// 320 pt breiten iPhones (SE und mini mit größerer Anzeige) fehlt dafür der Platz; dort kommen sie, sobald die Tastatur zu ist.
    let showsWinds: Bool
    /// 44 Taste und 10 Abstand.
    static let windRow: CGFloat = 54
    static let gap: CGFloat = 12, least: CGFloat = 140, typing: CGFloat = 240, resting: CGFloat = 340

    init(area: CGFloat, row: CGFloat, typing: Bool, winds: Bool = false) {
        guard typing else {
            showsWinds = false
            showsRow = true
            pad = max(160, min(Self.resting, area - row - Self.gap))
            return
        }
        showsRow = area >= 200 + Self.gap + row
        let all = area - (showsRow ? Self.gap + row : 8)
        showsWinds = winds && all - Self.windRow >= Self.least
        let room = all - (showsWinds ? Self.windRow : 0)
        pad = room < Self.least ? 0 : min(Self.typing, room)
    }

    /// Gleich tippen? Nicht, wo die Marke keinen Text annimmt (Sony, Philips) oder der Fernseher gerade nichts annimmt, und nicht, wo die
    /// iPhone-Tastatur den Hinweis zu Google TV verdeckte, der vor dem Tippen kommen muss.
    static func opensTyping(canType: Bool, isLit: Bool, hasTip: Bool, height: CGFloat, large: Bool) -> Bool {
        canType && isLit && !(hasTip && tipNeedsRoom(height: height, large: large))
    }
    static func tipNeedsRoom(height: CGFloat, large: Bool) -> Bool { height < 600 || large }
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

    /// So groß wie auf dem Pult (über der iPhone-Tastatur 88), mit mindestens 12 pt Luft bis zu den Pfeilen (halbes Zeichen: 8 pt).
    static func disc(_ size: CGSize, large: Bool) -> CGFloat {
        let side = size.width / 2 - 38, high = size.height / 2 - KeyboardView.arrowEdge(size.height)
        return min(size.height <= KeyboardStage.typing ? 88 : (large ? 100 : 108), 2 * (min(side, high) - 20))
    }

    private func arrow(_ key: TVKey, _ symbol: String, _ dx: CGFloat, _ dy: CGFloat) -> some View {
        let edge = KeyboardView.arrowEdge(size.height)
        return Button { store.press(key) } label: {
            Image(systemName: symbol).font(.system(size: 25, weight: .semibold))
                .foregroundStyle(store.isLit ? Palette.onPad : Palette.sub)
                // Nie über den Rand der Fläche hinaus.
                .frame(width: 56, height: min(56, 2 * edge)).contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
        .offset(x: dx * (size.width / 2 - 38), y: dy * (size.height / 2 - edge))
    }
}

/// Gleich breite Spalten einer Tastenreihe, in der auch alle Wörter gleich groß sind. Mehrere Wörter („Play / Pause“) dürfen umbrechen,
/// einzelne nicht.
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
        let isTight = (width < 330 && words.count > 4) || words.count > 5
        guard words.count > 3, isTight || KeyColumns(words, in: width, base, weight: weight).size < (large ? base * 0.9 : 13) else { return [all] }
        return [Array(all.prefix(3)), Array(all.dropFirst(3))]
    }

    /// Drei gleich breite Spalten für zwei Reihen.
    static func thirds(_ words: [String], in width: CGFloat, _ base: CGFloat, weight: UIFont.Weight) -> KeyColumns {
        let parts = words.flatMap { $0.split(separator: " ").map(String.init) }, one = width / 3
        return KeyColumns(size: Fit.size(parts, in: one - gap, base, least: 0.5, weight: weight), widths: [one, one, one])
    }

    /// Zwei Reihen, von denen eine vier Tasten hat: jede füllt die Breite, alle Wörter sind gleich groß.
    static func stacked(_ rows: [[String]], in width: CGFloat, _ base: CGFloat, weight: UIFont.Weight) -> [KeyColumns] {
        let sizes = rows.map { KeyColumns($0, in: $0.count < 3 ? width * CGFloat($0.count) / 3 : width, base, weight: weight).size }
        return rows.map { row in
            let columns = max(3, row.count)
            return KeyColumns(size: sizes.min() ?? base, widths: Array(repeating: width / CGFloat(columns), count: columns))
        }
    }

    private init(size: CGFloat, widths: [CGFloat]) { self.size = size; self.widths = widths }

    init(_ words: [String], in width: CGFloat, _ base: CGFloat, weight: UIFont.Weight) {
        let parts = words.flatMap { $0.split(separator: " ").map(String.init) }, one = width / CGFloat(max(1, words.count))
        size = Fit.size(parts, in: one - Self.gap, base, least: 0.5, weight: weight)
        widths = words.map { _ in one }
    }
}

/// Höhe einer Reihe und die Luft unter der letzten: Kein Wort klebt am Rand des iPhones.
enum KeyRow {
    static let gap: CGFloat = 4
    /// `two`: Ein Wort steht in zwei Zeilen.
    static func height(two: Bool) -> CGFloat { two ? 86 : 60 }
    /// Mitte wie die untere Reihe des Pults; bei zwei Reihen oder zwei Zeilen rückt sie höher, wenn es sonst eng würde.
    static func below(middle: CGFloat, two: Bool, rows: Int) -> CGFloat {
        max(rows > 1 ? 22 : (two ? 14 : 8), middle - (height(two: two) - 32))
    }
}

/// Aufteilung der Tastenreihe: 16 pt Rand, alle Spalten gleich breit, eine Reihe oder zwei.
struct KeyPlan {
    typealias Key = (key: TVKey, symbol: String, word: String, spoken: String)
    let keys: [Key]
    let rows: [[Int]]
    let looks: [KeyColumns]
    let weight: UIFont.Weight
    static func width(_ screen: CGFloat) -> CGFloat { min(screen, 440) - 32 }

    /// Taste, Zeichen und Text des kurzen Worts. `winds`: mit Zurück- und Vorspulen links und rechts von Play und Pause.
    static func keys(toggles: Bool, winds: Bool = false) -> [(TVKey, String, String)] {
        let play: [(TVKey, String, String)] = toggles ? [(.play, "playpause", "key.playpause.short")] : [(.play, "play", "key.play.short"), (.pause, "pause", "key.pause")]
        return [(.back, "arrow.uturn.backward", "key.back"), (.home, "house", "key.home"), (.mute, "speaker.slash", "key.mute")]
            + (winds ? [(.rewind, "backward", "key.rewind")] + play + [(.forward, "forward", "key.forward")] : play)
    }

    init(_ keys: [Key], screen: CGFloat, large: Bool) {
        self.keys = keys
        weight = large ? .semibold : .medium
        let words = keys.map { $0.word }, width = Self.width(screen), base: CGFloat = large ? 19 : 16, art = weight
        rows = KeyColumns.rows(words, in: width, base, weight: art, large: large)
        // Zwei Reihen: Die untere steht mittig unter der oberen.
        if rows.count == 1 { looks = [KeyColumns(words, in: width, base, weight: art)] }
        else if rows.contains(where: { $0.count > 3 }) { looks = KeyColumns.stacked(rows.map { $0.map { words[$0] } }, in: width, base, weight: art) }
        else { looks = rows.map { _ in KeyColumns.thirds(words, in: width, base, weight: art) } }
    }

    /// Steht in dieser Reihe ein Wort in zwei Zeilen?
    func two(_ r: Int) -> Bool { rows[r].enumerated().contains { i, k in Fit.width(keys[k].word, looks[r].size, weight) > looks[r].widths[i] - 2 } }
    /// `middle`: Abstand der Mitte vom unteren Rand.
    func below(middle: CGFloat) -> CGFloat { KeyRow.below(middle: middle, two: two(rows.count - 1), rows: rows.count) }
    func height(middle: CGFloat) -> CGFloat {
        rows.indices.reduce(0) { $0 + KeyRow.height(two: two($1)) } + KeyRow.gap * CGFloat(rows.count - 1) + below(middle: middle)
    }
}

private struct KeyboardKeys: View {
    @Environment(TVStore.self) private var store
    let plan: KeyPlan
    let middle: CGFloat

    var body: some View {
        VStack(spacing: KeyRow.gap) { ForEach(plan.rows.indices, id: \.self) { row($0) } }
            .padding(.bottom, plan.below(middle: middle))
    }

    private func row(_ r: Int) -> some View {
        let look = plan.looks[r], shown = plan.rows[r].map { plan.keys[$0] }
        // Zeichen und erste Zeile stehen mittig auf der Höhe der unteren Reihe des Pults; eine zweite Zeile braucht Platz darunter.
        let height = KeyRow.height(two: plan.two(r))
        return HStack(alignment: .top, spacing: 0) {
            ForEach(shown.indices, id: \.self) { i in
                SymbolKey(symbol: shown[i].symbol, word: shown[i].word, spoken: shown[i].spoken, wordSize: look.size, symbolSize: 26, bold: plan.weight == .semibold,
                          color: store.isLit ? Palette.ink : Palette.sub, lines: 2, size: CGSize(width: look.widths[i], height: height)) {
                    store.press(shown[i].key)
                }
            }
        }
    }
}
