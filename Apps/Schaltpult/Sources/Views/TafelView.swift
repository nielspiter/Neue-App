import SwiftUI

/// Tafel („Große Tasten“): wenige riesige Tasten für Eltern, Großeltern oder Kinder, in denselben Farben wie das Pult.
/// Geschützt sind nur die Lieblingssender (Schloss): „Sender ändern“ 2 s halten öffnet sie, „Fertig“ schließt wieder. Ist noch keiner eingetragen,
/// gibt es nichts zu schützen: Das Wort fehlt, und die leeren Kreise sind Tasten.
struct TafelView: View {
    @Environment(TVStore.self) private var store
    @Environment(\.dynamicTypeSize) private var size
    @Environment(\.accessibilityReduceMotion) private var still
    @AppStorage(Prefs.favouritesKey) private var favouritesRaw = ""
    @State private var unlocked = ShotArgs.has("unlocked")
    /// Gesperrt angetippt: 3 s lang steht dort „Gedrückt halten“.
    @State private var howTo = LockHint()
    @State private var editing: Int?
    @State private var draft = ""
    @State private var draftName = ""

    private var favourites: [Favourite] { Favourite.list(from: favouritesRaw) }
    /// Ohne Sendernummern (Roku) gibt es keine Lieblingssender und nichts zu sperren.
    private var hasFavourites: Bool { store.current?.brand.hasDigits != false }

    var body: some View {
        GeometryReader { geo in
            let inset = geo.safeAreaInsets
            let screen = CGSize(width: geo.size.width, height: geo.size.height + inset.top + inset.bottom)
            let layout = TafelLayout(size: screen, safeTop: inset.top, large: size.isAccessibilitySize, favourites: hasFavourites)
            canvas(layout)
                .frame(width: layout.width, height: layout.height)
                .frame(width: geo.size.width)
                .offset(y: -inset.top)
        }
        .pageBackground()
        .alert(T("tafel.editTitle"), isPresented: Binding(get: { editing != nil }, set: { if !$0 { editing = nil } })) {
            TextField(T("tafel.editName"), text: $draftName)
            TextField(T("tafel.editNumber"), text: $draft).keyboardType(.numberPad)
            Button(T("common.save")) { save() }.disabled(Favourite.lacksNumber(name: draftName, number: draft))
            Button(T("common.cancel"), role: .cancel) { editing = nil }
        } message: { Text(T("tafel.needsNumber")) }
    }

    private var isEmpty: Bool { hasFavourites && favourites.allSatisfy(\.isEmpty) }
    /// Tippen auf einen Lieblingssender ändert ihn, statt umzuschalten.
    private var isOpen: Bool { unlocked || isEmpty }

    private func canvas(_ layout: TafelLayout) -> some View {
        ZStack {
            TafelHead(layout: layout, unlocked: $unlocked, howTo: howTo, isEmpty: isEmpty)
            TafelKeys(layout: layout)
            ForEach(layout.circles.indices, id: \.self) { i in
                // Ein einzelnes leeres Feld bleibt gesperrt unsichtbar.
                if !favourites[i].isEmpty || isOpen {
                    FavouriteKey(favourite: favourites[i], side: layout.circles[i].width, large: layout.large, small: layout.small, unlocked: isOpen) {
                        draft = favourites[i].number; draftName = favourites[i].name; editing = i
                    }
                    .position(x: layout.circles[i].midX, y: layout.circles[i].midY)
                }
            }
            TafelBack(large: layout.large, height: layout.backHeight).position(x: layout.width / 2, y: layout.backY)
        }
        .animation(.easeInOut(duration: still ? 0.2 : 0.3), value: store.isLit)
        .accessibilityElement(children: .contain)
    }

    private func save() {
        guard let i = editing, !Favourite.lacksNumber(name: draftName, number: draft) else { editing = nil; return }
        var list = favourites
        list[i] = Favourite(name: draftName, number: draft)
        // Nach dem ersten bleiben auch die anderen beiden offen, bis jemand sperrt oder die Tafel verlässt.
        if !list.allSatisfy(\.isEmpty) { unlocked = true }
        favouritesRaw = Favourite.raw(list)
        editing = nil
    }
}

/// Titel, „Sender ändern“, Fernseher und daneben (kleines iPhone: darunter) „Stumm“ bzw. der nächste Schritt.
private struct TafelHead: View {
    @Environment(TVStore.self) private var store
    let layout: TafelLayout
    @Binding var unlocked: Bool
    let howTo: LockHint
    let isEmpty: Bool

    private var lockSize: CGFloat { layout.large ? 19 : 17 }
    /// Mit Abstand zum Fernseher, bei größter Schrift auch zum breiteren Titel.
    private var lockWidth: CGFloat { TafelEdit.room(layout) }
    private var hasLock: Bool { !layout.circles.isEmpty && !isEmpty }

    var body: some View {
        title
        if hasLock {
            TafelEdit(size: lockSize, width: lockWidth, unlocked: $unlocked, howTo: howTo)
                .position(x: layout.width - 24 - lockWidth / 2, y: layout.headY)
        }
        TVFace(size: layout.tv.size, echo: layout.small ? 24 : 30, mark: layout.small ? 22 : 28, showsNote: layout.small, showsName: layout.caption == nil)
            .position(x: layout.tv.midX, y: layout.tv.midY)
        if let box = layout.caption {
            caption.frame(width: box.width, height: box.height, alignment: .bottomLeading).position(x: box.midX, y: box.midY)
        }
        // Immer derselbe Platz: Beim Umschalten verschiebt sich nichts.
        Group {
            if store.link != .ready { StageSide(centered: true) } else { TafelMute(size: layout.mute.size, large: layout.large) }
        }
        .frame(width: layout.mute.width, height: layout.mute.height)
        .position(x: layout.mute.midX, y: layout.mute.midY)
    }

    /// Klein, welcher Fernseher es ist; ein kurzer Fehler geht vor.
    @ViewBuilder private var caption: some View {
        let base: CGFloat = layout.large ? 20 : 15
        if let note = store.note {
            Text(T(note.messageKey)).font(.system(size: 15, weight: .medium)).foregroundStyle(Palette.ink)
                .multilineTextAlignment(.leading).lineLimit(2).minimumScaleFactor(0.7)
        } else {
            Text(store.current?.name ?? "").font(.system(size: base, weight: .medium)).foregroundStyle(Palette.sub).lineLimit(1).minimumScaleFactor(0.7)
        }
    }

    /// Auf dem kleinen iPhone steht der Titel links vom Fernseher, in zwei Zeilen.
    private var title: some View {
        let text = T("tafel.title"), width = layout.small ? layout.tv.minX - 24 - 8 : layout.width - 48 - (hasLock ? 140 : 0)
        let base: CGFloat = layout.small ? 24 : (layout.large ? 36 : 32)
        let parts = layout.small ? text.split(separator: " ").map(String.init) : [text]
        return Text(text).font(.system(size: Fit.size(parts, in: width, base, least: 0.5), weight: .semibold)).lineLimit(layout.small ? 2 : 1)
            .foregroundStyle(Palette.ink)
            .frame(width: width, alignment: .leading)
            .accessibilityAddTraits(.isHeader)
            .position(x: 24 + width / 2, y: layout.headY)
    }

}

/// „Stumm“ auf der Tafel. „Ton einschalten“ steht an derselben Stelle, genauso groß.
struct TafelMute: View {
    @Environment(TVStore.self) private var store
    let size: CGSize
    let large: Bool

    /// Rand 12 je Seite, Zeichen 26, Abstand 8.
    static func points(_ word: String, in width: CGFloat, large: Bool) -> CGFloat { Fit.size([word], in: width - 58, large ? 24 : 18, least: 0.6) }

    var body: some View {
        let muted = store.offersUnmute
        let word = T(muted ? store.unmuteKey : "key.mute"), symbol = muted ? "speaker.wave.2" : "speaker.slash"
        Button { store.press(.mute) } label: {
            HStack(spacing: 8) {
                Image(systemName: symbol).font(.system(size: 20, weight: .medium)).frame(width: 26)
                Text(word).font(.system(size: Self.points(word, in: size.width, large: large), weight: .semibold)).lineLimit(1)
            }
            .foregroundStyle(muted ? Palette.onSound : (store.isLit ? Palette.ink : Palette.sub))
            .frame(width: size.width, height: size.height)
            .background { if muted { Capsule().fill(Palette.sound) } else { Capsule().strokeBorder(Palette.rim, lineWidth: 1) } }
            .contentShape(Capsule())
        }
        .buttonStyle(PressShrink())
        .modifier(MuteWords(word: word, symbol: symbol))
    }
}

/// „Gedrückt halten“: steht nach dem letzten Antippen volle 3 s da, auch wenn jemand mehrmals tippt.
@MainActor
@Observable
final class LockHint {
    private(set) var isShown = ShotArgs.has("asked")
    @ObservationIgnored private var clock: Task<Void, Never>?

    func show(for seconds: Double = 3) {
        clock?.cancel()
        isShown = true
        clock = Task {
            try? await Task.sleep(for: .seconds(seconds))
            if !Task.isCancelled { isShown = false }
        }
    }
}

/// „Sender ändern“ mit Schloss: 2 s halten öffnet, dabei füllt sich die Taste. Ein kurzer Tipp macht aus dem Wort für 3 s „Gedrückt
/// halten“, an derselben Stelle: Keine andere Taste rückt oder verschwindet. Offen steht dort „Fertig“.
struct TafelEdit: View {
    let size: CGFloat
    let width: CGFloat
    @Binding var unlocked: Bool
    let howTo: LockHint
    @State private var holding = ShotArgs.has("holding")
    static let seconds = 2.0
    /// Schloss 13 und Abstand 5.
    static let lock: CGFloat = 18

    static func room(_ layout: TafelLayout) -> CGFloat { layout.small ? layout.width - layout.tv.maxX - 24 - 12 : (layout.large ? 110 : 140) }

    /// „Sender ändern“, wo es neben dem Schloss ganz passt; sonst nur „Ändern“, notfalls etwas kleiner.
    static func title(_ full: String, short: String, size: CGFloat, width: CGFloat) -> (word: String, size: CGFloat) {
        let word = Fit.width(full, size) <= width - lock ? full : short
        return (word, Fit.size([word], in: width - lock, size, least: 0.65))
    }

    /// „Gedrückt halten“: in einer Zeile, wo es passt, sonst in zweien (höchstens 17 pt, zusammen unter 44 pt hoch).
    static func hold(_ text: String, size: CGFloat, width: CGFloat) -> (lines: [String], size: CGFloat) {
        if Fit.width(text, size) <= width { return ([text], size) }
        let lines = EchoText(text, size: 40).lines
        return (lines, Fit.size(lines, in: width, min(size, 17), least: 0.65))
    }

    @ViewBuilder private var face: some View {
        if unlocked {
            let word = T("common.done")
            Text(word).font(.system(size: Fit.size([word], in: width, size, least: 0.65), weight: .semibold)).lineLimit(1)
        } else if howTo.isShown {
            let look = Self.hold(T("tafel.hold"), size: size, width: width)
            Text(look.lines.joined(separator: "\n")).font(.system(size: look.size, weight: .semibold))
                .multilineTextAlignment(.trailing).lineLimit(look.lines.count)
        } else {
            let look = Self.title(T("tafel.edit"), short: T("tafel.edit.short"), size: size, width: width)
            HStack(spacing: 5) {
                Image(systemName: "lock.fill").font(.system(size: 13, weight: .semibold)).frame(width: 13)
                Text(look.word).font(.system(size: look.size, weight: .semibold)).lineLimit(1)
            }
        }
    }

    /// Beim Halten füllt sich die Taste von links nach rechts: Ist sie voll, ist es offen.
    private var filling: some View {
        let isFilling = holding && !unlocked
        return Capsule().fill(Palette.neutral)
            .overlay {
                Rectangle().fill(Palette.blue.opacity(0.3)).scaleEffect(x: isFilling ? (ShotArgs.has("holding") ? 0.5 : 1) : 0, anchor: .leading)
                    .animation(isFilling ? .linear(duration: Self.seconds) : nil, value: isFilling)
            }
            .clipShape(Capsule())
            .opacity(isFilling ? 1 : 0)
            .animation(.easeOut(duration: 0.15), value: isFilling)
            .padding(.horizontal, -10)
            .frame(height: 40)
    }

    var body: some View {
        face
            .foregroundStyle(holding && !unlocked ? Palette.ink : Palette.blue)
            .background { filling }
            .frame(width: width, height: 44, alignment: .trailing)
            .contentShape(Rectangle())
            .onLongPressGesture(minimumDuration: Self.seconds, pressing: { holding = $0 }) {
                guard !unlocked else { return }
                unlocked = true
                UINotificationFeedbackGenerator().notificationOccurred(.success)
            }
            .onTapGesture { if unlocked { unlocked = false } else { howTo.show() } }
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(T(unlocked ? "common.done" : "tafel.edit"))
            .accessibilityAddTraits(.isButton)
            .accessibilityAction { unlocked.toggle() }
    }
}

/// Die beiden Wippen und Ein/Aus.
private struct TafelKeys: View {
    @Environment(TVStore.self) private var store
    let layout: TafelLayout

    var body: some View {
        let ready = store.isLit
        Rocker(layout: layout, fill: ready ? Palette.tone : Palette.idle, color: ready ? Palette.onTone : Palette.sub,
               left: .init(symbol: "minus", word: T("tafel.quieter"), key: .volumeDown, dx: -1, dy: 0),
               right: .init(symbol: "plus", word: T("tafel.louder"), key: .volumeUp, dx: 1, dy: 0))
            .position(x: layout.volume.midX, y: layout.volume.midY)
        Rocker(layout: layout, fill: ready ? Palette.channel : Palette.idle, color: ready ? Palette.onChannel : Palette.sub,
               left: .init(symbol: "chevron.down", word: T("tafel.prev"), key: .channelDown, dx: 0, dy: 1),
               right: .init(symbol: "chevron.up", word: T("tafel.next"), key: .channelUp, dx: 0, dy: -1))
            .position(x: layout.channel.midX, y: layout.channel.midY)
        power
    }

    private var power: some View {
        Group {
            // Nur er selbst schaltet sich ein: keine Taste, sondern der Satz, was hilft.
            if store.needsTurnOn { TurnOnBox(size: layout.power.size, large: layout.large) } else { powerKey }
        }
        .frame(width: layout.power.width, height: layout.power.height)
        .position(x: layout.power.midX, y: layout.power.midY)
    }

    private var powerKey: some View {
        let base: CGFloat = layout.large ? 34 : 28, title = store.powerTitle, blue = store.turnsOn
        let ink = blue ? Palette.onBlue : (store.isLit ? Palette.ink : Palette.sub)
        return Button { store.press(.power) } label: {
            HStack(spacing: 14) {
                Image(systemName: "power").font(.system(size: layout.large || layout.small ? 32 : 36, weight: .semibold))
                    .foregroundStyle(blue ? Palette.onBlue : (store.isLit ? Palette.bad : Palette.sub))
                Text(title).font(.system(size: Fit.size([title], in: layout.power.width - 110, base, least: 0.6), weight: .semibold))
                    .lineLimit(1).foregroundStyle(ink)
            }
            .frame(width: layout.power.width, height: layout.power.height)
            .background { if blue { Capsule().fill(Palette.blue) } else { Capsule().strokeBorder(Palette.rim, lineWidth: 1) } }
            .contentShape(Capsule())
        }
        .buttonStyle(PressShrink())
        .accessibilityLabel(title)
    }
}

/// „Bitte am Fernseher einschalten“, mitten auf dem Platz der Taste, die hier sonst steht. Ohne Rand und Fläche: Was wie eine Taste
/// aussieht, muss eine sein.
struct TurnOnBox: View {
    let size: CGSize
    let large: Bool

    /// Eine Zeile, wo sie so groß wird wie zwei; sonst zwei, an der Lücke geteilt, die beide am ähnlichsten lang macht.
    static func fit(_ text: String, in size: CGSize, large: Bool) -> (lines: [String], size: CGFloat) {
        let base: CGFloat = large ? 28 : 20, room = size.width - 48, two = EchoText(text, size: 40).lines
        let one = Fit.size([text], in: room, base, least: 0.1), both = Fit.size(two, in: room, min(base, (size.height - 8) / 2.4), least: 0.1)
        return one >= both ? ([text], one) : (two, both)
    }

    var body: some View {
        let text = T("tafel.turnOn"), look = Self.fit(text, in: size, large: large)
        Text(look.lines.joined(separator: "\n")).font(.system(size: look.size, weight: .semibold)).foregroundStyle(Palette.say)
            .multilineTextAlignment(.center).lineLimit(look.lines.count)
            .frame(width: size.width, height: size.height)
            .allowsHitTesting(false)
            .accessibilityLabel(text)
    }
}

/// Beide Wörter einer Wippe gleich groß: in einer Zeile, wo sie dafür kaum kleiner werden; sonst beide in zwei Zeilen, damit die Zeichen
/// gleich hoch stehen.
enum RockerText {
    static func fit(_ words: [String], in room: CGSize, large: Bool) -> (size: CGFloat, two: Bool) {
        let base: CGFloat = large ? 30 : 24, one = min(Fit.size(words, in: room.width, base, least: 0.1), room.height / 1.2)
        if one >= base * (large ? 0.97 : 0.86) { return (one, false) }
        let parts = words.flatMap { $0.split(separator: " ").map(String.init) }
        return (min(Fit.size(parts, in: room.width, large ? 28 : base, least: 0.5), room.height / 2.4), true)
    }
}

/// Wippe: eine Form, zwei ganz antippbare Hälften; Festhalten wiederholt.
private struct Rocker: View {
    struct Half {
        let symbol: String
        let word: String
        let key: TVKey
        let dx: CGFloat
        let dy: CGFloat
    }
    @Environment(TVStore.self) private var store
    @Environment(\.accessibilityDifferentiateWithoutColor) private var outlined
    let layout: TafelLayout
    let fill: Color
    let color: Color
    let left: Half
    let right: Half

    var body: some View {
        let size = layout.volume.size, shape = RoundedRectangle(cornerRadius: min(54, size.height / 2), style: .circular)
        HStack(spacing: 2) {
            half(left)
            half(right)
        }
        .foregroundStyle(color)
        .frame(width: size.width, height: size.height)
        .background(Palette.bg)
        .clipShape(shape)
        .overlay { if outlined { shape.stroke(Palette.rim, lineWidth: 1.5) } }
    }

    private func half(_ h: Half) -> some View {
        // Zeichen und Wörter müssen auch in die niedrige Wippe (320 pt breite iPhones) passen.
        let room = CGSize(width: layout.volume.width / 2 - 28, height: layout.volume.height - (layout.small ? 44 : 60))
        let look = RockerText.fit([left.word, right.word], in: room, large: layout.large)
        return RepeatArea { store.press(h.key, again: $0) } label: { pressed in
            VStack(spacing: layout.small ? 4 : 10) {
                NudgeSymbol(name: h.symbol, size: layout.small ? 28 : 38, pressed: pressed, dx: h.dx, dy: h.dy).frame(height: layout.small ? 32 : 40)
                Text(h.word).font(.system(size: look.size, weight: .semibold))
                    .multilineTextAlignment(.center).lineLimit(2, reservesSpace: look.two).minimumScaleFactor(0.6)
                    .frame(width: room.width)
            }
        }
        .background(fill)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(h.word)
        .accessibilityAddTraits(.isButton)
        .accessibilityAction { store.press(h.key) }
    }
}

/// Lieblingssender als Kreis. Leer: gestrichelter Umriss zum Einrichten.
private struct FavouriteKey: View {
    @Environment(TVStore.self) private var store
    let favourite: Favourite
    let side: CGFloat
    let large: Bool
    let small: Bool
    /// Tippen ändert den Sender, statt umzuschalten.
    let unlocked: Bool
    let onEdit: () -> Void

    var body: some View {
        Button { if unlocked || favourite.isEmpty { onEdit() } else { store.tune(favourite.number, name: spokenName) } } label: {
            face
                .frame(width: side, height: side)
                .background { shape }
                .contentShape(Circle())
        }
        .buttonStyle(PressShrink())
        .accessibilityLabel(favourite.isEmpty ? T("tafel.choose") : [favourite.name, favourite.number].filter { !$0.isEmpty }.joined(separator: ", "))
    }

    private var spokenName: String { favourite.name.isEmpty ? favourite.number : favourite.name }

    @ViewBuilder private var shape: some View {
        if favourite.isEmpty {
            Circle().strokeBorder(Palette.rim, style: StrokeStyle(lineWidth: 1.5, dash: [5, 5]))
        } else {
            Circle().fill(store.isLit ? Palette.channel : Palette.idle)
            if unlocked { Circle().strokeBorder(Palette.blue, lineWidth: 2) }
        }
    }

    @ViewBuilder private var face: some View {
        let color = store.isLit ? Palette.onChannel : Palette.sub, tight = side < 100
        if favourite.isEmpty {
            VStack(spacing: tight ? 2 : 4) {
                Image(systemName: "plus").font(.system(size: 22, weight: .semibold)).foregroundStyle(unlocked ? Palette.blue : Palette.sub)
                let word = T("tafel.choose"), parts = word.split(separator: " ").map(String.init)
                Text(word).font(.system(size: Fit.size(parts, in: side - 20, large ? (tight ? 18 : 20) : (tight ? 17 : 19), least: 0.6), weight: .semibold)).foregroundStyle(unlocked ? Palette.ink : Palette.sub)
                    .multilineTextAlignment(.center).lineLimit(2).minimumScaleFactor(0.6).frame(width: side - 20)
            }
        } else if favourite.name.isEmpty {
            Text(favourite.number).font(.system(size: 34, weight: .semibold)).foregroundStyle(color)
                .lineLimit(1).minimumScaleFactor(0.5).frame(width: side - 20)
        } else {
            VStack(spacing: tight ? 0 : 2) {
                Text(favourite.name).font(.system(size: large ? (tight ? 30 : 34) : (small ? 28 : 32), weight: .semibold)).foregroundStyle(color)
                    .lineLimit(1).minimumScaleFactor(0.4).frame(width: side - 18)
                Text(favourite.number).font(.system(size: large ? (tight ? 22 : 28) : (small ? 18 : 20), weight: .medium)).foregroundStyle(Palette.sub)
            }
        }
    }
}

private struct TafelBack: View {
    @Environment(AppNav.self) private var nav
    let large: Bool
    let height: CGFloat

    var body: some View {
        Button { nav.close(.tafel) } label: {
            HStack(spacing: 8) {
                Image(systemName: "chevron.left").font(.system(size: large ? 24 : 17, weight: .semibold))
                Text(T(large ? "tafel.back.short" : "tafel.back"))
                    .font(.system(size: large ? 28 : 17, weight: large ? .semibold : .medium)).lineLimit(1)
            }
            .foregroundStyle(Palette.ink)
            .fixedSize()
            .frame(minWidth: 220, minHeight: height, maxHeight: height)
            .contentShape(Rectangle())
        }
        .buttonStyle(PressShrink())
    }
}

/// Lieblingssender: Name (frei gewählt) und Sendernummer. Gespeichert als „1|ARD,2|ZDF,“ (ältere Fassung: nur Nummern).
struct Favourite: Equatable {
    var name: String
    var number: String

    var isEmpty: Bool { number.isEmpty }

    init(name: String = "", number: String = "") {
        self.number = String(number.filter(\.isNumber).prefix(4))
        self.name = String(name.filter { $0 != "," && $0 != "|" }.trimmingCharacters(in: .whitespaces).prefix(20))
    }

    /// Ein Name ohne Nummer schaltet nichts um und ginge beim Sichern verloren. Beide leer: Der Platz wird frei.
    static func lacksNumber(name: String, number: String) -> Bool {
        let f = Favourite(name: name, number: number)
        return f.isEmpty && !f.name.isEmpty
    }

    /// Immer genau drei Felder.
    static func list(from raw: String) -> [Favourite] {
        let list = raw.split(separator: ",", omittingEmptySubsequences: false).map { part -> Favourite in
            let bits = part.split(separator: "|", maxSplits: 1, omittingEmptySubsequences: false).map(String.init)
            return Favourite(name: bits.count > 1 ? bits[1] : "", number: bits.first ?? "")
        }
        return Array((list + [Favourite(), Favourite(), Favourite()]).prefix(3))
    }

    static func raw(_ list: [Favourite]) -> String {
        list.map { $0.isEmpty ? "" : "\($0.number)|\($0.name)" }.joined(separator: ",")
    }
}
